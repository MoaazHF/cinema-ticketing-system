# Tasks: Fix `Full Project/`

Verification runs in a throwaway Oracle container, never in `oracle26ai`.

## Phase 1: Scripts and data

- [x] **Task 1: Make `USER1.sql` a clean setup script** (b, d, f, g, h, k) - size S
  - Files: `USER1.sql`, `USER1_TESTS.sql` (new). Depends on: none
  - [x] No blank lines inside `CREATE TABLE TICKETS` or the part (g) query
  - [x] Trigger is created right after the tables, before any ticket exists
  - [x] Report block has `IF / ELSIF / ELSE`
  - [x] Part (d) tests come from Mostafa's file, including the tie-break test
  - [x] All tests, the report, query (g) and view SELECTs are in `USER1_TESTS.sql`, without duplicates
  - Verify: files 1-3 run in SQL*Plus default settings with 0 `ORA-`/`SP2-` errors

- [ ] **Task 2: Fix data and tests in `USER2.sql`** (a, b, e, k) - size S
  - Files: `USER2.sql`. Depends on: 1
  - [ ] Tickets cover at least 4 movies and all 3 statuses; show `2026-12-05 18:00` of movie 1 is full (2 seats)
  - [ ] The successful sale is Joker (5) to customer 1, and the trigger demo leaves prices, customers and
    cancelled status unchanged: `USER1_TESTS.sql` expects these values
  - [ ] SELL_TICKET: 1 success, then -20001, -20002, -20003 each raised once
  - [ ] Log shows INSERT and UPDATE rows; `GRANT SELECT ON USER1.MOVIES TO MANAGER_USER` succeeds
  - Verify: run files 1-4; only the 3 expected errors appear

### Checkpoint 1
- [ ] `USER1_TESTS.sql` gives non-zero function results, all 3 report labels, filled views
- [ ] You review the changes

## Phase 2: Missing demonstrations

- [ ] **Task 3: Add `VERIFY_PRIVILEGES.sql`** (a, c) - size XS
  - Files: `VERIFY_PRIVILEGES.sql` (new). Depends on: 2
  - [ ] Sections for DBA, Manager, User 1, User 2, copied from Mariam's file
  - [ ] Output shows ADMIN_OPTION = YES (User 1) and GRANTABLE = YES (User 2 on MOVIES)
  - [ ] User 2 `ACCOUNT_STATUS` = OPEN
  - Verify: run each section as its user; every query returns rows

- [ ] **Task 4: Add `BLOCKING_DEADLOCK.sql`** (i, j) - size S
  - Files: `BLOCKING_DEADLOCK.sql` (new), `USER2.sql` (remove old i/j). Depends on: 2
  - [ ] Every step numbered and labelled Session A (User 1), B (User 2) or C (Manager)
  - [ ] Session C query shows BLOCKER and WAITING with SID, SERIAL#, EVENT, BLOCKING_SESSION; then A commits and B completes
  - [ ] No hard-coded ticket ID; every UPDATE reports 1 row
  - [ ] Deadlock ends with ROLLBACK in both sessions
  - Verify: live run with 3 sessions shows `enq: TX - row lock contention` and ORA-00060

## Phase 3: Final proof

- [ ] **Task 5: Full clean run** (all parts) - size XS
  - Files: none. Depends on: 3, 4
  - [ ] All 7 files run in order on an empty database with only expected errors
  - [ ] Each part (a)-(k) checked against the assignment text
  - Verify: part-by-part checklist with actual output

- [ ] **Task 6: Save the evidence** (all parts) - size S
  - Files: `Full Project/output/` (new). Depends on: 5 and open question 1
  - [ ] Output saved for every part (a)-(k)
  - [ ] You: screenshots of the 3 sessions for (i) and (j)
  - Verify: no part without an output

### Checkpoint 2
- [ ] You run it once in your own client before submission
