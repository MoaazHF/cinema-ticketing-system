# Task 3, Part (d) — Functions (Mostafa)

## Files Added
- [Task3_Mostafa_PartD_Functions.sql](./Task3_Mostafa_PartD_Functions.sql) — Creates the three `USER1`-owned PL/SQL functions on `FREEPDB1`.
- [Task3_Mostafa_PartD_Tests.sql](./Task3_Mostafa_PartD_Tests.sql) — Runs `SELECT ... FROM dual;` test queries against Sama's seed data, including nothing-matches cases and a rollback-safe tie-break test.

## What Each Function Does
1. `FN_AVG_PRICE_BY_GENRE(p_genre MOVIES.Genre%TYPE) RETURN NUMBER`
   - Joins `TICKETS` to `MOVIES` on `MovieID`, excludes `Status = 'CANCELLED'`, and returns `NVL(AVG(t.Price), 0)` for the given genre.
   - Returns `0` when no non-cancelled tickets match.
2. `FN_CUSTOMER_TOTAL_SPENDING(p_customer_id CUSTOMERS.CustomerID%TYPE) RETURN NUMBER`
   - Sums `TICKETS.Price` for `p_customer_id`, excluding `Status = 'CANCELLED'`, using `NVL(SUM(t.Price), 0)`.
   - Returns `0` when the customer has no non-cancelled tickets or does not exist.
3. `FN_MOST_WATCHED_MOVIE RETURN VARCHAR2`
   - Joins `TICKETS` to `MOVIES`, excludes `Status = 'CANCELLED'`, groups by `MovieID` and `Title`, orders by `COUNT(*) DESC, m.MovieID ASC`, and uses `FETCH FIRST 1 ROW ONLY`.
   - Ties resolve to the smallest `MovieID`.
   - Catches `NO_DATA_FOUND` and returns `NULL` if there are no non-cancelled tickets.

## Assumptions
- All statements are executed by `USER1` connected to pluggable database `FREEPDB1` (local user, no `C##` prefix).
- Table and column names match Sama's pushed scripts (`MOVIES`, `CUSTOMERS`, `TICKETS`, `MovieID`, `Title`, `Genre`, `CustomerID`, `Price`, `Status`).
- Genre matching in `FN_AVG_PRICE_BY_GENRE` uses `UPPER(m.Genre) = UPPER(p_genre)` so genre filters are case-insensitive.
- `FN_MOST_WATCHED_MOVIE` returns `NULL` when `TICKETS` contains no non-cancelled rows.
- Every statement has a `-- Run by: USER1 ...` comment above it and never places a comment after `;` on the same line (preventing `ORA-03405` on Oracle 23ai/26ai).

## Run Order
1. Mariam — Task 1, steps 1 to 3: `SQL/Task1_Mariam_PartA(1).sql`
2. Sama — Task 2 (tables, grants, seed data, USER2 inserts): `SQL/Sama_Task2_USER1(2).sql` and `SQL/Sama_Task2_USER2(3).sql`
3. Mariam — Task 1 verification and Part (c): `SQL/Task1_Mariam_Verification(4).sql` and `SQL/Task1_Mariam_PartC(5).sql`
4. **Mostafa — Task 3, Part (d) (this task)**:
   1. `SQL/Task3_Mostafa_PartD_Functions.sql`
   2. `SQL/Task3_Mostafa_PartD_Tests.sql`
5. Marwan — Task 4, Part (e) procedure: `SQL/Task4_Marwan_PartE_PART_1(SELL_TICKETS).sql` and `SQL/Task4_Marwan_PartE_PART_2(GRANTING AUTH).sql`
6. Moaaz — Task 5 report and extra query
7. Hazem — Task 6 views and trigger: `SQL/Hazem_Task6.sql`
8. Nagham — Task 7 blocking and deadlock

## Execution Output & Screenshots
> **Not executed in this environment:** No local Oracle Database (`FREEPDB1`), SQL\*Plus, or SQLcl instance is installed on this machine, so the scripts have not been run against a live database yet.

Run `Task3_Mostafa_PartD_Functions.sql` and `Task3_Mostafa_PartD_Tests.sql` as `USER1` on `FREEPDB1` and capture screenshots for each statement:

| Test Statement | Expected Result (on Sama's seed data) | Screenshot |
| --- | --- | --- |
| `FN_AVG_PRICE_BY_GENRE('Sci-Fi')` | `150` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_AVG_PRICE_BY_GENRE('Romance')` | `120` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_AVG_PRICE_BY_GENRE('Drama')` | `0` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_AVG_PRICE_BY_GENRE('Comedy')` | `0` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_CUSTOMER_TOTAL_SPENDING(1)` | `150` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_CUSTOMER_TOTAL_SPENDING(4)` | `100` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_CUSTOMER_TOTAL_SPENDING(5)` | `0` (Ticket 5 is `CANCELLED`) | `[SCREENSHOT PLACEHOLDER]` |
| `FN_CUSTOMER_TOTAL_SPENDING(999)` | `0` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_MOST_WATCHED_MOVIE()` | `Inception` | `[SCREENSHOT PLACEHOLDER]` |
| `FN_MOST_WATCHED_MOVIE()` (tie-break demo + `ROLLBACK`) | `Titanic` (MovieID 2 < MovieID 3, both 3 tickets) | `[SCREENSHOT PLACEHOLDER]` |
