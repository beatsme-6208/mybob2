# SGM513 -- Course Fee Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Doc |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A / 12.5 |

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Course Fee Enquiry module (S569, program SGM513 "Course Unit Fee Search") is a
browse of course-unit fees. Starting from a course unit (or from the beginning), it lists
the course units in short-name order and, for each course unit, its fee records (skipping
fees that have already ended). Each row shows the course unit name and description, the
store/school, the base fee, the fee-peak status, the chargeable month count, the
GST-inclusive total fee, and the start date. The user can search for a course unit (Cmd
03), page forward (Roll-Up), and open the course-fee detail for a row (mark "X").

The controller (SGM513CL) performs the standard school-user authority check (SGM580,
user type "SCH", minimum level 1, program name SGM513). The module is read-only. Unlike
the related "Course Fee Enquiry By School" module, it has no Active/Inactive status
filter, no authorised-school check, and no suspended-unit flag.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SGM513CL.clp | CL source (controller) | 29 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513CL.clp |
| SGM513.rpg | OPM RPG (main listing) | 285 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513.rpg |
| SGM513FM.dspf | Display file DDS | 99 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513FM.dspf |

File definitions referenced (staged in the shared _SUBPROGRAMS / other module folders,
not the module folder): SGMCUF.pf, SGMCCU.pf, SGMCCUL1.lf, SGMFTM.pf. Not staged:
SGMCCT, SGMCCY, TBLSTR, INVDAT, OPTIONS.

### 1.2 Scope

In scope: the course-unit/fee listing, the ended-fee filter, the total-fee and GST
computation, the month-count resolution (including the 06/06/25 special-billing path),
the Cmd 03 course-unit search, the "X" detail drill-down (SGM656), the Roll-Up paging,
the SGM580 authority gate, and the reference reads (MENUCTL, SGMCUF, SGMCCUL1, SGMCCT,
SGMCCY, TBLSTR, INVDAT, OPTIONS, SGMFTM). Out of scope: the maintenance programs that
write the fee/course tables; the internal behaviour of SGM551 and SGM656 (documented as
called programs); there is no selection return to a caller in this module.

---

## 2. Program Overview

### 2.1 SGM513CL (CL controller)

Retrieves the calling user profile and user group (RTVUSRPRF with GRPPRF), calls SGM580
with PARM('SCH', user, minimum level 1, school number, user level, PRGNM 'SGM513',
cancel code, store number, spell level); if the cancel code is not 'OK' the program
ends. Otherwise it calls SGM513 with a starting course unit (&CRS, blank default) and
the school number (&INNBR).

### 2.2 SGM513 (OPM RPG main listing)

Header: "COURSE UNIT FEE SEARCH", created by Tee Chong Hong 24/12/2000; modified
11/06/2009 (friendly screen), 13/07/2009 (column heading), 29/05/2012 (removed the
"Unit# must not be blank" check), and 06/06/25 (added the special-billing check).

- File control: SGM513FM (display, KINFDS/INFDS keyboard subfile), MENUCTL (UC),
  SGMCUF (keyed), SGMCCUL1 (keyed), SGMCCT (keyed), SGMCCY (keyed, added 06/06/05),
  TBLSTR (keyed), INVDAT, SGMFTM (keyed), OPTIONS (keyed). One message table: ERR (1 x
  20 x 70).
- Entry: PLIST with two parameters -- starting course unit (8) and school number (5,0).
- Page size: 15.
- Main loop (START tag): reset the page pointer, display overlay (SCRN3), EXFMT SCRN1,
  clear the error line; branch on Cmd 01 (return), Cmd 03 (course-unit search), field
  change (reload), Roll-Up (next page), then a selection scan for 'X'.
- Subroutines: NEWOPT (position the course units and first load), LDSFLE (load a page:
  per course unit, read its fee records with the ended-fee filter and build each row),
  LDBLK (zero the fee working fields), RTRGST (fetch the GST rate).

### 2.3 SGM513FM (display file)

Three record formats:
- SCRN1 (subfile control): SFLSIZ(16)/SFLPAG(15), CF01 (Return), ROLLUP(03) on
  indicator 55, CHANGE(02), CF03 (Srch Course Unit), SFLDSP/SFLDSPCTL/SFLCLR on
  indicators 50/51. Row 2 title "Search For Course Unit Fee"; row 4 "Start at Course
  Unit..:" (INCDE) plus the course number (UNIT#) and course description (CRSDSC).
- SCRN2 (subfile detail, single-line rows): Sel, course unit name (XGUSNM), course
  name/description (CRSNAM), store number (STRNUM), store name (STSHRT), base fee
  (FEETOT), fee-peak status (SCFPEK), month (MTHNUM), total fee with GST (TOTFEE),
  start date (FEESDT, DMY). Hidden: XGUNUM, SGUNUM, SCFSDT.
