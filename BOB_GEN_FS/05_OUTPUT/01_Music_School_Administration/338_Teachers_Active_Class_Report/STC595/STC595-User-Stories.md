# Teachers' Active Class Report
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Teachers' Active Class Report module
(STC595) in plain business language. Each story states who the actor is, what they want
to do, why it matters to them, and the acceptance criteria that must be true for the
story to count as done.

All behaviour is traced to the staged source files: STC595CL.CLP, STC595.RPG,
STC595FM.DSPF.

---

## Metadata

| Item | Value |
|---|---|
| Module | Teachers' Active Class Report |
| Primary Program | STC595 |
| Controller | STC595CL |
| Menu | Teacher reporting area (Music School Administration) |
| Access Level | No CLP auth gate (no SGM580 / GETUSR); controlled by calling menu and IBM i object authority |
| Source Files | STC595CL.CLP (85L), STC595.RPG (659L), STC595FM.DSPF (145L) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Prepare the Report Request | US-001, US-002, US-003, US-004 |
| Epic 2: Submit and Cancel the Request | US-005, US-006 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. Navigate to the Teacher reporting menu area.
3. Select the Teachers' Active Class Report option.
4. Complete the selection screen and press Cmd07 to submit, or Cmd01 to cancel.

---

## Epic 1: Prepare the Report Request

### US-001 | Open the Teachers' Active Class Report selection screen

**As a** teacher report requester,
**I want to** open the selection screen for the teachers' active class report,
**so that** I can define exactly which companies, schools, courses, days and teachers
the report will cover.

**Acceptance Criteria:**
- [ ] The screen title reads "Teachers' Active Class Report" (TTL,1 in source).
- [ ] The screen shows fields for: Company, School, Course, Day, Teacher # (hidden when
      multi-company), Report Month, Records Retrieve From, and (blank by default)
      Report Run At Date / Time.
- [ ] Unselected optional fields show the hint "(Blank = all)" (DSC,1); after a multi
      selection they show "Multi-selected" (DSC,2).
- [ ] The screen shows the current date (century-inclusive) and time in the header.
- [ ] The user can press Cmd01 (Return), Cmd02 (Multi Company), Cmd03 (Multi School),
      Cmd04 (Multi Course), Cmd05 (Multi Day), Cmd06 (Search Teacher#, only when not
      multi-company) and Cmd07 (Accept) as labelled on the screen.

---

### US-002 | Choose the report scope across company, school, course, day and teacher

**As a** teacher report requester,
**I want to** limit the report to specific companies, schools, courses, days and
teachers -- or run it for all --
**so that** the active class report covers exactly the area I am responsible for.

**Acceptance Criteria:**
- [ ] Entering a single company number that exists in the company master displays the
      company name; an unknown number shows "Company entered does not exist."
- [ ] Cmd02 opens the multi-company selection (STC586); selections blank/write-protect
      the field and show "Multi-selected"; none -> "(Blank = all)".
- [ ] Entering a single school number that exists in the school master displays the
      school name; an unknown number shows "School entered does not exist."
- [ ] Cmd03 opens the multi-school selection (SST632) with the same echo behaviour.
- [ ] Entering a single course code that exists in the course control table displays the
      description; an unknown code shows "Course code selected does not exist."
- [ ] Cmd04 opens the multi-course selection (SST640) with the same echo behaviour.
- [ ] Entering a single day code that exists in the day table displays the day
      description; an unknown code shows "Day code does not exist."
- [ ] Cmd05 opens the multi-day selection (SST846) with the same echo behaviour.
- [ ] Leaving a scope field blank queues ALL values of that dimension for the report
      (all days = all ACTIVE day entries).
- [ ] A single value and a multi-selection are mutually exclusive on one run: choosing
      multi clears the single value.

---

### US-003 | Find a teacher by name/number using the teacher search

**As a** teacher report requester,
**I want to** search for a teacher by name, number, telephone or pager,
**so that** I can scope the report to one teacher without knowing the teacher number.

**Acceptance Criteria:**
- [ ] The Teacher # field and the Search Teacher# key are visible only when
      multi-company is NOT active.
- [ ] Cmd06 opens the common teacher search subfile (STC501); selecting a teacher fills
      the Teacher # field and echoes the teacher's full name.
- [ ] A manually entered teacher number that exists in the teacher master displays the
      teacher's full name.
