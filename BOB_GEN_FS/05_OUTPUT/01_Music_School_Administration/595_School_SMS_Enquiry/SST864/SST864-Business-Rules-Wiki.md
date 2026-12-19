# School SMS Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of
the School SMS Enquiry module (SST864, module S595) in plain business
language. It is intended for business stakeholders, system analysts,
testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code (SST864CL.CLP,
SST864.RPG, SST864FM.DSPF). Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

This is a read-only enquiry: it lists the SMS message batches sent or
scheduled to schools (the SMS history) within a date range, filtered by
school, status, mobile number, reference number and student/payer type, and
opens a per-message detail view (SST865) for a selected batch.

---

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

---

## 1. System Overview

| Property | Value |
|---|---|
| Module Name | School SMS Enquiry |
| Module No. | S595 |
| Primary Program | SST864 |
| Controller | SST864CL (bare CL wrapper -- no auth call; passes the store number) |
| Screen File | SST864FM |
| DDS Record Formats | SCRN1 (criteria + subfile control), SCRN2 (message batch subfile rows), SCRN3 (footer) |
| Primary Database Files | MKTSMHL2 (SMS history list, type 'SCH'), MKTSMD (SMS message detail) |
| Reference Files | MENUCTL, MENUPRF (internal user number), SCHUALL1 (user authorised schools), TBLSTR (store names) |
| Business Area | Music School Administration -- SMS / Enquiry |

---

## 2. How to Access This Module

The staged controller SST864CL is a bare wrapper: it declares a store
number and calls SST864 with it; it contains no authorisation call. Within
the program, the internal user number is resolved from the user profile via
MENUPRF (zero when the user is unregistered), the default school comes from
the user's authorised-school file (SCHUALL1), and the listing is further
restricted to schools the user is authorised for (SCHUALL1 chain on user +
message store, amendment 290212). Access is otherwise enforced by the
calling menu and IBM i object authority.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in
SST864-User-Stories.md.

- **US-001:** See the SMS message batches for my default school
- **US-002:** Filter the list by school, status, mobile, reference and type
- **US-003:** See only schools and batches I am authorised for
- **US-004:** Open the detail of a selected message batch
- **US-005:** Return to the menu without changing anything

---

## 4. Business Rules

### BR-001: Bare Controller -- No Auth Call

**Rule:** The staged CL wrapper (SST864CL) only passes the store number to
SST864; it contains no SGM580 or other authorisation call. User-level
restrictions are enforced in-program (SCHUALL1 school authority, BR-004) and
by the calling menu and object authority.

Source: SST864CL.CLP (single CALL statement).

### BR-002: School Defaults and Search

**Rule:** If a store number is passed in, it is used as the enquiry school;
otherwise the user's default school is looked up from the authorised-school
file (SCHUALL1, key = internal user number) and zero is used when the user
is unregistered. The store number, when non-zero, must exist in the store
table (ERR,2). Cmd 02 opens the school search popup (SGM526), which
returns an authorised school number.

Source: SST864.RPG initialisation (MENUPRF, SCHUALL1 chains; TBLSTR chain;
SGM526 call).

### BR-003: Send-Date Window Defaults

**Rule:** The enquiry window defaults to today (both dates). If the history
file has no records at all, the window collapses to the last send date found
in the file. An entered date must be non-zero (ERR,4/6), a valid DD/MM/YYYY
date (ERR,5/7 via SGM525), within the valid year range (DAT506), and the
window must run forward: from <= to (ERR,8).

Source: SST864.RPG initialisation (READP MKTSMHL2; DATE10; DAT507) and
SCR01 date validation block.

### BR-004: Listing Is Restricted to the User's Authorised Schools

**Rule:** Every candidate batch is checked against the user's
authorised-school file (SCHUALL1, key = internal user number + message
store number); batches for schools the user is not authorised for are
excluded (amendment 290212). An earlier SGM527-based check is commented out
(16050C) and replaced by this file check. When a specific school is entered
(non-zero), only that school's batches are listed; a school of zero means
"all authorised schools".

Source: SST864.RPG LDSFLE (29022 KEYSTR chain on SCHUALL1; 16050C commented
SGM527 block).

### BR-005: Batch-Level Filtering

