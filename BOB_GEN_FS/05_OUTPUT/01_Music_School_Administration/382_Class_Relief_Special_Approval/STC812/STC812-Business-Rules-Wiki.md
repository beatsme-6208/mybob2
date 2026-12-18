# Class Relief Special Approval
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business rules and functional behaviour of the Class Relief
Special Approval module (STC812) in the Yamaha Music (Asia) AS/400 School Administration
system. It is written in business language for business analysts, functional consultants,
and operations managers.

Where behaviour cannot be directly observed from the supplied source code, this document
states: "Unable to determine from source code." No business rules or process steps have
been invented beyond what is present in the staged source files.

This module has no CL controller -- it is called directly from the menu. No authentication
program (SGM580) is called; access is controlled through the menu's own authority system.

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

This module displays a list of class relief records that require special approval. Special
approval is required when: (a) the relief teacher's pay rate is higher than the rate of
the teacher on leave, or (b) the teacher on leave is on a fixed-pay contract (and the
relief teacher is not) -- a rule added June 2017 requiring both HRD and EDU approval.

The user can optionally filter records by school number. Each listed record shows the
school, course unit, absence type, leave date, the teacher on leave (with fixed-pay flag
and rate), the relief date, and the relief teacher (with fixed-pay flag and rate).

The user selects records with 'X' and presses Cmd 07 to approve them. Option 'I' is
available to view record details via STC732. Only records with leave application dates
on or after the calculated earliest eligible date (OPTION 8310 days back from today) are
shown.

| Property | Value |
|---|---|
| Module Name | Class Relief Special Approval |
| Primary Program | STC812 |
| Controller | None (called directly) |
| Screen File | STC812FM (DDS) |
| DDS Record Formats | SCRN2 (subfile), SCRN1 (subfile control), SCRN3 (footer) |
| Primary Database Files | STCRELL4 (class relief logical), STCREX (class relief approval update) |
| Related Files | OPTIONS, MENUCTL, MENUPRF, SGMTRD, STCMST, STCAPL, STCCNT |
| Business Area | Music School Administration -- Teacher Payroll / Class Relief |

---

## 2. How to Access This Module

This module is called directly from the Music School Administration menu. No separate
controller or authentication program is involved.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC812 |

---

## 3. User Stories

### US-001 | Browse Class Relief Records Requiring Special Approval

**As an** HR/EDU administrator,
**I want to** see a list of class relief records that require special approval,
**so that** I can identify which reliefs need to be reviewed and approved before payout.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I open the module, when the system loads, then a subfile list is displayed showing class relief records requiring special approval for the user's authorised schools.
- Given the list is loaded, then each row shows: School, Course Unit, Absence Type, Leave Date, Day, Teacher Name on Leave (with fixed-pay flag and rate), Relief Date, Day, Relief Teacher Name (with fixed-pay flag and rate).
- Given no records require special approval, then the list is empty and no records are shown.
- Given I enter a School Number and press Cmd 02 (Search School), then the list reloads filtered to that school.
- Given the system option 8310 is not set up, then the module exits without displaying any list.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-005

#### User Interface
SCRN1 (green-screen title: 'Class Relief Special Approval', DDS record format: SCRN1 = subfile control)
SCRN2 (DDS record format: SCRN2 = subfile rows)
SCRN3 (DDS record format: SCRN3 = footer with function key labels)
- Mode: Subfile Browse
- School field: 3-digit numeric input (row 4); blank = all authorised schools
- Earliest Leave Application Date shown at row 5 (calculated from OPTION 8310 days back)
- Subfile columns: Sel, School, Course Unit, Absence Type, Leave Date, Day, Teacher Name/Fixed Pay/Rate, Relief Date, Day, Relief Teacher Name/Fixed Pay/Rate
- Action keys: Cmd 01 = Return, Cmd 02 = Search School, I = View Details (calls STC732), "X" + Cmd 07 = Accept Record

---

### US-002 | Filter Records by School

**As an** HR/EDU administrator,
**I want to** filter the relief approval list by a specific school number,
**so that** I can focus on records for schools I am responsible for.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I enter a School Number and press Cmd 02 (Search School), then the system calls the school lookup (TBL009) to validate/select the school.
- Given I select a valid school, then the subfile reloads showing only records for that school.
- Given I enter no school number (blank), then all records for my authorised schools are shown.

**Business Rules Covered:** BR-005

#### User Interface
SCRN1 -- School field (row 4, 3-digit input). Cmd 02 = Search School (row 23, white).

---

### US-003 | View Relief Record Details

