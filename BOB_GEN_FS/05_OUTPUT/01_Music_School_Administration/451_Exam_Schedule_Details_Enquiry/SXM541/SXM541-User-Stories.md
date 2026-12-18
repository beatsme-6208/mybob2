# Exam Schedule Details Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Schedule Details
Enquiry module (SXM541CL/SXM541) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Schedule Details Enquiry |
| Primary Program | SXM541 |
| Controller | SXM541CL |
| Menu | Music School Administration -- Exam (option number not confirmed from source) |
| Business Area | Music School Administration -- Exam |
| Primary Users | Exam administration users, school administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM541CL.CLP, SXM541.RPG, SXM541FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001, US-007 | Authority check and exit |
| Epic 2: Finding a Schedule Batch | US-002, US-003, US-004 | Batch number entry, search popup, roll stepping |
| Epic 3: Reading Schedule Detail | US-005, US-006 | Detail resolution and launching create |

---

## How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
controller SXM541CL authority-checks the user through SGM580 before the module opens.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Exam | (option number not confirmed from source) | SXM541CL |

---

## Epic 1: Access

---

### US-001 | Reach the Schedule Enquiry Through the Menu

**As a** School administration user,
**I want to** open the Exam Schedule Details Enquiry from the menu,
**so that** I can inspect examination schedule batches.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu, then SXM541CL retrieves my user profile and
  calls the school-user authority check SGM580 with program name 'SXM541' and minimum
  level 1.
- Given the authority check does not return 'OK', then the controller ends and the module
  never opens.
- Given the check returns 'OK', then SXM541 is called with the incoming 5-digit
  parameter and the enquiry screen opens with a blank batch number.

**Business Rules Covered:** BR-001, BR-013

#### User Interface

Green-screen title: 'Examination Schedule Enquiry'. DDS record format SCRN1 (single
control record with the batch number input field and all detail display fields).

---

### US-007 | Exit the Enquiry

**As a** Exam administration user,
**I want to** close the enquiry at any time with Cmd01,
**so that** I can return to the menu.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) at any time, then the program ends immediately.
- Given the module was launched with an incoming parameter, then no value is returned to
  any caller (the module writes nothing back).

**Business Rules Covered:** BR-013

#### User Interface

'Cmd 01 = Return' is shown at row 22, column 2.

---

## Epic 2: Finding a Schedule Batch

---

### US-002 | Enquire a Schedule Batch by Batch Number

**As a** Exam administration user,
**I want to** type a known Examination Schedule Batch number and see its details,
**so that** I can review one specific exam schedule.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a batch number into "Examination Batch#..." and press Enter, then the
  module chains the schedule batch header by that number and fills the detail display.
- Given the batch number is blank/zero, then the error line shows "Examination Schedule
  Batch# cannot be blank !" and the screen redisplays; no lookup is attempted.
- Given the batch number does not exist, then all detail fields are cleared and the
  error line shows "Examination Schedule Batch# not exist, please check!".
- Given the batch exists, then the screen shows centre, date, studio, exam code and
  name, all schedule times, batch status with description, three examiner lines, and the
  create/update audit trail.

**Business Rules Covered:** BR-002, BR-003, BR-007 to BR-010

#### User Interface

**Screen:** Examination Schedule Enquiry (SCRN1). The batch number input field sits at
row 3, column 31 (8-digit, zero-edited). The red error line is at row 20, column 11.

---

### US-003 | Search for a Schedule Batch with the Search Popup

**As a** Exam administration user,
**I want to** open a batch search popup instead of typing the batch number,
**so that** I can find a batch without knowing its number.

