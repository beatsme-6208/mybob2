# Exam Result Update
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Exam Result Update** module (SXM554CL / SXM554 / SXM554FM). Each
story is traceable to source logic; acceptance criteria can be tested directly against the
running module.

## Metadata

| Item | Value |
|---|---|
| Module | Exam Result Update (S479 -- copy+adapt of the S439 set) |
| Primary Program | SXM554 (OPM RPG) |
| Controller | SXM554CL |
| Menu | Examination menu (Cmd 01 Return, Cmd 02 Srch Application, Cmd 03 Srch Schedule Batch#, Cmd 06 Select All, Cmd 07 Accept, X Sel records) |
| Access Level | SGM580 school-user check ('SCH', MINLVL 1, PRGNM SXM554) + special authority derived from user level vs SXM557 program level |
| Source Files | 01_SOURCE_FILE\SXM554_Exam_Result_Update\ (SXM554.RPG, SXM554CL.CLP, SXM554FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Record exam results | US-001, US-002 |
| Epic 2: Authority and gates | US-003, US-005 |
| Epic 3: Batch completion | US-004 |

## How to Access This Module

Start SXM554CL from the examination menu. Screen 1 ("Examination Result Update") accepts an
Exam Application# or a Schedule Batch#, with Cmd 02 / Cmd 03 search popups. After validation,
screen 2 lists the schedule details (batch #, seq, application #, candidate #, name, grade,
instrument/institution, status) for row selection with 'X'.

## Epic 1: Record exam results

### US-001 | Update results from a single exam application

As an examination administration user,
I want to open result update for one exam application,
so that I can record the candidate's result without touching the whole batch.

Acceptance Criteria:
- The application number must exist (else error 01); the candidate name is resolved by type
  (student via student master, non-student via candidate file).
- The application must be in status 'S' (or 'S'/'C' with special authority); errors 06 / 13 /
  15 apply.
- A qualifying schedule detail must exist ('S', or 'C' with authority; 'V' skipped); errors
  11 / 14 apply.
- The exam date must not be later than the system date (error 09).
- For YMS schools the payment receipt must exist and be payable (error 17).
- On acceptance the program calls SXM557 once for the application's detail; SXM557's own
  screens are not staged ("Unable to determine from source code." beyond the call).

### US-002 | Update results for a whole schedule batch

As an examination administration user,
I want to open the candidate list of a schedule batch and mark several rows,
so that I can drive result entry for the whole sitting in one session.

Acceptance Criteria:
- The batch number is mandatory (error 02) and must exist (error 03); a voided header raises
  error 10; a non-'S' header raises error 07 without special authority.
- The exam category must have the "take all subjects" flag 'Y' for batch updates (error 16).
- The browse list skips voided details; Cmd 06 marks all rows with 'X'; Enter calls SXM557
  per marked row (batch#, sequence, application#).
- Rows whose SXM557 call fails stop further processing and the list is reloaded.

## Epic 2: Authority and gates

### US-003 | Be limited by authority on completed records

As an examination administration user,
I want completed ('C') records to be updatable only when I hold the higher authority level,
so that results cannot be changed casually after completion.

Acceptance Criteria:
- Special authority is granted when the user's level in the school-user authority file is
  greater than or equal to the level required by program 'SXM557' (SCHPAL chain).
- Without it, applications and details in status 'C' are blocked (errors 15 and 11); with it
  they are allowed.

### US-005 | Be blocked when payment is missing or the exam has not happened yet

As an examination administration user,
I want the module to refuse updates for unpaid YMS applications and for future exams,
so that results are only recorded against settled, held exams.

Acceptance Criteria:
- YMS school (TBLSTX flag 'Y') applications without a payable payment receipt in SPMPYHL3
  raise error 17 and return to screen 1.
- An exam schedule date later than the system date raises error 09 on both routes.

## Epic 3: Batch completion

### US-004 | Have the batch header completed automatically

As an examination administration user,
I want the schedule batch to be marked completed once every candidate detail is completed,
so that the batch closes without manual header maintenance.

Acceptance Criteria:
- After at least one successful detail update, the program re-reads the batch's details,
  skipping voided records.
- If every remaining detail is in status 'C', the schedule header is updated to status 'C'
  with the current date, time and the user's number.
- If any non-voided detail is not 'C', the header is left unchanged.

## Known Gaps and Business Risks

- SXM557 (the actual result update) and SXM536 (application search popup) are not staged; their
  internal behaviour is "Unable to determine from source code."
- The exam-centre authority check is disabled in code (commented out 07 Mar 2011); error 12
  is unreachable.
- ERR messages 08 and 18 are unreachable.
- SCHPAL is keyed on 'SXM557' while running SXM554 -- documented verbatim as an intentional
  family pattern.

## Considerations for Modernisation

- Parameterise the hard-coded 'SXM557' authority key.
- Replace the post-update full re-scan of batch details with incremental completion tracking.
- Remove or restore the dead authority check and messages.
---
## Provenance

Copy+adapt of the S439 Exam Result Update document set (05_OUTPUT\01_Music_School_Administration\439_Exam_Result_Update\SXM554\), reissued for module S479 -- same program (SXM554CL / SXM554 / SXM554FM). Spot-check against 01_SOURCE_FILE\SXM554_Exam_Result_Update\ confirmed the auth section, file names and business-rule set are current. One stale item corrected: SXM558 (Cmd 03 schedule-batch search popup) is now staged under 01_SOURCE_FILE\SXM558_Exam_Schedule_Batch_Enquiry and is marked Available in this set.
