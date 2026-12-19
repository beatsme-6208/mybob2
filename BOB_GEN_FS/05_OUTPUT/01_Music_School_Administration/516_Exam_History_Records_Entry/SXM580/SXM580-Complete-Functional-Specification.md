# SXM580 -- Exam History Records Entry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S516.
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

Exam History Records Entry (module S516, program SXM580CL / SXM580 / SXM580FM) records exam
history for an applicant -- a standard student candidate or a non-standard (non-student)
candidate. The user identifies the candidate (reference number + type, or via the Cmd 02 /
Cmd 03 searches, or Cmd 09 to add a new candidate), then Cmd 07 hands the record to the
companion programs SXM581 (command entry) and SXM582 (the actual history record add). This
program reads only; it writes no database records.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580CL.CLP | 31 | Controller: SGM580 auth, then CALL SXM580 |
| 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580.RPG | 351 | Main program: candidate validation + accept loop |
| 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580FM.DSPF | 70 | Screen SXM580FM (record SCRN1) |

### 1.2 Scope

In scope: candidate identification and validation, type prompt, searches, scroll keys, the
Cmd 07 accept loop delegating to SXM581 / SXM582. Out of scope: SXM581 / SXM582 / SXM524
internals (not staged), SST501 / SST508 / TBLF03 / TBLF04 internals (available utilities).

## 2. Program Overview

### 2.1 SXM580CL.CLP (controller)

Standard parameter set (FLAG, INCNTR, MINLVL=1, NAME, INNBR, CMD, STRNUM, SPELVL, ASUSR,
PRGNM='SXM580', USRLVL, CANCOD). RTVUSRPRF, then CALL SGM580 with ('SCH', user, MINLVL,
INNBR, USRLVL, PRGNM, CANCOD, STRNUM, SPELVL); ends unless CANCOD = 'OK'; otherwise CALL
SXM580 PARM(INNBR).

### 2.2 SXM580.RPG (main program, OPM)

- *ENTRY PLIST receives the user number (INNUMB). Initialises STUDN=0, SNAME blank, TYPE='1'
  (student default), ADDFLG blank.
- Opens: SXM580FM (workstation), MENUCTL, SSTMST (K), SXMCAN (K), TBLFLD (K). Error record
  ERR (message subfile, 60-char text). No update-capable file.
- Initialisation: TYPCDE key ('STTYPE' + TYPE) chained on TBLFLD for the type description;
  CHAIN MENUCTL; CALL DATE10 (screen date); TIME; CALL DAT507 (DMY to YMD) into CURYMD.
- Main loop at tag START: EXFMT SCRN1, clear error line and indicators 21-27, dispatch on
  command keys.
- Subroutines RTRNAM (student name join) and RTRPAY (candidate name join), both via SST508.

### 2.3 SXM580FM.DSPF (screen)

Record SCRN1, 24x80, function keys CF01/CF02/CF03/CF07/CF09, KEEP. Title "SXM580" / "Exam
Candidates History Record Entry". Input fields: Candidate Ref# (STUDN, 8 numeric, suppress
zeros) and Candidate Type (TYPE, 1 char, '?' hint). Display: candidate name (SNAME), type
description (TDESC), system date/time. Help lines: Cmd 01 Return, Cmd 02 Srch Std Candidate,
Cmd 03 Srch Non-Std Candidate, Cmd 07 Accept, Cmd 09 Add Candidate. Note on screen: "(Applicant
Ref# = Student# or Non-Student)". Error line: 60-char red field (ERROR); indicators 21 / 22
highlight the two input fields.

## 3. Functional Specification

### 3.1 Candidate identification

- Cmd 02 (Srch Std Candidate): TYPE='1', STUDN=0, CALL SST501 (Common Student Search). A
  zero return redisplays; otherwise CHAIN SSTMST and join the name (RTRNAM).
- Cmd 03 (Srch Non-Std Candidate): TYPE='0', CALL SXM524 returning candidate # + surname /
  first / other name; a zero return redisplays; otherwise join the name via SST508.
- Cmd 09 (Add Candidate): clear application type (APTYPE), set add flag ADDFLG='A', jump to
  the accept point -- the candidate is treated as a new add.
- Roll-up / roll-down (indicators 88 / 89): first / last record of SSTMST (type '1') or
  SXMCAN (other types), refreshing the reference and name.

### 3.2 Validation (on Enter)

