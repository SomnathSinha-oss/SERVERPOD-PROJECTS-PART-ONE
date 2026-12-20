BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "spoofing_alerts" (
    "id" bigserial PRIMARY KEY,
    "vesselId" text NOT NULL,
    "detectedAt" timestamp without time zone NOT NULL,
    "severity" text NOT NULL,
    "reason" text NOT NULL,
    "calculatedSpeedKnots" double precision NOT NULL,
    "driftMeters" double precision NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL
);

-- Indexes
CREATE INDEX "spoofing_alerts_detected_at_idx" ON "spoofing_alerts" USING btree ("detectedAt");
CREATE INDEX "spoofing_alerts_vessel_idx" ON "spoofing_alerts" USING btree ("vesselId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "telemetry_points" (
    "id" bigserial PRIMARY KEY,
    "vesselId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "reportedSpeedKnots" double precision NOT NULL,
    "headingDegrees" double precision NOT NULL,
    "isSpoofed" boolean NOT NULL,
    "driftMeters" double precision NOT NULL
);

-- Indexes
CREATE INDEX "telemetry_points_vessel_timestamp_idx" ON "telemetry_points" USING btree ("vesselId", "timestamp");


--
-- MIGRATION VERSION FOR nav_shield
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('nav_shield', '20261212092017258', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261212092017258', "timestamp" = now();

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
