# KSC504 -- KIOSK Class Maintenance
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S641 -- KIOSK Class Maintenace (screen title: "KIOSK Class Maintenance")
> **Primary Program:** KSC504 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

## 1. Executive Summary

KSC504 ("KIOSK Class Maintenance") is an interactive OPM RPG maintenance program
for the KIOSK course schedule. The user browses the KIOSK class list (file
KSCKLD) filtered by school, course code, publish date range and record status,
opens the maintenance detail screen for a selected record, and -- when the
record is active with a future remove date -- may change the KIOSK remove date
and the KIOSK balance (reserved seat count). Confirming with Cmd 07
("Update and Upload to KIOSK") writes three files in one step: the KIOSK class
list (remove date, balance, allocated count, status, audit), the class master
(reserved count plus the new KIOSK balance, audit), and the KIOSK course
schedule (update, delete, or add via program KSC510).

The program enforces cross-school authority (SGM527) on the school filter and
per record, validates all date entry (format, year range, ordering), caps the
KIOSK balance at the class's available seats, blocks updates while a KIOSK
registration is in process, and handles class master record locks with a
retry/unlock prompt.

### 1.1 Source Files Analyzed

| File | Lines | Notes |
|---|---|---|
| KSC504.RPG | 961 | OPM RPG; 213 col-7 '*' comment lines; 0 col-7 '-' commented lines; 5-char change markers in columns 1-5 mark active amended lines |
| KSC504FM.DSPF | 249 | Display file: SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (subfile command), SCRN4 (detail) |

### 1.2 Scope

This document covers KSC504 and its display file only. The interface (calls and
parameters) of every program it calls is documented; their internal logic is out
of scope. DDS sources for the database files are not staged; file structures
are documented as referenced by the program (see section 12 and the ERD).

## 2. Program Overview

### 2.1 Entry Point

Menu S641 "KIOSK Class Maintenace" starts program KSC504 directly. There is no
CLP wrapper staged and no program-level authentication call in the RPG (no
SGM580, no GETUSR). Access is governed by the menu and IBM i object authority;
school-level access is checked in-program via SGM527 (section 18).

### 2.2 KSC504 (RPG OPM, 961 lines)

Written 15/01/2019 by Janice Tay; amendments by TAYLH (2019-2025). Structure:

| Part | Lines | Purpose |
|---|---|---|
| Header / modification list | 1-21 | Program ID, modification history |
| F specs | 24-37 | Display file KSC504FM, files MENUCTL, MENUPRF, SGMCCTL1, SGMCCUL1, TBLSTR, SCHUALL1, SCHUSR, SGMCLS, KSCKSDL1, KSCKLD, RKSCKLD (rename format), KSCKLDL1 |
| E spec (arrays) | 38-40 | DSC (3 x 40-char lookup texts), ERR (18 x 60-char error messages) |
| I spec | 41-50 | KINFDS (SFLLOC subfile location indicator), terminal ID / user ID from *PROGRAM |
| Key lists | 52-64 | KEYS1 (user number + 'Y'), KSCSH (school + course short name; defined, not referenced by active code), KCLS (class number + status 'A'; added 11/09/2025) |
| Main program | 51-377 | Start-up, list loop, filter validation, row selection processing |
| NEWOPT subroutine | 379-392 | Clear subfile and load one page |
| LDSFLE subroutine | 393-537 | Forward search of KSCKLD with all filters; first-time date pre-fill |
| MTDDTL subroutine | 538-857 | Detail screen: fill, edit validation, Cmd 07 update and upload |
| UPDREC subroutine | 858-897 | Write KIOSK class list + class master |
| UPLDG subroutine | 898-937 | Sync KIOSK course schedule (update / delete / add via KSC510) |
| Message table | 938-961 | DSC 01-03, ERR 01-18 (exact screen text) |

### 2.3 KSC504FM (DSPF, 249 lines)

| Record | Type | Purpose |
|---|---|---|
| SCRN2 | SFL (KEEP, 11 subfile lines, 10 per page) | KIOSK class list rows: selection code (M/L), school, publish date, remove date, class number, course unit, day, start time, peak, class date, allocated/registered/balance counts, status |
| SCRN1 | SFLCTL(SCRN2) | List screen: system date, school, course code + description, school name, publish date from/to, record status + text, error line; commands Cmd 01/02/03, Cmd 07 shown with records |
| SCRN3 | subfile command area | Command prompts and the row-code legend ('M' = Maint Schedule Details, 'L' = View Class Details); error line |
| SCRN4 | detail screen | All detail fields (display), Remove Date and balance (editable only under indicator 71), class size counts, created/updated by, error line; commands Cmd 01, Cmd 03, Cmd 07 (shown only under indicator 71) |

## 3. Functional Specification

### 3.1 Start-Up

1. Load the screen header record from MENUCTL (key 1).
2. Chain MENUPRF by the signed-on user ID; the internal user number is the
   preference record's user number, or 0 when the user has no preference
   record.
3. Chain SCHUALL1 on internal user number + default flag 'Y'; when found,
   pre-fill the School field and resolve the school name from TBLSTR.
4. Call DAT508 to obtain the system date with century, convert it to YYYYMMDD
   (DAT507) for all date comparisons; fetch the current time for the audit
   time fields; display date goes to the screen header.
5. Initialise: publish dates zeroed, record status = 'A' (Active) with its
   text echo from the status value table (TBLF04, table SZSTSF).
6. Set the first-time indicator and load the first page of the list (NEWOPT).

### 3.2 List Screen (SCRN1 / SCRN2 / SCRN3)

The list screen loops:

1. Display the subfile command area (SCRN3) and the list screen (EXFMT
   SCRN1); clear the course-code error indicator and the error line; position
   the subfile at the current record.
2. **Cmd 01 (Return):** set LR and return (end of program).
3. **Cmd 02 (School):** call the authorised-school search SGM526 with the
   internal user number (and the previously returned school as start point);
   while Cmd 02 is held, the search cycles the user's authorised schools. Each
   selected school fills the School field and sets the re-search flag.
4. **Cmd 03 (Course):** call the course short-name search SWS561 with the
   internal user number and the current course code; holding Cmd 03 cycles
   courses. A returned short name is resolved in SGMCCTL1 (course number and
   description) and sets the re-search flag; a short name not found in
   SGMCCTL1 clears the Course Code field.
5. **Filter validation** (runs on every return to the screen; first failure
   stops the search and returns to the screen with the field highlighted):
   - School: not blank; exists in TBLSTR; user authorised for it (SGM527) --
     error messages 01 / 01 / 03.
   - Course: blank = all; otherwise must exist in SGMCCTL1 -- message 02.
   - Dates/status: at least one of publish-from / publish-to / status set
     (message 04); from required with to (05); to required with from (06);
     each date valid DDMMYYYY (SGM525, message 08) and in the allowed year
     range (DAT506); to >= from (07).
   - Status: 'A', 'I' or blank (TBLF04 check on table SZSTSF; message 17).
     Status 'I' zeroes both publish dates and re-loads the list immediately.
6. **Re-load:** when the re-search flag is set (school/course changed or
   inactive status chosen), the subfile is cleared and re-loaded (NEWOPT).
7. **Row selection processing:** when the subfile is not empty, every row is
   processed in order (chain SCRN2 by row number; rows that no longer exist
   are skipped):
   - Selection code 'M': clear the code, write the row back, open the detail
     screen (MTDDTL). When MTDDTL sets the re-search flag, the list is
     re-loaded on return.
   - Selection code 'L': clear the code, write the row back, display the class
     information popup (SGM601) for the row's class number.
8. Return to step 1.

### 3.3 List Load (LDSFLE)

- Position KSCKLD at the selected school (SETLL on the file key) and read
  forward (READ-E) over the school's records.
- A record is displayed only when:
  1. its status equals the chosen status (blank = all);
  2. when both publish dates are set: its KIOSK remove date is after the
     publish-from date AND its class start date is on/before the publish-to
     date;
  3. when a specific school is chosen: the record's school equals it (the scan
     stops at the first record of another school); when the school is blank:
     the per-record SGM527 authorisation check passes (otherwise silently
     skipped);
  4. when a course code is chosen: the record's course short name matches.
- Displayed rows show: school, publish date (class start date), remove date,
  class number, course unit, day, start time, peak, class date, allocated /
  registered / balance counts and status (dates converted from YYYYMMDD to
  DDMMYYYY for display).
- First-time only: the earliest class start date and the latest KIOSK remove
  date among the displayed records are written back to the publish-from /
  publish-to screen fields (DDMMYYYY).
- The subfile record count and starting position are saved for the selection
  loop; the first-time indicator is cleared after the load.

### 3.4 Detail Screen (MTDDTL / SCRN4)

1. Zero all detail (J*) fields; clear the edit indicator (71).
2. Chain KSCKLDL1 by class number + status 'A' (key list KCLS). When found:
   - resolve the status text (TBLF04, table SZSTSF);
   - set the edit indicator when the KIOSK remove date is after the system
     date AND the status is 'A' (the 18/09/2021 change removed the earlier
     additional balance > 0 requirement);
   - fill the detail fields: school number and name (TBLSTR), course short
     name and unit, unit description (SGMCCUL1), day and day text (TBLF04,
     table SZDAYC), start/end time, payment period, class number and type,
     KIOSK allocated/registered/balance, publish date, remove date,
     birth-date from/to, class date (all dates converted to DDMMYYYY),
     created-by / updated-by date-time-user with the user names resolved from
     SCHUSR.
3. Call SGM695 with the class number to obtain the class size counts: max,
   active, reserved, waiting (displayed as max / active / reserved).
4. Screen loop:
   - **Cmd 01 (Return):** back to the list screen, no change.
   - **Cmd 03 (View Class Details):** SGM601 popup for the class number; back
     to the detail screen.
   - **Edit validation** (only when the edit indicator is set, on every
     return): remove date not blank (message 09); valid DDMMYYYY (SGM525,
     message 08); valid year range (DAT506); remove date >= class publish
     date (13); remove date >= system date (14); changed balance <= available
     seats = max - active - reserved - waiting (message 11); remove date
     today implies balance zero (15).
   - **Cmd 07 (Update and Upload to KIOSK):** see section 3.5.

### 3.5 Cmd 07 -- Update and Upload to KIOSK

