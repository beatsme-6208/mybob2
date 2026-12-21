# KSC501 -- Add KIOSK Class From Class List
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.1) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Add KIOSK Class From Class List** (menu S640) is a bulk load tool for the KIOSK
course schedule. A school administration user enters a KIOSK upload date (from when
the classes appear on the KIOSK) and a KIOSK remove date (when they are taken off),
searches the class master for candidate classes (by school, course, course unit,
month and/or day of week), marks the classes to load, reviews the system-computed
monthly fee and seat figures per class, optionally reduces the KIOSK seat allocation,
and accepts. For each accepted class the system reserves KIOSK seats on the class
master, computes the student birth-date window from the course unit age range, and
writes one active KIOSK class schedule record with full audit fields. The program then
returns to the date screen so further batches can be loaded in the same session.

The module has no CLP wrapper and no program-level authentication; access is by menu
and object authority, with an in-program cross-school authorisation check (SGM527) for
the search school and for every candidate class. A critical source-level finding
concerns the accept-time class master update: as written, the normal (record found)
path invokes the record lock audit handler (DEV500) and returns to the start screen,
so the seat reservation and the KIOSK write execute only on the not-found branch
(sections 23.4 and 17; Business Rule BR-015).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| KSC501.RPG | 1,366 | Main and only program (RPG OPM): date entry, candidate search, selection, review, accept/load |
| KSC501FM.DSPF | 362 | Display file: SCRN0 (dates), SCRN1+SCRN2 (search + subfile), SCRN3 (list control), SCRN4 (available searches, Cmd 04 overlay), SCRN5+SCRN6 (review + subfile), SCRN7 (review control) |