- STUDN = 0: clear name, error 01 "Applicant Ref# cannot be blank !".
- TYPE blank: clear description, error 02 "Applicant Type must not be blank !" (indicator 22).
- TYPE = '?': CALL TBLF03 to prompt a value from the STTYPE table; TYPE := prompted value;
  CALL TBLF04 for the description; if the YN flag is not 'Y' and TYPE is still not '?',
  error 02.
- TYPE not blank: TBLFLD chain refreshes the description; a still-blank TYPE raises error 02.
- TYPE '1': CHAIN SSTMST -- hit joins the name (RTRNAM); miss clears the name and raises
  error 03 "Applicant record not exist, please check !".
- Other TYPE: CHAIN SXMCAN -- hit joins the name (RTRPAY); miss raises error 03.

### 3.3 Accept (Cmd 07) and the SXM581 / SXM582 loop

At the accept point (tag TAG02) the command-key work area is cleared, then at TAG03 the
program calls SXM581 with (user #, candidate ref, type, add flag, application type, command
key). If SXM581 returns 'KA' the screen redisplays. If it returns 'KG' with the add flag set,
the program calls SXM582 with (user #, application-number work area, candidate ref, type,
application type, add flag, second command-key area). A 'KA' return from SXM582 copies its
command key and loops back to TAG03 (further commands); any other return clears the add flag
and redisplays. A zero candidate reference clears the name. The add flag is always cleared
before redisplay.

## 4. Logical Application Structure

- Controller CLP -> single RPG program with one screen, two name-join subroutines, and a
  two-program accept loop (SXM581 -> SXM582).
- Command-key dispatch (01/02/03/07/09) plus scroll keys (88/89).
- Read-only program: all writes happen inside SXM581 / SXM582 (not staged).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP authenticates, then the RPG shows the candidate screen with type defaulting to
student. The user searches (Cmd 02 student / Cmd 03 non-standard), scrolls, or starts an add
(Cmd 09). On Enter the program validates the reference and type (errors 01/02/03), resolves
the name, and -- when Cmd 07 was pressed -- runs the accept loop: SXM581 for command entry
and SXM582 for the history record add, looping while SXM582 keeps returning 'KA'.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM580CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Show candidate screen, type defaults to student]
    C --> D{Command key}
    D -- Cmd01 --> Z
    D -- Cmd02 --> E[Search std student via SST501]
    E --> F{Reference returned}
    F -- zero --> C
    F -- ok --> G[Resolve name from student master]
    D -- Cmd03 --> H[Search non-std candidate via SXM524]
    H --> I{Reference returned}
    I -- zero --> C
    I -- ok --> J[Join name via SST508]
    D -- Cmd09 --> K[Set add flag, clear application type]
    G --> L[Validate reference and type]
    J --> L
    K --> L
    L -- missing --> M[Error 01 or 02 or 03]
    M --> C
    L -- ok --> N{Cmd07 pressed}
    N -- no --> C
    N -- yes --> O[Call SXM581 command entry]
    O --> P{SXM581 returned KG with add flag}
    P -- no --> C
    P -- yes --> Q[Call SXM582 history record add]
    Q --> R{SXM582 returned KA}
    R -- yes --> O
    R -- no --> C
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| CLP auth | CANCOD = 'OK' | else end without opening the screen |
| Candidate type default | TYPE initialised to '1' | student route |
| Type '?' | TYPE = '?' | TBLF03 prompt + TBLF04 description; YN not 'Y' -> error 02 |
| Reference blank | STUDN = 0 | error 01 |
| Type blank | TYPE = blanks | error 02 |
| Type '1' existence | CHAIN SSTMST hit/miss | hit: name join; miss: error 03 |
| Other type existence | CHAIN SXMCAN hit/miss | hit: name join; miss: error 03 |
| Cmd 07 | indicator KG | else redisplay |
| SXM581 return | CMDKEY = 'KA' / 'KG' + add flag | 'KA': redisplay; 'KG'+add: call SXM582 |
| SXM582 return | CKEY = 'KA' | 'KA': loop back to SXM581; else clear add flag, redisplay |

## 7. State Transitions

This program performs no state transitions of its own. The history record lifecycle
(creation and any status changes) happens inside SXM581 / SXM582: "Unable to determine from
source code."

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM580CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM580', and ends unless the cancel code is 'OK'.
Source: SXM580CL.CLP lines 20-23.

