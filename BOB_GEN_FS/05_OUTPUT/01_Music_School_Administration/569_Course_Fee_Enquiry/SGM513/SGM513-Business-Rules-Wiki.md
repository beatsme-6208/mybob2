# Course Fee Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This wiki describes, in business language, the behaviour of the **Course Fee Enquiry**
module (S569, program SGM513 "Course Unit Fee Search"). It is intended for business
analysts, support staff and future developers who need to understand what the module
does and why, without reading the source code. Every statement is traced to the staged
IBM i (AS/400) source under `01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\`; where a
behaviour cannot be proven from the source, this is stated explicitly.

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

## 1. System Overview

The Course Fee Enquiry module is a browse of course-unit fees. Starting from a course
unit (or from the beginning), it lists the course units in short-name order and, for
each course unit, its fee records (skipping fees that have already ended). Each row
shows the course unit name and description, the store/school, the base fee, the
fee-peak status, the chargeable month count, the GST-inclusive total fee, and the start
date.

The user can search for a course unit (Cmd 03), page forward with the Roll-Up key, and
open the course-fee detail for a row by marking it "X". The module is read-only: it
never changes any fee or course data. It does not offer an Active/Inactive status filter
and does not flag suspended units (those are available in the related "Course Fee
Enquiry By School" module).

## 2. How to Access This Module

- From the Music School Administration menu, the user selects **Course Fee Enquiry**.
- The menu entry runs the standard school-user authority check (user type "SCH",
  minimum level 1, program name SGM513) before the screen opens. A failed check ends
  the program and no screen is shown.
- On success, the screen opens at the first course unit (the entry starts with a blank
  course unit and the user's school number, which is accepted but not used to filter).

## 3. User Stories

A short, business-facing summary of the stories (full acceptance criteria are in the
companion User Stories document):

| Story | As a ... | I want to ... | So that ... |
|---|---|---|---|
| Open the enquiry | school admin user | open the module from the menu | I can review course fees |
| Browse course-unit fees | school admin user | see course units and their fees in order | I review what is charged |
| Start at a course unit | school admin user | start the listing from a course unit | I reach the unit I care about |
| Search for a course unit | school admin user | use the course-unit search | I don't type the unit from memory |
| Page the listing | school admin user | page forward | I see more than one screen of rows |
| View fee detail | school admin user | open the detail for a row | I see the components, months and GST |
| Exit | school admin user | close the screen | I return to the menu |

## 4. Business Rules

### BR-001: The Controller Enforces School-User Authority Before Opening the Screen

**Rule:** The controller retrieves the calling user profile, then calls the shared
authority check (SGM580) with user type "SCH", the user id, minimum level 1, the
user's school number, and a program name of SGM513. If the returned cancel code is not
"OK", the controller ends immediately and the screen never opens.

Source: SGM513CL.clp lines 19-22 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL
&INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: The Menu Entry Passes a Starting Course Unit and the School Number

**Rule:** The controller calls the main program with two values: a starting course unit
(a blank default from the menu) and the user's school number. The listing opens from
that point (a blank course unit means the first course unit).

Source: SGM513CL.clp line 27 (CALL PGM(SGM513) PARM(&CRS &INNBR)); SGM513.rpg lines
42-43 (entry parameters: starting course unit, school number).

### BR-003: The Listing Browses Course Units in Short-Name Order

**Rule:** The listing is a browse of course units in short-name order. It positions at
the "start at course unit" value and reads forward through the course units; for each
course unit it lists the fee records belonging to that unit (all stores/schools for
that unit). The course-unit number, short name, and description are shown per row.

Source: SGM513.rpg NEWOPT lines 140-161 (chain/position the course-unit logical by the
short name); LDSFLE lines 168-175 (read the next course unit and copy its short name,
number, and description to the row).

### BR-004: Ended Fees Are Hidden

**Rule:** For each course unit, the fee records are listed in order, but a fee record is
skipped when its end date is before today (an ended fee). A fee with no end date (zero)
is treated as "no end" and is always shown. There is no Active/Inactive choice on this
screen; the filter is simply "not yet ended".

Source: SGM513.rpg LDSFLE lines 198-204 (zero end date rewritten as 99999999; if the
end date is before today, skip the record).

### BR-005: The Row Shows a Base Fee and a GST-Inclusive, Month-Adjusted Total Fee

**Rule:** Each row computes two fee amounts. The base fee is the sum of the four fee
components (tuition, facility, miscellaneous, assessment). The total fee is the base
fee plus GST (at the rate retrieved from the GST table), multiplied by the number of
chargeable months taken from the fee-term table. The "Mth" column shows the month count.
When the month count cannot be resolved it defaults to zero.

Source: SGM513.rpg LDSFLE lines 206-216 (base fee = tuition + facility + misc +
assessment; GST amount = base fee x GST rate / 100; total = (base fee + GST) x months);
month resolution lines 177-190; RTRGST lines 262-283.

### BR-006: The Store / School Name Is Resolved for Display

**Rule:** Each row shows the store/school number and the store/school short name resolved
from the store table; when the store cannot be resolved the name is left blank.

Source: SGM513.rpg LDSFLE lines 218-223 (chain the store table by the store number; on
failure the short name is blanked).

### BR-007: The Chargeable Month Count Has a "Special Billing" Resolution

**Rule:** The number of chargeable months is resolved from the fee-term table via the
course number. In addition, a "special billing" / course-change resolution (added
06/06/25) resolves the month count via the course unit's course-change record when
applicable.

Source: SGM513.rpg LDSFLE lines 179-190 (chain the fee-term table by the course number
to SGMFTM; and, via the course-change table SGMCCY, chain SGMFTM again for the special
billing case); header note "06/06/25 TAYLH Add chk on special billing".

### BR-008: Cmd 03 Opens the Course-Unit Search

**Rule:** Cmd 03 opens the course-unit search program. When the user picks a course
unit there, it is loaded as the new "start at course unit" value and the listing is
rebuilt from it. If nothing is picked, the listing is unchanged.

Source: SGM513.rpg lines 78-89 (Cmd 03 -> CALL SGM551 with a course-unit number and a
name; if a name is returned, set it as the starting unit, re-run the load, redisplay).

### BR-009: Marking 'X' Opens the Course-Fee Detail (and 'X' Is the Only Valid Mark)

**Rule:** Marking a row "X" (View Detail) and pressing Enter opens the course-fee detail
program (SGM656) for that row (course unit, store, fee peak status, start date). The
mark is cleared and the listing is rebuilt when the detail program returns. "X" is the
only valid selection mark on this screen; any other non-blank mark shows the error
"Please select by 'X' only !" and is not acted on.

Source: SGM513.rpg lines 110-129 (SEL not blank and not 'X' -> error 01 and clear;
SEL = 'X' -> CALL SGM656 with the row values; clear the mark; update the row; rebuild);
message table line 285 (ERR,1 = "Please select by 'X' only !").

### BR-010: Roll-Up Pages Forward

**Rule:** The Roll-Up key loads the next page of the listing (up to 15 rows per page).
The page pointer is reset to the current position after a reload, so a re-run of the
listing always starts from the first page.

Source: SGM513.rpg line 45 (page size 15), lines 98-101 (Roll-Up -> load next page),
line 67 (page pointer reset to 1 at the start of each screen cycle), SGM513FM lines
38-39 (SFLSIZ(16)/SFLPAG(15)).

### BR-011: Cmd 01 Exits the Enquiry

**Rule:** Cmd 01 (Return) ends the program and returns to the menu/caller.

Source: SGM513.rpg line 73 (Cmd 01 -> end); SGM513FM SCRN3 line 91 ('Cmd 01 = Return').

### BR-012: The Module Is Read-Only

**Rule:** The module performs no insert, update, or delete of any fee or course data.
The only screen-row write is clearing the user's selection mark after it has been acted
on.

Source: SGM513.rpg (no UPDATE/INSERT/DELETE against the fee or course files; the only
row write is UPDAT SCRN2 at lines 115 and 126 to clear the selection mark).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option] --> B[SGM513CL: authority check SGM580 SCH, program SGM513]
    B -- cancel code not OK --> C[End, screen never opens]
    B -- OK --> D[Call SGM513 with starting course unit and school number]
    D --> E[Fetch GST rate; position at the starting course unit; load the first page]
    E --> F[Course unit fee listing screen]
    F --> G{User action}
    G -- change starting course unit + Enter --> H[Rebuild and reload listing] --> F
    G -- Cmd 03 --> I[Open course-unit search, reload from chosen unit] --> F
    G -- Roll-Up --> J[Load next page of rows] --> F
    G -- mark X + Enter --> K[Open course-fee detail, rebuild and redisplay] --> F
    G -- any other mark + Enter --> L[Error: Please select by X only] --> F
    G -- Cmd 01 --> M[End enquiry]
```

