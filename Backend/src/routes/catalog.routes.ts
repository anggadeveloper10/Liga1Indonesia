import { Router } from "express";
import * as catalogController from "../controllers/catalog.controller";
import { asyncHandler } from "../utils/async-handler";

export const catalogRouter = Router();

catalogRouter.get("/competitions", asyncHandler(catalogController.competitions));
catalogRouter.get("/clubs", asyncHandler(catalogController.clubs));
catalogRouter.get("/clubs/:id", asyncHandler(catalogController.club));
catalogRouter.get("/players", asyncHandler(catalogController.players));
catalogRouter.get("/players/:id", asyncHandler(catalogController.player));
catalogRouter.get("/matches", asyncHandler(catalogController.matches));
catalogRouter.get("/standings", asyncHandler(catalogController.standings));
catalogRouter.get("/news", asyncHandler(catalogController.news));
catalogRouter.get("/news/:id", asyncHandler(catalogController.newsArticle));
