# STC707 -- Tchr Entitlement Type Entitlement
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

STC707 (screen title "Teacher Entitlement Type Maintenance") maintains a
teacher's entitlement type -- Days or Hours -- together with the effective
and end period of that entitlement. New records are created by the separate
add-record program (STC733) invoked with Cmd09; this program displays
records (via the STC717 search or roll-up/roll-down) and updates the end
month on Screen 2, recording the update audit fields. A full creation/update
audit trail is displayed for each record.

### 1.1 Source Files Analyzed

| File | Role | Staged path |
|---|---|---|
| STC707CL.CLP (30 lines) | CL controller: auth, CALL with user number | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |
| STC707.RPG (396 lines) | Two-screen maintenance program | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |
| STC707FM.DSPF (154 lines) | Screen 1 (entry/search) and Screen 2 (edit/audit) | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |

### 1.2 Scope

In scope: both screens, their validation and the update logic, and the
interfaces to the search, add and print programs. Out of scope (source not
staged): STC717 (record search), STC733 (add record) and SGM532 (print
report) -- all marked Not found; their behaviour is not documented beyond
the interfaces this module exposes.

## 2. Program Overview

### 2.1 STC707CL (CL controller)

Sequence:
1. Retrieve the IBM i user profile.
2. Call SGM580 with group SCH, minimum level 1, user number (returned),
   program name STC707. If the result is not OK, end.
3. CALL STC707 passing the returned user number (&INNBR).

### 2.2 STC707 (RPG screen program)

Two screen formats from STC707FM (SCRN1, SCRN2).

Initialisation: chain MENUCTL record 1 (control text); retrieve the
century-inclusive system date (DAT508 -> DAT507 DMY) and the current time;
clear all Screen 2 fields (subroutine INITS2).

Main loop (SCRN1, tag START):
- Cmd01: exit (end of program).
- Cmd02: call STC501 (teacher search); if a teacher number is returned,
  chain STCMSX to fill the alias name (blank on miss).
- Cmd03: call STC717 with (teacher, entitlement type, 80-char effective
  month work area) -- since revision 06014, three parameters; then load the
  record (GETREC) and continue to SCRN2.
- Cmd05 (KE): EXSR PRINT (submit SGM532 via SBMPGM) -- unreachable, the
  display file defines no CF05.
- Cmd09: call STC733 with the user number (add record), return to SCRN1.
- Roll-up (88) / roll-down (89): SETLL / SETGT STCEMT on the teacher number,
  display the adjacent record's teacher, type and effective month
  (YYYYMMDD -> DD/MM/YYYY via DAT507), and the alias name.
- On any other return (including Cmd07 Accept from SCRN1): validate teacher
  (non-zero, exists, active), effective month (non-zero, format, year
  range), perform the duplicate check on (teacher, type, effective date),
  then load the record (GETREC) and display SCRN2.

GETREC (tag): chain STCEMT on (teacher, type, effective date). If found:
copy type, effective and end dates to the screen (dates reformatted to
DD/MM/YYYY), resolve the creating and updating user names from SCHUSR, and
format the creation/update dates and times.

SCR02 (tag, SCRN2): display. Cmd01 returns to SCRN1. Cmd07: validate End
YYYYMM (format via SGM525, year range via DAT506, not before effective
month), build the end date as the last day of the end month (or 0 if blank),
set the update audit fields (current date, current time, user number) and
perform UPDATR STCEMT (update by record).

Subroutines: PRINT (SBMPGM SGM532), INITS2 (clear Screen 2 fields).

### 2.3 STC707FM (display file)

- SCRN1 (STC707-1): Teacher# (5-digit, keyed), Entitlement Type (1-char,
  keyed, hint "D=Days, H=Hours"), Effective Date (keyed, 6-digit YYYYMM
  shown DD/MM/YYYY), teacher alias name, error line, system date/time,
  control text. Command keys: CF01 Return, CF02 Teacher Search, CF03 Search
  Record, CF07 Accept, CF09 Add Rec, CF05 is not defined, ROLLUP(88) "roll
  up", ROLLDOWN(89) "roll backward", KEEP.
