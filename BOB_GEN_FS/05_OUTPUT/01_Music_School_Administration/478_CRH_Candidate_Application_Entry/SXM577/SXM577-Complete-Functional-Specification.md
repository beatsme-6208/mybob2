# SXM577 -- CRH Candidate Application Entry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S478.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12 |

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

CRH Candidate Application Entry (module S478, program SXM577CL / SXM577 / SXM577FM) lets an
examination administration user maintain examination application records for candidates from
the Crestar Centre or Licencee schools -- the program header notes the 02 Oct 2007 amendment
"To allow Licencee candidate to be maintained here". The user searches an existing
application (Cmd 02), views the subjects taken for an application (Cmd 03), or starts a new
entry (Cmd 09). On the Enter validation path the program requires the Crestar/Licencee gate
(candidate type 'C' or 'L') to pass; Cmd 02 and Cmd 09 jump to the accept point before that
gate. Cmd 07 hands the record to the application entry program SXM578, which performs the
actual entry. This program reads only; it writes no database records.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577CL.CLP | 31 | Controller: SGM580 auth, then CALL SXM577 |
| 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577.RPG | 372 | Main program: application validation + accept |
| 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577FM.DSPF | 67 | Screen SXM577FM (record SCRN1) |

### 1.2 Scope

In scope: application search and existence validation, Crestar/Licencee candidate gate,
subjects-taken view, scroll keys, Cmd 07 accept delegating to SXM578. Out of scope: SXM578 /
SXM579 / SXM537 internals (not staged), SST508 / DATE10 / DAT507 internals (available
utilities).

## 2. Program Overview

### 2.1 SXM577CL.CLP (controller)

Standard parameter set (FLAG, INCNTR, MINLVL=1, NAME, INNBR, CMD, STRNUM, SPELVL, ASUSR,
PRGNM='SXM577', USRLVL, CANCOD). RTVUSRPRF, then CALL SGM580 with ('SCH', user, MINLVL,
INNBR, USRLVL, PRGNM, CANCOD, STRNUM, SPELVL); ends unless CANCOD = 'OK'; otherwise CALL
SXM577 PARM(INNBR).

### 2.2 SXM577.RPG (main program, OPM)

- *ENTRY PLIST receives the user number (INNUMB). Initialises APP#=0, STUDN=0, SNAME/TYPE/
  CTYPE/ADDFLG blank.
- Opens: SXM577FM (workstation), MENUCTL, SSTMST (K), SXMCAN (K), SXMEAP (K), GMGRD (K),
  TBLFLD (K). Error record ERR (message subfile, 60-char text). No update-capable file.
- Initialisation: CHAIN MENUCTL; CALL DATE10 (screen date with century); TIME; CALL DAT507
  (DMY to YMD) into CURYMD.
- Main loop at tag START: EXFMT SCRN1, clear error line and indicators 21-27, dispatch on
  command keys (KA end, KB search, KC subjects taken, KI add, 88/89 scroll), then the Enter
  validation fall-through.
- Subroutines RTRNAM (student name join) and RTRPAY (candidate name join), both via SST508.

### 2.3 SXM577FM.DSPF (screen)

Record SCRN1, 24x80, function keys CF01/CF02/CF03/CF07/CF09, KEEP, MSGLOC(24),
ROLLUP(88)/ROLLDOWN(89). Title "SXM577" / "CRH Exam Candidate Application Entry". Input
field: Exam Application# (APP#, 8 numeric, suppress zeros, highlighted with indicator 21).
Display: candidate type (TYPE), type description (TDESC), candidate name (SNAME), candidate
number (STUDN), system date (SCDATE) / time. Help lines: Cmd 01 Return, Cmd 02 Srch
Application, Cmd 03 View Subject Taken, Cmd 07 Accept, Cmd 09 Add Record. Error line: 60-char
red field (ERROR).

## 3. Functional Specification

### 3.1 Application search (Cmd 02)