### BR-002: The candidate type defaults to student and drives every lookup
The program initialises the candidate type to '1' (student). Type '1' resolves the candidate
against the student master (SSTMST); any other type resolves against the non-student candidate
file (SXMCAN). The type description is read from the field table (key 'STTYPE' + type); a
missing description is left blank.
Source: SXM580.RPG lines 36-50, 246-267.

### BR-003: Candidate name is joined from name components
For students the name is joined by SST508 from the student master's family/last/other name
fields; for non-students from the candidate file's name fields. If the candidate reference
number is zero the displayed name is cleared.
Source: SXM580.RPG subroutines RTRNAM / RTRPAY lines 324-344; lines 312-314.

### BR-004: Reference number and type are mandatory
A blank candidate reference number raises error 01 "Applicant Ref# cannot be blank !". A
blank candidate type raises error 02 "Applicant Type must not be blank !". A reference number
that does not exist in the student master (type '1') or the candidate file (other types)
raises error 03 "Applicant record not exist, please check !".
Source: SXM580.RPG lines 178-190, 239-267; ERR lines 349-351.

### BR-005: Type '?' opens the STTYPE table prompt
When the candidate type is set to '?', the program calls TBLF03 to prompt for a value from
the STTYPE table, then TBLF04 to fetch its description. If the table reports the value not
available (YN flag not 'Y') and the type is still not '?', error 02 is raised.
Source: SXM580.RPG lines 207-227.

### BR-006: Candidate searches by type
Cmd 02 (Srch Std Candidate) sets type '1', clears the reference number and calls SST501
(Common Student Search); a zero return redisplays the screen. Cmd 03 (Srch Non-Std Candidate)
sets type '0' and calls SXM524, which returns the candidate number and name components; the
name is then joined by SST508. A zero return redisplays.
Source: SXM580.RPG lines 78-113.

### BR-007: Cmd 09 starts the add-candidate flow
Cmd 09 (Add Candidate) clears the application type, sets the add flag to 'A' and jumps to the
accept point -- the candidate is treated as a new add rather than a lookup of an existing
record.
Source: SXM580.RPG lines 118-122.

### BR-008: First/last candidate scrolling depends on the type
The roll-up / roll-down keys move the reference number to the first or last record of the
student master (type '1') or of the candidate file (other types), refreshing the name each
time.
Source: SXM580.RPG lines 126-176.

### BR-009: Cmd 07 accept delegates to SXM581 / SXM582
At the accept point the program calls SXM581 with the user number, candidate reference, type,
add flag, application type and a command-key work area. If SXM581 returns command key 'KA'
the screen redisplays; if it returns 'KG' with the add flag set, the program calls SXM582
(the actual history record add) with the same identifiers plus an application-number work
area and a second command-key area. A 'KA' return from SXM582 loops back to SXM581 (further
commands); any other return clears the add flag and redisplays.
Source: SXM580.RPG lines 273-317.

### BR-010: This program writes no records
SXM580 only reads MENUCTL, SSTMST, SXMCAN and TBLFLD; all history record creation is
performed inside SXM581 / SXM582, which are not staged.
Source: SXM580.RPG file table lines 18-22; no UPDATE/WRITE operations in the C-specs.

## 9. User Stories

### US-001 | Record exam history for a standard student candidate

**As a** school examination administrator
**I want to** record exam history for an existing student candidate
**So that** the candidate's examination history is on file for future sittings

Acceptance Criteria:
- The candidate type defaults to '1' (student). With a valid student reference number, the
  student's name is resolved and displayed from the student master.
- Pressing Cmd 07 (Accept) hands the candidate to the history entry flow (SXM581, then
  SXM582 for the actual add); the program itself writes no records.
- A reference number that does not exist in the student master raises error 03 "Applicant
  record not exist, please check !".

Source: SXM580.RPG lines 36-38, 246-256, 273-317; ERR line 351.

### US-002 | Record exam history for a non-standard candidate

**As a** school examination administrator
**I want to** record exam history for a non-student (non-standard) candidate
**So that** external candidates are handled the same way as students

Acceptance Criteria:
- With candidate type other than '1' (e.g. '0'), the reference number is resolved against
  the non-student candidate file and the name is joined from its name components.
- Cmd 03 (Srch Non-Std Candidate) calls the non-standard search (SXM524) and fills the
  reference number and name from its return values.
- A reference number that does not exist in the candidate file raises error 03.

Source: SXM580.RPG lines 95-113, 257-267; ERR line 351.

### US-003 | Add a new candidate from the history screen

