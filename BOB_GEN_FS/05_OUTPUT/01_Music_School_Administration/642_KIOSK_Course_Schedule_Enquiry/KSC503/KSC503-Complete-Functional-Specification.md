# KIOSK Course Schedule Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

## Diagram Files

No rendered images are produced in this markdown build. All diagrams are given
inline as fenced mermaid blocks (process flow, component dependency, ERD). The
diagram index in Section 22 lists the conventional image paths for later
rendering.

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

**KIOSK Course Schedule Enquiry** (menu S642, program KSC503) is a read-only,
three-level enquiry screen that lets school administration staff browse the KIOSK
course schedule. The first screen lists the KIOSK course schedule header records
(KSCKSH) for an optional school and course; the user drills into the class list
(KSCKSD) for a school+course (via Cmd 05 "View All Course Schedule" or by selecting
a course row), and then opens the full KIOSK schedule detail for a selected class
(via the KSCKSDL1 logical on class number). Access to schools is restricted
in-program: a user only ever sees schedule records for schools they are authorised
for (SGM527).

The program is larger than a simple list page: 528 lines of RPG, six subroutines
(NEWOPT, LDSFLE, NEWOP2, LDSFL2, DSPDTL, DSPREC), two result subfiles, three levels
of screen, and seven called helper programs (SGM526, SWS561, SGM527, SGM601, DAT508,
DAT507, TBLF04). It performs no updates of any kind.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| KSC503.RPG | 528 | Main and only program (RPG OPM, fixed format) |
| KSC503FM.DSPF | 312 | Display file: SCRN1 (course screen/SFLCTL), SCRN2 (course subfile), SCRN3 (course header/error), SCRN5 (class screen/SFLCTL), SCRN6 (class subfile), SCRN7 (class header/error), SCRN8 (schedule detail) |

Comment census (fixed-format rule: a line is a comment only when column 7 is '-' or
'*'): 0 lines with column 7 '-', 122 lines with column 7 '*'. Several ACTIVE lines
carry columns-1-5 change markers (not comments) marking the added selection-handling
logic -- see Section 23.4.

### 1.2 Scope