Cmd 02 clears the application number and add flag and calls SXM579 (application search). A
zero return redisplays the screen. When the returned application number exists in the exam
application file the candidate number (SXNUMB) and type (SXTYPE) are loaded from it and the
program jumps straight to the accept point; when it does not exist, error 02 "Examination
Application# not exist, please check !" is raised.

### 3.2 View subjects taken (Cmd 03)

Cmd 03 requires an application number (error 01) and an existing application (error 02). It
loads the candidate number, candidate type, exam grade number (SXGRDN), the completed flag
(FLAG = 'C' when the application status SXESTS is 'C'), the candidate name (joined via
SST508 from the student master -- joined unconditionally, see section 23.2), the type
description (field table STTYPE) and the grade name (grade master GMGRD, field SXMGNM), then
calls SXM537 with all eight values (user #, application #, grade name, candidate #, candidate
name, subject category SXSCAT, type description, completed flag) and redisplays.

### 3.3 Add record (Cmd 09)

Cmd 09 sets the add flag to 'A' and jumps to the accept point -- the application is treated
as a new entry rather than a maintenance of an existing one.

### 3.4 Scroll keys

Roll-up / roll-down (indicators 88 / 89) move to the first / last record of the exam
application file (SXMEAP), loading the application #, candidate #, type and name (student
master or candidate file) and the type description. (A previous filter that skipped records
whose type was not 'C' is commented out in the source.)

### 3.5 Validation (on Enter)

- APP# = 0: error 01 "Examination Application# cannot be blank !".
- APP# does not exist in SXMEAP: error 02.
- Exists: candidate number (SXNUMB) and type (SXTYPE) load. Type '1' resolves the name
  against the student master (SSTMST, joined by SST508; a miss leaves the name blank). Any
  other type resolves against the non-student candidate file (SXMCAN, joined by SST508) and
  also captures the candidate type SXNTYP into the gate work field (a miss leaves the name
  blank).
- Type description from the field table (key 'STTYPE' + type); a missing description is left
  blank.
- Crestar/Licencee gate: the gate work field must be 'C' or 'L', otherwise error 03
  "Candidate not from Crestar Ctr/Licencee, not allow to maintain!". The work field is only
  set on the non-student path, so a student (type '1') application leaves it blank and is
  also rejected on this path.

### 3.6 Accept (Cmd 07) and delegation to SXM578

When Cmd 07 was pressed the program calls SXM578 with (user #, application #, candidate #,
type, add flag) -- SXM578 performs the actual application entry/update. After the call the
screen fields are refreshed: a zero candidate number clears name/type/description; type '1'
re-resolves the name from the student master; type 'O' re-resolves it from the candidate
file; the type description is refreshed from the field table. The add flag and gate work
field are cleared and the screen redisplays.

## 4. Logical Application Structure

- Controller CLP -> single RPG program with one screen, two name-join subroutines, and one
  delegated writer program (SXM578).
- Command-key dispatch (01/02/03/07/09) plus scroll keys (88/89) plus the Enter validation
  fall-through.
- Read-only program: all writes happen inside SXM578 (not staged).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP authenticates, then the RPG shows the application screen. The user searches (Cmd 02,
straight to the accept point when found), views subjects taken (Cmd 03), scrolls, or starts
an add (Cmd 09). On Enter the program validates the application number and existence
(errors 01/02), resolves the candidate and name, and applies the Crestar/Licencee gate
(error 03). Cmd 07 then calls SXM578 for the actual entry and redisplays.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM577CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show application screen]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search application via SXM579]
    E --> F{Application exists}
    F -- no --> G[Error 02 not exist]
    G --> C
    F -- yes --> H[Load candidate and type, go to accept point]
    D -- Cmd03 --> I{Application exists}
    I -- no --> G
    I -- yes --> J[Load grade, name, completed flag, call SXM537 view subjects taken]
    J --> C
    D -- Cmd09 --> K[Set add flag, go to accept point]
    D -- Enter --> L{App number and candidate checks}
    L -- blank app --> M[Error 01]
    L -- app missing --> G
    L -- gate not C or L --> N[Error 03 not Crestar or Licencee]
    M --> C
    N --> C
    L -- ok, no Cmd07 --> C
    D -- Cmd07 Accept --> O[Call SXM578 application entry]
    O --> P[Refresh display, clear add flag]
    P --> C
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| CLP auth | CANCOD = 'OK' | else end without opening the screen |
| Cmd 02 return | APP# = 0 | redisplay |
| Cmd 02 / Enter existence | CHAIN SXMEAP: N-indicator branch = record found | found: load candidate; not found: error 02 |
| Candidate resolution | TYPE = '1' | student master name join; else candidate file join + gate work field |
| Crestar/Licencee gate | gate work field = 'C' or 'L' (Enter path only) | else error 03 |
| Cmd 07 | indicator KG | else redisplay |
| SXM578 refresh | TYPE = '1' / 'O' after call | name re-resolved from the matching file |

