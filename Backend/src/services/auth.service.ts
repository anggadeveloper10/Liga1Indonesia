import bcrypt from "bcryptjs";
import { UserRole } from "@prisma/client";
import { prisma } from "../providers/prisma.provider";
import { HttpError } from "../utils/http-error";
import { createAccessToken } from "../utils/jwt";

const publicUser = (user: {
  id: string;
  name: string;
  email: string;
  role: UserRole;
}) => ({
  id: user.id,
  name: user.name,
  email: user.email,
  role: user.role,
});

export const register = async (input: {
  name: string;
  email: string;
  password: string;
}) => {
  const existingUser = await prisma.user.findUnique({
    where: { email: input.email },
    select: { id: true },
  });
  if (existingUser) throw new HttpError(409, "Email is already registered");

  const passwordHash = await bcrypt.hash(input.password, 12);
  const user = await prisma.user.create({
    data: {
      name: input.name,
      email: input.email,
      passwordHash,
      fantasyTeam: { create: {} },
    },
  });

  return {
    user: publicUser(user),
    accessToken: createAccessToken(user.id, user.role),
  };
};

const authenticate = async (
  input: { email: string; password: string },
  requiredRole?: UserRole,
) => {
  const user = await prisma.user.findUnique({ where: { email: input.email } });
  if (
    !user ||
    (requiredRole && user.role !== requiredRole) ||
    !(await bcrypt.compare(input.password, user.passwordHash))
  ) {
    throw new HttpError(401, "Email or password is incorrect");
  }
  return {
    user: publicUser(user),
    accessToken: createAccessToken(user.id, user.role),
  };
};

export const login = (input: { email: string; password: string }) =>
  authenticate(input);

export const loginAdmin = (input: { email: string; password: string }) =>
  authenticate(input, UserRole.ADMIN);

export const getCurrentUser = async (userId: string) => {
  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: { id: true, name: true, email: true, role: true, createdAt: true },
  });
  if (!user) throw new HttpError(401, "User account no longer exists");
  return user;
};