In scope: everything the staged source of KSC503 and KSC503FM does, plus the staged
definitions of the files it reads.
Out of scope: the internal screens and authority of the helper programs SGM526,
SWS561 and SGM601 (called as black boxes), and the maintenance modules that write
KSCKSH/KSCKSD (not part of this module's staged source).

## 2. Program Overview

### 2.1 Entry Point

Menu S642 "KIOSK Course Schedule Enquiry" starts program KSC503 directly. There is no
CLP wrapper and no SGM580/GETUSR gate. Entry access is by menu and IBM i object
authority; per-school access is enforced in-program by SGM527 -- see Sections 18 and
9 of the embedded Business Rules (BR-001, BR-010, BR-014).

### 2.2 KSC503 (RPG OPM, 528 lines)

Structure:

- **File specs:** KSC503FM (workstation, control format KINFDS, subfile formats
  KSFILE = SCRN2 and SCRN6 keyed RRN/RRY); MENUCTL (IF E DISK UC); MENUPRF,
  SGMCCTL1, TBLSTR, SCHUSR, SCHUALL1, KSCKSH, KSCKSD, KSCKSDL1, SGMCCUL1 (all
  IF E K DISK); a renamed record format RKSCKDKD1 of KSCKSD.
- **DSC / ERR message blocks:** two descriptive texts (DSC 01/02) and three error
  texts (ERR 01/02/03) defined at the end of the source.
- **INFDS data structure:** the subfile-location indicator (SFLLOC).
- **SDS data structure:** the screen system fields (program name, number of parms,
  terminal id, user id).
- **KLists:** KEYS1 (user number + "Y" flag), KSCSH (store + course), KSCSD
  (store + course for the detail key).
- **Main control section:** start-up (open/chain screen control, resolve user,
  pre-load the user's school, date calls, initial search), the course-screen
  display/validation loop (SCR01 ... END tags), and six subroutines:
  - **NEWOPT** (lines 224-233): clears the course subfile and loads it via LDSFLE.
  - **LDSFLE** (lines 238-297): reads KSCKSH forward to end of file, applies the
    store filter (stop), the per-record SGM527 authority filter, and the course
    filter (skip), and writes course subfile rows (SCRN2).
  - **NEWOP2** (lines 303-311): clears the class subfile and loads it via LDSFL2.
  - **LDSFL2** (lines 316-377): reads KSCKSD forward to end of file with the same
    store/authority/course filters and writes class subfile rows (SCRN6).
  - **DSPDTL** (lines 382-418): displays the class list (SCRN5/SCRN6); handles
    Cmd 01, the "I" selection (run DSPREC) and the "L" selection (call SGM601).
  - **DSPREC** (lines 423-520): resolves all lookups for the selected class and
    displays the schedule detail screen (SCRN8).

Written 15/01/2019 by Janice Tay (header comment lines 3-9); no subsequent amendment
notes in the header.

### 2.3 KSC503FM (DSPF, 312 lines)

Seven record formats on a 24x80 display file (`PRINT` capability declared but never
used by the program):

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | SFLCTL(SCRN2) | Course screen: header, date/time, school + name, course code + description, column headings; owns the course-subfile control indicators |
| SCRN2 | SFL (subfile, KEEP) | Course rows: selection box, school, course code, description, birth date from/to |
| SCRN3 | plain | Screen-control header line, "Cmd 01 = Return", "Cmd 02 = School", "Cmd 03 = Course", "Cmd 05 = View All Course Schedule", "Cmd 07 = Accept", red error line |
| SCRN5 | SFLCTL(SCRN6) | Class screen: header, date/time, school + name, course code + description, column headings; owns the class-subfile control indicators |
| SCRN6 | SFL (subfile, KEEP) | Class rows: selection box, school, class number, course unit, start date, day code, start/end times, fee w/o GST, GST, pay period, allocated/registered/available counts |
| SCRN7 | plain | Screen-control header line, "Cmd 01 = Return", "I - View KIOSK Schedule Details", "L - View Class Details", red error line |
| SCRN8 | plain | Schedule detail screen: school, course unit, day, times, class start date, class number, counts, the three fee groups (net + GST + total), birth dates, created/updated date-time-by |

Subfile control (both subfiles): SFLSIZ(0011), SFLPAG(0010), SFLRCDNBR (SFSTRT /
SFSTRY), SFLCLR on 50/60, SFLDSPCTL N50/N60, SFLDSP N50 51 / N60 61, KEEP, OVERLAY,
BLINK. Command functions: SCRN1 CF01/CF02/CF03/CF05(51)/CF07(51), CHANGE(02); SCRN5
CF01/CF07(61); SCRN8 CF01/CF07.

## 3. Functional Specification

### 3.1 Course Screen (SCRN1 + SCRN2 + SCRN3)

On entry the user sees:

- Row 1/2: system name (from the screen control file), the "KIOSK Course Schedule
  Enquiry" title, the system date (yellow, edited as DD MM YYYY) and time.
- Row 4: "School......:" with the school number entry field (blue/underlined; red
  reverse when the school is invalid) and the school name beside it (yellow); when the
  school is blank the name area shows "Blank for all authorised schools".
- Row 5: "Course Code :" with the 8-character course code entry field and the 40-
  character course description; when the course is blank the description area shows
  "Blank for all courses".
- Row 7/8: column headings "X Sch Code Description ... Date From - Date To" and
  "Birth - Birth".
- Rows 9-18: the course subfile (10 lines), each row: selection box, school number
  (red), course code (yellow), course description (pink), birth date from and to.
- Row 20: red error line (blank unless a validation failed).
- Rows 21-24: screen-control screen name line; "Cmd 01 = Return", "Cmd 02 = School",
  "Cmd 03 = Course", "Cmd 05 = View All Course Schedule" (enabled with the subfile),
  and "Cmd 07 = Accept" / "'X' = Select To view records" (enabled with the subfile).

### 3.2 School and Course Selection (Cmd 02 / Cmd 03)

- Cmd 02 (School) calls SGM526 to let the user select a school. A non-zero result is
  loaded into the school field and a re-search is triggered.
- Cmd 03 (Course) calls SWS561 to let the user select a course. The returned short
  name is validated against the course master; on a match the course number and
  description are echoed and a re-search is triggered; on no match the course fields
  are cleared.

### 3.3 Course-List Validation

Per user response (other than Cmd 01/Cmd 02/Cmd 03):

1. The entered school, if not blank, must exist in the school master (else error 01)
   and must be one the user is authorised for via SGM527 (else error 03).
2. The entered course, if not blank, must exist in the course master (else error 02).
3. If the course changed since the last display (change indicator 02), the course
   subfile is rebuilt (NEWOPT) and the screen is redisplayed.
4. Cmd 05 (View All Course Schedule) opens the class list for the entered
   school+course.
5. If a course row is selected ("X"), the class list opens for that course.

### 3.4 Class List (SCRN5 + SCRN6 + SCRN7)

The class list shows the KSCKSD rows for the selected school+course (the same store
and course filters as the course list, plus the per-record authority filter). Each row
carries a selection box. For each selected row:

- "I" (View KIOSK Schedule Details): clears the selection and runs DSPREC to show the
  full schedule detail (SCRN8).
- "L" (View Class Details): clears the selection and calls SGM601 with the class
  number.

Cmd 01 returns to the course screen.

### 3.5 Schedule Detail (SCRN8)

For the selected class, the detail screen resolves and shows (via KSCKSDL1 on class
number): school number and name (TBLSTR), course unit and its description (SGMCCUL1),
day code and day-of-week text (TBLF04 on table "SZDAYC"), class start date, start/end
times, payment period, course type, and the counts (allocated/registered/reserved/
available). It shows the three fee groups each as net + GST + total (course fee,
registration fee, deposit), the birth date from/to, and the created and updated date,
time and "by" user (name resolved via SCHUSR). A failed lookup leaves the field blank.
Cmd 01 returns to the class list.

## 4. Logical Application Structure

```
KSC503 (RPG, single program)
|-- start-up
|   |-- OPEN/CHAIN MENUCTL           screen header
|   |-- resolve USERID (SDS)
|   |-- CHAIN MENUPRF                user number for authority (MENUSR, or zero when absent)
|   |-- CHAIN SCHUALL1 / TBLSTR      pre-load user's own school + name
|   |-- CALL DAT508 / DAT507         system date with century
|   `-- EXSR NEWOPT                  initial course-list search
|-- course screen (SCR01 ... END tags)
|   |-- WRITE SCRN3 / EXFMT SCRN1
|   |-- Cmd 01 -> END
|   |-- Cmd 02 -> SGM526 (school select)
|   |-- Cmd 03 -> SWS561 (course select + validate)
|   |-- validate school exists (TBLSTR) + authorised (SGM527)
|   |-- validate course exists (SGMCCTL1)
|   |-- Cmd 05 -> EXSR NEWOP2 + EXSR DSPDTL (class list)
|   |-- change 02 -> EXSR NEWOPT (rebuild course list)
|   `-- selected course row (X) -> NEWOP2 + DSPDTL
|-- NEWOPT
|   |-- clear course subfile (50/51)
|   `-- EXSR LDSFLE
|-- LDSFLE
|   |-- SETLL KSCKSH (store+course); READ to EOF (55)
|   |-- store stop / per-record SGM527 / course skip
|   `-- WRITE SCRN2 (course subfile row)
|-- NEWOP2
|   |-- clear class subfile (60/61)
|   `-- EXSR LDSFL2
|-- LDSFL2
|   |-- SETLL KSCKSD (store+course); READ to EOF (65)
|   |-- store stop / per-record SGM527 / course skip
|   `-- WRITE SCRN6 (class subfile row)
|-- DSPDTL (class list)
|   |-- EXFMT SCRN5
|   |-- Cmd 01 -> back to course screen
|   |-- "I" -> EXSR DSPREC
|   `-- "L" -> CALL SGM601
`-- DSPREC (schedule detail)
    |-- CHAIN KSCKSDL1 (class no)
    |-- lookups: TBLSTR, SGMCCUL1, TBLF04(SZDAYC), SCHUSR
    |-- fee totals (net + GST)
    `-- EXFMT SCRN8
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The program opens the screen control file and chains its key record for the header
   (a failure leads to a blank header but the module continues).
2. It resolves the signed-in user from the screen system fields and chains the menu
   user preference to decide the user number used for authority (the preference
   record's user number, or zero if no record exists).
3. It pre-loads the user's own school and name if one is associated; otherwise the
   school is blank (all authorised schools).
4. It obtains the system date with century and converts it for display.
5. It runs the initial course-list search: the course subfile is cleared, KSCKSH is
   positioned at the store+course, and records are read forward to end of file,
   applying the store filter (stop on a differing set store), the per-record SGM527
   authority filter (when the store is blank), and the course filter (skip on a
   differing set course), up to the subfile capacity of 11 rows.
6. The course screen is displayed.
7. On each user response on the course screen:
   - Cmd 01: the program ends.
   - Cmd 02: SGM526; a selected school is loaded and a re-search marked.
   - Cmd 03: SWS561; the returned course is validated and, if valid, loaded with a
     re-search marked.
   - Validation: entered school must exist and be authorised (else error 01/03);
     entered course must exist (else error 02); a blank school/course is accepted.
   - Cmd 05: the class list opens for the entered store+course.
   - If the course changed, the course list is rebuilt and redisplayed.
   - If a course row is selected ("X"), the class list opens for that course.
8. On the class-list screen the class subfile is loaded (same filters). On each
   response: Cmd 01 returns to the course screen; "I" shows the schedule detail; "L"
   calls SGM601.
9. On the schedule-detail screen Cmd 01 returns to the class list.

### 5.2 Process Flow Diagram

```mermaid
flowchart TD
    A[Program start] --> B[Open screen control file and chain key record]
    B --> C[Resolve signed-in user; chain menu user preference for authority user]
    C --> D[Pre-load user's own school and name, or leave school blank]
    D --> E[Get system date with century and convert for display]
    E --> F[Run course-list search: SETLL KSCKSH on store+course, read forward, apply store/authority/course filters, load course subfile]
    F --> G[Display course screen: header, date/time, school+name, course+description, course subfile, error line]
    G --> H{User response}
    H -->|Cmd 01 Return| Z[End program]
    H -->|Cmd 02 School| I[SGM526: select school]
    I --> G
    H -->|Cmd 03 Course| J[SWS561: select course and validate against course master]
    J --> G
    H -->|Enter| K{Entered school valid}
    K -->|no| K1[Error 01: Please enter valid school number. Redisplay]
    K1 --> G
    K -->|yes| L{Authorised for school via SGM527}
    L -->|no| L1[Error 03: You are not authorised to access this school. Redisplay]
    L1 --> G
    L -->|yes| M{Entered course valid}
    M -->|no| M1[Error 02: Please enter valid course code. Redisplay]
    M1 --> G
    M -->|yes/blank| N{Cmd 05 View All Course Schedule}
    N -->|yes| O[Open class list: NEWOP2 loads KSCKSD for store+course, then DSPDTL]
    N -->|no| P{Course changed since last display}
    P -->|yes| F
    P -->|no| Q{Course row selected X}
    Q -->|yes| O
    Q -->|no| G
    O --> R[Display class list: SCRN5 + class subfile]
    R --> S{User response on class list}
    S -->|Cmd 01 Return| G
    S -->|I on a class| T[DSPREC: resolve lookups and show schedule detail SCRN8]
    T --> G2[Cmd 01 on detail returns to class list]
    G2 --> R
    S -->|L on a class| U[CALL SGM601 class details with class number]
    U --> R
```

## 6. Decision Logic

| # | Decision (source line) | True branch | False branch |
|---|---|---|---|
| D1 | CHAIN MENUCTL fails, indicator 99 (line 58) | Close file and continue (blank header) | Continue with header text |
| D2 | CHAIN MENUPRF fails, indicator 97 (line 61) | Zero the authority user number (line 63) | Load MENUSR from the preference record (line 62) |
| D3 | CHAIN SCHUALL1 found, N96 (line 65-66) | Load associated store into the school field | School left blank (all authorised schools) |
| D4 | Cmd 02 (KB) and SGM526 returns non-zero school (lines 107-113) | Load school, mark re-search | No change |
| D5 | Cmd 03 (KC), SWS561 result not blank (lines 120-136) | Validate course; on match load number/description and mark re-search; on no match clear course fields | Blank result: no change |
| D6 | Entered school not zero (line 149) | Validate school exists (TBLSTR) then authorised (SGM527) | Show "all authorised schools" text |
| D7 | CHAIN TBLSTR for entered school fails, 99 (line 154) | Error 01, redisplay | Load store name |
| D8 | SGM527 for entered school returns not "Y" (line 168) | Error 03, redisplay | Continue |
| D9 | Entered course not blank (line 178) | Validate course exists (SGMCCTL1) | Show "all courses" text |
| D10 | CHAIN SGMCCTL1 for entered course fails, 96 (line 181) | Error 02, redisplay | Load course number/description |
| D11 | Change indicator 02 (line 191) | Rebuild course list (NEWOPT) and redisplay | Continue to selection handling |
| D12 | Course subfile empty, N51 (line 197) | Redisplay (no detail records) | Proceed to selection handling |
| D13 | Course row SEL = "X" (line 205) | Clear selection, open class list (NEWOP2 + DSPDTL) | Skip row |
| D14 | LDSFLE: set store differs from record store (lines 248-250) | Stop reading (GOTO ENDCSH) | Continue |
| D15 | LDSFLE: store blank and SGM527 for record store not "Y" (lines 254-262) | Skip record | Keep record |
| D16 | LDSFLE: set course differs from record course (lines 265-268) | Skip record | Keep record |
| D17 | LDSFL2: same store/authority/course tests as D14-D16 (lines 326-346) | stop / skip | keep |
| D18 | Class row SEL6 = "I" (line 401) | Clear selection, run DSPREC | Skip |
| D19 | Class row SEL6 = "L" (line 406) | Clear selection, call SGM601 | Skip |
| D20 | DSPREC CHAIN KSCKSDL1 fails, 91 (line 426) | Leave detail fields blank; still show screen | Populate detail fields |
| D21 | DSPREC day-of-week TBLF04 returns "Y" (line 448) | Load day-of-week text | Leave day text blank |

## 7. State Transitions

Indicators and their set/reset points:

| Indicator | Meaning | Set | Reset |
|---|---|---|---|
| 01 | Cmd 01 (Return) | Display file (CF01) | -- |
| 02 | A field changed on the course screen (CHANGE) | Display file (CHANGE(02)) | Cleared at the start of the round (MOVEA '0000' *IN,20, line 94) |
| 20 | Error highlight on the course code (reverse/protected) | SETON when course invalid (line 186) | Cleared at the start of the round (line 94) |
| 21 | Error highlight on the school (reverse/protected) | SETON when school invalid (line 159) or not authorised (line 170) | Cleared by the round initialisation |
| 50 | Course subfile clear / suppress display | SETON during NEWOPT (line 228) | SETOF during NEWOPT (line 230) |
| 51 | Course subfile contains data | SETON per loaded course row (line 287) | SETOF during NEWOPT (line 230) |
| 55 | End of file on KSCKSH | Set by READ KSCKSH 55 (lines 245, 290) | Cleared at the start of LDSFLE |
| 60 | Class subfile clear / suppress display | SETON during NEWOP2 (line 307) | SETOF during NEWOP2 (line 309) |
| 61 | Class subfile contains data | SETON per loaded class row (line 368) | SETOF during NEWOP2 (line 309) |
| 65 | End of file on KSCKSD | Set by READ KSCKSD 65 (lines 323, 371) | Cleared at the start of LDSFL2 |
| 91 | CHAIN failure, KSCKSDL1 (per class) | CHAIN KSCKSDL1 (line 426) | -- |
| 92 | CHAIN failure, TBLSTR (school name on detail) | CHAIN TBLSTR (line 429) | -- |
| 93 | CHAIN failure, SGMCCUL1 (unit description on detail) | CHAIN SGMCCUL1 (line 433) | -- |
| 96 | CHAIN failure, SGMCCTL1 / TBLSTR / SCHUALL1 | CHAIN statements (lines 65, 69, 125, 181) | -- |
| 97 | CHAIN failure, MENUPRF | CHAIN MENUPRF (line 61) | -- |
| 99 | CHAIN failure, MENUCTL / TBLSTR (school validation) / SCHUSR | CHAIN statements (lines 58, 154, 500, 512) | -- |
| LR | Clear-to-return | SETON at END tag (line 217) | -- |
| SFLLOC | Subfile location (0 empty / 1 data) | Maintained by the display file (INFDS) | -- |

Course-subfile display state: with 50 on the subfile is cleared and not displayed
(SFLCLR 50, SFLDSPCTL N50); with 50 off and 51 on the subfile is displayed
(SFLDSP N50 51). The class subfile behaves the same with indicators 60/61.

## 8. Business Rules

The following is the full Business Rules Wiki (identical to
`KSC503-Business-Rules-Wiki.md`).

---
# KIOSK Course Schedule Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

This wiki lists the business rules that can be traced to the staged source of module
S642 "KIOSK Course Schedule Enquiry" (program KSC503, display file KSC503FM). The
module is a read-only, three-level enquiry: the user lists the KIOSK course schedule
by an optional school and course, drills into the classes for a selected course, and
then opens the full KIOSK schedule detail for a selected class. Access to schools is
restricted in-program: a user only ever sees schedule records for schools they are
authorised for.

Every rule carries a one-line source evidence reference. Where the staged source
cannot prove a behaviour, the text says "Unable to determine from source code."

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

## 1. System Overview

The KIOSK course schedule is the set of courses and classes exposed to the KIOSK
booking front end. It is held in two related files: a course schedule header file
(KSCKSH, "Kiosk Class Schedule Header") that lists, per school and course, the course
description and a birth-date window; and a course schedule detail file (KSCKSD,
"Kiosk Class Schedule Details") that lists, per school, course and day/time slot, the
class number, fee amounts, GST, counts and creation/update audit. This module
(S642 / KSC503) is a read-only browser over those files.

On start-up the program:

- opens the screen control file and chains the key record for the screen header,
- resolves the signed-in user (from the screen system fields) and chains the menu
  user preference to determine the user number used for authority lookups (the
  preference record's user number; zero when the record is absent),
- pre-loads the user's own school (and its name) if the user is associated with a
  school; otherwise the school is left blank, which means "all authorised schools",
- obtains the system date with century, converts it for display, and
- runs the initial course-schedule search automatically (the course subfile is loaded
  from the header file).

The user can then:

- press Cmd 02 (School) to pick a school, or Cmd 03 (Course) to pick a course;
  each of these calls an external selection helper and, if the result is valid,
  reloads the course list,
- press Cmd 05 (View All Course Schedule) to open the class list for the entered
  school and course, or select an individual course row (mark it "X") to open the
  class list for that specific course,
- on the class list, mark a class row "I" to view the full KIOSK schedule detail, or
  "L" to open the class-details helper,
- press Cmd 01 (Return) at any level to go back (or, from the first screen, to leave
  the module).

The program is enquiry only. It opens every database file read-only and performs no
create, update, or delete operation anywhere in the staged source.

## 2. How to Access This Module

- Menu S642 "KIOSK Course Schedule Enquiry" calls program KSC503 directly.
- There is no CLP wrapper and no SGM580/GETUSR program-level gate. Entry access is
  enforced by the calling menu and IBM i object authority on KSC503 and the files it
  opens.
- In addition, per-school access is enforced inside the program by the SGM527
  authority check (BR-009, BR-011, BR-014). This is the module's only access gate
  beyond menu/object authority.

## 3. User Stories

Full user stories are in `KSC503-User-Stories.md`. Summary:

| Story | One-line summary |
|---|---|
| US-001 | Open the module from the menu with menu/object authority; per-school access is gated by SGM527 |
| US-002 | See the course schedule list (own school pre-loaded, or all authorised schools) on start-up |
| US-003 | Pick a school (Cmd 02) and/or a course (Cmd 03) to refilter the list |
| US-004 | View all classes for the school+course, or drill into one selected course |
| US-005 | View the full KIOSK schedule detail for a class (I), or open class details (L) |
| US-006 | Move back and leave the module with Cmd 01 (Return) |

## 4. Business Rules

### BR-001: Entry Access Is by Menu and Object Authority; Per-School Access by SGM527

The staged source contains no CLP wrapper and no SGM580/GETUSR call, so entry to the
module is controlled by the calling menu and IBM i object authority. Within the
module, access to each school's schedule is enforced by the SGM527 authority check
(whole-screen for an entered school, BR-009, and per-record when listing "all
authorised schools", BR-014).

*Evidence: F specs lines 13-26 (no authority program file); CALL 'SGM527' lines
164-172, 256-262, 334-340.*

### BR-002: Screen Header Comes From The Screen Control File

On start-up the program opens the screen control file (MENUCTL) and chains the key
record; the control text is shown in the screen header. If the chain fails (indicator
99) the program simply closes the file and continues -- the header area is then
blank, but the module remains usable.

*Evidence: OPEN MENUCTL (line 57), CHAIN MENUCTL 99 (line 58), CLOSE MENUCTL
(line 59); no exit path on 99.*

### BR-003: The User's Identity Resolves From The Screen System Fields

The program reads the user identifier and terminal identifier from the screen system
data structure (SDS) and uses the user identifier for the menu-user-preference
lookup and for every SGM527 authority call.

*Evidence: SDS data structure lines 34-39 (USERID, TERMID); CHAIN MENUPRF by USERID
(line 61); PARM INUSR# on every SGM527 call (lines 165, 257, 335).*

### BR-004: The Menu User Preference Determines The User Number For Authority

The program chains the menu user preference file by the signed-in user. If a
preference record exists, its user number (MENUSR) is loaded and used for all
SGM527 authority lookups; if no record exists, the user number is set to zero,
and SGM527 skips its check and returns blank, so no school is authorised.

*Evidence: CHAIN MENUPRF 97 (line 61); N97 Z-ADD MENUSR INUSR# 50 (line 62);
97 Z-ADD 0 INUSR# (line 63).*

### BR-005: The User's Own School Is Pre-Loaded If One Is Associated

At start-up the program chains the school-user (all) file by the user number with a
"Y" flag. If a record is found, the associated school number is loaded into the
school field and its name is resolved from the school master; otherwise the school
field is left blank (meaning "all authorised schools") and the school name is
blanked.

*Evidence: MOVEL 'Y' WCHDFS (line 44); CHAIN SCHUALL1 96 (line 65); N96 Z-ADD
STRNUM WTRNUM (line 66); CHAIN TBLSTR 96 (line 69); N96 MOVEL STRNAM WTRNAM
(line 70).*

### BR-006: The Screen Shows The System Date And Time With Century

The screen header shows the current date and time. The date is obtained by calling
DAT508 (system date with century) and then converted from day/month/year to
year/month/day for the work field and re-presented for display by DAT507.

*Evidence: CALL 'DAT508' PARM SCDATE (lines 73-74); CALL 'DAT507' SCDATE->SYSDAT
(lines 77-81); SCDATE displayed at row 1 of each screen (DSPF).*

### BR-007: Cmd 02 (School) Selects A School Via An External Helper

Cmd 02 calls the school-selection helper SGM526 with the user number and a zero
school input. If the helper returns a non-zero school number, that value is loaded
into the school field and the change indicator is set so the course list is rebuilt.
If the helper returns zero (no selection), nothing changes.

*Evidence: KB DO (line 105); CALL 'SGM526' PARM INUSR#, PARM 0 ZTRNUM (lines
107-109); ZTRNUM IFNE *ZEROS -- Z-ADD ZTRNUM WTRNUM, SETON 02 (lines 110-113).*

### BR-008: Cmd 03 (Course) Selects And Validates A Course Via An External Helper

Cmd 03 calls the course-selection helper SWS561, passing the current course short
name and receiving a result. If the result is blank the search is abandoned (no
change). Otherwise the returned short name is validated against the course master:
on a match, the course number, short name and description are loaded and the change
indicator is set so the course list is rebuilt; on no match, the course fields are
cleared (course number zero, short name and description blank).

*Evidence: KC DO (line 118); CALL 'SWS561' PARM INUSR#, PARM WGCSNM XGCSNM (lines
120-122); CHAIN SGMCCTL1 96 (line 125); N96 loads WGCNUM/WGCSNM/WGCDSC + SETON 02
(lines 126-131); 96 clears the fields (lines 132-136).*

### BR-009: An Entered School Must Exist In The School Master

If a specific school number is entered, it must exist in the school master (TBLSTR).
If it does not, the error "Please enter valid school number." (ERR 01) is shown, the
school name is blanked, and the screen is redisplayed without a new search.

*Evidence: WTRNUM IFEQ *ZEROS / ELSE CHAIN TBLSTR 99 (lines 149, 154); 99 --
MOVEL ERR,1 ERROR, SETON 21, GOTO SCR01 (lines 156-161).*

### BR-010: An Entered School Must Be One The User Is Authorised For

After an entered school is confirmed to exist, the program calls SGM527 with the
user number and that school. If the user is not authorised for the school, the error
"You are not authorised to access this school." (ERR 03) is shown and the screen is
redisplayed without a new search.

*Evidence: CALL 'SGM527' PARM INUSR#, PARM WTRNUM, PARM OUTCDA (lines 164-167);
OUTCDA IFNE 'Y' -- MOVEL ERR,3 ERROR, SETON 21, GOTO SCR01 (lines 168-171).*

### BR-011: An Entered Course Must Exist In The Course Master (Or Be Blank)

If a specific course short name is entered, it must exist in the course master
(SGMCCTL1). If it does not, the error "Please enter valid course code." (ERR 02) is
shown and the screen is redisplayed. A blank course is valid and means "all
courses"; the course-description area then shows the text "Blank for all courses"
(DSC 02).

*Evidence: WGCSNM IFEQ *BLANK -- MOVEL DSC,2 WGCDSC (line 179); ELSE CHAIN SGMCCTL1
96 (line 181); 96 -- MOVEL ERR,2 ERROR, SETON 20, GOTO SCR01 (lines 184-188).*

### BR-012: A Blank School Means "All Authorised Schools"

When the school field is blank (zero), the program does not validate a specific
school and instead shows the text "Blank for all authorised schools" (DSC 01) in the
school-name area. The resulting list is then restricted to schools the user is
authorised for (per-record SGM527 filtering, BR-014).

*Evidence: WTRNUM IFEQ *ZEROS -- MOVEL DSC,1 WTRNAM (lines 149-151); per-record
SGM527 in LDSFLE (lines 254-262).*

### BR-013: The Course Subfile Lists Matching Course Schedule Header Records

The course subfile is loaded by positioning the course schedule header file (KSCKSH)
at the entered school and course (SETLL on the store+course key) and reading forward
to end of file. A record is included only if it matches the school filter (a set
school must equal the record's school; a blank school includes every school) and the
course filter (a set course must equal the record's course; a blank course includes
every course). Each displayed row shows the school number, course code, course
description, and the birth date from/to.

*Evidence: KSCSH SETLL KSCKSH (line 243); READ KSCKSH 55 loop (lines 245, 290);
store stop WTRNUM IFNE 0 ANDNE KSHTRN -- GOTO ENDCSH (lines 248-250); course skip
WGCSNM IFNE *BLANK ANDNE KSHCSN -- GOTO NXTCSH (lines 265-268); row copy to
YKHTRN/YKHCSN/YKHCDS (lines 271-273); WRITE SCRN2 (line 289).*

### BR-014: Per-Record School Authority Filtering For "All Schools"

When the school filter is blank (all schools), each header record's school is checked
against the user's authority with SGM527; any record for a school the user is not
authorised for is skipped, so the list only ever contains the user's authorised
schools. When a specific school is selected, this per-record check is skipped because
the whole-screen authority check (BR-010) has already passed.

*Evidence: WTRNUM IFEQ 0 -- CALL 'SGM527' PARM KSHTRN, PARM OUTCDA (lines 254-259);
OUTCDA IFNE 'Y' -- GOTO NXTCSH (lines 260-262).*

### BR-015: Cmd 05 (View All Course Schedule) Opens The Class List

Cmd 05 loads the school and course into the detail key, then rebuilds the class
subfile and displays the class-list screen. It is available only when the course
subfile has data (the screen enables Cmd 05 only on the subfile-present indicator).

*Evidence: KE DO (line 141); Z-ADD WTRNUM YKHTRN, MOVEL WGCSNM YKHCSN (lines
142-143); EXSR NEWOP2, EXSR DSPDTL (lines 144-145); CF05 on indicator 51 in DSPF.*

### BR-016: Selecting A Course Row Opens The Class List For That Course

After the course list is built, the program checks whether any course row is marked
for selection. For each selected row it reads that subfile record back (restoring the
row's school and course), clears the selection, and opens the class list for that
specific school and course. This is the drill-down path from a single course to its
classes.

*Evidence: N51 GOTO SCR01 when subfile empty (line 197); loop CHAIN SCRN2 by RRN
(lines 202-203); SEL IFEQ 'X' -- MOVE *BLANK SEL, UPDAT SCRN2, EXSR NEWOP2, EXSR
DSPDTL (lines 205-210). These lines carry columns-1-5 change markers (see
Section 11 of the FS) and are live code.*

### BR-017: The Class Subfile Lists Matching Schedule Detail Records

The class subfile is loaded by positioning the course schedule detail file (KSCKSD)
at the selected school and course (SETLL on the store+course key) and reading forward
to end of file, applying the same school filter (stop on a differing set school), a
per-record SGM527 authority check when the school is blank, and the course filter
(skip on a differing set course). Each displayed row shows the school, class number,
course unit, start date, day code, start/end times, fee w/o GST, GST, payment period,
and allocated/registered/available counts.

*Evidence: KSCSD SETLL KSCKSD (line 321); READ KSCKSD 65 loop (lines 323, 371);
store stop (lines 326-328); per-record SGM527 (lines 332-340); course skip (lines
343-346); row copy to XSD* fields (lines 349-366); WRITE SCRN6 (line 370).*

### BR-018: On The Class List, "I" Opens The KIOSK Schedule Detail And "L" Opens Class Details

For each selected class row, the code in the selection box decides the action: "I"
(View KIOSK Schedule Details) clears the selection and runs the schedule-detail
subroutine (DSPREC), which displays the full detail screen; "L" (View Class Details)
clears the selection and calls the class-details helper SGM601 with the class number.
These two selection branches carry columns-1-5 change markers (see Section 11 of the
FS) and are live code.

*Evidence: DSPDTL loop CHAIN SCRN6 by RRN (lines 398); SEL6 IFEQ 'I' -- EXSR DSPREC
(lines 401-405); SEL6 IFEQ 'L' -- CALL 'SGM601' PARM XSDCLS OUTNMB (lines 406-411).*

### BR-019: The Schedule Detail Screen Resolves All Lookups For The Selected Class

For the selected class, the detail screen (via the KSCKSDL1 logical file, keyed on
class number) resolves and displays: the school number and its name (TBLSTR), the
course unit and its description (SGMCCUL1), the day code and its day-of-week text
(TBLF04 lookup on table "SZDAYC"), the start date, start and end times, payment
period, course type, and the counts (allocated/registered/reserved/available). The
creation and update date, time and "by" user (resolved to a user name via SCHUSR) are
also shown. If any lookup fails, the corresponding field is left blank but the screen
is still shown.

*Evidence: XSDCLS CHAIN KSCKSDL1 91 (line 426); CHAIN TBLSTR 92 (lines 429-431);
CHAIN SGMCCUL1 93 (lines 433-435); MOVEL 'SZDAYC' TBLNAM + CALL 'TBLF04' (lines
441-447); TBLYN IFEQ 'Y' MOVEL TBLDSC JSDDCT (lines 448-450); CHAIN SCHUSR for
created/updated by name (lines 500-501, 512-513); EXFMT SCRN8 (line 516).*

### BR-020: Fee Totals Are Computed As Net Plus GST

The detail screen shows three fee groups, each as a net amount, a GST amount, and a
computed total: course fee (total = course fee w/o GST + course fee GST), registration
fee (total = reg fee w/o GST + reg fee GST), and deposit (total = deposit w/o GST +
deposit GST).

*Evidence: Z-ADD KSDCSA CTOTAM / ADD KSDCGS CTOTAM (lines 468-469); Z-ADD KSDRGA
RTOTAM / ADD KSDRGS RTOTAM (lines 472-473); Z-ADD KSDDPA DTOTAM / ADD KSDDGS DTOTAM
(lines 476-477).*

### BR-021: Stored Dates Are Converted To Day/Month/Year For Display

All date fields stored as year-month-day are converted to day/month/year for display
using DAT507 (e.g. the birth date from/to, the class start date, the schedule detail
start date, and the creation/update dates).

*Evidence: repeated CALL 'DAT507' with INFORM 'YMD', OTFORM 'DMY' (e.g. lines 275-279,
281-285, 353-357, 455-459, 479-489, 492-496, 504-508).*

### BR-022: The Module Is Read-Only

Every database file is declared read-only (IF E DISK). The program performs no
create, update, or delete on any database file. The only UPDATE statements act on the
in-memory subfile records (SCRN2, SCRN6) to clear a selection flag; these do not touch
any physical file.

*Evidence: F specs lines 13-26 (all IF E); UPDAT SCRN2 (line 207), UPDAT SCRN6
(lines 403, 408); no UPDATE/DELETE/CREATE/REPLACE on disk files.*

### BR-023: Cmd 01 (Return) Goes Back A Level Or Ends The Program

On the first screen Cmd 01 ends the program. On the class-list screen Cmd 01 returns
to the course screen; on the schedule-detail screen Cmd 01 returns to the class list.

*Evidence: main KA GOTO END (line 100); DSPDTL KA GOTO ENDSC2 (line 394) then
GOTO SCR02 (line 415) / ENDSR (line 418); DSPREC KA GOTO ENDDSP (line 519) then
ENDSR (line 520).*

### BR-024: The Subfiles Are Capped At 11 Rows With No Page-Down

Both result subfiles (the course subfile and the class subfile) are defined with size
11 and page 10. The program handles no page-down command for either, so a result set
with more than 10 rows cannot be fully viewed by paging; the user must narrow the
search (by school or course) to see more rows.

*Evidence: SFLSIZ(0011) SFLPAG(0010) for both SCRN1 and SCRN5 (DSPF lines 25-26,
124-125); no ROLLUP/paging command logic in the RPG.*

## 5. Process Flow

1. Open and chain the screen control file for the header (BR-002).
2. Resolve the signed-in user from the screen system fields (BR-003) and chain the
   menu user preference to determine the user number used for authority (BR-004).
3. Pre-load the user's own school and name if one is associated; otherwise leave the
   school blank (all authorised schools) (BR-005).
4. Get the system date with century and convert it for display (BR-006).
5. Run the initial course-schedule search: position the header file at the school and
   course, read forward to end of file, apply the school/course filters and the
   per-record authority filter, and load the course subfile (BR-013, BR-014).
6. Display the course screen (header, date/time, school + name, course code +
   description, the course subfile, and the error line).
7. Wait for the user on the course screen:
   - Cmd 01 -> end (BR-023).
   - Cmd 02 (School) -> SGM526; on a selection, load the school and mark for re-search
     (BR-007).
   - Cmd 03 (Course) -> SWS561; validate the returned course; on a match load course
     number/description and mark for re-search (BR-008).
   - Validate: entered school must exist (BR-009) and be authorised (BR-010); entered
     course must exist or be blank (BR-011); a blank school shows "all authorised
     schools" (BR-012).
   - Cmd 05 (View All Course Schedule) -> open the class list for the entered
     school+course (BR-015).
   - If the course was changed, rebuild the course subfile (BR-013) and redisplay.
   - If a course row is selected (X), open the class list for that course (BR-016).
   - Loop to step 7.
8. On the class-list screen: load the class subfile (BR-017). Wait for the user:
   - Cmd 01 -> return to the course screen (BR-023).
   - "I" on a class row -> show the full schedule detail (BR-018, BR-019, BR-020).
   - "L" on a class row -> call SGM601 for class details (BR-018).
   - Loop on the class list.

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School | Blank is accepted (means all authorised schools); if entered it must exist in the school master | "Please enter valid school number." (01) |
| V2 | School (authority) | An entered school must be one the user is authorised for (SGM527) | "You are not authorised to access this school." (03) |
| V3 | Course | Blank is accepted (means all courses); if entered it must exist in the course master | "Please enter valid course code." (02) |

The school-exists and course-exists validations run on every user response other than
Cmd 01/Cmd 02/Cmd 03 selection actions. A failed validation redisplay the screen with
the error line set; no search runs in that round. The per-record authority filter
(BR-014) is applied silently during the list load, not as an on-screen error.

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| KIOSK Course Schedule Header | KSCKSH | Read: source of the course list (SETLL on store+course, forward read to end of file) |
| KIOSK Course Schedule Detail | KSCKSD | Read: source of the class list (SETLL on store+course, forward read to end of file) |
| KIOSK Course Schedule Detail (by class) | KSCKSDL1 (logical on KSCKSD) | Read: full schedule detail for the selected class (CHAIN on class number) |
| Course Master | SGMCCT | Read (via SGMCCTL1): course description for the entered/selected course |
| Course Master by Short Name | SGMCCTL1 (logical on SGMCCT) | Read: unique key on course short name for validation and description |
| Course Unit Master (by unit) | SGMCCU (via SGMCCUL1) | Read: course-unit description on the detail screen |
| School / Store Master | TBLSTR | Read: school name for the entered school and for each listed/selected record |
| School User (all) | SCHUALL1 | Read: the user's associated school (pre-load) |
| User / Teacher | SCHUSR | Read: created-by and updated-by user names on the detail screen |
| Menu User Preference | MENUPRF | Read: user number used for authority (zero when the record is absent) |
| Screen Control | MENUCTL | Read: chain key record for the screen header |
| Current Date | (via DAT508) | Read (indirect): system date with century |

Detailed field-level definitions are in `KSC503-ERD.md`.

## 8. External Interfaces

| Interface | Type | Direction | Purpose |
|---|---|---|---|
| SGM526 | CALLED program | In/Out | School-selection helper (Cmd 02); returns the selected school number |
| SWS561 | CALLED program | In/Out | Course-selection helper (Cmd 03); returns the selected course short name |
| SGM527 | CALLED program | In/Out | Per-school authority check; returns Y (authorised) / N (not authorised) |
| SGM601 | CALLED program | Out | Class-details helper (selection "L"); opened with the selected class number |
| DAT508 | CALLED program | Out | Returns the 8-digit system date with century |
| DAT507 | CALLED program | Out | Converts stored dates between year-month-day and day-month/year for display |
| TBLF04 | CALLED program | Out | Table lookup; resolves the day code to day-of-week text (table "SZDAYC") |
| KIOSK booking front end | Data consumer | Out (indirect) | Consumes the KIOSK schedule data that this module displays; KSC503 itself only reads it |

No other external systems, interfaces, or output media are used by the staged source.
The display file is defined with the PRINT keyword, but the program performs no printer
writes.

## 9. Security and Authorization

- Entry access is by menu authority (who may open menu S642) and IBM i object
  authority on program KSC503 and the files it opens (BR-001). There is no CLP, no
  SGM580 and no GETUSR.
- Per-school access is enforced in-program by SGM527 (BR-009, BR-010, BR-012, BR-014).
  An entered school must be one the user is authorised for; when listing all schools,
  only authorised schools' records are shown.
- The user number used for authority is the MENUSR field of the menu user
  preference record; when no record exists it is zero, and SGM527 then returns
  blank so no school is authorised (BR-004).
- No other user-specific filtering of the data is performed.

## 10. Error Messages

Messages are defined in the program's DSC (descriptive) and ERR (error) blocks:

| ID | Block | Text | Raised when |
|---|---|---|---|
| 01 | DSC | Blank for all authorised schools. | School field is blank (informational echo, not an error) |
| 02 | DSC | Blank for all courses. | Course field is blank (informational echo, not an error) |
| 01 | ERR | Please enter valid school number. | Entered school does not exist in the school master |
| 02 | ERR | Please enter valid course code. | Entered course does not exist in the course master |
| 03 | ERR | You are not authorised to access this school. | SGM527 reports the user is not authorised for the entered school |

Errors are displayed in the red error line (row 20) of the course screen; the screen
is redisplayed without rerunning the search. The two DSC texts are informational
placeholders shown in the school/course name area, not error conditions.

## 11. Known Gaps and Business Risks

1. **Result lists are capped at 10 rows with no paging (BR-024).** Both subfiles hold
   11 rows and display 10, and no page-down command is handled. For a school/course
   with more than 10 matching rows the user cannot see the rest without narrowing the
   search.
2. **Cmd 07 (Accept) is advertised on the screen but not handled.** The course screen
   shows "Cmd 07 = Accept" (enabled with the subfile) and the detail screen shows
   "Cmd 07 = Accept", but the staged RPG has no Cmd 07 logic. The key appears to do
   nothing.
3. **Helper-program behaviour is not in this module's staged source.** SGM526 (school
   select), SWS561 (course select) and SGM601 (class details) are called as black
   boxes; only the call signatures are visible. Their exact screens and any internal
   authority (e.g. SGM601's own CLP SGM601CL) are outside this module's source.
4. **Users without a menu user preference record are locked out (BR-004).** With no
   record the user number is zero, SGM527 skips its check and returns blank, an
   entered school raises Error 03 and browsing shows no records. Whether this is
   intended (locked out) or a configuration gap cannot be determined from this
   module's source.
5. **Day-of-week and unit lookups are silent on miss.** If the day code has no row in
   table "SZDAYC" (TBLYN = N) or the course unit is not found (indicator 93), the
   corresponding text is left blank with no warning.
6. **Created/updated-by name depends on the user file.** The created-by and
   updated-by fields are resolved to a user name by chaining the user file; if the
   user record is absent the name is left blank.

## 12. Considerations for Modernisation

- Add real paging (or server-driven pagination) to both result lists so the full
  result set is reachable, and consider an end-course bound for the search.
- Implement or remove the advertised Cmd 07 (Accept) so the screen text and behaviour
  match.
- Replace the DSC/ERR text blocks with a message file (QCPFMRG) with message IDs; the
  DSC and ERR blocks both use IDs 01/02, which is ambiguous and error-prone.
- Centralise the SGM527 authority filter so it is applied uniformly (both whole-screen
  and per-record) and surface an explicit "no authorised schools" message instead of
  a silently empty list.
- Verify the zero-user-number fallback for users without a menu user preference
  record (currently results in no authorised schools) and document the intent.
- In a modern stack this module is a read-only master-detail drill-down (course list ->
  class list -> class detail) over two tables joined on school+course, with a
  per-school security filter and an auxiliary day/unit/user reference lookups.

## 9. User Stories
 following is the full User Stories document (identical to KSC503-User-Stories.md).

---
# KIOSK Course Schedule Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

User stories for the "KIOSK Course Schedule Enquiry" module. Each story is written
from the perspective of a user of the enquiry (typically a school administrator or
reception staff working at a KIOSK-booking school). Acceptance criteria are traced to
the staged source of program KSC503 and display file KSC503FM. Where a behaviour
cannot be traced to source, the story says "Unable to determine from source code."

## Personas

| Persona | Description |
|---|---|
| School Administrator | A user with a menu user preference, associated with one school. Wants to see the KIOSK course schedule for their school and drill into class details. |
| Multi-School Staff | A user associated with more than one school (or all authorised schools). Wants to list courses across their authorised schools and filter by school or course. |
| KIOSK Support / Enquirer | A user who needs to read class fees, GST, counts and schedule detail without making any change. |

## User Stories

### US-001: I Can Open The Module From The Menu

As a School Administrator, I want to open "KIOSK Course Schedule Enquiry" from my
menu, so that I can look up KIOSK course schedules.

**Acceptance criteria**

- The menu entry opens program KSC503 directly (there is no CLP wrapper and no
  SGM580/GETUSR gate); entry access is by menu authority and IBM i object authority
  on KSC503 and the files it opens.
- Once opened, I only ever see schedule data for schools I am authorised for: a
  school I enter must be one I am authorised for (error 03 if not), and when
  browsing "all schools" only my authorised schools' records are listed.
- On first display the header shows the screen control text (if available), the
  current date and time, my pre-loaded school (if one is associated with me), and
  an initial course list.

### US-002: I See My School And Course List On Start-Up

As a School Administrator, I want my own school to be pre-filled and the course
schedule list loaded automatically when the module opens, so that I do not have to
re-enter my school every time.

**Acceptance criteria**

- If I am associated with a school, that school number is loaded into the school
  field and the school name is shown beside it.
- If I am not associated with a school, the school field is left blank, the
  school-name area shows "Blank for all authorised schools", and the list covers
  all schools I am authorised for.
- The course list shows one row per matching course schedule header: school code,
  course code, course description, and the birth date from/to window.
- The list shows at most 10 rows; there is no page-down command, so to see more
  rows I narrow the search by school or course.

### US-003: I Can Pick A School Or A Course To Refilter The List

As a Multi-School Staff, I want to select a specific school (Cmd 02) or course
(Cmd 03), so that the course list shows only what I need.

**Acceptance criteria**

- Cmd 02 opens a school-selection screen; if I pick a school, it is loaded into
  the school field and the course list is rebuilt for that school. If I make no
  selection, nothing changes.
- Cmd 03 opens a course-selection screen; if the course I pick exists in the
  course master, its short name and description are loaded and the course list is
  rebuilt. If it does not exist, the course fields are cleared.
- If I enter a school that does not exist, I get "Please enter valid school
  number." If I enter a school I am not authorised for, I get "You are not
  authorised to access this school." If I enter a course that does not exist, I
  get "Please enter valid course code." On any error the screen is redisplayed
  with the message; no new search runs until I act again.
- A blank course is valid and means "all courses" (the course-description area
  then shows "Blank for all courses").

### US-004: I Can View All Classes For The School And Course

As a KIOSK Support user, I want to see all classes for the school and course I
have, so that I can choose the class whose full detail I need.

**Acceptance criteria**

- Cmd 05 (enabled when the course list has rows) opens the class list for the
  entered school and course.
- Alternatively, I can mark an individual course row with "X" on the course list;
  that opens the class list for that specific school and course.
- The class list shows one row per matching class: school, class number, course
  unit, start date, day code, start time, end time, total fee without GST, GST
  amount, payment period, and the allocated/registered/balance counts.
- The class list is likewise capped at 10 rows with no page-down.
- I can go back to the course screen with Cmd 01 (Return).

### US-005: I Can View The Full Detail Of A Class

As a KIOSK Support user, I want the full schedule detail of a class, so that I
can read the fees, GST, capacity and audit information.

**Acceptance criteria**

- On the class list I mark a class row with "I" (View KIOSK Schedule Details).
  The detail screen shows: school and its name, class number, course unit and its
  description, course code, day of week (day code and its text), class start
  date, start/end times, payment period, course type, the birth date from/to
  window, the KIOSK allocated/registered/reserved/balance counts, and the
  creation and update date, time and by-user names.
- The detail screen shows three fee groups, each with a net amount, the GST
  amount and a computed total: course fee, registration fee and deposit (total =
  net + GST for each group).
- Alternatively I mark a class row with "L" (View Class Details) to open the
  general class-details enquiry for that class number.
- If a lookup (school name, unit description, day text, user name) has no
  matching record, the corresponding field is simply blank on the screen.
- I return to the class list with Cmd 01 (Return).

### US-006: I Can Move Back And Leave The Module

As any user, I want to move back a level at any time and leave the module
cleanly, so that I am never trapped on a deep screen.

**Acceptance criteria**

- Cmd 01 on the class list returns to the course screen; Cmd 01 on the schedule
  detail screen returns to the class list; Cmd 01 on the course screen ends the
  module.
- The module is read-only: no screen in it creates, updates or deletes any data;
  the only "changes" made are clearing the selection box on the row I acted on.
- The display file is defined as printable, but the program performs no print;
  nothing is printed by this module.

## Story-to-Rule Traceability

| Story | Primary rules (KSC503-Business-Rules-Wiki.md) |
|---|---|
| US-001 | BR-001, BR-002, BR-003, BR-006, BR-010, BR-012, BR-014 |
| US-002 | BR-004, BR-005, BR-012, BR-013, BR-014, BR-024 |
| US-003 | BR-007, BR-008, BR-009, BR-010, BR-011 |
| US-004 | BR-015, BR-016, BR-017, BR-023 |
| US-005 | BR-018, BR-019, BR-020, BR-021, BR-023 |
| US-006 | BR-022, BR-023 |

## 9A. Embedded ERD (Business View)
 following is the full ERD document (identical to KSC503-ERD.md).

---
# KIOSK Course Schedule Enquiry
## Entity Relationship Diagram (Business View)
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S642 -- KIOSK Course Schedule Enquiry
> **Primary Program:** KSC503 (RPG OPM, no CLP wrapper)
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## About This Document

Entity relationship view for the KIOSK Course Schedule Enquiry module. The module
is read-only: every entity below is referenced for display purposes only; KSC503
performs no create, update or delete on any of them. Entity names use
UPPER_SNAKE case and map to the physical/logical files opened by the program.
The diagram block is a Mermaid `erDiagram` placeholder and is not rendered to an
image in this document set.

Field attributes are the business-level fields visible in the staged source and
display file; a physical file may contain further fields not used by this module.

## 1. Entities

| Entity | File | Role in this module |
|---|---|---|
| KIOSK_SCHED_HEADER | KSCKSH | Course list source: one row per school and course offering on the KIOSK, with course code, course description and the birth-date window. Keyed by school + course (SETLL), read forward. |
| KIOSK_SCHED_DETAIL | KSCKSD | Class list source: one row per class schedule line (school, course, day/time), with class number, course unit, start date, day code, times, fee/GST amounts, payment period and capacity counts. Keyed by school + course (SETLL), read forward. |
| KIOSK_SCHED_DETAIL_BY_CLASS | KSCKSDL1 (logical on KSCKSD) | Alternative key of KIOSK_SCHED_DETAIL by class number; used to fetch the full schedule line for the selected class on the detail screen. |
| COURSE_MASTER | SGMCCT (via logical SGMCCTL1) | Course short name and description; used to validate the entered course (key on short name) and to echo the course description. |
| COURSE_UNIT | SGMCCU (via logical SGMCCUL1) | Course unit description shown on the schedule detail screen (key on unit short name). |
| STORE_MASTER | TBLSTR | School/store name; used for the pre-loaded school, the entered school and each listed school. |
| SCHOOL_USER | SCHUALL1 | Association of a user to a school (with a flag); used at start-up to pre-load the user's own school. |
| USER_MASTER | SCHUSR | User/teacher name; used to resolve the created-by and updated-by names on the detail screen (key on user number). |
| MENU_USER_PREF | MENUPRF | The signed-in user's preference record; its presence selects which user number is used for the per-school authority checks. |
| SCREEN_CONTROL | MENUCTL | Screen control text shown in the screen header and in the command area. |
| DAY_CODE_TABLE | table "SZDAYC" (via TBLF04 lookup) | Day-code to day-of-week text lookup used on the detail screen. |
| CURRENT_DATE | via DAT508 / DAT507 | System date with century, obtained and converted for display; not a stored entity. |

## 2. Relationships

| From | To | Relationship | Basis in source |
|---|---|---|---|
| KIOSK_SCHED_HEADER | KIOSK_SCHED_DETAIL | One header offering has zero or more schedule detail lines for the same school + course | Both files are positioned by the same school+course key (KSCSH / KSCSD keylists) |
| KIOSK_SCHED_DETAIL | KIOSK_SCHED_DETAIL_BY_CLASS | Same rows, additional key by class number | KSCKSDL1 is a logical file on KSCKSD |
| KIOSK_SCHED_HEADER | COURSE_MASTER | Header row references a course by short name | CHAIN SGMCCTL1 by short name for validation/description |
| KIOSK_SCHED_DETAIL | COURSE_UNIT | Detail row references a course unit by unit code | CHAIN SGMCCUL1 by unit on the detail screen |
| KIOSK_SCHED_HEADER | STORE_MASTER | Header row references a school by school number | CHAIN TBLSTR by school number |
| KIOSK_SCHED_DETAIL | STORE_MASTER | Detail row references a school by school number | CHAIN TBLSTR by school number |
| KIOSK_SCHED_DETAIL | DAY_CODE_TABLE | Detail row references a day code | TBLF04 lookup on table "SZDAYC" |
| KIOSK_SCHED_DETAIL | USER_MASTER | Detail row stores created-by and updated-by user numbers | CHAIN SCHUSR by user number |
| MENU_USER_PREF | USER_MASTER | Preference record is keyed by the signed-in user | CHAIN MENUPRF by user identifier |
| SCHOOL_USER | STORE_MASTER | Association row references the user's school | CHAIN SCHUALL1 then CHAIN TBLSTR |

## 3. Entity Relationship Diagram (Mermaid, placeholder)

```mermaid
erDiagram
    KIOSK_SCHED_HEADER ||--o{ KIOSK_SCHED_DETAIL : "lists classes by school and course"
    KIOSK_SCHED_DETAIL ||--|| KIOSK_SCHED_DETAIL_BY_CLASS : "same rows keyed by class"
    KIOSK_SCHED_HEADER }o--|| COURSE_MASTER : "references course by short name"
    KIOSK_SCHED_DETAIL }o--|| COURSE_UNIT : "references course unit"
    KIOSK_SCHED_HEADER }o--|| STORE_MASTER : "references school"
    KIOSK_SCHED_DETAIL }o--|| STORE_MASTER : "references school"
    KIOSK_SCHED_DETAIL }o--|| DAY_CODE_TABLE : "references day code"
    KIOSK_SCHED_DETAIL }o--|| USER_MASTER : "created and updated by user"
    MENU_USER_PREF }o--|| USER_MASTER : "keyed by signed-in user"
    SCHOOL_USER }o--|| STORE_MASTER : "user school association"

    KIOSK_SCHED_HEADER {
        KSHTRN school_number
        KSHCSN course_short_name
        KSHCDS course_description
        KSHBDF birth_date_from
        KSHBDT birth_date_to
    }
    KIOSK_SCHED_DETAIL {
        KSDTRN school_number
        KSDCSN course_short_name
        KSDCLS class_number
        KSDCSU course_unit
        KSDSDT class_start_date
        KSDDCD day_code
        KSDSTH start_time
        KSDENH end_time
        KSDCSA course_fee_net
        KSDCGS course_fee_gst
        KSDRGA reg_fee_net
        KSDRGS reg_fee_gst
        KSDDPA deposit_net
        KSDDGS deposit_gst
        KSDPYP payment_period
        KSDALC allocated_count
        KSDRGC registered_count
        KSDRSC reserved_count
        KSDBLC balance_count
        KSDBDF birth_date_from
        KSDBDT birth_date_to
        KSDCTY course_type
        KSDCCD created_date
        KSDCCH created_time
        KSDCCM created_by
        KSDCUD updated_date
        KSDCUH updated_time
        KSDCUM updated_by
    }
    KIOSK_SCHED_DETAIL_BY_CLASS {
        KSDCLS class_number
    }
    COURSE_MASTER {
        SGCSNM course_short_name
        SGCDSC course_description
    }
    COURSE_UNIT {
        SGUSNM course_unit
        SGUDSC unit_description
    }
    STORE_MASTER {
        STRNUM school_number
        STRNAM school_name
    }
    SCHOOL_USER {
        INUSR user_number
        STRNUM school_number
        FLAG active_flag
    }
    USER_MASTER {
        USRNUM user_number
        SCHNAM user_name
    }
    MENU_USER_PREF {
        USERID signed_in_user
        MENUSR user_number
    }
    SCREEN_CONTROL {
        CTLCTR control_text
    }
    DAY_CODE_TABLE {
        TBLVAL day_code
        TBLDSC day_text
    }
```

## 4. Notes

- KSC503 opens KIOSK_SCHED_HEADER, KIOSK_SCHED_DETAIL (and its logical
  KIOSK_SCHED_DETAIL_BY_CLASS), COURSE_MASTER, COURSE_UNIT, STORE_MASTER,
  SCHOOL_USER, USER_MASTER, MENU_USER_PREF and SCREEN_CONTROL all read-only.
  The day-code table is not an opened file; it is read through the TBLF04 lookup
  program (table "SZDAYC").
- No entity in this module is written by KSC503. The module's data model is
  owned by the KIOSK course schedule maintenance side of the system (outside
  this module's staged source).
- Attribute names above use the file field names for traceability; business names
  are shown alongside where they differ.

## 10. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| V1 | School (WTRNUM) | Blank accepted (all authorised schools); otherwise must CHAIN in TBLSTR (school master) | ERR 01 "Please enter valid school number." + highlight 21 |
| V2 | School authority (SGM527) | An entered school must be one the user is authorised for | ERR 03 "You are not authorised to access this school." + highlight 21 |
| V3 | Course (WGCSNM) | Blank accepted (all courses); otherwise must CHAIN in SGMCCTL1 (course master by short name) | ERR 02 "Please enter valid course code." + highlight 20 |

Note: DSC 01 "Blank for all authorised schools." and DSC 02 "Blank for all courses."
are informational texts shown in the name areas when the school/course is blank; they
are not error conditions. The per-record authority filter (BR-014) is applied silently
during the list load.

## 11. Business Objects

| Object | Kind | Notes |
|---|---|---|
| Course list row | Subfile row (SCRN2) | Selection box (X), school, course code, description, birth date from/to; "X" opens the class list for that course |
| Class list row | Subfile row (SCRN6) | Selection box (I/L), school, class number, course unit, start date, day code, start/end times, fee w/o GST, GST, pay period, allocated/registered/available counts |
| Search criteria | Screen fields (SCRN1) | School number + name echo; course code + description echo |
| Schedule detail | Screen fields (SCRN8) | Full detail for one class, including the three fee groups (net + GST + total) and audit fields |
| Error line | Screen field (SCRN3, SCRN7) | 60-character red line |
| Screen header | Screen-control text (MENUCTL) | Centre name and screen name |

## 12. Database Analysis

### 12.1 ERD Diagram

See Section 9A (embedded ERD, identical to `KSC503-ERD.md`).

### 12.2 Files Read

| File | Format/Logical | Accesses | Purpose |
|---|---|---|---|
| MENUCTL | IF E DISK UC | OPEN, CHAIN key 1, CLOSE (lines 57-59) | Screen header |
| MENUPRF | IF E K DISK | CHAIN by USERID (line 61) | User number for authority (MENUSR, or zero when the record is absent) |
| SCHUALL1 | IF E K DISK | CHAIN by user number + "Y" (line 65) | User's associated store (pre-load) |
| TBLSTR | IF E K DISK | CHAIN by store number (lines 69, 154, 429) | Store name |
| SGMCCTL1 | IF E K DISK (logical on SGMCCT) | CHAIN by course short name (lines 125, 181) | Course description and validation |
| KSCKSH | IF E K DISK | SETLL (line 243), READ to EOF (lines 245, 290) | Source of the course list |
| KSCKSD | IF E K DISK | SETLL (line 321), READ to EOF (lines 323, 371) | Source of the class list |
| KSCKSDL1 | IF E K DISK (logical on KSCKSD) | CHAIN by class number (line 426) | Full schedule detail for the selected class |
| SGMCCUL1 | IF E K DISK (logical on SGMCCU) | CHAIN by course unit short name (line 433) | Course-unit description on the detail screen |
| SCHUSR | IF E K DISK | CHAIN by created-by / updated-by user number (lines 500, 512) | Created-by / updated-by user name |

### 12.3 Files Written

None. KSC503 is enquiry-only (BR-022). The only UPDATE statements (UPDAT SCRN2 line
207; UPDAT SCRN6 lines 403, 408) clear a selection flag on in-memory subfile records
and do not touch any physical file.

## 13. Data Flow

1. MENUCTL key record -> screen header fields (CTLCTR on SCRN1/SCRN5/SCRN8, CTLSCR on
   SCRN3/SCRN7/SCRN8).
2. SCREEN SDS -> USERID (and TERMID) for all lookups and authority calls.
3. USERID -> CHAIN MENUPRF -> authority user number (MENUSR, or zero when the record is absent).
4. authority user number -> CHAIN SCHUALL1 (with "Y") -> STRNUM -> store field; ->
   CHAIN TBLSTR -> STRNAM -> store name.
5. DAT508 -> SCDATE (system date with century); DAT507 converts for display.
6. User entry / helper results: school (SGM526), course (SWS561) -> store/course
   fields.
7. Store+course -> SETLL KSCKSH; forward READ -> per record: store filter, per-record
   SGM527 authority, course filter; copy to YKH* fields; WRITE SCRN2.
8. Selected store+course -> SETLL KSCKSD; forward READ -> same filters; copy to XSD*
   fields; WRITE SCRN6.
9. Selected class number -> CHAIN KSCKSDL1 -> KSD* fields -> lookups (TBLSTR,
   SGMCCUL1, TBLF04, SCHUSR) and fee totals -> JSD* fields -> EXFMT SCRN8.
10. Validation errors -> ERROR line + highlights 20/21.

No data leaves the system (no printer output). The helper programs SGM526/SWS561/
SGM601 exchange a single value with the screen.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Course Screen (SFLCTL of SCRN2)

| Item | Position | Attributes |
|---|---|---|
| 'KSC503-1' label | 1/3 | constant |
| CTLCTR (system name) | 1/19 | REFFLD CTLCTR (MENUCTL), reverse |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, edit '  /  /    ' |
| 'KIOSK Course Schedule Enquiry' title | 2/19 | constant |
| 'Time:' / TIME | 2/65-2/71 | yellow |
| Column headings 'Course - Birth' / 'X Sch Code Description ... Date From - Date To' | 7/2, 8/2 | underlined |
| 'School......:' | 4/3 | constant |
| WTRNUM (school) | 4/17 | 3Y 0 input; edit 4; reverse+protected on indicator 21 |
| WTRNAM (school name) | 4/26 | 35A output; yellow |
| 'Course Code :' | 5/3 | constant |
| WGCSNM (course code) | 5/17 | 8A input; reverse+protected on indicator 20 |
| WGCDSC (course description) | 5/26 | 40A output |
| Subfile control | -- | SFLSIZ 11, SFLPAG 10, SFLRCDNBR SFSTRT; SFLCLR 50; SFLDSPCTL N50; SFLDSP N50 51; CHANGE(02); CF01/CF02/CF03; CF05(51); CF07(51); KEEP/OVERLAY/BLINK |

### 14.2 SCRN2 -- Course Subfile Row

| Item | Position | Attributes |
|---|---|---|
| SEL (selection) | 9/2 | 1A input; reverse on 29 |
| YKHTRN (school) | 9/4 | 3Y 0 output; edit Z; red |
| YKHCSN (course code) | 9/8 | 8A output; yellow |
| YKHCDS (course description) | 9/17 | 40A output; pink |
| YKHBDF (birth date from) | 9/59 | 8Y 0 output; edit '  /  /    ' |
| YKHBDT (birth date to) | 9/71 | 8Y 0 output; edit '  /  /    ' |

### 14.3 SCRN3 -- Course Screen Header and Error

| Item | Position | Attributes |
|---|---|---|
| 'Cmd 01 = Return' | 22/2 | constant |
| 'Cmd 02 = School' | 23/2 | constant |
| 'Cmd 03 = Course' | 24/2 | constant |
| "'X' = Select To view records" | 23/24 | green, on indicator 51 |
| 'Cmd 05 = View All Course Schedule' | 22/24 | on indicator 51 |
| 'Cmd 07 = Accept' | 22/64 | green, on indicator 51 (not handled in RPG) |
| ERROR | 20/9 | 60A output; red |
| CTLSCR (screen name) | 21/2 | REFFLD CTLSCR (MENUCTL) |

### 14.4 SCRN5 -- Class Screen (SFLCTL of SCRN6)

| Item | Position | Attributes |
|---|---|---|
| 'KSC503-2' label | 1/3 | constant |
| CTLCTR (system name) | 1/19 | REFFLD CTLCTR (MENUCTL), reverse |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, edit '  /  /    ' |
| 'KIOSK Course Schedule Enquiry' title | 2/19 | constant |
| 'Time:' / TIME | 2/65-2/71 | yellow |
| Column headings 'Class Course Schedule ...' / 'I Sch Number Unit ...' | 7/2, 8/2 | underlined |
| 'School......:' / WTRNUM | 4/3, 4/17 | output; edit 4; green |
| WTRNAM (school name) | 4/26 | 35A output; yellow |
| 'Course Code :' / WGCSNM | 5/3, 5/17 | output |
| WGCDSC (course description) | 5/26 | 40A output; blue |
| Subfile control | -- | SFLSIZ 11, SFLPAG 10, SFLRCDNBR SFSTRY; SFLCLR 60; SFLDSPCTL N60; SFLDSP N60 61; CF01; CF07(61); KEEP/OVERLAY/BLINK |

### 14.5 SCRN6 -- Class Subfile Row

| Item | Position | Attributes |
|---|---|---|
| SEL6 (selection) | 9/2 | 1A input; underlined |
| XSDTRN (school) | 9/4 | 3S 0 output; red |
| XSDCLS (class number) | 9/8 | 8Y 0 output; edit Z; blue |
| XSDCSU (course unit) | 9/17 | 8A output; yellow |
| XSDSDT (start date) | 9/26 | 8Y 0 output; edit '  /  /    ' |
| XSDDCD (day code) | 9/37 | 1A output; red |
| XSDSTH (start time) | 9/39 | 4Y 0 output; edit '  :  '; pink |
| XSDENH (end time) | 9/45 | 4Y 0 output; edit '  :  '; pink |
| XSDCSA (fee w/o GST) | 9/51 | 7Y 2 output |
| XSDCGS (GST) | 9/60 | 5Y 2 output |
| XSDPYP (pay period) | 9/67 | 1Y 0 output; edit Z; red |
| XSDALC (allocated) | 9/70 | 2Y 0 output; edit L |
| XSDRGC (registered) | 9/74 | 2Y 0 output; edit L; blue |
| XSDBLC (available) | 9/78 | 2Y 0 output; edit L; pink |

### 14.6 SCRN7 -- Class Screen Header and Error

| Item | Position | Attributes |
|---|---|---|
| 'Cmd 01 = Return' | 22/2 | constant |
| 'I - View KIOSK Schedule Details' | 22/32 | green, on indicator 61 |
| 'L - View Class Details' | 23/32 | green, on indicator 61 |
| ERROR | 20/9 | 60A output; red |
| CTLSCR (screen name) | 21/2 | REFFLD CTLSCR (MENUCTL) |

### 14.7 SCRN8 -- Schedule Detail Screen

| Item | Position | Attributes |
|---|---|---|
| 'KSC503-3' label | 1/3 | constant |
| CTLCTR (system name) | 1/18 | REFFLD CTLCTR (MENUCTL), reverse |
| 'Date:' / SCDATE | 1/65-1/71 | yellow, high intensity, edit '  /  /    ' |
| 'KIOSK Course Schedule Details Enquiry' title | 2/18 | constant |
| 'Time:' / TIME | 2/65-2/71 | yellow |
| 'School...........:' / JSDTRN | 4/4, 4/23 | 3Y 0 output; edit Z |
| 'Course Unit......:' / JTRNAM (school name) | 4/33 | 30A output; pink |
| JSDCSU (course unit) / JGUDSC (unit description) | 6/23, 6/33 | 8A red; 40A yellow |
| JSDCSN (course code) | 5/33 | 8A output; teal |
| 'Day..............:' / JSDDCD / JSDDCT | 8/23, 8/33 | 1A; 30A blue |
| 'Start/End Time...:' / JSDSTH / JSDENH | 9/23, 9/31 | 4Y 0 output; edit '  :  '; pink |
| 'Class #..........:' / JSDCLS | 5/23 | 8Y 0 output; edit 3 |
| 'Class Start Date.:' / VSDSDT | 7/23 | 8Y 0 output; edit '  /  /    ' |
| 'Payment Period...:' / JSDPYP / JSDCTY | 10/23, 10/27 | 2Y 0 output; 10A yellow |
| 'KIOSK Allocated/Registered/Reserved/Balance:' / JSDALC / JSDRGC / JSDRSC / JSDBLC | 17/49, 17/54, 17/59, 17/64 | 2Y 0 output; separated by '/' |
| 'Course Fee (Net).:' / JSDCSA / JSDCGS (GST) / CTOTAM (total) | 13/23, 13/48, 13/71 | $ edit; total pink |
| 'Reg Fee (Net).:' / JSDRGA / JSDRGS (GST) / RTOTAM (total) | 14/23, 14/48, 14/71 | $ edit; total pink |
| 'Deposit (Net).:' / JSDDPA / JSDDGS (GST) / DTOTAM (total) | 15/23, 15/48, 15/71 | $ edit; total pink |
| 'Birth Date From..:' / JSDBDF / 'To' / JSDBDT | 11/23, 11/34, 11/37 | 8Y 0 output; edit '  /  /    ' |
| 'Created Date/Time/By:' / VSDCCD / JSDCCH / JSDCCM / JSDCCT | 19/25, 19/36, 19/45, 19/51 | date; time '  :  :  '; by number; by name (teal) |
| 'Updated Date/Time/By:' / VSDCUD / JSDCUH / JSDCUM / JSDCUT | 20/25, 20/36, 20/45, 20/51 | date; time; by number; by name (teal) |
| CTLSCR (screen name) | 21/2 | REFFLD CTLSCR (MENUCTL) |
| 'Cmd 01 = Return' | 22/2 | constant |
| 'Cmd 07 = Accept' | 22/38 | green (not handled in RPG) |

## 15. Reports

None. The display file carries the `PRINT` capability keyword, but the program
performs no printer writes and no printer file is used.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Called at | Parameters | Purpose |
|---|---|---|---|
| SGM526 | line 107 (Cmd 02) | PARM INUSR# (user), PARM 0 -> ZTRNUM (school) | School-selection helper; returns the selected school number |
| SWS561 | line 120 (Cmd 03) | PARM INUSR# (user), PARM WGCSNM -> XGCSNM (course) | Course-selection helper; returns the selected course short name |
| SGM527 | lines 164, 256, 334 | PARM INUSR# (user), PARM store, PARM -> OUTCDA (Y/N) | Per-school authority check |
| SGM601 | line 409 (selection "L") | PARM XSDCLS (class no), PARM -> OUTNMB | Class-details helper |
| DAT508 | line 73 | PARM SCDATE (8A, returned) | 8-digit system date with century |
| DAT507 | lines 77 and repeatedly in subroutines | PARM date (IN), 'YMD' (IN), 'DMY' (OUT), PARM -> date (OT) | Date format conversion (YMD to DMY) for display |
| TBLF04 | line 443 | PARM 'SZDAYC' (table), PARM day code (value), PARM -> day text, PARM -> Y/N found | Table lookup; day code to day-of-week text |

No CALLOUTs.

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| KSC503FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3, SCRN5 (SFLCTL), SCRN6 (SFL), SCRN7, SCRN8 | 24x80, CHGINPDFT(CS), MSGLOC(24), PRINT capability (unused) |

## 17. Error Handling

- **DSC / ERR message blocks** (defined in the source, lines 522-528):
  - DSC 01 "Blank for all authorised schools." (informational), DSC 02 "Blank for all
    courses." (informational).
  - ERR 01 "Please enter valid school number.", ERR 02 "Please enter valid course
    code.", ERR 03 "You are not authorised to access this school."
- **Display-level errors:** MOVEL of the message text into the 60-character ERROR
  field (lines 158, 169, 185); the error line is cleared at the start of each round
  (line 95) and shown in red on row 20 (SCRN3).
- **Record-level indicators:** 99 (CHAIN failures: MENUCTL, school validation,
  created/updated-by user), 96 (course master / school / school-user), 97 (menu user
  preference), 91 (KSCKSDL1 class lookup), 92 (school name on detail), 93 (unit
  description on detail), 55 (EOF on KSCKSH), 65 (EOF on KSCKSD) -- all handled
  inline; no error subroutine exit paths.
- **SETLL failures:** KSCKSH (line 243) and KSCKSD (line 321) have no explicit
  failure indicator; a failed SETLL (e.g. empty file) leaves the file at end of file
  and produces an empty list. Unable to determine from source code any additional
  production condition that would cause a SETLL failure beyond the empty-file case.

## 18. Security

- Entry access is by menu and IBM i object authority (BR-001): no CLP, no SGM580, no
  GETUSR.
- Per-school access is enforced in-program by SGM527 (BR-010, BR-012, BR-014): an
  entered school must be authorised; when listing all schools, only authorised
  schools' records are shown (unauthorised records are skipped silently).
- The user number used for authority is the MENUSR field of the menu user
  preference record; when no record exists it is zero, and SGM527 then returns
  blank so no school is authorised (BR-004).
- All file access is read-only; no sensitive data is written.

## 19. Program Call Hierarchy

```
Menu S642 (KIOSK Course Schedule Enquiry)
`-- KSC503 (RPG OPM)
    |-- [files] KSC503FM (display), MENUCTL, MENUPRF, SCHUALL1, TBLSTR,
    |           SGMCCTL1, KSCKSH, KSCKSD, KSCKSDL1, SGMCCUL1, SCHUSR
    |-- SGM526 (school select, Cmd 02)
    |-- SWS561 (course select, Cmd 03)
    |-- SGM527 (per-school authority check)
    |-- SGM601 (class details, selection L; has own CLP SGM601CL)
    |-- DAT508 (system date with century)
    |   `-- [file] INVDAT (indirect); transitive callee DATCHG
    |-- DAT507 (date format conversion)
    `-- TBLF04 (table lookup: day-of-week, table SZDAYC)
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[S642 KIOSK Course Schedule Enquiry menu] --> KSC503[KSC503 RPG]
    KSC503 --> KSC503FM[KSC503FM display file SCRN1-SCRN8]
    KSC503 --> MENUCTL[MENUCTL screen control]
    KSC503 --> MENUPRF[MENUPRF menu user preference]
    KSC503 --> SCHUALL1[SCHUALL1 school user all]
    KSC503 --> TBLSTR[TBLSTR school master]
    KSC503 --> SGMCCTL1[SGMCCTL1 course master by short name]
    SGMCCTL1 --> SGMCCT[SGMCCT course master]
    KSC503 --> KSCKSH[KSCKSH course schedule header]
    KSC503 --> KSCKSD[KSCKSD course schedule detail]
    KSC503 --> KSCKSDL1[KSCKSDL1 detail by class]
    KSCKSDL1 --> KSCKSD
    KSC503 --> SGMCCUL1[SGMCCUL1 course unit by unit]
    KSC503 --> SCHUSR[SCHUSR user master]
    KSC503 --> SGM526[SGM526 school select]
    KSC503 --> SWS561[SWS561 course select]
    KSC503 --> SGM527[SGM527 school authority]
    KSC503 --> SGM601[SGM601 class details]
    KSC503 --> DAT508[DAT508 system date]
    DAT508 --> INVDAT[INVDAT system date file]
    DAT508 --> DATCHG[DATCHG date conversion, transitive]
    KSC503 --> DAT507[DAT507 date conversion]
    KSC503 --> TBLF04[TBLF04 table lookup]
```

## 21. Logical Architecture

- **Presentation:** a three-level 24x80 green-screen enquiry (course list -> class
  list -> schedule detail), two 11-line subfiles (10 displayed), no popups, no print.
- **Application logic:** start-up initialisation (user resolution, school pre-load,
  date), a course-screen display/validation loop, and six subroutines driving the two
  subfiles and the two detail screens. The drill-down is master-detail on store+course.
- **Data:** read-only access to ten physical/logical files plus the display file; the
  two KIOSK schedule files are the queried tables; the reference files (course, unit,
  school, user) are lookups; a per-school security filter (SGM527) restricts visibility.

## 22. Diagram Index

| Figure | Conventional image path | Status in this build |
|---|---|---|
| Process flow | diagrams/fig1_process_flow.jpg | mermaid inline in Section 5.2 (not rendered) |
| Component dependency | diagrams/fig3_call_hierarchy.jpg | mermaid inline in Section 20 (not rendered) |
| ERD | diagrams/fig4_erd.jpg | mermaid inline in Section 9A (not rendered) |

## 23. Technical Observations

### 23.1 Code Complexity

- 528 lines; one main display loop and six subroutines (NEWOPT, LDSFLE, NEWOP2,
  LDSFL2, DSPDTL, DSPREC), roughly 21 decision points (Section 6).
- Indicator set: 01, 02, 20, 21, 50, 51, 55, 60, 61, 65, 91, 92, 93, 96, 97, 99, LR,
  plus SFLLOC (Section 7).
- Moderate complexity: the repeated store/authority/course filter logic appears in
  both LDSFLE and LDSFL2, and the date conversion (DAT507) appears in many places.

### 23.2 Notable Patterns

- **Duplicate filter logic:** LDSFLE (course list) and LDSFL2 (class list) implement
  the same store-stop / per-record-SGM527 / course-skip sequence against two different
  files. A shared subroutine would reduce duplication.
- **DSC and ERR share IDs 01 and 02.** The descriptive block (DSC) and the error block
  (ERR) both use message numbers 01 and 02 with different meanings; only the block
  prefix (DSC,xx vs ERR,xx) disambiguates them. This is fragile.
- **The per-record authority filter (SGM527) is called inside the row loop** whenever
  the store filter is blank. For a large file this is one extra program call per
  candidate row.
- **Cmd 07 (Accept) is advertised but unhandled** on SCRN1 and SCRN8; the RPG has no
  KG/Cmd 07 logic.

### 23.3 Missing Documentation

- Production library locations of the helper programs (SGM526, SWS561, SGM527, SGM601,
  DAT508) are not confirmed by this module's staged source; all are staged under
  01_SOURCE_FILE (module or sibling folders) and available.
- The exact primary key of SGMCCU (course unit master) and of SCHUSR (user master) are
  not restated beyond the access paths used by the program.
- Menu definition (menu name/option mapping) not in the staged source for this module;
  menu S642 "KIOSK Course Schedule Enquiry" per the module register.

### 23.4 Commented-out / removed code and change markers

- Column-7 '-' lines: **0**. Column-7 '*' comment lines: **122** (header, section
  banners, inline comments, and the DSC/ERR message text). There are no commented-out
  active-logic lines.
- **Change markers in columns 1-5 on ACTIVE lines** (these are OPM change markers,
  NOT comments, and must not be read as commented-out code):
  - Lines 205-210: the course-row selection block (`SEL IFEQ 'X'` ... `ENDIF`) that
    opens the class list for a selected course.
  - Lines 401-411: the class-row selection blocks (`SEL6 IFEQ 'I'` ... `ENDIF` and
    `SEL6 IFEQ 'L'` ... `ENDIF`) that run DSPREC and call SGM601.
  - These statements are live code; the change markers indicate they were added in a
    later revision of the source.
- No other commented-out logic blocks.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in KSC503 | Mark |
|---|---|---|
| KSC503FM | Display file (WORKSTN, CF E) | Available (SCSRC) -- staged in 01_SOURCE_FILE\KSC503_KIOSK_Course_Schedule_Enquiry\ |
| MENUCTL | IF E DISK UC: OPEN, CHAIN, CLOSE | Available (CTLSRC) -- always-available CTLSRC; staged in 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf |
| MENUPRF | IF E K DISK: CHAIN | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf; production library not confirmed by staged source) |
| SCHUALL1 | IF E K DISK: CHAIN (over SCHUAL) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf; production library not confirmed) |
| TBLSTR | IF E K DISK: CHAIN | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf; production library not confirmed) |
| SGMCCTL1 | IF E K DISK: CHAIN (over SGMCCT) | Available (SCSRC) -- staged 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf |
| SGMCCT | read via SGMCCTL1 only | Available (SCSRC) -- staged 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf |
| KSCKSH | IF E K DISK: SETLL, READ | Available (SCSRC) -- staged 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSH.pf |
| KSCKSD | IF E K DISK: SETLL, READ | Available (SCSRC) -- staged 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSD.pf |
| KSCKSDL1 | IF E K DISK: CHAIN (over KSCKSD) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\KSCKSDL1.lf; production library not confirmed) |
| SGMCCUL1 | IF E K DISK: CHAIN (over SGMCCU) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf; production library not confirmed) |
| SCHUSR | IF E K DISK: CHAIN | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf; production library not confirmed) |
| INVDAT | read indirectly via DAT508 | Not found -- definition not staged for this module (used by DAT508) |

### A.2 Programs

| Program | Relationship | Mark |
|---|---|---|
| SGM526 | CALLED by KSC503 (line 107, Cmd 02) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGM526.rpg; production library not confirmed) |
| SWS561 | CALLED by KSC503 (line 120, Cmd 03) | Available (staged 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561.RPG; production library not confirmed) |
| SGM527 | CALLED by KSC503 (lines 164, 256, 334) -- per-school authority | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg; production library not confirmed) |
| SGM601 | CALLED by KSC503 (line 409, selection L) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\SGM601.rpg + SGM601CL.clp; production library not confirmed) |
| DAT508 | CALLED by KSC503 (line 73) | Available (staged 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg; production library not confirmed) |
| DAT507 | CALLED by KSC503 (date conversion, many lines) | Available (CTLSRC) -- always-available CTLSRC; staged 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg |
| TBLF04 | CALLED by KSC503 (line 443, day-of-week) | Available (MMSRC) -- always-available MMSRC; staged 01_SOURCE_FILE\_SUBPROGRAMS\TBLF04.rpg |
| DATCHG | CALLED by DAT508 (transitive) | Not found -- not staged; called only inside DAT508 |

Not-found programs list for this module: **DATCHG** (transitive only, callee of
DAT508) and **INVDAT** (a file definition read by DAT508, not a program). Every
directly called program and every directly read file definition is staged and
available.

### A.3 Display Files

| File | Mark |
|---|---|
| KSC503FM (SCRN1, SCRN2, SCRN3, SCRN5, SCRN6, SCRN7, SCRN8) | Available (SCSRC) -- staged |

### A.4 Printer Files

None. (KSC503FM declares PRINT capability; no printer file is used.)

### A.5 Summary

- 1 display file, 12 database access paths (5 keyed PF, 5 LF on PF, 2 keyed PF),
  7 direct program calls (SGM526, SWS561, SGM527, SGM601, DAT508, DAT507, TBLF04),
  1 transitive call (DATCHG).
- Zero files written.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| KSC503.RPG | 01_SOURCE_FILE\KSC503_KIOSK_Course_Schedule_Enquiry\KSC503.RPG | 528 |
| KSC503FM.DSPF | 01_SOURCE_FILE\KSC503_KIOSK_Course_Schedule_Enquiry\KSC503FM.DSPF | 312 |
| KSCKSH.pf (file def) | 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSH.pf | staged |
| KSCKSD.pf (file def) | 01_SOURCE_FILE\KSC_Kiosk_Course_Schedule\KSCKSD.pf | staged |
| KSCKSDL1.lf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\KSCKSDL1.lf | staged |
| SGMCCTL1.lf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf | staged |
| SGMCCUL1.lf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SGMCCUL1.lf | staged |
| TBLSTR.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf | staged |
| SCHUSR.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf | staged |
| SCHUALL1.lf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\SCHUALL1.lf | staged |
| MENUPRF.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf | staged |
| MENUCTL.pf (file def) | 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf | staged |
| SGM526.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM526.rpg | staged |
| SGM527.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg | staged |
| SGM601.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM601.rpg | staged |
| SWS561.RPG (callee) | 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry\SWS561.RPG | staged |
| DAT508.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg | staged |
| DAT507.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg | staged |
| TBLF04.rpg (callee) | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF04.rpg | staged |

Line references used throughout this document are to KSC503.RPG and KSC503FM.DSPF
line numbers.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial functional specification (Business View v2, markdown) from staged source; embeds BR wiki, user stories, and ERD (Sections 8, 9, 9A) |

## Appendix D: Program Call Matrix

### D.1 KSC503.RPG

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 73-74 | DAT508 | CALL | PARM SCDATE (8A, 80) | SCDATE displayed at row 1 of each screen |
| 77-81 | DAT507 | CALL | PARM SCDATE (IN, 80), 'DMY' (IN 3), 'YMD' (OUT 3), PARM SYSDAT (OT, 80) | SYSDAT work date (YYYYMMDD) |
| 107-109 | SGM526 | CALL | PARM INUSR# (50), PARM 0 -> ZTRNUM (30) | ZTRNUM loaded into school field if non-zero |
| 120-122 | SWS561 | CALL | PARM INUSR# (50), PARM WGCSNM -> XGCSNM (8) | XGCSNM validated and loaded into course field |
| 164-167 | SGM527 | CALL | PARM INUSR# (50), PARM WTRNUM (30), PARM OUTCDA (1) | OUTCDA "Y" ok / else error 03 |
| 256-259 | SGM527 | CALL | PARM INUSR# (50), PARM KSHTRN (30), PARM OUTCDA (1) | OUTCDA "Y" keep row / else skip row |
| 334-337 | SGM527 | CALL | PARM INUSR# (50), PARM KSDTRN (30), PARM OUTCDA (1) | OUTCDA "Y" keep row / else skip row |
| 409-410 | SGM601 | CALL | PARM XSDCLS (80), PARM OUTNMB (80) | opens class-details screen |
| 443-447 | TBLF04 | CALL | PARM TBLNAM 'SZDAYC' (6), PARM TBLVAL day code (6), PARM TBLDSC (35), PARM TBLYN (1) | TBLYN "Y" -> TBLDSC loaded as day text |
| (many) | DAT507 | CALL | PARM date (IN, 80), 'YMD' (IN 3), 'DMY' (OUT 3), PARM -> date (OT, 80) | display date (DD/MM/YYYY) for each date field |

No other CALL/CALLOUT statements in KSC503.RPG.
