# Implementation Plan: Fix `Full Project/` for Project 12

## Overview
Object code is correct. Fix the demonstrations, sample data, run order and evidence so
every part (a)-(k) produces the required output on a clean Oracle database.

## Decisions
- **Delete blank lines inside SQL statements** rather than use `SET SQLBLANKLINES ON`:
  works in every client, not only SQL*Plus.
- **Move tests out of `USER1.sql`** into `USER1_TESTS.sql`: they need User 2's tickets first.
- **Move (i) and (j) out of `USER2.sql`** into `BLOCKING_DEADLOCK.sql`: they need 3 open
  sessions and can never work as a top-to-bottom script.
- **Reuse `SQL/Task1_Mariam_Verification(4).sql`** for the dictionary queries, not new ones.
- **Reuse Sama's 5 tickets** (`SQL/Sama_Task2_USER2(3).sql`), but take IDs from `tickets_seq`.
  The sold-out show is movie 1 at `2026-12-05 18:00`.
- **Reuse Mostafa's part (d) tests** (`SQL/Task3_Mostafa_PartD_Tests.sql`), renamed to the function
  names already in `USER1.sql`. Expected values are for the state after the whole of `USER2.sql`,
  including its one successful sale.
- **No logic changes** to tables, functions, procedure, views or trigger.
- **Target database: `cinemapdb`** (new, isolated). Run `SYS_DBA.sql` as `SYS` connected to
  `cinemapdb`, not as `cinema_admin`, which may not be able to grant on `SYS.V_$SESSION`.
- **No hard-coded ticket IDs.** Use `(SELECT MIN(TicketID) FROM USER1.TICKETS)` instead of 27 and 49.
- **One small report fix:** add the `ELSE` branch that General Rules section 4 asks for.

## Target files and run order
1. `SYS_DBA.sql` - unchanged
2. `MANAGER.sql` - unchanged
3. `USER1.sql` - tables, trigger, data, grants, functions, procedure, views (no tests)
4. `USER2.sql` - inserts, procedure tests (e), trigger demo (k), GRANT OPTION use
5. `USER1_TESTS.sql` (new) - outputs for d, f, g, h
6. `VERIFY_PRIVILEGES.sql` (new) - dictionary output for a, lock status for c
7. `BLOCKING_DEADLOCK.sql` (new) - live demo for i, j

## Dependencies
Task 1 -> Task 2 -> Tasks 3 and 4 (independent of each other) -> Task 5 -> Task 6

## Risks
| Risk | Impact | Mitigation |
|---|---|---|
| Old users/tables already in your database | High: "already exists" errors, shifted ticket IDs | Final run in `cinemapdb`; if a run fails halfway, drop the 3 users and the role, then restart |
| Ticket ID differs from the one in the demo | High: 0 rows updated | Look the ID up with MIN(TicketID); check each UPDATE reports 1 row |
| Auto-commit on in the SQL client | High: no blocking, no deadlock | Note at top of the demo file: turn auto-commit off |
| Deadlock victim can be either session | Low | Note in the file: either session may get ORA-00060 |

## Open questions
1. Evidence format: screenshots in a document, or saved text output? Default: text output
   from a clean run, plus your own screenshots for (i) and (j).
2. Are there screenshots already that are not in the repo?
