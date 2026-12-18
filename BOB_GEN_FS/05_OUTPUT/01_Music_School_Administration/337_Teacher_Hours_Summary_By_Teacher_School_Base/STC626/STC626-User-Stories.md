# Tchr Hrs Summary by Tchr Sch Bse
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Tchr Hrs Summary by Tchr Sch Bse module
(STC626) in plain business language. Each story states who the actor is, what they want
to do, why it matters to them, and the acceptance criteria that must be true for the
story to count as done.

All behaviour is traced to the staged source files: STC626CL.CLP, STC626.RPG,
STC626FM.DSPF. See the Known Gaps section for the defective school-authorisation code
that affects story US-002.

---

## Metadata

| Item | Value |
|---|---|
| Module | Tchr Hrs Summary by Tchr Sch Bse |
| Primary Program | STC626 |
| Controller | STC626CL |
| Menu | Teacher reporting area (Music School Administration) |
| Access Level | No CLP auth gate (no SGM580 / GETUSR); controlled by calling menu and IBM i object authority |
| Source Files | STC626CL.CLP (73L), STC626.RPG (469L), STC626FM.DSPF (99L) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Prepare the Report Request | US-001, US-002, US-003 |
| Epic 2: Submit and Cancel the Request | US-004, US-005 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. Navigate to the Teacher reporting menu area.
3. Select the Tchr Hrs Summary by Tchr Sch Bse option.
4. Complete the selection screen and press Cmd07 to submit, or Cmd01 to cancel.

---

## Epic 1: Prepare the Report Request

### US-001 | Open the Tchr Hrs Summary by Tchr Sch Bse selection screen

**As a** teacher report requester,
**I want to** open the selection screen for the teacher hours summary by school and
course base,
**so that** I can define exactly which schools and course bases to include in the report.

**Acceptance Criteria:**
- [ ] The screen title reads "Teaching Hrs Summary By Tchr Sch Bse" (TTL,1 in source).
- [ ] The screen shows fields for: Teacher School Base, Teacher Course Base, Report
      Month, and (blank by default) Run at Date / Run at Time.
- [ ] Unselected optional fields show the hint "(Blank = all)" (DSC,1); after a multi
      selection they show "Multi-selected" (DSC,2).
- [ ] The screen shows the current date (century-inclusive) and time in the header.
- [ ] The user can press Cmd01 (Return), Cmd02 (Multi School), Cmd04 (Multi Course Base)
      and Cmd07 (Accept Selections) as labelled on the screen.
- [ ] The system resolves the signed-on user's user number from the user preference
      table at start-up (used by the school authorisation logic).

---

### US-002 | Choose the report scope: single or multiple schools and course bases, or all

**As a** teacher report requester,
**I want to** limit the report to specific schools and course bases -- or run it for
every school / every course base --
**so that** the summary covers exactly the area I am responsible for.

**Acceptance Criteria:**
- [ ] Entering a single school number that exists in the school master displays the
      school name beside the number.
- [ ] Entering a school number that does not exist shows the error "Teacher school base
      selected does not exist." and the field must be corrected.
- [ ] Cmd02 opens the multi-school selection (SST632). If one or more schools are
      selected, the school field is blanked, write-protected, and shows "Multi-selected";
      if none are selected it reverts to "(Blank = all)". SST632 applies its own
      per-user school authorisation.
- [ ] Leaving the school field blank queues ALL schools for the report (flag 'A').
- [ ] Entering a single course base that exists in the course base master displays the
      base description beside the number.
- [ ] Entering a course base that does not exist shows the error "Teacher course base
      selected does not exist." and the field must be corrected.
- [ ] Cmd04 opens the multi-course-base selection (SST681). If one or more bases are
      selected, the course base field is write-protected and shows "Multi-selected";
      otherwise it reverts to "(Blank = all)".
- [ ] Leaving the course base field blank queues all TOP-LEVEL course bases (bases with
      no sub-base, category, or sub-category).
- [ ] A single value and a multi-selection are mutually exclusive on one run: choosing
      multi clears the single value.
- [ ] CAVEAT (defect in staged source): the per-user school authorisation test for a
      single school is left active while its data source was commented out on 05/03/2012.
      In the staged source this rejects every single-school entry with "You are not
      authorised to access this school." The live behaviour is "Unable to determine from
      source code." See BR-015 in the Business Rules Wiki.

---

### US-003 | Set the report month and an optional scheduled run date and time

