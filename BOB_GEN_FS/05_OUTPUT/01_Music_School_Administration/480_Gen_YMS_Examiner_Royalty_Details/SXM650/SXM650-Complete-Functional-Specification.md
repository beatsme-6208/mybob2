# SXM650 -- Gen YMS Examiner Royalty Details
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S480.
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

Gen YMS Examiner Royalty Details (module S480, program SXM650CL / SXM650 / SXM650FM, created
08 Oct 2015 by TAYLH -- "Yamaha Req: Examiner Payment/Royalty Generation") lets an
examination administration user generate examiner payment/royalty records for completed exam
schedule batches. The user enters an Exam Code and an Exam Period (YYYYMM); the program
builds a subfile of eligible schedule batches -- completed headers (status 'C') whose date
month matches the period, at YMS schools the user may access -- each showing the batch
number, school centre short name, exam date and candidate count. Rows are marked 'X' to
select (Cmd 06 selects all) or 'I' to view detail; Cmd 07 calls SXM649 once per selected
batch to perform the actual royalty generation. This program reads only; it writes no
database records.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650CL.CLP | 22 | Controller: SGM580 auth, then CALL SXM650 (no params) |
| 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650.RPG | 364 | Main program: list build + selection + accept |
| 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650FM.DSPF | 108 | Screens SXM650FM (records SCRN1/SCRN2/SCRN3) |

### 1.2 Scope

In scope: exam code/period validation, the eligibility gates for the selection list, row
selection codes ('X' / 'I'), Cmd 06 select-all, Cmd 07 delegation to SXM649. Out of scope:
SXM649 / SXM671 / SXM505 internals (not staged), SGM580 / SGM525 / SGM527 / DATE10 / DAT506
/ DAT507 internals (available utilities).

## 2. Program Overview

### 2.1 SXM650CL.CLP (controller)

