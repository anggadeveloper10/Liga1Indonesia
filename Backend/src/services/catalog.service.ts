import { MatchStatus, NewsCategory, PlayerPosition, Prisma } from "@prisma/client";
import { prisma } from "../providers/prisma.provider";
import { HttpError } from "../utils/http-error";

export const listCompetitions = () =>
  prisma.competition.findMany({
    orderBy: [{ season: "desc" }, { name: "asc" }],
  });

export const listClubs = async (query: {
  page: number;
  limit: number;
  skip: number;
  search?: string;
  competitionId?: string;
}) => {
  const where: Prisma.ClubWhereInput = {
    ...(query.competitionId ? { competitionId: query.competitionId } : {}),
    ...(query.search
      ? { name: { contains: query.search, mode: "insensitive" } }
      : {}),
  };
  const [data, total] = await prisma.$transaction([
    prisma.club.findMany({
      where,
      include: { competition: { select: { id: true, name: true, season: true } } },
      orderBy: { name: "asc" },
      skip: query.skip,
      take: query.limit,
    }),
    prisma.club.count({ where }),
  ]);
  return { data, pagination: { page: query.page, limit: query.limit, total } };
};

export const getClub = async (id: string) => {
  const club = await prisma.club.findUnique({
    where: { id },
    include: {
      competition: { select: { id: true, name: true, season: true } },
      _count: { select: { players: true } },
    },
  });
  if (!club) throw new HttpError(404, "Club not found");
  return club;
};

export const listPlayers = async (query: {
  page: number;
  limit: number;
  skip: number;
  search?: string;
  clubId?: string;
  position?: PlayerPosition;
}) => {
  const where: Prisma.PlayerWhereInput = {
    ...(query.clubId ? { clubId: query.clubId } : {}),
    ...(query.position ? { position: query.position } : {}),
    ...(query.search
      ? { name: { contains: query.search, mode: "insensitive" } }
      : {}),
  };
  const [players, total] = await prisma.$transaction([
    prisma.player.findMany({
      where,
      include: { club: { select: { id: true, name: true } } },
      orderBy: [{ totalPoints: "desc" }, { name: "asc" }],
      skip: query.skip,
      take: query.limit,
    }),
    prisma.player.count({ where }),
  ]);
  const data = players.map(({ club, price, ...player }) => ({
    ...player,
    clubName: club.name,
    price: Number(price),
  }));
  return { data, pagination: { page: query.page, limit: query.limit, total } };
};

export const getPlayer = async (id: string) => {
  const player = await prisma.player.findUnique({
    where: { id },
    include: { club: { select: { id: true, name: true } } },
  });
  if (!player) throw new HttpError(404, "Player not found");
  const { club, price, ...data } = player;
  return { ...data, clubName: club.name, price: Number(price) };
};

export const listMatches = async (query: {
  page: number;
  limit: number;
  skip: number;
  status?: MatchStatus;
  competitionId?: string;
  date?: string;
}) => {
  let dateFilter: Prisma.DateTimeFilter | undefined;
  if (query.date) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(query.date)) {
      throw new HttpError(400, "date must be a valid YYYY-MM-DD date");
    }
    const start = new Date(`${query.date}T00:00:00.000Z`);
    if (
      Number.isNaN(start.getTime()) ||
      start.toISOString().slice(0, 10) !== query.date
    ) {
      throw new HttpError(400, "date must be a valid YYYY-MM-DD date");
    }
    const end = new Date(start);
    end.setUTCDate(end.getUTCDate() + 1);
    dateFilter = { gte: start, lt: end };
  }
  const where: Prisma.MatchWhereInput = {
    ...(query.status ? { status: query.status } : {}),
    ...(query.competitionId ? { competitionId: query.competitionId } : {}),
    ...(dateFilter ? { kickoffAt: dateFilter } : {}),
  };
  const [data, total] = await prisma.$transaction([
    prisma.match.findMany({
      where,
      include: {
        homeClub: { select: { id: true, name: true, shortName: true, logoUrl: true } },
        awayClub: { select: { id: true, name: true, shortName: true, logoUrl: true } },
        competition: { select: { id: true, name: true, season: true } },
      },
      orderBy: { kickoffAt: "asc" },
      skip: query.skip,
      take: query.limit,
    }),
    prisma.match.count({ where }),
  ]);
  return { data, pagination: { page: query.page, limit: query.limit, total } };
};

export const listStandings = async (competitionId?: string) => {
  if (competitionId && !(await prisma.competition.findUnique({ where: { id: competitionId } }))) {
    throw new HttpError(404, "Competition not found");
  }
  const where = competitionId ? { competitionId } : {};
  return prisma.standing.findMany({
    where,
    include: {
      club: { select: { id: true, name: true, shortName: true, logoUrl: true } },
      competition: { select: { id: true, name: true, season: true } },
    },
    orderBy: [{ points: "desc" }, { goalDifference: "desc" }, { goalsFor: "desc" }],
  });
};

export const listNews = async (query: {
  page: number;
  limit: number;
  skip: number;
  category?: NewsCategory;
  search?: string;
}) => {
  const where: Prisma.NewsArticleWhereInput = {
    isPublished: true,
    publishedAt: { lte: new Date() },
    ...(query.category ? { category: query.category } : {}),
    ...(query.search
      ? {
          OR: [
            { title: { contains: query.search, mode: "insensitive" } },
            { summary: { contains: query.search, mode: "insensitive" } },
          ],
        }
      : {}),
  };
  const [data, total] = await prisma.$transaction([
    prisma.newsArticle.findMany({
      where,
      orderBy: { publishedAt: "desc" },
      skip: query.skip,
      take: query.limit,
    }),
    prisma.newsArticle.count({ where }),
  ]);
  return { data, pagination: { page: query.page, limit: query.limit, total } };
};

export const getNewsArticle = async (id: string) => {
  const article = await prisma.newsArticle.findFirst({
    where: {
      id,
      isPublished: true,
      publishedAt: { lte: new Date() },
    },
  });
  if (!article) throw new HttpError(404, "News article not found");
  return article;
};
