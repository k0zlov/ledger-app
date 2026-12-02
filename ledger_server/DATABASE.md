# Ledger database conventions

All five tables use Serverpod integer IDs and required UUID references to
`serverpod_auth_core_user.id`. Account and category references use ID-only
foreign keys. Every foreign key added by Ledger uses `ON DELETE RESTRICT`.
Archive referenced accounts and categories during normal product use.

For eventual user deletion, use an explicit, authorized Serverpod database
transaction. Delete the user's transactions and budgets, then settings, accounts,
and categories, then use the existing Serverpod AuthUser deletion operation in
the same transaction. If a restricted reference remains, roll back the operation
and investigate the reference. Existing auth-managed deletion rules apply once
the Ledger references are gone.

## Service-layer rules

Serverpod 4.1.2 model definitions generate foreign keys, nullability, defaults,
and unique indexes. Validate the following in the service layer, in the same
database transaction as the corresponding write where related rows are involved.

- Derive ownership from the authenticated session. Match the owner of every
  referenced account and category to the record owner. Keep ownership and
  category type stable once referenced, or revalidate affected records.
- Require a strictly positive transaction amount. Income and expense require a
  category of the matching type and a null destination. A transfer requires a
  different destination account and a null category. Store it as one row.
- Compute account balances from the initial balance and transaction history.
  Apply transfers to both accounts and exclude them from income, expenses,
  cash flow, and budgets.
- Require positive budget amounts and years, a month from 1 to 12, and a category
  of type `expense`. The database enforces uniqueness for each user, category,
  year, and month.
- Create one settings row during user initialization. The unique index enforces
  at most one row per user. Changing `currency` changes display throughout
  the app without converting or updating any stored amounts.
- Write monetary values as integers with two decimal places of scale
  (`125.50` is stored as `12550`). Allow negative initial balances. Use
  stable string icon identifiers and uppercase `#RRGGBB` colors.
- Write system timestamps in UTC. Store selected transaction dates as
  `DateTime.utc(year, month, day)` using the selected calendar components.
  Update `updatedAt` on writes. Use the stored UTC calendar components when
  displaying a transaction date.

## Account and category writes

Account edits, archives, and restores acquire `FOR UPDATE` on the owned account
row in a `READ COMMITTED` transaction. Archiving calculates the balance after
acquiring the lock and holds it through commit. Balance reads combine account
rows and grouped transaction movements in one snapshot. Transaction amounts and
opening balances use integer arithmetic.

Category writes and default seeding serialize per user with `FOR NO KEY UPDATE`
on the owning auth row in a `READ COMMITTED` transaction. The active-name check
uses the trimmed, lowercase name within that user's category type. Any future
category writer must take the same lock and apply the same check. This is a
service-level guarantee, so direct database writes can bypass it.

## Transaction writes and dates

Transaction writes use `READ COMMITTED`. An edit or delete first locks the owned
transaction row with `FOR UPDATE`. All writes then lock the union of prior and
resulting account rows with `FOR UPDATE` in ascending ID order, followed by the
union of prior and resulting category rows with `FOR SHARE` in ascending ID
order. Account archiving reads balances without locking transaction rows, and
category writers acquire the auth-user lock before category writes. Transaction
writes never acquire that category-writer lock. This ordering lets a write
finish before an archive, or observe the committed archive before validating.

Under those locks, the transaction service rejects new archived references and
compares signed before-and-after contributions per account. A retained archived
account may keep its contribution, and a retained archived category must still
match the transaction type. Keep existing references readable after a category
is archived.

Serverpod serializes `DateTime` values as UTC instants. Clients should encode a
selected calendar day as `DateTime.utc(year, month, day)` before sending
transaction dates and filter bounds. The service normalizes the received date
components to UTC midnight. End-date filters include the full selected day.

## Budget writes and reporting

Budget creation locks the owned expense category with `FOR SHARE` in the same
`READ COMMITTED` transaction as the insert. Category archival takes a conflicting
row lock during its update, so creation either precedes the archive or sees it
and rejects the new reference. PostgreSQL's existing owner/category/year/month
unique index arbitrates concurrent inserts. Amount updates and deletions first
lock the owned budget row with `FOR UPDATE`. They leave category references
unchanged, so an archived category remains valid on an existing budget.

Budget reads use `REPEATABLE READ` so budget limits, category details, spending
totals, and the breakdown come from one snapshot. Monthly spending groups
expenses by category in PostgreSQL over the half-open UTC month. Budget usage
uses budgeted spending, and category share uses total expenses as its denominator.

## Dashboard and Analytics reporting

Each overview uses one `REPEATABLE READ` transaction for all dependent reads.
The reporting queries group owned income and expenses by UTC calendar month in
PostgreSQL across six consecutive months. The service fills missing months with
zeros and uses the last point for the selected-month summary. A selected account
filters the grouped series and the expense breakdown by `accountId` after an
ownership check. Archived accounts and categories remain available for history.

The Dashboard uses the account balance service over all owned accounts for its
current balance, independent of the selected month. Transfers affect both
accounts and cancel in the total, and are excluded from cash flow and spending
statistics. One selected-month expense aggregation supplies the breakdown and
budget preview spending, and recent transactions are limited in PostgreSQL
before batch loading their related records.
