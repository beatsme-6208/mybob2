# Course Fee Enquiry By School
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This wiki describes, in business language, the behaviour of the **Course Fee Enquiry
By School** module (S568). It is intended for business analysts, support staff and
future developers who need to understand what the module does and why, without reading
the source code. Every statement is traced to the staged IBM i (AS/400) source under
`01_SOURCE_FILE\SGM682_Course_Fee_By_School\`; where a behaviour cannot be proven from
the source, this is stated explicitly.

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

The Course Fee Enquiry By School module lets a school administration user list the
course fees that apply to a given school. For each course unit that the school offers,
the screen shows the matching course-unit-fee records (school-specific fee and the
"all school" generic fee), with the fee components, the computed total fee (including
GST and the number of chargeable months), the start and end dates, and a flag when the
course unit is suspended.

The user can filter the listing by record status (Active / Inactive / All), search for
a course unit to use as the starting point, drill into a row to view its course-fee
detail, view a suspended course unit, or select a row and return it to a calling
program. The module is read-only: it never changes any fee, course-unit or suspension
data.

## 2. How to Access This Module

- From the Music School Administration menu, the user selects **Course Fee Enquiry By
  School**.
- The menu entry runs the standard school-user authority check (user type "SCH",
  minimum level 1, program name SGM682) before the screen opens. A failed check ends
  the program and no screen is shown.
- On success, the screen opens for the user's school with the status filter set to
  Active.

## 3. User Stories

A short, business-facing summary of the stories (full acceptance criteria are in the
companion User Stories document):

| Story | As a ... | I want to ... | So that ... |
|---|---|---|---|
| Open the enquiry | school admin user | open the module from the menu | I can review the fees for my school |
| Filter by status | school admin user | see Active, Inactive or All fees | I find currently valid or expired fees |
| Scope by school / unit | school admin user | set the school and start at a course unit | I narrow the listing to what I need |
| View fee detail | school admin user | open the detail for a fee row | I see the components, months and GST |
| View a suspended unit | school admin user | open the suspended-unit screen for a flagged row | I understand why a fee is suspended |
| Select a row | user in a calling program | pick a row and return it | the calling program receives my choice |
| Exit | school admin user | close the screen | I return to the menu |

## 4. Business Rules

### BR-001: The Controller Enforces School-User Authority Before Opening the Screen

**Rule:** The controller retrieves the calling user profile, then calls the shared
authority check (SGM580) with user type "SCH", the user id, minimum level 1, the
user's school number, and a program name of SGM682. If the returned cancel code is not
"OK", the controller ends immediately and the screen never opens.

Source: SGM682CL.clp lines 15-18 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL
&INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: The Menu Entry Passes the School and Store Numbers

**Rule:** The controller calls the main program with two values: the school number set
by the authority check and the store/school number. The listing therefore opens for
that school.

Source: SGM682CL.clp line 19 (CALL PGM(SGM682) PARM(&INNBR &STRNUM)); SGM682.rpg lines
46-49 (entry parameters: course unit, store/school, fee peak status, start date).

### BR-003: The School Defaults to the User's Own School and Is Editable

**Rule:** On entry the school is set to the user's own school, looked up from the
school-user table by the user's number (a default-school flag). The school field on the
screen is editable; changing it (or any other search field) and pressing Enter
re-runs the listing for the new school. If the school field is left blank, the screen
shows the error "School code must be entered."

Source: SGM682.rpg lines 80-90 (chain the menu profile to get the user number, chain
the school-user table to get the school, chain the store table to get the school name),
lines 160-164 (if the school number is zero, set the error to "School code must be
entered.").

### BR-004: The Chosen School Must Be an Authorised School

**Rule:** Before the listing runs, the chosen school is checked against the authorising
program (SGM527), which returns "Y" for an authorised school and "N" otherwise. If the
result is not "Y", the screen shows "School must be authorised school." and the
listing is not run.

Source: SGM682.rpg lines 174-186 (CALL SGM527 with the user number and the school; if
the result is not "Y", set the error to "School must be authorised school."; otherwise
re-resolve the school name).

### BR-005: The Record Status Must Be A, I, or Blank (with a special case for All)

**Rule:** The "Rec Status" field accepts "A" (Active), "I" (Inactive), or blank (All).
Any other value shows "Rec status must be 'A' Active or 'I' Inactive." and the listing
is not reloaded until corrected.

- Entering "?" triggers a table lookup that resolves the entered code (a prompt /
  auto-complete aid).
- The blank "All" choice is only permitted when a specific course unit has been
  entered. If the status is blank **and** no course unit is entered, the screen shows
  "Rec status must be input if course unit is blank."
- The description shown beside the field is "All records" for a blank status, or the
  table description of the chosen status code.

Source: SGM682.rpg lines 189-228 (blank+unit-blank -> error 04; blank -> description
"All records"; "?" -> table lookup; otherwise table description lookup -> if not found
error 03 "Rec status must be 'A' Active or 'I' Inactive."); message table (DSC,1 =
"All records"; ERR,3 and ERR,4 text).

### BR-006: The Listing Is Built From the School's Course-Unit Options

**Rule:** The listing is not a plain walk of the fee table. It is built from the set of
course units that the school offers (the school's course-unit options from the option
table). For each such course unit, the matching course-unit-fee records are looked up
and listed.

Source: SGM682.rpg NEWOPT subroutine, lines 316-365 (position the course-unit master by
the entered course unit; read the course-unit logical and the option table for the
school; build the in-memory working file WRKPAY); LDSFLE, lines 382-462 (for each
working row, look up the fee records).

### BR-007: Both the School-Specific Fee and the "All School" Fee Are Listed

**Rule:** For each course unit, two lookups are performed into the course-unit-fee
table: one keyed on the specific school (the school-specific fee) and one keyed on the
"all school" / store-zero value (the generic fee that applies to every school). Any
matching fee record from either lookup is listed. This is the "By School" scope: it
combines the school's own fee with the system-wide fee.

Source: SGM682.rpg key lists KCUF1 (lines 51-54: unit + school + class type) and KCUF2
(lines 56-60: unit + zeroed school + class type); LDSFLE lines 382-421 (KCUF1 loop) and
424-463 (KCUF2 loop, labelled "Check all school course fee").

### BR-008: Active and Inactive Are Decided by the Fee Period Against Today

**Rule:** When a status is chosen, each fee record's period is tested against the
current date (a zero end date is treated as "no end"):

- **Active (A):** the fee is listed only if it is currently in force -- the end date is
  on or after today **and** the start date is on or before today. Ended fees and
  not-yet-started (future) fees are skipped.
- **Inactive (I):** the fee is listed only if its end date is before today (an ended
  fee). A fee whose end date is on or after today (including an open-ended fee) is
  skipped.
- **All (blank):** no period test; every matching fee is listed.

Source: SGM682.rpg LDSFLE lines 386-410 (zero end date rewritten as 99999999; Active:
skip when end date < today, skip when start date > today; Inactive: skip when end date
>= today); the screen date is obtained and converted (lines 120-128).

### BR-009: The Row Total Fee Includes GST and the Chargeable Month Count

**Rule:** Each listed row computes a total fee. The base fee is the sum of the four fee
components (tuition, facility, miscellaneous, and assessment). GST is applied at the
rate retrieved from the GST table, and the result is multiplied by the number of
chargeable months taken from the fee-term table. The displayed "Fee" is this
GST-inclusive, month-adjusted total.

Source: SGM682.rpg CSCRN2 subroutine, lines 563-576 (base fee = tuition + facility +
misc + assessment; GST amount = base fee x GST rate / 100; total = (base fee + GST) x
months); RTRGST subroutine lines 518-539 (fetches the GST rate via GETGST); SGMFTM
fee-term lookup (lines 553, 557-558).

### BR-010: School Name and Dates Are Resolved for Display

**Rule:** Each row shows the school name resolved from the store table; when a row has
no school (the all-school fee), the display shows "All Sch". Start and end dates (and
the suspend date) are stored as year-month-day numbers and converted to
day/month/year for display.

Source: SGM682.rpg CSCRN2 lines 578-601 (chain the store table for the short name; fall
back to "All Sch"; DAT507 converts each date YMD to DMY).

### BR-011: A Row Is Flagged When the Course Unit Is Suspended

**Rule:** For each fee record, the program checks the suspended-course-fee table for an
active suspension of that course unit whose effective date overlaps the fee's period.
When found, the row is flagged as suspended and shows "Suspended Eff Date:" with the
effective date (converted for display). This flag is what makes the "S" (view
suspended course unit) option available for that row.

Source: SGM682.rpg CSCRN2 lines 603-625 (chain the suspended-fee logical; if the
suspend effective date overlaps the fee start/end window, set the flag, the suspend
text "Suspended Eff Date:", and convert the date).

### BR-012: Cmd 03 Opens the Course-Unit Search

**Rule:** Cmd 03 opens the course-unit search program. When the user picks a course
unit there, it is loaded as the new "start at course unit" value and the listing is
rebuilt from it. If nothing is picked, the listing is unchanged.

Source: SGM682.rpg lines 144-155 (Cmd 03 -> CALL SGM551 with a course-unit number and a
name; if a name is returned, set it as the starting unit, re-run the load, redisplay).

### BR-013: Marking 'I' Opens the Course-Fee Detail Screen

**Rule:** Marking a row "I" (View Detail) and pressing Enter opens the course-fee
detail program for that row (course unit, school, fee peak status, start date). The
mark is cleared and the screen is redisplayed when the detail program returns.

Source: SGM682.rpg lines 270-279 (SEL = 'I' -> CALL SGM656 with the row values; clear
the mark; update the row).

### BR-014: Marking 'S' Opens the Suspended-Course-Unit Enquiry

**Rule:** Marking a row "S" (View Suspended Course Unit) and pressing Enter opens the
suspended-course-unit program -- but only for rows that actually have a suspend
effective date. Rows without a suspend date are not affected by an "S" mark. The mark
is cleared and the screen is redisplayed when it returns.

Source: SGM682.rpg lines 281-291 (SEL = 'S' and a suspend effective date present ->
CALL SGM681 with the row values; clear the mark; update the row).

### BR-015: The Entry Mode Controls Whether a Row Can Be Selected

**Rule:** When the module is opened with the special "browse" course-unit value
(999999), it runs in browse-only mode: the "X = Select" prompt is hidden and no row can
be selected. When opened normally (the menu path), the "X = Select" prompt is shown and
a row can be selected; the starting course unit is pre-filled if it can be resolved
from the entry value.

Source: SGM682.rpg lines 107-116 (if the entry course-unit value equals 999999, turn
off the allow-selection flag; otherwise set the school from the entry value, attempt to
resolve the starting course-unit name, and turn the allow-selection flag on); SGM682FM
SCRN3 line 121 (the "X=Select" prompt is shown only when the flag is on).

### BR-016: Selecting 'X' Returns the Row to the Caller and Ends

**Rule:** In a mode that allows selection, marking a row "X" and pressing Enter returns
the row's course unit, school, fee peak status, and start date to the calling program
and ends. When opened from the menu, the returned values are not used (the screen
simply closes).

Source: SGM682.rpg lines 292-299 (SEL = 'X' and the allow-selection flag on -> copy the
row values into the entry parameters and end).

### BR-017: An Invalid Selection Mark Is Rejected

**Rule:** If a row is marked with anything other than X, I, or S, the screen shows the
error, clears the mark, and redisplay -- the row is not acted on.

Source: SGM682.rpg lines 259-268 (SEL not blank and not X/I/S -> error; clear the mark;
update the row; redisplay).

### BR-018: The Listing Loads All Matching Rows in One Pass

**Rule:** The listing loads all the course-unit rows that match the current school and
status in a single pass (there is no live forward-paging handler in the source -- the
Roll-Up paging block is commented out). The display file declares a small subfile
(6 rows, 5 per page), so the visible page is limited; the user refines the result by
setting a specific course unit or using the course-unit search.

Source: SGM682.rpg LDSFLE lines 371-483 (the per-page loop is commented out; the load
runs until the working file is exhausted); lines 239-244 (the Roll-Up handler is
commented out); SGM682FM lines 58-59 (SFLSIZ(6)/SFLPAG(5)).

### BR-019: The Module Is Read-Only

**Rule:** The module performs no insert, update, or delete of any fee, course-unit,
suspension, or master data. The only file it writes is its own in-memory working file
(WRKPAY), which is cleared and rebuilt on every search. The only screen-row writes are
clearing a user's selection mark after it has been acted on.

Source: SGM682.rpg (no UPDATE/INSERT/DELETE against the fee, course-unit, suspend, or
store files; WRKPAY is deleted/rebuilt in NEWOPT, lines 319-356; selection marks are
cleared via UPDAT SCRN2 at lines 266, 278, 290, 301).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option] --> B[SGM682CL: authority check SGM580 SCH, program SGM682]
    B -- cancel code not OK --> C[End, screen never opens]
    B -- OK --> D[Call SGM682 with school and store numbers]
    D --> E[School set to the user's school; status defaults to A; fetch GST rate]
    E --> F{Entry mode}
    F -- browse value 999999 --> G[Browse only: no select option]
    F -- normal --> H[Select option available; prefill starting course unit]
    G --> I[Build the school's course-unit list and load the fee listing]
    H --> I
    I --> J[Course fee listing screen]
    J --> K{User action}
    K -- blank school --> L[Error: School code must be entered] --> J
    K -- unauthorised school --> M[Error: School must be authorised school] --> J
    K -- bad status --> N[Error: Rec status must be A or I] --> J
    K -- blank status and no unit --> O[Error: Rec status must be input if unit blank] --> J
    K -- change school, status or unit + Enter --> P[Rebuild and reload listing] --> J
    K -- Cmd 03 --> Q[Open course-unit search, reload from chosen unit] --> J
    K -- mark I + Enter --> R[Open course-fee detail, return and redisplay] --> J
    K -- mark S + Enter and row suspended --> S[Open suspended-course-unit screen, return and redisplay] --> J
    K -- mark X + Enter and select allowed --> T[Return row to caller, end]
    K -- Cmd 01 --> U[End enquiry]
```