- SCRN3 (overlay): footer (CTLSCR), 'Cmd 01 = Return', 'Cmd 03 = Srch Course Unit',
  'X=View Detail', 'Roll Keys to Page', and the 60-character ERROR line at row 22
  (red). MSGLOC(24).

---

## 3. Functional Specification

### 3.1 Controller and authority

1. SGM513CL retrieves the user id and group, and calls SGM580 ('SCH' user type, minimum
   level 1, program name SGM513). A non-'OK' cancel code ends the program before any
   screen.
2. On success, SGM513 is called with a blank starting course unit and the user's school
   number.

### 3.2 Startup (SGM513)

1. The MENUCTL header is read and closed.
2. The screen date (with century, DAT508) is converted to YMD (DAT507) as the comparison
   date.
3. The GST rate is fetched (RTRGST).
4. The first listing load runs (NEWOPT).

### 3.3 Building the listing (NEWOPT + LDSFLE)

- NEWOPT chains the course-unit logical (SGMCCUL1) by the starting short name to get the
  course description and unit number, then positions (SETLL) the logical at the starting
  short name. It resets the page counters and clears the subfile, then loads the first
  page (LDSFLE).
- LDSFLE loads one page (up to 15 rows). For each course unit (read in short-name order
  from the position), it copies the unit's short name, number, and description to the
  row, resolves the chargeable month count (see 3.4), then reads that unit's fee records
  (SETLL/READE by course unit) and writes one row per fee record, applying the
  ended-fee filter and the row calculations (see 3.5).

### 3.4 Chargeable-month resolution

- The month count starts at zero.
- The course number is chained to the fee-term link (SGMCCT); the special-billing
  course-change record (SGMCCY, added 06/06/25) is also chained by the course unit.
- In each applicable case the fee-term table (SGMFTM) is chained and the "number of
  months to charge" is used. When it cannot be resolved, the month count stays zero.
  (The exact fallback ordering is Unable to determine from source code -- see 23.4.)

### 3.5 Row construction (per fee record)

- The ended-fee filter: a zero end date is rewritten as 99999999; if the end date is
  before today, the record is skipped.
- Base fee = tuition + facility + misc + assessment.
- GST amount = base fee x GST rate / 100; total fee = (base fee + GST) x the fee-term
  month count.
- The store/school short name is resolved (store table; blank on failure).
- The start date is converted YMD to DMY for display.

### 3.6 Selections and navigation

- **Cmd 03:** open SGM551 (course-unit search); a returned unit becomes the new
  starting unit and the listing is rebuilt.
- **'X':** open SGM656 (course-fee detail) for the row; clear the mark; rebuild the
  listing; redisplay.
- **Any other non-blank mark:** show the error "Please select by 'X' only !"; the mark
  is not acted on.
- **Roll-Up:** load the next page.
- **Cmd 01:** end the program (return to the menu/caller).

---

## 4. Logical Application Structure

| Layer | Component | Role |
|---|---|---|
| Entry | SGM513CL | Menu entry; SGM580 authority gate; passes starting unit + school |
| Presentation | SGM513FM (SCRN1/SCRN2/SCRN3) | Fee listing: start unit, subfile, error line |
| Control | SGM513 main loop (START tag) | Dispatch: end / Cmd 03 / reload / page / select |
| Processing | SGM513 NEWOPT, LDSFLE | Position the course units and load the fee rows with the ended-fee filter |
| Processing | SGM513 LDBLK, RTRGST | Zero the fee working fields; fetch the GST rate |
| Data | SGMCUF, SGMCCUL1, SGMCCT, SGMCCY, SGMFTM, TBLSTR, INVDAT, OPTIONS, MENUCTL | Fee, course unit, fee-term link, course change, fee term, store, date, options, control |
| Utilities | SGM551, SGM656, GETGST, DAT508, DAT507 | Course-unit search, fee detail, GST, dates |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM513CL, which runs the SGM580 school-user check for program SGM513;
   only an 'OK' cancel code proceeds to SGM513 with a blank starting unit and the
   school number.
2. SGM513 fetches the GST rate, positions at the starting course unit, and loads the
   first page: for each course unit in short-name order, it lists the unit's fee
   records (skipping ended fees), with the base fee, month count, GST-inclusive total,
   store/school, and start date.
3. The screen waits. A field change rebuilds and reloads. Cmd 03 opens the course-unit
   search. Roll-Up loads the next page. 'X' opens the fee detail (then rebuilds); any
   other mark shows the error. Cmd 01 ends.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| # | Decision | Condition | True Action | False Action | Source |
