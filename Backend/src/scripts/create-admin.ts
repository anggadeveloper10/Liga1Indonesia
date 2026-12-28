import "dotenv/config";
import bcrypt from "bcryptjs";
import { UserRole } from "@prisma/client";
import { z } from "zod";
import { prisma } from "../providers/prisma.provider";

const adminSchema = z.object({
  ADMIN_EMAIL: z.string().email().transform((email) => email.toLowerCase()),
  ADMIN_NAME: z.string().trim().min(2).max(80).default("Administrator"),
  ADMIN_PASSWORD: z.string().min(12).max(72),
});

const main = async () => {
  const input = adminSchema.safeParse(process.env);
  if (!input.success) {
    throw new Error(
      "Set ADMIN_EMAIL, optional ADMIN_NAME, and ADMIN_PASSWORD (12-72 characters) in the environment.",
    );
  }

  const { ADMIN_EMAIL, ADMIN_NAME, ADMIN_PASSWORD } = input.data;
  const passwordHash = await bcrypt.hash(ADMIN_PASSWORD, 12);
  const admin = await prisma.user.upsert({
    where: { email: ADMIN_EMAIL },
    create: {
      email: ADMIN_EMAIL,
      name: ADMIN_NAME,
      passwordHash,
      role: UserRole.ADMIN,
    },
    update: {
      name: ADMIN_NAME,
      passwordHash,
      role: UserRole.ADMIN,
    },
    select: { email: true },
  });
  console.log(`Admin account ${admin.email} is ready.`);
};

void main()
  .catch((error: unknown) => {
    if (error instanceof Error && error.message.startsWith("Set ADMIN_EMAIL")) {
      console.error(error.message);
    } else {
      console.error("Failed to create admin account", error);
    }
    process.exitCode = 1;
  })
  .finally(() => prisma.$disconnect());