## 7. State Transitions

This program performs no state transitions of its own. The application record lifecycle
(creation and any status changes) happens inside SXM578: "Unable to determine from source
code."

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM577CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM577', and ends unless the cancel code is 'OK'.
Source: SXM577CL.CLP lines 20-23.

### BR-002: Only Crestar and Licencee candidates may be maintained here
On the Enter validation path the candidate's type is read from the non-student candidate file
(SXNTYP) into the candidate-type work field, and any value other than 'C' (Crestar) or 'L'
(Licencee) raises error 03 "Candidate not from Crestar Ctr/Licencee, not allow to maintain!".
The work field is only set on the non-student path, so a student (type '1') application leaves
it blank and is also rejected by this check; the Cmd 02 search and Cmd 09 add paths jump to
the accept point before the gate and are not subject to it. The 02 Oct 2007 amendment added
the Licencee allowance.
Source: SXM577.RPG lines 261-268, 290-295; ERR line 372; header amendment 02 Oct 2007.

### BR-003: Application search (Cmd 02)
Cmd 02 clears the application number and add flag and calls SXM579 (application search). A
zero return redisplays. When the returned application number exists in the exam application
file the candidate number and type are loaded from it and the program jumps to the accept
point; when it does not exist, error 02 "Examination Application# not exist, please check !"
is raised.
Source: SXM577.RPG lines 76-100.

### BR-004: View subjects taken (Cmd 03)
Cmd 03 requires an application number (error 01) and an existing application (error 02). It
loads the candidate number, candidate type, exam grade number, the completed flag (FLAG = 'C'
when the application status SXESTS is 'C'), the candidate name (joined by SST508 from the
student master), the type description (field table) and the grade name (grade master GMGRD,
field SXMGNM), then calls SXM537 with all of these to show the subjects taken, and
redisplays.
Source: SXM577.RPG lines 105-161.

### BR-005: Add record (Cmd 09)
Cmd 09 sets the add flag to 'A' and jumps to the accept point -- the application is treated
as a new entry rather than a maintenance of an existing one.
Source: SXM577.RPG lines 165-168.

### BR-006: Application existence and candidate resolution
On Enter the application number is mandatory (error 01); the application must exist in the
exam application file (error 02 otherwise). Its candidate number and type are loaded; type
'1' candidates resolve their name against the student master (SSTMST, joined by SST508), any
other type against the non-student candidate file (SXMCAN, joined by SST508) -- and for
non-students the candidate type SXNTYP is also captured for the Crestar/Licencee check. A
missing name record leaves the displayed name blank.
Source: SXM577.RPG lines 244-288.

### BR-007: First/last application scrolling
The roll-up / roll-down keys move to the first / last record of the exam application file
(SXMEAP), loading the application #, candidate #, type and name (student or non-student) and
the type description. (A previous filter that skipped records whose type was not 'C' is
commented out in the source.)
Source: SXM577.RPG lines 170-240; commented lines 177-179, 213-215.

