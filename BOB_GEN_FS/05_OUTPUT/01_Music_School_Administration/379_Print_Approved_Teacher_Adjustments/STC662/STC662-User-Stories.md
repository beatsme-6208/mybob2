# Print Approved Teacher Adjustments
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document presents the user stories for the Print Approved Teacher Adjustments module
(STC662). It is written in business language suitable for business owners, product owners,
and test teams. No RPG field names, indicator numbers, or opcodes appear in this document.

Where screen behaviour cannot be fully traced to the staged source, the note "Unable to
determine from source code" is used. Screen names follow the convention:
(green-screen title: '...', DDS record format: SCRNx).

---

## Metadata

| Property | Value |
|---|---|
| Module | Print Approved Teacher Adjustments |
| Primary Program | STC662 |
| Controller | STC662CL |
| Menu | Music School Administration |
| Business Area | Teacher Payroll -- Adjustment Reporting |
| Primary Users | HRD (Human Resources Department) staff |
| Document Version | 2.0 |
| Generated | December 2026 |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-002 | Authenticate user and enforce HRD-only restriction |
| Epic 2: Parameter Entry | US-003 | Enter and validate print selection parameters |
| Epic 3: Batch Print Submission | US-004 | Submit background print job for approved adjustments |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC662CL |

---

## Epic 1: Access and Security

This epic covers the two-stage access control applied to this module: first, standard school
user authority is verified; second, HRD-specific registration is checked. Only users who
pass both checks can reach the print prompt.

---

### US-001 | Verify School User Authority

**As a** school administration system user,
**I want to** be authenticated as an authorised school user before the module loads,
**so that** only staff with a valid school user profile can attempt to access this function.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits immediately without displaying any screen.
- Given my profile meets minimum level 1, when the controller check passes, then the system proceeds to load the display program and perform the HRD user check.

**Business Rules Covered:** BR-001 (School user authority at minimum level 1)

#### User Interface
No screen is presented for this check. The controller silently returns the user to the menu if authority is insufficient.

---

### US-002 | HRD-Only Access Warning

**As a** school administration user who is NOT registered as an HRD user,
**I want to** see a clear warning message when I attempt to access this HRD-only module,
**so that** I understand why access is denied and can exit cleanly.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am a valid school user but NOT listed in the HRD user register, when the module loads, then SCRN1 is displayed showing the message "You must be a HRD user to access the program!"
- Given SCRN1 is displayed, when I press F1 (Return), then the module closes.
- Given SCRN1 is displayed, when I press F7, then the system loops and SCRN1 remains displayed (no other action is taken).
- Given I am a registered HRD user, then SCRN1 is not shown and I proceed directly to SCRN2.

**Business Rules Covered:** BR-002 (HRD user restriction)

#### User Interface
SCRN1 (green-screen title: 'Print Approved Teacher Adjustments', DDS record format: SCRN1)
- Mode: Access Warning / Read-only
- Warning message: "You must be a HRD user to access the program!" (pink text, row 7)
- Decorative border lines in pink (rows 6 and 9)
- Instruction: "Press <F1> to quit." (row 8, pink)
- Action keys: F1 = Return (exit module)
- School name displayed in reverse image at top of screen

---

## Epic 2: Parameter Entry

This epic covers the selection screen where HRD users enter and validate the print
parameters before the batch job is submitted.

---

### US-003 | Enter and Validate Print Parameters