- [ ] A teacher number that does not exist shows "Teacher# does not exist."
- [ ] Leaving the field blank means ALL teachers (shown as "(Blank = all)").
- [ ] The selected teacher number (or zero for all) is passed to the report job.

---

### US-004 | Set the report month, the records source option, and an optional schedule

**As a** teacher report requester,
**I want to** choose the report month, pick which record sources the report reads from,
and optionally schedule the run,
**so that** the report can be produced from Yamaha records, Data Exchange records, or
both, on demand or at a convenient moment.

**Acceptance Criteria:**
- [ ] The report month is mandatory; a blank month is rejected with "Report month must
      not be blank !".
- [ ] The report month must be a real year-month in YYYYMM format, otherwise "Report
      month must be in YYYYMM format." is shown.
- [ ] The report month must fall inside the permitted year range (message from the date
      range utility on failure).
- [ ] The report month cannot be later than the current system month ("Report month must
      be <= system month.").
- [ ] The "Records Retrieve From" option is mandatory and must be 1 (Yamaha), 2 (Data
      Exchange) or 3 (BOTH); anything else shows "Please key in 1,2 or 3 only !".
- [ ] If Report Run At Date is blank, Report Run At Time must also be blank.
- [ ] An entered run date must be a valid calendar date within the permitted year range
      and not earlier than today; an entered run time must be 000000-235959 with valid
      minutes and seconds and, if the date is today, later than the current time.
- [ ] If both run date and run time are blank, the report is submitted immediately.

---

## Epic 2: Submit and Cancel the Request

### US-005 | Submit the active class report as a background batch job

**As a** teacher report requester,
**I want to** press Accept and have the report submitted as a background batch job,
**so that** I am not kept waiting at the terminal while the report is produced.

**Acceptance Criteria:**
- [ ] On Cmd07 (with all validations passing), the selected companies, schools, courses
      and days are written to their per-user work file members (WRKDP, WRKDLC, WRKDPT,
      WRKMPY respectively).
- [ ] The controller resolves the target job queue from system option 9322 (via MENU16).
- [ ] The report program STC518JQ is submitted as a background job named TCH_CLS,
      receiving the report month, the teacher number, the work-file member name, and the
      records-source option (in that order).
- [ ] If a run date was entered, the job is scheduled on that date and time
      (SCDDATE/SCDTIME); otherwise it runs immediately.
- [ ] A confirmation message is displayed (via MSGJOBQ with key 'TCH_CLS') and the
      user's session returns to normal work.
- [ ] All file overrides are released when the controller ends.

---

### US-006 | Cancel the request without leaving partial selections behind

**As a** teacher report requester,
**I want to** press Return at any point to cancel,
**so that** no half-entered selection data remains in the shared work files.

**Acceptance Criteria:**
- [ ] Cmd01 sets the cancel code; the controller then deletes the temporary members from
      all four work files (WRKDP, WRKDLC, WRKDPT, WRKMPY) and releases all overrides.
- [ ] After a cancel, no work file member created for this session remains, and no job
      is submitted.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| No authentication gate | STC595CL performs no School User check. Anyone with menu access and execute authority on the CLP can submit reports. |
| Report program not in staging | STC518JQ (and its predecessor STC596) is not staged; its layout and internal rules cannot be documented. |
| Multi-selection programs not in staging | STC586 (company) and SST846 (day) are not staged; their rules cannot be documented. |
| Company work file definition not staged | WRKDP is not staged; its layout is inferred from the code. |
| Multi-company hides the teacher field | Selecting multi-company forces "all teachers"; users should be aware of this scope widening. |
| Member utilities missing | MBRGET/ADDMBR/ZAPMBR are not in the staged source library; the module depends on them at runtime. |

---

## Considerations for Modernisation

1. Add an authentication gate (SGM580 or equivalent) in the controller.
2. Replace the four member-based work files with per-session parameters or a
   per-session table with automatic cleanup.
3. Use a purpose-built selection table for the day scope instead of reusing the
   student-movement work file layout.
4. Make the company/teacher interaction explicit when multi-company is selected.
5. Replace "blank = all" table replication with a scope flag plus an explicit list.
6. Centralise the job queue (option 9322) and surface the report result to the user.

---

*End of STC595 User Stories (Business View v2.0)*
*User stories traced to local source: STC595.RPG, STC595CL.CLP, STC595FM.DSPF*
*Document standard: Business View v2 | December 2026*
