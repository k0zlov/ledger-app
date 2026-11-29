BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "accounts" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "name" text NOT NULL,
    "type" text NOT NULL,
    "initialBalance" bigint NOT NULL DEFAULT 0,
    "icon" text NOT NULL,
    "color" text NOT NULL,
    "isArchived" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "accounts_user_idx" ON "accounts" USING btree ("authUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "budgets" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "categoryId" bigint NOT NULL,
    "amount" bigint NOT NULL,
    "month" bigint NOT NULL,
    "year" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "budgets_user_category_year_month_uidx" ON "budgets" USING btree ("authUserId", "categoryId", "year", "month");
CREATE INDEX "budgets_user_year_month_idx" ON "budgets" USING btree ("authUserId", "year", "month");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "categories" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "name" text NOT NULL,
    "type" text NOT NULL,
    "icon" text NOT NULL,
    "color" text NOT NULL,
    "isArchived" boolean NOT NULL DEFAULT false,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "categories_user_type_idx" ON "categories" USING btree ("authUserId", "type");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "transactions" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "accountId" bigint NOT NULL,
    "destinationAccountId" bigint,
    "categoryId" bigint,
    "type" text NOT NULL,
    "amount" bigint NOT NULL,
    "description" text,
    "date" timestamp without time zone NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "transactions_user_date_idx" ON "transactions" USING btree ("authUserId", "date");
CREATE INDEX "transactions_user_account_date_idx" ON "transactions" USING btree ("authUserId", "accountId", "date");
CREATE INDEX "transactions_user_destination_account_date_idx" ON "transactions" USING btree ("authUserId", "destinationAccountId", "date");
CREATE INDEX "transactions_user_category_date_idx" ON "transactions" USING btree ("authUserId", "categoryId", "date");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_settings" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "currency" text NOT NULL DEFAULT 'UAH'::text,
    "locale" text NOT NULL DEFAULT 'en'::text,
    "theme" text NOT NULL DEFAULT 'system'::text,
    "dateFormat" text NOT NULL DEFAULT 'dayMonthYear'::text,
    "budgetAlertsEnabled" boolean NOT NULL DEFAULT true,
    "monthlyReportsEnabled" boolean NOT NULL DEFAULT false,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "user_settings_user_uidx" ON "user_settings" USING btree ("authUserId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "accounts"
    ADD CONSTRAINT "accounts_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "budgets"
    ADD CONSTRAINT "budgets_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "budgets"
    ADD CONSTRAINT "budgets_fk_1"
    FOREIGN KEY("categoryId")
    REFERENCES "categories"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "categories"
    ADD CONSTRAINT "categories_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "transactions"
    ADD CONSTRAINT "transactions_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "transactions"
    ADD CONSTRAINT "transactions_fk_1"
    FOREIGN KEY("accountId")
    REFERENCES "accounts"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "transactions"
    ADD CONSTRAINT "transactions_fk_2"
    FOREIGN KEY("destinationAccountId")
    REFERENCES "accounts"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "transactions"
    ADD CONSTRAINT "transactions_fk_3"
    FOREIGN KEY("categoryId")
    REFERENCES "categories"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "user_settings"
    ADD CONSTRAINT "user_settings_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR ledger
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('ledger', '20261129123700087', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261129123700087', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261015164015382', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261015164015382', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260924105232991', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260924105232991', "timestamp" = now();


COMMIT;