## 6. Validation Rules

| ID | Screen | Field / Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School number | Must not be blank | Error "School code must be entered." (red, protected); listing not run |
| V-002 | SCRN1 | School number | Must be an authorised school (SGM527) | Error "School must be authorised school." (red, protected) |
| V-003 | SCRN1 | Rec Status | Must be A, I, or blank (or ?) | Error "Rec status must be 'A' Active or 'I' Inactive." |
| V-004 | SCRN1 | Rec Status + Course Unit | Blank status requires a course unit to be entered | Error "Rec status must be input if course unit is blank." |
| V-005 | SCRN2 | Selection mark | Must be X, I, or S | Error shown; the mark is cleared and the row not acted on |

## 7. Data Entities

The entities the module reads (all read-only in this module; no staged physical
definition is marked "not staged" where only usage is proven).

### Course Unit Fee (SGMCUF)

The central record. One fee record per course unit / store / fee peak status / start
date. Fields (from the staged definition): course unit number (key), store number
(0 = all) (key), course fee peak status (key), course fee start date (key), tuition
fee, facility fee, miscellaneous fee, assessment fee, royalty payable %, fee end date,
plus audit fields.

### Course Unit Master (SGMCCU)

Course unit definitions: course unit (key), course number, level, class type,
description, short name, next course unit, certificate type, maximum/minimum size, and
audit fields. A logical view keyed on the short name (SGMCCUL1) is used to position
from the "start at course unit" value.