**Priority:** P1 -- Should Have | **Confidence:** High (popup internals are the S452
module's own documentation)

#### Acceptance Criteria

- Given I press Cmd02 on the enquiry screen, then the batch number field is zeroed and
  the Exam Schedule Batch search program SXM558 is called with the batch-number field.
- Given I choose a batch in the popup, then the popup returns that batch number and the
  enquiry screen loads its detail through the normal path.
- Given the popup returns nothing (batch number still blank), then the error line shows
  "Examination Schedule Batch# cannot be blank !".

**Business Rules Covered:** BR-002, BR-004

#### User Interface

'Cmd 02 = Srch Schedule Batch' is shown at row 22, column 20.

---

### US-004 | Step Through Batches with the Roll Keys

**As a** Exam administration user,
**I want to** page forward and backward through schedule batches without re-typing
numbers,
**so that** I can review consecutive batches quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Roll-Up, then the module reads the next batch header record after the
  current batch number and sets the batch number to it; the screen reloads with that
  batch's detail.
- Given Roll-Up reaches end of file, then the batch number is blanked (the blank-number
  error appears on the next check); there is no wrap-around to the first record.
- Given I press Roll-Down, then the module reads the previous batch header record; if it
  was already before the first record, the number is set to the highest value and the
  file is repositioned at the end so the LAST batch is shown (wrap-around).
- Given either roll key, then the screen reloads through the normal batch-load path.

**Business Rules Covered:** BR-005

#### User Interface

ROLLUP(88) and ROLLDOWN(89) are declared on the record format; there are no on-screen
labels for the roll keys in this display file.

---

## Epic 3: Reading Schedule Detail

---

### US-005 | Read the Fully Resolved Schedule Detail

**As a** Exam administration user,
**I want to** see every schedule attribute in business terms with resolved names,
**so that** I can verify a schedule without decoding codes myself.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a loaded batch, then the centre is shown as number plus short name; when the
  centre code is missing from the centre table, the name field shows the literal text
  'Licencee' instead.
- Given a loaded batch, then the schedule date is shown in day/month/year format.
- Given a loaded batch, then the exam code and exam name are resolved from the exam
  master; a missing exam record leaves both blank without error.
- Given a loaded batch, then the schedule start/end times, tea break 1 start/end, lunch
  start/end, and tea break 2 start/end are displayed in colon-separated time format.
- Given a loaded batch, then the batch status character is shown with its description
  resolved from the shared field-description table ('SXSSTS' field id); a missing
  description leaves the description blank.
- Given up to three examiner references, then each line shows the examiner number, the
  type character, and the resolved name: type '0' resolves through the teacher/examiner
  master, any other type resolves through the staff master, both via the shared name
  utility SST508; a missing master record leaves the name blank.
- Given a loaded batch, then the create and update audit trail shows user id, resolved
  user name (from the school user file), date (day/month/year), and time.

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-010

#### User Interface

**Screen:** Examination Schedule Enquiry (SCRN1). Labels: 'Centre / Date', 'Examination
Studio', 'Examination Code', 'Schedule Start/End Time', 'Tea Break Start/End Time1/2',
'Lunch Start/End Time', 'Schedule Batch Status', 'Examiner#/Type/Name' (three lines),
'Creation By', 'Created Date / Time', 'Updated By', 'Updated Date / Time'.

---

### US-006 | Launch Create New Exam Schedule from the Enquiry

**As a** Exam administration user,
**I want to** jump from the enquiry to the create-schedule program,
**so that** I can act on a schedule without leaving the exam area.

**Priority:** P1 -- Should Have | **Confidence:** High (SXM544 behaviour is documented
in its own module, S471)

#### Acceptance Criteria

- Given I press Cmd09 ('New Schedule'), then the module sets its internal add-flag to
  'A' and calls SXM544 (Create New Exam Schedule) with the incoming 5-digit parameter
  and the current batch number.
- Given SXM544 returns, then normal screen processing resumes on the enquiry screen.
- Given the batch number is blank when Cmd09 is pressed, then SXM544 receives a zero
  batch number; how SXM544 treats it is out of scope for this module.

**Business Rules Covered:** BR-011, BR-013

#### User Interface

'Cmd 09 = New Schedule' is shown at row 23, column 53 (pink).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Cmd07 branch not provable | The screen labels Cmd07 = 'Accept to View Detl' and the program has a display-only branch calling SXM542, but the staged source never sets the indicator gating that branch; reachability cannot be proven from source. | US-001 to US-007 (no story claims Cmd07) |
| SXM542 not staged | The view program's behaviour cannot be documented; only its call parameters are known. | -- |
| Primary file definitions missing | SXMSDH, SGMEXM, SXMENR, SXMTCH, STCMST are not staged; full layouts and keys cannot be confirmed. | US-002, US-005 |
| Asymmetric roll wrap-around | Roll-Up blanks at end of file; only Roll-Down wraps. | US-004 |
| Best-effort lookups | Missing references silently blank fields; data-quality problems in the masters are invisible on this screen. | US-005 |
| Status field naming ambiguity | The staged source uses one field name for both the schedule start time and the status move; the exact physical status field cannot be confirmed. | US-005 |

---

## Considerations for Modernisation

1. **Resolve or remove the Cmd07 display-only branch** (recover SXM542 or delete dead
   code, per live-system confirmation).
2. **Recover the master file definitions** from the live system before migration.
3. **Replace the 'Licencee' literal fallback** with proper resolution or a warning.
4. **Add warning messages** for missing centre/exam/examiner/user references.
5. **Keep the SGM580 authority contract** ('SCH', 'SXM541', minimum level 1) when
   re-hosting.
6. **Replace shared date utilities** (DATE10, DAT507) with native date handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541FM.DSPF*