# Exam History Records Entry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Exam History Records Entry** module (SXM580CL / SXM580 / SXM580FM),
module S516. Each story is traceable to source logic; acceptance criteria can be tested
directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Exam History Records Entry -- S516 |
| Primary Program | SXM580 (OPM RPG) |
| Controller | SXM580CL |
| Menu | Examination menu (Cmd 01 Return, Cmd 02 Srch Std Candidate, Cmd 03 Srch Non-Std Candidate, Cmd 07 Accept, Cmd 09 Add Candidate) |
| Access Level | SGM580 school-user check ('SCH', MINLVL 1, PRGNM SXM580) |
| Source Files | 01_SOURCE_FILE\SXM580_Exam_History_Records_Entry\ (SXM580.RPG, SXM580CL.CLP, SXM580FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Record exam history | US-001, US-002, US-003 |
| Epic 2: Candidate lookup | US-004 |
| Epic 3: Access control | US-005 |

## How to Access This Module

From the examination menu. SXM580CL authenticates the signed-on user through SGM580 and then
opens screen SXM580FM ("Exam Candidates History Record Entry") with Candidate Ref# and
Candidate Type as the input fields.

## Epic 1: Record exam history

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

## Epic 2: Candidate lookup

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
  available raises error 02 "Applicant Type must not be blank !"; a blank type or blank
  reference number raises errors 02 / 01 respectively.

Source: SXM580.RPG lines 78-113, 126-176, 178-244.

## Epic 3: Access control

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

## Known Gaps and Business Risks

- SXM581 and SXM582 (the command loop and the actual history record add) are not staged;
  their internal behaviour is "Unable to determine from source code."
- SXM524 (Cmd 03 non-standard search) is not staged; only its call parameters are known.
- The physical file holding the exam candidate history records is not referenced by this
  program; its name and layout are unknown from staged source.

## Considerations for Modernisation

- Document SXM581 / SXM582 before any migration; they own the writes.
- Standardise the table-prompt ('?') behaviour into a shared utility.
- Align "Candidate" (screen) and "Applicant" (messages) wording.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Copied+adapted from S477 set; S-No metadata 477 to 516 |