### Suspended Course Fee (SGMCFX)

Suspension records: course unit (key), store (key), fee peak status (key), suspend
effective date (key), status, and audit fields. A logical view (SGMCFXL1) selects only
active suspensions (status "A") and is used to flag suspended rows.

### School Fee Term Table (SGMFTM)

Fee-term definitions keyed by fee-term code: fee-term description, starting month,
number of months to charge, and charges indicator. Used for the "months" multiplier in
the total-fee calculation.

### School User (SCHUAL / logical SCHUALL1)

The user-to-school mapping used to default the school to the user's own school.
Logical key: user/school number, default-school flag (descending), store number.

### Menu Profile (MENUPRF)

The per-user profile, keyed by user profile, holding the user number. Used to find the
user's number for the school-user lookup.

### Store / School Table (TBLSTR) and Option Table (TBLFLD)

The store table resolves a school name from a store/school number. The option table
("SOPTYP") holds the set of course units each school offers. Neither file definition is
staged; only the fields provable from usage are referenced here.

### System Control (MENUCTL)

Provides the screen header (system name) and footer (screen title).

## 8. External Interfaces

### Programs Called by This Module

| Program | Availability | Purpose |
|---|---|---|
| SGM580 | Available (CTLSRC) | School-user authority check (SGM682CL) |
| SGM551 | Available (staged) | Course-unit search (Cmd 03) |
| SGM527 | Available (staged) | Authorised-school check |
| SGM656 | Available (staged) | Course-fee detail (mark "I") |
| SGM681 | Available (staged) | Suspended course-unit enquiry (mark "S") |
| TBLF03 | Available (MMSRC) | Table value lookup ("?" status aid) |
| TBLF04 | Available (MMSRC) | Table description lookup (status descriptions) |
| GETGST | Available (MMSRC) | GST rate retrieval |
| DAT508 | Available (staged) | Screen date with century |
| DAT507 | Available (CTLSRC) | Date conversions (YMD/DMY) |

