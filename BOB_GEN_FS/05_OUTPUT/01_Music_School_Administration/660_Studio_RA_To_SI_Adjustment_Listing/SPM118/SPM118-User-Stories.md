# Studio RA To SI Adjustment Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Studio RA To SI Adjustment
Listing** module (menu S660, program SPM118 / controller SPM118CL). Every
story is traceable to the staged source (`SPM118CL.CLP`, `SPM118.RPG`,
`SPM118FM.DSPF`). Acceptance criteria are written to be testable against the
documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S660 -- Studio RA To SI Adjustment Listing |
| Primary Program | SPM118 |
| Controller | SPM118CL |
| Menu | S660 Studio RA To SI Adjustment Listing |
| Access Level | None at controller level (menu + IBM i object authority only); per-school check via SGM527 for a typed school |
| Source Files | SPM118CL.CLP (72L), SPM118.RPG (387L), SPM118FM.DSPF (103L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Security | US-001, US-002 |
| Epic 2: Choosing Schools | US-003, US-004, US-005 |
| Epic 3: Choosing Reports and Scheduling | US-006, US-007 |
| Epic 4: Submission and Confirmation | US-008, US-009 |

## How to Access This Module

Menu option S660 "Studio RA To SI Adjustment Listing" runs controller
SPM118CL. The controller prepares a unique per-run work file member and opens
a single screen (green-screen title: 'Event performance reporting selection
screen') carrying the title "Studio RA Adj To SI Listings". The screen offers:
a School field (blank, a school number, or a multi-school selection via
Cmd 02), a Report Month field (YYYYMM), two report choices ("1. Details by
School,Student/Payee#" and "2. Summary By School"), an optional Run at Date
(DD/MM/YYYY) and Run at Time (HH:MM:SS), and the command hints "Cmd 01 =
Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections". The system
date and time are shown in the header.

## Epic 1: Entry and Security

### US-001 | Understand that no program-level authority gate exists in this
### module
As a **school administration user**, I want to know exactly what access
controls apply before this listing can be requested, so that I can rely on
the right safeguards.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I run menu option S660, when the controller starts, then it performs
  no program-level user authority check (no SGM580/GETUSR call in the staged
  controller).
- Given I am signed in, when I select the menu option, then entry depends on
  the calling menu and on IBM i object authority (flagged as a deviation from
  sibling modules).
- Given I type a single school number, when the screen validates, then my
  authority for that school is checked and a not-authorised school is
  rejected with "You are not authorised to access this school."
Business Rules Covered: BR-001, BR-005
Notes for Business Owners: the absence of a controller-level gate is a
documented deviation; see Known Gaps.

### US-002 | Choose the report month and have it validated
As a **school administration user**, I want to state which month the studio
RA to SI adjustment listing should cover, so that I get the right financial
period.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I enter the Report Month as six digits in
  YYYYMM form, then the value is accepted when valid.
- Given a blank/zero report month, when the screen validates, then "Report
  month must not be blank !" is shown and I can re-enter.
- Given an impossible month (for example month 13), when the screen
  validates, then "Report month must be in YYYYMM format." is shown.
- Given a year outside the allowed year range (system options 9911 to 9912),
  when the screen validates, then "Year MUST be within <from> and <to>." is
  shown.
- Given a report month later than the current month, when the screen
  validates, then "Report month must be <= system month." is shown.
- Given a valid report month, when I accept, then it is passed to the batch
  listing job.
Business Rules Covered: BR-006, BR-007, BR-013

## Epic 2: Choosing Schools

### US-003 | Select a single school and have it checked for existence and my
### authority
As a **school administration user**, I want to limit the listing to one
school by typing its number, so that I get a school-specific report.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I type a school number, when the screen validates, then the number is
  looked up in the school table.
- Given the school does not exist, when the screen validates, then "School
  selected does not exist." is shown and I can re-enter.
- Given the school exists, when the screen validates, then the school name is
  shown beside the number and my authority for the school is checked.
- Given I am not authorised for the school, when the screen validates, then
  "You are not authorised to access this school." is shown.
- Given a valid, authorised school, when I accept, then the school is stored
  for the batch job and the listing covers that school only.
Business Rules Covered: BR-003, BR-004, BR-005, BR-013

### US-004 | Select several schools at once with the multi-school selector
As a **school administration user**, I want to pick several schools in one
pass, so that one print job covers all of them.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I press Cmd 02 (Multi School), when the selector opens, then I can
  choose one or more schools.
- Given I select at least one school, when I return to the screen, then the
  school line shows "Multi-selected", the school field is write-protected,
  and the selected schools are held for the batch job.
- Given I make no selection in the selector, when I return to the screen,
  then the school field reverts to the "(Blank = all authorised schools)"
  state.
- Given "Multi-selected", when I accept, then the batch job covers the
  selected schools.
Business Rules Covered: BR-003, BR-013

### US-005 | Leave the school field blank to run for all authorised schools
As a **school administration user**, I want to leave the school field blank
to run the listing for all schools I am authorised for, so that I get a full
picture without extra effort.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given the school field is blank, when the screen validates, then no school
  existence or authority check is made for a specific school.
- Given a blank school field, when I accept, then the batch job is told the
  scope is "all authorised schools" and no school is written to the work
  file by the screen program.
Business Rules Covered: BR-003, BR-013

## Epic 3: Choosing Reports and Scheduling

### US-006 | Choose which report layout(s) to include
As a **school administration user**, I want to choose the details report, the
summary report, or both, so that I print exactly what I need.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given the entry screen, when I mark report 1 ("Details by
  School,Student/Payee#") and/or report 2 ("Summary By School") with the
  letter 'X', then those layout(s) are included in the batch job.
- Given I mark neither report, when the screen validates, then "At least one
  report must be selected." is shown and I can re-enter.
- Given at least one marked report, when I accept, then the report choices
  are passed to the batch job.
Business Rules Covered: BR-008, BR-013

### US-007 | Schedule the print job for a later date and time
As a **school administration user**, I want to enter a future Run at Date and
Run at Time so that the listing is printed by the batch system at a
convenient moment.
Priority: P1 | Confidence: High
Acceptance criteria:
- Given I leave both the Run at Date and the Run at Time blank, when I
  accept, then the job is submitted immediately to the batch queue.
- Given I enter a Run at Time but leave the Run at Date blank, when the
  screen validates, then "Invalid Run at Date entered." is shown.
- Given I enter a Run at Date, when the screen validates, then it must be a
  valid calendar date in the allowed year range and not before the current
  date; failures show "Invalid Run at Date entered." or "Run at Date cannot
  be before Current Date." (or the year range message).
- Given I enter a Run at Date but leave the Run at Time zero, when the
  screen validates, then "Run at Time can only be 0 if the Run at Date is
  blank." is shown.
- Given I enter an out-of-range Run at Time (or one already past on the
  current date), when the screen validates, then "Invalid Run at Time
  entered." is shown. (See Business Rules BR-012 for the defect observation
  on the staged minute/second checks.)
- Given a valid run date and time, when I accept, then the controller
  schedules the batch job for that date and time.
Business Rules Covered: BR-009, BR-010, BR-011, BR-012, BR-013

## Epic 4: Submission and Confirmation

### US-008 | Have the print job submitted to the correct batch queue and see
### confirmation
As a **school administration user**, I want the print job to go to the job
queue configured for this purpose, with a confirmation display, so that I
know the request was taken.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I accept with Cmd 07, when the controller submits, then it looks up
  system option 8228 (via MENU16) and uses its value as the batch job queue
  name.
- Given the submission, when the job is queued, then it runs the listing
  program SPM119JQ (job name SDO_RACI) with the report month, the two report
  flags, the school-scope flag, and the per-run work file member name; the
  report layouts themselves are produced by that batch program (not staged).
- Given both run date and time are blank, when the job is queued, then it
  runs immediately; otherwise it runs at the scheduled date and time.
- Given the job is queued, when the controller finishes, then it displays the
  job-queue status (MSGJOBQ).
Business Rules Covered: BR-013

### US-009 | Cancel out without submitting any print job
As a **school administration user**, I want to leave the module at any point
without submitting a print job, so that a mistaken entry cannot trigger a
batch run.
Priority: P0 | Confidence: High
Acceptance criteria:
- Given I press Cmd 01 (Return) at any time before acceptance, when the
  module ends, then no job is submitted and the per-run work file member is
  removed.
- Given a validation failure, when the screen re-displays, then no job has
  been submitted; I can correct the input and retry.
Business Rules Covered: BR-014

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No controller authority check | The module has no SGM580/GETUSR gate; access depends on the calling menu and object authority (deviation from sibling modules) | US-001 |
| Batch listing not staged | SPM119JQ is not staged; the actual report layouts (details, summary) and printer routing cannot be documented | US-008 |
| Run time validation defect | As staged, run times with non-zero hours/minutes (e.g. 09:00:00) fail validation; only 00:00:SS appears to pass the staged checks | US-007 |
| Job queue option is data | Option 8228 names the batch queue; if missing/blank, behaviour falls back to the default queue; queue submission failures are not checked | US-008 |
| Stale heading and job name | The screen heading says "Event performance reporting selection screen" and the job is named SDO_RACI, both apparently inherited from a copied module | US-008 |
| Shared work file | The hand-off work file (WRKDLC) is shared; per-run isolation relies on a unique member name and file override | US-003, US-004, US-005, US-008 |

## Considerations for Modernisation

1. Add the standard school-user authority check (SGM580 or equivalent) to the
   controller so the module is gated like its siblings.
2. Fix the run time minute/second extraction (use MOD 100) so normal clock
   times can be scheduled.
3. Correct the green-screen heading and job name to match the studio RA to SI
   module.
4. Add error checking around the job queue lookup and job submission with a
   clear user-facing failure message.
5. Stage SPM119JQ and its printer file so the report layouts can be
   documented and tested.
6. Replace the shared work file hand-off with a job-specific parameter list
   or temporary object to reduce coupling.