**As a** school examination administrator
**I want to** start adding a new candidate directly from this screen
**So that** I do not have to leave the history entry flow for a first-time candidate

Acceptance Criteria:
- Cmd 09 (Add Candidate) clears the application type, sets the add flag to 'A' and jumps to
  the accept point.
- At the accept point the add flag causes the history record add (SXM582) to be invoked
  through the command loop (SXM581).

Source: SXM580.RPG lines 118-122, 273-310.

### US-004 | Search and scroll candidates before recording

**As a** school examination administrator
**I want to** search for a student or non-standard candidate, or scroll through them, before
recording history
**So that** I record history against exactly the right person

Acceptance Criteria:
- Cmd 02 opens the Common Student Search (SST501) and returns a student reference number; a
  zero return simply redisplays the screen.
- The roll-up / roll-down keys move the reference number to the first / last record of the
  student master (type '1') or of the candidate file (other types), refreshing the name.
- Candidate type '?' opens the STTYPE table prompt (TBLF03/TBLF04); a type reported not
  available raises error 02; a blank type or blank reference number raises errors 02 / 01.

Source: SXM580.RPG lines 78-113, 126-176, 178-244.

### US-005 | Be limited by school-user authority

**As a** system security officer
**I want** the history entry function to require the school-user authority check
**So that** only authorised users can record exam history

Acceptance Criteria:
- SXM580CL ends without opening the screen unless SGM580 returns cancel code 'OK' ('SCH'
  check, MINLVL 1, PRGNM 'SXM580').
- The program itself performs no further authority checks; the record-creation companions
  (SXM581 / SXM582) are not staged, so their own authority behaviour is "Unable to determine
  from source code."

Source: SXM580CL.CLP lines 20-23.

## 9A. Embedded ERD (Business View)

> **Module:** Exam History Records Entry (SXM580CL / SXM580) -- S516
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTMST, SXMCAN, TBLFLD, MENUCTL (history record file written by SXM582 -- not staged)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Student Master | SSTMST | Student # | Read (type '1'): existence check + name components |
| Non-Student Candidate | SXMCAN | Candidate # | Read (other types): existence check + name components |
| Exam Candidate History Record | (written by SXM582 -- file not staged) | unknown | The record this module exists to create; no direct access here |
| Field Table | TBLFLD | Table + value | Read: candidate type (STTYPE) descriptions |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CANDIDATE_HISTORY }o--o| STUDENT_MASTER : "type 1 candidate is"
    EXAM_CANDIDATE_HISTORY }o--o| NONSTUDENT_CANDIDATE : "other type candidate is"
    EXAM_CANDIDATE_HISTORY }o--|| CANDIDATE_TYPE : "classified by"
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
    }
    CANDIDATE_TYPE {
        string TypeCode
        string TypeDescription
    }
    EXAM_CANDIDATE_HISTORY {
        string CandidateReference
        string CandidateType
        string ApplicationRecord
    }
