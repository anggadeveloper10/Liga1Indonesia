ALTER TABLE "Competition" ADD COLUMN "externalId" INTEGER;
ALTER TABLE "Club" ADD COLUMN "externalId" INTEGER;
ALTER TABLE "Player" ADD COLUMN "externalId" INTEGER;
ALTER TABLE "Match" ADD COLUMN "externalId" INTEGER;

CREATE UNIQUE INDEX "Competition_externalId_key" ON "Competition"("externalId");
CREATE UNIQUE INDEX "Club_externalId_key" ON "Club"("externalId");
CREATE UNIQUE INDEX "Player_externalId_key" ON "Player"("externalId");
CREATE UNIQUE INDEX "Match_externalId_key" ON "Match"("externalId");