### BR-008: Cmd 07 accept delegates to SXM578
At the accept point the program calls SXM578 with the user number, application #, candidate
#, type and add flag -- SXM578 performs the actual application entry/update. After the call
the screen fields are refreshed (name re-resolved for type '1' from the student master and
for type 'O' from the candidate file, description from the field table), the add flag and
gate work field are cleared, and the screen redisplays.
Source: SXM577.RPG lines 301-338.

### BR-009: This program writes no records
SXM577 only reads MENUCTL, SSTMST, SXMCAN, SXMEAP, GMGRD and TBLFLD; all application
maintenance is delegated to SXM578 (not staged).
Source: SXM577.RPG file table lines 23-29; no UPDATE/WRITE operations in the C-specs.

## 9. User Stories

### US-001 | Maintain an examination application for a Crestar / Licencee candidate

**As a** school examination administrator
**I want to** enter or maintain an examination application for a candidate from the Crestar
Centre or a Licencee school
**So that** their exam application is recorded in the same system as in-house candidates

Acceptance Criteria:
- Cmd 02 searches for an existing application (SXM579); when found, the candidate number and
  type load from it and the program moves to the accept point.
- Cmd 09 (Add Record) sets the add flag and starts a new entry at the accept point.
- Cmd 07 (Accept) calls SXM578 with the user number, application #, candidate #, type and add
  flag; the program then refreshes the display and clears the add flag. The program itself
  writes no records -- SXM578 performs the entry.

Source: SXM577.RPG lines 76-100, 165-168, 301-338.

### US-002 | Be restricted to Crestar and Licencee candidates

**As a** examination data controller
**I want** this screen to reject candidates who are not from the Crestar Centre or a
Licencee school
**So that** in-house and other candidates are maintained through their proper channels

Acceptance Criteria:
- For non-student candidates the candidate type (SXNTYP from the candidate file) must be 'C'
  (Crestar) or 'L' (Licencee); anything else raises error 03 "Candidate not from Crestar
  Ctr/Licencee, not allow to maintain!".
- The gate runs on the Enter validation path only. The gate work field is set from SXNTYP
  only for non-student candidates, so a student (type '1') application leaves it blank and
  is also rejected with error 03 on that path. The Cmd 02 search and Cmd 09 add paths jump
  to the accept point before the gate and are not subject to it.

Source: SXM577.RPG lines 256-268, 290-295; ERR line 372.

### US-003 | Search, scroll and view subjects taken

**As a** school examination administrator
**I want to** search for an application, scroll through applications, and view the subjects
taken for one
**So that** I maintain exactly the right application

Acceptance Criteria:
- Cmd 02 (Srch Application) opens the application search; a zero return redisplays; a
  missing application raises error 02 "Examination Application# not exist, please check !".
- A blank application number raises error 01 "Examination Application# cannot be blank !".
- Cmd 03 (View Subject Taken) loads the candidate, grade name (grade master), completed flag
  ('C' when the application status is completed) and type description, then calls SXM537 to
  display the subjects taken.
- The roll-up / roll-down keys move to the first / last application record, loading the
  candidate and type information.

Source: SXM577.RPG lines 76-100, 105-161, 170-240, 244-288.

### US-004 | Be limited by school-user authority

**As a** system security officer
**I want** the application entry function to require the school-user authority check
**So that** only authorised users can maintain applications

Acceptance Criteria:
- SXM577CL ends without opening the screen unless SGM580 returns cancel code 'OK' ('SCH'
  check, MINLVL 1, PRGNM 'SXM577').
- The program itself performs no further authority checks; the writer (SXM578) is not
  staged, so its authority behaviour is "Unable to determine from source code."

Source: SXM577CL.CLP lines 20-23.

## 9A. Embedded ERD (Business View)

