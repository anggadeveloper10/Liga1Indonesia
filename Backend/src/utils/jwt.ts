import jwt, { SignOptions } from "jsonwebtoken";
import { UserRole } from "@prisma/client";
import { env } from "../config/env";

export const createAccessToken = (
  userId: string,
  role: UserRole = UserRole.USER,
): string =>
  jwt.sign({ sub: userId, role }, env.JWT_SECRET, {
    expiresIn: env.JWT_EXPIRES_IN as SignOptions["expiresIn"],
  });

export const verifyAccessToken = (
  token: string,
): { userId: string; role: UserRole } => {
  const payload = jwt.verify(token, env.JWT_SECRET);
  if (typeof payload === "string" || typeof payload.sub !== "string") {
    throw new Error("Invalid token subject");
  }
  const role =
    payload.role === UserRole.ADMIN ? UserRole.ADMIN : UserRole.USER;
  if (payload.role !== undefined && payload.role !== role) {
    throw new Error("Invalid token role");
  }
  return { userId: payload.sub, role };
};
