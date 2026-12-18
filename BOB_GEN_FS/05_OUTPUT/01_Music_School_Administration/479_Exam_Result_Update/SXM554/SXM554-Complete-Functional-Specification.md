# SXM554 -- Exam Result Update
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S479 -- copy+adapt of the S439 Exam Result Update set (program SXM554 unchanged).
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

Exam Result Update is the driving screen for recording examination results. From one exam
application or one schedule batch, the program validates status, payment (YMS schools), exam
date and category rules, then lists the schedule details for row selection. Each selected row
is handed to the result-entry program SXM557. When every non-voided detail of a batch reaches
completed status, this module updates the schedule batch header to completed with the current
date, time and user -- the only database write the module performs itself.

### 1.1 Source Files Analyzed

| File | Staged path | Role |
|---|---|---|
| SXM554CL.CLP | 01_SOURCE_FILE\SXM554_Exam_Result_Update\ | Controller (authority + call) |
| SXM554.RPG | 01_SOURCE_FILE\SXM554_Exam_Result_Update\ | Main OPM RPG program (712 lines) |
| SXM554FM.DSPF | 01_SOURCE_FILE\SXM554_Exam_Result_Update\ | Display file (SCRN1 entry, SCRN2/3 subfile, SCRN4 help) |

### 1.2 Scope

In scope: entry validation, special-authority derivation, browse list, row selection and the
SXM557 hand-off, header auto-completion. Out of scope: SXM557 result-entry internals, SXM536
/ SXM558 search popups (SXM558 now staged; SXM536 not staged), ARR004 internals.

## 2. Program Overview

### 2.1 SXM554CL (controller)

Retrieves the signed-on user profile, calls SGM580 ('SCH', MINLVL 1, PRGNM 'SXM554'), exits
unless the cancel code is 'OK', then calls SXM554 with the internal user number.

### 2.2 SXM554 (main program)

OPM RPG, entry parameter: user number. At start-up it derives a special-authority flag from
the user's level (SCHUALL1) versus the level required by program 'SXM557' (SCHPAL). Screen 1
accepts an exam application number or a schedule batch number (with Cmd 02 / Cmd 03 search
popups). Validation gates follow (sections 3 and 6). Screen 2 lists the batch's schedule
details (voided rows skipped); rows are marked 'X' (Cmd 06 selects all) and confirmed; each
marked row is sent to SXM557. After successful updates the module checks whether all
non-voided details are completed and, if so, updates the SXMSDH header.

### 2.3 SXM554FM (display file)

- SCRN1: entry screen -- exam application #, schedule batch # (input), candidate name/type,
  exam code/centre/name, exam date, examiner 1; error line; help "Cmd 01 = Return",
  "Cmd 02 = Srch Application", "Cmd 03 = Srch Schedule Batch#", "Cmd 07 = Accept".
- SCRN2/SCRN3: subfile control + rows -- batch #, seq, application #, candidate #, name,
  grade, instrument/institution, status; Sel column ('X'); help "X - Sel records",
  "Cmd 06 = To Select All" (shown only when rows exist).
- SCRN4: error/footer record.

## 3. Functional Specification

### 3.1 Start-up
Chain SCHUALL1 on the user number (authority level SCHALN); chain SCHPAL on 'SXM557'
(program level SCHPSL); special authority (*IN71) when SCHALN >= SCHPSL. Read MENUCTL; get
the system date/time (DAT508, TIME) and convert via DAT507.

### 3.2 Screen 1 -- application route
An entered application number is chained in SXMEAP (error 01 if absent). The candidate name
is resolved: type '1' -> SSTMST + SST508; type '0' -> SXMCAN + SST508. Type description via
TBLF04 on STTYPE. For YMS schools (TBLSTX entry with STBSCI='Y') the payment receipt is
chained in SPMPYHL3: missing receipt, or a receipt that is not status '3' with zero
cash-discount offset, raises error 17. Status gates: without special authority the
application must be 'S' ('C' -> error 15, else error 06); with authority 'S' or 'C' (else
error 13). The application's schedule details are scanned on SXMSDDL1: 'S' qualifies; 'C'
qualifies only with authority (else error 11); 'V' skipped; none qualifying -> error 14. The
detail's batch is chained in SXMSDH (error 05); the exam date must not exceed the system
date (error 09). Then SXM557 is called once for that detail; 'OK' arms the header-completion
check.