```

Note: EXAM_CANDIDATE_HISTORY is drawn as a logical entity -- its physical file is created by
SXM582 (not staged); attributes shown are the identifiers passed by this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | numeric | Student number (candidate reference for type '1') |
| SSFNAM / SSLNAM / SSONAM | char | Family / last / other name components, joined by SST508 for display |

#### 9A.3.2 Non-Student Candidate (SXMCAN)

| Field | Type | Business meaning |
|---|---|---|
| SXNUMB | numeric | Candidate number (reference for non-student types) |
| SXCFNA / SXCLNA / SXCONA | char | Name components, joined by SST508 for display |

Note: the 14 Feb 2011 amendment standardised the address fields in SXMCAN from 30 to 40
characters (program recompiled); the 09 Apr 2007 amendment added new fields to SXMCAN.

#### 9A.3.3 Exam Candidate History Record (logical -- written by SXM582)

| Field | Type | Business meaning |
|---|---|---|
| Candidate reference | numeric | Student # or non-student candidate # (STUDN parameter) |
| Candidate type | char(1) | '1' = student; other values = non-student (TYPE parameter) |
| Add flag / application type | char | Passed to SXM581 / SXM582 (ADDFLG, APTYPE parameters) |

Physical file name, key and full layout: "Unable to determine from source code." (SXM582 not
staged; this program opens no update-capable file.)

#### 9A.3.4 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| FLD1 / FLD2 | char(6) | Key parts: table name ('STTYPE') + type value |
| TBLDSC | char(35) | Type description shown on screen |

#### 9A.3.5 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

### 9A.4 Relationship Descriptions

- An **Exam Candidate History Record** refers to either a **Student Master** entry (type '1')
  or a **Non-Student Candidate** entry (other types); exactly one of the two holds the
  candidate reference.
- The history record's candidate type is described by a **Field Table** (STTYPE) entry.
- This module only reads the two candidate files; the history record is created inside
  SXM582, which is not staged.

### 9A.5 Key Design Notes

- All four files opened here are read-only (K / DISK); no UPDATE or WRITE operation exists
  in the staged program.
- The type '?' prompt (TBLF03) and description lookup (TBLF04) use the STTYPE table; the YN
  flag from TBLF04 gates the value (error 02 when not available).
- SST501 (student search) and SXM524 (non-student search) are the two lookup popups; both
  return a reference number that drives the chained existence check.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Candidate Ref# | Mandatory; must exist in SSTMST (type '1') or SXMCAN (other types) | 01 / 03 |
| Candidate Type | Mandatory; '?' opens STTYPE prompt; value must be available in STTYPE | 02 |
| Cmd 02 / Cmd 03 return | Zero return simply redisplays | n/a |

## 11. Business Objects

- Candidate (student or non-student)
- Exam candidate history record (created by SXM582)
- Candidate type (STTYPE table)

## 12. Database Analysis

### 12.1 SSTMST -- Student Master (K, read-only)
Chained on the student number for the type-'1' existence check; name components
(SSFNAM/SSLNAM/SSONAM) joined by SST508. First/last reads drive the scroll keys.

### 12.2 SXMCAN -- Non-Student Candidate (K, read-only)
Chained on the candidate number for the non-student existence check; name components
(SXCFNA/SXCLNA/SXCONA) joined by SST508. First/last reads drive the scroll keys.

### 12.3 TBLFLD -- Field Table (K, read-only)
Chained on ('STTYPE', type) for the type description; also used with TBLF03 / TBLF04 for the
'?' prompt.

### 12.4 MENUCTL -- Menu Control
Chained once at start-up.

### 12.5 History record file
Written by SXM582 -- not staged; "Unable to determine from source code."

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: candidate reference # + type (typed, searched via SST501 / SXM524, or added via
Cmd 09), signed-on user # (CLP parameter). Processing: validation and name resolution.
Output: delegated record creation via SXM581 / SXM582; error line messages. No reports.

## 14. User Interface Analysis

### 14.1 Screen SXM580FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Candidate Ref# | Input; 8 numeric, suppress zeros; note "(Applicant Ref# = Student# or Non-Student)"; highlighted with indicator 21 on errors |
| Candidate Type | Input; 1 char with '?' hint; highlighted with indicator 22 on errors |
| Candidate name | Display, joined via SST508 |
| Type description | Display from TBLFLD / TBLF04 |
| Error line | 60-char red message line (ERR record) |
| Function keys | Cmd 01 Return, Cmd 02 Srch Std Candidate, Cmd 03 Srch Non-Std Candidate, Cmd 07 Accept, Cmd 09 Add Candidate |

## 15. Reports

None. No printer files are opened.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SGM580 (CLP) | 'SCH', user, MINLVL, user#, level, 'SXM580', cancel code, store#, special level | School user authority check | Available |
| DATE10 / DAT507 | dates | System date / conversion | Available (CTLSRC) |
| SST501 | student # out | Cmd 02 Common Student Search | Available (_SUBPROGRAMS) |
| SXM524 | candidate #, surname 12, first 16, other 16 | Cmd 03 non-standard search | Not found |
| SST508 | name components in, 40-char name out | Name join | Available (_SUBPROGRAMS) |
| TBLF03 / TBLF04 | table name / value / description / YN | STTYPE prompt / description | Available (MMSRC) |
| SXM581 | user #, candidate #, type, add flag, app type, cmd key | Command entry loop | Not found |
| SXM582 | user #, app # (80), candidate #, type, app type, add flag, cmd key | History record add | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SXM580FM | SCRN1 | Main candidate screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (record ERR, message subfile with indicators
1/15/60 on the E-spec); indicators 21 / 22 highlight the reference / type fields. Errors 01
(blank reference), 02 (blank / unavailable type), 03 (record not found). No rollback needed
-- the program writes nothing.

## 18. Security

- CLP gate: SGM580 'SCH', MINLVL 1, PRGNM 'SXM580'.
- No runtime authority checks in this program; the writers (SXM581 / SXM582) are not staged
  and their authority behaviour cannot be examined.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM580CL controller]
    CLP --> AUTH[SGM580 school authority check]
    CLP --> RPG[SXM580 main program]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> S501[SST501 student search]
    RPG --> S524[SXM524 non-std search]
    RPG --> T508[SST508 name join]
    RPG --> TF3[TBLF03 table prompt]
    RPG --> TF4[TBLF04 table description]
    RPG --> X581[SXM581 command entry]
    X581 --> X582[SXM582 history record add]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM580CL | Controller (auth + call) |
| 1 | SXM580 | Candidate validation + accept loop |
| 2 | SXM581, SXM582 | Command entry and record add (not staged) |
| 3 | SST501, SXM524, SST508, TBLF03, TBLF04, DATE10, DAT507 | Utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM580CL] --> RPG[SXM580]
    RPG --> DSPF[SXM580FM screen]
    RPG --> F1[SSTMST student master read-only]
    RPG --> F2[SXMCAN candidate file read-only]
    RPG --> F3[TBLFLD MENUCTL read-only]
    RPG --> C1[SST501 staged]
    RPG --> C2[SXM524 not staged]
    RPG --> C3[SXM581 not staged]
    C3 --> C4[SXM582 not staged]
    RPG --> C5[SST508 TBLF03 TBLF04 DATE10 DAT507]
```

