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
