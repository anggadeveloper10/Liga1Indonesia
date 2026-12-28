ALTER TABLE "Match" ADD COLUMN "sourceKey" TEXT;
ALTER TABLE "Match" ADD COLUMN "kickoffTimeKnown" BOOLEAN NOT NULL DEFAULT true;

CREATE UNIQUE INDEX "Match_sourceKey_key" ON "Match"("sourceKey");
