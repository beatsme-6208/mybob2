# Print Approved Teacher Adjustments
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business rules and functional behaviour of the Print Approved
Teacher Adjustments module (STC662) in the Yamaha Music (Asia) AS/400 School Administration
system. It is written in business language for use by business analysts, functional
consultants, and operations managers.

Where behaviour cannot be directly observed from the supplied source code, this document
states: "Unable to determine from source code." No business rules, field names, or process
steps have been invented or assumed beyond what is present in the staged source files.

Screen references use the convention: (green-screen title: '...', DDS record format: SCRNx).

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

This module allows an authorised HRD (Human Resources Department) user to submit a batch
print job for approved teacher payroll adjustments. The user selects a Payment Year/Month
and an Adjustment Status, and the system validates both entries before submitting a
background print job for the report STC663.

| Property | Value |
|---|---|
| Module Name | Print Approved Teacher Adjustments |
| Primary Program | STC662 |
| Controller | STC662CL |
| Screen File | STC662FM (DDS) |
| DDS Record Formats | SCRN1 (HRD access warning), SCRN2 (print prompt) |
| Primary Database File | STCPRHL1 (Payroll Header logical file) |
| Related Files | HRDUSR (HRD user list), TBLFLD (table field lookup), MENUCTL (menu control) |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu system. The user must
have a School Administration user profile at minimum access level 1 AND must be listed
as an HRD user to proceed past the initial access warning screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC662CL |

**Step-by-step access:**
1. Log in and navigate to the Music School Administration menu.
2. Select the option for "Print Approved Teacher Adjustments."
3. The system verifies school user authority (minimum level 1 via SGM580).
4. The system checks whether the current user is registered as an HRD user.
5. If NOT an HRD user, SCRN1 is displayed showing "You must be a HRD user to access the program!" -- the user must press F1 to quit.
6. If the user IS an HRD user, SCRN2 (the print prompt) is displayed.

---

## 3. User Stories

### US-001 | Authenticate as School User

**As a** school administration staff member,
**I want to** be verified as an authorised school user before accessing the module,
**so that** only staff with appropriate access can initiate payroll adjustment printing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system redirects me to the menu without displaying any screen.
- Given my profile meets minimum level 1, the system proceeds to the HRD user check.

**Business Rules Covered:** BR-001

#### User Interface
No screen is shown for the SGM580 check -- access is denied silently before the display program runs.

---

### US-002 | HRD Access Warning

**As a** non-HRD school administration user,
**I want to** receive a clear message when I attempt to access this HRD-only module,
**so that** I understand I do not have authority and can exit cleanly.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am a valid school user but NOT listed in the HRD user register, when the module loads, then SCRN1 is displayed with the message "You must be a HRD user to access the program!"
- Given SCRN1 is shown, when I press F1 (Return), then the module closes and I return to the menu.
- Given SCRN1 is shown, when I press F7, then the system loops back to SCRN1 (no action).

**Business Rules Covered:** BR-002

#### User Interface
SCRN1 (green-screen title: 'Print Approved Teacher Adjustments', DDS record format: SCRN1)
- Mode: Access Warning
- Message displayed: "You must be a HRD user to access the program!" (pink, row 7)
- Border lines displayed in pink (rows 6 and 9)
- Action key: F1 = Return (quit)

---

### US-003 | Enter Print Parameters

**As an** HRD user,
**I want to** enter a Payment Year/Month and Adjustment Status before printing,
**so that** the correct batch of approved teacher adjustments is submitted for printing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am an HRD user, when SCRN2 displays, then I can see the current Payment Year/Month pre-filled.
- Given I enter a Payment Year/Month, when it is zero or blank, then an error message is shown and I must correct it.
- Given I enter an Adjustment Status, when it is blank, then an error message is shown and I must correct it.
- Given I enter an Adjustment Status code, when it does not exist in the status table, then an error is shown.
- Given I enter '?' for Adjustment Status, when I confirm, then a lookup of valid status codes is invoked.
- Given I enter a valid Payment Year/Month and Adjustment Status, when I press F7 (Accept Print), then the system validates that payroll records exist for that year/month.
- Given no payroll records exist for the entered year/month, when I press F7, then an error message is shown.
- Given all validations pass, when I press F7, then a background print job is submitted and I return to the menu.
- Given I press F1 (Return) at any time, then the module closes.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

