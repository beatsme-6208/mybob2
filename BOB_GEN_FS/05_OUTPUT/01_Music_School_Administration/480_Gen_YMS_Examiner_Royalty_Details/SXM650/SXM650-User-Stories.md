# Gen YMS Examiner Royalty Details
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Gen YMS Examiner Royalty Details** module (SXM650CL / SXM650 /
SXM650FM), module S480. Each story is traceable to source logic; acceptance criteria can be
tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Gen YMS Examiner Royalty Details -- S480 |
| Primary Program | SXM650 (OPM RPG) |
| Controller | SXM650CL |
| Menu | Examination menu (Cmd 01 Return, Cmd 03 Srch Exam, Cmd 06 Select All, Cmd 07 Accept) |
| Access Level | SGM580 school-user check ('SCH', MINLVL 1, PRGNM SXM650) + per-school SGM527 access check |
| Source Files | 01_SOURCE_FILE\SXM650_Gen_YMS_Examiner_Royalty_Details\ (SXM650.RPG, SXM650CL.CLP, SXM650FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Build the royalty selection list | US-001, US-002 |
| Epic 2: Work with the selection list | US-003 |
| Epic 3: Access control | US-004 |

## How to Access This Module

From the examination menu. SXM650CL authenticates the signed-on user through SGM580 and then
starts SXM650 (no parameters -- the program reads the user id from the job). Screen SXM650FM
("Examiner Payment/Royalty Generation") takes Exam Code and Exam Period (YYYYMM) as inputs
and shows a selection subfile (Sel / Batch / School / Examination date / Number Of
Candidates).

## Epic 1: Build the royalty selection list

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

## Epic 2: Work with the selection list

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

## Epic 3: Access control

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

## Known Gaps and Business Risks

- SXM649 (royalty generation), SXM671 (detail view) and SXM505 (exam search) are not staged;
  their internal behaviour is "Unable to determine from source code."
- Cmd 03 miss keeps stale exam number/name and silently reloads the list.
- The SXMEPR 'V' status rule skips a header only when a non-'V' record is encountered; an
  empty result group lets the header proceed.
- CF04 / CF05 are defined on the screen but unhandled in the program.

## Considerations for Modernisation

- Document SXM649 / SXM671 / SXM505 before any migration; SXM649 owns the writes.
- Clarify the SXMEPR 'V' rule and the Cmd 03 miss behaviour.
- Remove or implement the unused function keys.