# Exam Result Update
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Exam Result Update** module
(SXM554CL / SXM554 / SXM554FM). It is written for business users, auditors and analysts.
All statements are traceable to the staged source files listed in section 8.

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

Exam Result Update lets an examination administration user drive the recording of exam
results for an examination schedule. The user can start either from a single exam
application (Cmd 02 search, or typed application number) or from a whole schedule batch
(Cmd 03 search, or typed batch number). The program validates the application/batch
(status, exam date, payment for YMS schools, exam category), then shows the list of schedule
detail rows (candidates in the batch, or the single application's detail). The user marks
rows with 'X' (Cmd 06 selects all) and confirms; each marked row is handed to the result
entry program SXM557, which performs the actual update. When every non-voided detail of a
batch reaches completed status, the schedule batch header is automatically marked completed
with the update date, time and user.

Source: SXM554.RPG header (created 15 Aug 2003 by Janice Tay; amendments through
02 Mar 2016).

## 2. How to Access This Module

- From the examination menu via SXM554CL, which authenticates through SGM580 and then starts
  SXM554 with the signed-on user number.
- Screen 1 offers: Exam Application# input, Schedule Batch# input, "Cmd 02 = Srch
  Application", "Cmd 03 = Srch Schedule Batch#", "Cmd 07 = Accept", "Cmd 01 = Return".
- Screen 2 lists the schedule details with "X - Sel records" and "Cmd 06 = To Select All".

Source: SXM554CL.CLP lines 16-23; SXM554FM.DSPF SCRN1/SCRN4 help lines.

## 3. User Stories

- US-001: Update results from a single exam application
- US-002: Update results for a whole schedule batch
- US-003: Be limited by authority on completed records
- US-004: Have the batch header completed automatically
- US-005: Be blocked when payment is missing or the exam has not happened yet

See `SXM554-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: Entry is guarded by a school-user authority check
The controller (SXM554CL) obtains the signed-on user profile, calls SGM580 with the 'SCH'
check, minimum level 1 and program name 'SXM554', and ends unless the cancel code is 'OK'.
Source: SXM554CL.CLP lines 16-19.

### BR-002: Special update authority is derived from user vs program authority levels
The program chains the school-user authority file (SCHUALL1) on the user number to get the
user's authority level (SCHALN), then chains the program-authority file (SCHPAL) -- using
program name 'SXM557', the result-entry program, not SXM554 itself -- to get the required
level (SCHPSL). If the user's level is greater than or equal to the program's required
level, the user gets special authority (*IN71 = 1).
Source: SXM554.RPG lines 104-120 (CHAIN SCHUALL1; MOVEL 'SXM557' SCHPGM; CHAIN SCHPAL;
SCHALN IFGE SCHPSL SETON 71).

### BR-003: The application (or batch) must resolve to a real record
An entered exam application number must exist in the exam application file (SXMEAP), else
error 01. A entered schedule batch number must not be blank (error 02) and must exist in the
schedule header file (SXMSDH), else error 03.
Source: SXM554.RPG lines 170-175, 190-191, 353-363; ERR lines 695-697.

### BR-004: Candidate identity is resolved by type
Type '1' candidates are students: the name is resolved from the student master (SSTMST) via
the SST508 name join. Type '0' candidates are non-students: the name is resolved from the
candidate file (SXMCAN) via SST508. The type description comes from the STTYPE table via
TBLF04.
Source: SXM554.RPG lines 197-221, 636-655.

### BR-005: YMS schools require a valid, non-refunded payment receipt
For schools registered in TBLSTX with the YMS flag (STBSCI = 'Y'), the exam application's
payment receipt must exist in the payment history file (SPMPYHL3) and must be in a payable
state (status '3' with no cash-discount offset); otherwise error 17 "Payment receipt not
found." blocks the update. Non-YMS schools have no receipt to check. (Amendment 19 Oct 2015.)
Source: SXM554.RPG lines 223-250; ERR line 711.

### BR-006: Without special authority, records must be in schedule status
Without special authority (*IN71 = 0) the application must be in status 'S' (scheduled):
status 'C' raises error 15 "Application rec already completed. Please check." and any other
status raises error 06 "Application rec not in schedule status. Not allow to update." With
special authority the application may be 'S' or 'C'; anything else raises error 13.
Source: SXM554.RPG lines 252-274; ERR lines 700, 707, 709.

### BR-007: Schedule detail must exist in an updatable status
The program reads the application's schedule details (SXMSDDL1 logical): a detail in status
'S' satisfies the check for everyone; status 'C' satisfies it only with special authority;
'V' (voided) details are skipped; a 'C' detail without special authority raises error 11
"Exam schedule detail is completed. Pls check."; if no qualifying detail exists, error 14
"Schedule detail rec with status 'S' or 'C' not found."
Source: SXM554.RPG lines 276-307; ERR lines 705, 708.

### BR-008: Future exams cannot be updated
If the exam schedule date (SXSDTE) is later than the system date, error 09 "Exam date >
system date. Not allow to update." is raised -- on both the application and batch routes.
Source: SXM554.RPG lines 326-330, 383-387; ERR line 703.

### BR-009: Batch route requires an all-subjects exam category
On the batch route the exam category (SXMECA) is checked: if the category's "take all
subjects" flag (SXEASF) is not 'Y', error 16 "Due to exam type you are not allow to update
by batch." is raised. (Amendment 19 Sep 2006.)
Source: SXM554.RPG lines 388-397; ERR line 710.

### BR-010: Voided batch headers are rejected; non-scheduled headers need authority
On the batch route a voided batch header (status 'V') raises error 10; a header not in
status 'S' raises error 07 unless the user has special authority.
Source: SXM554.RPG lines 371-382; ERR lines 701, 704.

### BR-011: Result updates are performed by SXM557
Marking a row with 'X' (or Cmd 06 to select all, then Enter) clears the marker, updates the
subfile and calls SXM557 with the batch number, detail sequence, application number and a
blank status. SXM557 returns 'OK' or not; on success the program remembers the batch for the
header-completion check. From the single-application route the same call is made once, for
the application's qualifying detail.
Source: SXM554.RPG lines 427-438, 462-488.

### BR-012: The batch header is completed automatically when all details are completed
After at least one successful detail update, the program re-reads the batch's details
(SXMSDD), skipping voided records; if every remaining detail is in status 'C', the schedule
header (SXMSDH) is updated to status 'C' with the current system date, time and the user's
number. (Amendments 17 Dec 2011, 13 Dec 2013, 11 Apr 2014.)
Source: SXM554.RPG lines 495-538.

### BR-013: The exam-centre authority check is removed (licencee schools)
The SCHUAL chain result is no longer used to block updates: the error-12 check is commented
out because "licencees schools not in TBLSTR" (amendment 07 Mar 2011). Error 12 "You are not
authorised to update this exam centre record." therefore exists in the ERR table but is
unreachable.
Source: SXM554.RPG lines 320-325 (commented), 365-370 (commented); ERR line 706.

### BR-014: Voided schedule details are never listed
When the browse list is loaded, schedule details with status 'V' are skipped (amendment
marked 02036 in source).
Source: SXM554.RPG lines 584, 626.

## 5. Process Flow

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

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Exam application # | Must exist in SXMEAP | 01 |
| Schedule batch # | Mandatory on batch route; must exist in SXMSDH | 02 / 03 |
| Application status | 'S' required (or 'S'/'C' with special authority) | 06 / 13 / 15 |
| Schedule detail status | 'S' (or 'C' with authority); 'V' skipped | 11 / 14 |
| Exam date | Must not be later than system date | 09 |
| Batch header status | Not 'V'; 'S' required without special authority | 07 / 10 |
| Exam category (batch route) | "Take all subjects" flag must be 'Y' | 16 |
| Exam code | Must exist in SGMEXM | 04 |
| Payment (YMS schools) | Receipt must exist and be payable | 17 |

## 7. Data Entities

- **Exam Application** (SXMEAP) -- the application being updated.
- **Exam Schedule Header** (SXMSDH) -- one per schedule batch; the only file this module
  itself updates (auto-completion).
- **Exam Schedule Detail** (SXMSDD via logical SXMSDDL1) -- one row per candidate per batch;
  the browse list.
- **Exam Category** (SXMECA) -- "take all subjects" flag for the batch-route rule.
- **Examination Master** (SGMEXM) -- exam code, centre and name.
- **Examiner** (SXMENR) + teacher/examiner masters (SSTMST/TCMST/SXMTCH) -- examiner 1 display.
- **Candidate records** -- student master (SSTMST) or non-student candidate file (SXMCAN).
- **Grade** (GMGRD) and **Institution/Basic** (SGMBSE) -- grade name and instrument/institution display.
- **Payment history** (SPMPYHL3) and school tables (TBLSTR, TBLSTX) -- YMS payment gate.
- **Authority files** (SCHUALL1, SCHPAL, SCHUAL) -- user/program authority levels.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (CLP) | Available |
| DAT508 / DAT507 | Screen date, date conversion | Available |
| TBLF04 | Validate STTYPE table value | Available (MMSRC) |
| SST508 | Student / non-student name join | Available |
| ARR004 | Examiner name join | Available |
| SXM536 | Search application (Cmd 02) | Not found |
| SXM558 | Search schedule batch (Cmd 03) | Available (staged) |
| SXM557 | Result entry / update (per row) | Not found |

### Database Files Used

| File | Access |
|---|---|
| SXMEAP, SXMCAN, SSTMST, TCMST, SXMTCH, SXMENR | Read |
| SXMSDH | Read + UPDATE (auto-completion of header) |
| SXMSDD (via SXMSDDL1) | Read |
| SXMECA, SGMEXM, GMGRD, SGMBSE, TBLSTR, TBLSTX | Read |
| SPMPYHL3 | Read (payment check) |
| SCHUALL1, SCHPAL, SCHUAL, MENUCTL | Read |

## 9. Security and Authorization

- CLP: SGM580 'SCH' check, MINLVL 1, PRGNM 'SXM554'; exit unless CANCOD = 'OK'.
- Special authority: user level (SCHUALL1) compared against the level required by program
  'SXM557' (SCHPAL). Special authority permits working with 'C' (completed) application and
  detail records.
- The per-exam-centre authority check (SCHUAL) is deliberately disabled in code (commented
  out, 07 Mar 2011) because licencee schools are not in TBLSTR.
- This module writes only the SXMSDH header status; detail updates are delegated to SXM557.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Examination Application# not exist, please check ! |
| 02 | Schedule batch# cannot be blank ! |
| 03 | Schedule batch# not found, please check ! |
| 04 | Examination Code not found, please check ! |
| 05 | Examination schedule header rec not found. Pls check! |
| 06 | Application rec not in schedule status.Not allow to update. |
| 07 | Exam Header not in schedule status.Not allow to update. |
| 08 | Exam schedule for this application # not found. |
| 09 | Exam date > system date. Not allow to update. |
| 10 | Exam schedule header rec was VOID.Not allow to update. |
| 11 | Exam schedule detail is completed. Pls check. |
| 12 | You are not authorised to update this exam centre record. |
| 13 | Application rec status not 'C' or 'S'.Not allow to update. |
| 14 | Schedule detail rec with status 'S' or 'C' not found. |
| 15 | Application rec already completed.Please check. |
| 16 | Due to exam type you are not allow to update by batch. |
| 17 | Payment receipt not found. |
| 18 | Payment receipt was refunded. Not allow to update result. |

Messages 08, 12 and 18 are defined in the ERR table but no current logic path raises them
(08 is legacy; 12 was disabled on 07 Mar 2011; 18's branch re-uses message 17).

## 11. Known Gaps and Business Risks

- **SXM557 is not staged** (no folder, no README entry). The actual result update performed
  per selected row cannot be documented: "Unable to determine from source code." beyond the
  call parameters (batch#, sequence, application#, blank status -> 'OK'/not).
- **SXM536 is not staged** (SXM558, the Cmd 03 schedule-batch search, is now staged) -- the Cmd 02 search popup is undocumented
  beyond their return parameters.
- **ARR004** is staged; examiner name joining is documented from its call interface only.
- SCHPAL is chained with program name 'SXM557' although the running program is SXM554 --
  intentional family pattern (authority tied to the update program) but flagged.
- ERR messages 08, 12 and 18 are unreachable (see section 10).
- Physical definitions of the SX* files are not staged; field meanings are inferred from
  usage.

## 12. Considerations for Modernisation

- The authority-level comparison hard-codes 'SXM557'; keep this coupling documented or
  parameterise it.
- The header-completion scan re-reads all batch details after every update round; consider
  incremental counters.
- Restore or delete the dead exam-centre authority check and messages 08/12/18.
- Payment gate logic (status '3' + zero cash-discount offset) should be expressed as a named
  business rule, not inline indicator tests.
---
## Provenance

Copy+adapt of the S439 Exam Result Update document set (05_OUTPUT\01_Music_School_Administration\439_Exam_Result_Update\SXM554\), reissued for module S479 -- same program (SXM554CL / SXM554 / SXM554FM). Spot-check against 01_SOURCE_FILE\SXM554_Exam_Result_Update\ confirmed the auth section, file names and business-rule set are current. One stale item corrected: SXM558 (Cmd 03 schedule-batch search popup) is now staged under 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry and is marked Available in this set.
