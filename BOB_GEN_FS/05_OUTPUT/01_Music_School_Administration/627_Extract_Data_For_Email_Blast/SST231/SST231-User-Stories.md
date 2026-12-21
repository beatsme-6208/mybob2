# Extract Data For Email Blast
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Extract Data For Email Blast** module
(menu S627, program SST231 / controller SST231CL). Every story is traceable to the
staged source (`SST231CL.CLP`, `SST231.RPG`, `SST231FM.DSPF`). Acceptance criteria are
written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S627 -- Extract Data For Email Blast |
| Primary Program | SST231 |
| Controller | SST231CL |
| Menu | S627 Extract Data For Email Blast |
| Access Level | Menu and IBM i object authority only; in-program record checks (MENUCTL, MENUPRF, TBLSTR user-school link, SGM527 cross-school check). No SGM580/GETUSR call in the staged entry path |
| Source Files | SST231CL.CLP (83L), SST231.RPG (529L), SST231FM.DSPF (130L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Session Setup | US-001, US-002 |
| Epic 2: Defining the Extraction Scope | US-003, US-004, US-005 |
| Epic 3: Choosing the Records to Extract | US-006, US-007 |
| Epic 4: Scheduling the Run | US-008 |
| Epic 5: Submission and Cancellation | US-009, US-010, US-011 |

## How to Access This Module

Menu S627 "Extract Data For Email Blast" runs controller SST231CL. There is no
SGM580/GETUSR authorisation call in the staged entry path; access is enforced by the
calling menu and IBM i object authority, plus in-program record checks. The controller
prepares a per-session work-file member and the user sees a single entry screen with the
date/time banner, the title "Active Student Name/Email Download", and fields for school,
course unit, active month From/To, the two consent options, the duplicate-elimination
flag, and the optional run-at date/time.

## Epic 1: Access and Session Setup

### US-001 | Have my access controlled for this module
As a **school administration user**, I want my access to this module controlled, so
that only authorised users can scope and submit email blast extractions.
Acceptance criteria:
- The staged entry path (controller CLP) contains no SGM580/GETUSR authorisation call;
  access is enforced by the calling menu and IBM i object authority.
- At program start the menu control record is chained (no failure handling is visible
  in the staged source).
- My per-user preference record is chained by my user ID; my internal user number is
  used for the school link check.
- A school I enter in single mode must have a user-school link record for me; otherwise
  the error "School code does not exist." is shown and I must re-enter.
- A school I enter in single mode must also pass the cross-school authorisation check
  (SGM527, called with my user number and the school code); otherwise the error "You
  are not authorised to access this school." is shown and I must re-enter.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary
selection work files, so that a previous or interrupted run can never mix its
selections into my extraction.
Acceptance criteria:
- The controller obtains a free work-file member name and adds members to the course
  unit and school selection work files, overriding both to that member.
- On cancel, all overrides are removed and both members are zapped.
- On accept, overrides are removed but the members are kept, and the member name is
  passed to the submitted extraction job so the job reads exactly my selections.

## Epic 2: Defining the Extraction Scope

### US-003 | Define the school scope of the extraction
As a **school administration user**, I want to limit the extraction to my school(s), so
that the email blast data is produced only for the schools I intend.
Acceptance criteria:
- I can enter a single school number; the school name is displayed against it; the
  number must have a user-school link record for me and must pass the cross-school
  authorisation check (SGM527; error 16 otherwise).
- Cmd 02 opens the multi-school selection (SST632); when stores are selected the school
  field is locked and the label shows "Multi-selected".
- When nothing is selected, the label shows "(Blank = all authorised schools)" and the
  extraction is scoped to all authorised schools.

### US-004 | Define the course unit scope of the extraction
As a **school administration user**, I want to limit the extraction to specific course
units, so that I can target a single course or a group of courses.
Acceptance criteria:
- I can enter a single course unit code; its description is displayed; the code must
  exist and carry an existing course code (errors 02 / 17 otherwise).
- Cmd 04 opens the multi course unit selection (SST633); when course units are selected
  the course unit field is locked and the label shows "Multi-selected".
- When nothing is selected, the label shows "(Blank = all)" and the extraction is
  scoped to all course units.

### US-005 | Define the active month range
As a **school administration user**, I want to bound the extraction to an active month
range, so that only students active in that period are extracted.
Acceptance criteria:
- The Active Month From field defaults to the current month (YYYYMM).
- Both From and To are mandatory; each must be a valid YYYYMM month within the allowed
  year range (errors 09 / 10).
- To must be >= From (error 18).
- The screen reminds me that only students with student end date = 0 are selected.

## Epic 3: Choosing the Records to Extract

### US-006 | Choose the consent option for the record selection
As a **school administration user**, I want to choose whether the extraction is limited
to students who consented to marketing emails, so that I comply with consent rules or
explicitly include everyone.
Acceptance criteria:
- Exactly one of the two options may be marked with 'X': "CONSENT to receive marketing
  emails" or "ALL records included NOT CONSENT to receive marketing emails".
- At least one option must be marked (error 03); both may not be marked (error 19);
  only 'X' or blank is accepted (error 04).
- Per the source header: the consent option extracts consent-file records with
  cumulative flags 1, 2, 5, 6; the not-consent option extracts all. The filtering itself
  happens in the extraction job, which is not staged ("Unable to determine from source
  code.").

### US-007 | Choose whether to eliminate duplicate students
As a **school administration user**, I want to choose whether duplicate student
numbers are eliminated in the extracted data, so that the same student is not emailed
more than once.
Acceptance criteria:
- The "Eliminates duplicate Student#" flag must be answered Y or N (error 20
  otherwise).
- The choice is passed to the extraction job; the de-duplication behaviour itself is
  "Unable to determine from source code." (job program not staged).

## Epic 4: Scheduling the Run

### US-008 | Run the extraction now or schedule it for later
As a **school administration user**, I want to either submit the extraction
immediately or schedule it for a later date/time, so that I can batch several
extractions or run them overnight.
Acceptance criteria:
- Leaving both run-at date and time blank submits the job immediately.
- A run-at date is validated: valid DDMMYYYY, within the allowed year range, and not
  before the current date (errors 05 / 06).
- A run-at time is validated: required when a date is entered (error 07), valid HHMMSS
  (error 08), and later than the current system time if the date is today (error 08).
- A scheduled run is submitted with the schedule date/time attached to the job.

## Epic 5: Submission and Cancellation

### US-009 | Accept the selections and submit the extraction job
As a **school administration user**, I want one Accept action to hand over the whole
selection for extraction, so that submission is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept Selections) writes the single-mode school and course unit selections to
  the session work files (multi-mode selections were already written by the selection
  programs), and the program returns status 'ACCEPT'.
- The controller resolves the target job queue from system control option 9322 (via
  MENU16) and submits job SST232JQ with the month range, scope flags, consent options,
  no-duplicate flag and the session work-file member name.
- The extraction job program (SST232JQ) is not staged; its extraction behaviour is
  "Unable to determine from source code."

### US-010 | See the submitted job status message
As a **school administration user**, I want immediate feedback that the job was picked
up by the job queue, so that I know the extraction was queued.
Acceptance criteria:
- After the SBMJOB the controller calls MSGJOBQ with the job name (SST232JQ) and the
  job queue status messages are reported to me.

### US-011 | Cancel out without submitting any job
As a **school administration user**, I want to leave the module at any point without
submitting, so that a mistaken selection cannot be extracted.
Acceptance criteria:
- Cmd 01 (Return) ends the run with status 'CANCEL'; no job is submitted.
- The controller removes all file overrides and zaps both work-file members.

## Known Gaps and Business Risks

- The extraction job program SST232JQ is not staged; the actual data extraction, the
  SSMAIL consent filtering, the end-date-zero filter, the de-duplication, and the output
  format cannot be verified ("Unable to determine from source code.").
- Support programs not staged (behaviour documented from call sites only): SST632,
  SST633, MENU16, SGM525, DAT505, DAT506, DATGET, DATCHG, IDATE. MBRGET, ADDMBR and
  ZAPMBR exist only as 3-line staged stubs.
- There is no SGM580/GETUSR gate in the staged entry path; the in-program school gates
  are the TBLSTR user-school link record and the active SGM527 cross-school check
  (error 16). Anomaly: the SCHUAL chain preceding the SGM527 call in CHKSTR is
  commented out (change ID 29022), so the SGM527 call runs unconditionally after the
  link check succeeds.
- The school selection work file name differs between the controller (WRKLC) and the
  RPG file specification (WRKDLC); the effective file cannot be confirmed from the
  staged source.

## Considerations for Modernisation

- Add a standard authorisation gate (or document why menu/object authority plus the
  in-program record checks are sufficient); investigate the commented-out SCHUAL chain
  (change ID 29022) before migration and confirm the unconditional SGM527 call is the
  intended behaviour.
- Surface the target job queue name on screen so the user knows where the job will run.
- Provide an acknowledgement (job ID / message) for scheduled runs, since the only
  feedback today is the MSGJOBQ report.
- Resolve the WRKLC/WRKDLC name discrepancy and clean the stale display file text
  ("Event performance reporting selection screen") and unused error texts.
- Move the consent flag mapping (cumulative flags 1/2/5/6) into configuration or a data
  dictionary rather than a code comment.