There is NO CLP staged for this module (`01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_
Class_List\` contains only the RPG and the DSPF).

### 1.2 Scope

In scope: the complete KSC501 screen flow, all input validation, the candidate class
filter rules, the fee resolution, the seat reservation and KIOSK record write, the
record lock handling, audit fields, and the dependency inventory.
Out of scope / not traceable: the internal behaviour of SWS562 (course unit search,
not staged) and DEV504CL (lock-holder display, called by DEV500, not staged) --
"Unable to determine from source code." The KIOSK registration side that increments
the registered count on KIOSK records is a different module.

## 2. Program Overview

### 2.1 Entry Point

Menu S640 calls KSC501 directly. No CLP is staged and the RPG contains no
authentication call (no SGM580, no GETUSR). Access is enforced by the calling menu and
IBM i object authority (see section 18).

### 2.2 KSC501 (RPG OPM, 1,366 lines)

A fixed-format OPM display program, written 28/12/2018 by Janice Tay, amended by TAYLH
between 19/06/2019 and 12/04/2024 (header amendment table in the source). Structure:

- **Initialisation (main section):** screen header (MENUCTL key 1); internal user
  number from MENUPRF on the signed-on user ID (zero on miss); default school from
  the school-user logical SCHUALL1 (user + "Y"); fixed class type "N " (normal);
  system date via DAT508 + DAT507 (8-digit YYYYMMDD and YYMM); current date/century
  from INVDAT (subroutine RTRGST, key 1; the retrieved values are not used further in
  the staged logic -- see section 23.2); page size 9; call to the first screen.
- **Date entry loop (tag START, screen SCRN0):** upload/remove date validation
  (section 10, V01-V09); on Cmd 07 the month window defaults are computed and the
  search screen is prepared (subroutine TOGGLE initialises mode 1, subroutine NEWOPT
  + LDSFLE build the first candidate page).
- **Search screen (tag SCR01, SCRN1 + subfile SCRN2):** search keys and popups
  (Cmd 02 school via SGM526, Cmd 03 course unit via SWS562, Cmd 06 course via
  SWS561, Cmd 04 available-searches overlay via subroutine KEYS, Cmd 05 search-mode
  toggle), key validation (V10-V17, mode-dependent), candidate list build
  (subroutines NEWOPT, LDSFLE, WRTDTL; filter rules BR-006..BR-009, BR-010), selection
  processing (age range validation on selected rows; "I" selection opens class detail
  SGM601), review list build (subroutines GETFEE, CRTLS6).
- **Review screen (tag SCR02, SCRN5 + subfile SCRN6 + control SCRN7):** allocation
  validation (V20), and on Cmd 07 the accept/load loop: class master chain, DEV500
  lock handler, reserved-count update, KIOSK record build (subroutine CMPBFD for the
  birth-date window, subroutine INTCLD for field initialisation), WRITER on KSCKLD;
  then back to the date screen.
- **Subroutines:** NEWOPT (reset and set up candidate search), LDSFLE (load one page
  of candidates with all filter rules), WRTDTL (write one candidate row, teacher name
  via STCMST/ARR004), CRTLS6 (build one review row), GETFEE (fee resolution), INTCLD
  (initialise KIOSK record fields), CMPBFD (compute birth date from/to), RTRGST
  (current date/century from INVDAT), TOGGLE (search mode switch, wraps mode 1/2,
  used by Cmd 05 and by KEYS; see BR-019), SETSRC (clear inactive key fields), KEYS
  (Cmd 04 "Display Available Searches" screen driver, lines 1322-1343).

### 2.3 KSC501FM (DSPF, 362 lines)

| Record format | Purpose |
|---|---|
| SCRN0 | First screen: KIOSK upload date, KIOSK remove date, error line, system date/time. Keys: Cmd 01 Return, Cmd 07 Accept |
| SCRN1 | Search screen (SFLCTL of SCRN2, 9 lines/page): school, course, course unit, month, day fields (mode 1) and school/class number fields (mode 2, protected in mode 1), both KIOSK dates, "Now Searching on.." description. Keys: Cmd 01, Cmd 02 (school search), Cmd 03 (course unit, mode 1), Cmd 04 (available searches), Cmd 05 (search-mode toggle), Cmd 06 (course, mode 1), Cmd 07, Roll keys |
| SCRN2 | Subfile row: selection mark (X or I), school, class number, unit short name, actual start date, day, start time, studio, teacher name, class max/current/reserved |
| SCRN3 | Exit control behind the search subfile: command legend (Cmd 01/02/03/06/07, Cmd 04 Search Key Fields, Cmd 05 Toggle Search), "'X' = Select", "'I' = Class Details" |
| SCRN4 | "Display Available Searches" overlay (CF01 KEEP BLINK OVERLAY; two selectable key descriptions) -- shown by Cmd 04 (subroutine KEYS); the selected key is applied via the mode toggle |
| SCRN5 | Review screen (SFLCTL of SCRN6, 10 lines/page): school number + name, both KIOSK dates. Keys: Cmd 01 (via SCRN7), Cmd 07 Accept (when list present) |
| SCRN6 | Review subfile row: class number, unit short name, actual start date, day, start time, teacher name, monthly fee without GST, peak code, period months, class max, enrolled+reserved, KIOSK count (editable) |
| SCRN7 | Exit control behind the review subfile: Cmd 01 Return, Cmd 07 Accept (when list present) |

## 3. Functional Specification

### 3.1 First Screen: KIOSK Dates (SCRN0)

Shows the system date/time and two date fields: KIOSK upload date and KIOSK remove
date, plus an error line.

1. Cmd 01 (Return): end the program; nothing is loaded.
2. Upload date validation (V01-V04): not blank; valid DDMMYYYY; within the allowed
   year range; on or after the system date. On failure the error is shown and the
   screen is redisplayed.
3. Remove date validation (V05-V09): not blank; valid DDMMYYYY; year-range/future
   check (helper SST510 supplies its own error text); later than the upload date;
   strictly after the system date.
4. Cmd 07 (Accept): default the search month to the upload date's month; initialise
   the candidate window (first day of month through +30 days); switch to search mode
   1 (school/course/unit/month/day); build the first candidate page; go to the search
   screen.

### 3.2 Search Screen and Candidate List (SCRN1 + SCRN2)

The user may type keys directly or use the popups:

- Cmd 02 (School): school number search (SGM526) for the user's authorised schools;
  the result fills the school field.
- Cmd 03 (Course Unit, mode 1): course unit short name search (SWS562); the result is
  resolved against the course unit short-name logical and, when found, fills the unit
  short name and the course number.
- Cmd 06 (Course, mode 1): course short name search (SWS561); the result fills the
  course short name and the course number.
- Day field: entering the literal "?" opens the day-code popup (TBLF03 over the
  SZDAYC table); on cancel the previous day value is restored.

Per screen entry, validation V10-V17 runs (school exists and is authorised; course
valid and KIOSK-enabled; unit valid; month range; day code valid). Then the candidate
list is (re)built:

**Candidate filter rules (subroutine LDSFLE).** The program walks the school class
master logical (SGMCLML1 keyed on class type "N " and the entered school/course/unit;
mode 2, selected via Cmd 05, uses SGMCLML4 on store + class number -- see BR-019) and
a class becomes a candidate only if ALL of the following hold:

1. class status is "A" (active);
2. class type is "N" (normal);
3. class actual start date >= upload date AND < remove date;
4. class actual end date >= upload date AND >= remove date;
5. no active KIOSK class schedule record exists for the class (dedupe via KSCKLDL1,
   status "A");
6. the class master record (SGMCLS) exists for the class;
7. vacant seats exist: class size - current - reserved > 0;
8. the class resolves to a course unit (SGMCCU) and to a course (SGMCCT), and the
   course exists in the KIOSK course header (KSCCSH) with status "A" (per-record gate,
   lines 847-853; silent skip; BR-010);
9. the entered filters (school, course number, unit number) match when given;
10. when a month was entered, the class actual start date falls inside that month
    window (first day of month through +30 days);
11. the user is authorised for the class's school (SGM527; silent exclusion).

For each surviving class the program selects the class schedule row to display: the
row for the selected day whose end date is not before the remove date (and start date
earlier than end date); if no forward row qualifies, the most recent schedule row is
found by backward read (SGMCLJL1, then SGMCLJ on class + day). The candidate row shows
the selection mark (blank), school, class number, unit short name, actual start date
(converted to DDMMYYYY), day, start time, studio, teacher name (teacher master chain,
falling back to the name-assembly utility ARR004), and the class size / current /
reserved counts.

### 3.3 Selection and Age Range Check

The user positions a candidate row and marks it "X" to select it (or removes the
mark). When the user leaves the list (any non-Return command with selections
present), every selected row is checked: the course unit must have an age group
master record (error 14, row flagged) and a usable age range (error 13, row flagged;
a usable range is not "both bounds zero or upper below lower"). A row marked "I"
instead of "X" opens the class detail popup (SGM601) for that class; the mark is
cleared before the call (lines 587-592; the control-screen legend shows "'I' = Class
Details").

### 3.4 Review Screen (SCRN5 + SCRN6)

For every selected class the program resolves the monthly fee (subroutine GETFEE) and
builds a review row (subroutine CRTLS6):

- **Fee (GETFEE):** walk the course unit fee table on unit + school (the search
  school) + peak code, for a fee record whose effective window (fee start date
  through fee end date, zero end date = open) contains the class actual start date;
  fee = tuition + facility + miscellaneous + assessment (without GST). If no
  store-specific fee matches, repeat with school = zero (all stores). If the fee
  stays zero, the class is skipped silently (no review row, no KIOSK record).
- **Row fields:** class number, unit short name, actual start date, day, start time,
  teacher name, class size, enrolled + reserved count, monthly fee, unit type, peak
  code, period months (fee term of the course via the fee term table), and the
  default KIOSK count = class size - current - reserved (available seats).

The review screen shows the school number and name, both KIOSK dates, and the paged
list. The KIOSK count per row is editable (V20: it may be reduced, never raised above
the available seats; error 15). Cmd 01 returns to the search screen (nothing loaded).
Cmd 07 (Accept) runs the load.

### 3.5 Accept and Load

For each review row with a non-zero KIOSK count:

1. Chain the class master record for the class.
   - **Record found (normal case):** invoke the record lock audit handler (DEV500)
     with the warning "Determine who is using CLASS Master before re-do." DEV500
     (staged; JDA "AUDIT RECORD LOCK MESSAGES") displays its message screen where the
     user may cancel the request (Cmd 1, allowed here), display who holds the record
     (Cmd 3, which calls DEV504CL), or retry (Cmd 5). KSC501 does not inspect the
     returned key: after DEV500 returns it goes back to the first screen (tag START),
     abandoning the remaining rows of the batch.
   - **Record not found:** increase the reserved count by the KIOSK allocation and
     update the class master (note: an OPM update of a record that does not exist has
     no effect -- see section 23.2).
2. Build the KIOSK class schedule record: status "A"; KIOSK start date = upload date;
   KIOSK remove date = remove date; school = search school; unit short name, course
   unit number, unit type, course short name (via unit -> course lookup); peak code;
   class actual start date; day, start and end times (from the selected schedule row);
   monthly fee; allocated count and balance count = the KIOSK allocation; class
   number; birth date from/to from subroutine CMPBFD; create and update audit =
   current user, system date, clock time.
3. Write the record to KSCKLD.
4. Initialise the record fields (subroutine INTCLD) and continue with the next row.

After the loop (or after any interruption on the lock path) the program returns to
the first screen for the next batch. Cmd 01 at any screen ends the program.

### 3.6 Birth-Date Computation (subroutine CMPBFD)

For the course unit of the class being written:

- no age range record: both birth dates stay zero;
- age range present and upper bound >= lower bound > 0:
  - **birth date from** (oldest student): if the upper bound is 13 or higher, the
    birth date from is zero (unrestricted; amendment 23/01/2024). Otherwise the class
    actual start date (YYYYMMDD) is converted to MDY with its century, the upper
    bound in months (capped at 999 months) is subtracted (DATE06), the result is
    converted back to YYYYMMDD with century 1900, and the day-of-month is normalised to
    the first of the month: the computed 6-digit date is copied to a working field,
    the day is set explicitly to 01, and the result is copied back (amendment
    31/07/2019, active code at lines 1245-1248). The day=01 assignment is active
    source, not commented-out code).
  - **birth date to** (youngest student): the class actual start date minus the lower
    bound in months (capped at 999), same conversions.

## 4. Logical Application Structure

```
Menu S640 "Add KIOSK Class From Class List"
  +-- KSC501 (RPG, direct -- no CLP, no program-level auth)
        +-- MENUCTL / MENUPRF / SCHUALL1 .... screen header, internal user, default school
        +-- INVDAT ...................... current date/century (RTRGST)
        +-- DAT508, DAT507 .............. system date (DDMMYYYY -> YYYYMMDD)
        +-- SGM525, DAT506, SST510 ...... date validity / year range / future checks
        +-- SGM526 ...................... school search popup (Cmd 02)
        +-- SWS562 ...................... course unit search (Cmd 03) [Not found]
        +-- SWS561 ...................... course search (Cmd 06)
        +-- SGM527 ...................... school access authority (entry + per candidate)
        +-- TBLF03 / TBLF04 ............. day-code popup ( ? ) and validation
        +-- TBLSTR ...................... school number validity / school name
        +-- SGMCCT(+L1) / SGMCU(+L1) .... course / unit short-name resolution
        +-- KSCCSH ...................... KIOSK-enabled course gate [def Not found]
        +-- SGMCLM(+L1, +L4) ............ candidate class search
        +-- SGMCLS ...................... class master (read + reserved count update)
        +-- SGMCLJ(+L1) ................ class schedule rows
        +-- STCMST / ARR004 ............. teacher name
        +-- SGMCCA ...................... age range (validation + birth dates)
        +-- SGMCUF / SGMFTM ............. fee resolution / period months
        +-- KSCKLD(+L1) ................ dedupe check (read) and KIOSK load (write)
        +-- DEV500 (+ DEV504CL) ......... record lock audit handler [DEV504CL Not found]
        +-- DATCHG / DATE06 / DAT512 .... birth-date arithmetic
        +-- SGM601 ...................... class detail popup ("I" selection, line 590)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs KSC501 directly. The program resolves the internal user number and the
default school, then shows the date screen. The user enters the KIOSK upload date
(required, valid, on/after today) and remove date (required, valid, in the future,
after the upload date) and accepts. The search screen opens in mode 1 (school /
course / course unit / month / day). The user types or popups the keys; the entered
school must exist in the school table and the user must be authorised for it; an
entered course must be valid and KIOSK-enabled; the month must be a valid month not
before the current one; a day code must be valid (or picked via the "?" popup). The
candidate list is rebuilt on every entry: only active normal classes that run
throughout the upload window, are not already on the KIOSK, have vacant seats, resolve
to unit and course, match the entered filters, and belong to a school the user is
authorised for are listed, each with its schedule row (day, times, studio, teacher).
The user marks classes "X". Selected classes must have a usable age range (error
otherwise). The review screen lists the selected classes with the resolved monthly
fee (store-specific, else all-store; classes with no fee are silently omitted), the
period months, the seat figures, and the default KIOSK count (available seats), which
may be reduced but not raised. On Accept, per class: the class master record is
chained; the found path shows the record lock audit message (DEV500) and returns to
the date screen (abandoning the batch remainder); the not-found path increases the
reserved count. Then a KIOSK class schedule record is written with status "A", the
upload/remove dates, the schedule detail, the fee, the allocation, the birth-date
window, and audit fields. The program returns to the date screen for the next batch;
Cmd 01 anywhere ends it.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S640 Add KIOSK Class From Class List] --> B[KSC501 direct, no CLP]
    B --> C[Resolve internal user number and default school]
    C --> D[Screen 0: enter KIOSK upload date and remove date]
    D --> E{Dates valid: upload >= today, remove in future and after upload}
    E -- no --> D
    E -- yes --> F[Screen 1: search by school, course, unit, month, day]
    F --> G{School exists and user authorised}
    G -- no --> F
    G -- yes --> H{Course entered: valid, KIOSK-enabled and active}
    H -- no --> F
    H -- yes --> I[Build candidate list: active normal classes, date window, not on KIOSK, seats available, authorised school]
    I --> J{Candidate list not empty}
    J -- no --> F
    J -- yes --> K{User marks classes X; selected units have usable age range}
    K -- error --> F
    K -- ok --> L[Build review list: fee lookup store-first, KIOSK count = available seats]
    L --> M{Any class with a resolved fee}
    M -- no --> F
    M -- yes --> N[Review screen: KIOSK count within available seats]
    N -- no --> N
    N -- yes --> O[Cmd 07 Accept: per class, chain class master]
    O --> P{Class master record found}
    P -- yes --> Q[DEV500 lock audit message, then return to Screen 0, batch remainder abandoned]
    P -- no --> R[Increase reserved count, build and write KIOSK record with birth-date window]
    R --> S{More accepted rows}
    S -- yes --> O
    S -- no --> T[Return to Screen 0 for next batch]
    T --> D
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Upload date not blank | user input | error 08, re-enter |
| D2 | Upload date valid DDMMYYYY | SGM525 | error 11, re-enter |
| D3 | Upload date within year range | DAT506 | error 11, re-enter |
| D4 | Upload date on or after system date | DAT508/DAT507 system date | error 12, re-enter |
| D5 | Remove date not blank | user input | error 09, re-enter |
| D6 | Remove date valid DDMMYYYY | SGM525 | error 11, re-enter |
| D7 | Remove date year range / future | SST510 (supplies text) | error, re-enter |
| D8 | Remove date after upload date | date compare | error 10, re-enter |
| D9 | Remove date greater than system date | system date | error 17, re-enter |
| D10 | Cmd 07 (Accept) on date screen | command key | re-enter (Cmd 01 ends) |
| D11 | School number non-zero and in school table | TBLSTR chain | error 01, re-enter |
| D12 | User authorised for entered school | SGM527 | error 07, re-enter |
| D13 | Course short name resolves | SGMCCTL1 chain | error 05, re-enter |
| D14 | Course KIOSK-enabled and active | KSCCSH chain + status "A" | error 18, re-enter |
| D15 | Course unit short name resolves | SGMCCUL1 chain | error 02, re-enter |
| D16 | Month between 01 and 12 | input | error 03, re-enter |
| D17 | Month not before system month | system YYMM | error 06, re-enter |
| D18 | Day code valid (SZDAYC) | TBLF03/TBLF04 | error 04, re-enter |
| D19 | Candidate list not empty | subfile count | re-enter (no detail) |
| D20 | Selected unit has age range record | SGMCCA chain | error 14, row flagged |
| D21 | Selected unit age range usable | bounds check | error 13, row flagged |
| D22 | Fee resolved (non-zero) | SGMCUF walk | row silently skipped |
| D23 | Review list not empty | row count | back to search |
| D24 | KIOSK count <= available seats | row compare | error 15, row flagged |
| D25 | Cmd 07 (Accept) on review screen | command key | re-enter (Cmd 01 back) |
| D26 | KIOSK count non-zero for the row | row value | row skipped |
| D27 | Class master record found | SGMCLS chain | found: DEV500 + return to start; not found: reserved count update |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | KSC501 start | Date entry (SCRN0) |
| Date entry | Cmd 01 | Ended (nothing loaded) |
| Date entry | validation failure | Date entry (error shown) |
| Date entry | Cmd 07, all validations pass | Search screen (first candidate page) |
| Search screen | Cmd 01 | Date entry |
| Search screen | key validation failure | Search screen (error shown) |
| Search screen | candidate list empty | Search screen (no detail) |
| Search screen | selection with age range error | Search screen (row flagged, error shown) |
| Search screen | selection OK, leave list | Review screen (built; classes without fee omitted) |
| Review screen | Cmd 01 | Search screen |
| Review screen | KIOSK count too large | Review screen (row flagged, error shown) |
| Review screen | Cmd 07, counts valid | Loading (per selected row) |
| Loading | class master found (lock path) | Date entry (batch remainder abandoned) |
| Loading | all rows processed | Date entry (next batch) |
| Date entry | Cmd 01 | Ended |

## 8. Business Rules

(Embedded in full from `KSC501-Business-Rules-Wiki.md`.)