### Database Files Used

| File | Availability | Access |
|---|---|---|
| SGM682FM (display) | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| MENUCTL | Available (CTLSRC) | Read (chain) |
| MENUPRF | Available (staged) | Read (chain) |
| SCHUALL1 (over SCHUAL) | Available (staged logical) | Read (chain) |
| SGMCUF | Available (staged) | Read (SETLL/READE) |
| SGMCCU | Available (staged) | Read (chain) |
| SGMCCUL1 (over SGMCCU) | Available (staged logical) | Read (chain/SETLL) |
| SGMCFXL1 (over SGMCFX) | Available (staged logical + physical) | Read (chain) |
| SGMFTM | Available (staged) | Read (chain) |
| SGMCCT | Not staged (usage only) | Read (chain) |
| SGMCCY | Not staged (usage only) | Read (chain) |
| TBLSTR | Not staged (usage only) | Read (chain) |
| TBLFLD | Not staged (usage only) | Read (SETLL/READE) |
| INVDAT | Not staged (usage only) | Read (chain) |
| OPTIONS | Not staged (usage only) | Read (chain) |
| WRKPAY | Not staged (in-memory work file) | Update (delete/rebuild) |

## 9. Security and Authorization

- **CLP-level authentication:** SGM580 school-user check in SGM682CL (user type "SCH",
  minimum level 1, program name SGM682). A non-"OK" cancel code aborts before the
  screen opens.