- SCRN2 (STC707-2): display of teacher#, name, entitlement type, effective
  YYYYMM (with date form), end YYYYMM (the only keyed field), and the
  creation/update audit block (user numbers, names, dates, times) shown
  under display condition N51. Command keys: CF01, CF07.

## 3. Functional Specification

### 3.1 Screen 1 -- Entry, Search and Paging

The user enters a teacher number (or finds one with Cmd02), an entitlement
type (D or H per the hint) and an effective month (YYYYMM). Cmd03 searches
for an existing record (via STC717). Cmd09 delegates creation of a new
record to STC733. Roll-up/roll-down page through the entitlement records for
the teacher. Cmd07 runs the Screen 1 validation path (teacher, effective
month, duplicate) and then loads the record for Screen 2 -- see Technical
Observations for why this path is legacy.

### 3.2 Screen 2 -- Edit End Month with Audit Trail

Screen 2 displays the record (teacher, name, type, effective month with its
full date) plus the audit block (created by/date/time, updated by/date/time
with names). Only the End YYYYMM field is keyed. Cmd07 validates the end
month, normalises it to the last day of the month, stamps the update audit
fields and updates the record.

### 3.3 Printing (unreachable)

A PRINT subroutine exists that submits SGM532 with SBMPGM; it is triggered
by Cmd05, which the display file does not define. No printing is reachable
from this module in the current source.

## 4. Logical Application Structure