#### User Interface
SCRN2 (green-screen title: 'Print Approved Teacher Adjustments', DDS record format: SCRN2)
- Mode: Print Prompt
- Fields: Payment Yr/Mth (6-digit numeric, editable), Adjustment Status (1-character, output from lookup)
- Adjustment Status description shown next to the status code (read-only)
- Error message area: row 20
- Action keys: F1 = Return, F7 = Accept Print

---

### US-004 | Submit Batch Print Job

**As an** HRD user,
**I want to** submit the Approved Teacher Adjustments report as a background print job,
**so that** the report is printed without blocking my workstation.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given all parameters are valid and I press F7, when the system submits the job, then program STC663 is called in a background job queue obtained from MENU16 (key 8228).
- Given the job is submitted, when submission completes, then the system calls MSGJOBQ to display the job queue message.
- Given the job is submitted successfully, then I am returned to the menu.

**Business Rules Covered:** BR-007

#### User Interface
No additional screen -- the confirmation is handled by the MSGJOBQ program after batch submission.

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Before the display program is loaded, the controller validates the current user via the school authorisation program (SGM580) with group 'SCH' and minimum access level 1. If the user does not meet this level, the module exits immediately.

**Business Impact:** Unauthorised staff cannot view or interact with any screen in this module. The system silently returns the user to the calling menu.

**Source:** Enforced by the controller program before calling the display program.

---

### BR-002: HRD User Restriction

**Rule:** Even after passing the school user authority check, the system looks up the current user's internal number in the HRD user register (HRDUSR). If no matching record is found, SCRN1 is displayed showing a warning message, and the only available action is to press F1 to exit.

**Business Impact:** Only staff whose workstation number is registered in the HRD user file can proceed to enter print parameters. All other authorised school users are blocked at this point.

**Source:** Enforced in the main program after MENUCTL is opened and before SCRN2 is displayed.

---

### BR-003: Payment Year/Month is Mandatory

**Rule:** The Payment Year/Month field must not be zero. If the user clears or submits the field as zero, an error is shown and the prompt screen is redisplayed.

**Business Impact:** A print job cannot be submitted without a valid year/month selector. The user must correct the entry.

**Source:** Enforced in the display program before submitting the batch job.

---

### BR-004: Adjustment Status is Mandatory

**Rule:** The Adjustment Status field must not be blank. If left blank, an error is shown and the prompt screen is redisplayed.

**Business Impact:** The system cannot filter adjustments without a status code. The user must supply a value.

**Source:** Enforced in the display program before submitting the batch job.

---

### BR-005: Adjustment Status Must Be Valid

**Rule:** The entered Adjustment Status code must exist in the status table (TBLFLD, table name 'STPSTS'). If the code is not found, an error is shown. The user may enter '?' to invoke a lookup of valid codes via TBLF03/TBLF04.

**Business Impact:** Invalid status codes are rejected. The '?' prompt provides a guided selection from the valid code list, reducing data entry errors.

**Source:** Enforced in the display program against TBLFLD.

---

### BR-006: Payroll Year/Month Must Have Existing Records

**Rule:** Before submitting the batch job, the system verifies that at least one payroll header record exists in STCPRHL1 for the entered Payment Year/Month. If no records are found, an error is shown.

**Business Impact:** The print job is only submitted when there is data to print. This prevents empty or erroneous batch runs.

**Source:** Enforced in the display program by reading STCPRHL1 keyed on the Payment Year/Month.