**As a** teacher report requester,
**I want to** choose the report month and optionally schedule the report for a later
date and time,
**so that** the report can be produced on demand or at a convenient moment without me
staying at the terminal.

**Acceptance Criteria:**
- [ ] The report month is mandatory; a blank month is rejected with "Report month must
      not be blank !".
- [ ] The report month must be a real year-month in YYYYMM format, otherwise "Report
      month must be in YYYYMM format." is shown.
- [ ] The report month must fall inside the permitted year range maintained by the
      system; an out-of-range value shows the message returned by the date range utility.
- [ ] Future months ARE accepted: the "month <= current month" check was deliberately
      disabled on 28/10/2003 ("Allow user to run any month").
- [ ] If Run at Date is left blank, Run at Time must also be blank (the date is
      re-validated and "Invalid Run at Date entered." is shown if only the time is set).
- [ ] An entered Run at Date must be a valid calendar date within the permitted year
      range and not earlier than today ("Invalid Run at Date entered." / "Run at Date
      cannot be before Current Date.").
- [ ] An entered Run at Time must be between 000000 and 235959 with valid minutes and
      seconds, and if the date is today it must be later than the current time ("Invalid
      Run at Time entered.").
- [ ] If both Run at Date and Run at Time are blank, the report is submitted immediately.

---

## Epic 2: Submit and Cancel the Request

### US-004 | Submit the teaching hours summary report as a background batch job

**As a** teacher report requester,
**I want to** press Accept and have the report submitted as a background batch job,
**so that** I am not kept waiting at the terminal while the report is produced.

**Acceptance Criteria:**
- [ ] On Cmd07 (with all validations passing), the selected schools are written to the
      school work file member (WRKDLC) and the selected course bases to the course work
      file member (WRKDPT).
- [ ] The controller resolves the target job queue from system option 9322 (via the
      shared option utility MENU16).
- [ ] The report program STC627JQ is submitted as a background job named STC627JQ,
      receiving the report month and the work-file member name.
- [ ] If a Run at Date was entered, the job is scheduled on that date and time
      (SCDDATE/SCDTIME); otherwise it runs immediately.
- [ ] A confirmation message is displayed (via the job-queue message utility MSGJOBQ
      with key 'TCH_HRS2') and the user's session returns to normal work.
- [ ] No report content is produced inside the user's interactive session.
- [ ] All file overrides are released (DLTOVR *ALL) when the controller ends.

---

### US-005 | Cancel the request without leaving partial selections behind

**As a** teacher report requester,
**I want to** press Return at any point to cancel,
**so that** no half-entered selection data remains in the shared work files.

**Acceptance Criteria:**
- [ ] Cmd01 sets the cancel code; the controller then deletes the temporary members from
      both work files (WRKDLC and WRKDPT) before ending.
- [ ] After a cancel, no work file member created for this session remains, and no job
      is submitted.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| DEFECTIVE school authorisation code | The 05/03/2012 change commented out the SCHUAL/SGM527 authorisation check but left the result test (OUTCDA) active. In the staged source every single-school entry is rejected and the all-school queue writes nothing; the staged source cannot compile. Live behaviour is "Unable to determine from source code." |
| No authentication gate at entry | STC626CL performs no School User check. Anyone with menu access and execute authority on the CLP can submit reports. |
| Future months accepted | The "month <= current month" check was deliberately removed (28/10/2003). |
| Report program not in staging | STC627JQ is not staged; its layout and internal rules cannot be documented. |
| Multi-course-base program not in staging | SST681 is not staged; its selection rules cannot be documented. |
| Member utilities missing | MBRGET/ADDMBR/ZAPMBR are not in the staged source library; the module depends on them at runtime. |

---

## Considerations for Modernisation

1. Repair the school authorisation design (restore SCHUAL + SGM527 properly, or remove
   the OUTCDA tests and the commented remnants). Do not migrate the half-applied
   05/03/2003 change as-is.
2. Add an entry authentication gate (SGM580 or equivalent) consistent with STC597/STC651.
3. Replace the member-based work file pattern with per-session parameters or a
   per-session table with automatic cleanup.
4. Replace "blank = all" table replication with a scope flag plus an explicit list.
5. Document (or restore) the future-month allowance as an explicit business rule.
6. Centralise the job queue (option 9322).

---

*End of STC626 User Stories (Business View v2.0)*
*User stories traced to local source: STC626.RPG, STC626CL.CLP, STC626FM.DSPF*
*Document standard: Business View v2 | December 2026*