**As an** HR/EDU administrator,
**I want to** view the full details of a specific class relief record before approving it,
**so that** I can make an informed approval decision.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I enter 'I' next to a record and press Enter, then program STC732 is called with the record identifiers to display its full details.
- Given STC732 returns, then the subfile is redisplayed.

**Business Rules Covered:** BR-006

#### User Interface
SCRN2 subfile row -- SEL column (1-character input, column 2). Enter 'I' to view details.

---

### US-004 | Approve Selected Records

**As an** HR/EDU administrator,
**I want to** select class relief records with 'X' and press Cmd 07 to approve them,
**so that** the approved records can proceed to payroll payout.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I mark one or more records with 'X' and press Cmd 07 (Accept), then the system processes each selected record.
- Given a selected record is not already approved (not yet in STCREX approval file), then the system stamps the approval date, time, and user number, and updates the record.
- Given I press Cmd 07 without selecting any records with 'X', then an error "Please select at least one record for payment process." is shown.
- Given a record is marked 'X' but approval is blocked by EDU (error 02 condition), then an error "This rec require approval from EDU." is shown (note: the specific EDU validation condition is unable to determine from source code).
- Given approval is recorded, then the subfile reloads to reflect the updated state.

**Business Rules Covered:** BR-007, BR-008

#### User Interface
SCRN2 subfile row -- enter 'X' in SEL column. SCRN3 footer: '"X" + Cmd 07 = Accept Rec' (row 23, pink).

---

### US-005 | Return to Menu

**As an** HR/EDU administrator,
**I want to** exit the module at any time.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I press F1 (Return), then the module exits.

**Business Rules Covered:** None specific.

#### User Interface
SCRN3 footer -- Cmd 01 = Return (row 22, white).

---

## 4. Business Rules

### BR-001: System Option 8310 Must Be Configured

**Rule:** At startup, the module reads system option 8310 from the OPTIONS file. This option holds the maximum number of days backward from today for which leave application dates are eligible for special approval. If option 8310 is not set up, the module exits immediately without displaying any records.

**Business Impact:** If system option 8310 is missing, no class relief records can be presented for special approval. The option must be maintained to keep the module operational.

**Source:** Enforced in the initialisation section of the main program.

---

### BR-002: Only Records with Leave Date Within Eligibility Window Are Shown

**Rule:** Records where the leave application date (SCLADT) is earlier than the calculated earliest eligible date (WBYMD8 = today minus OPTION 8310 days) are excluded from the subfile list.

**Business Impact:** Approvals cannot be granted for leave applications that are too old (beyond the configured maximum days). This prevents retroactive approvals outside the allowed window.

**Source:** Enforced in the LDSFLE subroutine.

---

### BR-003: Only Records Within the Current Payroll Period End Date Are Shown

**Rule:** Records where the relief date (SCRDTE) is later than the calculated payroll period end date (WLYMD8) are excluded from the list. WLYMD8 is derived from SGMTRD (payroll processing date) or defaults to the last day of the current month.

**Business Impact:** Records for relief dates beyond the current payroll period are excluded, preventing premature approvals for future payroll periods.

**Source:** Enforced in the LDSFLE subroutine.

---

### BR-004: Records Where Relief Is Not Payable Are Excluded

**Rule:** Records where the relief pay flag (SCRPAY) is 'N' (relief not payable) are excluded from the special approval list.

**Business Impact:** Only records where there is an actual payable relief are eligible for special approval.

**Source:** Enforced in the LDSFLE subroutine.

---

### BR-005: User Must Be Authorised for the School

**Rule:** For each record, the system calls SGM527 to verify that the current user is authorised for the school associated with the relief record. Records for schools where the user is not authorised are excluded from the subfile.

**Business Impact:** Each administrator sees only records for schools they are authorised to manage.

**Source:** Enforced in the LDSFLE subroutine via SGM527 call.

---

### BR-006: Special Approval Required When Relief Rate > On-Leave Teacher Rate

**Rule:** Special approval is required (record is included in the list) when the relief teacher's pay rate (SCRRER) is greater than the approved rate already on file for that application (SXRRER from STCREX). This covers the case where a commission-rate relief teacher stands in for a lower-rate teacher on leave.

**Business Impact:** Management oversight is required when payout to the relief teacher would exceed the normal expectation.

**Source:** Enforced in LDSFLE via rate comparison (SCRRER IFGT SXRRER).

---

### BR-007: Special Approval Required When On-Leave Teacher Is Fixed Pay (from June 2017)

**Rule:** From June 2017, if the teacher on leave is on a fixed-pay contract AND the relief teacher is not on a fixed-pay contract, special approval from both HRD and EDU is required. Prior to this change, fixed-pay teachers were excluded; this rule reversal added new approval requirements.