|---|---|---|---|---|---|
| D-01 | Authority check passed | SGM580 cancel code = 'OK' | Call SGM513 | End controller | SGM513CL.clp line 22 |
| D-02 | Cmd 01 pressed | KA indicator on | End program | Continue | SGM513.rpg line 73 |
| D-03 | Cmd 03 pressed | KC indicator on | Open SGM551 course-unit search | Continue | SGM513.rpg lines 78-89 |
| D-04 | Course unit found (search) | Returned unit name not blank | Set starting unit; rebuild | Redisplay unchanged | SGM513.rpg lines 84-88 |
| D-05 | Field change | Indicator 02 on | Rebuild and reload (NEWOPT) | Continue | SGM513.rpg lines 93-96 |
| D-06 | Roll-Up key | Indicator 03 on | Load next page (LDSFLE) | Continue | SGM513.rpg lines 98-101 |
| D-07 | Subfile has rows | Indicator 51 on | Scan rows for marks | Redisplay (no detail records) | SGM513.rpg line 103 |
| D-08 | Invalid selection mark | SEL not blank and not 'X' | Show error 01 | Continue | SGM513.rpg lines 110-117 |
| D-09 | Row marked X | SEL = 'X' | Open SGM656 detail; clear mark; rebuild | Continue | SGM513.rpg lines 119-129 |
| D-10 | Fee ended | End date (zero treated as no end) < today | Skip the fee record | Keep the record | SGM513.rpg lines 198-204 |
| D-11 | Course number resolves | SGCNUM chains SGMCCT | Use the fee-term link path | Use the fallback path | SGM513.rpg lines 179-181 |
| D-12 | Special billing resolves | SGMCCY chains (by course unit) | Use the special-billing fee term | Leave the month count as-is | SGM513.rpg lines 185-189 |

---

## 7. State Transitions

The program is read-only; there are no persisted state changes. In-memory states:

| State | Entered By | Left By |
|---|---|---|
| Initialisation / first load | Program start (post authority check) | Listing displayed |
| Listing displayed | NEWOPT/LDSFLE complete | User action (end / Cmd 03 / change / page / X) |
| Course-unit search open | Cmd 03 | A unit chosen (reload) or cancelled (unchanged) |
| Fee detail open | 'X' selection | SGM656 returns (rebuild + redisplay) |
| Returning to caller | Cmd 01 | -- |

---

## 8. Business Rules

(Full content from SGM513-Business-Rules-Wiki.md section 4.)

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

---

## 9. User Stories

(Full content from SGM513-User-Stories.md.)

### US-001 | Open the Course Fee Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Course Fee Enquiry from the menu,
**so that** I can review the course-unit fees.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user
  profile and calls the shared authority check with user type "SCH", minimum level 1,
  and program name SGM513.
- Given the authority check does not return "OK", then the program ends and the screen
  does not open.
- Given the authority check returns "OK", then the listing opens at the first course
  unit.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Browse Course Units and Their Fees

**As a** school administration user,
**I want to** see course units and their fee records in one listing,
**so that** I can review what is charged for each course unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows course units in short-name order and,
  for each, the fee records belonging to that unit (all stores/schools for the unit).
- Given I look at a row, then I can see the course unit name, the course description,
  the store/school number and name, the base fee, the fee-peak status, the chargeable
  month count, the GST-inclusive total fee, and the start date.
- Given a fee record has already ended (its end date is before today), then it is not
  shown.
- Given a fee record has no end date, then it is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007

### US-003 | Start the Listing From a Course Unit

**As a** school administration user,
**I want to** start the listing from a course unit,
**so that** I reach the course unit I care about instead of scrolling from the top.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a course unit in "Start at Course Unit" and press Enter, then the
  listing rebuilds and starts at that course unit (or the nearest following one).
- Given I leave the field blank, then the listing starts at the first course unit.

**Business Rules Covered:** BR-003

### US-004 | Search for a Course Unit

**As a** school administration user,
**I want to** use the course-unit search to pick a starting course unit,
**so that** I do not have to type the unit from memory.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03, then the course-unit search opens.
- Given I pick a course unit in the search and return, then the listing is rebuilt from
  that unit.
- Given I return from the search without picking a unit, then the listing is unchanged.

**Business Rules Covered:** BR-008

### US-005 | Page Through the Listing

**As a** school administration user,
**I want to** page forward through the listing,
**so that** I can review more rows than fit on one screen.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press the Roll-Up key, then the next page of the listing (up to 15 rows) is
  loaded.
- Given the listing is rebuilt (after a search or a changed starting unit), then paging
  restarts from the first page.

**Business Rules Covered:** BR-010

### US-006 | View a Fee Row's Detail

**As a** school administration user,
**I want to** open the detail for a course-fee row,
**so that** I can see the fee components, months, and GST in more detail.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "X" and press Enter, then the course-fee detail screen opens for
  that row (course unit, store, fee peak status, start date).
