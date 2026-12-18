# SGM518 -- Maintain CourseUnit AddnInfo-Lessn
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.x |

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

SGM518 (screen title "Maintain Course Unit Additional -Info") maintains the
additional information that extends the Course Unit master -- in the
current source, the "No Of Lesson/Month" value per course unit, within a
maximum limit taken from system option 8430. An existing record is updated
(lessons value + update audit); a missing record is created (lessons value,
zeroed age fields, full audit). The user finds course units by short name
keying, two search programs or roll-up/roll-down paging.

### 1.1 Source Files Analyzed

| File | Role | Staged path |
|---|---|---|
| SGM518CL.CLP (31 lines) | CL controller: auth, CALL with user number | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |
| SGM518.RPG (262 lines) | Two-screen maintenance program | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |
| SGM518FM.DSPF (142 lines) | Screen 1 (selection) and Screen 2 (value + audit) | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |

### 1.2 Scope

In scope: both screens, validation, the update/write logic and the option
limit. Out of scope (source not staged): SGM551 (search by number) and
SGM519 (search by short name) -- both Not found; behaviour documented only
at the interface level.

## 2. Program Overview

### 2.1 SGM518CL (CL controller)

Sequence:
1. Retrieve the IBM i user profile.
2. Call SGM580 with group SCH, minimum level 1, user number (returned),
   program name SGM518. If the result is not OK, end.
3. CALL SGM518 passing the returned user number (&INNBR).

### 2.2 SGM518 (RPG screen program)

Two screen formats from SGM518FM (SCRN1, SCRN2).

Initialisation: clear the selection fields; chain MENUCTL record 1
(control text); retrieve the system date (DAT508) and time; convert the
date to YYYYMMDD (DAT507 -> CURDTE); read the first GLCNTL record and take
the company number (GLCMP# -> CMP#); read system option 8430 into MAXLS
(the option-8433 minimum read is commented out, 24014, so MINLS = 0).

Main loop (SCRN1, tag START): EXFMT SCRN1 clears indicators 21-27 and the
error line.
- Cmd01 (KA): end of program.
- Cmd02 (KB): CALL SGM551 (course unit number, short name out); when a
  short name is returned, resolve the description (CHAIN SGMCCUL1) and go
  to Screen 2 (tag XX).
- Cmd03 (KC): CALL SGM519 (short name in, number out); same resolution and
  Screen 2 follow-up.
- Roll-up (88) / roll-down (89): page SGMCCUL1 by short name (SETLL/SETGT
  with end-of-file repositioning); display short name, number and
  description; return to Screen 1.
- Any other return (including Cmd07): validate the course unit code
  (non-blank, exists -- number and description resolved); on Cmd07 go to
  tag TAG01.

TAG01: clear the audit screen fields (INITVA). Tag XX: chain SGMCCA by
course unit number. When found: load the lessons value, the created/
updated user numbers and times, format the created/updated dates to
DD/MM/YYYY, and resolve both user names from SCHUSR. When not found:
lessons = 0 and audit fields cleared.

TAG02 (SCRN2): EXFMT. Cmd01 returns to Screen 1. Cmd07: validate lessons
(non-zero; not above MAXLS; the below-MINLS check is commented out,
24014). Then:
- record exists: update SGALE#, SGAUDT (current date), SGAUTI (current
  time), SGAUID (user number) -- UPDATR SGMCCA.
- record missing: write SGANUM, SGALE#, SGAAFR = 0, SGAATO = 0, and both
  audit blocks (current date/time, user number) -- WRITER SGMCCA.
Return to Screen 1.

Subroutines: INITVA (clear audit display fields).

### 2.3 SGM518FM (display file)

- SCRN1 (SGM518-1): Course Unit Code (8-char short name, keyed), course
  unit number (display), description (display), system date/time, control
  text, error line. Command keys: CF01, CF02 (Srch CrseUnitCode), CF03
  (Srch Record), CF07; text "Cmd 01 = Accept" at row 22 col 65 is a
  mislabel (accept is Cmd07); ROLLUP(88)/ROLLDOWN(89); KEEP.
- SCRN2 (SGM518-2): Course Unit Code (display, highlighted), description,
  No Of Lesson/Month (2-digit, keyed), Maximum/Minimum Lesson Allowed
  (display), created by/name/date/time and updated by/name/date/time
  (display), system date/time, control text, error line. Command keys:
  CF01, CF02, CF03, CF04, CF07, CF24; the RPG handles only Cmd01 and Cmd07
  on this screen.

