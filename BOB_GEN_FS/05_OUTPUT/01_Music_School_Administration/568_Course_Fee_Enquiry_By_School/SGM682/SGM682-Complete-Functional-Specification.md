# SGM682 -- Course Fee Enquiry By School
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

The Course Fee Enquiry By School module (S568) lets a school administration user list
the course fees that apply to a given school. For each course unit that the school
offers, the screen lists the matching course-unit-fee records (both the school-specific
fee and the "all school" generic fee), showing the fee components, the computed total
fee (GST and chargeable-months adjusted), the start and end dates, and a flag when the
course unit is suspended. The user can filter by record status (Active / Inactive /
All), set the school and a starting course unit, search for a course unit, drill into a
row to view its course-fee detail (SGM656), view a suspended course unit (SGM681), or
select a row and return it to a caller.

The controller (SGM682CL) performs the standard school-user authority check (SGM580,
user type "SCH", minimum level 1, program name SGM682) and a separate authorised-school
check (SGM527) is applied to the chosen school before the listing runs. The module is
read-only.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SGM682CL.clp | CL source (controller) | 21 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682CL.clp |
| SGM682.rpg | OPM RPG (main listing) | 646 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682.rpg |
| SGM682FM.dspf | Display file DDS | 124 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682FM.dspf |

File definitions referenced (staged in the shared _SUBPROGRAMS / other module folders,
not the module folder): SGMCUF.pf, SGMCCU.pf, SGMCCUL1.lf, SGMCFX.pf, SGMCFXL1.lf,
SGMFTM.pf, SCHUALL1.lf, MENUPRF.pf. Not staged: SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT,
OPTIONS, WRKPAY.

### 1.2 Scope

In scope: the course-fee listing, the status/school/unit filters, the total-fee and GST
computation, suspend flagging, the Cmd 03 course-unit search, the "I" detail drill-down
(SGM656), the "S" suspended-unit drill-down (SGM681), the "X" selection return, the
SGM580 authority gate and the SGM527 authorised-school check, and the reference reads
(MENUCTL, MENUPRF, SCHUALL1, TBLSTR, TBLFLD, INVDAT, OPTIONS, SGMFTM, SGMCCU, SGMCCUL1,
SGMCFXL1, SGMCCT, SGMCCY). Out of scope: the maintenance programs that write the
fee/course/suspend tables; the internal behaviour of SGM551 / SGM527 / SGM656 / SGM681
(documented as called programs); the calling programs that use the returned row values.

---

## 2. Program Overview

### 2.1 SGM682CL (CL controller)

Retrieves the calling user profile (RTVUSRPRF), calls SGM580 with PARM('SCH', user,
minimum level 1, school number, user level, PRGNM 'SGM682', cancel code, store number,
spell level); if the cancel code is not 'OK' the program ends. Otherwise it calls
SGM682 with the school number (&INNBR) and the store/school number (&STRNUM).

### 2.2 SGM682 (OPM RPG main listing)

Header: "Search For Course Fee By School", written by Janice Tay 03 May 2012; change
history: 01/08/18 "Display all rec if sts=Blank", 14/04/23 "Chg move SAVRRN move",
06/06/25 "Amend prog logic to show change course term fee description".

- File control: SGM682FM (display, KINFDS/INFDS keyboard subfile), MENUCTL (UC),
  MENUPRF (keyed), SCHUALL1 (keyed), SGMCUF (keyed), SGMCCU (keyed, plus a RENAME key
  CCUL1), SGMCCUL1 (keyed), SGMCCT (keyed), SGMCCY (keyed, added 06/06/05), SGMCFXL1
  (keyed), TBLFLD (keyed), TBLSTR (keyed), INVDAT, SGMFTM (keyed), OPTIONS (keyed),
  WRKPAY (updatable work file). Two message tables: DSC (3) and ERR (10).
- Entry: PLIST with four parameters -- course unit (6,0), store/school (3,0), fee peak
  status (1), start date (8,0).
- Key lists: KCUF1 (unit + school + class type), KCUF2 (unit + zeroed school + class
  type), KEYPAL (user number + default flag 'Y'), KTBLF (option-table name 'SOPTYP' +
  value).
- Main loop (START tag): display overlay (SCRN3), EXFMT SCRN1, clear the error line;
  branch on Cmd 01 (return), Cmd 03 (course-unit search), school validation
  (blank / authorised), status validation (blank+unit, ?, table description), field
  change (reload), then a selection scan for X / I / S.
