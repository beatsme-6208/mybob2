# STC708 -- Maintain Relief Teacher Fee Code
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

STC708 (screen title "Maintain Relief Teacher Fee Code") is the selection
and launching module for relief teacher fee-code maintenance. The user keys
or searches a teacher, a course (by course short name), a course type and
an effective date; the program validates all fields and the existence of
the corresponding fee-code record, then opens the maintenance program
STC709 for that record. The module opens the fee-code file read-only: it
creates, updates and deletes nothing. New records are created from the
fee-code maintenance program (the Add command was removed from this screen
in revision 07104), and printing is a commented-out stub.

### 1.1 Source Files Analyzed

| File | Role | Staged path |
|---|---|---|
| STC708CL.CLP (31 lines) | CL controller: auth, CALL with user number | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |
| STC708.RPG (403 lines) | Selection screen and validation | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |
| STC708FM.DSPF (85 lines) | Single selection screen | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |

### 1.2 Scope

In scope: the selection screen, its validation, the roll/search helpers and
the hand-off to STC709/STC710. Out of scope (source not staged): STC709
(maintenance program), STC710 (record search) and STC671CL (print -- not
called; source Not found).

## 2. Program Overview

### 2.1 STC708CL (CL controller)

Sequence:
1. Retrieve the IBM i user profile.
2. Call SGM580 with group SCH, minimum level 1, user number (returned),
   program name STC708. If the result is not OK, end.
3. CALL STC708 passing the returned user number (&INNBR).

### 2.2 STC708 (RPG selection program)

One screen (SCRN1). Initialisation: clear all selection fields; chain
MENUCTL record 1 (control text); retrieve the screen system date (DATE10)
and time; define the fee-code file key (KEYCDE: teacher, course, type,
effective date).

Main loop (tag START): if the teacher number is zero the name line is
cleared; EXFMT SCRN1 clears indicators 21-27 and the error line.

- Cmd01 (KA): end of program.
- Cmd05 (KE) "Print Listing": the CALL to STC671CL is commented out; the
  branch only returns to the screen. The display file defines no CF05, so
  the branch is unreachable.
- Cmd03 (KC) "Search Tchr Fee Code": EFDTE1 is initialised from the work
  date area; CALL STC710 (teacher, course, type, EFDTE1; the commission
  code parameter is commented out); EFDTE1 (YYYYMMDD) is reformatted to the
  display date; if a teacher was returned (non-zero), go to NEXTRC (open
  STC709); otherwise clear the teacher and return to the screen.
- Cmd04 (KD) "Search Tchr": CALL STC501; the returned teacher number is
  filled in.
- Cmd06 (KF) "Search Course": CALL SGM507 (course code in, course number
  out); when a code is returned, chain the course master under the CRSTBL
  key to display the description.
- Roll-up (88) / roll-down (89): position STCRTF (first record / next
  record after current; end-of-file handled by repositioning to the first
  record or staying at the last), copy the record's teacher, course, type
  and start date (YYYYMMDD -> DD/MM/YYYY via DAT507) to the screen fields,
  the record's course code to the course short name field, then resolve the
  teacher name (subroutine RNAME: CHAIN STCMST, name assembled by SST508),
  the course name (subroutine RCRSE: CHAIN SGMCCT by course number) and the
  course-type description (TBLFLD partition SGUTYP). Control then falls
  through to the standard validation.
- Any other return (including Cmd07 Accept): validation sequence:
  1. Teacher zero -> error 1 (indicator 21).
  2. Teacher exists (CHAIN STCMST); name assembled by SST508; not found ->
     error 2 (indicator 21).
  3. Course short name blank -> error 4 (indicator 22).
  4. Course short name exists (CHAIN SGMCCT CRSTBL); course number and
     description resolved; not found -> error 12 (indicator 22).
  5. Subroutine RCRSE refreshes the course name from the course number.
  6. Course type blank -> error 5 (indicator 23).
  7. Course type exists and is active in the SGUTYP partition (TBLF04;
     "?" first resolves to the TBLF03 default); otherwise error 10
     (indicator 23). The description is displayed.
  8. Effective date zero -> error 6 (indicator 25); invalid date (SGM525)
     -> error 7 (indicator 25).
  9. Effective date converted to YYYYMMDD (DAT507).
  10. The fee-code record must exist (CHAIN STCRTF KEYCDE); not found ->
      error 3 (indicator 21).
  11. If Accept (KG): go to NEXTRC; otherwise return to the screen with the
      validated display values.