> **Module:** CRH Candidate Application Entry (SXM577CL / SXM577) -- S478
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD, MENUCTL (application writes done by SXM578 -- not staged)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAP | Application # | Read: existence check, candidate # / type / grade / status load (writes via SXM578) |
| Student Master | SSTMST | Student # | Read: name for type-'1' candidates |
| Non-Student Candidate | SXMCAN | Candidate # | Read: name + candidate type (SXNTYP: 'C' Crestar / 'L' Licencee) for other candidates |
| Grade Master | GMGRD | Grade # | Read: grade name for the subjects-taken view |
| Field Table | TBLFLD | Table + value | Read: candidate type (STTYPE) descriptions |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION }o--o| STUDENT_MASTER : "type 1 candidate is"
    EXAM_APPLICATION }o--|| NONSTUDENT_CANDIDATE : "other type candidate is"
    EXAM_APPLICATION }o--|| GRADE_MASTER : "for grade"
    EXAM_APPLICATION }o--|| CANDIDATE_TYPE : "classified by"
    EXAM_APPLICATION {
        string ApplicationNumber
        string CandidateNumber
        string CandidateType
        string Status
        string GradeNumber
    }
    STUDENT_MASTER {
        string StudentNumber
        string FamilyName
        string LastName
        string OtherName
    }
    NONSTUDENT_CANDIDATE {
        string CandidateNumber
        string FirstNameComponent
        string LastNameComponent
        string OtherNameComponent
        string CrestarLicenceeType
    }
    GRADE_MASTER {
        string GradeNumber
        string GradeName
    }
    CANDIDATE_TYPE {
        string TypeCode
        string TypeDescription
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| SXEAP# | numeric | Examination Application # (the module's key input) |
| SXNUMB | numeric | Candidate number (student # or non-student candidate #) |
| SXTYPE | char(1) | Candidate type ('1' = student, other = non-student; 'O' handled after SXM578) |
| SXESTS | char(1) | Application status ('C' = completed -- drives the subjects-taken flag) |
| SXGRDN | numeric | Exam grade number |
| SXSCAT | char | Subject category, passed to the subjects-taken view |

The application record itself is written by SXM578 (not staged); this program reads only.

#### 9A.3.2 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | numeric | Student number |
| SSFNAM / SSLNAM / SSONAM | char | Name components, joined by SST508 for display |

#### 9A.3.3 Non-Student Candidate (SXMCAN)

| Field | Type | Business meaning |
|---|---|---|
| SXNUMB | numeric | Candidate number |
| SXCFNA / SXCLNA / SXCONA | char | Name components, joined by SST508 for display |
| SXNTYP | char(1) | Crestar/Licencee candidate type: 'C' = Crestar Centre, 'L' = Licencee; any other value -- including the blank left by the student path -- is rejected with error 03 on the Enter validation path |

Note: the 14 Feb 2011 amendment standardised the address fields in SXMCAN from 30 to 40
characters (program recompiled); the 09 Apr 2007 amendment added new fields to SXMCAN.

#### 9A.3.4 Grade Master (GMGRD)

| Field | Type | Business meaning |
|---|---|---|
| (grade #) | numeric | Exam grade number (keyed from the application's SXGRDN) |
| SXMGNM | char(8) | Grade name shown on the subjects-taken screen |

#### 9A.3.5 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| FLD1 / FLD2 | char(6) | Key parts: table name ('STTYPE') + type value |
| TBLDSC | char(40) | Type description shown on screen |

#### 9A.3.6 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

### 9A.4 Relationship Descriptions

- An **Exam Application** belongs to one candidate: a **Student Master** entry (type '1') or
  a **Non-Student Candidate** entry (other types).
- An **Exam Application** references one **Grade Master** entry (the exam grade) and is
  classified by a candidate **type** described in the **Field Table** (STTYPE).
- The Crestar/Licencee gate reads the candidate type from the **Non-Student Candidate**.

### 9A.5 Key Design Notes

- All six files opened here are read-only (K / DISK); no UPDATE or WRITE operation exists in
  the staged program. Application writes are delegated to SXM578.
- The subjects-taken view (Cmd 03) passes eight parameters to SXM537: user #, application #,
  grade name, candidate #, candidate name, subject category, type description and the
  completed flag ('C' when SXESTS = 'C').
- The scroll keys first/last the application file directly (READ / READPS over SXMEAP).

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Examination Application# | Mandatory; must exist in SXMEAP | 01 / 02 |
| Candidate gate work field | Must be 'C' (Crestar) or 'L' (Licencee) on the Enter path; blank (student path) also fails | 03 |
| Cmd 02 return | Zero application # simply redisplays | n/a |

## 11. Business Objects

- Exam application (Crestar / Licencee candidate)
- Candidate (student or non-student)
- Subjects taken (view via SXM537)
- Candidate type (STTYPE table)

## 12. Database Analysis

### 12.1 SXMEAP -- Exam Application (K, read-only)
Chained on the application number for existence checks (Cmd 02, Cmd 03, Enter path); loaded
for candidate # / type / grade / status / subject category. First/last reads drive the scroll
keys.

### 12.2 SSTMST -- Student Master (K, read-only)
Chained on the student number for the type-'1' name join (SST508). Also chained
unconditionally in the Cmd 03 flow (see section 23.2).

### 12.3 SXMCAN -- Non-Student Candidate (K, read-only)
Chained on the candidate number for other-type name joins (SST508) and to capture SXNTYP for
the Crestar/Licencee gate.

### 12.4 GMGRD -- Grade Master (K, read-only)
Chained on the exam grade number (from SXGRDN) for the grade name (SXMGNM) used by the
subjects-taken view.

### 12.5 TBLFLD -- Field Table (K, read-only)
Chained on ('STTYPE', type) for the type description.

### 12.6 MENUCTL -- Menu Control
Chained once at start-up.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: application # (typed, searched via SXM579, or new via Cmd 09), signed-on user # (CLP
parameter). Processing: existence validation, candidate resolution, Crestar/Licencee gate.
Output: delegated record entry via SXM578; subjects-taken view via SXM537; error line
messages. No reports.

## 14. User Interface Analysis

### 14.1 Screen SXM577FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Exam Application# | Input; 8 numeric, suppress zeros; highlighted with indicator 21 on errors |
| Candidate Type | Display (1 char, turquoise) |
| Type description | Display (40 char, blue) from TBLFLD |
| Candidate Name | Display (40 char, pink), joined via SST508 |
| Candidate # | Display (8 numeric, suppress zeros) |
| Date / Time | Display, system date (with century) and time |
| Error line | 60-char red message line (ERR record) |
| Function keys | Cmd 01 Return, Cmd 02 Srch Application, Cmd 03 View Subject Taken, Cmd 07 Accept, Cmd 09 Add Record |

## 15. Reports

None. No printer files are opened.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SGM580 (CLP) | 'SCH', user, MINLVL, user#, level, 'SXM577', cancel code, store#, special level | School user authority check | Available |
| DATE10 / DAT507 | dates | System date / conversion | Available (CTLSRC) |
| SXM579 | application # in/out | Cmd 02 application search | Not found |
| SXM537 | user #, app #, grade name, candidate #, candidate name, subject category, type description, completed flag | Cmd 03 subjects-taken view | Not found |
| SST508 | name components in, 40-char name out | Name join | Available (_SUBPROGRAMS) |
| SXM578 | user #, app #, candidate #, type, add flag | Application entry / update (Cmd 07) | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SXM577FM | SCRN1 | Main application screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (record ERR, message subfile with indicators
1/15/60 on the E-spec); indicator 21 highlights the application number field. Errors 01
(blank application #), 02 (application not found), 03 (candidate not from Crestar
Centre/Licencee). No rollback needed -- the program writes nothing.

## 18. Security

- CLP gate: SGM580 'SCH', MINLVL 1, PRGNM 'SXM577'.
- Business gate: Crestar/Licencee candidate check (error 03) -- Enter validation path only
  (see BR-002).
- No runtime authority checks in this program; the writer (SXM578) is not staged and its
  authority behaviour cannot be examined.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM577CL controller]
    CLP --> AUTH[SGM580 school authority check]
    CLP --> RPG[SXM577 main program]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> X579[SXM579 application search]
    RPG --> X537[SXM537 view subjects taken]
    RPG --> T508[SST508 name join]
    RPG --> X578[SXM578 application entry]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM577CL | Controller (auth + call) |
