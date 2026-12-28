import { UserRole } from "@prisma/client";
import { NextFunction, Request, Response } from "express";
import { HttpError } from "../utils/http-error";
import { verifyAccessToken } from "../utils/jwt";

declare global {
  namespace Express {
    interface Request {
      userId?: string;
      userRole?: UserRole;
    }
  }
}

const authenticate = (request: Request) => {
  const authorization = request.header("authorization");
  if (!authorization?.startsWith("Bearer ")) {
    throw new HttpError(401, "Authentication required");
  }
  const identity = verifyAccessToken(authorization.slice(7));
  request.userId = identity.userId;
  request.userRole = identity.role;
};

export const requireAuth = (
  request: Request,
  _response: Response,
  next: NextFunction,
) => {
  try {
    authenticate(request);
    return next();
  } catch {
    return next(new HttpError(401, "Invalid or expired access token"));
  }
};

export const requireAdmin = (
  request: Request,
  _response: Response,
  next: NextFunction,
) => {
  try {
    authenticate(request);
    if (request.userRole !== UserRole.ADMIN) {
      return next(new HttpError(403, "Admin access required"));
    }
    return next();
  } catch (error) {
    return next(
      error instanceof HttpError && error.statusCode === 401
        ? error
        : new HttpError(401, "Invalid or expired access token"),
    );
  }
};