NEXTRC (tag): convert the display date to YYYYMMDD; CALL STC709 with
(user number, teacher, course number, course type, EFDTE1, add flag -- the
commission code parameter is commented out and the add flag is always
blank); clear all screen fields; return to the screen.

Subroutines: RNAME (teacher name), RCRSE (course name).

### 2.3 STC708FM (display file)

Single format SCRN1 (24x80): program ID, control text and screen title
"Maintain Relief Teacher Fee Code", system date/time, Teacher Number
(5-digit, keyed), teacher name (display), Course Short Name (8-char, keyed)
with resolved course number (display) and course description (display),
Effective Date (keyed, DD/MM/YYYY), Course Type (1-char, keyed, "?" hint)
with description (display), error line, and the command-key text. Command
keys: CF01 Return, CF03 Search Tchr Fee Code, CF04 Search Tchr, CF06 Search
Course, CF07 Accept, ROLLUP(88), ROLLDOWN(89), KEEP. CF05 and CF09 are not
defined.

## 3. Functional Specification

### 3.1 Selection screen (SCRN1)

The user enters Teacher Number, Course Short Name, Course Type and
Effective Date. Helper keys: Cmd03 searches fee-code records (then opens
maintenance), Cmd04 searches teachers, Cmd06 searches courses, roll keys
page existing records. Cmd07 validates and, when the record exists, opens
the maintenance program STC709.

### 3.2 Record search (Cmd03)

STC710 is called with the current teacher, course, type and effective-date
work area. A found record (teacher returned non-zero) proceeds directly to
STC709; a miss clears the teacher field.

### 3.3 Maintenance hand-off (NEXTRC)

STC709 receives the user number, teacher, course number, course type,
effective date (YYYYMMDD) and a blank add flag. After return, all fields
are cleared for the next selection.

### 3.4 Removed functions

- Add Record (Cmd09) -- removed in 07104; new records come from the
  fee-code maintenance program.
- Print (Cmd05) -- commented stub, no command key; no listing possible.

## 4. Logical Application Structure

