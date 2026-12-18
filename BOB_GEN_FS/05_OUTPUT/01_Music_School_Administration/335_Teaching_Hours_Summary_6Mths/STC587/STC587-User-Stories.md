# Teachers Six Months Teaching Hours
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teachers Six Months
Teaching Hours summary module (STC587, controller STC587CL) from the perspective of the
people who use it. Stories are written in plain business language, grouped by theme, so
that business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teachers Six Months Teaching Hours |
| Primary Program | STC587 (interactive) / STC587CL (controller) |
| Batch Job | TCH_SUM -- program STC588JQ (not staged) |
| Menu | Music School Administration -- reports/scheduling area |
| Business Area | Music School Administration |
| Primary Users | Teacher/HR administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 8 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Defining the Run Scope | US-001, US-002, US-003 | Choosing schools, course bases, and the month as at |
| Epic 2: Configuring the Report Run | US-004, US-005, US-006 | Report variants, scheduling, and multi-select |
| Epic 3: Submitting and Canceling | US-007, US-008 | Accept (submit batch job) and Return (cancel/cleanup) |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. There is **no SGM580
auth gate** in the controller or the interactive program -- access is enforced by the
calling menu and IBM i object authority, plus the SGM527 school-authority check inside the
module.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (report/scheduling area) | (option not confirmed from source) | STC587CL -> STC587 |

---

## Epic 1: Defining the Run Scope

This epic covers the three scope selections on the panel: school base, course base, and
the report "month as at".

---

### US-001 | Submit the Six-Month Teaching Hours Summary

**As a** Teacher/HR administration user,
**I want to** submit a batch job that produces the teachers' six-month teaching hours
summary for a scope I choose,
**so that** I can obtain the teaching-hours report without running anything on the server
myself.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: the selection screen shows School Base, Course Base, Report
  Month As At (defaulted to the current system month), the three report variants, and
  optional Run at Date/Time fields.
- Given I accept with a valid scope and at least one report marked: the batch job TCH_SUM
  is submitted to the job queue (resolved from system option 9322) with my month as at, my
  report flags, and my private selection member.
- Given the batch job program itself: what it prints is Unable to determine from source
  code (STC588JQ was not staged).

**Business Rules Covered:** BR-001 (private work-file members), BR-011 (accept submits),
BR-013 (batch program not staged)

#### User Interface

**Screen:** Teachers Six Months Teaching Hours selection panel (green-screen id 'STC587',
DDS record format SCRN1, title 'Teachers Six Months Teaching Hours'). Footer prompts:
"Cmd 01 = Return", "Cmd 03 = Multi School", "Cmd 04 = Multi Course Base",
"Cmd 07 = Accept Selections".

---

### US-002 | Restrict the Run to Schools I Am Authorised For

**As a** school-based user,
**I want** a blank School Base to cover all the schools I am authorised for (and a
specific school I am not authorised for to be rejected),
**so that** the report run never includes schools outside my authority.

**Priority:** P0 -- Must Have (security control) | **Confidence:** High

#### Acceptance Criteria

- Given I leave School Base blank and accept: the module scans the School Base table and
  writes only the schools the SGM527 check authorises me for into my selection member
  (marker 'A'); unauthorised schools are skipped silently.
- Given I type a school number that does not exist: the screen shows "School selected does
  not exist." and I stay on the panel.
- Given I type a school number I am not authorised for: the screen shows "You are not
  authorised to access this school." and I stay on the panel.
- Given the school exists and I am authorised: its name is displayed beside the number and
  the school is written to my selection member (marker 'Y').

**Business Rules Covered:** BR-003 (single school validated + SGM527), BR-004 (blank =
all authorised schools)

#### User Interface

**Screen:** same SCRN1. School Base row: 3-digit number field with a 40-character name
field beside it; the name shows "(Blank = all authorised schools)" when the number is
blank, or "Multi-selected" after F3.

---

### US-003 | Restrict the Run to a Course Base

**As a** Teacher/HR administration user,
**I want** to limit the run to one course base, or leave it blank for all course bases,
**so that** the summary covers exactly the teaching areas I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an existing course base number and accept: its description is displayed
  beside the number and the base is written to my course-base selection member (marker
  'Y'); no authority check applies to course bases.
- Given I type a course base number that does not exist: the screen shows "Course Base
  selected does not exist."
- Given I leave Course Base blank and accept: every course base is written to my selection
  member (marker 'Y') and the name shows "(Blank = all)".

**Business Rules Covered:** BR-005 (course base single/all)

#### User Interface

**Screen:** same SCRN1. Course Base row: 3-digit number field with a 40-character
description field; description shows "(Blank = all)" when blank, "Multi-selected" after
F4.

---

## Epic 2: Configuring the Report Run

This epic covers the report variants, the month as at, scheduling, and the multi-select
shortcuts.

---

### US-004 | Pick the Report Variants

**As a** Teacher/HR administration user,
**I want** to choose any of the three report variants (by teacher, by school then course
base, or by course base then school),
**so that** the batch job produces the sort of summary I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark at least one of "1. By Teacher #", "2. By School Base, Course Base",
  "3. By Course Base, School Base" with "X": the variant(s) are passed to the batch job.
- Given I mark none: the screen shows "At least one report must be selected." and the
  three report fields are highlighted; I stay on the panel.

