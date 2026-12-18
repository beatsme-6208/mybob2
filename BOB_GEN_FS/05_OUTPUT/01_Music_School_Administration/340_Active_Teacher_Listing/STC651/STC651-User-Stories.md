# Active Teacher Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Active Teacher Listing module
(STC651) in plain business language. Each story states who the actor is, what they want
to do, why it matters to them, and the acceptance criteria that must be true for the
story to count as done.

All behaviour is traced to the staged source files: STC651CL.CLP, STC651.RPG,
STC651FM.DSPF.

**Caution:** this module's staged source contains a partially commented-out job
submission path (see the Known Gaps table). The acceptance criteria below state what
the STAGED source actually does.

---

## Metadata

| Item | Value |
|---|---|
| Module | Active Teacher Listing |
| Primary Program | STC651 |
| Controller | STC651CL |
| Menu | Teacher reporting area (Music School Administration) |
| Access Level | SGM580 gate in the CLP: user group 'SCH', minimum level 1, program name 'STC651' |
| Source Files | STC651CL.CLP (97L), STC651.RPG (271L), STC651FM.DSPF (80L) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Selection | US-001, US-002, US-003 |
| Epic 2: Submit and Return | US-004, US-005 |

---

## How to Access This Module

1. Log in to the IBM i system with a valid user profile.
2. Navigate to the Teacher reporting menu area.
3. Select the Active Teacher Listing option.
4. The controller authenticates the user as a School User (min level 1) and opens the
   screen.
5. Enter the month, title and remarks (and optionally a schedule) and press Cmd07 to
   submit, or Cmd01 to return.

---

## Epic 1: Entry and Selection

### US-001 | Be authenticated as a School User before the screen opens

**As a** School User,
**I want to** have my authority checked when I open this module,
**so that** only people with the required access level can request teacher listings.

**Acceptance Criteria:**
- [ ] The controller retrieves the signed-on user profile (RTVUSRPRF).
- [ ] The controller calls the shared authority utility SGM580 with user group 'SCH',
      minimum level 1, and program name 'STC651'.
- [ ] If the check returns a code other than 'OK', the controller ends immediately and
      the selection screen is never opened (no error message from this module).
- [ ] The authenticated user number is later passed to the report job, so the report
      knows who requested it.

---

### US-002 | Open the Active Teacher Listing selection screen

**As a** School User,
**I want to** open the Active Teacher Listing selection screen,
**so that** I can define the month and the header text of the listing.

**Acceptance Criteria:**
- [ ] The screen shows the title "Teacher Listing Printing".
- [ ] The screen shows the program ID STC651, the system date (century-inclusive,
      dd/mm/yyyy), the time, the system centre title, and the instruction footer.
- [ ] The screen shows the fields: Printing Yr/Mth (6-digit, Z display), Report Title
      (60 chars, labelled "Report Title / Text"), Remark 1 (20 chars), Remark 2 (20
      chars), and under "Schedule Report": Run At Date (dd/mm/yyyy) and Run At Time
      (hh:mm:ss), each with format hints.
- [ ] An error line (60 characters, highlighted) shows validation messages.
- [ ] The labelled keys are Cmd01 = Return, Cmd02 = Search Base, Cmd07 = Accept Print.
      Note: Cmd02 does nothing in the staged source (leftover label, see Known Gaps).

---

### US-003 | Set the printing month, report title, remarks and an optional schedule

**As a** School User,
**I want to** choose the printing month, set the report title and remarks, and
optionally schedule the run,
**so that** the listing is clearly identified and can run at a convenient time.

**Acceptance Criteria:**
- [ ] Printing Yr/Mth is mandatory; blank -> "Printing Year / Month must not be blank
      !".
- [ ] Printing Yr/Mth must be a real YYYYMM value, otherwise "Year/Month must be in
      YYYYMM format." is shown.
- [ ] Printing Yr/Mth must fall inside the permitted year range (message from the date
      range utility on failure).
- [ ] Future months are ACCEPTED -- no "not in future" check exists in the staged
      source.
- [ ] Report Title is mandatory; blank -> "Report Title must not be blank !".
- [ ] Remark 1 and Remark 2 are optional (20 chars each) with no content validation.
- [ ] Run At Date/Time: both blank is valid; otherwise both must be entered; the date
      must be a valid calendar date, in the permitted year range, and not before today;
      the time must be 000000-235959 with valid minutes/seconds and, if the date is
      today, later than the current time.
- [ ] CAVEAT (staged source): the accepted schedule is NOT passed to the report job --
      the job always runs immediately (see Known Gaps).

---

## Epic 2: Submit and Return

### US-004 | Submit the active teacher listing as a background batch job

**As a** School User,
**I want to** press Accept Print and have the listing produced as a background job,
**so that** I am not kept waiting at the terminal.

**Acceptance Criteria:**
- [ ] On Cmd07 (with all validations passing), the report program STC652JQ is submitted
      as a background job receiving, in order: the user number, the printing month
      (6 chars), Remark 1, Remark 2, the Report Title (60 chars), and a blank 20-char
      parameter.
- [ ] The job runs immediately -- the staged active submission line has no
      SCDDATE/SCDTIME, no JOBQ and no JOB name (the richer variants are commented out).
- [ ] No confirmation message is shown on the staged active path (the MSGJOBQ call is
      commented out); the session returns to normal work.

---

### US-005 | Return without submitting

**As a** School User,
**I want to** press Return at any point,
**so that** I can abandon the request without producing a report.

**Acceptance Criteria:**
- [ ] Cmd01 returns control to the controller without submitting any job.
- [ ] No work files or temporary data are created by this module, so nothing needs
      cleaning up after a return.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Dead scheduling feature | Run At Date/Time are validated but never passed to the job; a "scheduled" report actually runs immediately. |
| No confirmation, uncontrolled job | The active SBMJOB names no job queue (the option 8228 lookup result is unused) and no job name; no confirmation message is shown. |
| Future months accepted | No "not in future" month check exists; a future-month request is accepted. |
| Report program not in staging | STC652JQ is not staged; its layout, data sources, printer and the meaning of the 6th (blank) parameter are "Unable to determine from source code." |
| Dead key and dead file | Cmd02 "Search Base" has no handler; the GMBSE file is declared but never used and not staged. |
| Silent auth failure | A failed SGM580 check simply ends the controller. |

---

## Considerations for Modernisation

1. Wire the schedule through (SCDDATE/SCDTIME) or remove the dead fields.
2. Restore the job queue (option 8228), a stable job name, and the confirmation message.
3. Add or explicitly remove the future-month policy (sibling modules differ).
4. Remove the dead Cmd02 key and the unused GMBSE F-spec.
5. Document the report program's 6th parameter.
6. Consider an on-screen preview of the listing scope (teacher count for the month).
7. Use native date handling instead of the shared date utilities.

---

*End of STC651 User Stories (Business View v2.0)*
*User stories traced to local source: STC651.RPG, STC651CL.CLP, STC651FM.DSPF*
*Document standard: Business View v2 | December 2026*