```
STC708CL (CL)
  |-- SGM580            authority check (SCH, level 1, STC708)
  |-- STC708 (RPG)
        |-- STC710      fee code record search (Cmd03) (Not found)
        |-- STC709      maintenance program (accept / after search) (Not found)
        |-- STC501      teacher search (Cmd04)
        |-- SGM507      course search (Cmd06)
        |-- SST508      teacher name assembly
        |-- SGM525 / DAT507 / DATE10   date validation and conversion
        |-- TBLF03 / TBLF04            course type table (SGUTYP)
        |-- STCRTF (IF)                read-only: roll + existence check
        |-- STCMST / SGMCCT / TBLFLD / MENUCTL   read-only lookups
        |-- (STC671CL commented out)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user (SGM580, SCH group, level 1) and
calls the selection program with the user number. The screen opens with
the control text and system date. The user may search records (Cmd03 ->
STC710 -> STC709), search teachers (Cmd04 -> STC501), search courses
(Cmd06 -> SGM507 + course master lookup) or page records with the roll
keys. Acceptance validates the teacher (non-zero, exists), the course short
name (non-blank, exists, number and description resolved), the course type
(non-blank, SGUTYP active; "?" = table default), the effective date
(non-blank, valid) and finally the existence of the fee-code record for
the keyed combination. Any failure shows the specific error and returns to
the screen. On success with Accept pressed, the maintenance program
STC709 opens with the validated selection; on return the fields are
cleared.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC708CL starts] --> B[SGM580 SCH level 1 check]
    B --> C{OK}
    C -- No --> Z[End]
    C -- Yes --> D[CALL STC708 with user number]
    D --> E[SCRN1 opens]
    E --> F{Cmd}
    F -- 01 --> Z
    F -- 03 --> G[STC710 search]
    G -- found --> H[NEXTRC - STC709 maintenance]
    G -- miss --> E
    F -- 04 --> I[STC501 teacher search]
    I --> E
    F -- 06 --> J[SGM507 course search + name]
    J --> E
    F -- 88/89 roll --> K[Load record display fields]
    K --> L
    F -- 07 Accept --> L{Validate all fields and record existence}
    L -- Error --> E
    L -- OK not Accept --> E
    L -- OK Accept --> H
    H --> P[Clear fields]
    P --> E
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth not OK | SGM580 result not OK | End program |
| Teacher zero | TCHNUM = 0 | Error 1 |
| Teacher not found | CHAIN STCMST miss | Error 2 |
| Course code blank | CCODE blank | Error 4 |
| Course code not found | CHAIN SGMCCT CRSTBL miss | Error 12 |
| Course type blank | CRSTYP blank | Error 5 |
| Course type invalid/inactive | TBLF04 miss or TBLYN not Y | Error 10 |
| Course type default | CRSTYP = "?" | TBLF03 default substituted |
| Effective date zero | EFFDTE = 0 | Error 6 |
| Effective date invalid | SGM525 flag Y | Error 7 |
| Fee code record missing | CHAIN STCRTF miss | Error 3 |
| Accept pressed | KG set after all checks | NEXTRC -> STC709 |
| Search found record | STC710 returns teacher | NEXTRC -> STC709 |

## 7. State Transitions

- **Screen state**: ENTER -> (validation error) -> ENTER; ENTER -> (accept
  OK) -> MAINTENANCE (STC709) -> CLEARED -> ENTER.
- **Fee code record**: no state changes in this module (file is read-only);
  state changes occur inside STC709 (Not found).

## 8. Business Rules

Full list embedded from the Business Rules Wiki.

- **BR-001 School User Authentication Required** -- SGM580 SCH group, level
  1, program STC708. Source: STC708CL lines 20-23.
- **BR-002 Teacher Number Is Mandatory** -- non-zero; name line cleared
  otherwise. Source: STC708.RPG lines 55-57, 200-204 (ERR,1).
- **BR-003 The Teacher Must Exist** -- STCMST chain; name via SST508.
  Source: lines 206-220 (ERR,2).
- **BR-004 Course Short Name Mandatory and Must Exist** -- ERR,4 / ERR,12;
  number and description resolved. Source: lines 222-237.
- **BR-005 Course Type Mandatory, Table-Checked, "?" Default** -- ERR,5;
  TBLF03/TBLF04 SGUTYP; TBLYN active test -> ERR,10. Source: lines
  241-292.
- **BR-006 Effective Date Mandatory and Valid** -- ERR,6 / SGM525 -> ERR,7.
  Source: lines 294-311.
- **BR-007 Only Existing Records Can Be Maintained** -- CHAIN STCRTF,
  ERR,3; file opened IF (read-only). Source: line 13; lines 320-327.
- **BR-008 Cmd03 Searches Existing Records** -- STC710; found -> STC709.
  Source: lines 73-98.
- **BR-009 Cmd04 Searches Teachers** -- STC501. Source: lines 102-108.
- **BR-010 Cmd06 Searches Courses** -- SGM507 + CRSTBL lookup. Source:
  lines 112-121.
- **BR-011 Accept Opens the Maintenance Program** -- STC709 with 6 params,
  add flag blank; fields cleared after. Source: NEXTRC lines 329-355.
- **BR-012 The Add Command Was Removed** -- 07104; no CF09. Source: lines
  123-134 (commented); DSPF.
- **BR-013 Printing Is a Stub** -- commented CALL, no CF05. Source: lines
  66-69; DSPF.
- **BR-014 Roll-Up/Roll-Down Page Through Records** -- STCRTF position,
  display fields, RNAME/RCRSE, SGUTYP description. Source: lines 136-198.
- **BR-015 The Commission Code Was Retired** -- params/copy commented;
  messages 8/9 orphaned. Source: lines 81, 145, 178, 343; table lines
  399-400.

## 9. User Stories

Full list embedded from the User Stories document.

- **US-001 Secure Access** -- As a school administration user, I want to be
  checked against the School group before use, so only authorised users
  reach fee-code maintenance. Acceptance: SGM580 SCH level 1 called first;
  non-OK terminates; user number forwarded on acceptance. Covers BR-001.
- **US-002 Find the Teacher and the Course** -- As a school administration
  user, I want to use teacher search (Cmd04) and course search (Cmd06)
  instead of typing numbers and codes, so I quickly identify the
  teacher-course combination. Acceptance: both searches fill their fields;
  course number and description resolved; teacher name assembled. Covers
  BR-002, BR-003, BR-009, BR-010.
- **US-003 Find an Existing Fee Code Record** -- As a school
  administration user, I want to search records (Cmd03) or roll through
  them, so I can open any record without typing every field. Acceptance:
  Cmd03 found -> maintenance opens; roll keys display full record values;
  search miss clears the teacher. Covers BR-008, BR-014.
- **US-004 Validate the Selection** -- As a school administration user, I
  want immediate feedback on invalid teacher/course/type/date values, so I
  never open maintenance against invalid data. Acceptance: each invalid
  field shows its specific error and returns to the screen. Covers BR-002,
  BR-003, BR-004, BR-005, BR-006.
- **US-005 Open the Maintenance Screen** -- As a school administration
  user, I want to accept a valid selection and be taken to maintenance for
  that record, so I can maintain the fee code. Acceptance: record must
  exist (else error 3); STC709 receives all parameters with blank add
  flag; fields cleared on return; no add from this screen. Covers BR-007,
  BR-011, BR-012.

## 9A. Embedded ERD (Business View)

Full ERD content embedded from `STC708-ERD.md`.

> **Module:** Maintain Relief Teacher Fee Code (STC708CL / STC708)
> **Physical Files:** STC708FM, STCRTF, STCMST, SGMCCT, SGMCCTL1, TBLFLD, MENUCTL

### Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Relief Teacher Fee Code | STCRTF | STRTC# + STRCRS + STCTYP + STRSDT | The record to be maintained (read-only here) |
| Teacher | STCMST | STCNUM | Validates teacher; name components for display |
| Course | SGMCCT | SGCNUM (default key) / SGCSNM (key CRSTBL) | Resolves course short name to number and description |
| Course (extended) | SGMCCTL1 | (Unable to determine from source code) | Opened by the program, not referenced in visible logic |
| Code Table | TBLFLD | TBLNAM + TBLVAL | Validates course type (partition SGUTYP) |
| Menu Control | MENUCTL | (record 1) | Screen and system titles |

### ERD Diagram (Figure 4)

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ RELIEF_TEACHER_FEE_CODE : "has fee code per course and month"
    COURSE ||--o{ RELIEF_TEACHER_FEE_CODE : "referenced by"
    CODE_TABLE ||--o{ RELIEF_TEACHER_FEE_CODE : "validates course type in"

    TEACHER {
        number TeacherNumber
        string FirstName
        string LastOrMaidenName
    }
    COURSE {
        number CourseNumber
        string CourseShortName
        string CourseDescription
        char RecordStatus
    }
    RELIEF_TEACHER_FEE_CODE {
        number TeacherNumber
        number CourseNumber
        char CourseType
        string CourseCode
        string CommissionCode
        date StartDate
    }
    CODE_TABLE {
        string PartitionName
        string CodeValue
        string Description
        char IsActive
    }
```