**Business Rules Covered:** BR-007 (at least one variant)

#### User Interface

**Screen:** same SCRN1. "Report(s) Include :" block, rows 12-15: single-character "X"
fields beside each variant label.

---

### US-005 | Set the Month As At

**As a** Teacher/HR administration user,
**I want** the summary generated "as at" a month I choose (defaulted to the current
month), never a future month,
**so that** the report reflects a meaningful cut-off.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: Report Month As At shows the current system month (YYYYMM).
- Given I leave it blank: the screen shows "Month as at must not be blank !".
- Given I enter an invalid month: the screen shows "Month as at must be in YYYYMM
  format." (or the date utility's year-range message).
- Given I enter a future month: the screen shows "Month as at must be <= system month."
- Given I enter a valid past/current month: it is passed to the batch job.

**Business Rules Covered:** BR-006 (month as at validation)

#### User Interface

**Screen:** same SCRN1. "Report Month As At:" field at row 10 with the hint "(YYYYMM)".

---

### US-006 | Schedule the Run and Multi-Select Scope

**As a** Teacher/HR administration user,
**I want** to optionally run the job later at a chosen date/time, and to pick many schools
or course bases at once with F3/F4,
**so that** heavy runs can run off-hours and large scopes do not require retyping.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank: the job is submitted to run
  immediately.
- Given I enter both a date and a time (today or later, time not in the past): the job is
  scheduled with SCDDATE/SCDTIME.
- Given I enter a date without a time: the screen shows "Run at Time can only be 0 if the
  Run at Date is blank."; a past date shows "Run at Date cannot be before Current
  Date."; a bad time shows "Invalid Run at Time entered."; a time without a date shows
  "Invalid Run at Date entered."
- Given I press F3 (Multi School): the shared multi-select school program (SST632) opens;
  the schools I choose are written directly into my selection member and the School Base
  field shows "Multi-selected" (write-protected).
- Given I press F4 (Multi Course Base): the shared multi-select course base program
  (SST681, not staged) opens; the Course Base field shows "Multi-selected"
  (write-protected).
- Given multi-select is active for a field: on Accept this module does not write its own
  selection for that field -- the multi-select program's output stands.

**Business Rules Covered:** BR-008, BR-009 (schedule validation), BR-010 (multi-select)

#### User Interface

**Screen:** same SCRN1. "Run at Date.......:" (DD/MM/YYYY) at row 17, "Run at Time.......:"
(HH:MM:SS) at row 19. Function keys F3/F4 as above.

---

## Epic 3: Submitting and Canceling

This epic covers the two exit paths from the panel.

---

### US-007 | Accept Submits the Batch Job

**As a** Teacher/HR administration user,
**I want** pressing F7 (Accept Selections) to submit the job only when everything is
valid,
**so that** a valid scope is never lost to a partial run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all validations pass on Accept: my selections are written to the private work-file
  members, the controller resolves the job queue (system option 9322), submits batch job
  TCH_SUM (program STC588JQ) with my month as at, report flags, and member name --
  immediately or scheduled -- and calls MSGJOBQ for job 'TCH_SUM'.
- Given any validation fails: nothing is submitted; the screen redisplays with the first
  error message.

**Business Rules Covered:** BR-011 (accept submits), BR-001 (private members)

#### User Interface

**Screen:** same SCRN1; on success the module exits and the terminal returns to the menu.

---

### US-008 | Cancel Without Submitting

**As a** Teacher/HR administration user,
**I want** pressing F1 (Return) to abandon the session cleanly,
**so that** no job is submitted and no leftover selection data remains.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Return: the interactive program returns "CANCEL"; the controller skips
  submission and deletes both private work-file members (ZAPMBR) before exiting.
- Given I cancel: nothing was submitted to any job queue.

**Business Rules Covered:** BR-011 (cancel cleanup), BR-001 (private members)

#### User Interface

**Screen:** same SCRN1; on success the module exits and the terminal returns to the menu.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch program not staged | STC588JQ (job TCH_SUM) was not staged; the actual report output is Unable to determine from source code. | US-001, US-004 |
| Multi-select course base program not staged | SST681 was not staged; its behaviour is inferred from how STC587 calls it. | US-006 |
| School write-protect asymmetry | The "Multi-selected" write-protect on the School Base field is cleared each time the screen redisplays (the Course Base one is not); a multi-selected school field can be re-typed, potentially changing the effective scope on Accept. | US-002, US-006 |
| No SGM580 entry gate | Anyone with menu access and object authority can submit the job; only school-level data is protected (by SGM527). | All stories |
| Marker fields not defined in staged source | The selection-marker fields (MTRNUM/MCRBSE) and the SGM527 result field (OUTCDA) have no visible definitions in the staged source. | US-002, US-003 |

---

## Considerations for Modernisation

1. **Stage STC588JQ and SST681** to complete the functional picture.
2. **Fix the write-protect asymmetry** so a multi-selected scope cannot be silently
   changed by re-typing the school field.
3. **Add an entry auth gate** (SGM580 or equivalent) if the menu path is ever broadened.
4. **Surface the submission result** (job number, queue) on screen instead of relying on
   MSGJOBQ alone.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC587_Teaching_Hours_Summary_6Mths\STC587FM.dspf*