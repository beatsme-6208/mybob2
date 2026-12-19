# Pre_Exam Preparation Report
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Pre_Exam Preparation
Report module (SXM574CL/SXM574 + batch job SXM574JQ running SXM575/SXM576) from the
perspective of the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Pre_Exam Preparation Report |
| S No | 504 |
| Primary Program | SXM574 |
| Controller | SXM574CL |
| Batch Job | SXM574JQ (report programs SXM575, SXM576; printer files SXM575RP, SXM576RP) |
| Menu | Music School Administration -- Examination |
| Access Level | 1 (SGM580 minimum level, hardcoded) |
| Source Files | SXM574CL.CLP, SXM574.RPG, SXM574FM.DSPF, SXM574JQ.CLP, SXM575.RPG, SXM575RP.PRTF, SXM576.RPG, SXM576RP.PRTF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Pre_Exam Preparation Report module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-004 | Controlling who can open this module and who sees the teacher workload view |
| Epic 2: Building the Selection | US-002 | Choosing school, period, examination code, and report(s) |
| Epic 3: Producing the Reports | US-003, US-005 | Submitting the batch reports and getting clear errors |

---

## How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option not confirmed from source code) | SXM574CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Pre_Exam Preparation Report module, what
happens when access is verified before the screen appears, and which parts of the module
only head-office staff can see.

---

### US-001 | Secure Access to Pre_Exam Preparation Report

**As a** school administration user,
**I want to** be sure that only authorised staff can open the Pre_Exam Preparation
Report module,
**so that** examination preparation data is protected from unauthorised users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (minimum access level 1), then only
  authorised users are allowed in. Everyone else is turned away before the screen is
  shown, with no error message.
- Given an authorised user passes the access check and the check returned a school
  number, then the selection screen opens with that school pre-filled and the school's
  short name shown.
- Given the user leaves the school field blank, then the description shows "ALL SCHOOL"
  and the reports will cover every active school.

**Business Rules Covered:** BR-001 (access check required), BR-002 (own school
pre-filled), BR-003 (blank means all school)

#### User Interface

No screen is presented during the access check. If the user passes, the selection screen
opens immediately (green-screen title: "Print Pre Examination Perparation - Report",
DDS record format: SCRN1). If the user does not pass, the system returns quietly to the
calling menu.

---

### US-004 | Head-Office Access to the Teacher Workload View

**As a** head-office examination staff member,
**I want to** be able to request the "Summary Report By Teaching Teachers" view,
**so that** I can see how many candidates each teaching teacher is responsible for ahead
of the examination.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given my user profile is a head-office profile (the access check returned school 150
  and my school access list carries the required flag), when the screen opens, then the
  "Summary Report By Teaching Teachers" option is available for me to tick.
- Given I am not a head-office profile, when the screen opens, then the "Summary Report
  By Teaching Teachers" option is not typeable; I can only request the "Summary Report
  By Examination Candidates" view.
- Given the availability is decided when the screen opens, then it does not change if I
  later search for a different school.
- Given the business meaning of the access-list flag used for this gate, then: Unable to
  determine from source code.

**Business Rules Covered:** BR-009 (head-office gate for the teacher report)

#### User Interface

On SCRN1, row 14 shows "Summary Report By Examination Candidates" (always available) and
row 16 shows "Summary Report By Teaching Teachers" (available only to head-office
profiles). No additional screen is involved.

---

## Epic 2: Building the Selection

This epic covers how the user assembles the report request: school/store, exam period,
examination code, and which report(s) to print.

---

### US-002 | Select the School, Exam Period, Examination Code, and Report(s)

**As a** school administration user,
**I want to** specify which school (or all schools), exam period, examination, and
summary report(s) I need,
**so that** the printed preparation summaries cover precisely what I am planning for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that exists, then the school's short name appears next to
  the number.
- Given I press Cmd02, then a store search opens; if the returned number is zero the
  description shows "ALL SCHOOL"; if the returned number exists, the school's short name
  is shown.
- Given the Cmd02 search returns a number that does not exist, then the description
  field shows the "ALL SCHOOL" text (no error is displayed at this step); the selection
  is only rejected when I press Cmd07.
- Given I press Cmd03, then an exam code search opens; when I select a code, its
  internal number and name appear below the code field.
- Given I type an exam period that is not a valid month (YYYYMM), then "Invalid date
  keyed in !" is shown.
- Given no exam application data exists for my chosen school and period, then "No
  candidate found for this PERIOD !" is shown.
- Given I type an examination code that does not exist, then "Examination Code not
  found, please check !" is shown.
- Given I type 'X' in one or both report option fields and press Cmd07, then exactly
  that report (or both, in that order) is queued for printing.
- Given I tick nothing, or type anything other than 'X' in an option field, then
  "Please select by 'X' only !" is shown and the offending option field(s) are
  highlighted.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-006, BR-007, BR-008, BR-010

#### User Interface