Standard parameter set (MINLVL=1, INNBR, STRNUM, SPELVL, ASUSR, PRGNM='SXM650', USRLVL,
CANCOD). RTVUSRPRF, then CALL SGM580 with ('SCH', user, MINLVL, INNBR, USRLVL, PRGNM,
CANCOD, STRNUM, SPELVL); ends unless CANCOD = 'OK'; otherwise CALL SXM650 -- with NO
parameters (the RPG reads the user id from the job's SDS).

### 2.2 SXM650.RPG (main program, OPM)

- No *ENTRY PLIST; the signed-on user id is read from SDS (positions 254-263).
- Opens: SXM650FM (workstation, KINFDS INFDS, RRN KSFILE SCRN2), SXMSDHL2 (K), SXMSDD (K),
  GMEXML1 (K), TBLSTR (K), TBLSTX (K), SXMEAP (K), SXMEPR (K), MENUCTL (UC), MENUPRF (K,
  26098 amendment). Error record ERR (message subfile, 60-char text). No update-capable
  file.
- Start-up: CHAIN + CLOSE MENUCTL; CHAIN MENUPRF by user id (97): found -> INUSR# = MENUSR,
  not found -> INUSR# = 0; CALL DATE10 (screen date); CALL DAT507 (DMY to YMD) into CURDTE.
- KEPR KLIST = (YXSFID, YXSSTR, SXSBCH) for the SXMEPR key; KEYFDS KLIST (TBLNAM, TBLVAL)
  declared. PERIOD=0, EXAM blank.
- Main loop at tag START: WRITESCRN3 (help/control record), EXFMT SCRN1, clear error line
  and indicators 21-23, SFSTRT = subfile load count.
- Subroutines NEWOPT (reset and reload the subfile) and LDSFLE (load one page: eligibility
  gates + candidate count + WRITESCRN2 per qualifying batch).

### 2.3 SXM650FM.DSPF (screens)

Record SCRN1 (control, SFLCTL SCRN2, SFLSIZ 12, SFLPAG 11, SFLRCDNBR SFSTRT, SFLDSP on
N50/51, SFLCLR on 50), record SCRN2 (subfile row: Sel input + Batch / Centre / Exam date /
Candidates display + hidden examiner/facility/school/date fields), record SCRN3 (help
lines). Function keys CF01/CF03/CF04/CF05/CF06/CF07, CHANGE(02), ROLLUP(03) on N55, KEEP,
BLINK, OVERLAY. Title "SXM650" / "Examiner Payment/Royalty Generation". Inputs: Exam Code
(EXAM, 8 char, indicator 21) and Exam Period (PERIOD, 6 numeric YYYYMM, '( YYYYMM )' hint,
indicator 22). Display: exam name (ENAME), subfile columns "Sel / Batch / School /
Examination / Number Of Candidates". Help lines: Cmd 01 Return, Cmd 03 Srch Exam, Cmd 06
Select All, Cmd 07 Accept, "Select with an 'X'", "View Detail = 'I'". Error line: 60-char
red field (ERROR).

## 3. Functional Specification

### 3.1 Exam code search (Cmd 03)

Cmd 03 calls SXM505 (exam search) returning the exam code. A blank return redisplays. When
the code exists in the exam master (GMEXML1) the exam number (SXMNUM) and name (SXMNAM)
load and the list is rebuilt (NEWOPT). When it does not exist the program does not error:
it reloads the list with the previous exam number/name (documented verbatim, section 23.2).

### 3.2 Select all (Cmd 06)

Cmd 06 loops relative records 1..SAVRRN of subfile SCRN2 and marks every existing row with
'X' (SEL).

### 3.3 Validation (on Enter)

- EXAM blank: error 01 "Exam Code must not be blanks." (indicator 21).
- EXAM not in GMEXML1: error 02 "Exam Code does not exist." (indicator 21).
- PERIOD = 0: error 03 "Exam Period must not be blank." (indicator 22).
- Period date build: PERIOD (YYYYMM) + day '01' converted YMD->DMY via DAT507; SGM525 checks
  the date -- 'Y' raises error 04 "Exam Period not valid. !" (indicator 22).
- DAT506 checks the year range and supplies its own error text (indicator 22 on failure).
- Indicator 02 (CHANGE -- a search field was edited): rebuild the list (NEWOPT).
- Subfile empty (N51): error 06 "No Records available for select, please check.".

### 3.4 Row selection processing

Each subfile row is read (READC until end): a SEL value other than 'X', 'I' or blank raises
error 05 "Please key in X=SELECT and I=VIEW Detail only." (indicator 23). A row marked 'I'
calls SXM671 with the row's batch number (detail view), clears the row's SEL and redisplays.

### 3.5 Accept (Cmd 07) and delegation to SXM649

When Cmd 07 was pressed the program loops relative records 1..SAVRRN; for each row marked
'X' it calls SXM649 with (facility id, school number, examiner number, exam period, batch
number) -- SXM649 performs the actual examiner payment/royalty generation. The list is then
rebuilt (NEWOPT -- clearing selections) and redisplayed.

### 3.6 List build (NEWOPT / LDSFLE)

SETLL SXMSDHL2 by the exam number; reset RRN/SAVRRN; clear the subfile. For each header in
the exam-number group:
1. Header status SXSSTS must be 'C' (completed/confirmed), else skip.
2. First 6 characters of the schedule date (SXSDTE, YYYYMMDD) must equal the entered period,
   else skip.
3. The school (SXSSTR) must exist in the YMS school table (TBLSTX), else skip ("only select
   YMS schools").
4. If the school's active-school flag (STBSCI) is 'Y', CALL SGM527 (user number INUSR#,
   school); a result other than 'Y' skips the batch.
5. Centre short name (STSHRT) from TBLSTR; facility-id work field set to 0 when the school
   exists in TBLSTR (blank centre when it does not).
6. Exam result check: SETLL + READE SXMEPR on the key (facility id, school, batch); a record
   with a status other than 'V' skips the header (an empty group lets the header proceed --
   section 23.2).
7. Candidate count: READE SXMSDD per batch; count details with SXDSTS = 'C' whose application
   (SXMEAP via SXDAP#) has SXESTS = 'C'.
8. Only when the count is greater than zero: set indicator 51 (list has data), increment RRN,
   clear SEL, WRITESCRN2 (batch, examiner number, date converted to DDMMYYYY, centre, count).
Finally SFSTRT = 1 and SAVRRN = RRN.

## 4. Logical Application Structure

- Controller CLP -> single RPG program with a 3-record display file, two list-build
  subroutines, and one delegated writer program (SXM649).
- Command-key dispatch (01/03/06/07) plus CHANGE(02) and the Enter validation fall-through.
- Read-only program: all royalty writes happen inside SXM649 (not staged).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP authenticates, the RPG resolves the signed-on user number from MENUPRF, and shows
the selection screen. The user types (or searches via Cmd 03) an exam code and period; on
Enter the program validates them, rebuilds the subfile of eligible batches (five eligibility
gates plus the candidate-count gate), and processes row codes: invalid codes raise error 05,
'I' rows open the detail view (SXM671), 'X' rows are selections. Cmd 06 marks all rows.
Cmd 07 calls SXM649 once per 'X' row, then rebuilds the list.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM650CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Resolve user number from MENUPRF]
    C --> D[Show selection screen]
    D --> E{Command key}
    E -- Cmd01 --> Z
    E -- Cmd03 --> F[Search exam code via SXM505]
    F --> G{Exam code found in GMEXML1}
    G -- yes --> H[Load exam number and name, rebuild list]
    G -- blank or miss --> D
    H --> D
    E -- Cmd06 --> I[Mark all loaded rows with X]
    I --> D
    E -- Enter --> J{Exam code and period valid}
    J -- invalid --> K[Error 01 to 04]
    K --> D
    J -- empty list --> L[Error 06 no records]
    L --> D
    J -- ok --> M{Row selection codes}
    M -- invalid code --> N[Error 05 select or I only]
    N --> D
    M -- row marked I --> O[Call SXM671 view batch detail]
    O --> D
    M -- ok --> P{Cmd07 pressed}
    P -- no --> D
    P -- yes --> Q[For each row marked X call SXM649 royalty generation]
    Q --> R[Rebuild list and clear selections]
    R --> D
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| CLP auth | CANCOD = 'OK' | else end without opening the screen |
| User resolution | CHAIN MENUPRF by user id | found: user number = MENUSR; miss: 0 |
| Cmd 03 return | EXAM blank / GMEXML1 hit | blank: redisplay; hit: load number/name + rebuild |
| Exam code | CHAIN GMEXML1: N-indicator = found | miss: error 02 |
| Exam period | PERIOD = 0 / SGM525 / DAT506 | errors 03 / 04 / DAT506 text |
| Header eligibility | SXSSTS = 'C' AND date month = period | else skip |
| School eligibility | TBLSTX found; STBSCI = 'Y' -> SGM527 = 'Y' | else skip |
| Result check | READE SXMEPR: non-'V' record | skip header (empty group proceeds) |
| Candidate count | SXDSTS = 'C' AND SXESTS = 'C' | count > 0 -> list row |
| Row code | SEL in blank / 'X' / 'I' | else error 05; 'I' -> SXM671 |
| Cmd 07 | indicator KG | else redisplay; 'X' rows -> SXM649 |

## 7. State Transitions

This program performs no state transitions of its own. The royalty/payment record lifecycle
(creation and any status changes) happens inside SXM649: "Unable to determine from source
code."

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM650CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM650', and ends unless the cancel code is 'OK'.
Source: SXM650CL.CLP lines 16-19.

### BR-002: The signed-on user is resolved to a user number
At start-up the program reads the signed-on user id from the job (SDS), chains the Menu User
Profile file (MENUPRF) and loads the user number (MENUSR); if no profile record exists the
user number is set to zero. This number is used for the per-school access checks below.
Source: SXM650.RPG lines 24-25, 44-46 (26098 amendment).

### BR-003: Exam Code and Exam Period are mandatory and validated
On Enter the Exam Code must not be blank (error 01 "Exam Code must not be blanks.") and must
exist in the exam master (error 02 "Exam Code does not exist."); the Exam Period must not be
blank (error 03 "Exam Period must not be blank."), must build a valid date (checked by SGM525,
error 04 "Exam Period not valid. !") and must be inside the allowed year range (checked by
DAT506, which supplies its own error text).
Source: SXM650.RPG lines 115-174; ERR lines 359-364.

### BR-004: The selection list is built from completed schedule headers
For the entered exam code, the program reads the exam schedule header file (keyed by exam
number) and keeps only headers whose status (SXSSTS) is 'C' (completed/confirmed) and whose
schedule date month (first 6 characters of SXSDTE, YYYYMM) equals the entered Exam Period.
Source: SXM650.RPG subroutine LDSFLE lines 266-277.

### BR-005: Only YMS schools the user may access are listed
A header's school (SXSSTR) must exist in the YMS school table (TBLSTX); schools absent from
that table are skipped ("only select YMS schools"). Where the school's active-school flag
(STBSCI) is 'Y', the program calls SGM527 (school access authority check) with the user
number and the school number; a result other than 'Y' skips the batch. The school centre
short name (STSHRT from the school table TBLSTR) is shown; a school absent from TBLSTR
leaves the centre column blank.
Source: SXM650.RPG lines 279-300 (26098 amendment); README entry for SST632 (TBLSTX active-
school flag + SGM527 auth pattern).

### BR-006: A batch needs exam-result records and completed candidates to be listed
For each qualifying header the program reads the exam result file (SXMEPR, keyed by facility
id + school + batch): if any result record has a status other than 'V', the header is
skipped. It then counts the batch's schedule details (SXMSDD) whose status (SXDSTS) is 'C'
and whose application (SXMEAP, keyed by the detail's application number) has status
(SXESTS) 'C'; only batches with a count greater than zero appear in the subfile.
Source: SXM650.RPG lines 302-347.

### BR-007: Row selection codes
Each subfile row's Sel field accepts 'X' (select for royalty generation) or 'I' (view detail
only); any other non-blank value raises error 05 "Please key in X=SELECT and I=VIEW Detail
only." (indicator 23 highlights the Sel column). Cmd 06 (Select All) marks every loaded row
with 'X'. A row marked 'I' on Enter calls SXM671 with the row's batch number (detail view)
and redisplays.
Source: SXM650.RPG lines 103-111, 195-215; ERR line 363.

### BR-008: Cmd 07 generates royalty per selected batch
When Cmd 07 (Accept) is pressed the program loops over the loaded subfile rows and, for each
row marked 'X', calls SXM649 with the facility id, school number, examiner number (SXEXMN),
exam period and batch number -- SXM649 performs the actual examiner payment/royalty
generation. The list is then rebuilt and redisplayed.
Source: SXM650.RPG lines 220-236.

### BR-009: Empty selection list
If the subfile holds no rows when Enter is pressed, error 06 "No Records available for
select, please check." is raised and the screen redisplays.
Source: SXM650.RPG lines 187-190; ERR line 364.

### BR-010: This program writes no records
SXM650 only reads MENUCTL, MENUPRF, SXMSDHL2, SXMSDD, GMEXML1, TBLSTR, TBLSTX, SXMEAP and
SXMEPR; all royalty/payment generation is delegated to SXM649 (not staged).
Source: SXM650.RPG file table lines 7-17; no UPDATE/WRITE database operations in the
C-specs.

## 9. User Stories

### US-001 | Build the royalty selection list for an exam code and period

**As a** school examination administrator
**I want to** enter an exam code and period and get the list of batches eligible for examiner
royalty generation
**So that** I can see exactly which batches will be paid before committing

Acceptance Criteria:
- Exam Code must not be blank (error 01 "Exam Code must not be blanks.") and must exist in
  the exam master (error 02 "Exam Code does not exist."); the exam name is displayed next to
  the code.
- Exam Period (YYYYMM) must not be blank (error 03), must build a valid date (SGM525, error
  04 "Exam Period not valid. !") and must be within the allowed year range (DAT506 supplies
  its own error text).
- The list contains only schedule batches whose header status is 'C' (completed/confirmed)
  and whose schedule date month matches the period, whose school exists in the YMS school
  table, and -- where the school's active-school flag is 'Y' -- that the signed-on user is
  authorised for that school (SGM527).
- Each listed batch must have exam-result records without a non-'V' status and at least one
  completed candidate (schedule detail status 'C' with application status 'C'); the Number Of
  Candidates column shows that count.
- An empty list raises error 06 "No Records available for select, please check.".

Source: SXM650.RPG lines 115-190, 245-353; ERR lines 359-364.

### US-002 | Search an exam code from the screen

**As a** school examination administrator
**I want to** search for the exam code (Cmd 03) instead of typing it
**So that** I avoid keying errors on the 8-character code

Acceptance Criteria:
- Cmd 03 (Srch Exam) opens the exam search (SXM505) and returns the exam code; a blank return
  simply redisplays.
- When the code exists in the exam master the exam number and name load and the list is
  rebuilt for it.
- Known gap: when the searched code does NOT exist in the exam master the program neither
  errors nor clears -- it reloads the list with the previous exam number/name (lines 92-99).

Source: SXM650.RPG lines 84-100.

### US-003 | Select batches and generate examiner royalty

**As a** school examination administrator
**I want to** mark batches with 'X' (or Cmd 06 Select All) and accept, or view a batch
detail with 'I'
**So that** examiner payment/royalty records are generated only for the batches I chose

Acceptance Criteria:
- The Sel column accepts 'X' (select) or 'I' (view detail only); any other non-blank value
  raises error 05 "Please key in X=SELECT and I=VIEW Detail only." with the Sel column
  highlighted.
- Cmd 06 (Select All) marks every loaded row with 'X'.
- A row marked 'I' on Enter calls the batch detail view (SXM671) with the row's batch number
  and redisplays.
- Cmd 07 (Accept) calls the royalty generation program (SXM649) once per row marked 'X',
  passing facility id, school number, examiner number, exam period and batch number; the list
  is then rebuilt and redisplayed.
- This program writes no records itself; SXM649 performs the actual generation.

Source: SXM650.RPG lines 103-111, 195-236.

### US-004 | Be limited by school-user and school access authority

**As a** system security officer
**I want** the royalty generation function to require the school-user authority check and to
respect per-school access authority
**So that** only authorised users can generate royalties, and only for schools they may
access

Acceptance Criteria:
- SXM650CL ends without opening the screen unless SGM580 returns cancel code 'OK' ('SCH'
  check, MINLVL 1, PRGNM 'SXM650').
- At start-up the signed-on user id is resolved to a user number via the Menu User Profile
  file (MENUPRF); schools flagged STBSCI = 'Y' in the YMS school table require SGM527 to
  return 'Y' for that user, otherwise the batch is not listed.
- The royalty writer (SXM649) is not staged, so its own authority behaviour is "Unable to
  determine from source code."

Source: SXM650CL.CLP lines 16-19; SXM650.RPG lines 24-25, 44-46, 279-300 (26098 amendment).

## 9A. Embedded ERD (Business View)

> **Module:** Gen YMS Examiner Royalty Details (SXM650CL / SXM650) -- S480
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** GMEXML1, SXMSDHL2, SXMEPR, SXMSDD, SXMEAP, TBLSTR, TBLSTX, MENUCTL, MENUPRF (royalty records written by SXM649 -- not staged)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Master | GMEXML1 | Exam # | Read: exam code validation + number/name load |
| Exam Schedule Header | SXMSDHL2 | Exam # | Read: batch headers for the selection list (status 'C', date month = period) |
| Exam Result | SXMEPR | Facility + School + Batch | Read: result status check (skip header on non-'V') |
| Exam Schedule Detail | SXMSDD | Batch # | Read: candidate details (status 'C') for the candidate count |
| Exam Application | SXMEAP | Application # | Read: application status 'C' required for a candidate to count |
| School | TBLSTR / TBLSTX | School # | Read: centre short name; YMS registration + active-school flag |
| Menu User Profile | MENUPRF | User id | Read: signed-on user id to user number |
| Examiner Royalty Record | (written by SXM649 -- file not staged) | unknown | The record this module exists to generate; no direct access here |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "for exam code"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL : "held at school"
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_RESULT : "batch results"
    EXAM_SCHEDULE_HEADER ||--o{ SCHEDULE_DETAIL : "batch details"
    SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "candidate applied via"
    EXAM_RESULT }o--|| EXAM_SCHEDULE_HEADER : "keyed by batch"
    MENU_USER_PROFILE }o--o| SCHOOL : "authorises school access"
    EXAMINER_ROYALTY_RECORD }o--|| EXAM_SCHEDULE_HEADER : "generated for batch"
    EXAM_MASTER {
        string ExamNumber
        string ExamName
    }
    EXAM_SCHEDULE_HEADER {
        string ExamNumber
        string BatchNumber
        string SchoolNumber
        string ScheduleDate
        string HeaderStatus
        string ExaminerNumber
    }
    EXAM_RESULT {
        string FacilityId
        string SchoolNumber
        string BatchNumber
        string ResultStatus
    }
    SCHEDULE_DETAIL {
        string BatchNumber
        string ApplicationNumber
        string DetailStatus
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string ApplicationStatus
    }
    SCHOOL {
        string SchoolNumber
        string CentreShortName
        string ActiveSchoolFlag
    }
    MENU_USER_PROFILE {
        string UserId
        string UserNumber
    }
    EXAMINER_ROYALTY_RECORD {
        string BatchNumber
        string SchoolNumber
        string ExaminerNumber
        string ExamPeriod
    }