- Subroutines: NEWOPT (build the school's course-unit working file and first load),
  LDSFLE (load the matching fee rows with status filtering), INIT (zero the working
  row fields), RTRGST (fetch the GST rate), CSCRN2 (build and write one subfile row,
  including the total-fee, school-name, date and suspend calculations).

### 2.3 SGM682FM (display file)

Three record formats:
- SCRN1 (subfile control): SFLSIZ(6)/SFLPAG(5), CF01 (Return), CF03 (Srch Course Unit),
  CF06 (Toggle, when indicator 51), ROLLUP(03), CHANGE(02), SFLDSP/SFLDSPCTL/SFLCLR on
  indicators 50/51, SFLDROP(CF06) on 51. Row 2 title "Search For Course Fee By School";
  row 4 "Start at Course Unit..:" (INCDE) plus the course description (CRSDSC); row 5
  "School...." (WTRNUM editable) + school name (WTRNAM); row 6 "Rec Status...." (WSTS)
  + '?' hint + status description (WSTT).
- SCRN2 (subfile detail, two-line rows): Sel, course unit name (XGUSNM), description
  (XGUDSC), school number (XTRNUM) + name (XTRNAM), total fee (TOTFEE), fee-pay key
  (XCFPEK), month (XFTMNU), start date (VCFSDT), end date (VCFEDT), suspended text
  (XFXEFT) + suspend date (VFXEFD), suspended flag (XSTS). Hidden fields: XGUNUM,
  XCFSDT, XCFEDT, FEETOT, XFXEFD.
- SCRN3 (overlay): footer (CTLSCR), 'Cmd 01 = Return', 'Cmd 03 = Srch Course Unit',
  'I=View Detail', 'S=View Suspended Course Unit', 'X=Select' (only when indicator 62),
  'Cmd 06 = Toggle', and the 60-character ERROR line at row 20 (red). MSGLOC(24).

---

## 3. Functional Specification

### 3.1 Controller and authority

1. SGM682CL retrieves the user id and calls SGM580 ('SCH' user type, minimum level 1,
   program name SGM682). A non-'OK' cancel code ends the program before any screen.
2. On success, SGM682 is called with the school number and the store/school number.

### 3.2 Startup (SGM682)

1. The MENUCTL header is read and closed.
2. The menu profile is chained by the user id to obtain the user number; the school-user
   table is chained (user number + default flag 'Y') to obtain the user's own school,
   and the store table is chained to obtain the school name.
3. The record status defaults to 'A' (Active); its table description is resolved (TBLF04,
   table 'SZSTSF').
4. Entry mode: if the entry course-unit value is the browse sentinel 999999, the
   allow-selection flag is turned off (browse-only). Otherwise the school is set from
   the entry store value, the starting course-unit name is resolved (chain SGMCCU), and
   the allow-selection flag is turned on.
5. The screen date (with century, DAT508) is converted to YMD (DAT507) as the comparison
   date; the GST rate is fetched (RTRGST). The first listing load runs (NEWOPT).

### 3.3 Building the listing (NEWOPT + LDSFLE)

- NEWOPT clears the WRKPAY working file, positions the course-unit master by the entered
  course unit (SGMCCUL1, by short name), and builds the working file from the school's
  course-unit options (the option table 'SOPTYP' joined with the course-unit logical).
- LDSFLE iterates the working file. For each course unit it performs two keyed lookups
  into the fee table: KCUF1 (the school-specific fee) and KCUF2 (the all-school / store
  0 fee). Each matching fee record is period-filtered by the status choice and written
  to the subfile via CSCRN2.

### 3.4 Status filtering (Active / Inactive / All)

- Zero end date is treated as "no end" (99999999).
- **Active (A):** keep only fees with end date on/after today AND start date on/before
  today (ended and future fees are skipped).
- **Inactive (I):** keep only fees with end date before today.
- **All (blank):** no period test.

### 3.5 Row construction (CSCRN2)

- Course unit master is chained for the name, number, and description.
- The fee-term month count is resolved (via the course number to SGMCCCT / SGMFTM, and
  via the course unit to SGMCCY / SGMFTM).
- Base fee = tuition + facility + misc + assessment; GST is applied at the fetched rate;
  the total = (base fee + GST) x the fee-term month count.
- The school name is resolved (store table; "All Sch" when there is no store).
- Dates are converted YMD to DMY for display.
- The active-suspension logical is chained; when a suspend effective date overlaps the
  fee period, the row is flagged suspended and the suspend date is shown.

### 3.6 Selections and drill-downs

- **Cmd 03:** open SGM551 (course-unit search); a returned unit becomes the new
  starting unit and the listing is rebuilt.
- **'I':** open SGM656 (course-fee detail) for the row; clear the mark; redisplay.
- **'S':** open SGM681 (suspended course unit) for the row, only when it has a suspend
  effective date; clear the mark; redisplay.
- **'X':** (only when selection is allowed) return the row's course unit, school, fee
  peak status, and start date to the caller and end.
- **Cmd 01:** end the program (return to the menu/caller).

---

## 4. Logical Application Structure

| Layer | Component | Role |
|---|---|---|
| Entry | SGM682CL | Menu entry; SGM580 authority gate; passes school + store |
| Presentation | SGM682FM (SCRN1/SCRN2/SCRN3) | Fee listing: start unit, school, status, subfile, error line |
| Control | SGM682 main loop (START tag) | Dispatch: end / Cmd 03 / validate / reload / select / drill-down |
| Processing | SGM682 NEWOPT, LDSFLE | Build the working file and load the matching fee rows with status filter |
| Processing | SGM682 CSCRN2, INIT, RTRGST | Row construction (fee/GST/months/school/suspend) and GST fetch |
| Data | SGMCUF, SGMCCU, SGMCCUL1, SGMCFXL1, SGMFTM, TBLSTR, TBLFLD, INVDAT, OPTIONS, MENUCTL, MENUPRF, SCHUALL1 | Fee, course unit, suspension, fee term, store, option, date, options, control, menu profile, school-user |
| Utilities | SGM551, SGM527, SGM656, SGM681, TBLF03, TBLF04, GETGST, DAT508, DAT507 | Course-unit search, authorised-school check, detail, suspended, table lookups, GST, dates |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SGM682CL, which runs the SGM580 school-user check for program SGM682;
   only an 'OK' cancel code proceeds to SGM682 with the school and store numbers.
2. SGM682 defaults the school to the user's own school, sets the status to Active,
   fetches the GST rate, determines the entry mode (browse-only vs selectable), and
   builds the listing: for each course unit the school offers, it lists the
   school-specific and all-school fee records, filtered by status, with the total fee,
   school name, dates, and suspend flag.
3. The screen waits. A blank or unauthorised school, or an invalid status, shows the
   relevant error. A field change rebuilds and reloads. Cmd 03 opens the course-unit
   search. 'I' opens the fee detail; 'S' opens the suspended-unit screen (suspended rows
   only); 'X' returns the row (selection modes only). Cmd 01 ends.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| # | Decision | Condition | True Action | False Action | Source |
|---|---|---|---|---|---|
| D-01 | Authority check passed | SGM580 cancel code = 'OK' | Call SGM682 | End controller | SGM682CL.clp line 18 |
| D-02 | Browse-only entry | Entry course-unit value = 999999 | Allow-selection flag off (no 'X') | Flag on; prefill starting unit | SGM682.rpg lines 108-116 |
| D-03 | Cmd 01 pressed | KA indicator on | End program | Continue | SGM682.rpg line 141 |
| D-04 | Cmd 03 pressed | KC indicator on | Open SGM551 course-unit search | Continue | SGM682.rpg lines 144-155 |
| D-05 | School blank | School number = 0 | Error "School code must be entered." | Continue | SGM682.rpg lines 161-163 |
| D-06 | School authorised | SGM527 result = 'Y' | Continue (resolve school name) | Error "School must be authorised school." | SGM682.rpg lines 174-186 |
| D-07 | Blank status with no unit | Status blank AND course unit blank | Error "Rec status must be input if course unit is blank." | Continue | SGM682.rpg lines 190-195 |
| D-08 | Status wildcard | Status = '?' | Resolve via TBLF03 table lookup | Continue | SGM682.rpg lines 201-209 |
| D-09 | Status valid (table) | TBLF04 returns 'Y' | Show status description | Error "Rec status must be 'A' Active or 'I' Inactive." | SGM682.rpg lines 211-227 |
| D-10 | Field change | Indicator 02 on | Rebuild and reload (NEWOPT) | Continue | SGM682.rpg lines 232-235 |
| D-11 | Subfile has rows | Indicator 51 on | Scan rows for marks | Redisplay (no detail records) | SGM682.rpg line 252 |
| D-12 | Invalid selection mark | SEL not blank and not X/I/S | Error; clear mark; redisplay | Continue | SGM682.rpg lines 259-268 |
| D-13 | Row marked I | SEL = 'I' | Open SGM656 detail; clear mark | Continue | SGM682.rpg lines 271-279 |
| D-14 | Row marked S (suspended) | SEL = 'S' AND suspend date present | Open SGM681; clear mark | Continue | SGM682.rpg lines 282-291 |
| D-15 | Row marked X (selectable) | SEL = 'X' AND allow-selection flag on | Return row values; end | Clear mark; redisplay | SGM682.rpg lines 292-302 |
| D-16 | Fee period test -- Active | Status = 'A' | Skip if end date < today or start date > today | Keep | SGM682.rpg lines 394-403, 436-445 |
| D-17 | Fee period test -- Inactive | Status = 'I' | Skip if end date >= today | Keep | SGM682.rpg lines 406-410, 447-452 |
| D-18 | Row is suspended | Active suspension overlaps the fee period | Flag suspended; show suspend date | Not flagged | SGM682.rpg lines 608-625 |

---

## 7. State Transitions

The program is read-only; there are no persisted state changes (only the in-memory
WRKPAY work file). In-memory states:

| State | Entered By | Left By |
|---|---|---|
| Initialisation / first load | Program start (post authority check) | Listing displayed |
| Listing displayed | NEWOPT/LDSFLE complete | User action (end / error / Cmd 03 / change / drill-down / select) |
| Course-unit search open | Cmd 03 | A unit chosen (reload) or cancelled (unchanged) |
| Fee detail open | 'I' selection | SGM656 returns (redisplay) |
| Suspended-unit screen open | 'S' selection on a suspended row | SGM681 returns (redisplay) |
| Returning to caller | Cmd 01 or 'X' selection | -- |

---

## 8. Business Rules

(Full content from SGM682-Business-Rules-Wiki.md section 4.)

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

---

## 9. User Stories

(Full content from SGM682-User-Stories.md.)

### US-001 | Open the Course Fee Enquiry Through the Menu

**As a** school administration user,
**I want to** open the Course Fee Enquiry By School from the menu,
**so that** I can review the course fees that apply to a school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then the controller retrieves my user
  profile and calls the shared authority check with user type "SCH", minimum level 1,
  and program name SGM682.
- Given the authority check does not return "OK", then the program ends and the screen
  does not open.
- Given the authority check returns "OK", then the listing opens for my school with the
  record status defaulting to Active.

**Business Rules Covered:** BR-001, BR-002, BR-005

### US-002 | See the Course Fees for a School

**As a** school administration user,
**I want to** see the course fees for a school on one screen,
**so that** I can review what students are charged for each course unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the module opens, then the listing shows, for each course unit the school
  offers, the matching course-unit-fee records (both the school-specific fee and the
  "all school" generic fee).
- Given I look at a row, then I can see the course unit name, description, school number
  and name, the total fee (including GST and the number of chargeable months), the fee
  payment indicator, the fee-term month, the start date, the end date, and a suspension
  flag and date when the unit is suspended.
- Given a fee row has no school (an all-school fee), then the school column shows "All
  Sch".
- Given the school on screen is my own, then it was defaulted from my user's school
  record.

**Business Rules Covered:** BR-003, BR-006, BR-007, BR-009, BR-010, BR-011

### US-003 | Filter the Listing by Record Status

**As a** school administration user,
**I want to** see only Active, only Inactive, or All fees,
**so that** I find fees that are currently in force (or have ended).

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the status blank, then all (matching) fees are listed without a period
  test -- but only if I have also entered a specific course unit.
- Given I enter "A", then a fee is listed only if it is currently in force (end date on
  or after today and start date on or before today); ended and not-yet-started fees are
  hidden.
- Given I enter "I", then only fees whose end date is before today (ended fees) are
  listed.
- Given I enter a value other than A, I, or blank and press Enter, then the message
  "Rec status must be 'A' Active or 'I' Inactive." appears in red and the listing is not
  reloaded.
- Given I enter "?" , then the status code is resolved by a table lookup (an
  auto-complete aid).

**Business Rules Covered:** BR-005, BR-008

### US-004 | Scope the Listing by School and Starting Course Unit

**As a** school administration user,
**I want to** set the school and start the listing from a course unit,
**so that** I narrow the result to what I am looking for.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I change the school and press Enter, then the listing is rebuilt for that
  school.
- Given I leave the school blank and press Enter, then the message "School code must be
  entered." appears.
- Given I enter a school that is not authorised for me, then the message "School must be
  authorised school." appears and the listing is not run.
- Given I enter a course unit to start from and press Enter, then the listing starts at
  that course unit.

**Business Rules Covered:** BR-003, BR-004, BR-006

### US-005 | Search for a Course Unit

**As a** school administration user,
**I want to** use the course-unit search to pick a starting course unit,
**so that** I do not have to type the unit from memory.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03, then the course-unit search opens.
- Given I pick a course unit in the search and return, then the listing is rebuilt from
  that unit.
- Given I return from the search without picking a unit, then the listing is unchanged.

**Business Rules Covered:** BR-012

### US-006 | View a Fee Row's Detail

**As a** school administration user,
**I want to** open the detail for a course-fee row,
**so that** I can see the fee components, months, and GST in more detail.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row "I" and press Enter, then the course-fee detail screen opens for
  that row (course unit, school, fee peak status, start date).
- Given the detail screen returns, then my mark is cleared and the listing is
  redisplayed.

**Business Rules Covered:** BR-013

### US-007 | View a Suspended Course Unit

**As a** school administration user,
**I want to** open the suspended-course-unit screen for a flagged row,
**so that** I can see the suspension detail.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given a row is flagged as suspended (it has a suspend effective date) and I mark it
  "S" and press Enter, then the suspended-course-unit screen opens for that row.
- Given a row has no suspend effective date and I mark it "S", then nothing happens (the
  drill-down is only available on suspended rows).
- Given the suspended screen returns, then my mark is cleared and the listing is
  redisplayed.

**Business Rules Covered:** BR-011, BR-014

### US-008 | Select a Fee Row for a Calling Program

**As a** user working inside another program,
**I want to** pick a course-fee row and return it,
**so that** the calling program receives my choice.

**Priority:** P1 -- Should Have | **Confidence:** High for this module; the calling
programs are out of scope

#### Acceptance Criteria

- Given the module is in a mode that allows selection and I mark a row "X" and press
  Enter, then the row's course unit, school, fee peak status, and start date are returned
  to the caller and the module ends.
- Given the module was opened in browse-only mode (the special browse value), then no
  "X = Select" prompt is shown and a row cannot be selected.
- Given the module was opened from the menu, then any returned value is not used by the
  menu (the screen simply closes).
- Given I mark a row with anything other than X, I, or S, then the error is shown and
  the mark is cleared.

**Business Rules Covered:** BR-015, BR-016, BR-017

### US-009 | Exit the Enquiry

**As a** school administration user,
**I want to** close the enquiry at any time,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 on the course-fee listing, then the enquiry ends and control
  returns to the menu.

**Business Rules Covered:** (exit handled in the main loop; no dedicated BR)

---

## 9A. Embedded ERD (Business View)

(Full content from SGM682-ERD.md. Physical field lists come from the staged definitions
SGMCUF.pf, SGMCCU.pf, SGMCCUL1.lf, SGMCFX.pf, SGMCFXL1.lf, SGMFTM.pf, MENUPRF.pf,
SCHUALL1.lf.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Availability | Key | Role in this module |
|---|---|---|---|---|
| Course Unit Fee | SGMCUF | Available (staged) | Course unit + store + fee peak status + start date (unique) | Central -- the fee records listed, combined across the school-specific and all-school scopes |
| Course Unit | SGMCCU | Available (staged) | Course unit (unique); logical SGMCCUL1 keyed on short name | The course units the school offers; source of name/description |
| Suspended Course Fee | SGMCFX | Available (staged) | Course unit + store + fee peak status + suspend effective date (unique); logical SGMCFXL1 selects status "A" | Flags suspended rows; target of the "S" drill-down |
| School Fee Term | SGMFTM | Available (staged) | Fee term code (unique) | Number of chargeable months for the total-fee calculation |
| Store / School | TBLSTR | Not staged (usage only) | Store/school number (key, inferred) | Resolves the school name; the "store" in the fee key |
| School User | SCHUAL | Available (staged logical SCHUALL1) | User/school number + default flag (desc) + store (logical) | Defaults the screen school to the user's own school |
| Menu Profile | MENUPRF | Available (staged) | User profile (unique) | Resolves the user number for the school-user lookup |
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
    SUSPENDED_COURSE_FEE {
        numeric CourseUnit FK
        numeric StoreNo
        string FeePeakStatus
        numeric SuspendEffectiveDate
        string Status
    }
    SCHOOL_FEE_TERM {
        numeric FeeTermCode PK
        string FeeTermDescription
        numeric StartingMonth
        numeric MonthsToCharge
        string ChargesIndicator
    }
    STORE {
        numeric StoreNo PK
        string StoreShortName
    }
    SCHOOL_USER {
        numeric UserNumber
        string DefaultFlag
        numeric StoreNo
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    COURSE_UNIT ||--o{ COURSE_UNIT_FEE : "has fee records for"
    COURSE_UNIT ||--o{ SUSPENDED_COURSE_FEE : "has suspensions for"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "belongs to course unit"
    COURSE_UNIT_FEE }o--|| STORE : "applies to store, 0 for all"
    COURSE_UNIT_FEE }o--o| SCHOOL_FEE_TERM : "months from fee term"
    SCHOOL_USER }o--|| STORE : "defaults to school"
    SYSTEM_CONTROL ||--o{ COURSE_UNIT_FEE : "screen header for"
```

### 9A.3 Course Unit Fee (SGMCUF)

**Purpose:** One fee record per course unit / store / fee peak status / start date. This
is the record the module lists. Staged definition: unique file, record RSGMCUF
"Course Unit Fee", keyed on course unit + store + fee peak status + start date. Read
in this module with SETLL/READE under two key lists (the school-specific and the
all-school scope).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit Number | SGUNUM | Numeric 6,0 | PK part 1 | Links the fee to its course unit |
| Store Number | STRNUM | Numeric 3,0 | PK part 2 | 0 = applies to all schools |
| Course Fee Peak Status | SCFPEK | Character 1 | PK part 3 | Peak / off-peak fee flag |
| Course Fee Start Date | SCFSDT | Numeric 8,0 | PK part 4 | YYYYMMDD |
| Course Tuition Fee | SCFTUT | Numeric 7,2 | -- | Fee component |
| Course Facility Fee | SCFFAC | Numeric 7,2 | -- | Fee component |
| Course Misc Fee | SCFMSC | Numeric 7,2 | -- | Fee component |
| Course Assessment Amt | SCFASF | Numeric 7,2 | -- | Fee component |
| Course Royalty Payable % | SCRYPP | Numeric 5,2 | -- | Not used by this module |
| Course Fee End Date | SCFEDT | Numeric 8,0 | -- | YYYYMMDD; zero = no end; drives Active/Inactive |
| Creation / Update audit | SCFCDT, SCFCTI, SCFCID, SCFUDT, SCFUTI, SCFUID | -- | -- | Not used by this module |

### 9A.4 Course Unit (SGMCCU)

**Purpose:** Course unit definitions. Staged definition: unique file, record RSGMCCU
"Course Unit Master", keyed on course unit. The logical SGMCCUL1 is keyed on the short
name and is used to position from the "start at course unit" value.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SGUNUM | Numeric 6,0 | PK | Returned to the caller on selection |
| Course Number | SGCNUM | Numeric 6,0 | -- | Used to reach the fee-term month |
| Level Number | SGULVL | Numeric 2,0 | -- | -- |
| Class Type | SGUTYP | Character 1 | -- | Part of the fee key lists |
| Description | SGUDSC | Character 40 | -- | Shown on the row |
| Short Name | SGUSNM | Character 8 | LF key (SGMCCUL1) | The "start at course unit" input |
| Next Course Unit | SGUNCU | Numeric 6,0 | -- | Not used by this module |
| Certificate Type | SGUCTY | Character 1 | -- | Not used by this module |
| Maximum / Minimum Size | SGUMAX, SGUMIN | Numeric 3,0 | -- | Not used by this module |
| Creation / Update audit | SGUCDT, SGUCTI, SGUCID, SGUUDT, SGUUTI, SGUUID | -- | -- | Not used by this module |

### 9A.5 Suspended Course Fee (SGMCFX)

**Purpose:** Suspension records for course units. Staged definition: unique file,
record RSGMCFX "Suspended Course Fee", keyed on course unit + store + fee peak status
+ suspend effective date. The logical SGMCFXL1 selects only active suspensions (status
"A") and is what the module chains to flag a row as suspended.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Unit | SFXUNM | Numeric 6,0 | PK part 1 | The suspended course unit |
| Store Number | SFXSTR | Numeric 3,0 | PK part 2 | Store |
| Course Fee Peak Status | SFXPEK | Character 1 | PK part 3 | Peak / off-peak |
| Suspend Effective Date | SFXEFD | Numeric 8,0 | PK part 4 | YYYYMMDD; shown on the flagged row; target of the "S" drill-down |
| Status | SFXSTS | Character 1 | LF select | "A" = active (the logical view filters on this) |
| Creation / Update audit | SFXCDT, SFXCTI, SFXCID, SFXUDT, SFXUTI, SFXUID | -- | -- | Not used by this module |

### 9A.6 School Fee Term (SGMFTM)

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

### 9A.7 Store / School (TBLSTR)

**Purpose:** Resolves a school name from a store/school number; also the "store" value
in the fee key. Not staged.

> **Gap:** the TBLSTR file source is not staged. Only the fields provable from SGM682
> usage are listed; the full record layout is Unable to determine from source code.

| Business Field Name | Physical Field (inferred) | Type (inferred) | Notes |
|---|---|---|---|
| Store / School Number | (chain key) | Numeric 3,0 | Chain key |
| Store Short Name | STSHRT | Character (8 on screen) | Displayed as the school name |

### 9A.8 School User (SCHUAL / logical SCHUALL1)

**Purpose:** Maps a user to a school so the screen can default to the user's own
school. Staged logical SCHUALL1 over SCHUAL, key: user/school number, default flag
(descending), store number. The physical SCHUAL definition is not staged in this set;
the logical key is staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User / School Number | SCHNUM | (numeric) | Logical key 1 |
| Default (flag) | SCHDFS | (1 char) | Logical key 2 (descending); "Y" = the user's default school |
| Store Number | STRNUM | Numeric 3,0 | Logical key 3; the user's school |

### 9A.9 Menu Profile (MENUPRF)

**Purpose:** The per-user profile. Staged definition: unique file, record RMENUPRF,
keyed on user profile. Used to resolve the user number (MENUSR) for the school-user
lookup.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | MENPRF | Character 10 | PK | The signing-on user id |
| Default Menu | MENDEF | Character 6 | -- | Not used by this module |
| User Number | MENUSR | Numeric 5,0 | -- | Used for the school-user chain |

### 9A.10 System Control (MENUCTL)

**Purpose:** Provides the centred system name (header) and screen title (footer).
Accessed as a single control record (chain on key 1).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line |

### 9A.11 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Unit Fee | Course Unit | SGMCUF -> SGMCCU | Many-to-one, read-only | Confirmed (staged key on the fee) | Each fee record belongs to one course unit. The module chains the course-unit master per row for the name and description. |
| R-002 | Suspended Course Fee | Course Unit | SGMCFX -> SGMCCU | Many-to-one, read-only | Confirmed (staged key) | A suspension references one course unit; the module chains the active-suspension logical to flag rows. |
| R-003 | Course Unit Fee | School Fee Term | SGMCUF -> SGMFTM | Many-to-one, read-only, best effort | Confirmed (usage); reached via the course-unit course number | The fee-term month count (chargeable months) is resolved per row for the total-fee calculation. |
| R-004 | Course Unit Fee | Store / School | SGMCUF -> TBLSTR | Many-to-one, read-only, best effort | Confirmed (usage); file not staged | The store/school on the fee row is resolved to a school name; a missing store shows "All Sch". |
| R-005 | School User | Store / School | SCHUAL -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | The user's school (from the school-user table) is resolved to a name and used as the default screen school. |
| R-006 | Course Unit Fee | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

### 9A.12 Key Design Notes

| Note | Detail |
|---|---|
| Dual-scope fee lookup | For each course unit, two keyed lookups run into the fee table: the school-specific fee (store = the school) and the all-school fee (store = 0). Both are listed. |
| Period-based status | Active/Inactive is derived at runtime from the fee's start/end dates against the system date; a zero end date is treated as "no end" (99999999 for comparison). |
| In-memory working file | The listing is staged through the WRKPAY work file (the school's course-unit options), which is cleared and rebuilt on every search. |
| GST and months in-program | The displayed total fee is computed in-program: (tuition + facility + misc + assessment) x (1 + GST rate) x chargeable months. |
| Read-only module | No inserts, updates, or deletes on any master file; the only file write is the WRKPAY work file. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School number | Must not be blank | Error "School code must be entered." (red, protected); listing not run |
| V-002 | SCRN1 | School number | Must be an authorised school (SGM527) | Error "School must be authorised school." (red, protected) |
| V-003 | SCRN1 | Rec Status | Must be A, I, or blank (or ?) | Error "Rec status must be 'A' Active or 'I' Inactive." |
| V-004 | SCRN1 | Rec Status + Course Unit | Blank status requires a course unit to be entered | Error "Rec status must be input if course unit is blank." |
| V-005 | SCRN2 | Selection mark | Must be X, I, or S | Error shown; the mark is cleared and the row not acted on |

---

## 11. Business Objects

| Business Object | Physical Representation | Used As |
|---|---|---|
| Course-unit fee (row) | SGMCUF record + resolved name/months/school/suspend | Listed; selectable ('X'); drill-down target ('I', 'S') |
| Course unit | SGMCCU record (+ SGMCCUL1 short-name key) | The "start at course unit"; per-row name/description |
| Suspension | SGMCFXL1 active-suspension record | Row flag + 'S' drill-down |
| Fee-term months | SGMFTM record | Total-fee multiplier |
| School | TBLSTR record + SCHUAL default | Screen school; row school name |
| Working row set | WRKPAY work file | The school's course-unit options (rebuilt per search) |
| GST rate | GETGST result (from INVDAT + OPTIONS) | Total-fee calculation |
| Selected row values | Entry parameters (output) | Returned to caller on 'X' |
| System header text | MENUCTL control record | Screen header and footer |

---

## 12. Database Analysis

### 12.1 SGMCUF -- Course Unit Fee

Unique physical file (staged definition), record RSGMCUF, keyed on SGUNUM + STRNUM +
SCFPEK + SCFSDT. Read with SETLL/READE under KCUF1 (school-specific) and KCUF2
(all-school). Full field table in 9A.3.

### 12.2 SGMCCU / SGMCCUL1 -- Course Unit

Unique physical file (staged), record RSGMCCU, keyed on SGUNUM. The logical SGMCCUL1 is
keyed on SGUSNM (short name) and is chained/SETLL'd from the "start at course unit"
value; the physical key is chained per row in CSCRN2. A RENAME key CCUL1 is also
declared. Full field table in 9A.4.

### 12.3 SGMCFX / SGMCFXL1 -- Suspended Course Fee

Unique physical file (staged), record RSGMCFX, keyed on SFXUNM + SFXSTR + SFXPEK +
SFXEFD. The logical SGMCFXL1 (key SFXUNM + SFXSTR + SFXPEK, SELECT SFXSTS = 'A') is
chained per row to flag suspensions. Full field table in 9A.5.

### 12.4 SGMFTM -- School Fee Term

Unique physical file (staged), record RSGMFTM, keyed on SFTCHC. Chained per row (via
SGMCCT/SGMCCY) for the chargeable-month count. Full field table in 9A.6.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(The mermaid erDiagram is embedded in Section 9A.2.)

### 12.6 Not-staged reference files

SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT, OPTIONS, WRKPAY have no staged definitions.
Their role is proven from usage (chains/reads in the source); their full layouts are
Unable to determine from source code.

---

## 13. Data Flow

1. Menu -> SGM682CL -> SGM682: school number and store/school number.
2. SGM580 -> SGM682CL: cancel code and the user's school/store (authority gate).
3. MENUPRF -> SGM682: user number (by user id).
4. SCHUAL (SCHUALL1) -> SGM682: the user's default school.
5. TBLSTR -> SGM682: the school name (default and per row).
6. MENUCTL -> SGM682: centred system name (header), screen title (footer).
7. DAT508/DAT507 -> SGM682: screen date (with century) and the YMD comparison date.
8. INVDAT + OPTIONS + GETGST -> SGM682: the GST rate.
9. SGMCCU/SGMCCUL1 + TBLFLD -> WRKPAY: the school's course-unit options (rebuilt per
   search).
10. WRKPAY + SGMCUF -> subfile: the matching fee rows (KCUF1 school-specific + KCUF2
    all-school), status-filtered.
11. SGMCCU, SGMCCCT/SGMCCY + SGMFTM, TBLSTR, SGMCFXL1 -> subfile row: name, fee-term
    months, school name, and suspend flag per row.
12. SGM551 -> SGM682 (Cmd 03): a chosen course unit (becomes the new starting unit).
13. SGM682 -> SGM527: the chosen school (authorised-school check).
14. SGM682 -> SGM656 ('I'): the row values (course-fee detail).
15. SGM682 -> SGM681 ('S'): the row values (suspended course unit).
16. SGM682 -> caller ('X'): the row's course unit, school, fee peak status, start date.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (subfile control)

- Row 1: 'SGM682' tag, centred system name; 'Date:' and the screen date (top right).
- Row 2: '     Search For Course Fee By School     ' (RI); 'Time:' and time of day.
- Row 4: 'Start at Course Unit..:' (INCDE, change-detects); the course description
  (CRSDSC, pink) beside it; column header line ('X  #  Description  ...').
- Row 5: 'School................:' (WTRNUM, editable, change-detects) + school name
  (WTRNAM).
- Row 6: 'Rec Status............:' (WSTS) + '?' hint (blue) + status description (WSTT);
  the field is highlighted/protected (red) while a status error is displayed.
- Rows 8-9: subfile column headers (Sel, Course Unit, School, Fee, Fee Pay, Start/End
  Date, Suspend, etc.).
- Subfile: SFLSIZ(6)/SFLPAG(5); SFLDSP/SFLDSPCTL/SFLCLR on indicators 50/51;
  SFLDROP(CF06) on 51.
- Keys: CF01 (Return), CF03 (Srch Course Unit), CF06 (Toggle, on 51), ROLLUP(03),
  CHANGE(02).

### 14.2 SCRN2 (subfile detail row, two-line)

- Row 10: Sel (checkbox), course unit name (XGUSNM, green), description (XGUDSC, yellow),
  school number (XTRNUM, pink), school name (XTRNAM, blue), total fee (TOTFEE, red,
  6,2), fee-pay key (XCFPEK), month (XFTMNU, pink), start date (VCFSDT, green, DMY),
  end date (VCFEDT, green, DMY), suspended flag (XSTS, red).
- Row 11: suspend text (XFXEFT, white, "Suspended Eff Date:"), suspend date (VFXEFD,
  blue, DMY).
- Hidden per-row fields: XGUNUM (course unit), XCFSDT, XCFEDT, FEETOT, XFXEFD.

### 14.3 SCRN3 (overlay)

- Row 21: screen footer title (MENUCTL).
- Row 20: ERROR line (60 chars, red, output) -- the validation messages.
- Row 22: 'Cmd 01 = Return'; 'I=View Detail' (col 31); 'X=Select' (col 63, only when
  indicator 62).
- Row 23: 'Cmd 03 = Srch Course Unit'; 'S=View Suspended Course Unit' (col 31).
- Row 24: 'Cmd 06 = Toggle'.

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
| SGM682CL | SGM580 | School user authority check (type 'SCH', min level 1, PRGNM 'SGM682') | Available (CTLSRC) |
| SGM682CL | SGM682 | Launch the listing (school + store) | This module |
| SGM682 | DAT508 | Screen date with century | Available (staged) |
| SGM682 | DAT507 | Date conversions (screen date DMY to YMD; row dates YMD to DMY) | Available (CTLSRC) |
| SGM682 | TBLF04 | Table description lookup (status descriptions, table 'SZSTSF') | Available (MMSRC) |
| SGM682 | TBLF03 | Table value lookup ('?' status aid, table 'SZSTSF') | Available (MMSRC) |
| SGM682 | SGM551 | Course-unit search (Cmd 03) | Available (staged) |
| SGM682 | SGM527 | Authorised-school check | Available (staged) |
| SGM682 | SGM656 | Course-fee detail (mark 'I') | Available (staged) |
| SGM682 | SGM681 | Suspended course-unit enquiry (mark 'S') | Available (staged) |
| SGM682 | GETGST | GST rate retrieval (RTRGST) | Available (MMSRC) |

### 16.2 Display Files

| Display File | Formats | Used By |
|---|---|---|
| SGM682FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (overlay) | SGM682 |

---

## 17. Error Handling

- SGM682 defines two message tables: DSC (3) and ERR (10). The ERR messages (01-04)
  are shown in the protected red ERROR line (row 20); the DSC texts (01-03) are
  decorative descriptions ("All records", "All Sch", "Suspended Eff Date:").
- The error line is cleared at the start of each screen cycle.
- No ERR monitor, no message sends, no other message table in SGM682 or SGM682CL.
- File-open and read/chain errors on the referenced files would be handled by the
  operating system's default handling: exact operator-visible behaviour is Unable to
  determine from source code (no coding controls it).
- The store-table chain, option-table reads, fee-term chains, and suspend chain failures
  are treated as "no value" (blank / zero) without a specific operator message.

---

## 18. Security

- CLP-level authentication: SGM580 school-user check in SGM682CL (user type "SCH",
  minimum level 1, program name SGM682, user's school number); a non-"OK" cancel code
  aborts before the screen opens.
- Authorised-school check: SGM527 validates the chosen school for the user (BR-004).
- No in-program authority checks beyond the above.
- The module is read-only; no write or delete authority is exercised on any master file
  (only the WRKPAY work file is written).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Music School Administration menu] --> CL[SGM682CL]
    CL --> A[SGM580 authority check]
    CL --> RPG[SGM682]
    RPG --> S551[SGM551 course-unit search]
    RPG --> S527[SGM527 authorised school]
    RPG --> S656[SGM656 course-fee detail]
    RPG --> S681[SGM681 suspended unit]
    RPG --> T3[TBLF03 lookup]
    RPG --> T4[TBLF04 lookup]
    RPG --> GST[GETGST]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
    RPG --> F1[SGMCUF read]
    RPG --> F2[SGMCCU / SGMCCUL1 read]
    RPG --> F3[SGMCFXL1 read]
    RPG --> F4[SGMFTM read]
    RPG --> F5[TBLSTR / TBLFLD / INVDAT / OPTIONS / MENUCTL / MENUPRF / SCHUALL1 read]
    RPG --> WF[WRKPAY work file]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Menu (not staged) | -- | SGM682CL |
| 1 | SGM682CL | Menu | SGM580, SGM682 |
| 2 | SGM682 | SGM682CL | SGM551, SGM527, SGM656, SGM681, TBLF03, TBLF04, GETGST, DAT508, DAT507 |
| 3 | SGM551 / SGM527 / SGM656 / SGM681 | SGM682 | (their own callees, out of scope) |
| 4 | SGM580 / TBLF03 / TBLF04 / GETGST / DAT508 / DAT507 | as above | -- |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SGM682CL controller] --> AUTH[SGM580]
    CL --> RPG[SGM682 main listing]
    RPG --> DSP1[SGM682FM display SCRN1/SCRN2/SCRN3]
    RPG --> L1[SGMCUF course unit fee]
    RPG --> L2[SGMCCU / SGMCCUL1 course unit]
    RPG --> L3[SGMCFXL1 suspension]
    RPG --> L4[SGMFTM fee term]
    RPG --> L5[SGMCCT / SGMCCY]
    RPG --> L6[TBLSTR / TBLFLD / INVDAT / OPTIONS]
    RPG --> UC[MENUCTL / MENUPRF / SCHUALL1]
    RPG --> U1[DAT508 / DAT507]
    RPG --> U2[TBLF03 / TBLF04 / GETGST]
    RPG --> S1[SGM551]
    RPG --> S2[SGM527]
    RPG --> S3[SGM656]
    RPG --> S4[SGM681]
    RPG --> WF[WRKPAY work file]
```

---

## 21. Logical Architecture

Classic OPM enquiry with a build-then-list pattern: a CL entry stub runs the standard
SGM580 school authority gate; the RPG program resolves the user's default school, the
GST rate, and the entry mode, then builds an in-memory working file of the school's
course-unit options and, per unit, performs two keyed fee lookups (school-specific and
all-school), applying the status period filter and decorating each row (name,
fee-term months, school name, suspend flag, GST-inclusive total). Companion programs
handle the course-unit search (Cmd 03), the fee detail ('I'), and the suspended unit
('S'). No partitions, no ILE boundaries, no spooled output.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 / 12.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

High. SGM682 is 646 lines with a GOTO-driven main loop and several subroutines. The
listing is built through an in-memory working file (WRKPAY) plus two keyed fee lookups
per course unit, with period filtering duplicated across the school-specific and
all-school loops, and a per-row routine (CSCRN2) that chains several reference files and
computes the GST-inclusive total fee. Complexity is driven by indicator-based control
(02, 03, 21, 22, 23, 50, 51, 55, 62, 65, 74, 96, 97, KA, KC) and the multiple keyed
lookups.

### 23.2 Notable Patterns

- Standard SGM580 school-authority gate in the CLP (PRGNM 'SGM682', MINLVL 1), plus a
  separate SGM527 authorised-school check in the RPG.
- Build-then-list via an updatable work file (WRKPAY) that is cleared and rebuilt on
  every search.
- Dual-scope fee lookup: the same course unit is looked up by the specific school
  (KCUF1) and by store-zero / all-school (KCUF2).
- In-program fee computation: components + GST + months.
- Keyboard-input subfile (KINFDS/INFDS, KSFILE SCRN2) for direct mark detection.
- Change-date markers (01088, 14043, 06065) annotate the source; the live vs commented
  state of each line was verified by reading the comment column (column 7).

### 23.3 Missing Documentation

- SGMCCT, SGMCCY, TBLSTR, TBLFLD, INVDAT, OPTIONS and WRKPAY have no staged
  definitions; their full layouts and deeper semantics are undocumented.
- No menu definition is staged; the menu option number and menu-level access control
  cannot be confirmed.
- The '06/06/05' change added the SGMCCY (course-change) chain; the prior fee-term
  resolution is no longer visible in the active code for that path.
- The '14/04/23' and '01/08/18' changes reworked the status handling and page loading;
  the prior logic is reflected only in the commented-out lines.

### 23.4 Commented-out / removed code

Verified against the comment column (column 7) of the staged SGM682.rpg:

- Line 73: `Z-ADD 12 SCRNSZ 30` (old page size, 14043) -- commented out; superseded by
  `Z-ADD 10 SCRNSZ` on line 74.
- Lines 166-171: the "clear subfile" block in the school-blank branch (`Z-ADD 0 RRN` /
  `SAVRRN`, `SETON 50`, `WRITE SCRN1`, `SETOF 505155`) -- commented out.
- Lines 239-244: the Roll-Up (03) handler (`DO` / `Z-ADD 0 WLCNT` / `EXSR LDSFLE` /
  `Z-ADD SFLLOC SFSTRT` / `GOTO START` / `END`) -- commented out (no manual paging).
- Line 374: `SETOF 55` (14043) -- commented out.
- Line 376: the `1 DO SCRNSZ` per-page loop (14043) -- commented out; the load now runs
  until the working file is exhausted (all matching rows in one pass).
- Lines 413-418 and 455-460: the `01088 WSTS IFEQ 'A'` / `GOTO CFFND` / `ELSE` /
  `SETOF 74` / `ENDIF` blocks -- commented out; superseded by the unconditional
  `EXSR CSCRN2` (lines 416 and 458).
- Lines 468-470: the `74 DO` / `EXSR CSCRN2` / `ENDDO` block -- commented out.
- Line 479: `Z-ADD RRN SAVRRN` (14043) -- commented out.
- Lines 631-633: the `WLCNT IFEQ SCRNSZ` / `Z-ADD RRN WFLLOC` / `ENDIF` page-stop block
  -- commented out.

Live lines that carry change-date markers and are NOT commented (verified): the future-
fee skip in the Active branch (lines 400-402, 14043), the ERR,4 "Rec status must be
input if course unit is blank." validation (lines 190-195, 14043), the `WLCNT CABGE
9900 ENDLDS` exit (line 473, 14043), the `ADD 1 WLCNT` counter (line 630, 14043), the
`Z-ADD 1 SFSTRT` (line 481, 14043), and the SGMCCY chain block (lines 555-559, 06065).

- The nearby source comment on line 107, "If program call by CLP, only enquiry", does
  not fully match the code: the menu/CLP path (a real entry value, not 999999) turns the
  allow-selection flag ON, while only the 999999 browse value turns it OFF. The
  browse-only vs selectable semantics are documented in BR-015.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Availability | Access |
|---|---|---|---|
| SGM682FM | SCSRC | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| SGMCUF | SCSRC | Available (staged) | Read (SETLL + READE) |
| SGMCCU | SCSRC | Available (staged) | Read (chain) |
| SGMCCUL1 | SCSRC | Available (staged logical) | Read (chain + SETLL) |
| SGMCFX | SCSRC | Available (staged) | (via logical) |
| SGMCFXL1 | SCSRC | Available (staged logical) | Read (chain) |
| SGMFTM | SCSRC | Available (staged) | Read (chain) |
| SCHUALL1 | SCSRC | Available (staged logical) | Read (chain) |
| MENUPRF | SCSRC | Available (staged) | Read (chain) |
| MENUCTL | CTLSRC | Available (CTLSRC) | Read (chain) |
| SGMCCT | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| SGMCCY | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| TBLSTR | CTLSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| TBLFLD | CTLSRC | Not found (definition not staged; usage proves read) | Read (SETLL + READE) |
| INVDAT | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| OPTIONS | SCSRC | Not found (definition not staged; usage proves chain) | Read (chain) |
| WRKPAY | SCSRC | Not found (in-memory work file) | Update (delete + rebuild) |

### A.2 Programs

| Program | Availability | Role |
|---|---|---|
| SGM682CL | Available (this module, staged) | Controller with SGM580 gate |
| SGM682 | Available (this module, staged) | Main listing |
| SGM580 | Available (CTLSRC) | School user authority check |
| SGM551 | Available (staged) | Course-unit search |
| SGM527 | Available (staged) | Authorised-school check |
| SGM656 | Available (staged) | Course-fee detail |
| SGM681 | Available (staged) | Suspended course-unit enquiry |
| TBLF03 | Available (MMSRC) | Table value lookup |
| TBLF04 | Available (MMSRC) | Table description lookup |
| GETGST | Available (MMSRC) | GST rate retrieval |
| DAT508 | Available (staged) | Screen date with century |
| DAT507 | Available (CTLSRC) | Date conversions |

### A.3 Display Files

| File | Availability | Formats |
|---|---|---|
| SGM682FM | Available (this module, staged) | SCRN1, SCRN2, SCRN3 |

### A.4 Printer Files

None.

### A.5 Summary

17 database files (9 staged definitions, 8 usage-proven only), 13 programs (SGM682,
SGM682CL and 4 staged companion programs, plus 8 shared utilities), 1 display file, 0
printer files. "Not found" (no staged definition): SGMCCT, SGMCCY, TBLSTR, TBLFLD,
INVDAT, OPTIONS, WRKPAY.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SGM682CL.clp | 21 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682CL.clp |
| SGM682.rpg | 646 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682.rpg |
| SGM682FM.dspf | 124 | 01_SOURCE_FILE\SGM682_Course_Fee_By_School\SGM682FM.dspf |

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

### D.1 SGM682CL.clp

| Call Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School user authority check (PRGNM 'SGM682', min level 1) | Available (CTLSRC) |
| SGM682 | Launch the listing with school + store | This module (staged) |

### D.2 SGM682.rpg

| Call Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | Screen date with century | Available (staged) |
| DAT507 | Screen date DMY to YMD; row dates YMD to DMY | Available (CTLSRC) |
| TBLF04 | Status descriptions (table 'SZSTSF') | Available (MMSRC) |
| TBLF03 | Status value lookup ('?' aid, table 'SZSTSF') | Available (MMSRC) |
| SGM551 | Course-unit search (Cmd 03) | Available (staged) |
| SGM527 | Authorised-school check | Available (staged) |
| SGM656 | Course-fee detail (mark 'I') | Available (staged) |
| SGM681 | Suspended course-unit enquiry (mark 'S') | Available (staged) |
| GETGST | GST rate retrieval | Available (MMSRC) |

No other CALL statements exist in the staged source.

---

*End of SGM682 Complete Functional Specification and Logical Design Document (Business View v2.0)*
*All statements traced to staged source under 01_SOURCE_FILE\SGM682_Course_Fee_By_School\; unprovable behaviour marked "Unable to determine from source code."*
