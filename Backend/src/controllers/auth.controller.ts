import { Request, Response } from "express";
import { z } from "zod";
import * as authService from "../services/auth.service";
import { HttpError } from "../utils/http-error";
import { parseInput } from "../utils/validation";

const registerSchema = z.object({
  name: z.string().trim().min(2).max(80),
  email: z.string().trim().email().transform((value) => value.toLowerCase()),
  password: z.string().min(8).max(72),
});
const loginSchema = z.object({
  email: z.string().trim().email().transform((value) => value.toLowerCase()),
  password: z.string().min(1).max(72),
});

export const register = async (request: Request, response: Response) => {
  const input = parseInput(registerSchema, request.body);
  const result = await authService.register(input);
  response.status(201).json({ data: result });
};

export const login = async (request: Request, response: Response) => {
  const input = parseInput(loginSchema, request.body);
  const result = await authService.login(input);
  response.json({ data: result });
};

export const adminLogin = async (request: Request, response: Response) => {
  const input = parseInput(loginSchema, request.body);
  const result = await authService.loginAdmin(input);
  response.json({ data: result });
};

export const me = async (request: Request, response: Response) => {
  if (!request.userId) throw new HttpError(401, "Authentication required");
  response.json({ data: await authService.getCurrentUser(request.userId) });
};