Note: STCRTF has no staged DDS; its fields and key are derived from the
RPG usage (key list, roll reads and field copies).

### 9A.1 Relief Teacher Fee Code (STCRTF)

No staged DDS; fields below are those referenced by the RPG program.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| STRTC# | 5 0 (numeric) | Teacher number -- key part 1 |
| STRCRS / STCNUM | 6 0 (numeric) | Course number -- key part 2 (both names are copied to the screen in the two roll paths) |
| STCTYP | 1 (alpha) | Course type -- key part 3 |
| STCCDE | 8 (alpha) | Course (short name) code on the record |
| STRSDT | 8 0 (YYYYMMDD) | Start / effective date -- key part 4 |

The commission-code field of the record is referenced only in commented-out
code (see STC708 Technical Observations).

### 9A.2 Teacher (STCMST)

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- key |
| STFNAM | 12 | First name (surname) |
| STLNAM | 16 | Middle or last name |
| STONAM | 16 | Last or maiden name |

Name components are assembled into the display name by SST508.

### 9A.3 Course (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | 6 0 | Course number -- default key |
| SGBNUM | 3 0 | Course base number |
| SGCDSC | 40 | Course description (displayed) |
| SGCSNM | 8 | Course short name -- key of the CRSTBL key rename |
| SGCTYP | 2 | Course type |
| SGCSTS | 1 | Record status (A=Active, I=Inactive) |