---

### BR-007: Batch Print via Job Queue

**Rule:** The report is not printed interactively. The system retrieves the job queue from MENU16 (control key 8228) and submits STC663 as a background job on that queue. After submission, MSGJOBQ is called to display the job queue message to the user.

**Business Impact:** The print job runs in the background, allowing the user to return to other work immediately. The job queue used is determined dynamically from the MENU16 control table.

**Source:** Enforced by the controller program after the display program returns with key 'KG' (Accept Print).

---

## 5. Process Flow

1. The user selects the Print Approved Teacher Adjustments option from the menu.
2. The controller validates the user's school authority (minimum level 1). If not authorised, the module exits.
3. The display program opens the menu control file and reads the user's internal number.
4. The system retrieves the current date and sets the default Payment Year/Month to the current year/month.
5. The system checks whether the user's internal number exists in the HRD user register.
6. If NOT an HRD user: SCRN1 (HRD access warning) is displayed. The user may only press F1 to exit.
7. If the user IS an HRD user: SCRN2 (print prompt) is displayed with the default Payment Year/Month and the current Adjustment Status description.
8. The user reviews or updates the Payment Year/Month and Adjustment Status fields.
9. If the user presses F1 (Return), the module exits.
10. The system validates that Payment Year/Month is not zero; if zero, an error is shown and SCRN2 is redisplayed.
11. The system validates that Adjustment Status is not blank; if blank, an error is shown and SCRN2 is redisplayed.
12. The system looks up the Adjustment Status code in the status table; if not valid, an error is shown (unless '?' is entered, which invokes the code lookup).
13. The system verifies that payroll header records exist for the entered year/month; if none found, an error is shown.
14. If all validations pass, the display program returns control to the controller with key 'KG'.
15. The controller retrieves the job queue from MENU16 (key 8228).
16. The controller submits STC663 as a background print job on the retrieved job queue.
17. The controller calls MSGJOBQ to display the job queue submission message.
18. The module exits and the user is returned to the menu.

---

## 6. Validation Rules

| ID | Validation | What Happens if It Fails |
|---|---|---|
| V-001 | School user authority: user must meet minimum access level 1 | Module exits silently; user returned to menu |
| V-002 | HRD user check: user must exist in the HRD user register | SCRN1 warning displayed; only F1 (exit) is available |
| V-003 | Payment Year/Month must not be zero | Error message shown on SCRN2; field highlighted; user must re-enter |
| V-004 | Adjustment Status must not be blank | Error message shown on SCRN2; user must re-enter |
| V-005 | Adjustment Status must exist in the status table (STPSTS) | Error message shown; '?' entry invokes guided lookup |
| V-006 | Payroll header records must exist for the entered year/month | Error message shown on SCRN2; user must correct the year/month |

---

## 7. Data Entities

### 7.1 HRD User Register

The HRD user register records which internal user numbers (workstation/user IDs) are
authorised as HRD users. The module uses this to enforce the HRD-only access restriction.

| Business Field | Description | Rule |
|---|---|---|
| User Internal Number | Unique identifier for the user, used as the lookup key | Must match the current session user's number |

### 7.2 Adjustment Status Code

The adjustment status code identifies the state of teacher payroll adjustments (e.g. approved,
pending, cancelled). The list of valid codes and their descriptions is maintained in the
general table file under table name 'STPSTS'.

| Business Field | Description | Rule |
|---|---|---|
| Status Code | Single-character code identifying the adjustment status | Must exist in the STPSTS table |
| Status Description | Readable description of the status (up to 35 characters) | Displayed read-only on SCRN2 |

### 7.3 Payroll Header

The payroll header records summarise payroll activity for a given year/month combination.
The module validates that at least one header record exists before allowing the print job
to be submitted.