## 3. Functional Specification

### 3.1 Screen 1 -- Find the Course Unit

The user keys the Course Unit Code (short name) or uses Cmd02/Cmd03
searches or the roll keys. Acceptance validates the code against the
course unit list and opens Screen 2.

### 3.2 Screen 2 -- Maintain No Of Lesson/Month

Screen 2 shows the existing lessons-per-month value (or zero) with the
max/min limits and the full audit block. Only the lessons value is keyed.
Acceptance validates the value against the maximum limit and updates the
existing record or creates a new one (age fields zeroed, full audit).

## 4. Logical Application Structure

```
SGM518CL (CL)
  |-- SGM580            authority check (SCH, level 1, SGM518)
  |-- SGM518 (RPG)
        |-- SGM551      course unit search by number (Cmd02) (Not found)
        |-- SGM519      course unit search by short name (Cmd03) (Not found)
        |-- DAT508 / DAT507   system date and conversion
        |-- SGMCCA (UF)       update lessons + audit / write new
        |-- SGMCCUL1 (IF)     validate, resolve, page (logical file on SGMCCU)
        |-- GLCNTL / OPTIONS / SCHUSR / MENUCTL   read-only
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user (SGM580, SCH group, level 1) and
calls the screen program with the user number. The program loads the
control text, the company number from GLCNTL and the max-lesson limit from
option 8430. Screen 1 opens. The user keys the course unit short name or
uses the search/roll keys. Acceptance validates the code (blank, exists)
and opens Screen 2 with the existing record and audit (or zeroed/blank for
a new record). On Screen 2, acceptance validates the lessons value
(non-zero, within the max) and either updates the record (lessons + update
audit) or creates it (lessons, zeroed age fields, full audit), then returns
to Screen 1.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SGM518CL starts] --> B[SGM580 SCH level 1 check]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[CALL SGM518 with user number]
    D --> E[Load company number, option 8430, control text]
    E --> F[SCRN1 opens]
    F --> G{Cmd}
    G -- 01 --> Z
    G -- 02 --> H[SGM551 search by number]
    H -- found --> I[SCRN2 with record or blank]
    G -- 03 --> J[SGM519 search by short name]
    J -- found --> I
    G -- 88/89 roll --> K[Page SGMCCUL1]
    K --> F
    G -- 07 Accept --> L{Validate course unit code}
    L -- Error --> F
    L -- OK --> M[Load SGMCCA record + audit if exists]
    M --> I
    I --> N{Cmd}
    N -- 01 --> F
    N -- 07 --> O{Validate lessons}
    O -- Error --> I
    O -- OK --> P{SGMCCA record exists}
    P -- Yes --> Q[UPDATR lessons + update audit]
    P -- No --> R[WRITE new record - full audit]
    Q --> F
    R --> F
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth not OK | SGM580 result not OK | End program |
| Course unit blank | CRSU blank | Error 1 |
| Course unit not found | CHAIN SGMCCUL1 miss | Error 2; number/description cleared |
| Search found | SGM551/SGM519 returns a unit | Screen 2 |
| Lessons zero | LESON = 0 | Error 3, stay on Screen 2 |
| Lessons above max | LESON > MAXLS (option 8430) | Error 4, stay on Screen 2 |
| Lessons below min | commented out (24014) | (unreachable, error 5) |
| Record exists | CHAIN SGMCCA hit | Update path |
| Record missing | CHAIN SGMCCA miss | Write path (age fields zeroed) |

## 7. State Transitions

- **Screen**: SCRN1 -> (search/roll/validate) -> SCRN2 -> (return) ->
  SCRN1; Cmd01 from either screen (SCRN1) -> end.
- **Additional info record**: ABSENT -> CREATED (WRITE, full audit) ->
  UPDATED (lessons + update audit only). No delete path in this module.

## 8. Business Rules

Full list embedded from the Business Rules Wiki.

- **BR-001 School User Authentication Required** -- SGM580 SCH group,
  level 1, program SGM518. Source: SGM518CL lines 20-23.
- **BR-002 Company Number From G/L Control** -- first GLCNTL record.
  Source: SGM518.RPG lines 54-57.
- **BR-003 Max Lessons Is System Option 8430** -- 8433 commented (24014).
  Source: lines 59-65.
- **BR-004 Course Unit Code Mandatory** -- ERR,1. Source: lines 128-132.
- **BR-005 Course Unit Code Must Exist** -- SGMCCUL1 chain; ERR,2. Source:
  lines 134-143.
- **BR-006 Cmd02 Searches by Number** -- SGM551. Source: lines 76-87.
- **BR-007 Cmd03 Searches by Short Name** -- SGM519. Source: lines 91-102.
- **BR-008 Roll-Up/Roll-Down Paging** -- SGMCCUL1 SETLL/SETGT. Source:
  lines 104-126.
- **BR-009 Screen 2 Shows Record and Audit** -- XX tag; INITVA. Source:
  lines 150-183, 242-253.
- **BR-010 Lessons Mandatory and Capped** -- ERR,3 / ERR,4. Source: lines
  194-203.
- **BR-011 Minimum-Lessons Check Removed** -- 24014; ERR,5 unreachable.
  Source: lines 63-65, 204-208.
- **BR-012 Existing Record Updated In Place** -- UPDATR SGALE#/SGAUDT/
  SGAUTI/SGAUID. Source: lines 212-219.
- **BR-013 Missing Record Created With Full Audit** -- WRITER; age fields
  zeroed. Source: lines 220-233.
- **BR-014 Screen 1 Accept Label Mislabelled** -- "Cmd 01 = Accept" text;
  actual accept Cmd07. Source: SGM518FM line 56; RPG lines 72, 145.

## 9. User Stories

Full list embedded from the User Stories document.

- **US-001 Secure Access** -- As a school administration user, I want to
  be checked against the School group before use, so only authorised users
  change lessons-per-month data. Acceptance: SGM580 SCH level 1 called
  first; non-OK terminates; user number recorded on writes. Covers BR-001.
- **US-002 Find the Course Unit** -- As a school administration user, I
  want to key the short name, use the search keys or roll the list, so I
  reach the course unit I need. Acceptance: blank/unknown code rejected
  with specific errors; searches go straight to Screen 2; roll keys display
  short name, number, description. Covers BR-004..BR-008.
- **US-003 Maintain the Lessons-per-Month Value** -- As a school
  administration user, I want to set the lessons value within the allowed
  limit and accept, so the monthly expectation stays current. Acceptance:
  zero rejected; above-max rejected; update touches only lessons + update
  audit; new record created with zeroed age fields and full audit. Covers
  BR-003, BR-009, BR-010, BR-012, BR-013.
- **US-004 See the Audit Trail** -- As a school administration user, I want
  to see who created and last updated the record with dates/times, so I
  can trace changes. Acceptance: both audit blocks displayed with names
  resolved; new records show identical create/update blocks. Covers BR-009,
  BR-012, BR-013.

## 9A. Embedded ERD (Business View)

Full ERD content embedded from `SGM518-ERD.md`.

> **Module:** Maintain CourseUnit AddnInfo-Lessn (SGM518CL / SGM518)
> **Physical Files:** SGM518FM, SGMCCA, SGMCCU (via logical file SGMCCUL1), GLCNTL, OPTIONS, SCHUSR, MENUCTL

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Unit Additional Info | SGMCCA | SGANUM | The maintained record (lessons/month, age from/to, audit) |
| Course Unit | SGMCCU | SGUNUM (physical) / SGUSNM (logical file SGMCCUL1) | Validation, number/description resolution, paging |
| G/L Control | GLCNTL | (single record) | Supplies the company number |
| System Option | OPTIONS | CTLQS# | 8430 = max lessons/month (8433 retired) |
| School User | SCHUSR | SCHNUM | Resolves audit user numbers to names |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

### ERD Diagram (Figure 4)

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "extended by"
    SCHOOL_USER }o--o{ COURSE_UNIT_ADDITIONAL_INFO : "creates and updates"
    SYSTEM_OPTION ||--o{ COURSE_UNIT_ADDITIONAL_INFO : "limits lessons per month"

    COURSE_UNIT {
        number CourseUnitNumber
        string ShortName
        string Description
        number CourseNumber
        char ClassType
        number MaximumSize
        number MinimumSize
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        number CourseUnit
        number NoOfLessonsPerMonth
        number AgeFrom
        number AgeTo
        number CreatedBy
        date CreatedDate
        time CreatedTime
        number UpdatedBy
        date UpdatedDate
        time UpdatedTime
    }
    SCHOOL_USER {
        number UserNumber
        string UserName
    }
    SYSTEM_OPTION {
        number OptionNumber
        number NumericValue
    }
```

