import { Router } from "express";
import * as authController from "../controllers/auth.controller";
import { requireAdmin, requireAuth } from "../middleware/auth.middleware";
import { asyncHandler } from "../utils/async-handler";

export const authRouter = Router();

authRouter.post("/register", asyncHandler(authController.register));
authRouter.post("/login", asyncHandler(authController.login));
authRouter.post("/admin/login", asyncHandler(authController.adminLogin));
authRouter.get("/me", requireAuth, asyncHandler(authController.me));
authRouter.get(
  "/admin/me",
  requireAdmin,
  asyncHandler(authController.me),
);