**Screen:** Pre_Exam Preparation Report (green-screen title: "Print Pre Examination
Perparation - Report", DDS record format: SCRN1). Fields: School/Store number (row 5)
with short name (row 5, hint "(Blanks = All School)"), Examination Period YYYYMM (row 7,
hint "( YYYYMM )"), Examination Code (row 9) with resolved exam number and name (rows
9-10), and two report options (row 14 "Summary Report By Examination Candidates", row
16 "Summary Report By Teaching Teachers", under the heading "'X' To Select Report To
Print:"). Action keys: Cmd01 (Return), Cmd02 (Srch Store), Cmd03 (Srch Exam Code),
Cmd07 (Accept). The date and time appear at the top right.

---

## Epic 3: Producing the Reports

This epic covers submitting the reports to run in the background and getting clear error
guidance.

---

### US-003 | Submit the Preparation Reports as a Background Job

**As a** school administration user,
**I want to** submit the preparation reports and be able to continue working while they
print,
**so that** I am not tied to the screen while the reports run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 with a fully valid selection, then the system submits a background
  job named SXM574JQ to the configured print job queue.
- Given the job is submitted, then the system shows the job status via the shared job
  message program.
- Given I press Cmd01 instead of Cmd07, then nothing is submitted and I return to the
  menu.
- Given I requested the candidates report (or both), then the "By School By Grade"
  report prints: one line per school and grade with the candidate count and total
  duration in minutes and hours, a Sub-Total line per school, and a Grand-Total line at
  the end.
- Given I requested the teacher report (or both), then the "By Teaching Teacher" report
  prints: one line per school, teacher (number, type, name), and grade with the
  candidate count; no totals.
- Given I requested both reports, then the candidates report prints first and the
  teacher report immediately follows in the same job.
- Given the same selection is submitted twice at once by two users, then each job works
  on its own private copy of the aggregation work file and the results do not mix.
- Given both reports run, then each prints a page header (user, date, time, period, exam
  code and name, page number) on the first page and after every 50 lines, and ends with
  "**** END OF REPORT ****".

**Business Rules Covered:** BR-011 (background job submission), BR-012 (private work
file), BR-013 (report 1 content), BR-014 (report 2 content), BR-015 (headers and
footers)

#### User Interface

No screen is shown while the job runs; the job status message comes from the shared
program MSGJOBQ after submission.

**Note for Business Owners:** the exact destination print queue is set by system option
8228 (looked up via MENU16), which is not staged. Unable to determine from source code
which queue is configured in production.

---

### US-005 | Clear Error Guidance When the Selection Cannot Be Processed

**As a** school administration user,
**I want to** see a clear error when my selection is incomplete, invalid, or not
authorised,
**so that** I can correct my entry instead of wondering why nothing happens.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given my selected school does not exist in the school register, then "Store / School
  not exist, please check !" is shown and the school row is highlighted.
- Given I am not authorised for the selected school (per the authority check as staged),
  then "You are not authorised to access this school." is shown.
- Given my exam period is blank, then "Exam Period must not be blank !" is shown and the
  period row is highlighted.
- Given my examination code is blank, then "Examination Code must not be blank !" is
  shown and the exam code row is highlighted.
- Given I select no report, then "Please select by 'X' only !" is shown with both
  option fields highlighted.
- Given an error is shown, then the screen stays open so I can correct the entry and
  press Cmd07 again.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-008, BR-010

#### User Interface

Errors appear in the red message row (row 19) of SCRN1, with the related field row
highlighted. For Cmd02 school search failures the message appears in the school
description field instead.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Authority check partly commented out | The per-school authority check logic is commented out in the staged source while the test on its result flag remains; the flag is never assigned and not declared, so the effective behaviour: Unable to determine from source code. The live member may differ. | US-005 |
| Head-office gate criteria | The teacher report option depends on school 150 plus a flag in the user's school access list; the meaning of the flag: Unable to determine from source code. | US-004 |
| Candidates-exist gate | The "no candidate found" check is positional in the application file; whether it can pass for a different period/school than selected: Unable to determine from source code (file key layout not staged). | US-002, US-005 |
| Teacher type codes | The teacher report resolves names from two different registers depending on a type code ('1' versus other); the meaning of the codes: Unable to determine from source code. | US-003 |
| Exam code search not staged | The Cmd03 exam code search program (SXM505) is not staged; its behaviour: Unable to determine from source code. | US-002 |
| Print job queue from system option | The destination print job queue comes from system option 8228 (MENU16); the option table is not staged. | US-003 |

---

## Considerations for Modernisation

1. **Reconcile the authority check.** The commented-out per-school check and the
   orphaned flag test should be repaired or removed so that the "not authorised" path
   behaves as documented (same issue as the SXM535 and SXM538 modules).

2. **Document the head-office gate and teacher type codes in a data dictionary** so the
   rules are discoverable without reading the program source.

3. **Make the candidates-exist check exact** on the selected school and period.

4. **Use on-demand aggregation** instead of per-job physical work-file members for the
   two report projections.

5. **Make the print destination configurable per module** rather than a shared system
   option number.

6. **Recover the missing exam code search program (SXM505)** for a complete module
   inventory.

---

*End of SXM574 User Stories (Business View v2.0)*
*Stories traced to local staged source: SXM574CL.CLP, SXM574.RPG, SXM574FM.DSPF, SXM574JQ.CLP, SXM575.RPG, SXM575RP.PRTF, SXM576.RPG, SXM576RP.PRTF*
*Document standard: Business View v2 | December 2026*