**Rule:** Batches (MKTSMH rows, type 'SCH') are listed only when: the send
date is within the window (and not beyond the last known send date), the
status matches the entered status filter (when given), and the store
matches the entered school (when given). Status entered as '?' or blank is
treated as "all"; a specific status is table-validated (TBLF03/TBLF04 on
'SMHSTS') and an invalid status is rejected (ERR,1).

Source: SST864.RPG LDSFLE filters and SCR01 status validation (TBLF03 /
TBLF04 'SMHSTS').

### BR-006: Detail-Level Matching by Mobile / Reference

**Rule:** Within each batch, the individual message details (MKTSMD) are
matched against the optional criteria: a entered mobile number must equal
the detail's mobile (amendment 270910; skip rules per 021110 when mobile#
or student# differs), and an entered reference number must equal the
detail's reference number. Only batches with at least one matching detail
are shown.

Source: SST864.RPG LDSFLE (MKTSMD SETLL; 27090 / 02110C match tests).

### BR-007: Student / Payer Type Filter (260912)

**Rule:** An optional student/payer type (single character, table-validated
against 'STTYPE'; invalid value rejected with ERR,9) filters the details:
type '1' keeps only details whose source is 'C' (student), type '0' keeps
only details whose source is not 'C'. The business labels for the type
codes come from the STTYPE table, which is not staged.

Source: SST864.RPG SCR01 WTTYPE validation (TBLF03/TBLF04 'STTYPE');
LDSFLE 26092 SMDSRC tests.

### BR-008: Rows Show Batch Summary Fields

**Rule:** Each list row shows: store number, message text (first 38
characters of the batch text, which was extended from 160 to 459 in
amendment 020810), scheduled send date, detail reference number, and batch
status. The mobile number column exists on the screen (amendment 270910)
but is not populated by the current code, and the earlier "send by" name
field is commented out.

Source: SST864.RPG LDSFLE row build; SST864FM.DSPF SCRN2 (YMDTEL, commented
MOVEL lines).

### BR-009: Paged Listing

**Rule:** The list is paged, 12 rows per page (page size set to 12 in
amendment 270910, replacing 9999), with roll-up (Cmd 04 key) and roll-down
loading additional pages in send-date order.

Source: SST864.RPG (SCRNSZ = 12; 03/N71 -> LDSFLE; RCNT page limit).

### BR-010: Row Selection Opens the Detail Program

**Rule:** Marking a row 'I' opens the per-batch detail view SST865 with the
batch number; the selection mark is cleared after the call. No other
actions are possible on a row -- the module is read-only.

Source: SST864.RPG READC loop (SEL = 'I' -> CALL SST865).

### BR-011: Teachers Are Included in the Enquiry (170320)

**Rule:** Per amendment 170320, messages involving teachers are included in
this enquiry (the earlier detail matching that excluded non-student
sources was superseded by the 260912/270910 matching rules described in
BR-006/BR-007).

Source: SST864.RPG header amendment 170320 and LDSFLE match block.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Menu passes store number] --> B[SST864CL calls SST864]
    B --> C[Resolve user, default school, date window]
    C --> D[Screen 1: criteria entry]
    D --> E{Criteria valid}
    E -->|no| D
    E -->|yes| F[Load page from SMS history]
    F --> G[Filter by school, status, date, user authority]
    G --> H[Match details by mobile, reference, type]
    H --> I{More pages requested}
    I -->|yes| F
    I -->|no| J[Rows displayed]
    J --> K{Row marked I}
    K -->|yes| L[SST865 detail view]
    L --> J
    J -->|Cmd 01| M[Return to menu]