### 3.3 Screen 1 -- batch route
The batch number is mandatory (error 02) and must exist in SXMSDH (error 03); status 'V' ->
error 10; status other than 'S' -> error 07 without special authority. Exam date check
(error 09). The exam category must have the take-all-subjects flag 'Y' (error 16). School
name via TBLSTR (blank when the school is absent -- licencee schools), exam master via SGMEXM
(error 04), examiner name via SXMENR + TCMST/SXMTCH + ARR004. Screen 2 then lists the batch's
details (voided skipped) with candidate names, grades (GMGRD) and instrument/institution
(SGMBSE). Cmd 06 marks all rows; on Enter each 'X' row is sent to SXM557 (batch, sequence,
application #); a failed call stops processing and reloads the list.

### 3.4 Header auto-completion
After at least one successful update, the module re-reads the batch's SXMSDD records (skipping
'V'). If all remaining records are 'C', SXMSDH is updated: status 'C', update date = system
date, update time, update user = user number (record-level update via renamed key SDDL1).

## 4. Logical Application Structure

- Controller CLP -> main RPG -> display file (4 record formats).
- Subroutines: NEWOPT (load first page), LDSFLE (load one page with name/grade/institution
  resolution), RTRNAM (student name), RTRPAY (non-student name), GTEXNR (examiner name).
- One update file (SXMSDH); everything else read-only; detail updates delegated to SXM557.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user starts the CLP; authority is checked and the special-authority flag derived. On
screen 1 the user enters an application number or a batch number (or uses the search
commands) and accepts. The program validates the route's gates, resolves display data, and
either hands the single detail to SXM557 (application route) or lists the batch details for
'X' selection (batch route). Confirmed rows go to SXM557 one by one; afterwards the module
checks batch completion and, if all details are completed, marks the header completed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM554CL] --> B{SGM580 school authority OK}
    B -- no --> Z[End]
    B -- yes --> C[Derive special authority from user vs SXM557 program level]
    C --> D{User route}
    D -- Application number --> E[Validate application, candidate, payment, status, detail status, exam date]
    D -- Schedule batch --> F[Validate batch, header status, exam date, all-subjects category, exam code]
    E -- error --> D
    F -- error --> D
    E -- ok --> G[Call SXM557 for the application detail]
    F -- ok --> H[List schedule details for batch, skip voided]
    G --> I{SXM557 returned OK}
    I -- yes --> J[Mark batch for header completion check]
    I -- no --> D
    H --> K{User marks rows with X or Cmd06 select all}
    K --> L[Call SXM557 per marked row]
    L --> M{All batch details completed}
    M -- yes --> N[Update batch header to completed with date time user]
    M -- no --> H
    N --> H