### BR-001: No Program-Level Authentication; Menu and Object Authority Only
The module runs without a CLP wrapper and the RPG contains no authentication call
(neither the school user authority program nor a user group check). Only IBM i object
authority and the calling menu gate access to the program itself.
Source: KSC501.RPG (whole file -- no CALL SGM580 / GETUSR); no CLP staged in
`01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_Class_List\`.

### BR-002: Cross-School Authorisation Check (SGM527) Applies Twice
The user's school access authority is checked (a) for the school entered on the
search screen -- failure shows "You are not authorised to access this school." and
blocks the search; and (b) for every candidate class found -- classes in schools the
user is not authorised for are silently excluded from the candidate list.
Source: KSC501.RPG lines 407-416 (entry check, SGM527 with user + school, error 07)
and lines 901-908 (per-record check in subroutine LDSFLE, record skipped on "N").

### BR-003: KIOSK Upload Date Is Mandatory, Valid, And On/After Today
The KIOSK upload date must not be blank, must be a valid calendar date in DDMMYYYY
format, must pass the year-range check, and must be on or after the system date
(prior to 02/07/2019 the rule was strictly after; it was relaxed to on-or-after).
Source: KSC501.RPG lines 180-219 (ERR,08 / ERR,11 / ERR,12; active comparison at line
215 IFLT system date; commented-out IFLE line 214 shows the 19/06/2019 version).

### BR-004: KIOSK Remove Date Is Mandatory, Valid, In The Future, And After Upload
The KIOSK remove date must not be blank, must be a valid calendar date, must pass the
year-range/future check (helper SST510 returns its own error text), must be later than
the upload date, and must be strictly after the system date (rule added 03/01/2024).
Source: KSC501.RPG lines 223-267 (ERR,09 / ERR,11 / ERR,10; future check at lines
263-267, ERR,17).

### BR-005: The Search Defaults To The Upload Date's Month
If the user does not enter a year/month on the search screen, the month defaults to
the upload date's month and the candidate window defaults to the first day of that
month through 30 days after. If a month is entered, it must be between 01 and 12 and
must not be before the current system month ("Yr/Month must be greater than system
month.").
Source: KSC501.RPG lines 274-282 (default window from upload date month), lines
465-479 (month validation, ERR,03 / ERR,06), lines 515-521 (window rebuild from
entered month).

### BR-006: Only Active Normal Classes Are Candidates
A class appears in the candidate list only if its class status is "A" (active) -- any
other status is skipped (before 11/04/2024 only status "D" was skipped) -- and its
class type is "N" (normal). Classes that cannot be matched to a course unit, a course,
or a class master record are also skipped.
Source: KSC501.RPG lines 796-805 (status check, with 110424 amendment), lines 840-846
(course unit and course chain lookups, skip on miss), lines 823-824 (class master
chain).

### BR-007: The Class Date Window Must Overlap The Upload Window
A candidate class is skipped unless its actual start date is at or after the upload
date and before the remove date, and its actual end date is at or after the upload
date and at or after the remove date. In other words, the class must still be running
throughout the period it would appear on the KIOSK. (The "class actual start date
<= remove date" condition was added 18/04/2023; the end-date-vs-upload-date condition
was added 11/04/2024.)
Source: KSC501.RPG lines 807-814 (skip conditions 020719 / 180423 / 110424).

### BR-008: Classes Already On The KIOSK Are Excluded
If an active KIOSK class schedule record (status "A") already exists for the class,
the class is not offered as a candidate, so a class cannot be loaded onto the KIOSK
twice.
Source: KSC501.RPG lines 816-818 (chain on class number + status "A" against the
active KIOSK schedule logical view; skip when found).

### BR-009: Vacant Seats Must Exist
A class is skipped when its seat balance (class size minus current enrolment minus
reserved count) is zero or less. The class release-status filter that used to skip
unreleased classes ("N") was removed on 10/04/2023 and is commented out.
Source: KSC501.RPG lines 827-833 (balance computation and skip), lines 835-838
(commented-out release status check).

### BR-010: The Course Must Be A KIOSK-Enabled Course
When a course short name is entered (mode 1), it must resolve to a course master
record, and the course must exist in the KIOSK course schedule header with status "A"
(active); otherwise "This course not allow for KIOSK class schedule." is shown and the
search is blocked (entry validation, added 12/04/2024). The same gate also runs
per-record inside the candidate-list build (added 12/04/2024): a candidate whose
course has no KIOSK course header record, or whose header status is not "A", is
silently skipped; this also covers mode 2 candidates, since mode 2 has no course
field to check at entry.
Source: KSC501.RPG lines 419-443 (entry check, ERR,18; active), lines 847-853
(per-record check; active, silent skip).

### BR-011: Day Code Validation (Including The "?" Popup)
An entered day-of-week code must exist in the day-code reference table (SZDAYC).
Entering the literal "?" opens the day-code popup to pick a valid code; if the user
cancels the popup, the previous day value is restored. When a day is specified it is
used to match (or, failing forward matches, to walk back to) the class schedule row.
Source: KSC501.RPG lines 483-510 (TBLF03 popup and TBLF04 validation, ERR,04), lines
921-956 (schedule row match / read-back on class number + day).

### BR-012: Course Unit Must Have A Valid Age Range (Selected Rows)
For every selected class, the course unit must have an age group master record (error
"Course unit age group record not found.") and that record must carry a usable age
range (both bounds zero or the upper bound lower than the lower bound is rejected
with "Course unit does not have age range in age group master.").
Source: KSC501.RPG lines 567-583 (SGMCCA chain, ERR,14 / ERR,13, row flagged in the
subfile).

### BR-013: Monthly Fee Is Store-Specific First, All-Store Second; No Fee Means No Load
The KIOSK monthly fee is looked up in the course unit fee table by course unit +
school + payment period, for a fee record whose effective period contains the class
actual start date; if no store-specific fee matches, the all-store fee (school =
zero) is tried. Fee = tuition + facility + miscellaneous + additional service
components, without GST. If no fee record matches at all (fee stays zero), the class
is silently skipped and no KIOSK record is written for it.
Source: KSC501.RPG subroutine GETFEE, lines 1079-1132; skip on zero fee at lines
611-614.

### BR-014: KIOSK Allocation Cannot Exceed Available Seats
On the review screen the KIOSK seat count defaults to the available seats (class size
minus current enrolment minus reserved count) and is editable; it may be reduced but
not raised. An allocation larger than the available seats is rejected with
"Allocate count to KIOSK cannot > allow count."
Source: KSC501.RPG subroutine CRTLS6 lines 1020-1025 (default allocation = size -
current - reserved), review validation lines 639-648 (ERR,15).

### BR-015: The Class Master Update Is Guarded By A Record Lock Handler
Before reserving seats, the program chains the class master record for the class.
When the record is found (the normal case) it invokes the record lock audit handler
(DEV500, warning message "Determine who is using CLASS Master before re-do.") and
then returns to the first screen, abandoning the remaining writes of the batch; when
the chain does not find the record, the reserved count is increased by the KIOSK
allocation and the class master is updated. DEV500 is staged (JDA "AUDIT RECORD LOCK
MESSAGES" handler, written 28/03/1989): it displays a lock message screen where the
user may cancel the request (Cmd 1, allowed here because the program passes 'Y'),
display who holds the record (Cmd 3, which calls DEV504CL), or retry (Cmd 5). KSC501
does not inspect the returned key -- after DEV500 returns, control unconditionally
goes back to the first screen. Consequence, as written: for a class whose master
record exists (the normal case) acceptance shows the lock message and stops, and the
seat reservation and the KIOSK record write only execute on the not-found branch.
This asymmetry is a critical source-level finding; see the Functional Specification,
Technical Observations.
Source: KSC501.RPG lines 664-684 (chain, DEV500 call, GOTO START, N-not-found
update); DEV500.RPG (staged in 01_SOURCE_FILE\_SUBPROGRAMS, keys 1/3/5, DEV504CL
call).

### BR-016: One Active KIOSK Schedule Record Per Class With Full Audit Trail
Each accepted class produces one KIOSK class schedule record: status "A", KIOSK start
date = upload date, KIOSK remove date = remove date, class actual start date, day,
start/end time, monthly fee, course/course unit/short names, payment period, period
months, class number, allocated KIOSK count (also stored as the balance count), and
create and update audit fields = current user, system date and time.
Source: KSC501.RPG lines 685-718 (record build and WRITER), subroutine INTCLD lines
1048-1075 (initialisation).

### BR-017: Student Birth-Date Window Comes From The Course Unit Age Range
For each written class, the birth-date-from (oldest student) is computed by
subtracting the age-range upper bound (in months) from the class actual start date,
and the birth-date-to (youngest student) by subtracting the age-range lower bound (in
months) from the same date. Where the age-range upper bound is 13 or higher, the
birth-date-from is set to zero (unrestricted). The month delta is capped at 999
months (about 83 years). The 31/07/2019 amendment normalised the computed
birth-date-from to the first day of its month: the computed 6-digit date is copied to
a working field, the day of month is set explicitly to 01, and the result is copied
back (active code, lines 1245-1248).
Source: KSC501.RPG subroutine CMPBFD, lines 1179-1289 (230124 amendment for age
>= 13; 310719 day normalisation, active day=01 assignment at line 1247).

### BR-018: After A Load, The User Returns To The Date Screen For The Next Batch
After writing the accepted records (or after any interruption), the program returns
to the first screen (upload/remove date entry) so that a further batch with a
different date window can be loaded in the same session. Cmd 01 on any screen ends
the program.
Source: KSC501.RPG line 724 (GOTO START after the write loop), lines 170-176 and
632-633 (Cmd 01 exits at START / SCR02).

### BR-019: Two Search Modes Are Available (School/Course/Unit/Month/Day and School/Class Number)
The program supports two search modes: mode 1 (school / course / course unit / month
/ day) and mode 2 (school / class number). The mode indicator is initialised to mode 1
every time the search screen is entered (lines 288-290). Cmd 05 swaps the entered
school and class-number values and toggles the mode (lines 384-390); Cmd 04 opens the
"Display Available Searches" overlay (SCRN4) where the user selects a key description,
which is then applied through the same toggle path (subroutine KEYS, lines 1322-1343).
Both commands go through subroutine TOGGLE, which wraps the mode between 1 and 2
(lines 1155-1158) and sets the 41/42 indicators that enable the mode-1 or mode-2
screen fields. In mode 2 the candidate list is read from SGMCLML4 (store + class
number, line 791) and the school number is validated (lines 525-539).
Source: KSC501.RPG lines 350-356 (Cmd 04, active), 382-390 (Cmd 05, active), 288-290
(mode initialised to 1), 1147-1173 (subroutine TOGGLE), 1317-1343 (subroutine KEYS),
525-540 (mode 2 school validation), 791 (mode 2 candidate read); KSC501FM.DSPF lines
214-218 (Cmd 04 / Cmd 05 legend on SCRN3), 174-187 (mode 2 fields, protected in mode
1).

### BR-020: Internal User Number Comes From The Menu Preference File
The user's internal user number (used for the authorisation checks and written as the
audit user) is resolved by chaining the menu preference file on the signed-on user
ID. When the user has no menu preference record, the internal user number is zero
and the default-school lookup (school-user-all logical, user + "Y") yields no school;
the screen still opens and validation then drives the outcome.
Source: KSC501.RPG lines 113-118 (MENUPRF chain, INUSR# = 0 on miss), lines 117-118
(SCHUALL1 chain for default school).

## 9. User Stories

(Embedded in full from `KSC501-User-Stories.md`.)

### Epic 1: Module Access

#### US-001 | Open the module from the menu
As a school administration user, I want to open "Add KIOSK Class From Class List"
from the menu, so that I can load existing classes onto the KIOSK course schedule in
one batch.

Acceptance criteria:
- The menu option S640 starts program KSC501 directly; there is no CLP wrapper and no
  program-level authentication step in the staged source.
- The first screen shows the system date/time and the two date fields (KIOSK upload
  date, KIOSK remove date) with Cmd 01 (Return) and Cmd 07 (Accept).
- The user's internal user number is resolved from the menu preference file; if the
  user has no menu preference record, the internal user number is treated as zero.
- The screen header control record (screen 1) is loaded and displayed.

### Epic 2: Date Window Entry

#### US-002 | Enter the KIOSK upload and remove dates
As a school administration user, I want to specify the period during which the
classes will appear on the KIOSK, so that the schedule records carry correct start
and remove dates.

Acceptance criteria:
- Upload date: required; must be a valid calendar date; must pass the year-range
  check; must be on or after the system date (error "Kiosk upload date must be >=
  system date." otherwise).
- Remove date: required; must be a valid calendar date; must pass the year-range
  check (helper supplies its own error text); must be later than the upload date
  (error "Kiosk remove date cannot be EARLIER than KIOSK upload date."); must be
  strictly after the system date (error "Kiosk remove date must be greater than
  system date.").
- If either date fails validation, the screen is redisplayed with the error and
  nothing further is processed.
- Cmd 01 on this screen ends the program without loading anything.

### Epic 3: Candidate Class Search

#### US-003 | Search candidate classes by school, course, unit, month and day
As a school administration user, I want to find classes using school number, course
short name, course unit short name, year/month and day of week, so that I can build a
targeted candidate list.

Acceptance criteria:
- School number: must be non-zero and must exist in the school table (error "Please
  enter valid school number."); the user must be authorised for the school (error
  "You are not authorised to access this school." otherwise).
- Course short name: optional; if entered it must resolve to a course (error "Please
  enter valid course.") and the course must be enabled for the KIOSK (present in the
  KIOSK course header with status "A"; error "This course not allow for KIOSK class
  schedule." otherwise).
- Course unit short name: optional; if entered it must resolve to a course unit
  (error "Please enter valid course unit.").
- Year/month: optional; if entered it must be a valid month (01-12) and not earlier
  than the current system month ("Yr/Month must be greater than system month."). If
  omitted, the month of the upload date is used.
- Day of week: optional; a valid day code from the day-code table is required
  ("Please enter valid day code."); entering "?" opens the day-code popup, and
  cancelling the popup restores the previous day value.
- Search helpers: school number search (Cmd 02), course unit search (Cmd 03), course
  search (Cmd 06).
- The candidate list is displayed as a paged subfile (9 lines per page) showing:
  selection mark, school, class number, course unit short name, actual start date,
  day, start time, studio, teacher name, and class size / current / reserved counts.

#### US-004 | Have unsuitable classes filtered out automatically
As a school administration user, I want classes that cannot go on the KIOSK to be
excluded from the candidate list, so that I only see viable options.

Acceptance criteria:
- Excluded: classes whose status is not "A" (active), or whose class type is not "N"
  (normal).
- Excluded: classes that cannot be matched to a course unit, a course, or a class
  master record.
- Excluded: classes whose actual start date is before the upload date or on/after the
  remove date, or whose actual end date is before the upload date or before the
  remove date (the class must run throughout the KIOSK window).
- Excluded: classes that already have an active KIOSK class schedule record (a class
  cannot be loaded twice).
- Excluded: classes with no vacant seats (class size minus current enrolment minus
  reserved count is zero or less).
- Excluded: classes in a school the user is not authorised for (SGM527, silent
  exclusion).
- When a day of week is specified, the schedule row shown for the class is the one
  for that day; if no forward schedule row matches, the most recent matching schedule
  row is used.
- The class release-status filter (skipping unreleased classes) is no longer applied
  (removed 10/04/2023; code commented out).

### Epic 4: Selection and Review

#### US-005 | Select classes and see their fee and seat figures
As a school administration user, I want to mark classes "X" and then see a review
list with the computed monthly fee, payment period and seat counts, so that I can
confirm the KIOSK figures before loading.

Acceptance criteria:
- A selected course unit without an age group master record is flagged with "Course
  unit age group record not found."; a record whose age range is unusable (both
  bounds zero, or upper bound lower than lower bound) is flagged with "Course unit
  does not have age range in age group master."; the screen returns to the list for
  correction.
- The review list shows, per selected class: class number, course unit short name,
  actual start date, day, start time, teacher name, monthly fee without GST, period
  (payment code), period months, class size, enrolled + reserved count, and the
  default KIOSK count (available seats = size minus current minus reserved).
- Monthly fee: the course unit fee for the school and payment period whose effective
  period contains the class actual start date (tuition + facility + miscellaneous +
  additional service components); if none, the all-store fee (school = zero) is used.
  If no fee matches at all, the class is omitted from the review list without a
  message.
- If no class survives fee resolution, the screen returns to the class list (nothing
  to review).

#### US-006 | Adjust the KIOSK seat allocation per class
As a school administration user, I want to reduce the KIOSK seat count for a class,
so that the KIOSK does not expose more seats than I want to release.

Acceptance criteria:
- The KIOSK count is editable on the review screen and defaults to the available
  seats.
- The entered count may not exceed the available seats (class size minus current
  enrolment minus reserved count); otherwise "Allocate count to KIOSK cannot > allow
  count." is shown for that row.
- The review screen shows the school number and name and both KIOSK dates in the
  header; Cmd 01 returns to the class list (nothing loaded); Cmd 07 (Accept) is
  offered once the list is present and valid.

### Epic 5: Accept and Load

#### US-007 | Accept and write the KIOSK class schedule records
As a school administration user, I want to accept the reviewed list so that the
classes are written to the KIOSK class schedule with seat reservation and audit
fields.

Acceptance criteria:
- For each accepted class with a non-zero KIOSK count, one KIOSK class schedule
  record is written: status "A", KIOSK start date = upload date, KIOSK remove date =
  remove date, class number, course/unit short names, course short name, course
  unit, payment period code and period months, actual start date, day, start/end
  time, monthly fee, allocated KIOSK count (stored as both the allocated count and
  the balance count), and create/update audit fields = current user, system date and
  time.
- Student birth-date range on the record: birth-date-from = class actual start date
  minus the age-range upper bound in months; birth-date-to = class actual start date
  minus the age-range lower bound in months; where the age-range upper bound is 13 or
  higher, birth-date-from is zero (unrestricted); the month delta is capped at 999
  months.
- The class master reserved count is increased by the KIOSK allocation when the
  class master chain does not find the record (see US-008 and the Known Gaps section
  for the found-record path).
- After the load (or after an interruption), the program returns to the date screen
  so a further batch can be loaded.

#### US-008 | Be protected when the class master is locked
As a school administration user, I want a clear message when the class master record
is in use by another user, so that I do not lose track of a class whose reservation
could not be applied.

Acceptance criteria:
- When the class master record is found during acceptance, the record lock audit
  handler (DEV500) is invoked with the warning "Determine who is using CLASS Master
  before re-do."; the handler screen lets the user cancel the request (Cmd 1,
  allowed), display who holds the record (Cmd 3, which calls DEV504CL), or retry
  (Cmd 5).
- As written in the staged source, KSC501 does not examine the handler's returned
  key: after the handler returns, the program goes back to the first screen, and the
  seat reservation and KIOSK write for that row do not execute. (DEV504CL is not
  staged; its display is: Unable to determine from source code.)
- Because of the above, for a class whose master record exists (the normal case)
  acceptance stops at the lock message; classes are only written to the KIOSK
  schedule via the not-found branch. This source-level finding is carried in the
  Functional Specification, Technical Observations.

#### US-009 | Load a second batch with a new date window
As a school administration user, I want to load another set of classes with a
different upload/remove window in the same session, so that I can manage KIOSK
availability over time.

Acceptance criteria:
- After a successful load, the first screen (dates) is redisplayed.
- Entering new dates and repeating the search loads further classes; classes already
  on the KIOSK with an active record are excluded automatically (dedupe by class
  number and status "A").
- Cmd 01 at any point ends the program; only already-written KIOSK records remain.

### Known Gaps and Business Risks (from the User Stories)

1. **Acceptance path for existing classes (US-007/US-008).** As written, the
   record-found path shows the lock message and aborts; the reserved-count increase
   and the KIOSK write only occur on the not-found path. Whether this reflects
   intended operation or a defect is: Unable to determine from source code -- confirm
   with the source owner.
2. **Silent skips.** Classes with no resolvable fee or failing the candidate filters
   are skipped without an on-screen explanation.
3. **No program-level authentication.** Only menu/object authority plus SGM527
   school checks protect the module.
4. **SWS562 (course unit search) not staged**; its behaviour is: Unable to determine
   from source code.
5. **Mode 2 school validation message mismatch**: in the "school / class number"
   search mode (reached via Cmd 05), a school number that is not in the school table
   raises the "Please enter valid course unit." text (message index mismatch in the
   staged source; see section 23.2).

## 9A. Embedded ERD (Business View)

(Embedded in full from `KSC501-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| KIOSK Class Schedule | KSCKLD | School + KIOSK start + KIOSK remove + course code + course unit (staged def); class number + status (staged logical KSCKLDL1) | Written: one record per accepted class |
| KIOSK Class Schedule (active) | KSCKLDL1 (logical on KSCKLD) | Class number + record status | Read: dedupe check (already-on-KIOSK filter) |
| Class Master | SGMCLS | Class number | Read + updated: reserved count increased by KIOSK allocation (see Key Design Notes) |
| School Class Master (search) | SGMCLM | Class number | Read: candidate class search source |
| School Class Master by type/store/course/unit | SGMCLML1 (logical on SGMCLM) | Type + store + course + unit + schedule start | Read: forward search of candidates |
| School Class Master by store/class | SGMCLML4 (logical on SGMCLM) | Store + class number | Read: candidate search (mode 2, selected via Cmd 05) |
| Class Schedule | SGMCLJ | Class + day + subject start date + start time | Read: day/time/studio/teacher per class |
| Class Schedule (recent first) | SGMCLJL1 (logical on SGMCLJ) | Class + end date DESC + start date DESC | Read: backward schedule-row search |
| Course Master | SGMCCT | Course number | Read: course short name resolution and validation |
| Course Master by short name | SGMCCTL1 (logical on SGMCCT) | Course short name | Read: short-name lookups |
| Course Unit | SGMCU | (definition not staged) | Read: unit short name resolution, unit type, course number |
| Course Unit by short name | SGMCCUL1 (logical on SGMCU) | Unit short name | Read: short-name lookups |
| Course Unit Age Range | SGMCCA | Course unit number | Read: age range for selection validation and birth-date computation |
| Course Unit Fee | SGMCUF | Unit + store + peak + fee start date | Read: monthly fee resolution (store first, all-store fallback) |
| Fee Term | SGMFTM | Fee term code | Read: period months for the course |
| KIOSK Course Header | KSCCSH | (definition not staged; chained on course short name) | Read: KIOSK-enabled course gate (status "A") |
| Teacher | STCMST | Teacher number | Read: teacher name for display |
| School (store) | TBLSTR | Store number | Read: school number validity; school name |
| School User (user-to-school) | SCHUAL (PF) / SCHUALL1 (LF) | User number, default flag, store number | Read: default school for the user |
| Menu User Preference | MENUPRF | (definition staged; chained on user ID) | Read: internal user number |
| Screen Control | MENUCTL | (key 1 record) | Read: screen header |
| Current Date | INVDAT | (key 1 record) | Read: current date and century at start-up |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD** (rendered image to be created separately:
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_CLASS_MASTER : "runs"
    SCHOOL_CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has rows"
    CLASS_SCHEDULE }o--|| TEACHER : "taught by"
    SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT : "offers"
    COURSE_UNIT }o--|| COURSE_MASTER : "belongs to"
    COURSE_UNIT ||--o| COURSE_UNIT_AGE_RANGE : "age range"
    COURSE_UNIT_FEE }o--|| COURSE_UNIT : "prices"
    COURSE_UNIT_FEE }o--o| SCHOOL : "for store or all"
    COURSE_MASTER }o--|| FEE_TERM : "billed per"
    KIOSK_COURSE_HEADER }o--|| COURSE_MASTER : "enables for kiosk"
    CLASS_MASTER ||--o{ KIOSK_CLASS_SCHEDULE : "pushed to"
    KIOSK_CLASS_SCHEDULE }o--|| SCHOOL : "appears at"
    SCHOOL_USER ||--o{ SCHOOL : "authorised for"
    SCHOOL_USER ||--o| SCHOOL : "defaults to"

    SCHOOL {
        int StoreNumber PK
        string StoreName
    }
    SCHOOL_CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber FK
        int CourseNumber FK
        int CourseUnitNumber FK
        string ClassType
        date ActualStartDate
        date ActualEndDate
        string Status
    }
    CLASS_SCHEDULE {
        int ClassNumber FK
        string DayCode
        date SubjectStartDate
        time SubjectStartTime
        int StudioStore
        int StudioNumber
        int TeacherNumber FK
        date SubjectEndDate
        time SubjectEndTime
    }
    TEACHER {
        int TeacherNumber PK
        string FirstName
        string LastName
        string OtherName
    }
    COURSE_MASTER {
        int CourseNumber PK
        string CourseShortName UK
        string CourseType
        int FeeTermCode FK
        string Status
    }
    COURSE_UNIT {
        int UnitNumber PK
        string UnitShortName
        int CourseNumber FK
        string UnitType
    }
    COURSE_UNIT_AGE_RANGE {
        int CourseUnitNumber PK
        decimal AgeFrom
        decimal AgeTo
    }
    COURSE_UNIT_FEE {
        int UnitNumber FK
        int StoreNumber
        string PeakStatus
        date FeeStartDate
        decimal TuitionFee
        decimal FacilityFee
        decimal MiscFee
        decimal AssessmentFee
        date FeeEndDate
    }
    FEE_TERM {
        int FeeTermCode PK
        string FeeTermDescription
        int NoOfMonthsCharged
    }
    KIOSK_COURSE_HEADER {
        string CourseShortName
        string KioskStatus
    }
    CLASS_MASTER {
        int ClassNumber PK
        int StoreNumber
        int CourseUnitNumber
        date ActualStartDate
        date ActualEndDate
        int MaximumSize
        int CurrentSize
        int ReservedSize
        string ReleaseForBooking
        string Status
    }
    KIOSK_CLASS_SCHEDULE {
        int StoreNumber
        date KioskStartDate
        date KioskRemoveDate
        string CourseShortName
        string UnitShortName
        int ClassNumber
        int AllocatedCount
        int BalanceCount
        decimal MonthlyFeeWithoutGST
        date BirthDateFrom
        date BirthDateTo
        string Status
        date CreatedDate
        int CreatedBy
    }
    SCHOOL_USER {
        int UserNumber
        string DefaultFlag
        int StoreNumber
    }
