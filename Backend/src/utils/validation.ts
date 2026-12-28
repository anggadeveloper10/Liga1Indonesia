import { Request } from "express";
import { z } from "zod";
import { HttpError } from "./http-error";

export const parseInput = <T extends z.ZodType>(
  schema: T,
  value: unknown,
): z.infer<T> => {
  const result = schema.safeParse(value);
  if (!result.success) {
    throw new HttpError(400, result.error.issues[0]?.message ?? "Invalid input");
  }
  return result.data;
};

export const parsePagination = (request: Request) => {
  const result = z
    .object({
      page: z.coerce.number().int().min(1).default(1),
      limit: z.coerce.number().int().min(1).max(100).default(20),
    })
    .safeParse(request.query);
  if (!result.success) {
    throw new HttpError(400, "page must be positive and limit must be between 1 and 100");
  }
  return {
    ...result.data,
    skip: (result.data.page - 1) * result.data.limit,
  };
};

export const parseUuid = (value: string, label = "id"): string => {
  const result = z.string().uuid().safeParse(value);
  if (!result.success) {
    throw new HttpError(400, `${label} must be a valid UUID`);
  }
  return result.data;
};