## 6. Validation Rules

| ID | Screen | Field / Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN2 | Selection mark | Must be "X" (or blank) | Error "Please select by 'X' only !"; the row is not acted on (the mark is not cleared by the program) |

There is no field-level validation on the "start at course unit" input: a value that
does not match a course unit simply positions the listing at the nearest following
course unit.

## 7. Data Entities

The entities the module reads (all read-only in this module; "not staged" where only
usage is proven).

### Course Unit Fee (SGMCUF)

The central record. One fee record per course unit / store / fee peak status / start
date. Fields (from the staged definition): course unit number (key), store number
(0 = all) (key), course fee peak status (key), course fee start date (key), tuition
fee, facility fee, miscellaneous fee, assessment fee, royalty payable %, fee end date,
plus audit fields. Listed here by course unit, skipping ended fees.

### Course Unit (SGMCCU / logical SGMCCUL1)

Course unit definitions: course unit (key), course number, level, class type,
description, short name, next course unit, certificate type, maximum/minimum size, and
audit fields. The logical SGMCCUL1 is keyed on the short name and is what the listing
browses and positions from.

### School Fee Term (SGMFTM)

Fee-term definitions keyed by fee-term code: fee-term description, starting month,
number of months to charge, and charges indicator. Used for the chargeable-month count.