1. **Registration-in-process guard (first attempt only for this screen):**
   chain KSCKSDL1 by class number; when found and its KIOSK reserve count is
   greater than zero, show message 12 ("KIOSK reserve count >0. KIOSK reg is
   in process.Pls chk.") and stop (the guard is not repeated afterwards).
2. **Class master lock handling:** chain SGMCLS by class number. When the
   record is locked, call DEV500 with the warning message 18 and the
   program/file names; DEV500 returns the user's choice: retry (re-chain) or
   unlock (release the lock and abort the update, back to the detail screen).
3. **Write the changes (UPDREC):**
   - KIOSK class list (chain by class number + status 'A'): when the remove
     date or the balance changed -- write the new remove date and balance,
     allocated count = new balance + registered count; when the new remove
     date equals the system date OR the new balance is zero, set the record
     status to 'I' (Inactive) and set the stored remove date to the system
     date; stamp the updated date/time/user; write via the RKSCKLD format.
   - Class master (chain by class number): reserved count = existing reserved
     count + new KIOSK balance (the waiting count is no longer added, change
     of 12/08/2021); stamp the updated date/time/user; write via the RSGMCLS
     format.
4. **Sync the KIOSK course schedule (UPLDG):**
   - Chain KSCKSDL1 by class number.
   - When found and the remove date or balance changed: if the new balance is
     zero OR the new remove date is today, delete the schedule record;
     otherwise update allocated count (from the KIOSK class list), balance
     (new balance), KIOSK reserve count reset to zero, and the updated
     date/time/user.
   - When not found: chain KSCKLDL1 by class number + status 'A'; when found
     and the class start date is on/before the system date and the KIOSK
     remove date is after the system date and the status is 'A', call
     KSC510 with the class number to add the class to the KIOSK course
     schedule (KSC510's own logic is not staged for this module).
5. Set the re-search flag and return to the list screen; the list is re-loaded
   with the current search criteria.

## 4. Logical Application Structure

| Component | Type | Role |
|---|---|---|
| KSC504 | OPM RPG program | The module |
| KSC504FM | Workstation display file | Screens 1-4 (list, subfile, subfile command, detail) |
| NEWOPT | Subroutine of KSC504 | Clear + (re)load the subfile |
| LDSFLE | Subroutine of KSC504 | Filtered forward search of KSCKLD |
| MTDDTL | Subroutine of KSC504 | Detail screen processing |
| UPDREC | Subroutine of KSC504 | Write KIOSK class list + class master |
| UPLDG | Subroutine of KSC504 | Sync KIOSK course schedule |
| SGM526 / SWS561 | Search programs | School / course cycling lookups |
| SGM525 / DAT506 / DAT507 / DAT508 | Utility programs | Date validation and conversion |
| SGM527 | Authority program | Cross-school authorisation check |
| TBLF04 | Value table lookup | Status / day text echoes |
| SGM601 | Popup program | Class information display |
| SGM695 | Count program | Class max / active / reserved / waiting counts |
| DEV500 | Message program | Record-lock warning with retry/unlock |
| KSC510 | KIOSK load program | Add a class to the KIOSK course schedule |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Menu S641 starts KSC504 directly (no CLP). The program resolves the internal
user number (menu preference file) and the user's default school (school
authorisation list), fetches the system date with century, defaults the record
status filter to 'A' and loads the first page of the KIOSK class list: a
forward scan of KSCKLD from the selected school, applying the status,
publish-date-window, school and course filters (plus a per-record SGM527
authorisation check when browsing all schools). On that first load only, the
publish-from/to screen fields are auto-filled with the earliest class start
date and the latest remove date of the displayed records.

On the list screen the user can cycle schools (Cmd 02 via SGM526) or courses
(Cmd 03 via SWS561); every filter change is validated (school must exist and
be authorised; course must exist; date pair and status rules) and the subfile
is re-loaded. With records displayed, the user marks rows: 'M' opens the
detail screen; 'L' shows the class info popup (SGM601). Cmd 01 ends the
program.

The detail screen chains the KIOSK class list by class number + status 'A',
fills the display fields (names, descriptions, day text, creator/updater
names, class size counts via SGM695) and makes the Remove Date and balance
fields editable only when the record was found, its remove date is after
today, and its status is 'A'. Edits are validated (remove date required,
valid, on/after the publish date and on/after today; changed balance within
available seats; remove date today forces zero balance). Cmd 07
("Update and Upload to KIOSK") is then offered: it first blocks the update
while a KIOSK registration is in process (reserve count > 0 on the existing
schedule record, checked once per screen), then handles a locked class master
with a DEV500 retry/unlock prompt, then writes the KIOSK class list and the
class master (reserved count gains the new KIOSK balance; the KIOSK record is
auto-inactivated when its remove date is today OR its balance is zero, with
the stored remove date then set to the system date), and finally
synchronises the KIOSK course schedule: an existing record is updated
(allocated, balance, reserve count reset to zero) or deleted (new balance
zero or new remove date today); a missing record is added via KSC510 when the class start
date is on/before today, the remove date is after today and the status is 'A'.
The list is then re-loaded with the current criteria.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S641 KIOSK Class Maintenance] --> B[KSC504 direct, no CLP]
    B --> C[Start-up: internal user number, default school, system date, status defaults to Active]
    C --> D[Load list: KSCKLD forward from school with status, date-window, school and course filters]
    D --> E[List screen: SCRN1 and SCRN2 subfile]
    E --> F{Cmd 02 or Cmd 03 held}
    F -- yes --> G[School search SGM526 or course search SWS561, re-search flag set]
    G --> H
    F -- no --> H{Filter valid: school authorised, course exists, date and status rules pass}
    H -- no --> E
    H -- yes --> D
    D --> E
    E --> I{Row selection code}
    I -- M --> J[Detail screen SCRN4 via MTDDTL]
    I -- L --> K[Class info popup SGM601]
    K --> E
    I -- none --> E
    J --> L1{Editable: record found by class and status A, remove date after today, status A}
    L1 -- no --> M1[Display-only screen, Cmd 07 hidden]
    L1 -- yes --> N[Edit remove date and balance, full validation]
    N -- invalid --> J
    N -- valid --> O[Cmd 07 Update and Upload to KIOSK]
    M1 --> E
    O --> P{First attempt: KIOSK reserve count greater than 0}
    P -- yes --> J
    P -- no --> Q{Class master record locked}
    Q -- yes --> R[DEV500 warning: retry or unlock]
    R -- unlock --> J
    R -- retry --> Q
    Q -- no --> S[UPDREC: update KIOSK class list, class master reserved count]
    S --> T[UPLDG: KIOSK course schedule updated, deleted, or added via KSC510]
    T --> U[Re-load list with current criteria]
    U --> E
    E --> V{Cmd 01 Return}
    V -- yes --> W[End program]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| 1 | School filter not blank | User input | Error 01, screen return |
| 2 | School exists | TBLSTR chain | Error 01, screen return |
| 3 | User authorised for school | SGM527 returns 'Y' | Error 03, screen return |
| 4 | Course code valid (when entered) | SGMCCTL1 chain | Error 02, screen return |
| 5 | At least one of publish-from / to / status set | User input | Error 04, screen return |
| 6 | Date pair complete, format and year range valid, to >= from | SGM525 / DAT506 / comparison | Errors 05-08, screen return |
| 7 | Status valid in value table SZSTSF | TBLF04 lookup | Error 17, screen return |
| 8 | Status is 'I' | User input | Dates zeroed, immediate re-load |
| 9 | Subfile not empty | Subfile count indicator | Screen wait |
| 10 | Record status matches filter | Record field | Row skipped |
| 11 | Remove date after publish-from and start date on/before publish-to (when both dates set) | Record fields vs filter | Row skipped |
| 12 | Record school matches filter, or per-record authorisation passes (all-schools mode) | Record field / SGM527 | Row skipped (or scan stopped at next school) |
| 13 | Course short name matches filter (when set) | Record field vs filter | Row skipped |
| 14 | Subfile row still exists when processed | SCRN2 chain | Row skipped |
| 15 | Detail record found by class + status 'A' | KSCKLDL1 chain | Display-only screen |
| 16 | Editable: remove date after today and status 'A' | Record fields | Display-only screen |
| 17 | Remove date valid, ordered, and on/after today | SGM525 / DAT506 / comparison | Errors 08/09/13/14, screen return |
| 18 | Changed balance within available seats | SGM695 counts | Error 11, screen return |
| 19 | Remove date today implies balance zero | Record fields | Error 15, screen return |
| 20 | No KIOSK registration in process (first attempt) | KSCKSDL1 reserve count | Error 12, screen return |
| 21 | Class master not locked | SGMCLS chain | DEV500 retry/unlock prompt |
| 22 | Remove date or balance actually changed | Old vs new values | KIOSK class list update skipped |
| 23 | Schedule record: delete (balance 0 OR remove date today) vs update | New values | Update path |
| 24 | Schedule record missing: add via KSC510 when start date on/before today, remove date after today, status 'A' | KSCKLDL1 chain | No schedule write |

## 7. State Transitions

Record status of the KIOSK class list (value table SZSTSF):

| From | To | Trigger |
|---|---|---|
| 'A' (Active) | 'I' (Inactive) | Cmd 07 write with new remove date = system date OR new balance = 0 (stored remove date then set to the system date; UPDREC lines 875-878) |
| 'I' (Inactive) | 'A' (Active) | Not possible from this program (chains for detail/update use status 'A' as key; no activation path exists in KSC504) |

Derived state on the detail screen:

| State | Condition | Effect |
|---|---|---|
| Editable | Record found by class + status 'A', remove date after system date, status 'A' | Remove Date and balance input enabled, Cmd 07 shown |
| Display-only | any other case (record not found, remove date on/before today, non-active) | fields read-only, Cmd 07 hidden |

## 8. Business Rules

# KIOSK Class Maintenance
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S641 -- KIOSK Class Maintenace (screen title: "KIOSK Class Maintenance")
> **Primary Program:** KSC504 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S641 "KIOSK Class Maintenace" (program KSC504, screen title "KIOSK Class Maintenance").
The module lets a school administration user review the classes that are (or will be)
published on the KIOSK course schedule, and maintain the KIOSK remove date and the
KIOSK balance (reserved seat count) per class. When the user presses Cmd 07
("Update and Upload to KIOSK"), the program updates the KIOSK class list and the
class master reserved count, and synchronises the KIOSK course schedule file
(update, delete, or add via KSC510).

Every rule carries a one-line source evidence reference (line numbers refer to the
staged `KSC504.RPG`, 961 lines). Where the staged source cannot prove a behaviour,
the text says "Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. Screens And Commands
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Change Markers and Modification History
12. Version History

## 1. System Overview

KSC504 is an interactive OPM RPG program (961 lines, written 15/01/2019 by Janice
Tay, amendments by TAYLH 2019-2025) with no CLP wrapper. It:

- Displays a subfile list of KIOSK class list records (file KSCKLD) filtered by
  school, course code, publish date range and record status.
- Lets the user open the maintenance detail screen for a selected record and edit
  the KIOSK remove date and the KIOSK balance count.
- On "Update and Upload to KIOSK" (Cmd 07 on the detail screen): updates the
  KIOSK class list (remove date, balance, allocated count, status, audit fields),
  adjusts the class master reserved count, and synchronises the KIOSK course
  schedule (file KSCKSD) -- updating, deleting, or adding (via program KSC510) the
  schedule record.

## 2. How to Access This Module

The user opens menu S641 "KIOSK Class Maintenace". The menu starts program KSC504
directly; there is no CLP wrapper staged and the RPG contains no program-level
authentication call (no SGM580, no GETUSR). Access is therefore gated by the menu
and IBM i object authority only (see BR-001). School-level access is additionally
checked inside the program via the cross-school authority check (SGM527).

## 3. Screens And Commands

**Screen 1 -- KIOSK Class Maintenance list (SCRN1 control, SCRN2 subfile,
SCRN3 subfile command):**