| 1 | SXM577 | Application validation + accept |
| 2 | SXM578, SXM579, SXM537 | Entry writer, search popup, subjects view (not staged) |
| 3 | SST508, DATE10, DAT507 | Utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM577CL] --> RPG[SXM577]
    RPG --> DSPF[SXM577FM screen]
    RPG --> F1[SXMEAP application read-only]
    RPG --> F2[SSTMST student master read-only]
    RPG --> F3[SXMCAN candidate read-only]
    RPG --> F4[GMGRD TBLFLD MENUCTL read-only]
    RPG --> C1[SXM579 not staged]
    RPG --> C2[SXM537 not staged]
    RPG --> C3[SXM578 not staged]
    RPG --> C4[SST508 staged]
```

## 21. Logical Architecture

Single-threaded interactive OPM RPG program behind a CLP controller. One workstation file,
six read-only database files, three delegated programs (SXM578 / SXM579 / SXM537). No job
queue, no spooled output.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.7 |

## 23. Technical Observations

### 23.1 Code Complexity
Low to moderate: one screen, an Enter validation cascade with a work-field gate, and a
subjects-taken parameter build. The trickiest flow is the Cmd 02 path that jumps straight to
the accept point, bypassing the gate.

### 23.2 Notable Patterns
- Named indicator KG = Cmd 07 (family pattern; the source comment at the accept point reads
  "Cmd 07 - Accept Records").
- Indicator convention: after CHAIN the FOUND path is the N-indicator branch and the
  plain-indicator branch is the not-found path -- consistent across this program family.
- The Cmd 03 flow joins the candidate name from the STUDENT master unconditionally
  (lines 130-131), regardless of candidate type -- for non-student candidates the name
  passed to SXM537 may be blank/stale. Documented verbatim; flagged for review.
- After SXM578 returns, type 'O' is handled specially (line 321), suggesting SXM578 may
  normalise the stored type to 'O'.
- SXM578 is called with no return parameters; no return value handling exists.

### 23.3 Missing Documentation
- SXM578, SXM579, SXM537: not staged, no README entries -- behaviours beyond call parameters
  are "Unable to determine from source code."
- The Crestar/Licencee gate asymmetry (Enter path rejects student candidates via blank gate
  work field; Cmd 02 / Cmd 09 bypass the gate) is documented verbatim.
- Physical file definitions for the SX*/GM* files not staged; layouts inferred from usage.

### 23.4 Commented-out / removed code
- Scroll-key filter "SXTYPE IFNE 'C' -> GOTO AGAIND/AGAINU" commented out in both scroll
  branches (lines 177-179, 213-215). Noted per Modification History convention.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD, MENUCTL | Read-only; physical definitions not staged |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (_SUBPROGRAMS) |
| DATE10, DAT507 | Available (CTLSRC) |
| SST508 | Available (_SUBPROGRAMS) |
| SXM578, SXM579, SXM537 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM577FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

6 callee programs, 6 database files (all read-only), 1 display file. Three dependencies
(SXM578, SXM579, SXM537) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM577CL.CLP | 31 | 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577CL.CLP |
| SXM577.RPG | 372 | 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577.RPG |
| SXM577FM.DSPF | 67 | 01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\SXM577FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S478, batch S476-S480) |

## Appendix D: Program Call Matrix

### SXM577CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS |
| SXM577 | Start the entry program | Own folder |

### SXM577.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 / DAT507 | Dates | CTLSRC (available) |
| SXM579 | Cmd 02 application search | Not found |
| SXM537 | Cmd 03 subjects-taken view | Not found |
| SST508 | Name joins | _SUBPROGRAMS |
| SXM578 | Cmd 07 application entry | Not found |

---
## Provenance

Module S478 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SXM577CL_CRH_Candidate_Application_Entry\ (batch S476-S480, agent log
05_OUTPUT\_BUILDLOG_S476_S480.md).