### Course Change (SGMCCY)

The "special billing" / course-change record (added 06/06/25) used to resolve the
month count in the special-billing case. Not staged; only its usage is described.

### Fee Term Code Link (SGMCCT)

The course-number-to-fee-term link used to reach the fee-term table. Not staged; only
its usage is described.

### Store / School (TBLSTR)

Resolves a store/school short name from a store number. Not staged; only its usage is
described.

### System Control (MENUCTL)

Provides the screen header (system name) and footer (screen title).

## 8. External Interfaces

### Programs Called by This Module

| Program | Availability | Purpose |
|---|---|---|
| SGM580 | Available (CTLSRC) | School-user authority check (SGM513CL) |
| SGM551 | Available (staged) | Course-unit search (Cmd 03) |
| SGM656 | Available (staged) | Course-fee detail (mark "X") |
| GETGST | Available (MMSRC) | GST rate retrieval |
| DAT508 | Available (staged) | Screen date with century |
| DAT507 | Available (CTLSRC) | Date conversions (YMD/DMY) |

### Database Files Used

| File | Availability | Access |
|---|---|---|
| SGM513FM (display) | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| MENUCTL | Available (CTLSRC) | Read (chain) |
| SGMCUF | Available (staged) | Read (SETLL/READE) |
| SGMCCUL1 (over SGMCCU) | Available (staged logical) | Read (chain/SETLL/READ) |
| SGMFTM | Available (staged) | Read (chain) |
| SGMCCT | Not staged (usage only) | Read (chain) |
| SGMCCY | Not staged (usage only) | Read (chain) |
| TBLSTR | Not staged (usage only) | Read (chain) |
| INVDAT | Not staged (usage only) | Read (chain) |
| OPTIONS | Not staged (usage only) | Read (chain) |

## 9. Security and Authorization

- **CLP-level authentication:** SGM580 school-user check in SGM513CL (user type "SCH",
  minimum level 1, program name SGM513, user's school number). A non-"OK" cancel code
  aborts before the screen opens.
- No authorised-school check (SGM527) is made in this module (unlike the related "Course
  Fee Enquiry By School" module); the school number passed by the controller is not used
  to filter the listing.
- No further in-program authority checks. The module is read-only and exercises no write
  or delete authority on any file.

## 10. Error Messages

The program's single message table (E-spec, ERR, 20 entries) has one message in use:

| Table | No. | Text | When Shown |
|---|---|---|---|
| ERR | 01 | Please select by 'X' only ! | A row is marked with a value other than "X" |

## 11. Known Gaps and Business Risks

- **School number unused:** the controller passes the user's school number, but the
  listing logic does not reference it; the listing is by course unit only (each row
  shows its own store/school). Whether this is intentional or a leftover interface
  parameter is Unable to determine from source code.
- **Month-count resolution:** the exact fallback ordering of the chargeable-month lookup
  (course-number path vs the special-billing SGMCCY path, and the effect of a failed
  chain) is not fully clear from the source; the precise value in edge cases is Unable
  to determine from source code.
- **Not-staged reference files:** SGMCCT, SGMCCY, TBLSTR, INVDAT, and OPTIONS have no
  staged definitions; only the fields provable from usage are described. Their full
  layouts are Unable to determine from source code.
- **No status filter / no suspend flag:** this module does not offer an Active/Inactive
  filter or a suspended-unit flag; those exist in the related "Course Fee Enquiry By
  School" module (SGM682).

## 12. Considerations for Modernisation

- The listing is a hand-rolled nested loop (course unit -> fee records) with a page
  counter; a single keyed query with paging could replace it.
- The fee total (components + GST + months) is computed in-program for display; moving
  it to a view or the fee record would simplify the screen.
- The unused school entry parameter could be removed or used to scope the listing,
  matching the user's expectation.
- Date handling uses the shared DAT507/DAT508 utilities; a modern stack would use
  native date types.