```
STC707CL (CL)
  |-- SGM580            authority check (SCH, level 1, STC707)
  |-- STC707 (RPG)
        |-- STC501      teacher search (Cmd02)
        |-- STC717      record search (Cmd03) (Not found)
        |-- STC733      add record (Cmd09) (Not found)
        |-- SBMPGM -> SGM532  print (unreachable)
        |-- SGM525 / SST510 / DAT506   month/date validation
        |-- DAT507 / DAT508            date conversion / system date
        |-- STCEMT (UF)                update end date + audit only
        |-- STCMST / STCMSX / SCHUSR   read-only lookups
        |-- MENUCTL                    control text
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user (SGM580, SCH group, level 1) and calls
the screen program with the user number. Screen 1 opens with the control
text and system date. The user can search teachers (Cmd02 -> STC501), search
records (Cmd03 -> STC717 -> record load -> Screen 2), request a new record
(Cmd09 -> STC733), or page records with roll-up/roll-down. Accepting from
Screen 1 validates the teacher (exists, active), the effective month (blank,
format, year range) and rejects duplicates. Screen 2 accepts only an end
month: it is format- and range-checked, must not precede the effective
month, is normalised to the last day of its month, and the record is updated
with the new end date plus update date/time/user.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC707CL starts] --> B[SGM580 SCH level 1 check]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[CALL STC707 with user number]
    D --> E[SCRN1 opens]
    E --> F{Cmd}
    F -- 01 --> Z
    F -- 02 --> G[STC501 teacher search + STCMSX name]
    G --> E
    F -- 03 --> H[STC717 record search]
    H --> I[GETREC load record and audit]
    I --> J[SCRN2]
    F -- 09 --> K[STC733 add record]
    K --> E
    F -- 88/89 roll --> L[SETLL/SETGT adjacent record]
    L --> E
    F -- 07 Accept --> M[Validate teacher, month, duplicate]
    M -- Error --> E
    M -- OK --> I
    J --> P{Cmd}
    P -- 01 --> E
    P -- 07 --> Q[Validate End YYYYMM]
    Q -- Error --> J
    Q -- OK --> R[Normalise to last day of month]
    R --> S[UPDATR STCEMT - end date + audit]
    S --> E
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth not OK | SGM580 result not OK | End program |
| Teacher zero on Screen 1 | TCHR# = 0 | Error 1, return to SCRN1 |
| Teacher not found | CHAIN STCMST miss | Error 2, return to SCRN1 |
| Teacher quit | STQDAT not zero | Error 3, return to SCRN1 |
| Effective month blank | SYMT = 0 | Error 5, return to SCRN1 |
| Effective month bad format | SGM525 flag Y | Error 6, return to SCRN1 |
| Effective month out of year range | SST510 flag Y | SST510 message, return to SCRN1 |
| Duplicate record | CHAIN STCEMT (teacher, type, eff date) hit | Error 8, return to SCRN1 |
| Record load | GETREC chain hit | Load record + audit, show SCRN2 |
| End month blank | EYM = 0 | Stored as 0 (no end date) |
| End month bad format | SGM525 flag Y | Error 7, stay on SCRN2 |
| End month out of year range | DAT506 flag Y | DAT506 message, stay on SCRN2 |
| End month before effective | EYM < SYM | Error 6, stay on SCRN2 |
| Accept on SCRN2 | all checks pass | Normalise, stamp audit, UPDATR |

## 7. State Transitions

- **Screen**: SCRN1 -> (search/roll/validate) -> SCRN2 -> (edit/return) ->
  SCRN1; either screen -> (Cmd01 from SCRN1) -> end.
- **Entitlement record**: created externally (STC733, Not found) -> UPDATED
  by this program (end date + audit fields only). No create/void state
  changes occur inside this program.

## 8. Business Rules

Full list embedded from the Business Rules Wiki.

- **BR-001 School User Authentication Required** -- SGM580 SCH group, level
  1, program STC707; non-OK ends the program. Source: STC707CL lines 20-23.
- **BR-002 Teacher Number Is Mandatory** -- TCHR# non-zero. Source:
  STC707.RPG lines 161-164 (ERR,1).
- **BR-003 The Teacher Must Exist and Be Active** -- STCMST chain; STQDAT
  non-zero rejected. Source: lines 166-177 (ERR,2/3).
- **BR-004 Teacher Display Name From Extension Master** -- STCMSX alias,
  blank on miss. Source: lines 74-76, 91-93, 131-133, 154-156, 178-180.
- **BR-005 Entitlement Type Is Days or Hours** -- hint and message 4 exist;
  no live check in current logic. Source: DSPF line 68; RPG line 392.
- **BR-006 Effective Date Mandatory, YYYYMM, Year-Range Checked** -- ERR,5;
  SGM525 -> ERR,6; SST510 -> own message. Source: lines 184-208.
- **BR-007 One Record per Teacher/Type/Effective-Month** -- duplicate chain
  shows ERR,8 (text mismatch). Source: lines 218-228.
- **BR-008 Cmd02 Finds a Teacher** -- STC501; alias name from STCMSX.
  Source: lines 68-79.
- **BR-009 Cmd03 Finds an Entitlement Record** -- STC717 (3 params since
  06014); GETREC load. Source: lines 83-98.
- **BR-010 Cmd09 Adds a New Record via STC733** -- user number passed.
  Source: lines 107-111.
- **BR-011 Roll-Up/Roll-Down Page Through Records** -- SETLL/SETGT on
  teacher; date reformatted. Source: lines 114-158.
- **BR-012 Screen 2 Shows the Audit Trail** -- GETREC; SCHUSR name
  resolution. Source: lines 232-272.
- **BR-013 Only the End Month Is Editable** -- SCRN2 field types. Source:
  STC707FM SCRN2.
- **BR-014 End Month Validation** -- format, year range, >= effective
  month. Source: lines 284-324.
- **BR-015 End Month Normalised to Last Day** -- Feb 28 / 31-day / 30-day
  months. Source: lines 328-353.
- **BR-016 Update Touches Only End Date and Audit Fields** -- UPDATR.
  Source: lines 355-359.
- **BR-017 Print Command Unreachable** -- no CF05 in DSPF; SGM532 via
  SBMPGM dead. Source: RPG lines 100-104, 366-369; DSPF lines 14-20.
- **BR-018 OPTIONS File Spec Disabled** -- line 15 commented. Source:
  STC707.RPG line 15.

## 9. User Stories

Full list embedded from the User Stories document.

- **US-001 Secure Access** -- As a school administration user, I want to be
  checked against the School group before use, so only authorised users
  change entitlement data. Acceptance: SGM580 SCH level 1 called first;
  non-OK terminates; user number available for audit. Covers BR-001.
- **US-002 Find a Teacher** -- As a school administration user, I want to
  look up a teacher (Cmd02) instead of memorising numbers, so I work with
  the right teacher. Acceptance: STC501 returns the number; alias name
  shown (blank without extension record); teacher validated as existing and
  active. Covers BR-002, BR-003, BR-004, BR-008.
- **US-003 Find an Existing Record** -- As a school administration user, I
  want to search records (Cmd03) by teacher/type/effective month, so I can
  open one and change its end month. Acceptance: Screen 2 opens with record
  and audit; roll keys page records. Covers BR-009, BR-011, BR-012.
- **US-004 Request Creation of a New Record** -- As a school administration
  user, I want to key teacher/type/effective month and press Cmd09, so a
  new record is created. Acceptance: STC733 invoked with user number;
  blank/invalid/duplicate inputs rejected with specific errors; creation
  itself is outside this program (Not found). Covers BR-002, BR-003,
  BR-006, BR-007, BR-010.
- **US-005 Change the End Month** -- As a school administration user, I want
  to key a new End YYYYMM and accept, so the entitlement ends in that
  month. Acceptance: only end month editable; blank = no end; invalid or
  early end rejected; stored as last day of month; only end date + audit
  fields updated. Covers BR-013..BR-016.
- **US-006 See the Audit Trail** -- As a school administration user, I want
  to see who created and last updated a record with dates/times, so I can
  trace changes. Acceptance: both audit pairs displayed with names resolved
  from the user master; known defect on indicator-51 display condition.
  Covers BR-012.

## 9A. Embedded ERD (Business View)

Full ERD content embedded from `STC707-ERD.md`.

> **Module:** Tchr Entitlement Type Entitlement (STC707CL / STC707)
> **Physical Files:** STC707FM, STCEMT, STCMST, STCMSX, SCHUSR, MENUCTL

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Entitlement | STCEMT | STETC# + STETYP + STESDT | The maintained record: entitlement type and period per teacher |
| Teacher | STCMST | STCNUM | Validates teacher existence and active status (quit date) |
| Teacher Extension | STCMSX | STCNUM | Provides the alias name displayed on screen |
| School User | SCHUSR | SCHNUM | Resolves audit user numbers to names |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

### ERD Diagram (Figure 4)

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ TEACHER_ENTITLEMENT : "has entitlement per type and month"
    TEACHER ||--o| TEACHER_EXTENSION : "extended by"
    SCHOOL_USER }o--o{ TEACHER_ENTITLEMENT : "creates and updates"

    TEACHER {
        number TeacherNumber
        string FirstAndSurname
        string LastOrMaidenName
        date JoinedDate
        date QuitDate
    }
    TEACHER_EXTENSION {
        number TeacherNumber
        string AliasName
        char Citizenship
    }
    TEACHER_ENTITLEMENT {
        number TeacherNumber
        char EntitlementType
        date EffectiveDate
        date EndDate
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
```