```

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Authority | SGM580 cancel code <> 'OK' | CLP ends |
| Special authority | SCHALN >= SCHPSL ('SXM557') | *IN71 = 1; 'C' records allowed |
| Application exists | SXMEAP chain fails | error 01 |
| YMS payment | TBLSTX flag 'Y' and receipt missing/not payable | error 17 |
| Application status | no authority: 'S' only; authority: 'S' or 'C' | errors 06 / 13 / 15 |
| Detail status | 'S' ok; 'C' needs authority; 'V' skip; none -> error 14 | errors 11 / 14 |
| Exam date | SXSDTE > system date | error 09 |
| Batch exists | SXMSDH chain fails | error 03 |
| Batch status | 'V' -> error 10; non-'S' without authority -> error 07 | errors 07 / 10 |
| Category (batch) | take-all-subjects flag <> 'Y' | error 16 |
| Exam code | SGMEXM chain fails | error 04 |
| Row selection | SEL = 'X' | call SXM557 |
| SXM557 result | YSTS <> 'OK' | indicator 74, reload list |
| Header completion | all non-'V' details 'C' | update SXMSDH to 'C' |

## 7. State Transitions

Record states driving the module: application status 'S' -> (SXM557 update) -> 'C';
detail status 'S' -> 'C'; header 'S' -> 'C' (auto). 'V' (void) is terminal and skipped.
Screen states: entry (screen 1), browse (screen 2), error redisplay.

## 8. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM554CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM554', and ends unless the cancel code is 'OK'.
Source: SXM554CL.CLP lines 16-19.

### BR-002: Special update authority is derived from user vs program authority levels
The program chains the school-user authority file (SCHUALL1) on the user number to get the
user's authority level (SCHALN), then chains the program-authority file (SCHPAL) -- using
program name 'SXM557', the result-entry program, not SXM554 itself -- to get the required
level (SCHPSL). If the user's level is greater than or equal to the program's required level,
the user gets special authority.
Source: SXM554.RPG lines 104-120.

### BR-003: The application (or batch) must resolve to a real record
An entered exam application number must exist in the exam application file (SXMEAP), else
error 01. An entered schedule batch number must not be blank (error 02) and must exist in the
schedule header file (SXMSDH), else error 03.
Source: SXM554.RPG lines 170-175, 190-191, 353-363.

### BR-004: Candidate identity is resolved by type
Type '1' candidates are students: the name is resolved from the student master (SSTMST) via
the SST508 name join. Type '0' candidates are non-students: the name is resolved from the
candidate file (SXMCAN) via SST508. The type description comes from the STTYPE table via
TBLF04.
Source: SXM554.RPG lines 197-221, 636-655.

### BR-005: YMS schools require a valid, non-refunded payment receipt
For schools registered in TBLSTX with the YMS flag (STBSCI = 'Y'), the exam application's
payment receipt must exist in the payment history file (SPMPYHL3) and must be in a payable
state (status '3' with no cash-discount offset); otherwise error 17 blocks the update.
Non-YMS schools have no receipt to check. (Amendment 19 Oct 2015.)
Source: SXM554.RPG lines 223-250.

### BR-006: Without special authority, records must be in schedule status
Without special authority the application must be in status 'S': status 'C' raises error 15
and any other status raises error 06. With special authority the application may be 'S' or
'C'; anything else raises error 13.
Source: SXM554.RPG lines 252-274.

### BR-007: Schedule detail must exist in an updatable status
A detail in status 'S' satisfies the check for everyone; status 'C' satisfies it only with
special authority; 'V' details are skipped; a 'C' detail without authority raises error 11;
no qualifying detail raises error 14.
Source: SXM554.RPG lines 276-307.

### BR-008: Future exams cannot be updated
If the exam schedule date is later than the system date, error 09 is raised -- on both the
application and batch routes.
Source: SXM554.RPG lines 326-330, 383-387.

### BR-009: Batch route requires an all-subjects exam category
If the exam category's "take all subjects" flag is not 'Y', error 16 "Due to exam type you
are not allow to update by batch." is raised. (Amendment 19 Sep 2006.)
Source: SXM554.RPG lines 388-397.

### BR-010: Voided batch headers are rejected; non-scheduled headers need authority
A voided batch header raises error 10; a header not in status 'S' raises error 07 unless the
user has special authority.
Source: SXM554.RPG lines 371-382.

### BR-011: Result updates are performed by SXM557
Marking a row with 'X' (or Cmd 06 then Enter) clears the marker and calls SXM557 with the
batch number, detail sequence, application number and a blank status. SXM557 returns 'OK' or
not; on success the batch is armed for the header-completion check. The application route
makes the same call once for the application's qualifying detail.
Source: SXM554.RPG lines 427-438, 462-488.

### BR-012: The batch header is completed automatically when all details are completed
After at least one successful detail update, the program re-reads the batch's details,
skipping voided records; if every remaining detail is in status 'C', the schedule header is
updated to status 'C' with the current system date, time and the user's number.
Source: SXM554.RPG lines 495-538.

### BR-013: The exam-centre authority check is removed (licencee schools)
The SCHUAL chain result is no longer used to block updates: the error-12 check is commented
out because "licencees schools not in TBLSTR" (07 Mar 2011). Error 12 exists but is
unreachable.
Source: SXM554.RPG lines 320-325, 365-370 (commented).

### BR-014: Voided schedule details are never listed
When the browse list is loaded, schedule details with status 'V' are skipped.
Source: SXM554.RPG lines 584, 626.

## 9. User Stories

### US-001 | Update results from a single exam application
As an examination administration user, I want to open result update for one exam application,
so that I can record the candidate's result without touching the whole batch.
Acceptance criteria: application must exist (error 01); candidate name resolved by type;
status gates (errors 06/13/15); qualifying detail required (errors 11/14); exam date not in
the future (error 09); YMS payment gate (error 17); SXM557 called once for the detail.

### US-002 | Update results for a whole schedule batch
As an examination administration user, I want to open the candidate list of a schedule batch
and mark several rows, so that I can drive result entry for the whole sitting.
Acceptance criteria: batch mandatory (02) and existing (03); void header error 10; non-'S'
header error 07 without authority; all-subjects category gate (16); voided details skipped;
Cmd 06 selects all; SXM557 called per marked row; failed call reloads the list.

### US-003 | Be limited by authority on completed records
As an examination administration user, I want completed ('C') records updatable only with the
higher authority level, so that results cannot be changed casually.
Acceptance criteria: special authority = user level (SCHUALL1) >= 'SXM557' program level
(SCHPAL); without it, 'C' application raises error 15 and 'C' detail raises error 11.

### US-004 | Have the batch header completed automatically
As an examination administration user, I want the batch marked completed once every candidate
detail is completed, so that the batch closes without manual header maintenance.
Acceptance criteria: after a successful update, all non-voided details 'C' -> SXMSDH updated
to 'C' with date, time, user; any non-'C' detail leaves the header unchanged.

### US-005 | Be blocked when payment is missing or the exam has not happened yet
As an examination administration user, I want the module to refuse updates for unpaid YMS
applications and future exams, so that results are only recorded against settled, held exams.
Acceptance criteria: YMS school without payable receipt -> error 17; exam date > system date
-> error 09 on both routes.

## 9A. Embedded ERD (Business View)

> **Module:** Exam Result Update (SXM554CL / SXM554)
> **Physical Files:** SXMEAP, SXMSDH, SXMSDD, SXMECA, SGMEXM, SXMENR, SSTMST, SXMCAN, TCMST, SXMTCH, GMGRD, SGMBSE, SPMPYHL3, TBLSTR, TBLSTX, SCHUALL1, SCHPAL, SCHUAL, MENUCTL

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAP | Application number | Entry point; status and payment gate |
| Exam Schedule Header | SXMSDH | Schedule batch number | Batch validation; the only record this module updates (auto-completion) |
| Exam Schedule Detail | SXMSDD (logical SXMSDDL1) | Batch + sequence (+ application) | Browse list of candidates; delegated to SXM557 for the actual update |
| Exam Category | SXMECA | Exam category number | "Take all subjects" gate for batch updates |
| Examination Master | SGMEXM | Exam code | Exam name and centre resolution |
| Examiner | SXMENR | Examiner number | Examiner 1 display (type teacher / non-teacher) |
| Student Master | SSTMST | Student number | Name for type '1' candidates |
| Non-Student Candidate | SXMCAN | Candidate number | Name for type '0' candidates |
| Teacher Master / Examiner Master | TCMST / SXMTCH | Teacher / examiner number | Examiner name resolution |
| Grade | GMGRD | Grade code | Grade name on the browse row |
| Institution Basic | SGMBSE | Instance + base + category | Instrument/institution name on the browse row |
| Payment History | SPMPYHL3 | Receipt + term/number | YMS payment gate |
| School Tables | TBLSTR, TBLSTX | School / school ext | School name; YMS flag |
| Authority Files | SCHUALL1, SCHPAL, SCHUAL | User / program | Special-authority derivation; disabled centre check |
| Menu Control | MENUCTL | Control record | Screen header/footer |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION ||--o{ EXAM_SCHEDULE_DETAIL : "scheduled in"
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "groups"
    EXAM_CATEGORY ||--o{ EXAM_APPLICATION : "classifies"
    EXAMINATION_MASTER ||--o{ EXAM_SCHEDULE_HEADER : "held at centre"
    EXAM_SCHEDULE_DETAIL }o--|| CANDIDATE_RECORD : "belongs to"
    CANDIDATE_RECORD ||--o{ PAYMENT_RECEIPT : "pays for"
    EXAM_SCHEDULE_HEADER {
        string ScheduleBatchNumber "batch key, updated to completed"
        string HeaderStatus "S scheduled, C completed, V void"
        date UpdateDate "set on auto-completion"
        time UpdateTime "set on auto-completion"
        string UpdatedByUser "set on auto-completion"
        string School "centre school"
        date ExamDate "must not be in future"
    }
    EXAM_SCHEDULE_DETAIL {
        string ScheduleBatchNumber "batch key"
        string DetailSequence "row key"
        string ApplicationNumber "link to application"
        string CandidateNumber "candidate id"
        string DetailStatus "S, C or V skipped"
        string GradeCode "resolved to grade name"
    }
    EXAM_APPLICATION {
        string ApplicationNumber "entry key"
        string ApplicationStatus "S or C gate"
        string ExamCategoryNumber "category link"
        string PaymentReceipt "YMS payment gate"
        string ExamType "1 student, 0 non-student"
        string CandidateNumber "candidate id"
    }
    EXAM_CATEGORY {
        string CategoryNumber "key"
        string TakeAllSubjectsFlag "must be Y for batch updates"
    }
    EXAMINATION_MASTER {
        string ExamCode "key"
        string ExamName "shown"
        string ExamCentre "shown"
    }
    CANDIDATE_RECORD {
        string CandidateNumber "key"
        string CandidateType "1 student, 0 non-student"
        string NameParts "joined for display"
    }
    PAYMENT_RECEIPT {
        string ReceiptNumber "YMS gate"
        string PaymentStatus "must be payable"
    }
```