```

Note: attribute names in the diagram are business terms, not RPG field names; the
mapping to physical fields is in 9A.3. CURRENT_DATE (INVDAT), MENU_USER (MENUPRF) and
SCREEN_CONTROL (MENUCTL) are single-record control files used at start-up and are
intentionally not part of the entity relationship diagram.

### 9A.3 Entity Definitions

#### 9A.3.1 KIOSK Class Schedule (KSCKLD)

The target of this module: the list of classes exposed to the KIOSK.

| Field (physical) | Type | Business meaning |
|---|---|---|
| KSCSTR | 3,0 | School (store) number |
| KSCSTD | 8,0 | KIOSK publish (upload) date, YYYYMMDD |
| KSCRVD | 8,0 | KIOSK remove date, YYYYMMDD |
| KSCCSN | 8 | Course short name |
| KSCCSU | 8 | Course unit short name |
| KSCCRU | 6,0 | Course unit number |
| KSCPEK | 1 | Peak / non-peak code |
| KSCPYP | 2,0 | Payment period (fee term code) |
| KSCCTY | 1 | Course type |
| KSCDTE | 8,0 | Schedule date (class actual start date), YYYYMMDD |
| KSCDAY | 1 | Day of week code |
| KSCSTM | 4,0 | Start time (HHMM) |
| KSCETM | 4,0 | End time (HHMM) |
| KSCFEE | 7,2 | Monthly fee without GST |
| KSCBDF | 8,0 | Birth date from (oldest student), YYYYMMDD |
| KSCBDT | 8,0 | Birth date to (youngest student), YYYYMMDD |
| KSCALC | 3,0 | Allocated count (KIOSK seats) |
| KSCRGC | 3,0 | Registered count (KIOSK registrations) |
| KSCBLC | 3,0 | Balance count (allocated minus registered) |
| KSCSTS | 1 | Record status (written as "A" = active) |
| KSCCDT | 8,0 | Created date (system date) |
| KSCCTI | 6,0 | Created time |
| KSCCID | 5,0 | Created by (internal user number) |
| KSCUDT | 8,0 | Updated date (system date) |
| KSCUTI | 6,0 | Updated time |
| KSCUID | 5,0 | Updated by (internal user number) |
| KSCCLS | 8,0 | Class number (written by KSC501; see 9A.6) |

#### 9A.3.2 Class Master (SGMCLS)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCLNUM | 8,0 | Class number (key) |
| STRNUM | 3,0 | Store (school) number |
| SGUNUM | 6,0 | Course unit number |
| SCLSSD / SCLSED | 8,0 | Schedule start / end date |
| SCLASD / SCLAED | 8,0 | Actual start / end date |
| SCLLST | 6,0 | Last bill month |
| SCTCHC | 2,0 | Fee term code |
| SCLMAX | 3,0 | Maximum class size |
| SCLMIN | 3,0 | Minimum class size |
| SCLCUR | 3,0 | Current size (enrolled) |
| SCLRES | 3,0 | Reserved size (increased by KIOSK allocation) |
| SCLACC | 3,0 | Accumulated size |
| SCLREL | 1 | Release for booking flag (check removed 10/04/2023) |
| SCLPEK | 1 | Peak / non-peak code |
| SGAGCD | 3,0 | Age group code |
| SCLSTS | 1 | Class status |
| audit fields | -- | created/updated date, time, user |

#### 9A.3.3 School Class Master (SGMCLM, with SGMCLML1 / SGMCLML4)

Search source for candidate classes (separate physical file from SGMCLS).

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCMCLN | 8,0 | Class number (key) |
| SCMSTR | 3,0 | Store (school) number |
| SCMCNM | 6,0 | Course number |
| SCMUNM | 6,0 | Course unit number |
| SCMTYP | 2 | Class type ("N" = normal; also used as first search key) |
| SCMSSD / SCMSED | 8,0 | Schedule start / end date |
| SCMASD / SCMAED | 8,0 | Actual start / end date (window filters use these) |
| SCMLSN | 3,0 | Number of lessons |
| SCMSTS | 1 | Class status ("A" = active) |
| audit fields | -- | created/updated date, time, user |

Logical keys: SGMCLML1 = class type + store + course + unit + schedule start
(forward search); SGMCLML4 = store + class number (mode 2 search, selected via
Cmd 05).

#### 9A.3.4 Class Schedule (SGMCLJ, with SGMCLJL1)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SCLNUM | 8,0 | Class number (key part) |
| SCJDAY | 1 | Day code (key part) |
| SCJSDT | 8,0 | Subject start date (key part) |
| SCJSTI | 4,0 | Subject start time HHMM (key part) |
| SGSNUM | 6,0 | Subject number |
| STDSTR | 3,0 | Studio store number |
| STDNUM | 3,0 | Studio number |
| SCJETI | 4,0 | Subject end time HHMM |
| SCJEDT | 8,0 | Subject end date |
| SCJTCH | 5,0 | Teacher number |

Logical key SGMCLJL1 = class number + end date DESC + start date DESC (backward
search for the most recent schedule row).

#### 9A.3.5 Course Master (SGMCCT, with SGMCCTL1)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGCNUM | 6,0 | Course number (key) |
| SGBNUM / SGBSBS | 3,0 | Course base / sub-base number |
| SGBCAT / SGBSCT | 3,0 | Category / sub-category |
| SGCDSC | 40 | Course description |
| SGCSNM | 8 | Course short name (SGMCCTL1 key) |
| SGCPTY | 1 | Course payment type |
| SGCFTM | 2,0 | Fee term code (feeds the period-months lookup) |
| SGCMLV | 2,0 | Course maximum level |
| SGCTYP | 2 | Course type |
| SGCREG | 1 | Course MOE registered flag |
| SGCSTS | 1 | Record status ("A" = active) |
| audit fields | -- | created/updated date, time, user |

#### 9A.3.6 Course Unit (SGMCU, with SGMCCUL1)

Physical definition not staged (see 9A.6). Fields used by this module, from RPG usage
and the logical definition: unit number (SGUNUM, 6,0), unit short name (SGUSNM, 8;
SGMCCUL1 key), course number (SGCNUM, 6,0), unit type (SGUTYP, 1).

#### 9A.3.7 Course Unit Age Range (SGMCCA)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGANUM | 6,0 | Course unit number (key) |
| SGALE# | 2,0 | Number of lessons per month |
| SGAAFR | 5,2 | Age from (younger bound) |
| SGAATO | 5,2 | Age to (older bound) |
| audit fields | -- | created/updated date, time, user |

#### 9A.3.8 Course Unit Fee (SGMCUF)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SGUNUM | 6,0 | Course unit number (key part) |
| STRNUM | 3,0 | Store number; 0 = all stores (key part) |
| SCFPEK | 1 | Course fee peak status (key part) |
| SCFSDT | 8,0 | Fee start date (key part; effective window start) |
| SCFTUT | 7,2 | Tuition fee |
| SCFFAC | 7,2 | Facility fee amount |
| SCFMSC | 7,2 | Miscellaneous fee amount |
| SCFASF | 7,2 | Assessment amount |
| SCRYPP | 5,2 | Royalty payable percent |
| SCFEDT | 8,0 | Fee end date (effective window end; 0 = open) |
| audit fields | -- | created/updated date, time, user |

#### 9A.3.9 Fee Term (SGMFTM)

| Field (physical) | Type | Business meaning |
|---|---|---|
| SFTCHC | 2,0 | Fee term code (key) |
| SFTDSC | 40 | Fee term description |
| SFTSTN | 2,0 | Starting month |
| SFTMNU | 2,0 | Number of months charged (stored as the period months on the KIOSK record) |
| SFTIND | 1 | Charges indicator |
| audit fields | -- | created/updated date, time, user |

#### 9A.3.10 KIOSK Course Header (KSCCSH)

Definition not staged. Used by this module as a chain target on course short name
with a status field ("A" = active) -- the KIOSK-enabled course gate.

#### 9A.3.11 Teacher (STCMST)

| Field (physical) | Type | Business meaning |
|---|---|---|
| STCNUM | 5,0 | Teacher number (key) |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |
| (remaining fields) | -- | address, contact, personal data -- not used by this module |

#### 9A.3.12 School (TBLSTR)

Store table ("MMS Store Table"). Fields used: STRNUM (3S,0 store number, key),
STRNAM (30 store name). The school number entered on the search screen is validated
by a chain on this file; the school name is displayed on the review screen.

#### 9A.3.13 School User (SCHUAL / SCHUALL1)

Logical key: user number (SCHNUM) + default flag (SCHDFS, descending) + store number
(STRNUM). This module chains user + "Y" to obtain the user's default school; on a
miss the default school stays zero.

#### 9A.3.14 Menu User Preference (MENUPRF)

Chained on the signed-on user ID to resolve the internal user number (INUSR#); zero
when no preference record exists.

#### 9A.3.15 Screen Control (MENUCTL) and Current Date (INVDAT)

Single-record control files. MENUCTL (key 1) supplies the screen header (system name
centred, screen name). INVDAT ("Current Date File", key 1) supplies the current date
(DATCUR) and century (DATCEN) at start-up (subroutine RTRGST); the values are not
used further by the module logic in the staged source.

### 9A.4 Relationship Descriptions

1. **SCHOOL ||--o{ SCHOOL_CLASS_MASTER** -- a school runs many classes; each
   candidate class carries a store number. The entered school and the per-record
   school authority checks both reference the school (TBLSTR validity, SGM527
   authority).
2. **SCHOOL_CLASS_MASTER ||--o{ CLASS_SCHEDULE** -- a class has one or more schedule
   rows (day, times, studio, teacher). The module picks the row for the selected day
   (forward match, else most recent matching row).
3. **CLASS_SCHEDULE }o--|| TEACHER** -- each schedule row names a teacher; the
   teacher name is assembled from the teacher master (first + last + other, via
   ARR004 when the direct chain misses).
4. **SCHOOL_CLASS_MASTER }o--|| COURSE_UNIT** and **COURSE_UNIT }o--||
   COURSE_MASTER** -- the class is narrowed by course unit short name and course
   short name lookups; the unit lookup also yields the course number and the unit
   type.
5. **COURSE_UNIT ||--o| COURSE_UNIT_AGE_RANGE** -- each unit has at most one
   age-range record; required for selected classes (validation) and for the
   birth-date window on the KIOSK record.
6. **COURSE_UNIT_FEE }o--|| COURSE_UNIT (and }o--o| SCHOOL)** -- fee rows are keyed
   by unit + store (0 = all stores) + peak + fee start date; the module resolves the
   fee whose effective window contains the class actual start date, store-specific
   first.
7. **COURSE_MASTER }o--|| FEE_TERM** -- the course's fee term code yields the number
   of months charged, stored on the KIOSK record.
8. **KIOSK_COURSE_HEADER }o--|| COURSE_MASTER** -- the entered course must exist in
   the KIOSK course header with status "A" (KIOSK-enabled courses).
9. **CLASS_MASTER ||--o{ KIOSK_CLASS_SCHEDULE** -- each class master record can be
   pushed to the KIOSK as one active KIOSK class schedule record; the KIOSK record
   carries the allocated seat count, and the class master reserved count is the
   corresponding reservation (see Key Design Note 2 for the flow caveat).
10. **SCHOOL_USER ||--o{ SCHOOL** -- the school user-to-school logical (SCHUALL1)
    provides the user's default school and feeds the SGM527 cross-school authority
    checks; the menu preference file maps the signed-on user ID to the internal user
    number used throughout.

### 9A.5 Key Design Notes

1. **Two class files.** Candidate classes are read from SGMCLM (School Class Master,
   with logical views SGMCLML1/SGMCLML4), while the seat reservation update targets
   SGMCLS (Class Master). They are distinct physical files with distinct key
   structures (SGMCLM keyed on class number with type/store/course/unit fields;
   SGMCLS keyed on class number with size fields). The module assumes the two are
   kept in sync; the sync mechanism is outside this module (Unable to determine from
   source code).
2. **Acceptance flow caveat (KSCCLS write path).** As written, the class master chain
   on the found (normal) path invokes the record lock audit handler (DEV500) and
   returns to the start screen before the reserved-count update and the KIOSK write;
   those only execute on the not-found path. See the Functional Specification,
   Technical Observations.
3. **Dedupe by logical view.** The "already on the KIOSK" filter chains KSCKLDL1
   (class number + status) with a status of "A"; an inactive KIOSK record for the
   same class would not block a new load.
4. **Fee effective window.** SGMCUF is walked by SETLL/READP on the unit key; a zero
   fee end date is treated as open-ended (99999999). The matching date is the class
   actual start date (YYYYMMDD), not the upload date.
5. **KIOSK record key (staged definition).** The staged KSCKLD definition is keyed on
   school + KIOSK start + KIOSK remove + course short name + course short unit; the
   staged logical KSCKLDL1 is keyed on class number + status, which implies the
   production file carries the class number field (see 9A.6).
6. **Audit fields.** Every KIOSK record carries create and update date/time/user at
   write time (system date, clock time, internal user number).

### 9A.6 Known Gaps and Migration Notes (ERD)

1. **KSCCLS version mismatch.** KSC501 writes a class-number field (KSCCLS) on KSCKLD
   and the staged logical KSCKLDL1 is keyed on it, but the staged KSCKLD physical
   definition does not include KSCCLS (it does include KSCALC, KSCRGC, KSCBLC, audit
   fields). The staged .pf appears to be an earlier revision of the file; the exact
   current production layout is: Unable to determine from source code.
2. **KSCCSH and SGMCU definitions not staged.** Their fields are documented from
   usage in KSC501.RPG only (see 9A.3.6, 9A.3.10).
3. **SCHUAL base file definition not staged** (only the logical SCHUALL1/SCHUALL2).
4. **KIOSK registration counts (KSCRGC)** are written as zero by this module; the
   program that increments them (KIOSK registration side) is outside this module.
5. **INVDAT is a shared current-date file** maintained by the batch environment; this
   module only reads it. If the file is not current, start-up date/century values are
   affected (module logic impact: Unable to determine from source code, the values
   are not used further in the staged RPG).

## 10. Validation Rules

| # | Rule | Screen | Error text (from source) |
|---|---|---|---|
| V01 | KIOSK upload date not blank | Date entry | Kiosk upload date must not be blank. |
| V02 | Upload date valid DDMMYYYY | Date entry | Invalid Date keyed in ! |
| V03 | Upload date within year range | Date entry | Invalid Date keyed in ! |
| V04 | Upload date on or after system date | Date entry | Kiosk upload date must be >= system date. |
| V05 | KIOSK remove date not blank | Date entry | Kiosk remove date to must not be blank. |
| V06 | Remove date valid DDMMYYYY | Date entry | Invalid Date keyed in ! |
| V07 | Remove date year range / future | Date entry | (text supplied by helper SST510) |
| V08 | Remove date after upload date | Date entry | Kiosk remove date cannot be EARLIER than KIOSK upload date. |
| V09 | Remove date greater than system date | Date entry | Kiosk remove date must be greater than system date. |
| V10 | School number entered and exists in school table | Search | Please enter valid school number. |
| V11 | User authorised for entered school (SGM527) | Search | You are not authorised to access this school. |
| V12 | Course short name resolves to a course | Search | Please enter valid course. |
| V13 | Course exists in KIOSK course header, status A | Search | This course not allow for KIOSK class schedule. |
| V14 | Course unit short name resolves to a unit | Search | Please enter valid course unit. |
| V15 | Month between 01 and 12 | Search | Please enter valid month. |
| V16 | Month not before current system month | Search | Yr/Month must be greater than system month. |
| V17 | Day code valid in day-code table | Search | Please enter valid day code. |
| V18 | Selected course unit has age group record | Selection | Course unit age group record not found. |
| V19 | Selected course unit has usable age range | Selection | Course unit does not have age range in age group master. |
| V20 | KIOSK count within available seats | Review | Allocate count to KIOSK cannot > allow count. |
| V21 | Class master record not locked by another user | Accept | Determine who is using CLASS Master before re-do. |

Note: the "to" in V05 is the verbatim wording from the source (typo preserved).

## 11. Business Objects

| Business object | Carried by | Notes |
|---|---|---|
| KIOSK date window | user input (upload/remove dates) | validated per section 10; drives all candidate filtering and the KIOSK record dates |
| Search key set (mode 1) | screen fields: school, course, unit, month, day | mode 2 (school + class number) selected via Cmd 05 (BR-019) |
| Candidate class row | subfile SCRN2 | selection mark, class identity, schedule row detail, seat counts |
| Reviewed KIOSK row | subfile SCRN6 | fee, period, seat figures, editable KIOSK count |
| KIOSK class schedule record | KSCKLD | written per accepted class, status "A", full audit |
| Class seat reservation | SGMCLS reserved count | increased by the KIOSK allocation (flow caveat, section 23) |
| Student birth-date window | KSCBDF / KSCBDT on KSCKLD | from the course unit age range (BR-017) |

## 12. Database Analysis

### 12.1 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The mermaid erDiagram source is in section 9A.2.

### 12.2 Files Read

- **SGMCLM / SGMCLML1 / SGMCLML4** -- candidate class search (setll/read; forward key
  type + store + course + unit + schedule start; mode 2 store + class).
- **SGMCLJ / SGMCLJL1** -- schedule rows per class (forward by class + day; backward
  by class, end date descending).
- **SGMCLS** -- class master read (size/current/reserved/peak) and update (reserved
  count) at accept time.
- **SGMCCU / SGMCCUL1, SGMCCT / SGMCCTL1** -- unit and course short-name resolution.
- **SGMCCA** -- age range for validation and birth-date computation.
- **SGMCUF** -- fee walk (unit + school + peak; store-first, all-store fallback).
- **SGMFTM** -- period months for the course fee term.
- **KSCCSH** -- KIOSK-enabled course gate (chain on course short name, status "A").
- **KSCKLD / KSCKLDL1** -- dedupe check (class + status "A") before the load.
- **STCMST** -- teacher name (chain; fallback ARR004 name assembly).
- **TBLSTR** -- school validity and school name (WTRNAM on the review screen).
- **SCHUALL1** -- default school (user + "Y").
- **MENUPRF** -- internal user number from the signed-on user ID.
- **MENUCTL** -- screen header (key 1).
- **INVDAT** -- current date/century (key 1; RTRGST).

### 12.3 Files Written

- **KSCKLD** -- one record per accepted class (subroutine INTCLD + field build +
  WRITER; section 3.5).
- **SGMCLS** -- reserved count increase (not-found branch only; section 3.5 step 1).

## 13. Data Flow

1. **In:** signed-on user ID (system), KIOSK upload/remove dates and search keys
   (user), popups (SGM526/SWS562/SWS561/TBLF03) returning values.
2. **Through:** candidate filter chain (SGMCLM -> SGMCLS -> SGMCCU -> SGMCCT ->
   KSCCSH gate -> SGMCLJ) producing the candidate list; selection -> fee walk
   (SGMCUF/SGMFTM) producing the review list; acceptance -> SGMCLS update + KSCKLD
   record build (age range SGMCCA, birth dates via DATCHG/DATE06/DAT512).
3. **Out:** KIOSK class schedule records (KSCKLD), class master reserved count
   (SGMCLS), on-screen errors (18 message texts), DEV500 lock message screen.
4. **Audit:** user ID, system date, clock time on every written KIOSK record.

## 14. User Interface Analysis

### 14.1 SCRN0 -- KIOSK Dates
System date and time (top right), "Kiosk Upload Date." and "Kiosk Remove Date." date
fields (DDMMYYYY edit), red error line, command legend: Cmd 01 Return, Cmd 07 Accept
(accept highlighted).

### 14.2 SCRN1 + SCRN2 -- Search and Candidate List
Header "Add KIOSK Class From Class List"; "Now Searching on.." description line
(build by subroutine SETSRC from the active mode key set); mode 1 fields: school
number, course, course unit, month (YYMM), day (with a "?" hint at the right); mode 2
fields: school number, class number (editable in mode 2, protected in mode 1);
both KIOSK dates; subfile (9 lines/page) columns: Sel, Sch, Class, Unit, Actual Start
Date, Day, Time, Studio (Sch No.), Teacher (Name), Max/Act/Res; legend: Cmd 02
School, Cmd 03 Course Unit, Cmd 04 Search Key Fields, Cmd 05 Toggle Search, Cmd 06
Course, Cmd 07 Accept, "'X' = Select", "'I' = Class Details".

### 14.3 SCRN5 + SCRN6 -- Review
Header "Add KIOSK Class From Class List"; school number and school name; both KIOSK
dates; subfile (10 lines/page) columns: Class #, Unit, StartDate, Day, Time, Teacher
Name, Fee/Mth (W/O GST), Hr (peak), Pay Mth (period months), Cls Max, -Res, Kiosk
count (editable, error-flagged when over the available seats); legend: Cmd 01
Return, Cmd 07 Accept (shown when the list is present).

### 14.4 SCRN4 -- Display Available Searches
Overlay screen (CF01 KEEP BLINK OVERLAY) with two selectable key descriptions (30
characters each); shown by Cmd 04 (subroutine KEYS). The user marks a key with "X" to
apply it (the selection sets the mode indicator and re-runs the option setup, then
returns to the search screen); Cmd 01 closes the overlay and returns to the search
screen without changing the keys; with no selection the overlay is redisplayed.

## 15. Reports

None. The module writes no report or printer file output. (KSC501FM carries a PRINT
keyword at the level 'A', but no PRTF is opened or written by the RPG.)

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Program | Called at (KSC501.RPG) | Purpose | Availability |
|---|---|---|---|---|
| 1 | DAT508 | line 146 | System date (DDMMYYYY) | Available (staged _SUBPROGRAMS) |
| 2 | DAT507 | lines 150, 206, 250, 911 | Date format conversion DMY<->YMD | Available (CTLSRC) |
| 3 | SGM525 | lines 186, 229 | DDMMYYYY calendar date validity | Available (staged _SUBPROGRAMS) |
| 4 | DAT506 | line 195 | Date year-range validation | Available (staged _SUBPROGRAMS) |
| 5 | SST510 | line 238 | Remove date year-range/future check (own error text) | Available (staged _SUBPROGRAMS) |
| 6 | SGM526 | line 314 | School number search popup (Cmd 02) | Available (staged _SUBPROGRAMS) |
| 7 | SWS562 | line 328 | Course unit short name search (Cmd 03) | Not found |
| 8 | SWS561 | line 362 | Course code short name search (Cmd 06) | Available (SCSRC; staged in S709 folder) |
| 9 | SGM527 | lines 408, 902 | School access authority check | Available (staged _SUBPROGRAMS) |
| 10 | TBLF03 | line 486 | Day-code popup (table SZDAYC) | Available (MMSRC) |
| 11 | TBLF04 | line 499 | Day-code table validation | Available (MMSRC) |
| 12 | SGM601 | line 590 (active) | Class detail popup ("I" selection on a candidate row) | Available (staged _SUBPROGRAMS) |
| 13 | DEV500 | line 673 | Record lock audit handler (class master) | Available (CTLSRC; staged _SUBPROGRAMS with DSPF) |
| 14 | ARR004 | line 994 | Teacher name assembly (fallback) | Available (staged _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| 15 | DATCHG | lines 1198, 1232, 1274 | Date format conversion YMD<->MDY | Available (staged _SUBPROGRAMS) |
| 16 | DATE06 | lines 1220, 1262 | Subtract months from a date | Available (staged _SUBPROGRAMS) |
| 17 | DAT512 | lines 1240, 1282 | Build YYYYMMDD from century + 6-digit date | Available (staged _SUBPROGRAMS) |
| 18 | DEV504CL | (inside DEV500, Cmd 3) | Show who holds the locked record | Not found |

### 16.2 Display Files

| Display file | Used by | Notes |
|---|---|---|
| KSC501FM | KSC501 | 7 record formats (SCRN0, SCRN1, SCRN2, SCRN3, SCRN4, SCRN5, SCRN6, SCRN7 -- 8 formats total incl. subfiles), staged in the module folder |
| DEV500FM | DEV500 (external) | lock message screen; staged in _SUBPROGRAMS |

## 17. Error Handling

- **Validation errors:** 18 fixed message texts (section 10 table). On failure the
  relevant error is moved to the on-screen error line, the field(s) are flagged (red
  inverse / protected) and the same screen is redisplayed (GOTO START or GOTO SCR01).
  Error 16 is passed to DEV500 as its warning text.
- **SST510** returns its own error text (up to 40 characters) for the remove date
  check, which the program displays verbatim.
- **Lock handling (DEV500):** interactive message screen; the user's choice (cancel /
  show holder via DEV504CL / retry) is NOT inspected by KSC501 -- the program returns
  to the date screen in all cases (BR-015; section 23.4).
- **Silent skips:** candidate filter failures and fee-resolution misses produce no
  error; the class is simply absent from the list / review (BR-006..BR-009, BR-013).
- **No rollback:** KIOSK records already written during an interrupted batch remain
  (the dedupe check prevents a simple duplicate on reload).
- **Unanticipated conditions:** no explicit error handlers beyond the chain-miss
  indicators; an OPM update on a non-existent record (the not-found SGMCLS branch)
  has no effect.

## 18. Security

- **Access control:** no CLP wrapper; no program-level authentication (no SGM580, no
  GETUSR) in the staged source. Access is enforced by the calling menu and IBM i
  object authority.
- **In-program school authority (SGM527):** entry check on the searched school
  (blocking, error 07) and per-candidate-record check (silent exclusion).
- **Audit:** every KIOSK record carries create and update user (internal user number
  from MENUPRF), system date, and time.
- **Concurrency:** the class master update is preceded by the DEV500 lock audit
  handler (BR-015); note the flow caveat in section 23.4.
- **Residual risk:** a user with menu access but without SGM527 authority for any
  school cannot build a candidate list (all records excluded / school check fails),
  so the SGM527 checks are the effective data boundary.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S640] --> K[KSC501]
    K --> D508[DAT508]
    K --> D507[DAT507]
    K --> S525[SGM525]
    K --> D506[DAT506]
    K --> S510[SST510]
    K --> S526[SGM526]
    K --> W562[SWS562 not found]
    K --> W561[SWS561]
    K --> S527[SGM527]
    K --> T03[TBLF03]
    K --> T04[TBLF04]
    K --> D500[DEV500]
    D500 --> D504[DEV504CL not found]
    K --> A004[ARR004]
    K --> DC[DATCHG]
    K --> D06[DATE06]
    K --> D512[DAT512]
    K --> S601[SGM601]
```