```

---

## 6. Validation Rules

| # | Rule | Error |
|---|---|---|
| V1 | Entered status is a valid status code | ERR,1 |
| V2 | Store number valid when entered | ERR,2 |
| V3 | Send date from entered | ERR,4 |
| V4 | Send date from valid DD/MM/YYYY | ERR,5 |
| V5 | Send date to entered | ERR,6 |
| V6 | Send date to valid DD/MM/YYYY | ERR,7 |
| V7 | Send date from <= send date to | ERR,8 |
| V8 | Student/payer type valid when entered | ERR,9 |
| V9 | Year range check on both dates (DAT506) | re-latch (no text) |

Note: ERR,3 ("not authorised to access this school") and ERR,10 ("school
number must not be blank") are defined in the source but are currently
raised from commented-out code paths (16050C); they are inactive in the
current build.

---

## 7. Data Entities

### SMS History Batch (MKTSMH, logical L2)
| Field | Type | Description |
|---|---|---|
| Type | alpha(3) | 'SCH' = school SMS (filtered) |
| Batch number (SMHBCH) | numeric(8) | Row key for the detail view |
| Store number (SMHSTR) | numeric(3) | School the batch belongs to |
| Message text (SMHTXT) | alpha(459) | Batch message text (first 38 shown) |
| Scheduled send date (SMHSSD) | date(8) | Window filter; YMD internal |
| Status (SMHSTS) | alpha(1) | Batch status (SMHSTS table) |

### SMS Message Detail (MKTSMD)
| Field | Type | Description |
|---|---|---|
| Batch number (SMHBCH) | numeric(8) | Key (first part) |
| Reference (SMDREF) | numeric(8) | Detail reference (student# or other ref) |
| Mobile (SMDTEL) | alpha(20) | Mobile the message went to |
| Source (SMDSRC) | alpha(1) | 'C' = student (student/payer type filter) |

### Authorised Schools (SCHUALL1)
| Field | Type | Description |
|---|---|---|
| User number (INUSR#) | numeric(5) | Key (first part) |
| Store number (SMHSTR/STRNUM) | numeric(3) | Key (second part) / default store |
| Default store (STRNUM) | numeric(3) | User's default school when no store passed |

### User Profile (MENUPRF)
Maps the user profile to the internal user number (INUSR#); zero when the
user is not registered.

### Store Table (TBLSTR)
Store number -> store name; validates the entered school and supplies the
name display.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SGM526 | School search popup (Cmd 02) |
| SST865 | Per-batch detail view ('I' selection) |
| TBLF03 | Look up a table value (SMHSTS / STTYPE) |
| TBLF04 | Validate a table value (SMHSTS / STTYPE) |
| DATE10 | System date with century |
| DAT507 | Date format conversion (DMY/YMD) |
| SGM525 | DD/MM/YYYY date validity |
| DAT506 | Year range validity |

### Database Files Used

Read: SST864FM, MENUCTL, MENUPRF, SCHUALL1, TBLSTR, MKTSMHL2, MKTSMD.
Write: none (read-only module).

---

## 9. Security and Authorization

- No auth call in the staged CL wrapper; menu + object authority apply.
- In-program school authority: SCHUALL1 chain (user + store) excludes
  batches for unauthorised schools (290212). The older SGM527 check is
  commented out (16050C).
- The internal user number comes from MENUPRF; unregistered users (zero)
  have no default school and no SCHUALL1 rows, so their listing is empty.
- Read-only: no write operations anywhere in the module.

---

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 01 | Status is invalid. |
| 02 | School number must be valid school number. |
| 03 | You are not authorised to access this school. (inactive -- commented code path) |
| 04 | Schedule Send Date from must not be blank ! |
| 05 | Schedule Send Date from must be in DD/MM/YYYY format. |
| 06 | Schedule Send Date to m must not be blank ! |
| 07 | Schedule Send Date to must be in DD/MM/YYYY format. |
| 08 | Send Date from must be <= Send Date to. |
| 09 | Student/Payer type does not exist. |
| 10 | School number must not be blank. (inactive -- commented code path) |

---

## 11. Known Gaps and Business Risks

- SST865 (detail view), SGM526 (school search) are not staged; their
  internal behaviour is "Unable to determine from source code."
- The STTYPE and SMHSTS tables (status/type code meanings) are not staged;
  only the code-level filter effects are documented.
- The mobile# column (YMDTEL) is declared on the screen but never populated
  by the current code (amendment 270910 introduced it; the MOVEL is
  commented out) -- the column displays blank.
- The menu option that invokes SST864CL, and whether a store number is
  actually passed by the menu, is not part of the staged source.
- The distinction between the physical file MKTSMH and its logical L2
  (161214/020318 amendments) is documented only at the level of the staged
  file specs.

---

## 12. Considerations for Modernisation

- Populate or remove the blank mobile# column (YMDTEL) to avoid a
  misleading screen.
- Re-enable or formally retire the commented SGM527 / ERR,3 / ERR,10
  authority paths; currently only the SCHUALL1 chain protects school
  scoping.
- Add an explicit auth gate (or role) at the wrapper level, consistent with
  the sibling SMS modules that use SGM580.
- Migrate the hard-coded error table and the 'SCH' type literal to
  configuration / message catalogue.
- The batch + detail two-table SMS history model maps directly to a
  messages + recipients relational design for migration.
