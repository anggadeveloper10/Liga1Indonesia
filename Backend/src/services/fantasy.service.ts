import { randomBytes } from "node:crypto";
import { PlayerPosition, Prisma } from "@prisma/client";
import { prisma } from "../providers/prisma.provider";
import { HttpError } from "../utils/http-error";

const startingBudget = 100;
const squadLimit: Record<PlayerPosition, number> = {
  goalkeeper: 2,
  defender: 5,
  midfielder: 5,
  forward: 3,
};
const formations = new Set(["4-4-2", "4-3-3", "3-5-2", "3-4-3"]);

export const getTeam = async (userId: string) => {
  const team = await prisma.fantasyTeam.upsert({
    where: { userId },
    create: { userId },
    update: {},
    include: { players: { select: { playerId: true, player: { select: { price: true } } } } },
  });
  const budget = team.players.reduce((sum, entry) => sum + Number(entry.player.price), 0);
  return {
    id: team.id,
    name: team.name,
    formation: team.formation,
    playerIds: team.players.map((entry) => entry.playerId),
    budget: Math.round((startingBudget - budget) * 100) / 100,
    totalPoints: team.totalPoints,
  };
};

export const updateTeam = async (
  userId: string,
  input: { name: string; formation: string; playerIds: string[] },
) => {
  if (!formations.has(input.formation)) {
    throw new HttpError(400, "Formation is not supported");
  }
  if (new Set(input.playerIds).size !== input.playerIds.length) {
    throw new HttpError(400, "A player can only be selected once");
  }
  if (input.playerIds.length > 15) {
    throw new HttpError(400, "A fantasy squad cannot contain more than 15 players");
  }

  const players = await prisma.player.findMany({
    where: { id: { in: input.playerIds } },
    select: { id: true, clubId: true, position: true, price: true },
  });
  if (players.length !== input.playerIds.length) {
    throw new HttpError(400, "One or more selected players do not exist");
  }
  const positionCounts = new Map<PlayerPosition, number>();
  const clubCounts = new Map<string, number>();
  let priceTotal = 0;
  for (const player of players) {
    positionCounts.set(player.position, (positionCounts.get(player.position) ?? 0) + 1);
    clubCounts.set(player.clubId, (clubCounts.get(player.clubId) ?? 0) + 1);
    priceTotal += Number(player.price);
  }
  if (players.some((player) => (positionCounts.get(player.position) ?? 0) > squadLimit[player.position])) {
    throw new HttpError(400, "Squad exceeds the allowed limit for a player position");
  }
  if ([...clubCounts.values()].some((count) => count > 3)) {
    throw new HttpError(400, "A fantasy squad can contain at most 3 players from one club");
  }
  if (priceTotal > startingBudget) {
    throw new HttpError(400, "Selected players exceed the 100-point budget");
  }

  const team = await prisma.fantasyTeam.upsert({
    where: { userId },
    create: { userId, name: input.name, formation: input.formation },
    update: { name: input.name, formation: input.formation },
  });
  await prisma.$transaction([
    prisma.fantasyTeamPlayer.deleteMany({ where: { teamId: team.id } }),
    ...(input.playerIds.length
      ? [
          prisma.fantasyTeamPlayer.createMany({
            data: input.playerIds.map((playerId) => ({ teamId: team.id, playerId })),
          }),
        ]
      : []),
  ]);
  return getTeam(userId);
};

export const listLeagues = async (userId: string) => {
  const leagues = await prisma.fantasyLeague.findMany({
    where: { OR: [{ isPrivate: false }, { members: { some: { userId } } }] },
    include: {
      _count: { select: { members: true } },
      members: { where: { userId }, select: { points: true } },
    },
    orderBy: { name: "asc" },
  });
  return Promise.all(
    leagues.map(async (league) => {
      const currentMember = league.members[0];
      const rank = currentMember
        ? (await prisma.fantasyLeagueMember.count({
            where: { leagueId: league.id, points: { gt: currentMember.points } },
          })) + 1
        : null;
      return {
        id: league.id,
        name: league.name,
        memberCount: league._count.members,
        totalPoints: currentMember?.points ?? 0,
        rank,
        isPrivate: league.isPrivate,
        inviteCode: currentMember && league.isPrivate ? league.inviteCode : null,
      };
    }),
  );
};

export const createLeague = async (
  userId: string,
  input: { name: string; isPrivate: boolean },
) => {
  const league = await prisma.fantasyLeague.create({
    data: {
      name: input.name,
      isPrivate: input.isPrivate,
      inviteCode: input.isPrivate ? randomBytes(6).toString("hex").toUpperCase() : null,
      members: { create: { userId } },
    },
  });
  return {
    id: league.id,
    name: league.name,
    memberCount: 1,
    totalPoints: 0,
    rank: 1,
    isPrivate: league.isPrivate,
    inviteCode: league.inviteCode,
  };
};

export const joinLeague = async (
  userId: string,
  leagueId: string,
  inviteCode?: string,
) => {
  const league = await prisma.fantasyLeague.findUnique({ where: { id: leagueId } });
  if (!league) throw new HttpError(404, "Fantasy league not found");
  if (league.isPrivate && league.inviteCode !== inviteCode) {
    throw new HttpError(403, "A valid invite code is required");
  }
  try {
    await prisma.fantasyLeagueMember.create({ data: { leagueId, userId } });
  } catch (error) {
    if (error instanceof Prisma.PrismaClientKnownRequestError && error.code === "P2002") {
      throw new HttpError(409, "Already a member of this league");
    }
    throw error;
  }
  return { leagueId, joined: true };
};