Only the fields relevant to this module are listed; the staged DDS contains
the full course master layout.

### 9A.4 Code Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| TBLNAM | 6 | Partition name (SGUTYP for this module) -- key part 1 |
| TBLVAL | 6 | Code value -- key part 2 |
| TBLDSC | 35 | Description (displayed) |
| TBLYN | 1 | Active flag ("Y" required for a valid type) |

### 9A.5 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40 | System name |
| CTLCTR | 40 | System name centered (screen header) |
| CTLSHT | 10 | Short name |
| CTLSCR | 78 | Screen name / command text line |
| CTLUS1..CTLUS5 | 10 | Fastpath user values |

### Relationship Descriptions

- **TEACHER to RELIEF_TEACHER_FEE_CODE**: one teacher can have fee-code
  records for many courses, course types and effective months; the key
  (teacher, course, type, effective date) must be unique.
- **COURSE to RELIEF_TEACHER_FEE_CODE**: the fee-code record references a
  course by number; the course short name keyed by the user is resolved to
  the course number through the course master.
- **CODE_TABLE to RELIEF_TEACHER_FEE_CODE**: the course type on the record
  is validated against the active values of the SGUTYP partition; the
  default character (question mark) resolves to the partition default.

### Key Design Notes

- STCRTF is opened read-only (IF) by this module; the program never writes
  to it. All updates happen in the maintenance program STC709 (Not found).
- The course master is accessed through two keys: the default key (course
  number) for name display and the CRSTBL key rename (course short name)
  for the user's keyed code.
- MENUCTL is opened, record 1 is chained, and the file is closed again --
  it is a one-record control file.

### Known Gaps and Migration Notes

- STCRTF has no staged DDS; field lengths beyond the key fields are
  Unable to determine from source code.
- SGMCCTL1 is opened but unused in the visible logic; its role is Unable to
  determine from source code.
- When migrating, the read-only selection screen and the STC709 maintenance
  screen should be combined, and the double course master keying simplified
  to a single searchable course field.

## 10. Validation Rules

See Business Rules Wiki section 6 and the Decision Logic table in section 6
above. Date validation delegates to SGM525; date conversion to DAT507;
course type validation to the TBLF03/TBLF04 pair on partition SGUTYP.

## 11. Business Objects

- **FeeCodeSelection** -- teacher, course (code + resolved number), course
  type, effective date (in-program; passed to STC709).
- **FeeCodeRecord** -- STCRTF record (read-only view used for roll and
  existence check).
- **CourseLookup** -- course code -> number + description resolution
  result.

## 12. Database Analysis

### 12.1 STCRTF (Relief Teacher Fee Code)
Read-only keyed file; key (teacher, course, type, effective date). Used for
roll-up/roll-down display and the existence check. No staged DDS -- fields
derived from RPG usage.

### 12.2 STCMST (Teacher Master)
Read-only keyed lookup; existence check and name components (SST508
assembles the display name).

### 12.3 SGMCCT (Course Master)
Read-only, two keys: default (course number) for name display; CRSTBL
(course short name) for the keyed code. Resolves number and description.

### 12.4 SGMCCTL1 (Course Master extended)
Open keyed; not referenced by visible logic.

### 12.5 TBLFLD (Code Table)
Partition SGUTYP: valid course types, default value, active flag.

### 12.6 MENUCTL (Menu Control)
One-record control file for titles; opened, chained, closed.