## 21. Logical Architecture

Single-threaded interactive OPM RPG program behind a CLP controller. One workstation file,
four read-only database files, two delegated writer programs (SXM581 / SXM582). No job
queue, no spooled output.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.6 |

## 23. Technical Observations

### 23.1 Code Complexity
Low: one screen, validation cascade, and a two-program accept loop. The trickiest flow is the
SXM581 / SXM582 command-key loop (TAG02 / TAG03) with the add-flag gate.

### 23.2 Notable Patterns
- Named indicator KG = Cmd 07 (family pattern).
- TYPE '?' as the universal table-prompt convention (TBLF03 / TBLF04).
- ERR message subfile pattern (E-spec indicators 1/15/60, MOVELERR,n ERROR).

### 23.3 Missing Documentation
- SXM581, SXM582, SXM524: not staged, no README entries -- behaviours beyond call parameters
  are "Unable to determine from source code."
- The history record's physical file is not referenced; layout unknown.
- Physical definitions of SSTMST / SXMCAN not staged; layouts inferred from usage.

### 23.4 Commented-out / removed code
- None found in the staged SXM580.RPG (no column-7 '-' lines; the only '*' lines are standard
  comment banners).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SSTMST, SXMCAN, TBLFLD, MENUCTL | Read-only; physical definitions not staged |
| (history record file) | Not referenced by this program -- "Unable to determine from source code." |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (_SUBPROGRAMS) |
| DATE10, DAT507 | Available (CTLSRC) |
| SST501, SST508 | Available (_SUBPROGRAMS) |
| TBLF03, TBLF04 | Available (MMSRC) |
| SXM524, SXM581, SXM582 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM580FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

8 callee programs, 4 database files (all read-only), 1 display file. Three dependencies
(SXM524, SXM581, SXM582) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM580CL.CLP | 31 | 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580CL.CLP |
| SXM580.RPG | 351 | 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580.RPG |
| SXM580FM.DSPF | 70 | 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\SXM580FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S477, batch S476-S480) |
| 2.0 | December 2026 | Copied+adapted to S516 (same program SXM580); S-No metadata 477 to 516; section 9A intact |

## Appendix D: Program Call Matrix

### SXM580CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS |
| SXM580 | Start the entry program | Own folder |

### SXM580.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 / DAT507 | Dates | CTLSRC (available) |
| SST501 | Cmd 02 student search | _SUBPROGRAMS |
| SXM524 | Cmd 03 non-standard search | Not found |
| SST508 | Name joins | _SUBPROGRAMS |
| TBLF03 / TBLF04 | STTYPE prompt / description | MMSRC (available) |
| SXM581 | Command entry loop | Not found |
| SXM582 | History record add | Not found |

---
## Provenance

Module S516 documentation: copied+adapted from the S477 set (which was generated fresh from
the staged sources in 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\, batch S476-S480,
agent log 05_OUTPUT\_BUILDLOG_S476_S480.md). S-No metadata updated 477 to 516; key facts
spot-checked against the staged source. Batch log 05_OUTPUT\_BUILDLOG_S516_S520.md.