- **Authorised-school check:** SGM527 validates that the chosen school is authorised
  for the user (BR-004).
- No further in-program authority checks. The module is read-only and exercises no
  write or delete authority on any master file.

## 10. Error Messages

The program's message tables (E-spec):

| Table | No. | Text | When Shown |
|---|---|---|---|
| ERR | 01 | School code must be entered. | School field is blank |
| ERR | 02 | School must be authorised school. | SGM527 does not return "Y" |
| ERR | 03 | Rec status must be 'A' Active or 'I' Inactive. | Status is not A / I / blank (and not ?) |
| ERR | 04 | Rec status must be input if course unit is blank. | Status is blank and no course unit entered |
| DSC | 01 | All records | Description shown for a blank status |
| DSC | 02 | All Sch | School-name column when a row has no school |
| DSC | 03 | Suspended Eff Date: | Suspend text shown on a suspended row |

## 11. Known Gaps and Business Risks

- **Subfile size vs loaded rows:** the display file declares a 6-row / 5-per-page
  subfile, but the load routine reads all matching rows in one pass and the Roll-Up
  paging handler is commented out. The practical consequence (how many rows a user can
  see, and how to reach the rest) is Unable to determine from source code beyond the
  declared subfile size; the user must refine by school, status, or a specific course
  unit.
- **Cmd 06 "Toggle":** the overlay shows "Cmd 06 = Toggle" and the display file defines
  the CF06 key, but no in-program handler for Cmd 06 is present in the staged source.
  Its effect is Unable to determine from source code.
- **Not-staged reference files:** SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT, OPTIONS and
  WRKPAY have no staged definitions; only the fields provable from usage are described.
  Their full layouts are Unable to determine from source code.
- **Fee-term / month semantics:** the exact business meaning of the fee-term month
  multiplier and the SGMCCY (course-change) chain added on 06/06/05 are inferred from
  field names and the calculation; the deeper business intent is Unable to determine
  from source code.
- **Browse-only vs select:** the code allows selection on the normal (menu) path and
  hides it only for the 999999 browse value; a nearby source comment reads "If program
  call by CLP, only enquiry", which does not fully match the code. See the Functional
  Specification, Technical Observations.

## 12. Considerations for Modernisation

- The listing is built by an in-memory working file (WRKPAY) plus two keyed fee
  lookups per unit; a single keyed query could replace the hand-rolled loops.
- The Active/Inactive derivation is duplicated in two nearly identical blocks (the
  school-specific and all-school loops); a shared predicate would reduce drift.
- The fee total (components + GST + months) is computed in-program for display; moving
  it to a view or the fee record would simplify the screen.
- The small fixed subfile with no live paging is a usability gap; a standard paged
  browse would let users reach all matching rows.
- Date handling uses the shared DAT507/DAT508 utilities; a modern stack would use
  native date types.