| Level | Program | Caller |
|---|---|---|
| 0 | Menu S640 | -- |
| 1 | KSC501 | Menu S640 |
| 2 | DAT508, DAT507, SGM525, DAT506, SST510, SGM526, SWS562, SWS561, SGM527, TBLF03, TBLF04, DEV500, ARR004, DATCHG, DATE06, DAT512 | KSC501 |
| 2 | SGM601 (class detail, "I" selection) | KSC501 |
| 3 | DEV504CL | DEV500 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    KSC501 --> KSCKLD[(KSCKLD + KSCKLDL1)]
    KSC501 --> SGMCLS[(SGMCLS)]
    KSC501 --> SGMCLM[(SGMCLM + L1 + L4)]
    KSC501 --> SGMCLJ[(SGMCLJ + L1)]
    KSC501 --> SGMCCT[(SGMCCT + L1)]
    KSC501 --> SGMCU[(SGMCU + L1)]
    KSC501 --> SGMCCA[(SGMCCA)]
    KSC501 --> SGMCUF[(SGMCUF)]
    KSC501 --> SGMFTM[(SGMFTM)]
    KSC501 --> KSCCSH[(KSCCSH)]
    KSC501 --> STCMST[(STCMST)]
    KSC501 --> TBLSTR[(TBLSTR)]
    KSC501 --> SCHUALL1[(SCHUALL1)]
    KSC501 --> MENUPRF[(MENUPRF)]
    KSC501 --> MENUCTL[(MENUCTL)]
    KSC501 --> INVDAT[(INVDAT)]
    KSC501 --> PROGS[DAT508, DAT507, SGM525, DAT506, SST510, SGM526, SWS562, SWS561, SGM527, TBLF03, TBLF04, DEV500, ARR004, DATCHG, DATE06, DAT512]
