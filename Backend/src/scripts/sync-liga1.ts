import "dotenv/config";
import { MatchStatus, PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();
const siteOrigin = "https://www.ileague.id";
const requestedCompetitionSlug = process.env.ILEAGUE_COMPETITION_SLUG?.trim();
const indonesiaOffset = "+07:00";

type ClubData = {
  externalId: number;
  name: string;
  slug: string;
  logoUrl: string;
};

type StandingData = {
  clubExternalId: number;
  played: number;
  won: number;
  drawn: number;
  lost: number;
  goalsFor: number;
  goalsAgainst: number;
  goalDifference: number;
  points: number;
};

type MatchData = {
  sourceKey: string;
  date: string;
  kickoffAt: Date;
  kickoffTimeKnown: boolean;
  status: MatchStatus;
  homeClubExternalId: number;
  awayClubExternalId: number;
  homeScore: number | null;
  awayScore: number | null;
  venue: string | null;
};

const fetchHtml = async (path: string): Promise<string> => {
  const url = new URL(path, siteOrigin);
  if (url.origin !== siteOrigin) {
    throw new Error(`Refusing to fetch outside ${siteOrigin}.`);
  }

  const response = await fetch(url, {
    headers: {
      Accept: "text/html",
      "User-Agent": "LigaIndonesiaDataSync/1.0",
    },
    signal: AbortSignal.timeout(20_000),
  });
  if (!response.ok) {
    throw new Error(`iLeague request failed (${response.status}): ${url.href}`);
  }
  if (new URL(response.url).origin !== siteOrigin) {
    throw new Error(`iLeague redirected outside ${siteOrigin}.`);
  }

  const html = await response.text();
  if (!/<html\b/i.test(html)) {
    throw new Error(`iLeague returned an invalid HTML page: ${url.href}`);
  }
  return html;
};

const decodeHtml = (value: string): string =>
  value
    .replace(/&nbsp;|&#160;|&#xA0;/gi, " ")
    .replace(/&amp;/gi, "&")
    .replace(/&quot;/gi, '"')
    .replace(/&#39;|&apos;/gi, "'")
    .replace(/&lt;/gi, "<")
    .replace(/&gt;/gi, ">")
    .replace(/&#(\d+);/g, (_, code: string) =>
      String.fromCodePoint(Number(code)),
    )
    .replace(/&#x([0-9a-f]+);/gi, (_, code: string) =>
      String.fromCodePoint(parseInt(code, 16)),
    );

const textFromHtml = (value: string): string =>
  decodeHtml(
    value
      .replace(/<(script|style)\b[^>]*>[\s\S]*?<\/\1>/gi, " ")
      .replace(/<br\s*\/?>/gi, " ")
      .replace(/<[^>]*>/g, " "),
  )
    .replace(/\s+/g, " ")
    .trim();

const getAttribute = (attributes: string, name: string): string | null => {
  const match = attributes.match(
    new RegExp(`\\b${name}\\s*=\\s*(?:"([^"]*)"|'([^']*)'|([^\\s>]+))`, "i"),
  );
  return match?.[1] ?? match?.[2] ?? match?.[3] ?? null;
};

const discoverCompetitionSlug = (homeHtml: string): string => {
  if (requestedCompetitionSlug) {
    if (!/^[A-Za-z0-9._-]+$/.test(requestedCompetitionSlug)) {
      throw new Error("ILEAGUE_COMPETITION_SLUG contains invalid characters.");
    }
    return requestedCompetitionSlug;
  }

  const slugs = [
    ...new Set(
      [...homeHtml.matchAll(/\/home\/index\/(BRI_SUPER_LEAGUE_[A-Za-z0-9._-]+)/g)]
        .map((match) => match[1]),
    ),
  ];
  slugs.sort((first, second) => {
    const firstYear = Number(first.match(/(\d{4})[-_]\d{2,4}$/)?.[1] ?? 0);
    const secondYear = Number(second.match(/(\d{4})[-_]\d{2,4}$/)?.[1] ?? 0);
    return secondYear - firstYear;
  });

  if (!slugs[0]) {
    throw new Error(
      "Could not find the current BRI Super League on the iLeague homepage.",
    );
  }
  return slugs[0];
};

const parseCompetition = (slug: string) => {
  const match = slug.match(/^(.*?)_(\d{4}[-_]\d{2,4})$/);
  if (!match) {
    throw new Error(`Competition slug has an unsupported season: ${slug}`);
  }
  return {
    name: match[1].replace(/_/g, " "),
    season: match[2].replace("_", "-"),
  };
};

const getLogoIdentity = (value: string) => {
  const match = value.match(
    /\/uploads\/images\/logo\/(\d+)\/(?:h|v)\/\d+\/(\d+)\.png(?:[?#]|$)/i,
  );
  if (!match) return null;
  return { competitionExternalId: Number(match[1]), clubExternalId: Number(match[2]) };
};

const parseNumber = (cell: string, rowNumber: number, column: string): number => {
  const value = textFromHtml(cell);
  const parsed = Number(value);
  if (!Number.isInteger(parsed)) {
    throw new Error(
      `Invalid ${column} value in iLeague standings row ${rowNumber}: ${value}`,
    );
  }
  return parsed;
};

const extractBadgeText = (content: string): string => {
  const openingTag = /<span\b(?=[^>]*\bclass=["'][^"']*\bbadge\b[^"']*["'])[^>]*>/i.exec(
    content,
  );
  if (!openingTag) return "";

  const spanTags = /<\/?span\b[^>]*>/gi;
  spanTags.lastIndex = openingTag.index + openingTag[0].length;
  let depth = 1;
  let tag: RegExpExecArray | null;
  while ((tag = spanTags.exec(content))) {
    if (/^<\//.test(tag[0])) {
      depth--;
      if (depth === 0) {
        return textFromHtml(
          content.slice(openingTag.index + openingTag[0].length, tag.index),
        );
      }
    } else {
      depth++;
    }
  }
  throw new Error("Could not parse a nested fixture score/time badge.");
};

const parseStandings = (
  html: string,
): { clubs: ClubData[]; standings: StandingData[]; competitionExternalId: number } => {
  const clubs: ClubData[] = [];
  const standings: StandingData[] = [];
  let competitionExternalId: number | undefined;
  const standingsTable = [
    ...html.matchAll(/<table\b[^>]*>([\s\S]*?)<\/table>/gi),
  ].find((table) =>
    /<td\b[^>]*>\s*<b>\s*Posisi\s*<\/b>/i.test(table[1]),
  );
  if (!standingsTable) {
    throw new Error("Could not find the standings table on iLeague.");
  }
  const rows = standingsTable[1].matchAll(/<tr\b[^>]*>([\s\S]*?)<\/tr>/gi);

  for (const [index, row] of [...rows].entries()) {
    const cells = [...row[1].matchAll(/<td\b[^>]*>([\s\S]*?)<\/td>/gi)].map(
      (cell) => cell[1],
    );
    if (cells.length < 10 || !/^\d+$/.test(textFromHtml(cells[0]))) continue;

    const clubLink = cells[1].match(
      /href=["'][^"']*\/clubs\/single\/[^/"']+\/([^/"']+)["']/i,
    );
    const logo = cells[1].match(/<img\b[^>]*\bsrc=["']([^"']+)["']/i)?.[1];
    const identity = logo ? getLogoIdentity(logo) : null;
    if (!clubLink || !logo || !identity) {
      throw new Error(`Could not identify a club in iLeague standings row ${index + 1}.`);
    }
    if (
      competitionExternalId !== undefined &&
      competitionExternalId !== identity.competitionExternalId
    ) {
      throw new Error("iLeague standings contain clubs from multiple competitions.");
    }
    competitionExternalId = identity.competitionExternalId;

    const name = textFromHtml(cells[1]).replace(/\s*\(-\d+\)\s*$/, "");
    clubs.push({
      externalId: identity.clubExternalId,
      name,
      slug: clubLink[1],
      logoUrl: decodeHtml(logo),
    });
    standings.push({
      clubExternalId: identity.clubExternalId,
      played: parseNumber(cells[2], index + 1, "played"),
      won: parseNumber(cells[3], index + 1, "won"),
      drawn: parseNumber(cells[4], index + 1, "drawn"),
      lost: parseNumber(cells[5], index + 1, "lost"),
      goalsFor: parseNumber(cells[6], index + 1, "goals for"),
      goalsAgainst: parseNumber(cells[7], index + 1, "goals against"),
      goalDifference: parseNumber(cells[8], index + 1, "goal difference"),
      points: parseNumber(cells[9], index + 1, "points"),
    });
  }

  if (clubs.length === 0 || standings.length === 0 || competitionExternalId === undefined) {
    throw new Error("Could not read the standings table from iLeague.");
  }
  if (new Set(clubs.map((club) => club.externalId)).size !== clubs.length) {
    throw new Error("iLeague standings contain duplicate club IDs.");
  }
  return { clubs, standings, competitionExternalId };
};

const parseFixturePage = (
  html: string,
  competitionSlug: string,
  competitionExternalId: number,
  clubsByExternalId: Map<number, ClubData>,
): MatchData[] => {
  const matches: MatchData[] = [];
  const anchors = html.matchAll(/<a\b([^>]*)>([\s\S]*?)<\/a>/gi);

  for (const anchor of anchors) {
    const attributes = anchor[1];
    const className = getAttribute(attributes, "class") ?? "";
    const href = getAttribute(attributes, "href");
    if (!className.split(/\s+/).includes("table-row") || !href) continue;

    const url = new URL(decodeHtml(href), siteOrigin);
    if (url.origin !== siteOrigin) {
      throw new Error(`Fixture link points outside ${siteOrigin}: ${url.href}`);
    }
    const parts = url.pathname.split("/").filter(Boolean);
    if (
      parts.length !== 6 ||
      parts[0] !== "result" ||
      parts[1] !== "detail" ||
      parts[2] !== competitionSlug ||
      !/^\d{4}-\d{2}-\d{2}$/.test(parts[3])
    ) {
      continue;
    }

    const content = anchor[2];
    const teamLogoIds = [
      ...content.matchAll(
        /\/uploads\/images\/logo\/(\d+)\/h\/50\/(\d+)\.png/gi,
      ),
    ]
      .filter((match) => Number(match[1]) === competitionExternalId)
      .map((match) => Number(match[2]));
    const homeClubExternalId = teamLogoIds[0];
    const awayClubExternalId = teamLogoIds[1];
    if (
      !homeClubExternalId ||
      !awayClubExternalId ||
      !clubsByExternalId.has(homeClubExternalId) ||
      !clubsByExternalId.has(awayClubExternalId)
    ) {
      throw new Error(`Could not identify both teams in fixture ${url.pathname}.`);
    }

    const cells = [...content.matchAll(/<td\b[^>]*>([\s\S]*?)<\/td>/gi)].map(
      (cell) => cell[1],
    );
    const venue = cells[5] ? textFromHtml(cells[5]) : "";
    const badgeText = extractBadgeText(content);
    const kickoffTime = badgeText.match(/\b(\d{1,2}):(\d{2})\b/);
    const isTimeOnly = /^\d{1,2}:\d{2}$/.test(badgeText);
    const score = !isTimeOnly
      ? badgeText.match(/(\d+)\s*:\s*(\d+)/)
      : null;
    const kickoffTimeKnown = kickoffTime !== null && score === null;
    const kickoffAt = kickoffTimeKnown
      ? new Date(
          `${parts[3]}T${kickoffTime![1].padStart(2, "0")}:${kickoffTime![2]}:00${indonesiaOffset}`,
        )
      : new Date(`${parts[3]}T00:00:00.000Z`);
    if (Number.isNaN(kickoffAt.getTime())) {
      throw new Error(`Invalid fixture date in ${url.pathname}.`);
    }

    const upperBadge = badgeText.toUpperCase();
    const isLive = /\b(LIVE|HT|1H|2H|ET)\b/.test(upperBadge);
    const explicitlyFinished = /\b(FT|AET|PEN)\b/.test(upperBadge);
    const explicitlyPostponed = /\b(PST|POSTPONED|CANC|CANCELLED)\b/.test(upperBadge);
    const status = isLive
      ? MatchStatus.live
      : explicitlyPostponed
        ? MatchStatus.postponed
        : score || explicitlyFinished
          ? MatchStatus.finished
          : parts[3] < new Date().toISOString().slice(0, 10)
            ? MatchStatus.postponed
            : MatchStatus.scheduled;

    matches.push({
      sourceKey: parts.join("/"),
      date: parts[3],
      kickoffAt,
      kickoffTimeKnown,
      status,
      homeClubExternalId,
      awayClubExternalId,
      homeScore: score ? Number(score[1]) : null,
      awayScore: score ? Number(score[2]) : null,
      venue: venue || null,
    });
  }
  return matches;
};

const fetchAllFixtures = async (
  competitionSlug: string,
  clubs: ClubData[],
  competitionExternalId: number,
): Promise<MatchData[]> => {
  const clubsByExternalId = new Map(
    clubs.map((club) => [club.externalId, club] as const),
  );
  const roundCount = clubs.length * 2 - 2;
  const matchesBySourceKey = new Map<string, MatchData>();

  for (let firstRound = 1; firstRound <= roundCount; firstRound += 4) {
    const rounds = Array.from(
      { length: Math.min(4, roundCount - firstRound + 1) },
      (_, index) => firstRound + index,
    );
    const pages = await Promise.all(
      rounds.map((round) =>
        fetchHtml(`/fixtures/index/${competitionSlug}/${round}/0`),
      ),
    );
    pages.forEach((page) => {
      for (const match of parseFixturePage(
        page,
        competitionSlug,
        competitionExternalId,
        clubsByExternalId,
      )) {
        matchesBySourceKey.set(match.sourceKey, match);
      }
    });
  }

  if (matchesBySourceKey.size === 0) {
    throw new Error("Could not read any fixtures or results from iLeague.");
  }
  return [...matchesBySourceKey.values()];
};

const syncLiga1 = async () => {
  const homeHtml = await fetchHtml("/");
  const competitionSlug = discoverCompetitionSlug(homeHtml);
  const { name, season } = parseCompetition(competitionSlug);
  const standingsHtml = await fetchHtml(`/table/index/${competitionSlug}`);
  const { clubs, standings, competitionExternalId } = parseStandings(standingsHtml);
  const matches = await fetchAllFixtures(
    competitionSlug,
    clubs,
    competitionExternalId,
  );
  if (matches.length < clubs.length * 2) {
    throw new Error(
      `iLeague returned only ${matches.length} fixtures/results for ${clubs.length} clubs; ` +
        "refusing to update the database with an incomplete season.",
    );
  }
  const sourceKeys = matches.map((match) => match.sourceKey);

  const imported = await prisma.$transaction(async (tx) => {
    const existingCompetition =
      (await tx.competition.findUnique({
        where: { externalId: competitionExternalId },
      })) ?? (await tx.competition.findUnique({ where: { name } }));
    const competition = existingCompetition
      ? await tx.competition.update({
          where: { id: existingCompetition.id },
          data: { externalId: competitionExternalId, name, season },
        })
      : await tx.competition.create({
          data: { externalId: competitionExternalId, name, season },
        });

    const clubIds = new Map<number, string>();
    for (const clubData of clubs) {
      const existingClub =
        (await tx.club.findUnique({
          where: { externalId: clubData.externalId },
        })) ??
        (await tx.club.findFirst({
          where: { name: clubData.name, competitionId: competition.id },
        }));
      const data = {
        externalId: clubData.externalId,
        name: clubData.name,
        logoUrl: clubData.logoUrl,
        competitionId: competition.id,
      };
      const club = existingClub
        ? await tx.club.update({ where: { id: existingClub.id }, data })
        : await tx.club.create({ data });
      clubIds.set(clubData.externalId, club.id);
    }

    for (const standing of standings) {
      const clubId = clubIds.get(standing.clubExternalId);
      if (!clubId) {
        throw new Error(`Club ${standing.clubExternalId} was not synchronized.`);
      }
      await tx.standing.upsert({
        where: {
          competitionId_clubId: { competitionId: competition.id, clubId },
        },
        create: {
          competitionId: competition.id,
          clubId,
          played: standing.played,
          won: standing.won,
          drawn: standing.drawn,
          lost: standing.lost,
          goalsFor: standing.goalsFor,
          goalsAgainst: standing.goalsAgainst,
          goalDifference: standing.goalDifference,
          points: standing.points,
        },
        update: {
          played: standing.played,
          won: standing.won,
          drawn: standing.drawn,
          lost: standing.lost,
          goalsFor: standing.goalsFor,
          goalsAgainst: standing.goalsAgainst,
          goalDifference: standing.goalDifference,
          points: standing.points,
        },
      });
    }

    await tx.standing.deleteMany({
      where: {
        competitionId: competition.id,
        clubId: { notIn: [...clubIds.values()] },
      },
    });

    for (const matchData of matches) {
      const homeClubId = clubIds.get(matchData.homeClubExternalId);
      const awayClubId = clubIds.get(matchData.awayClubExternalId);
      if (!homeClubId || !awayClubId) {
        throw new Error(`A team for fixture ${matchData.sourceKey} is missing.`);
      }
      const existingMatch =
        (await tx.match.findUnique({
          where: { sourceKey: matchData.sourceKey },
        })) ??
        (await tx.match.findFirst({
          where: {
            competitionId: competition.id,
            homeClubId,
            awayClubId,
            kickoffAt: matchData.kickoffAt,
          },
        }));
      const data = {
        sourceKey: matchData.sourceKey,
        externalId: null,
        competitionId: competition.id,
        homeClubId,
        awayClubId,
        kickoffAt: matchData.kickoffAt,
        kickoffTimeKnown: matchData.kickoffTimeKnown,
        status: matchData.status,
        homeScore: matchData.homeScore,
        awayScore: matchData.awayScore,
        venue: matchData.venue,
      };
      if (existingMatch) {
        await tx.match.update({ where: { id: existingMatch.id }, data });
      } else {
        await tx.match.create({ data });
      }
    }

    await tx.match.deleteMany({
      where: {
        competitionId: competition.id,
        OR: [{ sourceKey: null }, { sourceKey: { notIn: sourceKeys } }],
      },
    });

    return {
      clubs: clubIds.size,
      matches: matches.length,
      standings: standings.length,
    };
  }, { maxWait: 10_000, timeout: 120_000 });

  console.log(
    `Synced ${name} ${season} from ${siteOrigin}: ` +
      `${imported.clubs} clubs, ${imported.matches} fixtures/results, ` +
      `${imported.standings} standings.`,
  );
};

void syncLiga1()
  .catch((error: unknown) => {
    console.error("iLeague data sync failed:", error);
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