Note: STCEMT has no staged DDS; its fields and key are derived from the RPG
usage (keyed chain and update statements) and the screen layout.

### 9A.1 Teacher Entitlement (STCEMT)

No staged DDS for this file; fields below are those referenced by the RPG
program. Lengths for the key fields follow the screen fields bound to them.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| STETC# | 5 0 (numeric) | Teacher number -- key part 1 |
| STETYP | 1 (alpha) | Entitlement type (D=Days, H=Hours) -- key part 2 |
| STESDT | 8 0 (YYYYMMDD) | Effective date (keyed as YYYYMM) -- key part 3 |
| STEEDT | 8 0 (YYYYMMDD) | End date (last day of the end month, or 0) |
| STEECM | 5 0 | Created by (user number) |
| STEECD | 8 0 | Created date |
| STEECH | 6 0 | Created time |
| STEEUM | 5 0 | Updated by (user number) |
| STEEUD | 8 0 | Updated date |
| STEEUH | 6 0 | Updated time |

### 9A.2 Teacher (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |
| STJDAT | 8 0 | Joined date |
| STQDAT | 8 0 | Quit date (non-zero = not active) |

Only the fields relevant to this module are listed; the staged DDS contains
the full teacher master layout.

### 9A.3 Teacher Extension (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STASNM | 44 | Teacher alias name (displayed on screen) |
| STCITZ | 1 | Citizenship |

### 9A.4 School User (SCHUSR)

| Field | Type | Business meaning |
|---|---|---|
| SCHNUM | 5 0 | User number -- key |
| SCHNAM | 30 | User name (shown in the audit trail) |