```

Note: EXAMINER_ROYALTY_RECORD is drawn as a logical entity -- its physical file is written by
SXM649 (not staged); attributes shown are the identifiers passed by this module.

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Master (GMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SXMNUM | numeric | Exam number (the Exam Code input) |
| SXMNAM | char | Exam name, displayed next to the code |

#### 9A.3.2 Exam Schedule Header (SXMSDHL2)

| Field | Type | Business meaning |
|---|---|---|
| (exam #) | numeric | Key path: read sequentially per exam number |
| SXSBCH | numeric | Schedule batch number (selection key per row) |
| SXSSTR | numeric | School number |
| SXSDTE | date | Schedule date (YYYYMMDD; first 6 chars must equal the Exam Period) |
| SXSSTS | char(1) | Header status ('C' = completed/confirmed -- required) |
| SXEXMN | numeric | Examiner number (passed to the royalty generation) |

#### 9A.3.3 Exam Result (SXMEPR)

| Field | Type | Business meaning |
|---|---|---|
| (facility id + school + batch) | composite | Key: facility id (set to 0), school number, batch number |
| SXPSTS | char(1) | Result status; a record with a status other than 'V' skips the header |

#### 9A.3.4 Exam Schedule Detail (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric | Batch number (read sequentially per batch) |
| SXDSTS | char(1) | Detail status ('C' = completed -- required to count a candidate) |
| SXDAP# | numeric | Application number (chains the exam application) |

#### 9A.3.5 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| (application #) | numeric | Keyed from the detail's SXDAP# |
| SXESTS | char(1) | Application status ('C' = completed -- required to count a candidate) |

#### 9A.3.6 School (TBLSTR / TBLSTX)

| Field | Type | Business meaning |
|---|---|---|
| (school #) | numeric | Key: SXSSTR from the schedule header |
| STBSCI (TBLSTX) | char(1) | Active-school flag; 'Y' triggers the SGM527 access check |
| STSHRT (TBLSTR) | char(8) | Centre short name shown in the School column |

#### 9A.3.7 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| (user id) | char(10) | Key: signed-on user id from the job (SDS) |
| MENUSR | -- | User number used for the SGM527 access check |

#### 9A.3.8 Examiner Royalty Record (logical -- written by SXM649)

| Field | Type | Business meaning |
|---|---|---|
| Facility id / school / examiner / period / batch | mixed | Parameters passed per selected row |

Physical file name, key and full layout: "Unable to determine from source code." (SXM649 not
staged; this program opens no update-capable file.)

#### 9A.3.9 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

### 9A.4 Relationship Descriptions

- An **Exam Schedule Header** belongs to one **Exam Master** entry (exam code) and one
  **School** entry (the school hosting the batch).
- Each header owns its **Exam Result** group and its **Exam Schedule Detail** rows (both
  keyed by the batch).
- A **Schedule Detail** row refers to one **Exam Application** (the candidate's application).
- A **Menu User Profile** authorises a user for a school (SGM527 gate on flagged schools).
- An **Examiner Royalty Record** is generated per selected header/batch by SXM649.

### 9A.5 Key Design Notes

- All nine files opened here are read-only; no UPDATE or WRITE database operation exists in
  the staged program (the only writes are to the display subfile).
- The selection list rebuild (NEWOPT / LDSFLE) re-reads the whole exam-number group on every
  reload, applying all five eligibility gates (header status, period match, YMS school, user
  access, result status) plus the candidate-count gate.
- SXMEPR is keyed (facility id + school + batch); the facility id component is set to 0 when
  the school exists in TBLSTR.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Signed-on user | SGM580 'SCH' check must return OK (CLP) | silent end |
| Exam Code | Mandatory; must exist in GMEXML1 | 01 / 02 |
| Exam Period | Mandatory; valid date (SGM525); within year range (DAT506) | 03 / 04 / DAT506 text |
| Sel column per row | Blank, 'X' or 'I' only | 05 |
| Selection list | Must hold at least one row | 06 |

## 11. Business Objects

- Exam schedule batch (selection row)
- Examiner payment/royalty record (created by SXM649)
- Candidate (completed application per batch)
- School (YMS-registered, access-checked)

## 12. Database Analysis

### 12.1 GMEXML1 -- Exam Master (K, read-only)
Chained on the exam code for validation (Enter path) and for the number/name load (Cmd 03
and Enter path).

### 12.2 SXMSDHL2 -- Exam Schedule Header (K, read-only)
SETLL + READE per exam number; the source of every list row (batch, school, date, examiner).

### 12.3 SXMEPR -- Exam Result (K, read-only)
SETLL + READE on the composite key (facility id, school, batch); non-'V' status skips the
header.

### 12.4 SXMSDD -- Exam Schedule Detail (K, read-only)
READE per batch; counts completed details (SXDSTS = 'C') whose application is completed.

### 12.5 SXMEAP -- Exam Application (K, read-only)
Chained on the detail's application number; SXESTS = 'C' required for the count.

### 12.6 TBLSTR / TBLSTX -- School (K, read-only)
TBLSTX: YMS school registration + active-school flag (STBSCI). TBLSTR: centre short name
(STSHRT).

### 12.7 MENUPRF -- Menu User Profile (K, read-only, 26098 amendment)
Chained on the signed-on user id; MENUSR becomes the user number for SGM527.

### 12.8 MENUCTL -- Menu Control
Chained and closed once at start-up.

### 12.9 Royalty record file
Written by SXM649 -- not staged; "Unable to determine from source code."

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: exam code + exam period (typed or searched via SXM505), signed-on user id (SDS).
Processing: validation, eligibility filtering, candidate counting, row-code handling.
Output: delegated royalty generation via SXM649 per selected batch; detail view via SXM671;
error line messages. No reports.

## 14. User Interface Analysis

### 14.1 Screen SXM650FM / SCRN1 + SCRN2 + SCRN3

| Field (business term) | Behaviour |
|---|---|
| Exam Code | Input; 8 char; highlighted with indicator 21 on errors |
| Exam Period | Input; 6 numeric (YYYYMM), '( YYYYMM )' hint; indicator 22 |
| Exam name | Display (40 char, pink), from GMEXML1 |
| Sel | Subfile input; 'X' select / 'I' view; indicator 23 on errors |
| Batch | Subfile display (8 numeric, suppress zeros, pink) |
| School | Subfile display (8 char, centre short name) |
| Examination | Subfile display (exam date DDMMYYYY, blue) |
| Number Of Candidates | Subfile display (4 numeric, yellow) |
| Error line | 60-char red message line (ERR record) |
| Function keys | Cmd 01 Return, Cmd 03 Srch Exam, Cmd 06 Select All, Cmd 07 Accept (+ CF04/CF05 defined but unhandled) |

## 15. Reports

None. No printer files are opened.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SGM580 (CLP) | 'SCH', user, MINLVL, user#, level, 'SXM650', cancel code, store#, special level | School user authority check | Available |
| DATE10 / DAT507 | dates | System date / conversion | Available (CTLSRC) |
| DAT506 | date, error flag, error text | Exam period year-range check | Available (_SUBPROGRAMS) |
| SXM505 | exam code out | Cmd 03 exam code search | Not found |
| SGM525 | date (DMY), error flag | Exam period date validity | Available (_SUBPROGRAMS) |
| SGM527 | user #, school #, result flag | School access authority check | Available (_SUBPROGRAMS) |
| SXM671 | batch # | Row detail view ('I' rows) | Not found |
| SXM649 | facility id, school #, examiner #, period, batch # | Examiner payment/royalty generation | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SXM650FM | SCRN1 (control), SCRN2 (subfile), SCRN3 (help) | Main selection screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (record ERR, message subfile with indicators
1/15/60 on the E-spec); indicators 21 / 22 / 23 highlight the exam code / period / Sel
fields. Errors 01 (blank exam code), 02 (exam code does not exist), 03 (blank period), 04
(period not valid), 05 (invalid Sel code), 06 (no records available). DAT506 supplies its
own year-range error text. No rollback needed -- the program writes nothing.

## 18. Security

- CLP gate: SGM580 'SCH', MINLVL 1, PRGNM 'SXM650'.
- Per-batch: schools flagged STBSCI = 'Y' in TBLSTX require the SGM527 school access check
  for the signed-on user (number resolved via MENUPRF).
- No runtime authority checks in this program beyond the above; the writer (SXM649) is not
  staged and its authority behaviour cannot be examined.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM650CL controller]
    CLP --> AUTH[SGM580 school authority check]
    CLP --> RPG[SXM650 main program]
    RPG --> D10[DATE10]
    RPG --> D507[DAT507]
    RPG --> D506[DAT506 year range]
    RPG --> X505[SXM505 exam search]
    RPG --> G525[SGM525 date validity]
    RPG --> G527[SGM527 school access]
    RPG --> X671[SXM671 row detail view]
    RPG --> X649[SXM649 royalty generation]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM650CL | Controller (auth + call) |
| 1 | SXM650 | List build + selection + accept |
| 2 | SXM649, SXM671, SXM505 | Royalty writer, detail view, exam search (not staged) |
| 3 | SGM525, SGM527, DATE10, DAT506, DAT507 | Utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM650CL] --> RPG[SXM650]
    RPG --> DSPF[SXM650FM screens]
    RPG --> F1[GMEXML1 exam master read-only]
    RPG --> F2[SXMSDHL2 SXMEPR SXMSDD SXMEAP read-only]
    RPG --> F3[TBLSTR TBLSTX MENUPRF MENUCTL read-only]
    RPG --> C1[SXM505 not staged]
    RPG --> C2[SXM671 not staged]
    RPG --> C3[SXM649 not staged]
    RPG --> C4[SGM525 SGM527 DAT506 staged]
```

