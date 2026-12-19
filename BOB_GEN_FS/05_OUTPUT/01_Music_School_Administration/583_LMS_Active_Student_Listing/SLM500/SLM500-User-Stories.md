# LMS Active Student Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LMS Active Student
Listing module (SLM500CL/SLM500) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | LMS Active Student Listing (S583) |
| Primary Program | SLM500 |
| Controller | SLM500CL |
| Menu | Music School Administration -- LMS |
| Business Area | Music School Administration |
| Primary Users | School administration users, LMS administrators |
| Access Level | School User, minimum access level 1 (SGM580 check) |
| Source Files | SLM500.RPG, SLM500CL.CLP, SLM500FM.DSPF |
| Batch Program | SLM501JQ (not staged) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the LMS Active Student Listing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Requesting the Listing | US-002, US-003, US-004 | Selection criteria, Excel option, deferred run |
| Epic 3: Job Submission and Confirmation | US-005 | Background submission and confirmation |

---

## How to Access This Module

This module is accessed from the Music School Administration menu area as "LMS Active
Student Listing". Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- LMS | option number not confirmed from source code | SLM500CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the module and what happens when access is verified
before the screen appears.

---

### US-001 | Secure Access to the LMS Active Student Listing

**As a** school administration user,
**I want to** be sure that only registered school users with sufficient access can request
this listing,
**so that** student-related data is protected from unauthorised use.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the LMS Active Student Listing module, when the controller
  checks the user's identity against the School User register at minimum access level 1,
  then only authorised users are allowed in.
- Given an authorised user passes the access check, then the selection screen (SCRN1)
  opens with the Year/Month field pre-filled with the current year/month.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (school user auth required), BR-002 (minimum level 1)

**Key Dependency:** Requires the School User register to be maintained. If it is
unavailable, no one can open this module.

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (green-screen title: 'LMS Active User Listing', DDS record format: SCRN1)

---

## Epic 2: Requesting the Listing

This epic covers how the user chooses the period, the delivery format, and when the report
should run.

---

### US-002 | Request the Listing for a Year/Month

**As a** school administration user,
**I want to** request the LMS Active Student Listing for any valid year/month, with the
current month pre-filled,
**so that** I can produce the listing for the period I need without retyping the obvious
default.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, when I read the Year/Month field, then it already contains the
  current year/month in YYYYMM format.
- Given I leave the pre-filled value and press Cmd07, when the validations pass, then the
  report job is submitted for the current month.
- Given I enter a blank or zero Year/Month and press Cmd07, when the module validates,
  then "Year / Month must not be blank." is shown and I stay on the screen.
- Given I enter an impossible month such as 13 or 00, when the module validates, then
  "Year/Month must be in YYYYMM format." is shown.
- Given I enter a year outside the system's valid year range, when the module validates,
  then the year-range error message is shown.
- Given any validation fails, when I correct the field and press Cmd07 again, then only
  the corrected field matters; the other criteria I already entered are still there.

**Business Rules Covered:** BR-003 (current month pre-fill), BR-004 (mandatory valid
year/month), BR-014 (errors return to the same screen)

#### User Interface

**Screen:** LMS Active Student Listing (green-screen title: 'LMS Active User Listing',
DDS record format: SCRN1). Row 7: Year/Month (6 digits, YYYYMM). Row 10: Excel email
flag (1 character Y/N). Rows 14/16: Run at Date (dd/mm/yyyy) and Run at Time (hh:mm:ss).
Row 20: error message line. Command keys: Cmd01 = Return, Cmd07 = Accept Print.

---

### US-003 | Choose to Receive the Listing as an Emailed Excel File

**As a** school administration user,
**I want to** answer Y or N to "To receive data in EXCEL format by email?",
**so that** the listing is delivered in the format I need.

**Priority:** P1 -- Should Have | **Confidence:** Medium (delivery mechanism is in the not-staged report job)

#### Acceptance Criteria

