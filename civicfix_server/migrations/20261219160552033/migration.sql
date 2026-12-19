BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "complaints" (
    "id" bigserial PRIMARY KEY,
    "type" text NOT NULL,
    "description" text NOT NULL,
    "photoUrl" text,
    "lat" double precision NOT NULL,
    "lng" double precision NOT NULL,
    "area" text,
    "department" text,
    "status" text NOT NULL,
    "team" text,
    "priority" text,
    "riskScore" bigint,
    "affectedPeople" bigint,
    "reportsCount" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "complaint_type_idx" ON "complaints" USING btree ("type");
CREATE INDEX "complaint_created_idx" ON "complaints" USING btree ("createdAt");


--
-- MIGRATION VERSION FOR civicfix
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('civicfix', '20261219160552033', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219160552033', "timestamp" = now();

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