### 9A.3 Entity Definitions

#### Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| Application number | Numeric (8) | Entry key; must exist (error 01) |
| Application status | Char | 'S' scheduled / 'C' completed gate; 'C' needs special authority |
| Exam school | Numeric | School for authority/name resolution |
| Exam type | Char | '1' student, '0' non-student candidate |
| Candidate number | Numeric | Joined to student or candidate master for the name |
| Exam category number | Numeric | Link to the category "take all subjects" gate |
| Payment receipt | Char/numeric | YMS payment-receipt gate key |

#### Exam Schedule Header (SXMSDH)

| Field | Type | Business meaning |
|---|---|---|
| Schedule batch number | Numeric | Key; validated on the batch route |
| Header status | Char | 'V' rejected (error 10); non-'S' needs special authority (error 07); set to 'C' on auto-completion |
| Exam school | Numeric | Centre school; used in the (disabled) authority check and school-name lookup |
| Exam date | Numeric date | Must not be later than the system date (error 09) |
| Exam code / examiner number | Numeric | Resolved for the screen 2 header display |
| Update date / time / user | Numeric | Stamped when the header is auto-completed |

#### Exam Schedule Detail (SXMSDD, logical SXMSDDL1)

| Field | Type | Business meaning |
|---|---|---|
| Schedule batch number | Numeric | Read key; lists the batch's candidates |
| Detail sequence | Numeric | Row sequence within the batch |
| Application number | Numeric | Link to the exam application; SETLL key on the logical |
| Candidate number / type | Numeric / Char | Name resolution per row |
| Detail status | Char | 'S' updatable, 'C' only with special authority, 'V' skipped everywhere |
| Grade | Char | Resolved to a grade name via GMGRD |

