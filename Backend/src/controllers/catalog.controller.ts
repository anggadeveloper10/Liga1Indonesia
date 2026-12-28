import { MatchStatus, NewsCategory, PlayerPosition } from "@prisma/client";
import { Request, Response } from "express";
import * as catalogService from "../services/catalog.service";
import { HttpError } from "../utils/http-error";
import { parsePagination, parseUuid } from "../utils/validation";

const optionalEnum = <T extends string>(value: unknown, values: readonly T[], label: string) => {
  if (value === undefined) return undefined;
  if (typeof value !== "string" || !values.includes(value as T)) {
    throw new HttpError(400, `${label} is invalid`);
  }
  return value as T;
};

export const competitions = async (_request: Request, response: Response) => {
  response.json({ data: await catalogService.listCompetitions() });
};

export const clubs = async (request: Request, response: Response) => {
  const pagination = parsePagination(request);
  const search = typeof request.query.search === "string" ? request.query.search.trim() : undefined;
  const competitionId =
    typeof request.query.competitionId === "string"
      ? parseUuid(request.query.competitionId, "competitionId")
      : undefined;
  response.json({
    ...(await catalogService.listClubs({ ...pagination, search, competitionId })),
  });
};

export const club = async (request: Request, response: Response) => {
  response.json({ data: await catalogService.getClub(parseUuid(request.params.id)) });
};

export const players = async (request: Request, response: Response) => {
  const pagination = parsePagination(request);
  const search = typeof request.query.search === "string" ? request.query.search.trim() : undefined;
  const clubId =
    typeof request.query.clubId === "string"
      ? parseUuid(request.query.clubId, "clubId")
      : undefined;
  const position = optionalEnum(
    request.query.position,
    Object.values(PlayerPosition),
    "position",
  );
  response.json({
    ...(await catalogService.listPlayers({ ...pagination, search, clubId, position })),
  });
};

export const player = async (request: Request, response: Response) => {
  response.json({ data: await catalogService.getPlayer(parseUuid(request.params.id)) });
};

export const matches = async (request: Request, response: Response) => {
  const pagination = parsePagination(request);
  const status = optionalEnum(request.query.status, Object.values(MatchStatus), "status");
  const competitionId =
    typeof request.query.competitionId === "string"
      ? parseUuid(request.query.competitionId, "competitionId")
      : undefined;
  const date = typeof request.query.date === "string" ? request.query.date : undefined;
  response.json({
    ...(await catalogService.listMatches({
      ...pagination,
      status,
      competitionId,
      date,
    })),
  });
};

export const standings = async (request: Request, response: Response) => {
  const competitionId =
    typeof request.query.competitionId === "string"
      ? parseUuid(request.query.competitionId, "competitionId")
      : undefined;
  response.json({ data: await catalogService.listStandings(competitionId) });
};

export const news = async (request: Request, response: Response) => {
  const pagination = parsePagination(request);
  const category = optionalEnum(
    request.query.category,
    Object.values(NewsCategory),
    "category",
  );
  const search =
    typeof request.query.search === "string"
      ? request.query.search.trim()
      : undefined;
  response.json({
    ...(await catalogService.listNews({ ...pagination, category, search })),
  });
};

export const newsArticle = async (request: Request, response: Response) => {
  response.json({
    data: await catalogService.getNewsArticle(parseUuid(request.params.id)),
  });
};
