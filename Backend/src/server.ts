import "dotenv/config";
import { app } from "./app";
import { env } from "./config/env";
import { prisma } from "./providers/prisma.provider";

const server = app.listen(env.PORT, () => {
  console.log(`Liga Indonesia API listening on port ${env.PORT}`);
});

const shutdown = (signal: string) => {
  console.log(`${signal} received; shutting down`);
  server.close((error) => {
    if (error) {
      console.error("HTTP server shutdown failed", error);
      process.exitCode = 1;
    }
    void prisma.$disconnect().finally(() => process.exit());
  });
};

process.on("SIGINT", () => shutdown("SIGINT"));
process.on("SIGTERM", () => shutdown("SIGTERM"));
