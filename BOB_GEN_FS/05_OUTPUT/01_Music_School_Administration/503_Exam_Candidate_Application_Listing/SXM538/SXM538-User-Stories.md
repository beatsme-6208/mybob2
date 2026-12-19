# Exam Candidate Application Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Candidate
Application Listing module (SXM538CL/SXM538 + SXM539) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Candidate Application Listing |
| S No | 503 |
| Primary Program | SXM538 |
| Controller | SXM538CL |
| Batch Report | SXM539 (printer file SXM539RP) |
| Menu | Music School Administration -- Examination |
| Access Level | 1 (SGM580 minimum level, hardcoded) |
| Source Files | SXM538CL.CLP, SXM538.RPG, SXM538FM.DSPF, SXM539.RPG, SXM539RP.PRTF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Exam Candidate Application Listing module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Building the Selection | US-002 | Choosing centre, period, exam code, sorting order |
| Epic 3: Producing the Listing | US-003, US-004 | Submitting the batch report and getting clear errors |

---

## How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option not confirmed from source code) | SXM538CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Exam Candidate Application Listing module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Exam Candidate Application Listing

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Exam Candidate Application
Listing module,
**so that** candidate examination data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the selection screen opens with that exam centre pre-filled and the
  school's name shown.

**Business Rules Covered:** BR-001 (access check required), BR-002 (own school
pre-filled)

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Exam Application Candidates List",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

## Epic 2: Building the Selection

This epic covers how the user assembles the listing request: exam centre, exam period,
examination code, and sorting order.

---

### US-002 | Select the Exam Centre, Period, Exam Code, and Sorting Order

**As a** school administration user,
**I want to** specify exactly which exam centre, exam period, examination code, and
report order I need,
**so that** the printed listing contains precisely the candidates I am after.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an exam centre number that exists, then the school's full name appears
  next to the number.
- Given I press Cmd02, then a store search opens and the returned centre is filled in
  and validated.
- Given I press Cmd03, then an exam code search opens; when I select a code, its
  description appears below the code field.
- Given I tick exactly one of the three sorting orders (By Teaching Teacher#, By
  Examination Grade, By Exam Application#), then the selection is accepted on that
  order.
- Given I tick no sorting order, or more than one, then "Please select one Report
  Sorting Order only !" is shown and the offending options are highlighted.
- Given the exam period is not a valid month, then "Invalid date keyed in !" is shown.
- Given no candidate application exists for the chosen centre and period, then "No
  candidate found for this PERIOD !" is shown.

**Business Rules Covered:** BR-002, BR-003, BR-005, BR-006, BR-007, BR-008, BR-013

#### User Interface

**Screen:** Exam Candidate Application Listing (green-screen title: "Print Exam
Application Candidates List", DDS record format: SCRN1). Fields: Exam Centre number
(row 6), Exam Period YYYYMM (row 8), Examination Code (row 10) with resolved exam
number and name (rows 10-11), and three sorting-order options (rows 14-16: By Teaching
Teacher#, By Examination Grade, By Exam Application#). Action keys: Cmd01 (Return),
Cmd02 (Srch Store), Cmd03 (Srch Exam Code), Cmd07 (Accept).

---

## Epic 3: Producing the Listing

This epic covers submitting the listing to run in the background and getting clear error
guidance.

---

### US-003 | Submit the Candidate Listing as a Background Job

**As a** school administration user,
**I want to** submit the candidate listing and be able to continue working while it
prints,
**so that** I am not tied to the screen while the report runs.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a fully valid selection, then the system submits the report
  as a background job named SXM539 to the configured print job queue.
- Given the job is submitted, then the system shows the job status via the shared job
  message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given the report runs, then it lists one line per candidate application for the
  selected centre, period, and exam code, sorted by the chosen order, with a page
  header every 48 lines and an "**** END OF REPORT ****" footer.

**Business Rules Covered:** BR-009 (background job submission), BR-010 (report content
and sorting), BR-011 (name assembly)

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-004 | Clear Error Guidance When the Selection Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the exam centre is blank and I press Cmd07, then "Store / School must not be
  blank !" is shown.
- Given the exam centre does not exist, then "Store / School not exist, please check !"
  is shown.
- Given the user is not authorised for the selected school, then "You are not authorised
  to access this school." is shown.
- Given the exam period is blank, then "Exam Period must not be blank !" is shown.
- Given the examination code is blank or unknown, then "Examination Code must not be
  blank !" or "Examination Code not found, please check !" is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-007

**Note for Business Owners:** in the staged source the authority check is partly
commented out and the flag it tests is never assigned, so the effective runtime
behaviour of the "not authorised" message cannot be determined from the staged source.

#### User Interface

Errors appear in the red ERROR field at SCRN1 row 19 with the offending field(s)
highlighted (reverse image + position cursor).

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Authority check partly commented out | The per-school authority check is partly commented out in the staged source and the flag it tests is never assigned. Whether unauthorised users can actually be blocked on this screen cannot be confirmed from the staged source. | US-004 |
| Exam code search not staged | SXM505 (Cmd03) is not staged; its search behaviour cannot be documented. | US-002 |
| Report file orderings not staged | The three exam application orderings (SXMEAPL5/4/6) are not staged; the exact sort keys are inferred from the report program. | US-003 |
| Print queue from system option | The destination queue is a shared system option (8228) that is not staged. | US-003 |

---

## Considerations for Modernisation

1. **Repair or remove the dead authority check** so the "not authorised" path is
   provably correct.
2. **Sort on demand with indexes** instead of maintaining three physical orderings of
   the application data.
3. **Restore the missing SXM505 source** for a complete module inventory.
4. **Make the print destination configurable per module.**
5. **Replace shared utilities** (DATE10, DAT507, SGM525, SGM526, SGM527, SST508) with
   native functions.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\SXM538FM.DSPF*