#### Exam Category (SXMECA)

| Field | Type | Business meaning |
|---|---|---|
| Category number | Numeric | Chained from the application's category |
| Take-all-subjects flag | Char | 'Y' required for batch-route updates (error 16) |

#### Supporting Display Entities

| Entity | File | Business meaning |
|---|---|---|
| Examination master | SGMEXM | Exam name and centre name for the screen header |
| Examiner | SXMENR + TCMST/SXMTCH | Examiner 1: type '1' resolves through the teacher master, otherwise through the examiner master; names joined via ARR004 |
| Grade | GMGRD | Grade name per detail row |
| Institution basic | SGMBSE | Instrument/institution name (instance + base + category key) |
| School tables | TBLSTR / TBLSTX | School name; YMS flag controlling the payment gate |
| Payment history | SPMPYHL3 | Receipt status gate for YMS schools |
| Authority files | SCHUALL1 / SCHPAL / SCHUAL | User level vs 'SXM557' program level -> special authority |

### 9A.4 Relationship Descriptions

- An **Exam Application** appears in at most one **Exam Schedule Detail**; details are grouped
  under an **Exam Schedule Header** (batch).
- Each **Exam Schedule Detail** belongs to one **Candidate Record** (student or non-student).
- A YMS **Exam Application** requires a payable **Payment Receipt**.
- The **Exam Category** classifies applications and gates the batch route.
- The **Examination Master** identifies the exam held at a centre (school).

