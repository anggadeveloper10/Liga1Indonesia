import { Request, Response } from "express";
import { z } from "zod";
import * as fantasyService from "../services/fantasy.service";
import { HttpError } from "../utils/http-error";
import { parseInput, parseUuid } from "../utils/validation";

const teamSchema = z.object({
  name: z.string().trim().min(1).max(60),
  formation: z.string().trim().min(1),
  playerIds: z.array(z.string().uuid()).max(15),
});
const leagueSchema = z.object({
  name: z.string().trim().min(2).max(80),
  isPrivate: z.boolean().default(false),
});
const joinSchema = z.object({
  inviteCode: z.string().trim().max(32).optional(),
});

const userIdFrom = (request: Request) => {
  if (!request.userId) throw new HttpError(401, "Authentication required");
  return request.userId;
};

export const getTeam = async (request: Request, response: Response) => {
  response.json({ data: await fantasyService.getTeam(userIdFrom(request)) });
};

export const updateTeam = async (request: Request, response: Response) => {
  const input = parseInput(teamSchema, request.body);
  response.json({
    data: await fantasyService.updateTeam(userIdFrom(request), input),
  });
};

export const leagues = async (request: Request, response: Response) => {
  response.json({ data: await fantasyService.listLeagues(userIdFrom(request)) });
};

export const createLeague = async (request: Request, response: Response) => {
  const input = parseInput(leagueSchema, request.body);
  response.status(201).json({
    data: await fantasyService.createLeague(userIdFrom(request), input),
  });
};

export const joinLeague = async (request: Request, response: Response) => {
  const input = parseInput(joinSchema, request.body ?? {});
  response.json({
    data: await fantasyService.joinLeague(
      userIdFrom(request),
      parseUuid(request.params.id, "leagueId"),
      input.inviteCode,
    ),
  });
};