## 21. Logical Architecture

Single-threaded interactive OPM RPG program behind a CLP controller. One workstation file
(3 records incl. subfile), nine read-only database files, three delegated programs (SXM649 /
SXM671 / SXM505). No job queue, no spooled output.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.10 |

## 23. Technical Observations

### 23.1 Code Complexity
Moderate: the LDSFLE list-build subroutine applies five eligibility gates plus a candidate
count per header, all inside nested READE loops. The Cmd 07 accept loop re-walks the
subfile by relative record number.

### 23.2 Notable Patterns
- Named indicator KG = Cmd 07 (family pattern).
- Indicator convention: after CHAIN / READE the FOUND path is the N-indicator branch and the
  plain-indicator branch is the not-found / end-of-file path -- consistent across this
  program family.
- Cmd 03 miss keeps stale values: when the searched exam code is not in GMEXML1 the program
  does not error or clear -- EXAMNO/ENAME keep their previous values and NEWOPT reloads the
  list with them (lines 92-99). Documented verbatim; flagged for review.
- SXMEPR status loop: a header is skipped only when a record with a status other than 'V'
  is read; the loop continues past 'V' records and an empty result group lets the header
  proceed (lines 302-309). Documented verbatim; flagged for review.
- The facility-id key component (YXSFID) is set to 0 when the school exists in TBLSTR, and
  the centre column is blank when it does not (lines 292-296) -- the YXSFID/YXSSTR values
  are not reset in that miss case.