**As an** HRD user,
**I want to** enter a Payment Year/Month and Adjustment Status before submitting the print job,
**so that** only the correct and validated set of approved adjustments is included in the report.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am an HRD user, when SCRN2 is displayed, then the Payment Year/Month field is pre-filled with the current year/month.
- Given SCRN2 is displayed, when I clear the Payment Year/Month or leave it as zero, then an error "Payment Yr/Mth must not be blank !" is shown and I must re-enter.
- Given SCRN2 is displayed, when I leave Adjustment Status blank, then an error "Adjustment Status must not be blank !" is shown.
- Given I enter an Adjustment Status code that does not exist in the valid status table, then an error "Adjustment Status not exist, please check !" is shown.
- Given I enter '?' for Adjustment Status, when I confirm, then the system invokes the status code lookup and I can select a valid code.
- Given I select a valid status code via the lookup, when I return to SCRN2, then the status code and its description are populated on screen.
- Given I enter a valid Payment Year/Month but no payroll records exist for that period, when I press F7, then an error "Payment Yr/Mth has no records, please check !" is shown.
- Given all fields are valid, when I press F7 (Accept Print), then the system proceeds to submit the batch print job.
- Given I press F1 (Return) at any time, then the module exits without submitting a print job.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

**Key Dependency:** The '?' lookup relies on TBLF03 and TBLF04 for the status code selection screen. If these programs are unavailable, guided status selection will not function.

#### User Interface
SCRN2 (green-screen title: 'Print Approved Teacher Adjustments', DDS record format: SCRN2)
- Mode: Print Parameter Entry
- Fields:
  - Payment Yr/Mth: 6-digit numeric input (YYYYMM), editable, pre-filled with current year/month
  - Adjustment Status: 1-character input field; shown with '?' prompt indicator
  - Adjustment Status Description: 35-character read-only display populated after code lookup or validation
- Error message area: row 20 (high-intensity display)
- Action keys: F1 = Return, F7 = Accept Print (shown in red at row 22)
- School name in reverse image at top; system date and time displayed

---

## Epic 3: Batch Print Submission

This epic covers the submission of the background print job after all parameters have been
validated on SCRN2.

---

### US-004 | Submit Approved Adjustments Print Job

**As an** HRD user,
**I want to** submit the Approved Teacher Adjustments report as a background print job,
**so that** the report is generated without occupying my workstation and I can continue other tasks.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given all parameters are valid and I press F7, when the system submits the job, then program STC663 is called in a background job on the job queue retrieved from the control table.
- Given the job is submitted, when submission completes, then a job queue message is displayed to confirm submission.
- Given the job queue message is confirmed, then I am returned to the menu.
- Given the job queue lookup (MENU16, key 8228) fails or returns no queue name, the resulting behaviour is unable to determine from source code.

**Business Rules Covered:** BR-007 (Batch print via job queue)

**Key Dependency:** STC663 (the report program) is not staged. Its output format and selection logic are unknown.

#### User Interface
No additional screen is presented by this module after F7 is pressed. The job queue message is displayed by the MSGJOBQ program (a shared utility). After MSGJOBQ completes, the user is returned to the menu.

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC663 not staged | The print program STC663 is not available for review. Its output layout, column headings, and selection criteria are unknown from the staged source. | US-004 |
| Error message 04 undefined | "Adjustment not available for future month!" is defined in the source but no corresponding validation code path was found. This rule may be incomplete or removed. Business should clarify whether future-month blocking is required. | US-003 |
| HRDUSR maintenance gap | No maintenance screen for HRDUSR is included in this module. If the HRD user register is not kept current, users may be incorrectly blocked or granted access. | US-002 |
| Hard-coded job queue key | The job queue used for batch printing is determined by a hard-coded key (8228) in the MENU16 control table. Any change to this table entry would silently redirect print jobs. | US-004 |

---

## Considerations for Modernisation

1. The HRD-only restriction relies on a custom data file (HRDUSR). Modern systems use role-based access control, which is more auditable and maintainable.
2. The '?' prompt for Adjustment Status is a green-screen shortcut. A modern interface would present a dropdown or searchable list.
3. Batch job submission via SBMJOB provides no interactive status feedback. A modern system would show job progress and allow retrieval of completed reports.
4. The hard-coded control key (8228) for job queue selection should be a named configuration value for transparency and maintainability.
5. Payment Year/Month as a 6-digit numeric entry is error-prone. A month/year selector control would reduce mistakes.
6. The two-step access check (school authority + HRD register) would be simplified to a single role assignment in a modern identity management system.

---

*End of User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\*
