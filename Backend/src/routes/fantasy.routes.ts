import { Router } from "express";
import * as fantasyController from "../controllers/fantasy.controller";
import { requireAuth } from "../middleware/auth.middleware";
import { asyncHandler } from "../utils/async-handler";

export const fantasyRouter = Router();

fantasyRouter.use(requireAuth);
fantasyRouter.get("/team", asyncHandler(fantasyController.getTeam));
fantasyRouter.put("/team", asyncHandler(fantasyController.updateTeam));
fantasyRouter.get("/leagues", asyncHandler(fantasyController.leagues));
fantasyRouter.post("/leagues", asyncHandler(fantasyController.createLeague));
fantasyRouter.post("/leagues/:id/join", asyncHandler(fantasyController.joinLeague));