| Item | Detail |
|---|---|
| School | 3-digit input; blank means all authorised schools (lookup text DSC 01) |
| Course Code | 8-char short-name input with course description echo; blank means all courses (DSC 02) |
| Publish Date From / To | DDMMYYYY date pair (system date is shown in the screen header) |
| Or Rec Sts | 1-char record status: 'A' = Active, 'I' = Inactive, blank = all (DSC 03); text echo from status table; defaults to 'A' |
| Subfile rows | selection code (M/L), school, publish date, remove date, class number, course unit, day, start time, peak flag, class date, allocated/registered/balance counts, record status |
| Cmd 01 | Return (exit the program) |
| Cmd 02 | School search (cycles the user's authorised schools) |
| Cmd 03 | Course search (cycles course short names) |
| Cmd 07 (list) | Labelled "Cmd 07 = Accept" on the subfile command area (stale label from the 19/06/2019 change); the RPG main loop has no Cmd 07 handler, so it has no effect on the list screen |
| Row code 'M' | Maintain Schedule Details (opens the detail screen) |
| Row code 'L' | View Class Details (class info popup via SGM601) |

**Screen 2 -- Maintain KIOSK Class Schedule (SCRN4):**

| Item | Detail |
|---|---|
| Display-only fields | school, school name, course unit, unit description, course short name, day (+ day text), start/end time, payment period, class number, class type, KIOSK allocated/balance counts, class publish date, birth-date from/to, class date, created/updated by (date/time/user/name), record status text, class size counts (max/active/reserved) |
| Editable fields (only when the edit condition of BR-015 holds) | Remove Date, KIOSK balance count |
| Cmd 01 | Return to the list screen |
| Cmd 03 | View Class Details (class info popup via SGM601) |
| Cmd 07 | Update and Upload to KIOSK (shown only when the record is editable) |

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only
The module runs without a CLP wrapper and the RPG contains no authentication call
(neither SGM580 nor GETUSR). Only IBM i object authority and the calling menu gate
access to the program itself.
Source: KSC504.RPG (whole file -- no CALL SGM580 / GETUSR); no CLP staged in
`01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\`.

### BR-002: Internal User Number Comes From The Menu Preference File
The signed-on user ID is looked up in the menu user preference file to obtain the
internal user number. If the user has no menu preference record, the internal user
number is treated as zero (which makes the school search and the cross-school
authority checks fail or return nothing). The internal user number is also written
to all update audit fields.
Source: KSC504.RPG lines 73-75 (CHAIN MENUPRF by USERID; not-found sets user
number to 0), line 882, line 894, line 917 (audit user = internal user number).

### BR-003: The User's Default School Is Picked Up At Start-Up
If the user's school authorisation list holds a record with the default flag 'Y',
that school number is pre-filled in the School field at start-up (and the school
name is resolved from the school table). Otherwise the School field starts blank.
Source: KSC504.RPG lines 52-54 (key = user number + 'Y'), lines 77-82.

### BR-004: The Record Status Filter Defaults To 'A' (Active)
At start-up the "Or Rec Sts" field is initialised to 'A' (Active) and its text
echo is resolved from the status value table. The user may change it to 'I'
(Inactive) or blank it for all records.
Source: KSC504.RPG lines 104-105, lines 116-118 (status table lookup, table name
SZSTSF).

### BR-005: School Search Cycles The User's Authorised Schools
Cmd 02 calls the authorised-school search (SGM526) with the internal user number;
holding Cmd 02 cycles through the schools the user is authorised for. Each selected
school replaces the School field and forces a re-search of the list.
Source: KSC504.RPG lines 140-149.

### BR-006: Course Search Cycles Course Short Names
Cmd 03 calls the course short-name search (SWS561) with the internal user number
and the current course code as a starting point. When a course is returned, its
number and description are resolved from the course control file and the list is
re-searched. If the returned short name is not found in the course control file,
the Course Code field is cleared.
Source: KSC504.RPG lines 153-172.

### BR-007: The School Filter Must Be Entered, Must Exist, And The User Must Be Authorised For It
Before any search the program validates the School field: it must not be blank
("Please enter valid school number."); the school number must exist in the school
table (same message); and the cross-school authority check (SGM527) must return OK
for the user + school, otherwise "You are not authorised to access this school."
is shown and the field is highlighted. The search does not run until all three
checks pass.
Source: KSC504.RPG lines 175-200 (ERR 01, ERR 03, SGM527 call).

### BR-008: The Course Filter Is Optional; If Entered It Must Exist
A blank Course Code means "all courses" (screen text DSC 02). If a course short
name is entered, it must exist in the course control file, otherwise "Please enter
valid course code." is shown and the field is highlighted.
Source: KSC504.RPG lines 203-216 (ERR 02).

### BR-009: At Least One Of Publish Date From / To / Record Status Must Be Specified
If Publish Date From, Publish Date To and the Record Status are all blank, the
search is rejected with "Please enter publish date from & date to or status."
Source: KSC504.RPG lines 219-225 (ERR 04, fields 22 and 23 highlighted).

### BR-010: The Publish Date Pair Is Entered Together And Each Date Must Be Valid
If a To date is entered without a From date, "Please enter publish date from." is
shown; if a From date is entered without a To date, "Please enter Publish date to"
is shown. Each entered date must be a valid DDMMYYYY date ("Date must be in
DDMMYYYY format." via SGM525) and must pass the year-range check (DAT506 supplies
its own message). The To date must be on or after the From date ("Publish date to
must be >= Publish date from.").
Source: KSC504.RPG lines 228-309 (ERR 05-08, SGM525 and DAT506 calls, date
conversion via DAT507).

### BR-011: The Record Status Must Be 'A', 'I' Or Blank; Choosing Inactive Clears The Dates
The status must be a valid code in the status value table (table SZSTSF, checked
via TBLF04); otherwise "Please enter 'A'-Active, 'I'-Inactive or blank for all."
is shown. If the status is 'I' (Inactive), both publish dates are cleared and the
list is re-searched immediately, so an Inactive search ignores dates.
Source: KSC504.RPG lines 312-332 (TBLF04 check, ERR 17), lines 334-341 (change
marker 180619: date fields zeroed and immediate re-load for status 'I').

### BR-012: List Filters
The KIOSK class list is scanned from the selected school forward and a record is
displayed only when all of the following hold:

1. Record status equals the chosen status (blank status = all records).
   Source: KSC504.RPG lines 414-417.
2. When both publish dates are entered: the record's KIOSK remove date is after
   the publish-from date AND the class start date is on or before the
   publish-to date. (The 18/06/2019 change replaced the earlier "remove date is
   not on/before publish-to" test with the "class start date is after
   publish-to" test.)
   Source: KSC504.RPG lines 419-426 (change marker 180619 line 423).
3. When a school is selected: records of other schools are not displayed (the
   search stops at the next school). When the School field is blank (all schools),
   every record's school is individually checked with SGM527 and records in
   schools the user is not authorised for are silently skipped.
   Source: KSC504.RPG lines 428-431 (school stop), lines 433-443 (per-record
   SGM527 check).
4. When a course code is entered, the record's course short name must match.
   Source: KSC504.RPG lines 445-448.

### BR-013: On The First Display The Publish Date Fields Are Auto-Filled With The Displayed Range
On the very first list load only, the program remembers the earliest class start
date and the latest KIOSK remove date among the displayed records and fills the
Publish Date From / To fields with that range (DDMMYYYY). Subsequent user
re-searches use whatever the user has in those fields.
Source: KSC504.RPG lines 485-508 (first-time min/max tracking), lines 514-531
(range written back to the screen date fields).

### BR-014: Row Selection Codes -- 'M' Maintain, 'L' View Class Details
On each displayed subfile row the user may enter a selection code: 'M' opens the
Maintain Schedule Details screen for that record; 'L' displays the class
information popup (SGM601) for the row's class number. The selection code is
cleared after processing, and the subfile row is written back.
Source: KSC504.RPG lines 353-373; KSC504FM.DSPF lines 114, 121-123 (screen
prompts "'L' = View Class Details", "'M' = Maint Schedule Details").

### BR-015: The Detail Screen Is Editable Only For An Active Record With A Future Remove Date
The detail screen (SCRN4) chains the KIOSK class list by class number plus status
'A' (key list KCLS, added by the 11/09/2025 change). The Remove Date and the
KIOSK balance fields are editable only when the record is found AND its KIOSK
remove date is after the system date AND its status is 'A' (the 18/09/2021 change
removed the earlier additional requirement that the balance be greater than
zero). In every other case the screen is display-only and Cmd 07 is not shown.
Source: KSC504.RPG lines 61-64 (key list KCLS), lines 575-600 (edit indicator
set/not-set; change marker 180921 at line 597-598 removed the balance>0 test);
KSC504FM.DSPF lines 225-230 (Remove Date editable only under the edit indicator),
lines 184-190 (balance editable under the same indicator), line 241 (Cmd 07
prompt under the same indicator).

### BR-016: Remove Date Validation On The Detail Screen
When the record is editable, the new Remove Date must: not be blank ("Kiosk
remove date to must not be blank."); be a valid DDMMYYYY date ("Date must be in
DDMMYYYY format." via SGM525); pass the year-range check (DAT506); be on or after
the class publish date ("Remove date must be >= Publish date."); and be on or
after the system date ("Remove date must be >= System date.").
Source: KSC504.RPG lines 721-768 (ERR 09, 08, 13, 14).

### BR-017: The New KIOSK Balance May Not Exceed The Available Seats
If the KIOSK balance is changed, the program computes available seats as: class
maximum size minus active count minus reserved count minus waiting count (all from
the class master counts program SGM695). If the new balance exceeds the available
seats, "New Kiosk balance > balance count in class master." is shown and the
update is blocked. (The 12/08/2021 change removed the waiting count from the
class master reserved-count formula, but the waiting count is still deducted in
this availability check.)
Source: KSC504.RPG lines 771-782 (ERR 11); change marker 120821 at line 890
(ADD waiting to reserved removed from the class master update).

### BR-018: If The Remove Date Is Today, The Balance Must Be Zero
If the new Remove Date equals the system date and the KIOSK balance is not zero,
"Remove date is today, balance must be zero." is shown and the update is blocked.
Source: KSC504.RPG lines 784-791 (ERR 15).

### BR-019: Update And Upload Is Blocked While A KIOSK Registration Is In Process
On the first Cmd 07 for a detail screen, if the record already exists on the
KIOSK course schedule and its KIOSK reserve count is greater than zero, "KIOSK
reserve count >0. KIOSK reg is in process.Pls chk." is shown and the update is
blocked for that screen session (the check is not repeated after the first
attempt).
Source: KSC504.RPG lines 811-822 (ERR 12, "Skip chk" indicator set after the
first attempt).

### BR-020: Class Master Lock Handling With Retry Or Unlock
When Cmd 07 is accepted, the class master record is chained. If it is locked by
another job, the shared lock/message program (DEV500) displays a warning
("Determine who is using class master before pressing Cmd 05.") and asks the user
to retry or unlock. If the user retries, the chain is attempted again; if the user
unlocks, the record is unlocked and the update is abandoned (back to the detail
screen with no write).
Source: KSC504.RPG lines 824-846 (ERR 18, DEV500 call, RETRY loop, UNLCK on
unlock answer).

### BR-021: KIOSK Class List Update
The KIOSK class list record (chained by class number + status 'A') is updated only
when the remove date or the balance actually changed. The update writes: new
remove date, new balance, allocated count = new balance + registered count; if
the new remove date equals the system date OR the new balance is zero, the
record status is set to 'I' (Inactive) and the stored remove date is set to the
system date; and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 862-885 (UPDREC subroutine; inactivate condition at
lines 875-876: new remove date = system date OR new balance = 0; line 878,
change marker 020719: on inactivation the stored remove date is set to the
system date).

### BR-022: Class Master Reserved Count Absorbs The New KIOSK Balance
The class master record is updated with: reserved count = existing reserved count
plus the new KIOSK balance (the waiting count is no longer added, change of
12/08/2021), and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 887-896 (change marker 120821 at line 890).

### BR-023: KIOSK Course Schedule Upload (Existing Record)
If the class already has a KIOSK course schedule record and the remove date or
balance changed: when the new balance is zero OR the new remove date is today,
the schedule record is deleted (the class drops off the KIOSK); otherwise the
schedule record is updated with the allocated count, the new balance, a reset
KIOSK reserve count (zero), and the updated-by date/time/user audit fields.
Source: KSC504.RPG lines 902-921 (UPLDG subroutine; delete condition at lines
908-909: new balance = 0 OR new remove date = system date; change marker 190619
at line 909 added the remove-date part of the condition).

### BR-024: KIOSK Course Schedule Upload (New Record Added Via KSC510)
If the class has no KIOSK course schedule record yet, the program chains the
KIOSK class list by class number + status 'A' and, when found, when the class
start date is on or before the system date, when the KIOSK remove date is after
the system date, and when the status is 'A', it calls program KSC510 with the
class number to add the class to the KIOSK course schedule. (The 02/07/2019
change introduced the add-new-class capability; the 09/09/2021 change added the
start-date-on-or-before-today skip.) The internal behaviour of KSC510 is not
staged for this module; see Appendix A of the functional specification.
Source: KSC504.RPG lines 923-936 (change markers 020719 and 090921).

### BR-025: After A Successful Update And Upload The List Is Re-Loaded
After Cmd 07 completes (update + upload), the re-search flag is set and control
returns to the list screen, where the subfile is cleared and re-loaded with the
current search criteria.
Source: KSC504.RPG lines 848-852 (EXSR UPDREC, EXSR UPLDG, SETON 02, GOTO
ENDMTD), lines 343-347 (RELOAD tag: NEWOPT then list).

### BR-026: Cmd 07 On The List Screen Has No Effect (Stale Screen Label)
The subfile command area of the list screen still shows the prompt "Cmd 07 =
Accept" (from the pre-19/06/2019 version), but the main loop handles only Cmd 01
(Return), Cmd 02 (School), Cmd 03 (Course) and the row selection codes. The
effective update path is Cmd 07 on the detail screen ("Update & Upload to KIOSK",
changed from F7 = Accept on 19/06/2019).
Source: KSC504.RPG lines 134-172 (main loop command handlers); KSC504FM.DSPF line
121 (stale "Cmd 07 = Accept" prompt), line 241 (detail screen Cmd 07 prompt);
modification header line 11.

### BR-027: System Date Is Fetched With Century And Converted For Comparison
The current date with century is obtained from program DAT508 and converted to
YYYYMMDD (via DAT507) into the system-date work field used for all date
comparisons; the screen header date is displayed in DDMMYYYY format. The current
time is used for the update audit time fields.
Source: KSC504.RPG lines 85-95 (DAT508, DAT507, TIME).

## 5. Process Flow

1. Start-up: load the screen header (menu control file), resolve the internal
   user number from the menu preference file, pick up the user's default school
   from the school authorisation list, fetch the system date (with century),
   initialise filters (status = 'A'), and load the first page of the list.
2. List screen loop: display the list; on Cmd 02 cycle the user's authorised
   schools; on Cmd 03 cycle course short names; validate the filter (school must
   exist and be authorised, course must exist, date pair and status rules per
   BR-009 to BR-011); re-load the subfile; then process any row selection codes
   ('M' to the detail screen, 'L' to the class info popup) and return to the
   list.
3. Detail screen: chain the KIOSK class list by class number + status 'A'; when
   found, fill the detail fields (school name, unit description, day text,
   creator/updater names, class size counts via SGM695) and make Remove Date and
   balance editable when the record is active with a future remove date
   (BR-015); loop on Cmd 01 (return), Cmd 03 (class info), and Cmd 07
   (Update and Upload).
4. Cmd 07: validate the remove date and balance (BR-016 to BR-018); block while a
   KIOSK registration is in process (BR-019); handle a locked class master with
   retry/unlock (BR-020); update the KIOSK class list and the class master
   (BR-021/BR-022); synchronise the KIOSK course schedule (update/delete existing
   record, or add via KSC510 -- BR-023/BR-024); re-search the list and return.
5. Cmd 01 on the list: end the program.

## 6. Validation Rules

| # | Where | Rule | Message (exact text from source) |
|---|---|---|---|
| 1 | List | School number must be entered, must exist in the school table, and the user must be authorised for it | "Please enter valid school number." / "You are not authorised to access this school." |
| 2 | List | Entered course short name must exist in the course control file | "Please enter valid course code." |
| 3 | List | At least one of publish-from / publish-to / status must be set | "Please enter publish date from & date to or status." |
| 4 | List | Publish-from required when publish-to is entered | "Please enter publish date from." |
| 5 | List | Publish-to required when publish-from is entered | "Please enter Publish date to" |
| 6 | List | Both publish dates must be valid DDMMYYYY dates in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 7 | List | Publish-to must be on/after publish-from | "Publish date to must be >= Publish date from." |
| 8 | List | Status must be A, I, or blank | "Please enter 'A'-Active, 'I'-Inactive or blank for all." |
| 9 | Detail | Remove date must not be blank | "Kiosk remove date to must not be blank." |
| 10 | Detail | Remove date must be a valid DDMMYYYY date in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 11 | Detail | Remove date must be on/after the class publish date | "Remove date must be >= Publish date." |
| 12 | Detail | Remove date must be on/after the system date | "Remove date must be >= System date." |
| 13 | Detail | Changed balance must not exceed available seats (max - active - reserved - waiting) | "New Kiosk balance > balance count in class master." |
| 14 | Detail | If remove date is today, balance must be zero | "Remove date is today, balance must be zero." |
| 15 | Detail | KIOSK reserve count > 0 blocks the update (registration in process) | "KIOSK reserve count >0. KIOSK reg is in process.Pls chk." |
| 16 | Detail | Class master locked: retry or unlock prompt (warning, not an error) | "Determine who is using class master before pressing Cmd 05." |

Messages 10 ("Kiosk remove date cannot be EARLIER than system date.") and 16
("Rec not exist in KIOSK schedule.Not allow to upload.") are defined in the
source message table but are not referenced by any active line of the current
program; message 16 was superseded by the 02/07/2019 add-new-class logic (BR-024).
Source: KSC504.RPG lines 939-961.

## 7. Data Entities

| Entity (business term) | Physical file | Used as |
|---|---|---|
| KIOSK class list | KSCKLD (logical: KSCKLDL1; update format: RKSCKLD) | Primary list source and update target |
| KIOSK course schedule | KSCKSD (logical: KSCKSDL1) | Upload target: update / delete / add-via-KSC510 |
| Class master | SGMCLS (update format: RSGMCLS) | Class size counts (via SGM695), reserved count update, lock handling |
| School (store) | TBLSTR | School validity and school name |
| Course control | SGMCCTL1 (logical on the course control file) | Course short-name validation and description |
| Course unit | SGMCCUL1 (logical on the course unit file) | Unit description on the detail screen |
| User master | SCHUSR | Creator/updater user names on the detail screen |
| User-to-school authorisation | SCHUALL1 (logical) | Default school at start-up |
| Menu user preference | MENUPRF | Internal user number |
| Screen control | MENUCTL | Screen header |
| Status value table / day value table | value tables SZSTSF, SZDAYC (resolved via TBLF04) | Status and day-of-week text echoes |

File key structures, field types and lengths are not provable from this module's
staged source (no DDS files staged); field names and usage above are as referenced
by the program. See the ERD document for the entity model.

## 8. External Interfaces

| Program | Purpose in this module |
|---|---|
| SGM526 | Authorised school number search (Cmd 02 cycle) |
| SWS561 | Course short-name search (Cmd 03 cycle) |
| SGM527 | Cross-school authority check (filter check + per-record when all schools) |
| SGM525 | DDMMYYYY date format validation |
| DAT506 | Date year-range validation (supplies its own message) |
| DAT507 | Date format conversion (DMY <-> YMD) throughout |
| DAT508 | Current date with century |
| TBLF04 | Value table lookup (status table SZSTSF, day table SZDAYC) |
| SGM601 | View Class Details popup (row code 'L' and detail Cmd 03) |
| SGM695 | Class master counts: max / active / reserved / waiting per class number |
| DEV500 | Shared lock message with retry/unlock choice (class master lock) |
| KSC510 | Add the class to the KIOSK course schedule (new-record upload path) |

## 9. Security and Authorization

- No CLP wrapper and no program-level authentication (BR-001): access is gated by
  the menu and IBM i object authority.
- The internal user number comes from the menu preference file; a user without a
  preference record effectively has no school access (BR-002).
- Cross-school authority (SGM527) is enforced twice: (a) for the school entered
  on the list screen -- failure shows "You are not authorised to access this
  school." and blocks the search (BR-007); (b) for every record when the School
  field is blank (all schools) -- unauthorised records are silently skipped
  (BR-012.3).
- All updates carry the internal user number, the system date and the current
  time as updated-by audit fields (BR-021/BR-022/BR-023).

## 10. Error Messages

See section 6 (Validation Rules) for the messages used by active code, and the
full table at KSC504.RPG lines 939-961 for all 18 defined messages (including the
two unused: 10 and 16).

## 11. Change Markers And Modification History

Program header modification list (KSC504.RPG lines 9-20):

| Date | Author | Description |
|---|---|---|
| 15/01/2019 | Janice Tay | Original program |
| 18/06/2019 | TAYLH | Amend program loading bugs |
| 19/06/2019 | TAYLH | Chg to F7 = Accept to F7 = Update & Upload |
| 02/07/2019 | TAYLH | Allow add new class to KIOSK course schedule; only remove date or bal = 0 then update |
| 12/08/2021 | TAYLH | Remove Waiting list count, skip upd Res cnt; show Act/Reserve/Allocate/Register/Balance in clearer display screen |
| 09/09/2021 | TAYLH | Skip upd KIOSK course schedule class if start date > Sys date |
| 18/09/2021 | TAYLH | Allow zero balance to mtd schedule & update |
| 11/09/2025 | TAYLH | Amend program logic (chains now keyed class number + status 'A') |

Active code carries 5-character change markers in columns 1-5 (180619, 190619,
020719, 120821, 090921, 180921, 110925); these mark active (not commented-out)
lines. The only commented-out (col-7 '*') code blocks are: a superseded SETLL key
list KLD1 (lines 399-407), the superseded remove-date upper-bound filter (line
422), the superseded min/max tracking variants (lines 488-505), the superseded
chain-by-XSCCLS/JSCCLS forms (lines 578, 865, 927), the removed waiting-list
reserved-count add (line 890), and the removed "record not exist in KIOSK
schedule" block (lines 805-809). No col-7 '-' commented lines exist in this
source.

## 12. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation generated from staged source (KSC504.RPG 961 lines, KSC504FM.DSPF 249 lines) |

## 9. User Stories

# KIOSK Class Maintenance
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for module S641 "KIOSK Class Maintenace" (screen title "KIOSK Class
Maintenance", program KSC504, no CLP wrapper). Every story and acceptance
criterion is traceable to the staged source (KSC504.RPG, 961 lines; KSC504FM.DSPF,
249 lines). Where behaviour is not provable from the staged source, the text says
"Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S641 -- KIOSK Class Maintenace |
| Primary Program | KSC504 (RPG OPM) |
| Controller | None (no CLP staged; menu calls KSC504 directly) |
| Menu | S641 "KIOSK Class Maintenace" (screen title "KIOSK Class Maintenance") |
| Access Level | Menu and IBM i object authority only; in-program school authority checks via SGM527 (cross-school) |
| Source Files | KSC504.RPG (961 lines), KSC504FM.DSPF (249 lines) |
| Source Folder | 01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\ |
| Written (source) | 15/01/2019, Janice Tay; amendments by TAYLH 2019-2025 |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Module Access | US-001 |
| Epic 2: List Filters And Search | US-002, US-003, US-004 |
| Epic 3: Browsing The KIOSK Class List | US-005, US-006 |
| Epic 4: Maintain Schedule Details | US-007, US-008, US-009 |
| Epic 5: Update And Upload To The KIOSK | US-010, US-011, US-012 |

## How To Access This Module

The school administration user opens menu S641 "KIOSK Class Maintenace". The
program runs directly (no CLP, no program-level authority gate); the user must
hold school access authority (SGM527) for the school being searched and, when
browsing all schools, for each record's school. The list screen shows the
system date, the filter fields (school, course code, publish date from/to,
record status) and the subfile of matching KIOSK class list records.

## Epic 1: Module Access

### US-001 | Open the module from the menu
As a school administration user, I want to open "KIOSK Class Maintenance" from
the menu, so that I can review and maintain the classes published on the KIOSK
course schedule.

Acceptance criteria:
- The menu option S641 starts program KSC504 directly; there is no CLP wrapper
  and no program-level authentication step in the staged source.
- At start-up the screen header (from the menu control file) is displayed with
  the system date and time.
- The user's internal user number is resolved from the menu user preference file
  by signed-on user ID; if the user has no preference record, the internal user
  number is treated as zero.
- If the user's school authorisation list holds a record flagged as the user's
  default school, that school number is pre-filled in the School field with its
  name resolved from the school table; otherwise the field starts blank.
- The record status filter starts at 'A' (Active) with its text echo.
- The first list load runs automatically and, on that first load only, the
  publish date from/to fields are filled with the earliest class start date and
  the latest KIOSK remove date among the displayed records.

## Epic 2: List Filters And Search

### US-002 | Search by school and by course using the search commands
As a school administration user, I want to pick a school or a course code with
the search commands instead of typing, so that I only see classes I am allowed
to work with.

Acceptance criteria:
- Cmd 02 opens the authorised-school search; the schools offered are only those
  the user is authorised for (search program SGM526 keyed on the internal user
  number). Holding Cmd 02 cycles to the next school. Selecting a school fills
  the School field and triggers a re-search.
- Cmd 03 opens the course short-name search (SWS561, keyed on the internal user
  number and the current course code). Selecting a course fills the Course Code
  field with the short name and the course description echo and triggers a
  re-search. A returned short name that is not in the course control file
  clears the Course Code field.
- The list is re-loaded (subfile cleared and re-searched) after a school or
  course is selected.

### US-003 | Validate the school and course filters
As a school administration user, I want the system to reject an invalid or
unauthorised school or course, so that I cannot search classes I may not see.

Acceptance criteria:
- If the School field is blank, the message "Please enter valid school number."
  is shown and the School field is highlighted; the search does not run.
- If the entered school number does not exist in the school table, the same
  message is shown and the search does not run.
- If the cross-school authority check (SGM527) for user + school is not OK, the
  message "You are not authorised to access this school." is shown and the
  search does not run.
- A blank Course Code means all courses (screen text "Blank for all courses").
- If the entered course short name is not in the course control file, the
  message "Please enter valid course code." is shown and the Course Code field
  is highlighted.

### US-004 | Filter by publish date range or record status
As a school administration user, I want to narrow the list by the publish date
window or by record status, so that I find exactly the KIOSK entries I need.

Acceptance criteria:
- If publish date from, publish date to and the record status are all blank,
  the message "Please enter publish date from & date to or status." is shown.
- If a to-date is entered without a from-date: "Please enter publish date
  from."; if a from-date is entered without a to-date: "Please enter Publish
  date to".
- Each entered date must be a valid DDMMYYYY date ("Date must be in DDMMYYYY
  format.") and must pass the year-range check.
- The to-date must be on/after the from-date ("Publish date to must be >=
  Publish date from.").
- The status must be 'A' (Active), 'I' (Inactive) or blank (all); any other
  value shows "Please enter 'A'-Active, 'I'-Inactive or blank for all."
- If the status is 'I' (Inactive), both publish dates are cleared and the list
  is re-searched immediately (inactive search ignores dates).
- With both dates entered, a record is listed only when its KIOSK remove date
  is after the publish-from date and its class start date is on/before the
  publish-to date.
- With a blank school (all schools), records in schools the user is not
  authorised for are silently excluded from the list.
- With a course code entered, only records of that course are listed.

## Epic 3: Browsing The KIOSK Class List

### US-005 | See the KIOSK classes in a subfile
As a school administration user, I want the matching KIOSK class list records in
a subfile, so that I can scan the classes currently scheduled on the KIOSK.

Acceptance criteria:
- Each subfile row shows: selection code (blank), school, publish date, KIOSK
  remove date, class number, course unit, day of week, start time, peak flag,
  class date, and the allocated / registered / balance counts plus the record
  status.
- Dates on the row are shown in DDMMYYYY format.
- The subfile displays 10 lines per page and pages forward/back for larger
  result sets; an empty result leaves the subfile blank and the screen simply
  waits for further input.
- The list scan starts at the selected school and stops at the first record of
  another school when a specific school is chosen.

### US-006 | View class details from the list
As a school administration user, I want to view the class details for a listed
record without changing anything, so that I can check the class before deciding
to maintain it.

Acceptance criteria:
- Entering 'L' in the selection column of a row displays the class information
  popup (SGM601) for that row's class number; the selection code is then
  cleared.
- Entering 'M' in the selection column opens the Maintain Schedule Details
  screen for that row (see US-007).
- Any other selection code leaves the row unchanged.

## Epic 4: Maintain Schedule Details

### US-007 | Open the maintenance detail screen for a selected class
As a school administration user, I want to open the detail screen for a KIOSK
class, so that I can review and, where allowed, change its KIOSK remove date
and balance.

Acceptance criteria:
- The detail screen shows: school number and school name, course unit and unit
  description, course short name, day of week and day text, start/end time,
  payment period, class number, class type, KIOSK allocated and balance counts,
  class publish date, KIOSK remove date, birth-date from/to, class date, the
  record status text, the class size counts (max / active / reserved from
  SGM695), and the created-by and updated-by date/time/user with the user names
  resolved from the user master.
- The detail screen is editable (Remove Date and balance input, Cmd 07 shown)
  only when the KIOSK class list record is found by class number with status
  'A' AND its KIOSK remove date is after the system date AND its status is
  'A'. In every other case the screen is display-only.
- Cmd 01 returns to the list screen without any change.
- Cmd 03 shows the class information popup (SGM601) and returns to the detail
  screen.

### US-008 | Change the KIOSK remove date and balance with full validation
As a school administration user, I want to change the KIOSK remove date and/or
the KIOSK balance on the detail screen, so that the class stays on (or drops
off) the KIOSK at the right time with the right number of seats.

Acceptance criteria:
- A blank remove date is rejected: "Kiosk remove date to must not be blank."
- An invalid remove date is rejected: "Date must be in DDMMYYYY format." or the
  year-range message.
- A remove date before the class publish date is rejected: "Remove date must be
  >= Publish date."
- A remove date before the system date is rejected: "Remove date must be >=
  System date."
- If the balance is changed, it must not exceed the available seats, computed
  as class maximum size minus active count minus reserved count minus waiting
  count; otherwise: "New Kiosk balance > balance count in class master."
- If the new remove date equals the system date, the balance must be zero;
  otherwise: "Remove date is today, balance must be zero."

### US-009 | Return from the detail screen without saving
As a school administration user, I want to be able to abandon the detail screen
without writing anything, so that a review never causes an unintended update.

Acceptance criteria:
- Cmd 01 on the detail screen returns to the list screen; no file is updated and
  the subfile keeps its previous contents.

## Epic 5: Update And Upload To The KIOSK

### US-010 | Update and upload the class to the KIOSK with one command
As a school administration user, I want to confirm my changes with Cmd 07
"Update and Upload to KIOSK" and have the KIOSK kept in sync automatically, so
that the KIOSK schedule always reflects the maintained remove date and balance.

Acceptance criteria:
- The KIOSK class list record is updated (remove date, balance, allocated count
  = balance + registered count, updated-by date/time/user) only when the remove
  date or the balance actually changed.
- If the new remove date equals the system date OR the new balance is zero, the
  KIOSK class list record is additionally set to status 'I' (Inactive) and its
  stored remove date is set to the system date.
- The class master record is updated with reserved count = existing reserved
  count + new KIOSK balance (waiting count not added) and the updated-by
  date/time/user.
- If the class already has a KIOSK course schedule record and the remove date
  or balance changed: when the new balance is zero OR the new remove date is
  today, the schedule record is deleted; otherwise the schedule record is
  updated with the allocated count, the new balance, the KIOSK reserve count
  reset to zero, and the updated-by date/time/user.
- If the class has no KIOSK course schedule record yet, and the class start
  date is on/before today, the KIOSK remove date is after today, and the status
  is 'A', program KSC510 is called with the class number to add the class to
  the KIOSK course schedule.
- After the update and upload, the list screen is re-loaded with the current
  search criteria.

### US-011 | Be protected while a KIOSK registration is in process
As a school administration user, I want the update to be blocked while a KIOSK
registration against the class is still in process, so that I never corrupt an
in-flight registration.

Acceptance criteria:
- On the first Cmd 07 for the detail screen, if the class already has a KIOSK
  course schedule record whose KIOSK reserve count is greater than zero, the
  message "KIOSK reserve count >0. KIOSK reg is in process.Pls chk." is shown
  and no update is written.
- After this check has run once for the screen, it is not repeated for further
  Cmd 07 attempts on the same screen session.

### US-012 | Be warned when the class master is locked by another job
As a school administration user, I want a clear prompt when the class master
record is locked, so that I can resolve the lock before the update proceeds.

Acceptance criteria:
- When the class master record is locked at Cmd 07, the shared message program
  (DEV500) shows the warning "Determine who is using class master before
  pressing Cmd 05." and offers retry or unlock.
- If the user chooses retry, the class master is re-chained and the update
  proceeds when the lock is gone.
- If the user chooses unlock, the record is unlocked, no update is written, and
  control returns to the detail screen.

## Known Gaps And Business Risks

- The internal behaviour of program KSC510 (the add-to-KIOSK-schedule program
  called on the new-record upload path) is not staged for this module: "Unable
  to determine from source code." (its interface as called from KSC504 -- one
  parameter, the class number -- is fully determined).
- The internal logic of SGM526 (school search), SWS561 (course search), SGM525
  (date format check), DAT506 (year-range check), SGM695 (class counts), SGM601
  (class info popup) and DEV500 (lock message) is not staged for this module;
  only their interface as called from KSC504 is documented.
- DDS (file description) sources for all files used by KSC504 are not staged;
  key structures and field definitions are inferred from program usage only.
- The subfile command area of the list screen still shows the stale prompt
  "Cmd 07 = Accept"; the command has no handler on the list screen (no
  business function is lost -- the effective update is Cmd 07 on the detail
  screen).

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 user stories generated from staged source |

## 9A. Embedded ERD (Business View)

# KIOSK Class Maintenance
## Entity Relationship Diagram (Business View)
> **Module:** KIOSK Class Maintenance (KSC504)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** KSCKLD, KSCKLDL1, RKSCKLD, KSCKSD, KSCKSDL1, SGMCLS, RSGMCLS, TBLSTR, SGMCCTL1, SGMCCUL1, SCHUSR, SCHUALL1, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps And Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key (as used by KSC504) | Role in this module |
|---|---|---|---|
| KIOSK Class List | KSCKLD (logical: KSCKLDL1; update format: RKSCKLD) | School number (file key, SETLL/READ-E); class number + record status 'A' (logical KSCKLDL1, via key list) | Primary list source (read) and update target (remove date, balance, allocated count, status, audit fields) |
| KIOSK Course Schedule | KSCKSD (logical: KSCKSDL1) | Class number | Upload target: record updated, deleted, or added (via KSC510) |
| Class Master | SGMCLS (update format: RSGMCLS) | Class number | Class size counts (via SGM695), reserved count update, record-lock handling |
| School | TBLSTR | School (store) number | School filter validity, school name, default-school name |
| Course Control | SGMCCTL1 (logical key on the course control file) | Course short name | Course filter validation, course number and description |
| Course Unit | SGMCCUL1 (logical key on the course unit file) | Course unit short name | Unit description on the detail screen |
| User Master | SCHUSR | User ID | Creator / updater user names on the detail screen |
| User School Authorization | SCHUALL1 (logical key) | User number + default flag | Default school pre-fill at start-up |
| Menu User Preference | MENUPRF | Signed-on user ID | Internal user number for lookups and audit fields |
| Screen Control | MENUCTL | Key 1 record | Screen header text |

Value tables SZSTSF (record status) and SZDAYC (day of week) are resolved through
program TBLF04; their physical table file is not identified in this module's
staged source.

## 2. ERD Diagram

> **Figure 4 -- ERD** (placeholder; rendered image to be created separately as
> `diagrams/fig4_erd.jpg`)

```mermaid
erDiagram
    SCHOOL ||--o{ KIOSK_CLASS_LIST : "hosts"
    COURSE_CONTROL ||--o{ KIOSK_CLASS_LIST : "codes"
    COURSE_UNIT ||--o{ KIOSK_CLASS_LIST : "units"
    CLASS_MASTER ||--|| KIOSK_CLASS_LIST : "mirrored by"
    CLASS_MASTER ||--o| KIOSK_COURSE_SCHEDULE : "published to"
    KIOSK_CLASS_LIST ||--o| KIOSK_COURSE_SCHEDULE : "synced to"
    USER_MASTER ||--o{ USER_SCHOOL_AUTHORIZATION : "authorised via"
    USER_SCHOOL_AUTHORIZATION }o--|| SCHOOL : "grants access to"
    USER_MASTER ||--o| MENU_USER_PREFERENCE : "has preference"
    USER_MASTER ||--o{ KIOSK_CLASS_LIST : "audits"
    USER_MASTER ||--o{ CLASS_MASTER : "audits"

    KIOSK_CLASS_LIST {
        int KSCSTR "school number"
        int KSCCLS "class number"
        string KSCCSN "course short name"
        string KSCCSU "course unit"
        string KSCSTS "record status A or I"
        int KSCSTD "class start publish date YYYYMMDD"
        int KSCRVD "KIOSK remove date YYYYMMDD"
        int KSCALC "allocated count"
        int KSCRGC "registered count"
        int KSCBLC "balance count"
    }
    KIOSK_COURSE_SCHEDULE {
        int class_number "class number key"
        int KSDALC "allocated count"
        int KSDBLC "balance count"
        int KSDRSC "KIOSK reserve count"
        int KSDCUD "updated date"
    }
    CLASS_MASTER {
        int class_number "class number key"
        int SCLRES "reserved count"
        int SCLUDT "updated date"
    }
    SCHOOL {
        int school_number "school store number"
        string school_name "school name"
    }
    COURSE_CONTROL {
        string SGCSNM "course short name"
        int SGCNUM "course number"
        string SGCDSC "course description"
    }
    COURSE_UNIT {
        string unit_short_name "course unit key"
        string SGUDSC "unit description"
    }
    USER_MASTER {
        int user_id "user ID"
        string SCHNAM "user name"
    }
    USER_SCHOOL_AUTHORIZATION {
        int user_number "internal user number"
        string default_flag "default school flag Y"
        int STRNUM "store number"
    }
    MENU_USER_PREFERENCE {
        string USERID "signed-on user ID"
        int MENUSR "internal user number"
    }
```

Note: attribute names are as referenced by KSC504's program code and display
file. No DDS source is staged for these files, so full field lists, types and
key structures beyond the program's usage are "Unable to determine from source
code."

## 3. Entity Definitions

### 3.1 KIOSK_CLASS_LIST (file KSCKLD)

The KIOSK class list holds one row per class that is (or was) offered on the
KIOSK. KSC504 reads it as the list source (forward from the selected school) and
updates it via the renamed update format RKSCKLD.

Fields referenced by KSC504:

| Field | Meaning (business view) | Display type (from DSPF / program usage) |
|---|---|---|
| KSCSTR | School number | 3,0 numeric |
| KSCCLS | Class number | 8,0 numeric |
| KSCCSN | Course short name | 8-char |
| KSCCSU | Course unit | 8-char |
| KSCDAY | Day of week | 1-char |
| KSCPEK | Peak flag (P/N) | 1-char |
| KSCSTM / KSCETM | Class start / end time | 4,0 numeric (HHMM display) |
| KSCPYP | Payment period | 2,0 numeric |
| KSCSTD | Class start / publish date (YYYYMMDD) | 8,0 numeric |
| KSCRVD | KIOSK remove date (YYYYMMDD) | 8,0 numeric |
| KSCBDF / KSCBDT | Birth-date from / to (YYYYMMDD) | 8,0 numeric |
| KSCDTE | Class date (schedule date) | 8,0 numeric |
| KSCCTY | Class type | 10-char |
| KSCALC | KIOSK allocated count | 2,0 numeric |
| KSCRGC | Registered count | 2,0 numeric |
| KSCBLC | KIOSK balance count | 2,0 numeric |
| KSCSTS | Record status ('A' active, 'I' inactive) | 1-char |
| KSCCDT / KSCCTI / KSCCID | Created date / time / user ID | 8,0 / 6,0 / 5,0 numeric |
| KSCUDT / KSCUTI / KSCUID | Updated date / time / user ID | 8,0 / 6,0 / 5,0 numeric |

### 3.2 KIOSK_COURSE_SCHEDULE (file KSCKSD)

The KIOSK course schedule is the schedule actually served by the KIOSK. KSC504
chains it by class number (logical KSCKSDL1) and, when a maintained record
changes, updates it (allocated, balance, reserve count reset to zero, audit
fields), deletes it (new balance zero or new remove date today), or adds it
through program KSC510 (new record).

Fields referenced by KSC504:

| Field | Meaning (business view) |
|---|---|
| class number (key; field name not referenced in KSC504) | Link to the class |
| KSDALC | Allocated count (copied from the KIOSK class list allocated count) |
| KSDBLC | Balance count (copied from the KIOSK class list balance) |
| KSDRSC | KIOSK reserve count (reset to 0 on update; blocks update when > 0) |
| KSDCUD / KSDCUH / KSDCUM | Updated date / time / user |

### 3.3 CLASS_MASTER (file SGMCLS)

One record per class; holds the class size and registration counts. KSC504
chains it at Cmd 07 (with lock handling), updates the reserved count via the
renamed update format RSGMCLS, and obtains the size counts (max / active /
reserved / waiting) from program SGM695.

Fields referenced by KSC504:

| Field | Meaning (business view) |
|---|---|
| class number (key; field name not referenced in KSC504) | Link to the class |
| SCLRES | Reserved count (increased by the new KIOSK balance) |
| SCLUDT / SCLUTI / SCLUID | Updated date / time / user |

Size counts (max, active, reserved, waiting) are returned by SGM695, not read
directly by KSC504.

### 3.4 SCHOOL (file TBLSTR)

Schools (stores). Chained for the school filter (validity + name) and per
record when browsing all schools. Fields referenced: school number (3,0),
school name (35-char).

### 3.5 COURSE_CONTROL (logical SGMCCTL1)

Course control keyed by course short name. Fields referenced: SGCSNM (8-char
short name), SGCNUM (course number, 6,0), SGCDSC (40-char description).

### 3.6 COURSE_UNIT (logical SGMCCUL1)

Course unit keyed by unit short name. Fields referenced: unit short name
(8-char key), SGUDSC (40-char unit description).

### 3.7 USER_MASTER (file SCHUSR)

User master keyed by user ID (5,0). Fields referenced: user ID, SCHNAM
(30-char user name). Used to resolve the created-by / updated-by names on the
detail screen.

### 3.8 USER_SCHOOL_AUTHORIZATION (logical SCHUALL1)

User-to-school authorisation. Chained on internal user number + default flag
'Y' to pre-fill the default school (STRNUM, 3,0). The same authorisation is
also the basis of the SGM526 school search and the SGM527 authority checks
(interfaces of those programs are outside this module's staged source).

### 3.9 MENU_USER_PREFERENCE (file MENUPRF)

Menu user preference keyed by signed-on user ID. Field referenced: MENUSR
(internal user number, 5,0). A missing record yields internal user number 0.

### 3.10 SCREEN_CONTROL (file MENUCTL)

Screen header control (key 1 record). Fields referenced: CTLCTR, CTLSCR
(40-char header text).

## 4. Relationship Descriptions

| # | Relationship | Cardinality | Enforced by |
|---|---|---|---|
| 1 | SCHOOL hosts KIOSK_CLASS_LIST | 1:n | KSC504 list scan stops at the next school; school filter validated by chain (no referential integrity in source) |
| 2 | COURSE_CONTROL codes KIOSK_CLASS_LIST | 1:n | Course filter chain on KSCCSN (validation only) |
| 3 | COURSE_UNIT units KIOSK_CLASS_LIST | 1:n | Unit description chain on KSCCSU (display only) |
| 4 | CLASS_MASTER mirrored by KIOSK_CLASS_LIST | 1:1 | KIOSK class list keyed by class number + status 'A'; update written to both files in the same command |
| 5 | CLASS_MASTER published to KIOSK_COURSE_SCHEDULE | 1:0..1 | Schedule record per class; added via KSC510, deleted when the class drops off |
| 6 | KIOSK_CLASS_LIST synced to KIOSK_COURSE_SCHEDULE | 1:0..1 | UPLDG subroutine keeps the schedule record consistent (allocated, balance, reserve count reset) |
| 7 | USER_MASTER authorised via USER_SCHOOL_AUTHORIZATION | 1:n | Default-school lookup; basis of SGM526/SGM527 checks (program logic outside staged source) |
| 8 | USER_SCHOOL_AUTHORIZATION grants access to SCHOOL | n:1 | Per-record authority filtering in the list |
| 9 | USER_MASTER has preference MENU_USER_PREFERENCE | 1:0..1 | Internal user number resolution |
| 10 | USER_MASTER audits KIOSK_CLASS_LIST / CLASS_MASTER | 1:n | Updated-by user field written from the internal user number |

## 5. Key Design Notes

- **Dual file pair.** The KIOSK class list (KSCKLD) is the maintained "source of
  truth" for what is on the KIOSK; the KIOSK course schedule (KSCKSD) is the
  served schedule. KSC504 writes both (plus the class master) in one command to
  keep them consistent. The KIOSK class list record is auto-set to status 'I'
  when its remove date is today OR its balance is zero (and its stored remove
  date is then set to the system date).
- **Rename update formats.** Updates to KSCKLD and SGMCLS are issued through
  the renamed file formats RKSCKLD and RSGMCLS (F-spec rename entries); they
  address the same physical files as the read paths.
- **Status-scoped chains.** Since the 11/09/2025 change, the detail, update and
  add-via-KSC510 chains use the key list (class number + status 'A'), so
  inactive KIOSK class list records are never updated through this module.
- **Audit trail.** Every write (KIOSK class list, class master, KIOSK course
  schedule) stamps updated date = system date (YYYYMMDD), updated time =
  current time (HHMMSS), updated user = internal user number.
- **Value tables.** Record status and day-of-week text echoes come from value
  tables SZSTSF and SZDAYC resolved through TBLF04; the physical table file is
  not identified in the staged source.

## 6. Known Gaps And Migration Notes

- No DDS (file description) source is staged for any of the files above; all
  key structures, field lists and types beyond what KSC504 references are
  "Unable to determine from source code."
- The physical files behind the logical files KSCKLDL1, KSCKSDL1, SGMCCTL1,
  SGMCCUL1 and SCHUALL1, and the physical table file behind SZSTSF/SZDAYC, are
  not identified in this module's staged source.
- The exact behaviour of the add path (program KSC510) is outside the staged
  source; only the call interface (one parameter: class number) is known.
- Referential integrity is application-enforced only (chain + validation); no
  DB-level constraints are visible from this module.

## 7. Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | placeholder (fenced erDiagram block in section 2; image to be rendered separately) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD generated from staged source (no DDS staged; attributes as referenced by program and display file) |

## 10. Validation Rules

| # | Where | Rule | Message (exact text from source) |
|---|---|---|---|
| 1 | List | School number must be entered, must exist in the school table, and the user must be authorised for it | "Please enter valid school number." / "You are not authorised to access this school." |
| 2 | List | Entered course short name must exist in the course control file | "Please enter valid course code." |
| 3 | List | At least one of publish-from / publish-to / status must be set | "Please enter publish date from & date to or status." |
| 4 | List | Publish-from required when publish-to is entered | "Please enter publish date from." |
| 5 | List | Publish-to required when publish-from is entered | "Please enter Publish date to" |
| 6 | List | Both publish dates must be valid DDMMYYYY dates in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 7 | List | Publish-to must be on/after publish-from | "Publish date to must be >= Publish date from." |
| 8 | List | Status must be A, I, or blank | "Please enter 'A'-Active, 'I'-Inactive or blank for all." |
| 9 | Detail | Remove date must not be blank | "Kiosk remove date to must not be blank." |
| 10 | Detail | Remove date must be a valid DDMMYYYY date in the allowed year range | "Date must be in DDMMYYYY format." / DAT506 year-range message |
| 11 | Detail | Remove date must be on/after the class publish date | "Remove date must be >= Publish date." |
| 12 | Detail | Remove date must be on/after the system date | "Remove date must be >= System date." |
| 13 | Detail | Changed balance must not exceed available seats (max - active - reserved - waiting) | "New Kiosk balance > balance count in class master." |
| 14 | Detail | If remove date is today, balance must be zero | "Remove date is today, balance must be zero." |
| 15 | Detail | KIOSK reserve count > 0 blocks the update (registration in process) | "KIOSK reserve count >0. KIOSK reg is in process.Pls chk." |
| 16 | Detail | Class master locked: retry or unlock prompt (warning, not an error) | "Determine who is using class master before pressing Cmd 05." |

Messages 10 ("Kiosk remove date cannot be EARLIER than system date.") and 16
("Rec not exist in KIOSK schedule.Not allow to upload.") are defined in the
source message table but are not referenced by any active line of the current
program; message 16 was superseded by the 02/07/2019 add-new-class logic
(BR-024). Source: KSC504.RPG lines 939-961.

## 11. Business Objects

| Object | Composition | Notes |
|---|---|---|
| List filter | school, course short name (+ number, description), publish-from, publish-to, record status (+ text) | Validated before every search (section 10) |
| Subfile row | selection code (M/L), school, publish date, remove date, class number, course unit, day, start time, peak, class date, allocated/registered/balance counts, status | Dates displayed DDMMYYYY; 10 rows per page |
| Detail record | all KIOSK class list display fields plus names/descriptions resolved from TBLSTR, SGMCCUL1, SCHUSR and day/status value tables; class size counts from SGM695 | Editable fields: remove date, balance (only under the edit condition of BR-015) |
| Audit stamp | updated date (system date YYYYMMDD), updated time (HHMMSS), updated user (internal user number) | Applied to every write |

## 12. Database Analysis

### 12.1 ERD Diagram

See section 9A (Embedded ERD, Business View) -- the full entity model and the
fenced `erDiagram` block are there; the rendered image will be
`diagrams/fig4_erd.jpg`.

### 12.2 Files Read

- **KSCKLD / KSCKLDL1** -- KIOSK class list: SETLL/READ-E forward scan from the
  selected school (list load); chain by class number + status 'A' (detail,
  update, add-via-KSC510 guard).
- **KSCKSDL1** -- KIOSK course schedule: chain by class number (registration-in-
  process guard, upload update/delete, new-record detection).
- **SGMCLS** -- class master: chain by class number at Cmd 07 (lock handling)
  and for the reserved-count update.
- **TBLSTR** -- school table: school filter validity and name; default-school
  name; per-row school name on the detail screen.
- **SGMCCTL1** -- course control by short name: course filter validation,
  course number and description.
- **SGMCCUL1** -- course unit by short name: unit description on the detail
  screen.
- **SCHUSR** -- user master: created-by / updated-by user names on the detail
  screen.
- **SCHUALL1** -- user school authorisation: default school (user + 'Y').
- **MENUPRF** -- internal user number from the signed-on user ID.
- **MENUCTL** -- screen header (key 1).
- **KSC504FM (SCRN2)** -- subfile chain by row number during selection
  processing.

### 12.3 Files Written

- **KSCKLD (via RKSCKLD)** -- remove date, balance, allocated count, status
  (auto-inactive), updated date/time/user; only when remove date or balance
  changed (UPDREC).
- **SGMCLS (via RSGMCLS)** -- reserved count (existing + new KIOSK balance),
  updated date/time/user (UPDREC).
- **KSCKSD** -- schedule record updated (allocated, balance, reserve count
  reset, audit) or deleted (new balance zero or new remove date today)
  (UPLDG); new
  records added by KSC510, not by KSC504 directly.
- **KSC504FM (SCRN2)** -- subfile rows written/cleared during list load and
  selection processing.

## 13. Data Flow

1. **In:** signed-on user ID (system), school, course code, publish date
   from/to, record status (list screen); selection codes M/L (subfile); remove
   date, KIOSK balance (detail screen); commands Cmd 01/02/03/07.
2. **Transform:** filter validation (existence, authority, date format/range/
   order, status table); list filtering (status, date window, school, course,
   per-record authority); date format conversions (YYYYMMDD <-> DDMMYYYY via
   DAT507); available-seats computation; allocated count = balance +
   registered; reserved count = reserved + balance.
3. **Out:** subfile list (10 rows/page); detail screen (display + 2 editable
   fields); class info popup (via SGM601); error/warning messages (18 defined
   messages); updated files: KSCKLD, SGMCLS, KSCKSD; KSC510 call (class
   number) for new schedule records.
4. **Audit:** every write carries updated date/time/user from the system date,
   current time and internal user number.

## 14. User Interface Analysis

### 14.1 SCRN1 / SCRN2 / SCRN3 -- List Screen

- Header: screen title "KIOSK Class Maintenance -", menu control text, system
  date, time.
- Filter lines: School (3-digit, lookup, error highlight under indicator 21),
  Course Code (8-char, lookup, description echo, error highlight under
  indicator 20), Publish Date From / To (DDMMYYYY, error highlights under
  indicators 22/23), Or Rec Sts (1-char + text echo, error highlight under
  indicator 24).
- Subfile (SCRN2, 10 lines/page): selection code, school (red), publish date,
  remove date, class number (blue), course unit (yellow), day (red), start
  time, peak flag, class date, allocated (white) / registered (blue) / balance
  (pink) counts, status.
- Subfile command area (SCRN3, shown with records): Cmd 01 Return, Cmd 02
  School, Cmd 03 Course, stale "Cmd 07 = Accept" prompt, row-code legend
  ('M' = Maint Schedule Details, 'L' = View Class Details), error line.
- Message line at position 24; change command (re-search) available.

### 14.2 SCRN4 -- Detail Screen

- Header: screen title "KIOSK Class Maintenance -", menu control text, system
  date, time; record status text under the title.
- Display fields: school, school name, course unit, unit description, course
  short name, day (+ day text), start/end time, payment period, class number,
  class type, KIOSK allocated/balance, class publish date, birth-date from/to,
  class date, class size counts "Class Max Size/Active/Reserved", created
  date/time/by (+ name), updated date/time/by (+ name).
- Editable (only under indicator 71): Remove Date, KIOSK balance (both
  underlined when editable, highlighted in red on error indicators 31/32).
- Commands: Cmd 01 Return, Cmd 03 View Class Details, Cmd 07 Update & Upload
  to KIOSK (shown only under indicator 71); error line.

## 15. Reports

None. KSC504 is an interactive program and produces no printer output or
reports. (The DSPF carries a PRINT keyword on the display file declaration, but
no printer file is defined or used.)

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called at | Parameters (out) | Purpose |
|---|---|---|---|
| DAT508 | start-up | system date (DDMMYYYY) | current date with century |
| DAT507 | start-up, list load, detail fill, detail validation, update | in-date + in/out format | date format conversion (DMY <-> YMD) |
| TBLF04 | start-up, filter validation, list load, detail fill | table name, value, description, found flag | value table lookup (SZSTSF, SZDAYC) |
| SGM526 | Cmd 02 (list) | internal user number, school number (cycle) | authorised school search |
| SWS561 | Cmd 03 (list) | internal user number, course short name (8) | course short-name search |
| SGM527 | filter validation; per record (all-schools mode) | internal user number, school number, result flag | cross-school authority check |
| SGM525 | filter validation; detail validation | date, error flag | DDMMYYYY format check |
| DAT506 | filter validation; detail validation | date, error flag, message | year-range check |
| SGM601 | row code 'L'; detail Cmd 03 | class number | class information popup |
| SGM695 | detail screen open | class number, max, active, reserved, waiting | class master counts |
| DEV500 | Cmd 07 (class master locked) | command key, program name, file name, command choice, warning message | lock warning with retry/unlock |
| KSC510 | Cmd 07 upload (no schedule record) | class number | add class to KIOSK course schedule |

### 16.2 Display Files

- **KSC504FM** (workstation): SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 (subfile
  command), SCRN4 (detail). The only display file used.

## 17. Error Handling

- All validation errors are handled by: copy the exact message text (ERR array,
  60-char entries) to the screen error line, set the field-highlight indicator
  (20-24 list, 31/32 detail), and return to the screen; the search/update is
  not run.
- File not-found conditions are handled per operation: blank echo fields for
  name/description lookups (TBLSTR, SGMCCUL1, SCHUSR, SGMCCTL1); filter
  rejection for the school/course filters; silent row skip in the list load;
  display-only detail screen when the KIOSK class list record is not found.
- Record lock: SGMCLS lock at Cmd 07 is handled via DEV500 with retry or
  unlock (unlock releases the lock and abandons the update).
- No error log is written; no exception handler (no monitor) exists in the
  source.
- Two defined messages (10 and 16) are unused by active code (section 10).

## 18. Security

- **Authentication pattern: none in program.** No CLP wrapper is staged and the
  RPG contains no SGM580/GETUSR call; access is gated by the menu and IBM i
  object authority (menu/object authority model).
- **Cross-school authority (SGM527)** is the effective data-level control:
  (a) the school filter must be a school the user is authorised for
  ("You are not authorised to access this school.", message 03); (b) when
  browsing all schools, every record's school is individually checked and
  unauthorised records are silently excluded.
- **User resolution:** the internal user number comes from MENUPRF; a user
  without a preference record gets user number 0, for which the school search
  and authority checks return no authorisation.
- **Audit:** all three file writes stamp updated date/time/user (internal user
  number).
- **Concurrent update control:** the class master record is chained (exclusive)
  at Cmd 07 with a DEV500 retry/unlock prompt; the KIOSK registration-in-
  process guard (reserve count > 0) protects against conflicting KIOSK
  registrations.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```text
KSC504 (KIOSK Class Maintenance)
|-- DAT508            current date with century (start-up)
|-- DAT507            date format conversion (many call points)
|-- TBLF04            value table lookup (start-up, filters, detail)
|-- SGM526            authorised school search (Cmd 02)
|-- SWS561            course short-name search (Cmd 03)
|-- SGM527            cross-school authority check (filters, per record)
|-- SGM525            DDMMYYYY date format check (filters, detail)
|-- DAT506            date year-range check (filters, detail)
|-- SGM601            class information popup (row code L, detail Cmd 03)
|-- SGM695            class master counts (detail open)
|-- DEV500            record-lock warning, retry/unlock (Cmd 07)
+-- KSC510            add class to KIOSK course schedule (Cmd 07, new record)
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    KSC504[KSC504 RPG] --> KSC504FM[KSC504FM display file]
    KSC504 --> KSCKLD[KSCKLD / KSCKLDL1 KIOSK class list]
    KSC504 --> KSCKSD[KSCKSD / KSCKSDL1 KIOSK course schedule]
    KSC504 --> SGMCLS[SGMCLS class master]
    KSC504 --> TBLSTR[TBLSTR school]
    KSC504 --> SGMCCTL1[SGMCCTL1 course control]
    KSC504 --> SGMCCUL1[SGMCCUL1 course unit]
    KSC504 --> SCHUSR[SCHUSR user master]
    KSC504 --> SCHUALL1[SCHUALL1 user school authorisation]
    KSC504 --> MENUPRF[MENUPRF menu user preference]
    KSC504 --> MENUCTL[MENUCTL screen control]
    KSC504 --> SGM526[SGM526 school search]
    KSC504 --> SWS561[SWS561 course search]
    KSC504 --> SGM527[SGM527 authority check]
    KSC504 --> SGM525[SGM525 date format check]
    KSC504 --> DAT506[DAT506 year range check]
    KSC504 --> DAT507[DAT507 date conversion]
    KSC504 --> DAT508[DAT508 system date]
    KSC504 --> TBLF04[TBLF04 value table lookup]
    KSC504 --> SGM601[SGM601 class info popup]
    KSC504 --> SGM695[SGM695 class counts]
    KSC504 --> DEV500[DEV500 lock message]
    KSC504 --> KSC510[KSC510 KIOSK schedule load]
```

## 21. Logical Architecture

- **Presentation:** one workstation display file with a 10-line subfile list
  and a detail screen; all navigation via command keys and row selection
  codes; all feedback via the error line and field highlights.
- **Application logic:** a single OPM RPG program with five subroutines
  (NEWOPT, LDSFLE, MTDDTL, UPDREC, UPLDG); a main list loop with tag-driven
  navigation (SCR01, RELOAD, END, SCR04, RETRY); all validation inline.
- **Data:** three persisted business files (KIOSK class list, class master,
  KIOSK course schedule) kept consistent in one command; lookup/reference
  files for names, descriptions, users and authorisation; shared date and
  table utilities.
- **Control/coordination:** application-level locking (chain SGMCLS + DEV500
  retry/unlock) and a business guard (KIOSK reserve count > 0) for
  concurrency; no job queues, no message passing.

## 22. Diagram Index

| Figure | Section | Subject |
|---|---|---|
| Figure 1 | 5.2 | Process flow |
| Figure 2 | 20 | Component dependency |
| Figure 3 | 19 | Call hierarchy |
| Figure 4 | 9A.2 / 12.1 | Entity relationship diagram |

All four figures are fenced mermaid/placeholder blocks in this document; the
rendered `.jpg` images are to be created separately (no images are rendered or
fetched by this build).

## 23. Technical Observations

### 23.1 Code Complexity

- 961 lines, 213 col-7 '*' comment lines, 0 col-7 '-' commented lines.
- One display file (4 records), 13 file-spec entries (12 files + rename
  format), 3 key lists (one of which, KSCSH, is defined but not referenced by
  active code), 2 E-spec arrays (DSC 3 x 40, ERR 18 x 60).
- 5 subroutines; tag-based navigation with DO/ENDDO loops; maximum nesting
  depth 4.
- 12 distinct programs called; every date entry goes through the shared
  DAT507/SGM525/DAT506 trio.

### 23.2 Notable Patterns

**Indicators (technical reference -- not used in business-view prose):**

| Indicator | Type | Set/reset points | Effect |
|---|---|---|---|
| IN02 | external | set on school/course selection (lines 147, 165, 797 obsolete), set after Cmd 07 (line 851); tested at RELOAD (line 344) | re-search flag |
| IN10 | external | set at start-up (line 119); cleared at end of list load (line 533); tested in list load (lines 485, 515) | first-time flag (date pre-fill) |
| IN20 | external | cleared each screen return (line 129); set on invalid course (line 213) | Course Code highlight |
| IN21 | external | cleared each screen return; set on invalid/unauthorised school (lines 186, 197) | School highlight |
| IN22 / IN23 | external | cleared each screen return; set on publish-from / publish-to errors (lines 222-297) | date field highlights |
| IN24 | external | cleared each screen return; set on invalid status (line 328) | status field highlight |
| IN31 / IN32 | external | cleared via MOVEA'0000' *IN,30 (line 707); 31 set on remove-date errors (lines 724, 735, 745, 759, 766, 788), 32 set on balance errors (lines 779, 817) | detail field highlights |
| IN50 | external | set in NEWOPT (line 387); cleared (line 389); SFLCLR (DSPF line 42) | clear subfile |
| IN51 | external | set per displayed row (line 480); cleared in NEWOPT (line 389); SFLDSP + command-area prompts (DSPF lines 35, 40-41, 114, 121-124) | subfile display flag |
| IN55 | external | READ-E not-found (line 411); DOWEQ end of list load (line 412) | end-of-scan |
| IN57 | external | subfile row chain not found (line 356); tested '0' (line 357) | skip stale row |
| IN71 | external | cleared at detail open (line 575); set when record found with future remove date and status 'A' (line 599) | detail edit flag (editable fields, Cmd 07 prompt) |
| IN72 | external | cleared after SGM695 (line 703); set after the first registration-in-process rejection (line 818); tested before the guard (line 812) | skip-check flag |
| IN91 | external | chain not found: KSCKLDL1 (lines 577, 865, 927), SGMCLS (line 887) | file-level not-found |
| IN92 | external | chain not found: TBLSTR (line 602), KSCKSDL1 (line 903) | file-level not-found |
| IN93 | external | SGMCCUL1 chain not found (line 607) | file-level not-found |
| IN96 | external | SCHUALL1 (line 77), TBLSTR (line 81), SGMCCTL1 (lines 160, 208) | file-level not-found |
| IN97 | external | MENUPRF chain not found (line 73) | user preference missing |
| IN98 | external | SGMCLS chain locked (line 824) | record lock |
| IN99 | external | MENUCTL (line 70), TBLSTR (lines 181, 182), SCHUSR (lines 680, 692) | file-level not-found |
| KA / KB / KC / KG | internal | Cmd 01 / Cmd 02 / Cmd 03 / Cmd 07 | command handlers (KG active in the detail loop only) |

**Key lists:** KEYS1 = internal user number + 'Y' (default school); KCLS =
class number + status 'A' (added 11/09/2025; drives the detail, update and
add-via-KSC510 chains); KSCSH = school + course short name (defined, unused by
active code).

**Date handling:** all stored dates are YYYYMMDD packed numbers; display is
DDMMYYYY; every conversion goes through DAT507; the system date is fetched with
century via DAT508 and normalised once at start-up.

**Message table:** DSC 01-03 (blank-field meanings) and ERR 01-18 are E-spec
arrays copied verbatim to the screens (lines 939-961).

### 23.3 Missing Documentation

- No DDS source for any file used (KSCKLD, KSCKSD, SGMCLS, TBLSTR, SGMCCTL1,
  SGMCCUL1, SCHUSR, SCHUALL1, MENUPRF, MENUCTL, and the value tables
  SZSTSF/SZDAYC): key structures and field definitions beyond program usage
  are "Unable to determine from source code."
- No CLP staged; the menu entry definition is not in the staged source (the
  menu number S641 comes from the module reference, not from KSC504's own
  source).
- Sources of SGM695 and KSC510 are not staged (Appendix A).

### 23.4 Commented-Out / Removed Code

All comment lines are col-7 '*'; there are no col-7 '-' commented lines. The
col-5 change markers ('180619', '190619', '020719', '120821', '090921',
'180921', '110925', plus '|' continuation) mark ACTIVE amended lines, not
commented code. Commented-out (superseded) code blocks:

| Lines | Superseded code | Replaced by |
|---|---|---|
| 399-407 | key list KLD1 (school + from date) and SETLL on it | plain SETLL on the school key (line 409) |
| 422 | remove-date upper-bound filter (remove date on/before publish-to) | class start date after publish-to test (line 423) |
| 488-505 | earlier min/max date tracking variants | QFRDT/QTODT tracking (lines 492-506) |
| 578, 865, 927 | chain by XSCCLS / JSCCLS alone | chain by key list KCLS (class + status 'A') |
| 598 | balance > 0 part of the edit condition | removed 18/09/2021 (zero balance allowed) |
| 805-809 | "record not exist in KIOSK schedule, not allow to upload" block | add-new-class path via KSC510 (lines 923-936) |
| 890 | ADD waiting count to class master reserved count | waiting count no longer added (12/08/2021) |
| DSPF 240, 245 | waiting-count display field and label | removed 12/08/2021 |
| DSPF 121 | "Cmd 07 = Accept" prompt on the list screen | Cmd 07 moved to the detail screen (19/06/2019); prompt stale |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Formats / keys used | Access | Source availability |
|---|---|---|---|
| KSC504FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3, SCRN4 | display | Available (SCSRC) -- DSPF staged in this module folder |
| MENUCTL | key 1 | read | Available (CTLSRC) |
| MENUPRF | user ID | read | Available (staged _SUBPROGRAMS) |
| SCHUALL1 | user number + default flag | read | Available (staged _SUBPROGRAMS) |
| TBLSTR | school number | read | Available (staged _SUBPROGRAMS) |
| SGMCCTL1 | course short name | read | Available (staged _SUBPROGRAMS) |
| SGMCCUL1 | course unit short name | read | Available (staged _SUBPROGRAMS) |
| SCHUSR | user ID | read | Available (staged _SUBPROGRAMS) |
| SGMCLS | class number | read + update (via RSGMCLS) | Available (staged _SUBPROGRAMS) |
| KSCKLD | school (file key); RKSCKLD rename format | read + update | Available (staged 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule) |
| KSCKLDL1 | class number + status 'A' (via key list) | read | Available (staged _SUBPROGRAMS) |
| KSCKSDL1 | class number | read + update + delete (file KSCKSD) | Available (staged _SUBPROGRAMS; KSCKSD staged in 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule) |
| SZSTSF (status table) | value lookup via TBLF04 | read | Not found |
| SZDAYC (day table) | value lookup via TBLF04 | read | Not found |

### A.2 Programs

| Program | Purpose | Source availability |
|---|---|---|
| SGM526 | authorised school search | Not found (staged copy is a 3-line placeholder stub; real source in BIBASSRC/SCSRC) |
| SGM527 | cross-school authority check | Available (staged _SUBPROGRAMS) |
| SGM601 | class information popup | Available (staged _SUBPROGRAMS) |
| DAT507 | date format conversion | Available (CTLSRC) |
| DEV500 | record-lock warning, retry/unlock | Available (CTLSRC) |
| TBLF04 | value table lookup | Available (MMSRC) |
| DAT508 | current date with century | Available (staged _SUBPROGRAMS) |
| DAT506 | date year-range check | Available (staged _SUBPROGRAMS) |
| SGM525 | DDMMYYYY date format check | Available (staged _SUBPROGRAMS) |
| SWS561 | course short-name search | Available (SCSRC; staged in S709_School_Web_Course_Enquiry) |
| SGM695 | class master counts | Not found |
| KSC510 | add class to KIOSK course schedule | Not found |

### A.3 Display Files

| File | Source availability |
|---|---|
| KSC504FM | Available (SCSRC) -- staged in this module folder |

### A.4 Printer Files

None.

### A.5 Summary

- 14 database files (1 display file, 13 data files/table lookups), of which 12
  have staged/confirmed sources (KSC504FM, MENUCTL, MENUPRF, SCHUALL1, TBLSTR,
  SGMCCTL1, SGMCCUL1, SCHUSR, SGMCLS, KSCKLD, KSCKLDL1, KSCKSDL1); 2 are not
  found: SZSTSF, SZDAYC (value tables referenced by name only).
- 12 called programs, of which 9 are available (SGM527, SGM601, DAT507,
  DAT508, DAT506, SGM525, SWS561, DEV500, TBLF04); 3 are not found in usable
  form: SGM526 (staged copy is a placeholder stub only), SGM695, KSC510.
- No JDA member-management programs (MBRGET/ADDMBR/ZAPMBR) are called by this
  module (no batch-print CLP exists).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| KSC504.RPG | 01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\KSC504.RPG | 961 |
| KSC504FM.DSPF | 01_SOURCE_FILE\KSC504_KIOSK_Class_Maintenace\KSC504FM.DSPF | 249 |

(The full source listing is the staged file itself; this document does not
reproduce it inline.)

## Appendix C: Prompt Version History

| Version | Standard | Notes |
|---|---|---|
| 2.0 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) | Menu name used as document title; no RPG field names or indicator numbers in business-view prose; technical/appendix sections carry the field and indicator reference |

## Appendix D: Program Call Matrix

### D.1 KSC504.RPG

| Line | CALL / target | Parameters (as passed) | Purpose |
|---|---|---|---|
| 85-86 | DAT508 | SCDATE (DDMMYYYY) | system date with century |
| 89-93 | DAT507 | SCDATE, 'DMY', 'YMD', WSYSD (YYYYMMDD) | normalise system date |
| 111-115 | TBLF04 | 'SZSTSF', WSTS, TBLDSC, TBLYN | default status text |
| 142-144 | SGM526 | INUSR#, ZTRNUM | school search cycle |
| 155-157 | SWS561 | INUSR#, XGCSNM (8) | course search cycle |
| 191-194 | SGM527 | INUSR#, WTRNUM, OUTCDA | filter school authority |
| 236-239, 273-276 | DAT507 | WFRDT/WTODT, 'DMY'->'YMD', ZFRDT/ZTODT | filter date normalisation |
| 244-246, 281-283 | SGM525 | WFRDT / WTODT, ERRFDT | date format check |
| 254-257, 291-294 | DAT506 | WFRDT / WTODT, ERRFDT, ERROR | year-range check |
| 319-324 | TBLF04 | 'SZSTSF', WSTS, TBLDSC, TBLYN | status validation |
| 436-439 | SGM527 | INUSR#, KSCSTR, OUTCDA | per-record authority (all schools) |
| 458-474 | DAT507 | KSCSTD / KSCRVD / KSCDTE, 'YMD'->'DMY', VSC* | subfile date display |
| 519-530 | DAT507 | ZFRDT / ZTODT, 'YMD'->'DMY', WFRDT/WTODT | first-time date pre-fill |
| 585-591 | TBLF04 | 'SZSTSF', KSCSTS, TBLDSC, TBLYN | detail status text |
| 616-621 | TBLF04 | 'SZDAYC', KSCDAY, TBLDSC, TBLYN | detail day text |
| 631-688 | DAT507 (x7) | KSCSTD, KSCRVD, KSCBDF, KSCBDT, KSCDTE, KSCCDT, KSCUDT, 'YMD'->'DMY', JSC* | detail date display |
| 696-702 | SGM695 | JSCCLS, JCLMAX, JCLACT, JCLRES, JCLWTG | class size counts |
| 730-732 | SGM525 | JSCRVD, ERRFDT | remove date format check |
| 740-743 | DAT506 | JSCRVD, ERRFDT, ERROR | remove date year-range check |
| 750-754 | DAT507 | JSCRVD, 'DMY'->'YMD', WSCRVD | remove date normalisation |
| 834-839 | DEV500 | CMDKEY, 'KSC504' (10), 'SGMCLS' (10), CMD01, WRNMSG (60) | lock warning retry/unlock |
| 932-933 | KSC510 | JSCCLS (80) | add class to KIOSK schedule |