- Function keys CF04 / CF05 are defined on the DSPF but have no handling in the program.
- The "26098" amendment markers (MENUPRF user resolution, SGM527 access-check block) have no
  explanatory header comment.
- No *ENTRY PLIST: the program takes no parameters and reads the user id from SDS.

### 23.3 Missing Documentation
- SXM649, SXM671, SXM505: not staged, no README entries -- behaviours beyond call parameters
  are "Unable to determine from source code."
- The royalty record's physical file is not referenced; layout unknown.
- Physical definitions of the SX*/GM*/TBL* files not staged; layouts inferred from usage.

### 23.4 Commented-out / removed code
- None found in the staged SXM650.RPG (no column-7 '-' lines; the only '*' lines are standard
  comment banners).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| GMEXML1, SXMSDHL2, SXMEPR, SXMSDD, SXMEAP, TBLSTR, TBLSTX, MENUPRF, MENUCTL | Read-only; physical definitions not staged |
| (royalty record file) | Not referenced by this program -- "Unable to determine from source code." |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (_SUBPROGRAMS) |
| DATE10, DAT507 | Available (CTLSRC) |
| DAT506, SGM525, SGM527 | Available (_SUBPROGRAMS) |
| SXM505, SXM671, SXM649 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM650FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

8 callee programs, 9 database files (all read-only), 1 display file. Three dependencies
(SXM505, SXM671, SXM649) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM650CL.CLP | 22 | 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650CL.CLP |
| SXM650.RPG | 364 | 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650.RPG |
| SXM650FM.DSPF | 108 | 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\SXM650FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S480, batch S476-S480) |

## Appendix D: Program Call Matrix

### SXM650CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS |
| SXM650 | Start the royalty selection program | Own folder |

### SXM650.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 / DAT507 | Dates | CTLSRC (available) |
| DAT506 | Period year-range check | _SUBPROGRAMS (available) |
| SXM505 | Cmd 03 exam search | Not found |
| SGM525 | Period date validity | _SUBPROGRAMS (available) |
| SGM527 | School access check | _SUBPROGRAMS (available) |
| SXM671 | Row detail view | Not found |
| SXM649 | Royalty generation | Not found |

---
## Provenance

Module S480 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\ (batch S476-S480, agent log
05_OUTPUT\_BUILDLOG_S476_S480.md).