### 9A.5 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

### Relationship Descriptions

- **TEACHER to TEACHER_ENTITLEMENT**: one teacher can hold multiple
  entitlement records -- one per entitlement type (D or H) per effective
  month. The program enforces the one-record-per-key rule by rejecting
  duplicates on the (teacher, type, effective date) key.
- **TEACHER to TEACHER_EXTENSION**: a teacher has at most one extension
  record; the program tolerates its absence (blank alias name).
- **SCHOOL_USER to TEACHER_ENTITLEMENT**: the creating and updating users are
  stored as user numbers that resolve to names in the school user master;
  the resolution is display-only and tolerates missing users (blank name).

### Key Design Notes

- STCEMT is the only file opened for update; the update statement writes
  only the end date and the three update audit fields.
- The audit pair (created by/date/time, updated by/date/time) follows the
  system-wide pattern of storing the school user number plus name, date and
  time, with names resolved at display time from SCHUSR.
- MENUCTL is opened, record 1 is chained, and the file is closed again -- it
  is a one-record control file.

### Known Gaps and Migration Notes

- STCEMT has no staged DDS; field lengths beyond the key fields are
  Unable to determine from source code.
- The add-record program (STC733) is the only writer of new STCEMT records
  and is Not found in staging; its audit field population (STEECM/STEECD/
  STEECH) is therefore not verifiable.
- When migrating, consider replacing the effective-month key with a true
  date range (start/end) per teacher per entitlement type, and a change
  history table instead of last-update fields.

## 10. Validation Rules

See Business Rules Wiki section 6 and the Decision Logic table in section 6
above. Date and month validation delegates to SGM525, SST510 and DAT506;
date reformatting to DAT507/DAT508.

## 11. Business Objects

- **TeacherEntitlement** -- STCEMT record: teacher, type, effective date,
  end date, creation and update audit pairs.
- **TeacherLookup** -- STCMST existence/active result plus STCMSX alias
  name (display).
- **AuditEntry** -- user number, resolved name, date, time (create and
  update variants).

## 12. Database Analysis

### 12.1 STCEMT (Teacher Entitlement)
Update file, keyed on (teacher number, entitlement type, effective date).
Only record: end date and the three update audit fields are written. No
staged DDS -- fields derived from RPG usage.

### 12.2 STCMST (Teacher Master)
Read-only keyed lookup; existence and active (quit date) checks.

### 12.3 STCMSX (Teacher Master Extension)
Read-only keyed lookup; alias name for display; absence tolerated.

### 12.4 SCHUSR (School User Master)
Read-only keyed lookup; resolves audit user numbers to names; absence
tolerated (blank name).

### 12.5 MENUCTL (Menu Control)
One-record control file for titles; opened, chained, closed.