- Given I answer Y and press Cmd07, when the job is submitted, then the Excel flag 'Y' is
  passed to the report job.
- Given I answer N and press Cmd07, when the job is submitted, then the Excel flag 'N' is
  passed to the report job.
- Given I leave the flag blank or enter any other character and press Cmd07, when the
  module validates, then "Please reply 'Y' or 'N' for download to excel file." is shown
  and I stay on the screen.
- Note: the actual email/Excel production is performed by the report job (SLM501JQ), whose
  source is not staged; the exact delivery behaviour is "Unable to determine from source
  code."

**Business Rules Covered:** BR-005 (Y/N mandatory)

---

### US-004 | Defer the Report Run to a Future Date and Time

**As a** school administration user,
**I want to** optionally schedule the report to run at a future date and time,
**so that** the listing is produced exactly when I need it without me having to be at the
terminal.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank and press Cmd07, when the job is
  submitted, then it is scheduled to run immediately on the job queue.
- Given I enter a future Run at Date and Run at Time, when the job is submitted, then it
  is scheduled (deferred) for that date and time.
- Given I enter a Run at Time without a Run at Date, when the module validates, then
  "Run at Time can only be 0 if the Run at Date is blank." is shown.
- Given I enter a Run at Date without a Run at Time, when the module validates, then
  "Invalid Run at Date entered." is shown.
- Given I enter a Run at Date earlier than today, when the module validates, then "Run at
  Date cannot be before Current Date." is shown.
- Given I enter an invalid calendar date, when the module validates, then "Invalid Run at
  Date entered." is shown.
- Given I enter a Run at Date equal to today but a time earlier than now, when the module
  validates, then "Invalid Run at Time entered." is shown.
- Given I enter minutes or seconds above 59, when the module validates, then "Invalid Run
  at Time entered." is shown.

**Business Rules Covered:** BR-006 (date and time together), BR-007 (valid calendar date
and year range), BR-008 (not in the past), BR-009 (valid time)

---

## Epic 3: Job Submission and Confirmation

This epic covers what happens after a successful accept.

---

### US-005 | Receive Immediate Confirmation That the Job Was Submitted

**As a** school administration user,
**I want to** see confirmation that my report job was submitted,
**so that** I know the listing is on its way and I can keep working.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 and all validations pass, when the controller submits the report
  job to the configured job queue, then my session is not blocked by the report run.
- Given the job is submitted, when the controller displays the background job message
  screen, then it shows the status of the submitted job (job reference 'LMS_ActLst').
- Given I press Cmd01 on the selection screen instead of Cmd07, when the module ends,
  then no job is submitted and no message screen is shown.
- Given the job queue is taken from system option 8228, when the option is changed by
  administration, then new submissions go to the new queue without any change to this
  module.

**Business Rules Covered:** BR-010 (background submission), BR-011 (queue from option
8228), BR-012 (job confirmation shown), BR-013 (Cmd01 submits nothing)

#### User Interface

**Screen:** Standard background job message screen (MSGJOBQ) shown after submission; the
module then returns to the calling menu.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| Report program not staged | SLM501JQ is not in the staged source; the actual contents, selection, and output of the listing are "Unable to determine from source code." |
| Inherited screen caption | The screen caption says "To Print Adm Fee Listing For" -- a label carried over from another module. |
| Dead command key | Cmd02 is defined on the screen but has no action in the program. |
| Job queue configuration | If system option 8228 is misconfigured, jobs may go to the wrong queue; the user still sees a submission confirmation. |

---

## Considerations for Modernisation

1. Stage and document SLM501JQ so the full listing behaviour is covered.
2. Correct the screen caption to name this module.
3. Consolidate the four date-validation utilities into one validation layer.
4. Provide a named configuration item for the report job queue instead of an opaque option
   number.
5. Surface submission failures explicitly rather than relying on the generic job message
   screen.

---

*End of SLM500 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
