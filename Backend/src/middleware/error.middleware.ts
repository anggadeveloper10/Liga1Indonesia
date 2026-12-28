import { Prisma } from "@prisma/client";
import { ErrorRequestHandler, RequestHandler } from "express";
import { ZodError } from "zod";
import { HttpError } from "../utils/http-error";

export const notFoundHandler: RequestHandler = (_request, response) => {
  response.status(404).json({
    error: { message: "Route not found" },
  });
};

export const errorHandler: ErrorRequestHandler = (
  error: unknown,
  _request,
  response,
  _next,
) => {
  if (error instanceof HttpError) {
    response.status(error.statusCode).json({ error: { message: error.message } });
    return;
  }

  if (error instanceof ZodError) {
    response.status(400).json({
      error: { message: error.issues[0]?.message ?? "Invalid input" },
    });
    return;
  }

  if (error instanceof Prisma.PrismaClientKnownRequestError) {
    if (error.code === "P2025") {
      response.status(404).json({ error: { message: "Resource not found" } });
      return;
    }
    if (error.code === "P2002") {
      response.status(409).json({ error: { message: "Resource already exists" } });
      return;
    }
  }

  console.error(error);
  response.status(500).json({
    error: { message: "Internal server error" },
  });
};