**Business Impact:** Fixed-pay teachers on leave whose classes are covered by commission-rate relief teachers now require a two-level approval (HRD and EDU). Business should ensure both approvers are available in the workflow.

**Source:** Enforced in LDSFLE (WMTCTF IFEQ 'Y' AND WRTCTF ANDNE 'Y' -> SETON 14; added 21/6/17).

---

### BR-008: Approval Recorded with Date, Time, and User

**Rule:** When a record is approved (selected with 'X' and Cmd 07 pressed), the system updates STCREX with the current date, current time, and the approving user's internal number. Only records not already approved (CHAIN STCREX found with no prior approval date) are updated.

**Business Impact:** Each approval is fully auditable: who approved it, when, and at what time.

**Source:** Enforced in the main processing loop after Cmd 07 is accepted.

---

## 5. Process Flow

1. The user selects Class Relief Special Approval from the menu. STC812 is called directly (no CL controller).
2. The system reads MENUCTL (key=1) for school name. Reads MENUPRF for the user's internal number.
3. The system reads OPTIONS key 8310 to get the maximum days backward for eligibility. If not found, the module exits.
4. The system calculates the earliest eligible leave application date: today minus OPTION 8310 days (via DATE05, DAT505, DAT507).
5. The system gets the current date (DATE10, DAT507) and determines CURYM. Reads SGMTRD to get the payroll processing date; calculates the payroll period end date (WLYMD8).
6. The subfile is cleared and loaded via subroutine LDSFLE. Records from STCRELL4 (status 'C') are evaluated. Records failing any filter (date window, pay flag, school authority, rate comparison) are skipped.
7. SCRN1 (subfile control) and SCRN2 (subfile rows) and SCRN3 (footer) are displayed.
8. The user optionally enters a School Number. Cmd 02 -> TBL009 school lookup -> subfile reloads.
9. The user enters 'I' next to a record -> STC732 called for details -> returns to list.
10. The user enters 'X' next to one or more records and presses Cmd 07.
11. The system scans all subfile rows. For each 'X' record: CHAIN STCREX; if found and not yet approved: stamp approval date/time/user, UPDATE STCREX.
12. If no 'X' records were selected: error "Please select at least one record for payment process."
13. After processing, the subfile reloads (GOTO RESTR).
14. F1 (Cmd 01): module exits.

---

## 6. Validation Rules

| ID | Validation | What Happens if It Fails |
|---|---|---|
| V-001 | OPTIONS key 8310 must exist | Module exits immediately without displaying any screen |
| V-002 | Leave application date must be >= earliest eligible date | Record excluded from subfile list |
| V-003 | Relief date must be <= payroll period end date | Record excluded from subfile list |
| V-004 | Relief must be payable (SCRPAY <> 'N') | Record excluded from subfile list |
| V-005 | User must be authorised for the relief record's school (SGM527) | Record excluded from subfile list |
| V-006 | Special approval criteria must be met (rate or fixed-pay rule) | Record excluded from subfile list |
| V-007 | At least one record must be selected with 'X' before Cmd 07 | Error "Please select at least one record for payment process." |

---

## 7. Data Entities

### 7.1 Class Relief Record

Represents a class relief assignment that may require special approval.

| Business Field | Description | Rule |
|---|---|---|
| School Number | School associated with the relief | Filtered by user authority (SGM527) |
| Course Unit | The class/course for which relief was provided | Displayed on subfile row |
| Absence Type (Course) | Category of the teacher's absence | Displayed on subfile row |
| Leave Date | Date the teacher on leave was absent | Must be within the eligibility window |
| Relief Date | Date the relief lesson was provided | Must be within payroll period |
| Relief Pay Flag | Whether relief is payable | Must be 'Y' to be eligible for approval |

### 7.2 Teacher on Leave

The teacher whose absence triggered the class relief requirement.

| Business Field | Description | Rule |
|---|---|---|
| Teacher Name | Display name (built from name components) | Displayed on subfile row |
| Fixed Pay Flag | Whether the teacher is on a fixed-pay contract | Affects special approval requirement (BR-007) |
| Pay Rate | The teacher's commission rate | Used in rate comparison (BR-006) |

### 7.3 Relief Teacher

The teacher who provided the relief lesson.

| Business Field | Description | Rule |
|---|---|---|
| Teacher Name | Display name | Displayed on subfile row |
| Fixed Pay Flag | Whether the relief teacher is on a fixed-pay contract | Affects approval requirement |
| Pay Rate | The relief teacher's commission rate | Compared to teacher on leave rate (BR-006) |

### 7.4 Approval Record

Tracks whether special approval has been granted for a relief record.