| Business Field | Description | Rule |
|---|---|---|
| Payment Year/Month | 6-digit year/month (YYYYMM format) used as the report selector | Must have at least one matching record |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (group SCH, minimum level 1) | Available (MMSRC) |
| DATE10 | Retrieves the current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| TBLF03 | Invokes the table field lookup selection screen for '?' prompt | Available (MMSRC) |
| TBLF04 | Retrieves description for a selected table field code | Available (MMSRC) |
| MENU16 | Retrieves the job queue name for batch submission (key 8228) | Available (CTLSRC) |
| MSGJOBQ | Displays the job queue submission message after SBMJOB | Available (CTLSRC) |
| STC663 | Background report program: prints Approved Teacher Adjustments | Unable to determine from source code (not staged) |

### Database Files Used

| File | Purpose |
|---|---|
| MENUCTL | Menu control file -- provides the user's internal number |
| TBLFLD | General table field file -- validates and describes the Adjustment Status code |
| HRDUSR | HRD user register -- controls access to HRD-only functions |
| STCPRHL1 | Payroll header logical file -- validates that records exist for the selected year/month |

---

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | School user, minimum access level 1 (via SGM580 group SCH) | Checked by controller before loading display program |
| View print prompt (SCRN2) | Must also be in the HRD user register (HRDUSR) | Enforced by the display program; non-HRD users see SCRN1 warning only |
| Submit print job | Requires both school authority and HRD registration | Both checks must pass |

**Security Risk Note:** The HRD restriction relies on a data-driven register (HRDUSR). If the HRDUSR file is not maintained, users could be incorrectly granted or denied HRD access. Regular review of the HRDUSR file is recommended.

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| Payment Yr/Mth must not be blank ! | Displayed on SCRN2 when Payment Year/Month is zero |
| Adjustment Status must not be blank ! | Displayed on SCRN2 when Adjustment Status is left blank |
| Adjustment Status not exist, please check ! | Displayed on SCRN2 when the entered status code is not found in the status table |
| Adjustment not available for future month ! | Defined in source but trigger condition is unable to determine from source code (error message 04 -- no corresponding validation code path found in RPG) |
| Payment Yr/Mth has no records, please check ! | Displayed on SCRN2 when no payroll header records exist for the entered year/month |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC663 not staged | The actual report program (STC663) is not staged. Its output format, page layout, and selection logic are unknown. | US-004 |
| Error message 04 unused | The source defines "Adjustment not available for future month!" but no corresponding validation code path was found in the RPG. This rule may be incomplete or was removed. | US-003 |
| HRDUSR maintenance | If HRDUSR is not kept current, users may be incorrectly blocked or granted HRD access. No maintenance screen for HRDUSR is part of this module. | US-002 |
| Job queue key 8228 | The job queue is retrieved using a hard-coded control key (8228) from MENU16. Changes to this control table key would silently affect which queue is used for printing. | US-004 |
| No future-month guard in code | Error message 04 ("Adjustment not available for future month!") is defined but its validation logic is absent from the staged RPG source. | US-003 |

---

## 12. Considerations for Modernisation

1. The HRD-only access restriction is enforced through a custom user register file (HRDUSR). In a modern system, this would be replaced by role-based access control (RBAC) managed in the security layer, eliminating the need for a separate data file.
2. The '?' prompt for Adjustment Status is a green-screen convention. In a web or GUI interface, this would be replaced by a dropdown list populated from the status table.
3. The batch print submission model (SBMJOB to STC663) could be replaced by a scheduled report service or on-demand PDF generation, giving users visibility of job status and output.
4. The hard-coded job queue control key (8228) in MENU16 is a maintenance risk. This should be externalised as a named configuration parameter.
5. The two-stage access check (school authority + HRD register) could be consolidated into a single role-based check in a modern identity management system.
6. Payment Year/Month is entered as a 6-digit number (YYYYMM). A modern interface would use a date picker or month selector to reduce input errors.

---

*End of Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC662_Print_Approved_Teacher_Adjustments\*