### 9A.5 Key Design Notes

- SXMSDH is the only file opened as an update file (UF); all other access is read-only. The
  module delegates every detail-level change to SXM557.
- Header auto-completion re-scans the batch's details after updates, skipping 'V' records;
  'V' records do not block completion.
- The special-authority flag is derived once at start-up from SCHUALL1 vs SCHPAL('SXM557').

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Exam application # | Must exist in SXMEAP | 01 |
| Schedule batch # | Mandatory on batch route; must exist in SXMSDH | 02 / 03 |
| Application status | 'S' required ('S'/'C' with special authority) | 06 / 13 / 15 |
| Schedule detail status | 'S' (or 'C' with authority); 'V' skipped | 11 / 14 |
| Exam date | Not later than system date | 09 |
| Batch header status | Not 'V'; 'S' required without authority | 07 / 10 |
| Exam category (batch) | Take-all-subjects flag 'Y' | 16 |
| Exam code | Must exist in SGMEXM | 04 |
| Payment (YMS) | Receipt exists and payable | 17 |

## 11. Business Objects

- Entry session (application # / batch #, special-authority flag).
- Subfile buffer of schedule-detail rows (11 per page, 12 slots).
- Header-completion arming flag and batch number (QXSBCH).
- Error message table (ERR, 18 messages).

## 12. Database Analysis

### 12.1 SXMEAP (Exam Application)
Read-only chain by application number; carries status, type, candidate and payment keys.

### 12.2 SXMSDH (Exam Schedule Header)
Read + UPDATE. Chained on batch number; the only write in the module: status 'C' + update
date/time/user when all non-voided details are completed.

### 12.3 SXMSDD via SXMSDDL1 (Exam Schedule Detail)
Read-only. Logical keyed by application number for the qualifying-detail scan; physical read
by batch for the browse list and the completion check.

### 12.4 SXMECA, SGMEXM, SXMENR, GMGRD, SGMBSE, TBLSTR, TBLSTX
Read-only lookups for category gate, exam/examiner/grade/institution display and school data.

### 12.5 SSTMST, SXMCAN, TCMST, SXMTCH
Read-only name sources (students, non-students, teachers, examiners), joined via SST508/ARR004.

### 12.6 SPMPYHL3 (Payment History)
Read-only chain for the YMS payment gate (status '3', zero cash-discount offset).

### 12.7 SCHUALL1, SCHPAL, SCHUAL, MENUCTL
Read-only authority and menu files.

### 12.8 ERD Diagram
See section 9A.2 (fig4 mermaid source) and the standalone ERD document.

## 13. Data Flow

Signed-on user -> SGM580 -> SXM554(user#). Application#/batch# -> validation gates ->
SXMEAP/SXMSDH/SXMSDD/SXMECA/SPMPYHL3 lookups -> screen 2 list -> 'X' rows -> SXM557(batch,
seq, app#, status) -> completion scan -> SXMSDH update.

## 14. User Interface Analysis

### 14.1 SCRN1 (entry)
Exam Application# and Schedule Batch# inputs; output: candidate name, candidate #/type, type
description, exam code/centre/name, exam date, schedule school name, examiner 1 (number,
name, type). Error line (60 chars, red). Commands 01/02/03/07.

### 14.2 SCRN2/SCRN3 (browse subfile)
Columns: X (Sel), batch #, seq, application #, candidate #, name, grade, instrument/institution,
status. Header shows exam code/centre, exam date, examiner 1. 12 slots, 11 per page; Cmd 06
shown only when rows exist.

### 14.3 SCRN4 (help/footer)
"Cmd 01 = Return", "X - Sel records", "Cmd 06 = To Select All", error field.

## 15. Reports

None. Interactive update driver only.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Parameters | Purpose |
|---|---|---|
| SGM580 | 'SCH', profile, 1, 0, 'SXM554', cancel code, ... | Authority (CLP) |
| DAT508 / DAT507 | dates | Screen date / conversion |
| TBLF04 | 'STTYPE', value, description, flag | Candidate-type description |
| SST508 | name parts, joined name | Student / non-student name join |
| ARR004 | name parts, joined name (44) | Examiner name join |
| SXM536 | application # in/out | Search application popup (not staged) |
| SXM558 | batch # in/out | Search schedule batch popup (staged: 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry) |
| SXM557 | batch #, seq, application #, status in/out | Result entry / update (not staged) |

### 16.2 Display Files

SXM554FM (SCRN1, SCRN2, SCRN3, SCRN4) as described in section 14.

## 17. Error Handling

All validation failures move ERR text (01-18) to the error field and set indicators 21/22,
then GOTO SCR01 (screen 1 redisplay). File indicators (85/91-99) drive lookups. A failed
SXM557 call sets indicator 74 and reloads the browse list without updating the header.

## 18. Security

- CLP: SGM580 'SCH', MINLVL 1, PRGNM 'SXM554'; exit unless CANCOD = 'OK'.
- Special authority from SCHUALL1 level vs SCHPAL('SXM557') level.
- Exam-centre authority check (SCHUAL) deliberately disabled (commented out, 07 Mar 2011).
- Only SXMSDH is written by this module.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM554CL]
    CLP --> AUTH[SGM580 authority check]
    CLP --> PGM[SXM554]
    PGM --> D508[DAT508 / DAT507 dates]
    PGM --> TBL04[TBLF04 table validate]
    PGM --> SST508[SST508 name join]
    PGM --> ARR004[ARR004 examiner name join]
    PGM --> SXM536[SXM536 search application - not staged]
    PGM --> SXM558[SXM558 search batch - staged]
    PGM --> SXM557[SXM557 result update - not staged]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM554CL | Controller |
| 1 | SXM554 | Validation + browse + hand-off |
| 2 | SGM580, DAT508, DAT507, TBLF04, SST508, ARR004, SXM536, SXM558, SXM557 | Utilities and callees |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM554CL] --> RPG[SXM554]
    RPG --> DSPF[SXM554FM]
    RPG --> F1[(SXMEAP SXMSDH SXMSDD)]
    RPG --> F2[(SXMECA SGMEXM SXMENR)]
    RPG --> F3[(SSTMST SXMCAN TCMST SXMTCH)]
    RPG --> F4[(GMGRD SGMBSE TBLSTR TBLSTX)]
    RPG --> F5[(SPMPYHL3 SCHUALL1 SCHPAL SCHUAL)]
    RPG --> U1[DATE utilities TBLF04 SST508 ARR004]
    RPG --> C1[SXM536 SXM558 SXM557]
```

## 21. Logical Architecture

Presentation: SCRN1-4. Application: single OPM RPG with five subroutines; one write target
(SXMSDH); update work delegated to SXM557. Data: 19 files read, 1 written. Security: CLP +
derived special authority.

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.8 |

## 23. Technical Observations

### 23.1 Code Complexity
The validation block for the application route (lines 188-340) nests payment, status, detail
and date checks with multiple indicators (71/72/73/74/75); the header-completion scan
(lines 495-538) re-reads all batch details after each update round.

### 23.2 Notable Patterns
- Special-authority flag derived once from user vs program authority levels.
- SCHPAL keyed on 'SXM557' while running SXM554 -- the authority is tied to the update
  program, not to this browse program.
- Renamed keys (KRENAMEUALL1, KRENAMESDDL1) allow different access paths to the same files.
- SXMSDH opened UF (update) -- the module's only write.

### 23.3 Missing Documentation
- SXM557, SXM536: not staged, no README entries -- behaviours beyond call interfaces (SXM558 is now staged under 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry)
  are "Unable to determine from source code."
- Physical file definitions for all SX*/SGM* files not staged; layouts inferred from usage.
- Status-code semantics ('S', 'C', 'V') inferred from error texts and header comments.

### 23.4 Commented-out / removed code
- Lines 320-325 and 365-370: SCHUAL exam-centre authority check and error 12 commented out
  (07 Mar 2011 -- licencee schools not in TBLSTR).
- Lines 513-514: `SXDSTS OREQ 'V'` variant of the completion test commented out (13 Dec 2013
  amendment: only 'C' counts).
- Line 250: `ENDCHK TAG` commented out (19105 payment-check restructure).
- ERR messages 08, 12 and 18 are unreachable in current logic.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SXMEAP, SXMSDH (UF), SXMSDD, SXMECA, SGMEXM, SXMENR | Read (+SXMSDH update) | Available |
| SSTMST, SXMCAN, TCMST, SXMTCH, GMGRD, SGMBSE | Read | Available |
| TBLSTR, TBLSTX, SPMPYHL3 | Read | Available |
| SCHUALL1, SCHPAL, SCHUAL, MENUCTL | Read | Available |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| DAT508, DAT507 | Available |
| TBLF04 | Available (MMSRC) |
| SST508, ARR004 | Available |
| SXM536, SXM557 | Not found |
| SXM558 | Available (staged in 01_SOURCE_FILE) |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM554FM | Available |

### A.4 Printer Files

None.

### A.5 Summary

9 programs called, 19 database files (1 updated), 1 display file. Three dependencies
(SXM536, SXM557) are Not found in staging and are listed under Known Gaps; SXM558 is now staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM554.RPG | 712 | 01_SOURCE_FILE\SXM554_Exam_Result_Update\SXM554.RPG |
| SXM554CL.CLP | 25 | 01_SOURCE_FILE\SXM554_Exam_Result_Update\SXM554CL.CLP |
| SXM554FM.DSPF | 172 | 01_SOURCE_FILE\SXM554_Exam_Result_Update\SXM554FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build from S401_S450_DOC_BUILD_INSTRUCTIONS.md |

## Appendix D: Program Call Matrix

### SXM554CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority check | _SUBPROGRAMS |
| SXM554 | Start the update driver | Own folder |

### SXM554.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 / DAT507 | Dates | _SUBPROGRAMS / CTLSRC |
| TBLF04 | STTYPE validation | MMSRC (available) |
| SST508 | Name joins | _SUBPROGRAMS (placeholder stub) |
| ARR004 | Examiner name join | _SUBPROGRAMS |
| SXM536 | Search application | Not found |
| SXM558 | Search schedule batch | Available (staged) |
| SXM557 | Result entry / update | Not found |
---
## Provenance

Copy+adapt of the S439 Exam Result Update document set (05_OUTPUT\01_Music_School_Administration\439_Exam_Result_Update\SXM554\), reissued for module S479 -- same program (SXM554CL / SXM554 / SXM554FM). Spot-check against 01_SOURCE_FILE\SXM554_Exam_Result_Update\ confirmed the auth section, file names and business-rule set are current. One stale item corrected: SXM558 (Cmd 03 schedule-batch search popup) is now staged under 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry and is marked Available in this set.