### 9A.1 Course Unit Additional Info (SGMCCA)

| Field | Type | Business meaning |
|---|---|---|
| SGANUM | 6 0 | Course unit number -- key |
| SGALE# | 2 0 | No. of lessons per month (maintained here) |
| SGAAFR | 5 2 | Age from (written zero by this program) |
| SGAATO | 5 2 | Age to (written zero by this program) |
| SGACDT | 8 0 | Created date |
| SGACTI | 6 0 | Created time |
| SGACID | 5 0 | Created by (user number) |
| SGAUDT | 8 0 | Updated date |
| SGAUTI | 6 0 | Updated time |
| SGAUID | 5 0 | Updated by (user number) |

### 9A.2 Course Unit (SGMCCU)

SGM518 does not open SGMCCU directly; it uses the logical file SGMCCUL1,
which re-keys the course unit master by the short name (SGUSNM).

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | 6 0 | Course unit number (physical key) |
| SGCNUM | 6 0 | Course number |
| SGULVL | 2 0 | Level number |
| SGUTYP | 1 | Class type |
| SGUDSC | 40 | Description (displayed) |
| SGUSNM | 8 | Short name (SGMCCUL1 key; the user's "Course Unit Code") |
| SGUMAX | 3 0 | Maximum size |
| SGUMIN | 3 0 | Minimum size |

Only the fields relevant to this module are listed; the staged DDS
contains the full course unit master layout.

### 9A.3 G/L Control (GLCNTL)

| Field | Type | Business meaning |
|---|---|---|
| GLCMP# | (per staged DDS) | G/L company number taken from the single record |

### 9A.4 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | 4S 0 | Question/option number (8430 for this module) -- key |
| CTLQNV | 10S 3 | Numeric value (max lessons per month) |

Option 8433 (minimum lessons) is retired (commented out, revision 24014).

### 9A.5 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 0 | User number -- key |
| SCHNAM | 30 | User name (shown in the audit trail) |

### 9A.6 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

### Relationship Descriptions

- **COURSE_UNIT to COURSE_UNIT_ADDITIONAL_INFO**: at most one additional-
  info record per course unit; the program creates it on first use (with
  age fields zeroed) and updates the lessons value afterwards.
- **SCHOOL_USER to COURSE_UNIT_ADDITIONAL_INFO**: the creating and updating
  users are stored as user numbers that resolve to names in the school
  user master at display time.
- **SYSTEM_OPTION to COURSE_UNIT_ADDITIONAL_INFO**: option 8430 caps the
  lessons-per-month value accepted by the module.

### Key Design Notes

- SGMCCA is the only file opened for update; it carries a created/updated
  audit pair matching the system-wide pattern.
- The course unit master is accessed through the logical file SGMCCUL1
  (key = short name) rather than the physical file, because the user works
  with the short name ("Course Unit Code").
- The company number is read once from GLCNTL (single-record file); it is
  not used further in the visible logic.

### Known Gaps and Migration Notes

- The staged RPG has no D-specification section; local fields are inferred
  from usage.
- The search programs SGM551/SGM519 are Not found in staging.
- When migrating, the additional-info record could be merged into the
  course unit master (it is a 1:1 extension), and the lessons limit could
  be validated against the master's maximum size if business rules allow.

## 10. Validation Rules

See Business Rules Wiki section 6 and the Decision Logic table in section 6
above. The lesson limit is a system option value (8430); date handling
delegates to DAT507/DAT508.

## 11. Business Objects

- **CourseUnitSelection** -- short name, resolved number, description
  (in-program).
- **CourseUnitAdditionalInfo** -- SGMCCA record: lessons, age from/to,
  audit pairs.
- **LessonLimits** -- max (option 8430), min (retired, always 0).

## 12. Database Analysis

### 12.1 SGMCCA (Course Unit Additional Info)
Update file, keyed by course unit number. Update path writes SGALE#,
SGAUDT, SGAUTI, SGAUID; write path creates the full record with age
fields zeroed.

### 12.2 SGMCCUL1 (logical file on SGMCCU)
Read-only logical file keyed by course unit short name; used for
validation, number/description resolution and paging.

### 12.3 GLCNTL (G/L Control)
Single-record read; company number.

### 12.4 OPTIONS (System Option)
Option 8430 read (numeric value = max lessons); 8433 retired.

### 12.5 SCHUSR (School User)
Read-only keyed lookup; audit name resolution.

### 12.6 MENUCTL (Menu Control)
One-record control file for titles; opened, chained, closed.

### 12.x ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT ||--o| COURSE_UNIT_ADDITIONAL_INFO : "extended by"
    SCHOOL_USER }o--o{ COURSE_UNIT_ADDITIONAL_INFO : "creates and updates"
    SYSTEM_OPTION ||--o{ COURSE_UNIT_ADDITIONAL_INFO : "limits lessons per month"

    COURSE_UNIT {
        number CourseUnitNumber
        string ShortName
        string Description
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        number CourseUnit
        number NoOfLessonsPerMonth
        number CreatedBy
        number UpdatedBy
    }
    SCHOOL_USER {
        number UserNumber
        string UserName
    }
    SYSTEM_OPTION {
        number OptionNumber
        number NumericValue
    }
```

## 13. Data Flow

1. User profile -> SGM580 -> user number (controller -> RPG parameter).
2. GLCNTL first record -> company number (in-program).
3. OPTIONS 8430 -> max lesson limit (screen display + validation).
4. System date/time (DAT508/DAT507/TIME) -> screen header, audit stamps.
5. User input (SCRN1) -> SGMCCUL1 validation -> clean course unit.
6. Clean course unit -> CHAIN/UPDATR/WRITER SGMCCA.
7. Audit user numbers -> SCHUSR -> names for display.
8. SGM551/SGM519 -> course unit number/short name (external programs).

## 14. User Interface Analysis

### 14.1 SCRN1 (SGM518-1)

| Field | Type | Edit | Note |
|---|---|---|---|
| Course Unit Code | 8-char | keyed | short name; write-protect on errors 1/2 |
| Course Unit number | 6-digit | display | resolved |
| Description | 40-char | display | blue |

Command keys: Cmd01 Return, Cmd02 Search CrseUnitCode, Cmd03 Search
Record, Cmd07 Accept (mislabeled "Cmd 01 = Accept" on screen), Roll up
(88), Roll down (89).

### 14.2 SCRN2 (SGM518-2)

| Field | Type | Edit | Note |
|---|---|---|---|
| Course Unit Code | 8-char | display | highlighted |
| Description | 40-char | display | |
| No Of Lesson/Month | 2-digit | keyed | write-protect on errors 3/4 |
| Maximum Lesson Allowed | 2-digit | display | option 8430 |
| Minimum Lesson Allowed | 2-digit | display | always 0 since 24014 |
| Created/Updated By (no. + name) | 5-digit + 40-char | display | |
| Created/Updated Date/Time | 8-digit + 6-digit | display | |

Command keys: Cmd01 Return, Cmd07 Accept (CF02/CF03/CF04/CF24 also defined
in the display file but not handled by the RPG).

## 15. Reports

None. The display file carries the PRINT keyword but no print command key
or print logic exists in the RPG.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

See Appendix A (A.2) and Appendix D for the full inventory. Key callees:
SGM580, SGM551 (Not found), SGM519 (Not found), DAT508, DAT507.

### 16.2 Display Files

SGM518FM (formats SCRN1, SCRN2). SGM551/SGM519 use their own display
files.

## 17. Error Handling

Five error messages are defined (table at 60 characters, error number at
position 22). Screen 1 errors set indicator 21 (course unit code
write-protect) and return to Screen 1; Screen 2 errors set indicator 22
(lessons field write-protect) and stay on Screen 2. Authority failure ends
the program silently. Error 5 is defined but unreachable (24014).

## 18. Security

- SGM580 SCH-group, level-1, program-SGM518 gate (controller).
- The signed-on user number is recorded as created-by (new records) and
  updated-by (updates) in SGMCCA.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[SGM518CL] --> A580[SGM580]
    CL --> RPG[SGM518]
    RPG --> S551[SGM551 - Not found]
    RPG --> S519[SGM519 - Not found]
    RPG --> D508[DAT508]
    RPG --> D507[DAT507]
```

| Caller | Callee | Purpose |
|---|---|---|
| SGM518CL | SGM580 | authority check |
| SGM518CL | SGM518 | screen program |
| SGM518 | SGM551 | course unit search by number (Not found) |
| SGM518 | SGM519 | course unit search by short name (Not found) |
| SGM518 | DAT508 / DAT507 | system date / conversion |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    UI[SGM518FM screens] --> SGM518[SGM518 RPG]
    SGM518 --> ACC[SGMCCA]
    SGM518 --> UL1[SGMCCUL1 - logical on SGMCCU]
    SGM518 --> GL[GLCNTL]
    SGM518 --> OPT[OPTIONS 8430]
    SGM518 --> SU[SCHUSR]
    SGM518 --> MC[MENUCTL]
    CL[SGM518CL] --> SGM518
```

## 21. Logical Architecture

A one-line CL controller (auth + CALL) in front of a two-screen RPG
workstation program. The program is self-contained for its data: it
validates through a logical view of the course unit master and owns the
full create/update of the 1:1 additional-info record, including both audit
blocks.

## 22. Diagram Index

| # | Name | Section |
|---|---|---|
| 1 | Process Flow | 5.2 |
| 2 | Component Dependency | 20 |
| 3 | Call Hierarchy | 19 |
| 4 | ERD | 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Low. Two screens, short validation blocks, and a single update-or-write
branch.

### 23.2 Notable Patterns
- Created/updated audit pair with SCHUSR name resolution at display time.
- Logical file (SGMCCUL1) keyed by short name to let the user work with
  the business term instead of the number.
- System-option-driven limit (8430) displayed next to the keyed field.

### 23.3 Missing Documentation
- SGM551 and SGM519 are Not found in staging.
- The staged SGM518.RPG has no D-specification section; local fields are
  inferred from usage.
- No menu mapping is present in the staged source.

### 23.4 Commented-out / removed code and defects
- 24014: option-8433 minimum read (lines 64-65) and the below-minimum
  check (lines 204-208) commented out; MINLS always zero; error 5
  unreachable. The screen still displays "Minimum Lesson Allowed".
- 24014 header note: the original 2014 intent was to add the min-lesson
  check; it was later removed.
- Screen 1 command-key text "Cmd 01 = Accept" (DSPF line 56) is a
  mislabel; the accept path is Cmd07 and Cmd01 is Return.
- Screen 2 defines CF02/CF03/CF04/CF24 in the display file, but the RPG
  handles only Cmd01 and Cmd07 there; the other keys fall through to the
  validation path.
- INITVA clears audit display fields; the commented lines 243-244 would
  also clear the course unit fields but are not active.

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| SGM518FM | Available |
| SGMCCA | Available |
| SGMCCUL1 | Available (logical file on SGMCCU) |
| SGMCCU | Available |
| GLCNTL | Available |
| OPTIONS | Available (CTLSRC) |
| SCHUSR | Available (CTLSRC) |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs
| Program | Availability |
|---|---|
| SGM518CL / SGM518 | Available |
| SGM580 | Available (CTLSRC) |
| SGM551 | Not found |
| SGM519 | Not found |
| DAT508 / DAT507 | Available (CTLSRC) |

### A.3 Display Files
| File | Availability |
|---|---|
| SGM518FM | Available |

### A.4 Printer Files
None.

### A.5 Summary
- Available: 10 of 12 tracked dependencies.
- Not found: 2 (SGM551, SGM519).

## Appendix B: Source Code Listing

### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| SGM518CL.CLP | 31 | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |
| SGM518.RPG | 262 | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |
| SGM518FM.DSPF | 142 | 01_SOURCE_FILE\SGM518_Maintain_CourseUnit_AddnInfo_Lesson\ |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification |
| 2.1 | December 2026 | Copy+adapted from S314 into the S401-S450 batch as S423 per S401_S450_DOC_BUILD_INSTRUCTIONS.md section 10.1; added section 9A Embedded ERD |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| SGM518CL.CLP | SGM580 | auth | _SUBPROGRAMS |
| SGM518CL.CLP | SGM518 | screen | module folder |
| SGM518.RPG | SGM551 | search by number | Not found |
| SGM518.RPG | SGM519 | search by short name | Not found |
| SGM518.RPG | DAT508 / DAT507 | date utils | _SUBPROGRAMS |