```

## 21. Logical Architecture

- **Presentation:** 5 interactive screens (date entry; search + candidate subfile;
  review + subfile) plus control/overlay formats, all in one display file (KSC501FM);
  subfile paging (9 and 10 lines/page) with roll-up/roll-down.
- **Application logic:** single OPM program; GOTO-tagged flow (START, RELOAD, SCR01,
  SCR02, END, NXTREC, NXTCLS, NXTSUB, CRTLDS, ENDSCR, WRTLSF) with 12 subroutines
  (NEWOPT, LDSFLE, WRTDTL, CRTLS6, GETFEE, INTCLD, CMPBFD, RTRGST, TOGGLE, SETSRC,
  KEYS (Cmd 04 screen driver), plus inline selection processing).
- **Data:** read-mostly against course/class master data; two write targets (KSCKLD
  insert, SGMCLS reserved-count update) guarded by the DEV500 lock handler; dedupe by
  logical view KSCKLDL1.
- **Batch:** none (interactive module).

## 22. Diagram Index

| Figure | Title | Mermaid source | Placeholder |
|---|---|---|---|
| 1 | Process Flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Single 1,366-line OPM program with 8 display record formats, 12 subroutines, 6 keyed
KLIST definitions, and GOTO-based control flow with 13 tags. The candidate-list build
(subroutine LDSFLE, ~200 lines) contains 11 independent skip conditions. Indicator
columns 41/42 carry the two search modes; multi-indicator SETON/SETOF statements
drive the screen states.

### 23.2 Notable Patterns

- **Two class files (SGMCLM vs SGMCLS):** search and update target different
  physical files; the sync mechanism is outside this module (Unable to determine
  from source code).
- **Not-found SGMCLS branch:** an OPM UPDAT on a record that does not exist has no
  effect; the reserved-count increase therefore only has effect if the chain misses
  for a reason other than absence (e.g. an intervening change) -- net effect as
  written: the reservation path is effectively inert for existing classes (see
  23.4).
- **RTRGST vestige:** the current date/century is read from INVDAT at start-up
  (subroutine RTRGST, comment "To retrieve GST rate - for advance payment only")
  but the retrieved values are not referenced by later staged logic; likely a remnant
  of an earlier fee/GST computation version.
- **Error message reuse:** in mode 2 (school / class number, reached via Cmd 05), a
  school number that is not in the school table raises the "Please enter valid course
  unit." text (ERR,2 at line 535) -- a message/index mismatch in the staged source;
  the "please enter valid school number" text (ERR,1) is only used for the zero value
  at line 529.
- **Change markers are not comments:** lines 353-356 (Cmd 04), 384-390 (Cmd 05),
  587-592 ("I" selection to SGM601), 847-853 (per-record KSCCSH gate), 1156-1158 (TOG
  wrap), 1245-1248 (birth-date day=01) and 791 (mode 2 candidate read) carry change
  markers in columns 1-5 with column 7 blank; they are active code, not commented-out
  code (this file has no column-7 "-" lines at all).
- **Date conventions:** file dates are YYYYMMDD (8,0); screen dates are DDMMYYYY via
  DAT507; the upload window arithmetic uses YYMM*100 + day.

### 23.3 Missing Documentation

- KSCCSH and SGMCU physical definitions are not staged (fields documented from RPG
  usage only).
- SWS562 (course unit search) is not staged; DEV504CL (lock-holder display) is not
  staged; SCHUAL base file definition not staged (logical only).
- The staged KSCKLD.pf does not include the KSCCLS field that KSC501 writes and that
  the staged logical KSCKLDL1 keys on -- the staged .pf appears to be an earlier
  revision (section 12 / 9A.6).

### 23.4 Commented-out / removed code

KSC501.RPG contains 320 column-7 "*" (genuine comment) lines and no column-7 "-"
lines at all. Per the project rule a line is commented out only when column 7 is "*"
or "-"; characters in columns 1-5 with column 7 blank are change markers, and the
line is active code. The genuine commented-out blocks (all column-7 "*") are:

1. **Release status check (lines 835-838):** the skip-on-unreleased-class test
   (SCLREL = 'N') was removed 10/04/2023 (header: "Remove check on class release
   sts") and is left commented out.
2. **Superseded comparisons and definitions (kept as column-7 "*" comments):**
   lines 213-214 (upload date comparisons; the active rule at line 215 is IFLT,
   relaxed from the earlier <= variant on 02/07/2019); line 277 (old month
   arithmetic, replaced 11/04/2024); lines 513-514 (old zeroing, replaced 11/04/2024);
   line 793 (old key-based read, replaced 04/04/2024 by the type-key read); line 797
   (status = 'D' skip, replaced 11/04/2024 by status <> 'A'); line 808 (actual start
   <= upload date, replaced 02/07/2019 by <); line 932 (schedule end < upload window
   start, replaced 11/04/2024 by < remove date); line 107 (28/08/2023 *LIKE DEFN for
   the relative-record field); line 1211 (packed-month multiplication, replaced
   31/07/2019 by binary).
3. **Header amendment table (lines 9-21):** 190619, 020719, 310719, 100423, 180423,
   230823 (relative-record field widened 3,0 to 5,0), 030124, 230124, 040424, 110424,
   120424 -- each reflected in the business rules above.
4. **KSC501FM.DSPF:** no commented-out fields; the only column-7 "*" lines are
   section separator lines and the DDS timestamp lines (%%TS).

Blocks that carry change markers in columns 1-5 with column 7 blank were verified
line by line and are active code: Cmd 04 (lines 353-356) and subroutine KEYS
(lines 1322-1343); Cmd 05 (lines 384-390); the "I" selection calling SGM601
(lines 587-592); the per-record KSCCSH gate (lines 847-853, added 12/04/2024); the
mode-2 candidate read (line 791) and mode-2 school validation (lines 525-540); the
TOG wrap and indicator set (lines 1155-1168); the 11/04/2024 end-date conditions
(lines 811-812); and the 31/07/2019 birth-date day=01 normalisation (lines 1245-1248).

Related flow caveat (not commented-out code): on the accept-time class master chain
(lines 664-684) the found (normal) path invokes the DEV500 lock audit handler and
returns to the start screen, so the reserved-count update and the KIOSK write execute
only on the not-found branch (BR-015; section 17).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Used for | Availability |
|---|---|---|---|
| KSCKLD | PF | KIOSK class schedule (write; dedupe read) | Available (SCSRC; staged KSC_Kiosk_Course_Schedule) |
| KSCKLDL1 | LF on KSCKLD | dedupe key (class + status) | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLS | PF | class master (read + reserved count update) | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLM | PF | school class master (candidate search) | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLML1 | LF on SGMCLM | candidate forward search key | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLML4 | LF on SGMCLM | mode 2 search key (selected via Cmd 05) | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLJ | PF | class schedule rows | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCLJL1 | LF on SGMCLJ | backward schedule search | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCCT | PF | course master | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCCTL1 | LF on SGMCCT | course short name key | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCU | PF | course unit master | Not found (definition not staged; LF SGMCCUL1 staged) |
| SGMCCUL1 | LF on SGMCU | unit short name key | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCCA | PF | course unit age range | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMCUF | PF | course unit fee | Available (SCSRC; staged _SUBPROGRAMS) |
| SGMFTM | PF | school fee term table | Available (SCSRC; staged _SUBPROGRAMS) |
| KSCCSH | PF | KIOSK course header | Not found (definition not staged) |
| STCMST | PF | teacher master | Available (SCSRC; staged SST930 folder) |
| TBLSTR | PF | store (school) table | Available (staged _SUBPROGRAMS) |
| SCHUAL | PF | school user base | Not found (base definition not staged; LF staged) |
| SCHUALL1 | LF on SCHUAL | user default-school key | Available (staged _SUBPROGRAMS) |
| MENUPRF | PF | menu user preference | Available (CTLSRC; staged) |
| MENUCTL | PF | screen control header | Available (CTLSRC; staged) |
| INVDAT | PF | current date file | Available (staged SST930 folder) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | system date DDMMYYYY | Available (staged _SUBPROGRAMS) |
| DAT507 | date format conversion | Available (CTLSRC) |
| SGM525 | DDMMYYYY validity | Available (staged _SUBPROGRAMS) |
| DAT506 | year-range validation | Available (staged _SUBPROGRAMS) |
| SST510 | year-range/future validation (OPTIONS-based) | Available (staged _SUBPROGRAMS) |
| SGM526 | authorised school search | Available (staged _SUBPROGRAMS) |
| SWS562 | course unit short name search | Not found |
| SWS561 | course code short name search | Available (SCSRC; staged in S709_School_Web_Course_Enquiry) |
| SGM527 | school access authority check | Available (staged _SUBPROGRAMS) |
| TBLF03 | table field popup | Available (MMSRC) |
| TBLF04 | table field validation | Available (MMSRC) |
| ARR004 | name assembly utility | Available (staged _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| DEV500 | record lock audit handler | Available (CTLSRC; staged _SUBPROGRAMS with DEV500FM) |
| DEV504CL | show lock holder (called by DEV500) | Not found |
| SGM601 | class detail popup ("I" selection, line 590) | Available (staged _SUBPROGRAMS) |
| DATCHG | date format conversion | Available (staged _SUBPROGRAMS) |
| DATE06 | subtract months/days from date | Available (staged _SUBPROGRAMS) |
| DAT512 | century + 6-digit to YYYYMMDD | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Used by | Availability |
|---|---|---|
| KSC501FM | KSC501 | Available (staged in module folder) |
| DEV500FM | DEV500 | Available (staged _SUBPROGRAMS) |

### A.4 Printer Files

None.

### A.5 Summary

Not found: **SWS562** (course unit search program), **DEV504CL** (lock-holder
display, inside DEV500), **KSCCSH** (PF definition), **SGMCU** (PF definition),
**SCHUAL** (base PF definition). Additionally, the staged **KSCKLD.pf** does not
include the KSCCLS field written by KSC501 (version mismatch; section 23.3).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| KSC501.RPG | 1,366 | 01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_Class_List\KSC501.RPG |
| KSC501FM.DSPF | 362 | 01_SOURCE_FILE\KSC501_Add_KIOSK_Class_From_Class_List\KSC501FM.DSPF |

Full text in the staged source folder. No CLP is staged for this module.

## Appendix C: Prompt Version History

| Item | Version |
|---|---|
| Document standard | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) |
| Batch instructions | S601_S765_DOC_BUILD_INSTRUCTIONS.md (sections 1-8 via S401_S450_DOC_BUILD_INSTRUCTIONS.md) |
| Output format | Markdown only (no .docx, no rendered images; mermaid placeholder blocks) |
| Module | S640 (Batch 4 of S601-S765) |

## Appendix D: Program Call Matrix

### D.1 KSC501.RPG

| Line | CALL target | Purpose | Target staged |
|---|---|---|---|
| 146 | DAT508 | system date (DDMMYYYY) | yes (_SUBPROGRAMS) |
| 150 | DAT507 | system date DMY to YMD | yes (CTLSRC) |
| 186 | SGM525 | upload date validity | yes (_SUBPROGRAMS) |
| 195 | DAT506 | upload date year range | yes (_SUBPROGRAMS) |
| 206 | DAT507 | upload date DMY to YMD | yes (CTLSRC) |
| 229 | SGM525 | remove date validity | yes (_SUBPROGRAMS) |
| 238 | SST510 | remove date year range / future | yes (_SUBPROGRAMS) |
| 250 | DAT507 | remove date DMY to YMD | yes (CTLSRC) |
| 314 | SGM526 | school search popup | yes (_SUBPROGRAMS) |
| 328 | SWS562 | course unit search | NO |
| 362 | SWS561 | course search | yes (S709 folder) |
| 408 | SGM527 | school authority (entry) | yes (_SUBPROGRAMS) |
| 486 | TBLF03 | day-code popup | yes (MMSRC) |
| 499 | TBLF04 | day-code validation | yes (MMSRC) |
| 590 | SGM601 | class detail ("I" selection on a candidate row) | yes (_SUBPROGRAMS) |
| 673 | DEV500 | record lock audit (SGMCLS) | yes (_SUBPROGRAMS) |
| 902 | SGM527 | school authority (per candidate) | yes (_SUBPROGRAMS) |
| 911 | DAT507 | actual start YMD to DMY (display) | yes (CTLSRC) |
| 994 | ARR004 | teacher name assembly (fallback) | yes (_SUBPROGRAMS) |
| 1198 | DATCHG | YMD to MDY (birth-date base) | yes (_SUBPROGRAMS) |
| 1220 | DATE06 | subtract months (birth date from) | yes (_SUBPROGRAMS) |
| 1232 | DATCHG | MDY to YMD (birth date from) | yes (_SUBPROGRAMS) |
| 1240 | DAT512 | build YYYYMMDD (birth date from) | yes (_SUBPROGRAMS) |
| 1262 | DATE06 | subtract months (birth date to) | yes (_SUBPROGRAMS) |
| 1274 | DATCHG | MDY to YMD (birth date to) | yes (_SUBPROGRAMS) |
| 1282 | DAT512 | build YYYYMMDD (birth date to) | yes (_SUBPROGRAMS) |

### D.2 DEV500.RPG (callee of interest)

| Line | CALL target | Purpose | Target staged |
|---|---|---|---|
| 57 | DEV504CL | display who holds the locked record (Cmd 3) | NO |
