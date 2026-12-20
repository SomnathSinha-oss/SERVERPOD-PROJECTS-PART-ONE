BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "decks" (
    "id" bigserial PRIMARY KEY,
    "title" text NOT NULL,
    "description" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "flashcards" (
    "id" bigserial PRIMARY KEY,
    "deckId" bigint NOT NULL,
    "front" text NOT NULL,
    "back" text NOT NULL,
    "easeFactor" double precision NOT NULL DEFAULT 2.5,
    "intervalDays" bigint NOT NULL DEFAULT 0,
    "repetitions" bigint NOT NULL DEFAULT 0,
    "nextReviewAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "flashcard_deck_idx" ON "flashcards" USING btree ("deckId");
CREATE INDEX "flashcard_next_review_idx" ON "flashcards" USING btree ("nextReviewAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "review_logs" (
    "id" bigserial PRIMARY KEY,
    "flashcardId" bigint NOT NULL,
    "quality" bigint NOT NULL,
    "reviewedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "review_log_flashcard_idx" ON "review_logs" USING btree ("flashcardId");
CREATE INDEX "review_log_reviewed_at_idx" ON "review_logs" USING btree ("reviewedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_streaks" (
    "id" bigserial PRIMARY KEY,
    "currentStreak" bigint NOT NULL DEFAULT 0,
    "longestStreak" bigint NOT NULL DEFAULT 0,
    "lastStudyDate" timestamp without time zone,
    "totalReviews" bigint NOT NULL DEFAULT 0
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "flashcards"
    ADD CONSTRAINT "flashcards_fk_0"
    FOREIGN KEY("deckId")
    REFERENCES "decks"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "review_logs"
    ADD CONSTRAINT "review_logs_fk_0"
    FOREIGN KEY("flashcardId")
    REFERENCES "flashcards"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR recall_pod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('recall_pod', '20261213074416057', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261213074416057', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