- Given the detail screen returns, then my mark is cleared and the listing is rebuilt.
- Given I mark a row with anything other than "X" and press Enter, then the message
  "Please select by 'X' only !" appears and the row is not acted on.

**Business Rules Covered:** BR-009

### US-007 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the listing, then the enquiry ends and control returns to the
  menu.

**Business Rules Covered:** BR-011

---

## 9A. Embedded ERD (Business View)

(Full content from SGM513-ERD.md. Physical field lists come from the staged definitions
SGMCUF.pf, SGMCCU.pf, SGMCCUL1.lf, SGMFTM.pf.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Availability | Key | Role in this module |
|---|---|---|---|---|
| Course Unit | SGMCCU | Available (staged) | Course unit (unique); logical SGMCCUL1 keyed on short name | Browsed in short-name order; source of name/description; the "start at course unit" |
| Course Unit Fee | SGMCUF | Available (staged) | Course unit + store + fee peak status + start date (unique) | Central -- the fee records listed per course unit (ended fees skipped) |
| School Fee Term | SGMFTM | Available (staged) | Fee term code (unique) | Chargeable month count for the total-fee calculation |
| Fee Term Link | SGMCCT | Not staged (usage only) | Course number (key, inferred) | Links a course number to its fee term |
| Course Change | SGMCCY | Not staged (usage only) | Course unit (key, inferred) | "Special billing" resolution of the month count |
| Store / School | TBLSTR | Not staged (usage only) | Store/school number (key, inferred) | Resolves the store/school short name per fee row |
| System Control | MENUCTL | Available (CTLSRC) | (accessed by position) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT {
        numeric CourseUnit PK
        numeric CourseNumber
        numeric Level
        string ClassType
        string Description
        string ShortName
        numeric NextCourseUnit
        string CertificateType
    }
    COURSE_UNIT_FEE {
        numeric CourseUnit FK
        numeric StoreNo FK
        string FeePeakStatus
        numeric StartDate
        numeric TuitionFee
        numeric FacilityFee
        numeric MiscellaneousFee
        numeric AssessmentFee
        numeric RoyaltyPayablePct
        numeric EndDate
    }
    SCHOOL_FEE_TERM {
        numeric FeeTermCode PK
        string FeeTermDescription
        numeric StartingMonth
        numeric MonthsToCharge
        string ChargesIndicator
    }
    FEE_TERM_LINK {
        numeric CourseNumber PK
        numeric FeeTermCode FK
    }
    COURSE_CHANGE {
        numeric CourseUnit PK
        numeric FeeTermCode FK
    }
    STORE {
        numeric StoreNo PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee records for"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "belongs to course unit"
    COURSE_UNIT_FEE }o--|| STORE : "applies to store, 0 for all"
    COURSE_UNIT ||--o| FEE_TERM_LINK : "course number links to fee term"
    FEE_TERM_LINK }o--|| SCHOOL_FEE_TERM : "points to fee term"
    COURSE_UNIT ||--o| COURSE_CHANGE : "special billing course change"
    COURSE_CHANGE }o--o| SCHOOL_FEE_TERM : "points to fee term"
    SYSTEM_CONTROL ||--o{ COURSE_UNIT : "screen header for"
```

### 9A.3 Course Unit Fee (SGMCUF)

**Purpose:** One fee record per course unit / store / fee peak status / start date. This
is the record the module lists. Staged definition: unique file, record RSGMCUF
"Course Unit Fee", keyed on course unit + store + fee peak status + start date. Read in
this module with SETLL/READE by course unit, skipping ended fees.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric 6,0 | PK part 1 | Links the fee to its course unit; the SETLL/READE key |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | 0 = applies to all schools; shown per row |
| Course Fee Peak Status | SCFPEK | Character 1 | PK part 3 | Peak / off-peak fee flag (the "Sts" column) |
| Course Fee Start Date | SCFSDT | Numeric 8,0 | PK part 4 | YYYYMMDD; shown (DMY) on the row |
| Course Tuition Fee | SCFTUT | Numeric 7,2 | -- | Fee component |
| Course Facility Fee | SCFFAC | Numeric 7,2 | -- | Fee component |
| Course Misc Fee | SCFMSC | Numeric 7,2 | -- | Fee component |
| Course Assessment Amt | SCFASF | Numeric 7,2 | -- | Fee component |
| Course Royalty Payable % | SCRYPP | Numeric 5,2 | -- | Not used by this module |
| Course Fee End Date | SCFEDT | Numeric 8,0 | -- | YYYYMMDD; zero = no end; ended fees are skipped |
| Creation / Update audit | SCFCDT, SCFCTI, SCFCID, SCFUDT, SCFUTI, SCFUID | -- | -- | Not used by this module |

### 9A.4 Course Unit (SGMCCU)

**Purpose:** Course unit definitions. Staged definition: unique file, record RSGMCCU
"Course Unit Master", keyed on course unit. The logical SGMCCUL1 is keyed on the short
name and is what the listing browses and positions from.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SGUNUM | Numeric 6,0 | PK | -- |
| Course Number | SGCNUM | Numeric 6,0 | -- | Used to reach the fee-term month |
| Level Number | SGULVL | Numeric 2,0 | -- | -- |
| Class Type | SGUTYP | Character 1 | -- | -- |
| Description | SGUDSC | Character 40 | -- | Shown on the row |
| Short Name | SGUSNM | Character 8 | LF key (SGMCCUL1) | The browse/position key; the "start at course unit" input |
| Next Course Unit | SGUNCU | Numeric 6,0 | -- | Not used by this module |
| Certificate Type | SGUCTY | Character 1 | -- | Not used by this module |
| Maximum / Minimum Size | SGUMAX, SGUMIN | Numeric 3,0 | -- | Not used by this module |
| Creation / Update audit | SGUCDT, SGUCTI, SGUCID, SGUUDT, SGUUTI, SGUUID | -- | -- | Not used by this module |

### 9A.5 School Fee Term (SGMFTM)

**Purpose:** Fee-term definitions. Staged definition: unique file, record RSGMFTM
"School Fee Term Table", keyed on fee term code. Used to obtain the number of
chargeable months for the total-fee calculation.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Fee Term Code | SFTCHC | Numeric 2,0 | PK | -- |
| Fee Term Desc | SFTDSC | Character 40 | -- | Not used by this module |
| Starting Month | SFTSTN | Numeric 2,0 | -- | Not used by this module |
| No. Of Month Charge | SFTMNU | Numeric 2,0 | -- | The months multiplier shown per row |
| Charges Indicator | SFTIND | Character 1 | -- | Not used by this module |
| Creation / Update audit | SFTCDT, SFTCTI, SFTCID, SFTUDT, SFTUTI, SFTUID | -- | -- | Not used by this module |

### 9A.6 Fee Term Link (SGMCCT)

**Purpose:** Links a course number to its fee term so the chargeable-month count can be
resolved. Not staged.

> **Gap:** the SGMCCT file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Course Number | (chain key) | Numeric 6,0 | Chain key (from the course unit's course number) |
| Fee Term Code | SGCFTM | Numeric 2,0 | Resolved to the fee-term table |

### 9A.7 Course Change (SGMCCY)

**Purpose:** The "special billing" / course-change record (added 06/06/25) used to
resolve the month count in the special-billing case. Not staged.

> **Gap:** the SGMCCY file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Course Unit | (chain key) | Numeric 6,0 | Chain key (the course unit) |
| Fee Term Code | SGYCHC | Numeric 2,0 | Resolved to the fee-term table |

### 9A.8 Store / School (TBLSTR)

**Purpose:** Resolves a store/school short name from a store number. Not staged.

> **Gap:** the TBLSTR file source is not staged. Only the fields provable from SGM513
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Store / School Number | (chain key) | Numeric 3,0 | Chain key (the fee row's store) |
| Store Short Name | STSHRT | Character 8 | Displayed as the store/school name |

### 9A.9 System Control (MENUCTL)

**Purpose:** Provides the centred system name (header) and screen title (footer).
Accessed as a single control record (chain on key 1).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 9A.10 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Unit Fee | Course Unit | SGMCUF -> SGMCCU | Many-to-one, read-only | Confirmed (staged key on the fee) | Each fee record belongs to one course unit. The module browses the course units (SGMCCUL1) and, per unit, reads its fee records (SGMCUF). |
| R-002 | Course Unit Fee | Store / School | SGMCUF -> TBLSTR | Many-to-one, read-only, best effort | Confirmed (usage); file not staged | The store/school on the fee row is resolved to a short name; a failed chain leaves it blank. |
| R-003 | Course Unit | School Fee Term | SGMCCU -> SGMCCT -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage); link files not staged | The course number is linked to a fee term, which gives the chargeable-month count. |
| R-004 | Course Unit | School Fee Term | SGMCCU -> SGMCCY -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage, special billing); files not staged | In the special-billing case, the course unit's course-change record is linked to a fee term for the month count. |
| R-005 | Course Unit Fee | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

### 9A.11 Key Design Notes

| Note | Detail |
|---|---|
| Course-unit-driven listing | The listing browses course units (SGMCCUL1, short-name order) and, per unit, reads its fee records. It is not a school-scoped listing. |
| Ended-fee filter | The only filter is "not ended": a fee with an end date before today is skipped; a zero end date is treated as "no end". |
| GST and months in-program | The displayed total fee is computed in-program: (tuition + facility + misc + assessment) x (1 + GST rate) x chargeable months. |
| Read-only module | No inserts, updates, or deletes; the only row write is clearing a selection mark. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN2 | Selection mark | Must be "X" (or blank) | Error "Please select by 'X' only !"; the row is not acted on |

There is no field-level validation on the "start at course unit" input: a value that
does not match a course unit simply positions the listing at the nearest following
course unit.

---

## 11. Business Objects

| Business Object | Physical Representation | Used As |
|---|---|---|
| Course-unit fee (row) | SGMCUF record + resolved name/months/store | Listed; detail target ('X') |
| Course unit | SGMCCU record (+ SGMCCUL1 short-name key) | The browse/position key; per-row name/description |
| Fee-term months | SGMFTM record (via SGMCCT / SGMCCY) | Total-fee multiplier |
| Store / school | TBLSTR record | Row store/school name |
| GST rate | GETGST result (from INVDAT + OPTIONS) | Total-fee calculation |
| Starting course unit | Entry parameter (8) | Positions the listing |
| System header text | MENUCTL control record | Screen header and footer |

---

## 12. Database Analysis

### 12.1 SGMCCU / SGMCCUL1 -- Course Unit

Unique physical file (staged), record RSGMCCU, keyed on SGUNUM. The logical SGMCCUL1 is
keyed on SGUSNM (short name) and is chained/SETLL'd from the "start at course unit"
value and READ forward for the browse. Full field table in 9A.4.

### 12.2 SGMCUF -- Course Unit Fee

Unique physical file (staged), record RSGMCUF, keyed on SGUNUM + STRNUM + SCFPEK +
SCFSDT. Read with SETLL/READE by course unit (all stores for the unit), skipping ended
fees. Full field table in 9A.3.

### 12.3 SGMFTM -- School Fee Term

Unique physical file (staged), record RSGMFTM, keyed on SFTCHC. Chained per row (via
SGMCCT / SGMCCY) for the chargeable-month count. Full field table in 9A.5.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(The mermaid erDiagram is embedded in Section 9A.2.)

### 12.5 Not-staged reference files

SGMCCT, SGMCCY, TBLSTR, INVDAT, OPTIONS have no staged definitions. Their role is
proven from usage (chains/reads in the source); their full layouts are Unable to
determine from source code.

---

## 13. Data Flow

1. Menu -> SGM513CL -> SGM513: starting course unit (blank) and the school number.
2. SGM580 -> SGM513CL: cancel code and the user's school/store (authority gate).
3. MENUCTL -> SGM513: centred system name (header), screen title (footer).
4. DAT508/DAT507 -> SGM513: screen date (with century) and the YMD comparison date.
5. INVDAT + OPTIONS + GETGST -> SGM513: the GST rate.
6. SGMCCUL1 -> SGM513: the course units in short-name order, from the starting unit.
7. SGMCUF -> subfile: the fee records per course unit (ended fees skipped).
8. SGMCCCT/SGMCCY + SGMFTM -> subfile row: the chargeable-month count per row.
9. TBLSTR -> subfile row: the store/school short name per row.
10. SGM551 -> SGM513 (Cmd 03): a chosen course unit (becomes the new starting unit).
11. SGM513 -> SGM656 ('X'): the row values (course-fee detail).

---

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control)

- Row 1: 'SGM513' tag, centred system name; 'Date:' and the screen date (top right).
- Row 2: '       Search For Course Unit Fee       ' (RI); 'Time:' and time of day.
- Row 4: 'Start at Course Unit..:' (INCDE, change-detects); the course number (UNIT#)
  and course description (CRSDSC, pink) beside it; subfile column header line ('X  Unit
  Num  Name  ... Fee  Sts  Mth  FeeWGST  Date').
- Rows 5-6: subfile column headers (Sel, Course Unit Name, School, Monthly, Fee, Pay,
  Total, Start).
- Subfile: SFLSIZ(16)/SFLPAG(15); SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51.
- Keys: CF01 (Return), ROLLUP(03) on indicator 55, CHANGE(02), CF03 (Srch Course Unit).

### 14.2 SCRN2 (subfile detail row, single-line)

Fields per row: Sel (checkbox), course unit name (XGUSNM, red), course
name/description (CRSNAM, 22), store number (STRNUM, pink), store name (STSHRT, blue),
base fee (FEETOT, 7,2, white), fee-peak status (SCFPEK, 1), month (MTHNUM, red, 1),
total fee with GST (TOTFEE, 7,2), start date (FEESDT, 8,0, DMY words, turquoise).
Hidden per-row fields: XGUNUM (6,0), SGUNUM (6,0), SCFSDT (8,0).

### 14.3 SCRN3 (overlay)

- Row 23: screen footer title (MENUCTL).
- Row 22: ERROR line (60 chars, red, output) -- the selection error.
- Row 24: 'Cmd 01 = Return'; 'X=View Detail' (col 20, green); 'Cmd 03 = Srch Course
  Unit' (col 36); 'Roll Keys to Page' (col 63).

Messages display at line 24 (MSGLOC(24)); CHGINPDFT(CS).

---

## 15. Reports

The display file is declared with the PRINT keyword, but no printer file is attached and
no report program is called. Printing of the listing is therefore not part of this
module's behaviour: Unable to determine from source code beyond the PRINT keyword
declaration.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Called Program | Purpose | Where Staged / Availability |
|---|---|---|---|
| SGM513CL | SGM580 | School user authority check (type 'SCH', min level 1, PRGNM 'SGM513') | Available (CTLSRC) |
| SGM513CL | SGM513 | Launch the listing (starting unit + school) | This module |
| SGM513 | DAT508 | Screen date with century | Available (staged) |
| SGM513 | DAT507 | Date conversions (screen date DMY to YMD; row dates YMD to DMY) | Available (CTLSRC) |
| SGM513 | SGM551 | Course-unit search (Cmd 03) | Available (staged) |
| SGM513 | SGM656 | Course-fee detail (mark 'X') | Available (staged) |
| SGM513 | GETGST | GST rate retrieval (RTRGST) | Available (MMSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SGM513FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SGM513 |

---

## 17. Error Handling

- SGM513 defines one message table: ERR (1 x 20 x 70). The only message in use is 01
  "Please select by 'X' only !", shown in the red ERROR line (row 22) with indicator 21
  while a selection mark is invalid.
- The error line is cleared at the start of each screen cycle.
- No ERR monitor, no message sends, no other message table in SGM513 or SGM513CL.
- File-open and read/chain errors on the referenced files would be handled by the
  operating system's default handling: exact operator-visible behaviour is Unable to
  determine from source code (no coding controls it).
- The store-table chain, fee-term-link, course-change, and fee-term chain failures are
  treated as "no value" (blank / zero month count) without a specific operator message.

---

## 18. Security

- CLP-level authentication: SGM580 school-user check in SGM513CL (user type "SCH",
  minimum level 1, program name SGM513, user's school number); a non-"OK" cancel code
  aborts before the screen opens.
- No authorised-school check (SGM527) is made in this module; the school number passed
  by the controller is not used to filter the listing.
- No in-program authority checks beyond the above.
- The module is read-only; no write or delete authority is exercised on any file.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu] --> CL[SGM513CL]
    CL --> A[SGM580 authority check]
    CL --> RPG[SGM513]
    RPG --> S551[SGM551 course-unit search]
    RPG --> S656[SGM656 course-fee detail]
    RPG --> GST[GETGST]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> F1[SGMCUF read]
    RPG --> F2[SGMCCUL1 read]
    RPG --> F3[SGMCCT / SGMCCY / SGMFTM read]
    RPG --> F4[TBLSTR / INVDAT / OPTIONS / MENUCTL read]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (not staged) | -- | SGM513CL |
| 1 | SGM513CL | Menu | SGM580, SGM513 |
| 2 | SGM513 | SGM513CL | SGM551, SGM656, GETGST, DAT508, DAT507 |
| 3 | SGM551 / SGM656 | SGM513 | (their own callees, out of scope) |
| 4 | SGM580 / GETGST / DAT508 / DAT507 | as above | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SGM513CL controller] --> AUTH[SGM580]
    CL --> RPG[SGM513 main listing]
    RPG --> DSP1[SGM513FM display SCRN1/SCRN2/SCRN3]
    RPG --> L1[SGMCUF course unit fee]
    RPG --> L2[SGMCCUL1 course unit]
    RPG --> L3[SGMCCT / SGMCCY / SGMFTM]
    RPG --> L4[TBLSTR / INVDAT / OPTIONS]
    RPG --> UC[MENUCTL system control]
    RPG --> U1[DAT508 / DAT507]
    RPG --> U2[GETGST]
    RPG --> S1[SGM551]
    RPG --> S2[SGM656]
```

---

## 21. Logical Architecture

Classic OPM browse with a nested per-unit loop: a CL entry stub runs the standard
SGM580 school authority gate; the RPG program fetches the GST rate, then, for each
course unit (SGMCCUL1, short-name order, from the starting unit), reads that unit's fee
records (SGMCUF, skipping ended fees) and decorates each row (name, chargeable months
via the fee-term link / special-billing path, store name, GST-inclusive total, start
date). Companion programs handle the course-unit search (Cmd 03) and the fee detail
('X'). No partitions, no ILE boundaries, no spooled output.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 / 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate. SGM513 is 285 lines with a GOTO-driven main loop and a nested per-unit fee
read. Complexity comes from the indicator-based control (02, 03, 21, 50, 51, 55, 92,
93, 94, 95, KA, KC) and the per-row chain sequence (fee-term link, special-billing
course change, fee term, store).

### 23.2 Notable Patterns

- Standard SGM580 school-authority gate in the CLP (PRGNM 'SGM513', MINLVL 1). No
  authorised-school check (SGM527) in this module.
- Course-unit-driven browse (SGMCCUL1 short-name order) with a per-unit fee read
  (SGMCUF SETLL/READE).
- Single-selection model: only 'X' (view detail) is valid; any other mark is rejected.
- In-program fee computation: components + GST + months.
- Keyboard-input subfile (KINFDS/INFDS, KSFILE SCRN2) for direct mark detection.
- The 06/06/25 "Add chk on special billing" change added the SGMCCY/SGMFTM chain.

### 23.3 Missing Documentation

- SGMCCT, SGMCCY, TBLSTR, INVDAT, OPTIONS have no staged definitions; their full
  layouts and deeper semantics are undocumented.
- No menu definition is staged; the menu option number and menu-level access control
  cannot be confirmed.
- The 29/05/2012 change "To remove LDSFLE Unit# must not be blank" indicates a former
  "unit number required" check was removed; the current code does not require a unit.

### 23.4 Commented-out / removed code

Verified against the comment column of the staged SGM513.rpg: no commented-out
functional code blocks were found (the only comment lines are header annotations and
blank comment separators). The 06/06/25 "special billing" block (SGMCCY chain, lines
185-189) is live code.

Two points require business clarification (Unable to determine from source code):

- The school number entry parameter (INNUMB) is not referenced anywhere in the listing
  logic; the listing is by course unit only.
- The exact fallback ordering of the chargeable-month resolution (the course-number /
  SGMCCT path versus the special-billing / SGMCCY path, and the value produced when a
  chain fails) is not fully clear from the source.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Availability | Access |
|---|---|---|---|
| SGM513FM | SCSRC | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| SGMCUF | SCSRC | Available (staged) | Read (SETLL + READE) |
| SGMCCUL1 | SCSRC | Available (staged logical) | Read (chain + SETLL + READ) |
| SGMCCU | SCSRC | Available (staged, via logical) | (via SGMCCUL1) |
| SGMFTM | SCSRC | Available (staged) | Read (chain) |
| MENUCTL | CTLSRC | Available (CTLSRC) | Read (chain) |
| SGMCCT | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| SGMCCY | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| TBLSTR | CTLSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| INVDAT | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| OPTIONS | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SGM513CL | Available (this module, staged) | Controller with SGM580 gate |
| SGM513 | Available (this module, staged) | Main listing |
| SGM580 | Available (CTLSRC) | School user authority check |
| SGM551 | Available (staged) | Course-unit search |
| SGM656 | Available (staged) | Course-fee detail |
| GETGST | Available (MMSRC) | GST rate retrieval |
| DAT508 | Available (staged) | Screen date with century |
| DAT507 | Available (CTLSRC) | Date conversions |

### A.3 Display Files

| File | Availability | Formats |
|---|---|---|
| SGM513FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |

### A.4 Printer Files

None.

### A.5 Summary

11 database files (6 staged definitions, 5 usage-proven only), 8 programs (SGM513,
SGM513CL and 2 staged companion programs, plus 4 shared utilities), 1 display file, 0
printer files. "Not found" (no staged definition): SGMCCT, SGMCCY, TBLSTR, INVDAT,
OPTIONS.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM513CL.clp | 29 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513CL.clp |
| SGM513.rpg | 285 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513.rpg |
| SGM513FM.dspf | 99 | 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\SGM513FM.dspf |

Full text is in the staged source folder listed above; this document quotes only the
lines needed as rule evidence.

---

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial functional specification generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2 standard: menu-name titles, business-language prose, UPPER_SNAKE business-term ERD entities, embedded full Business Rules / User Stories / ERD (sections 8/9/9A) |

---

## Appendix D: Program Call Matrix

### D.1 SGM513CL.clp

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School user authority check (PRGNM 'SGM513', min level 1) | Available (CTLSRC) |
| SGM513 | Launch the listing with starting unit + school | This module (staged) |

### D.2 SGM513.rpg

| Call Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | Available (staged) |
| DAT507 | Screen date DMY to YMD; row dates YMD to DMY | Available (CTLSRC) |
| SGM551 | Course-unit search (Cmd 03) | Available (staged) |
| SGM656 | Course-fee detail (mark 'X') | Available (staged) |
| GETGST | GST rate retrieval | Available (MMSRC) |

No other CALL statements exist in the staged source.

---

*End of SGM513 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source under 01_SOURCE_FILE\SGM513_Course_Unit_Fee_Enquiry\; unprovable behaviour marked "Unable to determine from source code."*
