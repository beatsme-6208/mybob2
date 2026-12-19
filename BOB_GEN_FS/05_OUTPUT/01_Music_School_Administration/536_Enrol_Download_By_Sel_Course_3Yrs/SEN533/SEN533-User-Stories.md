# Enrol Download By Sel Course(3Yrs)
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Enrol Download By Sel Course(3Yrs)
module (SEN533) in plain business language. Each story is traceable to the staged
source code (SEN533.RPG, SEN533CL.CLP, SEN533JQ.CLP, SEN533FM.DSPF).

---

## Metadata

| Item | Value |
|---|---|
| Module | S536 Enrol Download By Sel Course(3Yrs) |
| Primary Program | SEN533 |
| Controller | SEN533CL |
| Batch Program | SEN533JQ |
| Menu | Enrolment download menu (option number not confirmed from source) |
| Access Level | School User level 1 or higher (SGM580) |
| Source Files | SEN533.RPG, SEN533CL.CLP, SEN533JQ.CLP, SEN533FM.DSPF |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Selection | US-001, US-002, US-006 |
| Epic 2: Job Submission | US-003, US-004 |
| Epic 3: Data Extraction and Delivery | US-005 |

---

## How to Access This Module

The user logs in, navigates to the enrolment download menu, and selects Enrol Download
By Sel Course(3Yrs). The system checks the School User registration (minimum level 1)
and, on the screen, the e-mail address. The selection screen (SCRN1) opens.

---

## Epic 1: Access and Selection

### US-001 | Secure Access to the Enrol Download Module

**As a** system administrator,
**I want to** ensure only registered School Users with level 1 or higher can open this
module,
**so that** enrolment extract requests are made only by authorised staff.

**Business Rules Covered:** BR-001, BR-002

#### Acceptance Criteria

- An unregistered user is turned away silently and returns to the calling menu.
- A registered School User with level 1 or higher reaches the selection screen.
- The check is performed by SGM580 with USRGRP 'SCH' and PRGNM 'SEN533'.

---

### US-002 | Select the Report Month and Review the Computed Period

**As a** school administration user,
**I want to** enter only the "as at" month and see the 3-year period that will be
extracted,
**so that** I do not have to calculate the period boundaries myself.

**Business Rules Covered:** BR-004, BR-005, BR-007, BR-019

#### Acceptance Criteria

- I enter a month in YYYYMM format (for example 202612) in the As At Month field.
- On acceptance, Period From is shown as 35 months before my month and Period To as my
  month (a 36-month window).
- The screen shows the fixed group-class course scope (APPLE/NMW/MW/YJCN/JNC/ANC and
  JSACN/SSACN/NJAC/NAXC/YNP); I cannot alter it.
- A blank or invalid month is rejected with a screen error.

#### User Interface

**Screen:** Enrol Download By Sel Course(3Yrs) selection (green-screen identifier
SEN533, DDS record format SCRN1). As At Month on row 9, Period From/To on row 11,
Run at Date on row 16, Run at Time on row 18. Cmd 01 = Return, Cmd 07 = Accept
Selections.

---

### US-006 | Be Protected Against Missing E-mail Address and Invalid Run Times

**As a** school administration user,
**I want to** be told immediately when my request cannot be processed (no e-mail
address, invalid run date or time),
**so that** I can correct it before wasting a batch run.

**Business Rules Covered:** BR-003, BR-009, BR-010

#### Acceptance Criteria

- If I have no e-mail address in the employee master, the error "You do not have email
  address in employee master." is shown and I stay on the screen.
- A Run at Date in the past is rejected with "Run at Date cannot be before Current
  Date."
- A Run at Time of 0 with a Run at Date entered is rejected.
- A Run at Time of today that is earlier than the current system time is rejected with
  "Invalid Run at Time entered."

---

## Epic 2: Job Submission

### US-003 | Submit the Extract for Immediate Processing

**As a** school administration user,
**I want to** submit the 3-year enrolment extract without waiting for it,
**so that** I can continue working while the data is prepared and e-mailed.

**Business Rules Covered:** BR-011, BR-012

#### Acceptance Criteria

- I leave Run at Date and Run at Time blank and press Cmd 07.
- The system submits batch job SEN533JQ to the configured batch job queue and shows
  the job-queue status message.
- My session returns to the menu; the extract runs in the background.

---

### US-004 | Schedule the Extract for a Later Date and Time

**As a** school administration user,
**I want to** schedule the extract to run at a chosen future date and time,
**so that** the extract aligns with my reporting cycle (for example a monthly batch
window).

**Business Rules Covered:** BR-009, BR-010, BR-012

#### Acceptance Criteria

- I enter a valid future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) and press
  Cmd 07.
- The system submits the job with that schedule to the configured job queue.
- The job runs at the scheduled time without any further action by me.

---

## Epic 3: Data Extraction and Delivery

### US-005 | Receive the Extracted Enrolment Data by E-mail

**As a** school administration user,
**I want to** receive the 3-year enrolment extract for the selected group-class course
codes as a CSV e-mail attachment,
**so that** I can analyse the data in a spreadsheet without leaving my desk.

**Business Rules Covered:** BR-013, BR-014, BR-015, BR-016, BR-017, BR-018

#### Acceptance Criteria

- The batch job runs the extraction programs SEN534, SEN535 and SEN536 in sequence for
  the submitted period.
- The resulting data is converted to CSV and attached to an e-mail sent to the
  system-configured recipient (menu option 200 mail target, option 214 attachment
  target).
- If the temporary message file is missing, the mail step is skipped cleanly and the
  job still performs cleanup.
- All temporary working members are removed when the job finishes.
- The exact columns and selection logic of the extract are produced by SEN534/SEN535/
  SEN536, which are not staged: Unable to determine from source code.

---

## Known Gaps and Business Risks

- The three extraction programs (SEN534, SEN535, SEN536) and the CSV/e-mail builders
  (DEV567, DEV568, DEV584, SMLFTPC1) are not in the staged source; the content of the
  delivered CSV and the e-mail text are: Unable to determine from source code.
- The "as at month <= system month" check is disabled (temporary, 30/12/2024) and the
  "period from >= Jan 2020" check is disabled (temporary, 06/02/2025); out-of-range
  months are accepted and rely on the extraction programs' behaviour.
- The e-mail recipient is fixed by system configuration; the requesting user cannot
  change it.

---

## Considerations for Modernisation

1. Provide an on-screen option to select the e-mail recipient (from an authorised
   list) instead of a single configured target.
2. Expose the extract scope (course codes) as a user-selectable or configurable list
   instead of a fixed label.
3. Provide a status/history view of submitted extract jobs so users can track their
   requests beyond the job-queue status message.
4. Restore or make configurable the disabled month-bound validations.
5. Replace the CL work-file member choreography (MBRGET/ADDMBR/OVRDBF/ZAPMBR) with a
   modern temporary-data or file-streaming approach.

---

*End of SEN533 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