### 12.x ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER ||--o{ RELIEF_TEACHER_FEE_CODE : "has fee code per course and month"
    COURSE ||--o{ RELIEF_TEACHER_FEE_CODE : "referenced by"
    CODE_TABLE ||--o{ RELIEF_TEACHER_FEE_CODE : "validates course type in"

    TEACHER {
        number TeacherNumber
    }
    COURSE {
        number CourseNumber
        string CourseShortName
        string CourseDescription
    }
    RELIEF_TEACHER_FEE_CODE {
        number TeacherNumber
        number CourseNumber
        char CourseType
        date StartDate
    }
    CODE_TABLE {
        string PartitionName
        string CodeValue
        char IsActive
    }
```

## 13. Data Flow

1. User profile -> SGM580 -> user number (controller -> RPG parameter ->
   STC709 parameter).
2. System date/time (DATE10/TIME) -> screen header.
3. User input (screen) -> validation utilities and lookups -> error or
   clean values.
4. Clean selection -> CHAIN STCRTF (existence) -> STC709 parameters.
5. STC501/SGM507/STC710 -> teacher number / course number / record
   position (external programs).
6. Code table (TBLFLD SGUTYP) -> type description and default.

## 14. User Interface Analysis

Single screen SCRN1 (24x80):

| Field | Type | Edit | Note |
|---|---|---|---|
| Teacher Number | 5-digit | keyed | write-protect on errors 1/2/3 |
| Teacher name | 40-char | display | assembled by SST508 |
| Course Short Name | 8-char | keyed | write-protect on errors 4/12 |
| Course number | 6-digit | display | resolved from code |
| Course description | 40-char | display | pink |
| Course Type | 1-char | keyed | "?" = default; write-protect on errors 5/10 |
| Type description | 35-char | display | blue |
| Effective Date | 8-digit DD/MM/YYYY | keyed | write-protect on errors 6/7 |

Command keys: Cmd01 Return, Cmd03 Search Tchr Fee Code, Cmd04 Search Tchr,
Cmd06 Search Course, Cmd07 Accept, Roll up (88), Roll down (89).

## 15. Reports

None. The Cmd05 print branch is a commented stub (STC671CL not called, no
CF05 command key). No report is produced by this module in the current
source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

See Appendix A (A.2) and Appendix D for the full inventory. Key callees:
SGM580, STC710 (Not found), STC709 (Not found), STC501, SGM507, SST508,
SGM525, DAT507, DATE10, TBLF03, TBLF04; STC671CL (Not found, not called).

### 16.2 Display Files

STC708FM (single format SCRN1). STC501/SGM507/STC710/STC709 use their own
display files.

## 17. Error Handling

Twelve error messages are defined (table at 60 characters, error number at
position 15). Screen errors set field write-protect indicators (21 teacher,
22 course code, 23 course type, 25 effective date) and return to the
screen. Authority failure ends the program silently. Messages 8, 9 and 11
are defined but not referenced by live logic.

## 18. Security

- SGM580 SCH-group, level-1, program-STC708 gate (controller).
- The signed-on user number is forwarded to STC709 on every acceptance so
  that maintenance can record who is acting.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[STC708CL] --> A580[SGM580]
    CL --> RPG[STC708]
    RPG --> S710[STC710 - Not found]
    RPG --> S709[STC709 - Not found]
    RPG --> S501[STC501]
    RPG --> S507[SGM507]
    RPG --> S508[SST508]
    RPG --> V525[SGM525]
    RPG --> D507[DAT507]
    RPG --> D10[DATE10]
    RPG --> T03[TBLF03]
    RPG --> T04[TBLF04]
    RPG --> P671[STC671CL - Not found, not called]
```

| Caller | Callee | Purpose |
|---|---|---|
| STC708CL | SGM580 | authority check |
| STC708CL | STC708 | selection screen |
| STC708 | STC710 | fee code record search (Not found) |
| STC708 | STC709 | maintenance program (Not found) |
| STC708 | STC501 | teacher search |
| STC708 | SGM507 | course search |
| STC708 | SST508 | teacher name assembly |
| STC708 | SGM525 / DAT507 / DATE10 | date validation/conversion |
| STC708 | TBLF03 / TBLF04 | course type table |
| STC708 | STC671CL | print (commented; Not found) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    UI[STC708FM screen] --> STC708[STC708 RPG]
    STC708 --> RTC[STCRTF - read only]
    STC708 --> TM[STCMST]
    STC708 --> CCT[SGMCCT]
    STC708 --> CCE[SGMCCTL1 - unused]
    STC708 --> TFL[TBLFLD SGUTYP]
    STC708 --> MC[MENUCTL]
    CL[STC708CL] --> STC708
```

## 21. Logical Architecture

A one-line CL controller (auth + CALL) in front of a single-screen RPG
selection program. Data changes are deliberately external: this module is
read-only over the fee-code file and hands validated selections to STC709.
The pattern matches the system's "search/launch screen + separate
maintenance program" convention.

## 22. Diagram Index

| # | Name | Section |
|---|---|---|
| 1 | Process Flow | 5.2 |
| 2 | Component Dependency | 20 |
| 3 | Call Hierarchy | 19 |
| 4 | ERD | 12.x |

## 23. Technical Observations

### 23.1 Code Complexity
Single screen with one long validation sequence; complexity is low.
Subroutines isolate the two name lookups.

### 23.2 Notable Patterns
- Selection/launch architecture: the screen validates and delegates all
  changes to a maintenance program.
- Dual-key access to the course master (number and short name) with a KRENAME
  (CRSTBL) for the keyed code.
- Code-table default via "?" plus an active-flag (TBLYN) check on the same
  partition (SGUTYP).
- Roll-up/roll-down with end-of-file repositioning.

### 23.3 Missing Documentation
- STC709, STC710 and STC671CL are Not found in staging.
- No staged DDS for STCRTF; field lengths beyond key usage are inferred.
- The staged STC708.RPG has no D-specification section; local fields are
  inferred from usage.
- No menu mapping is present in the staged source.

### 23.4 Commented-out / removed code and defects
- 07104: Cmd09 Add block removed (lines 123-134); new records via the
  fee-code maintenance program.
- Cmd05 print: CALL STC671CL commented out (line 67); no CF05 in the
  display file -- double dead.
- Commission code retired: STC710/STC709 parameter (lines 81, 343) and the
  record copy (lines 145, 178) commented out; messages 8, 9 and 11
  orphaned.
- SGMCCTL1 opened (line 16) but not referenced in visible logic.
- Roll-up copies STCNUM to the course number while roll-down copies STRCRS
  (lines 143 vs 176) -- two field names used for the same display purpose;
  Unable to determine from source code whether both fields exist in STCRTF
  (no staged DDS).

## Appendix A: Dependency Inventory

### A.1 Database Files
| File | Availability |
|---|---|
| STC708FM | Available |
| STCRTF | Not found (no staged DDS; file used by program) |
| STCMST | Available |
| SGMCCT | Available |
| SGMCCTL1 | Available |
| TBLFLD | Available |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs
| Program | Availability |
|---|---|
| STC708CL / STC708 | Available |
| SGM580 | Available (CTLSRC) |
| STC710 | Not found |
| STC709 | Not found |
| STC501 | Available (CTLSRC) |
| SGM507 | Available (CTLSRC) |
| SST508 | Available (CTLSRC) |
| SGM525 | Available (CTLSRC) |
| DAT507 / DATE10 | Available (CTLSRC) |
| TBLF03 / TBLF04 | Available (MMSRC) |
| STC671CL | Not found (not called -- commented out) |

### A.3 Display Files
| File | Availability |
|---|---|
| STC708FM | Available |

### A.4 Printer Files
None used (print path commented out).

### A.5 Summary
- Available: 16 of 19 tracked dependencies.
- Not found: 3 (STC710, STC709, STC671CL); STCRTF DDS not staged.

## Appendix B: Source Code Listing

### B.1 Source File Index
| File | Lines | Staged path |
|---|---|---|
| STC708CL.CLP | 31 | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |
| STC708.RPG | 403 | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |
| STC708FM.DSPF | 85 | 01_SOURCE_FILE\STC708_Maintain_Relief_Teacher_Fee_Code\ |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification |
| 2.1 | December 2026 | Copy+adapted from S313 into the S401-S450 batch as S422 per S401_S450_DOC_BUILD_INSTRUCTIONS.md section 10.1; added section 9A Embedded ERD |

## Appendix D: Program Call Matrix

| Calling file | CALL target | Purpose | Where staged |
|---|---|---|---|
| STC708CL.CLP | SGM580 | auth | _SUBPROGRAMS |
| STC708CL.CLP | STC708 | screen | module folder |
| STC708.RPG | STC710 | record search | Not found |
| STC708.RPG | STC709 | maintenance | Not found |
| STC708.RPG | STC501 | teacher search | _SUBPROGRAMS |
| STC708.RPG | SGM507 | course search | _SUBPROGRAMS |
| STC708.RPG | SST508 | name assembly | _SUBPROGRAMS |
| STC708.RPG | SGM525 / DAT507 / DATE10 | date utils | _SUBPROGRAMS |
| STC708.RPG | TBLF03 / TBLF04 | code table | MMSRC |
| STC708.RPG | STC671CL (commented) | print | Not found |