### 12.x ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ TEACHER_ENTITLEMENT : "has entitlement per type and month"
    TEACHER ||--o| TEACHER_EXTENSION : "extended by"
    SCHOOL_USER }o--o{ TEACHER_ENTITLEMENT : "creates and updates"

    TEACHER {
        number TeacherNumber
        date QuitDate
    }
    TEACHER_EXTENSION {
        number TeacherNumber
        string AliasName
    }
    TEACHER_ENTITLEMENT {
        number TeacherNumber
        char EntitlementType
        date EffectiveDate
        date EndDate
        number CreatedBy
        number UpdatedBy
    }
    SCHOOL_USER {
        number UserNumber
        string UserName
    }
```

## 13. Data Flow

1. User profile -> SGM580 -> user number (controller -> RPG parameter).
2. System date/time (DAT508/DAT507/TIME) -> screen header and update
   audit stamp.
3. User input (SCRN1) -> validation utilities -> error or clean values.
4. Clean key (teacher, type, effective date) -> CHAIN/UPDATR STCEMT.
5. Audit user numbers -> SCHUSR -> names for display.
6. STC501/STC717/STC733 -> teacher number / record location / new record
   (external programs).

## 14. User Interface Analysis

### 14.1 SCRN1 (STC707-1)

| Field | Type | Edit | Note |
|---|---|---|---|
| Teacher# | 5-digit | keyed | write-protect on error 1/2/3 |
| Teacher name | 40-char | display | alias from STCMSX |
| Entitlement Type | 1-char | keyed | hint D=Days, H=Hours; not validated |
| Effective Date | 6-digit YYYYMM | keyed | shown DD/MM/YYYY |

Command keys: Cmd01 Return, Cmd02 Teacher Search, Cmd03 Search Record,
Cmd07 Accept, Cmd09 Add Rec, Roll up (88), Roll down (89).

### 14.2 SCRN2 (STC707-2)

| Field | Type | Edit | Note |
|---|---|---|---|
| Teacher# / name | 5-digit / 40-char | display | |
| Entitlement Type | 1-char | display | (D=Days, H=Hours) |
| Effective YYYYMM | 6-digit | display | with full date |
| End YYYYMM | 6-digit | keyed | only editable field |
| Created By / Name / Date / Time | audit | display | condition N51 |
| Updated By / Name / Date / Time | audit | display | condition N51 |

Command keys: Cmd01 Return, Cmd07 Accept.

## 15. Reports

The PRINT branch would submit SGM532 (SBMPGM); it is unreachable because the
display file defines no CF05, and SGM532 source is Not found. No report is
produced by this module in the current source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

See Appendix A (A.2) and Appendix D for the full inventory. Key callees:
SGM580, STC501, STC717 (Not found), STC733 (Not found), SBMPGM (to
SGM532, unreachable), SGM525, SST510, DAT506, DAT507, DAT508.

### 16.2 Display Files

STC707FM (formats SCRN1, SCRN2). STC501/STC717 use their own display files.

## 17. Error Handling

Eight error messages are defined (one table, 60-character length). Screen 1
errors set indicator 21 (teacher field write-protect) or 23 (effective
month write-protect) and return to SCRN1; Screen 2 end-month errors set
indicators 23/24 and stay on SCRN2. Authority failure ends the program
silently. Note the duplicate check reuses message 8 whose text reads "not
exist" (see Technical Observations).

## 18. Security

- SGM580 SCH-group, level-1, program-STC707 gate (controller).
- The signed-on user number is recorded as the updating user (STEEUM) on
  every update; creation audit (STEECM) is set by the external add program.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[STC707CL] --> A580[SGM580]
    CL --> RPG[STC707]
    RPG --> S501[STC501]
    RPG --> S717[STC717 - Not found]
    RPG --> S733[STC733 - Not found]
    RPG --> SBM[SBMPGM]
    SBM --> R532[SGM532 - Not found, unreachable]
    RPG --> V525[SGM525]
    RPG --> V510[SST510]
    RPG --> D506[DAT506]
    RPG --> D507[DAT507]
    RPG --> D508[DAT508]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC707CL | SGM580 | authority check |
| STC707CL | STC707 | screen program |
| STC707 | STC501 | teacher search |
| STC707 | STC717 | record search (Not found) |
| STC707 | STC733 | add record (Not found) |
| STC707 | SBMPGM -> SGM532 | print (unreachable; Not found) |
| STC707 | SGM525 / SST510 / DAT506 | month/date validation |
| STC707 | DAT507 / DAT508 | date conversion / system date |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    UI[STC707FM screens] --> STC707[STC707 RPG]
    STC707 --> EM[STCEMT]
    STC707 --> TM[STCMST]
    STC707 --> TX[STCMSX]
    STC707 --> SU[SCHUSR]
    STC707 --> MC[MENUCTL]
    CL[STC707CL] --> STC707
```

## 21. Logical Architecture

A one-line CL controller (auth + CALL) in front of a two-screen RPG
workstation program. Record creation is intentionally external (STC733);
this program owns display and the end-month update. Audit fields follow the
system-wide created/updated pair pattern with name resolution at display
time.

## 22. Diagram Index

| # | Name | Section |
|---|---|---|
| 1 | Process Flow | 5.2 |
| 2 | Component Dependency | 20 |
| 3 | Call Hierarchy | 19 |
| 4 | ERD | 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Two screens with a shared main loop; complexity is low to moderate. The
Screen 1 accept path duplicates validation that is partly redundant with
the Screen 2 path (see below).

### 23.2 Notable Patterns
- External search/add programs (STC501/STC717/STC733) keep this program a
  pure display/update module.
- Date values stored as YYYYMMDD numeric, keyed/displayed as YYYYMM or
  DD/MM/YYYY through repeated DAT507 conversions.
- Audit pair pattern (by/date/time x created/updated) with SCHUSR name
  resolution.

### 23.3 Missing Documentation
- STC717, STC733 and SGM532 are Not found in staging.
- No staged DDS for STCEMT; field lengths beyond key fields are inferred.
- The staged STC707.RPG has no D-specification section; local fields (YMD8,
  CMM, EYMC, WEYM, EYMD, KEYCD, FLG, FLG1, ERRFDT, ADDFLG, ERRMSG, CURDTE,
  TTIME) are inferred from usage.
- No menu mapping is present in the staged source.

### 23.4 Commented-out / removed code and defects
- Line 15: `F*PTIONS` file spec commented out (options not read).
- Line 88: fourth STC717 parameter (SDMYX) removed in revision 06014.
- Cmd05 PRINT branch (lines 100-104, 366-369) unreachable -- DSPF has no
  CF05; SBMPGM SGM532 therefore never executes.
- Message 4 (D/H check) is defined but never applied.
- Duplicate check (lines 223-228) displays message 8 whose text reads
  "Teacher Entitlement Record not exist, please check !" -- text does not
  match the condition.
- SCRN2 audit fields use display condition N51; indicator 51 is never
  reset in the RPG (indicators start ON), so the audit block may never be
  displayed.
- Screen 1 Cmd07 accept path: after passing the duplicate check (record does
  not exist), GETREC necessarily misses, SCRN2 opens for a non-existent
  record, and a subsequent Cmd07 would UPDATR a non-existent record (no
  WRITE path exists). Runtime behaviour of this legacy path is Unable to
  determine from source code; the productive route is Cmd03 -> SCRN2 ->
  Cmd07.

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| STC707FM | Available |
| STCEMT | Not found (no staged DDS; file used by program) |
| STCMST | Available |
| STCMSX | Available |
| SCHUSR | Available (CTLSRC) |
| MENUCTL | Available (CTLSRC) |
| OPTIONS | Available (CTLSRC) -- spec commented out, not used |

### A.2 Programs
| Program | Availability |
|---|---|
| STC707CL / STC707 | Available |
| SGM580 | Available (CTLSRC) |
| STC501 | Available (CTLSRC) |
| STC717 | Not found |
| STC733 | Not found |
| SGM532 | Not found (unreachable call) |
| SBMPGM | Available (CTLSRC) |
| SGM525 | Available (CTLSRC) |
| SST510 | Available (CTLSRC) |
| DAT506 / DAT507 / DAT508 | Available (CTLSRC) |

### A.3 Display Files
| File | Availability |
|---|---|
| STC707FM | Available |

### A.4 Printer Files
None used (SGM532 print path unreachable; SGM532 Not found).

### A.5 Summary
- Available: 14 of 17 tracked dependencies.
- Not found: 3 (STC717, STC733, SGM532); STCEMT DDS not staged.

## Appendix B: Source Code Listing

### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| STC707CL.CLP | 30 | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |
| STC707.RPG | 396 | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |
| STC707FM.DSPF | 154 | 01_SOURCE_FILE\STC707_Teacher_Entitlement_Type_Maintenance\ |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification |
| 2.1 | December 2026 | Copy+adapted from S312 into the S401-S450 batch as S421 per S401_S450_DOC_BUILD_INSTRUCTIONS.md section 10.1; added section 9A Embedded ERD |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| STC707CL.CLP | SGM580 | auth | _SUBPROGRAMS |
| STC707CL.CLP | STC707 | screen | module folder |
| STC707.RPG | STC501 | teacher search | _SUBPROGRAMS |
| STC707.RPG | STC717 | record search | Not found |
| STC707.RPG | STC733 | add record | Not found |
| STC707.RPG | SBMPGM (SGM532) | print | CTLSRC / Not found (unreachable) |
| STC707.RPG | SGM525 / SST510 / DAT506 | validation | _SUBPROGRAMS |
| STC707.RPG | DAT507 / DAT508 | date utils | _SUBPROGRAMS |