| Business Field | Description | Rule |
|---|---|---|
| Application Number | Links back to the original relief application | Composite key: application# + sequence# |
| Approval Date | Date approval was granted | Stamped at approval time |
| Approval Time | Time approval was granted | Stamped at approval time |
| Approver User Number | Internal user number of the approving administrator | Stamped at approval time |

### 7.5 System Option 8310

| Business Field | Description | Rule |
|---|---|---|
| Option Value | Maximum number of days backward for leave application eligibility | Must be configured; absence blocks module |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| GETDAT | Get current system date (6-digit, no century) | Available (CTLSRC) |
| DATE05 | Calculate a date by subtracting days | Available (CTLSRC) |
| DAT505 | Reformat date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| DATE10 | Get current system date with century | Available (CTLSRC) |
| SGM527 | Check user authority for a specific school | Unable to determine from source code (not staged) |
| TBL009 | School lookup / search screen | Unable to determine from source code (not staged) |
| SST508 | Build teacher full name from name components | Not staged |
| STC732 | View class relief record details | Not staged |

### Database Files Used

| File | Mode | Purpose |
|---|---|---|
| OPTIONS | Input keyed | System options -- reads key 8310 for max days backward |
| MENUCTL | Input | Session context -- school name display |
| MENUPRF | Input keyed | User profile -- retrieves user's internal number via QUSER |
| SGMTRD | Input keyed | Payroll processing date -- calculates payroll period end |
| STCRELL4 | Input keyed | Class relief logical file -- source of records for subfile |
| STCMST | Input keyed | Teacher master -- retrieves teacher name fields |
| STCAPL | Input keyed | Leave application -- retrieves leave application type/status |
| STCCNT | Input keyed | Teacher contract -- checks if relief or MC teacher is on a fixed-pay contract |
| STCREX | Update keyed | Class relief approval -- read and updated when approval is stamped |

---

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | Menu-level authority only (no SGM580 call) | No explicit authentication program in STC812 |
| View records for a school | User must be authorised for that school (SGM527 check per record) | Records for unauthorised schools are silently excluded |
| Approve records | Same menu-level authority | No additional password or escalation |

**Security Risk Note:** This module has no programmatic authentication check (no SGM580 or equivalent). Access security relies entirely on the calling menu's authority controls. If a user can invoke STC812 directly (bypassing the menu), they would have unrestricted access. Business should ensure the program object is not callable outside the menu system.

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| Please select by 'X' the records. | Defined (ERR,1) but code path in staged source appears unused -- see Known Gaps |
| This rec require approval from EDU. | Defined (ERR,2) but specific trigger condition is unable to determine from source code |
| Please select at least one record for payment process. | Cmd 07 pressed but no 'X' selections made in subfile |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication check | STC812 has no SGM580 or equivalent call. Access is menu-driven only. | All |
| SGM527 not staged | The school authority check program is not staged. Its validation logic is unknown. | US-001, US-002 |
| TBL009 not staged | The school lookup program is not staged. | US-002 |
| STC732 not staged | The record detail view program is not staged. | US-003 |
| SST508 not staged | Teacher name building utility not staged. | US-001 |
| ERR,1 "Please select by 'X'" | Defined but no code path found in staged source triggering this message specifically. The 'Please select at least one record' (ERR,3) message appears to cover this case. | US-004 |
| ERR,2 "This rec require approval from EDU" | Defined but the precise condition that triggers this message is unable to determine from source code. | US-004 |
| STCREX update lock | STCREX is opened as Update File (UF). If multiple users run STC812 concurrently, record locking behaviour is unknown. | US-004 |
| Payroll period end date logic | WLYMD8 is derived from SGMTRD. If SGMTRD is missing for the current month, records are filtered against CURYM*100+31, which may not accurately represent the last day of the month. | US-001 |

---

## 12. Considerations for Modernisation

1. The absence of an authentication program (no SGM580) is a security design gap. Modern systems would apply role-based access control at the application layer.
2. The rate comparison and fixed-pay contract check (CHKTCT, CHKMTC subroutines) encode complex business rules in RPG. These should be externalised as a named approval eligibility service.
3. The 'days backward' calculation (OPTION 8310) is a system option stored in a general-purpose OPTIONS file. Modern systems would use a named configuration parameter.
4. The EDU approval path (ERR,2) is defined but its trigger is unclear from the staged source. Business should clarify the two-level (HRD + EDU) approval workflow before modernisation.
5. The subfile model (12 rows per page) is a green-screen pagination approach. A modern UI would use a sortable, filterable table with pagination or infinite scroll.
6. The payroll period end date calculation (SGMTRD + fixed day 31 fallback) is fragile. A proper date-last-of-month function should replace it.

---

*End of Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC812_Class_Relief_Special_Approval\*
