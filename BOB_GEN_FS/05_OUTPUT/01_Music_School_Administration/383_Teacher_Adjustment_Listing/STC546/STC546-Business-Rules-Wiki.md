# Teacher Adjustment Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business rules and functional behaviour of the Teacher
Adjustment Listing module (STC546) in the Yamaha Music (Asia) AS/400 School
Administration system. It is written in business language for business analysts,
functional consultants, and operations managers.

Where behaviour cannot be directly observed from the supplied source code, this document
states: "Unable to determine from source code." No business rules or process steps have
been invented beyond what is present in the staged source files.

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

This module allows an authorised school user to print a Teacher Adjustment Listing for a
specific adjustment batch. The user enters or searches for a batch number; the system
displays the batch header details (school, payroll month, status, amounts, creator,
approver). The user then presses Cmd 07 (Accept Print) to trigger the print. The
appropriate report program is selected automatically based on the adjustment batch type:

| Type | Description | Report Program(s) |
|---|---|---|
| 1 | Class Relief Payout | STC755 |
| 2 | Normal Adjustment | STC547 |
| 3 | Exam Fee | SXM664CL (batch job) |
| 4 | Fixed Pay Teacher Incentive | STC547 + STC876CL |
| 5 | Token Payment | STC547 + STC890CL |
| 6 | Student Medical Leave Relief | SST220 + STC547 |
| 7 | Teacher Exam Grade Incentive | SXM715 + STC547 |

The module was written in 2001 and enhanced multiple times through 2026 to support new adjustment types.

| Property | Value |
|---|---|
| Module Name | Teacher Adjustment Listing |
| Primary Program | STC546 |
| Controller | STC546CL |
| Screen File | STC546FM (DDS) |
| DDS Record Formats | SCRN1 (print prompt) |
| Primary Database File | STCPRH (adjustment batch header) |
| Related Files | MENUCTL, TBLSTR, TBLFLD, SCHUSR |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Unable to determine from source code | STC546CL |

---

## 3. User Stories

### US-001 | Authenticate as School User

**As a** school administration staff member,
**I want to** be verified as an authorised school user before accessing the module,
**so that** only authorised staff can print teacher adjustment listings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I attempt to open the module, when my school user profile does not meet minimum access level 1, then the system exits silently.
- Given my profile meets minimum level 1, the system proceeds to display SCRN1.

**Business Rules Covered:** BR-001

#### User Interface
No screen is shown for the SGM580 check.

---

### US-002 | Enter Adjustment Batch Number

**As a** school payroll administrator,
**I want to** enter an adjustment batch number to review its details before printing,
**so that** I can confirm I am printing the correct batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given I am on SCRN1, when I enter a Batch Number and press Enter, then the system looks up the batch header.
- Given the batch exists, then the screen displays the batch details: School, Payroll Year/Month, Status, Status Description, Total Amount, Adjustment Type, Created By (ID and name), Created Date/Time, Approved By (ID and name), Approved Date/Time.
- Given the batch does not exist, then an error "Adjustment Batch Not exist, please check !" is shown.
- Given the batch is found, then the Adjustment Type is shown with a readable label (e.g. "ClsRelf", "Adjment", "ExamFee", "Inctive", "Token  ", "StdRelf", "GrdInct").

**Business Rules Covered:** BR-002, BR-003

#### User Interface
SCRN1 (green-screen title: 'Teacher Adjustment Printing', DDS record format: SCRN1)
- Mode: Print Prompt
- Fields: Adjustment Batch# (8-digit, editable, row 5), Store/School (3-digit, read-only display), Payroll YYYYMM (6-digit, read-only), Status + Description, Total Amount, Adjustment Type + label, Created By, Created Date/Time, Approved By, Approved Date/Time
- Action keys: Cmd 01 = Return, Cmd 02 = Search Batch, Cmd 07 = Accept Print

---

### US-003 | Search for Adjustment Batch

**As a** school payroll administrator,
**I want to** search for adjustment batches using a lookup screen,
**so that** I can find the correct batch without knowing the exact batch number.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria
- Given I press Cmd 02 (Search Batch), then program STC544 is called with the current year/month and my user number to present a batch selection list.
- Given I select a batch from STC544, then the batch number is populated and the batch header is displayed on SCRN1.

**Business Rules Covered:** BR-002

**Key Dependency:** STC544 (batch lookup) is not staged.

#### User Interface
SCRN1 -- Cmd 02 = Search Batch (row 22, white). STC544 opens a separate selection screen.

---

### US-004 | Print Adjustment Listing

**As a** school payroll administrator,
**I want to** print the Teacher Adjustment Listing for the selected batch,
**so that** I have a physical or printed record of the adjustment details.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria
- Given a valid batch is displayed on SCRN1, when I press Cmd 07 (Accept Print), then the system calls the appropriate report program based on the batch type.
- Given batch type is 1 (Class Relief), then STC755 is called.
- Given batch type is 2 (Normal Adjustment), then STC547 is called.
- Given batch type is 3 (Exam Fee), then SXM664CL is submitted as a background job on job queue from MENU16 (key 8228).
- Given batch type is 4 (Fixed Pay Incentive), then STC547 is called followed by STC876CL.
- Given batch type is 5 (Token Payment), then STC547 is called followed by STC890CL.
- Given batch type is 6 (Student Medical Leave Relief), then SST220 is called followed by STC547.
- Given batch type is 7 (Teacher Exam Grade Incentive), then SXM715 is called followed by STC547.
- Given I press Cmd 01 (Return) at any time, then the module exits without printing.

**Business Rules Covered:** BR-004

#### User Interface
SCRN1 -- Cmd 07 = Accept Print (row 22, red). Report programs are called by the controller after the display program returns with XCMDKY='KG'.

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** The controller validates school user authority (SGM580, group SCH, minimum level 1) before the display program is loaded. If not authorised, the module exits silently.

**Business Impact:** Only valid school user profiles can access the module.

**Source:** Enforced by the controller (STC546CL).

---

### BR-002: Adjustment Batch Must Exist

**Rule:** When a Batch Number is entered or selected, the system looks it up in the adjustment batch header file (STCPRH). If not found, an error is shown and the screen is cleared.

**Business Impact:** A listing cannot be printed for a non-existent batch.

**Source:** Enforced in the main program (CHAIN STCPRH).

---

### BR-003: Batch Header Details Displayed Before Print

**Rule:** Before the user can accept the print (Cmd 07), the full batch header is displayed: school number and short name, payroll year/month, status and description, total batch amount, adjustment type (with label), creator's user ID and name, creation date/time, approver's user ID and name, approval date/time.

**Business Impact:** The user can verify the batch is correct before committing to print.

**Source:** Enforced by the display program fetching data from STCPRH, TBLSTR, TBLFLD, SCHUSR.

---

### BR-004: Report Program Selection Based on Adjustment Type

**Rule:** After the user accepts print (Cmd 07), the controller selects the report program based on the batch type stored in STCPRH:
- Type 1: STC755 (Class Relief Payout List)
- Type 2: STC547 (Normal Adjustment Listing)
- Type 3: SXM664CL submitted via SBMJOB (Exam Fee -- batch job)
- Type 4: STC547 then STC876CL (Fixed Pay Incentive)
- Type 5: STC547 then STC890CL (Token Payment)
- Type 6: SST220 then STC547 (Student Medical Leave Relief)
- Type 7: SXM715 then STC547 (Teacher Exam Grade Incentive)

**Business Impact:** The correct report is generated for each adjustment type automatically. Users do not need to know which report program to run.

**Source:** Enforced by STC546CL (IF TYPE EQ '1'/'2'/'3'/'4'/'5'/'6'/'7' blocks).

---

### BR-005: Printer Override Applied Before Report Programs

**Rule:** For types 1, 2, 4, 5, 6, and 7, the controller applies a printer file override (OVRPRTF) with PAGESIZE(*N 180), CPI(12), and DUPLEX(*YES) before calling the report program. This ensures consistent landscape duplex output.

**Business Impact:** Reports are printed in a standard wide format. The user does not need to configure the printer manually.

**Source:** Enforced by the OVRPRTF statements in STC546CL.

---

### BR-006: Type 3 (Exam Fee) Submitted as Batch Job

**Rule:** When batch type is 3, SXM664CL is submitted via SBMJOB to the job queue retrieved from MENU16 (key 8228), rather than being called interactively. This is the only type that uses background batch submission.

**Business Impact:** Exam Fee listings are generated in the background without blocking the user's workstation. All other types are processed interactively.

**Source:** Enforced by the SBMJOB block in STC546CL for TYPE='3'.

---

## 5. Process Flow

1. The user selects the Teacher Adjustment Listing option from the menu.
2. STC546CL: SGM580 auth (SCH, level 1). If not authorised: exit.
3. STC546CL calls STC546 with (&INNBR, &KEY1, &BATCH, &TYPE).
4. STC546: open/read/close MENUCTL (school name). Call DATE10 and DAT507 (current date).
5. EXSR INIT (clear all display fields).
6. SCRN1 displayed. User enters Batch Number or presses Cmd 02 to search.
7. Cmd 02 (KB): CALL STC544 to search for batch -> batch number returned.
8. Validation: CHAIN STCPRH (batch header). If not found: ERR,1 shown; INIT called; SCRN1 redisplayed.
9. If found: look up school short name (TBLSTR), status description (TBLFLD STPSTS), creator name (SCHUSR by STPCID), approver name (SCHUSR by STPAID), convert dates (DAT507). Set DESC label based on STPTYP.
10. SCRN1 displayed with batch header details.
11. If user presses Cmd 07 (KG): XCMDKY='KG'. GOTO END. Return to CLP with &BATCH and &TYPE.
12. If user presses Cmd 01 (KA): XCMDKY='KA'. CLP GOTO END (no print).
13. CLP (after KG): MENU16 key 8228 -> &JOBQ.
14. CLP selects print path based on &TYPE:
    - Type 7: OVRPRTF SXM715RP; CALL SXM715(&BATCHC); OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - Type 6: OVRPRTF SST220RP; CALL SST220(&BATCHC); OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - Type 5: OVRPRTF STC547R2; CALL STC547(&BATCHC); CALL STC890CL(&BATCHC)
    - Type 4: OVRPRTF STC547R2; CALL STC547(&BATCHC); CALL STC876CL(&BATCHC)
    - Type 3: SBMJOB SXM664CL(&BATCHC) on &JOBQ
    - Type 2: OVRPRTF STC547R2; CALL STC547(&BATCHC)
    - Type 1: OVRPRTF STC755RP; CALL STC755(&BATCHC)
15. CLP ENDPGM.

---

## 6. Validation Rules

| ID | Validation | What Happens if It Fails |
|---|---|---|
| V-001 | School user authority minimum level 1 | Module exits silently |
| V-002 | Adjustment Batch Number must exist in STCPRH | Error "Adjustment Batch Not exist, please check !"; INIT called; SCRN1 redisplayed |

---

## 7. Data Entities

### 7.1 Adjustment Batch Header

The central entity for this module. Represents a payroll adjustment batch with its full
header information.

| Business Field | Description | Rule |
|---|---|---|
| Batch Number | Unique 8-digit identifier | Must exist in STCPRH |
| School Number | The school associated with the batch | Looked up in TBLSTR for short name |
| Payroll Year/Month | The payroll period (YYYYMM) | Displayed read-only |
| Status | Batch status code | Description looked up in TBLFLD (STPSTS table) |
| Total Amount | Total amount of all adjustments in the batch | Displayed read-only |
| Adjustment Type | Type code (1-7) | Determines which report program is called |
| Creator User ID | Internal user number of the creator | Name looked up in SCHUSR |
| Creation Date/Time | When the batch was created | Displayed after date conversion |
| Approver User ID | Internal user number of the approver | Name looked up in SCHUSR |
| Approval Date/Time | When the batch was approved | Displayed after date conversion |

### 7.2 Adjustment Type Labels

| Type | Label (8 chars) | Report Program(s) |
|---|---|---|
| 1 | ClsRelf | STC755 |
| 2 | Adjment | STC547 |
| 3 | ExamFee | SXM664CL (batch) |
| 4 | Inctive | STC547 + STC876CL |
| 5 | Token   | STC547 + STC890CL |
| 6 | StdRelf | SST220 + STC547 |
| 7 | GrdInct | SXM715 + STC547 |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check | Available (MMSRC) |
| DATE10 | Get current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| STC544 | Batch search/selection screen | Not staged |
| MENU16 | Retrieve job queue name (key 8228) | Available (CTLSRC) |
| STC755 | Class Relief Payout List (type 1) | Not staged |
| STC547 | Normal/Incentive/Token/StdRelf/GrdInct Adjustment Listing | Not staged |
| SXM664CL | Exam Fee Listing (type 3, batch job) | Not staged |
| STC876CL | Fixed Pay Incentive supplementary report (type 4) | Not staged |
| STC890CL | Token Payment supplementary report (type 5) | Not staged |
| SST220 | Student Medical Leave Relief report (type 6) | Not staged |
| SXM715 | Teacher Exam Grade Incentive report (type 7) | Not staged |

### Database Files Used

| File | Purpose |
|---|---|
| MENUCTL | Session context -- school name |
| TBLSTR | School/store table -- short name for school number |
| TBLFLD | Table field lookup -- batch status description (STPSTS table) |
| SCHUSR | School user -- name lookup for creator and approver user IDs |
| STCPRH | Adjustment batch header -- main validation and display source |

---

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | School user minimum level 1 (SGM580 group SCH) | Checked by controller |
| Print any batch type | Same school user authority | No per-type or per-batch authority check |

---

## 10. Error Messages

| Message | When Shown |
|---|---|
| Adjustment Batch Not exist, please check ! | CHAIN STCPRH not found for entered batch number |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| STC544 not staged | Batch search program not staged. Lookup functionality unknown. | US-003 |
| All report programs not staged | STC547, STC755, SXM664CL, STC876CL, STC890CL, SST220, SXM715 are not staged. Report layouts and selection logic unknown. | US-004 |
| No per-batch authority check | Any level-1 school user can print any batch regardless of which school it belongs to. | US-004 |
| Type 3 background job | SXM664CL is submitted as a batch job. No confirmation or status feedback is provided to the user (MSGJOBQ is commented out in source). | US-004 |
| Printer files for all types | 5 different printer files are overridden (SXM715RP, STC547R2, SST220RP, STC755RP). Actual page size and print characteristics are configured here, not in the report programs. | US-004 |

---

## 12. Considerations for Modernisation

1. The report program routing (7 different programs for 7 types) is managed by IF/ENDDO blocks in the CLP. A routing table or strategy pattern would be more maintainable and extensible.
2. Each new adjustment type requires a CLP code change. A configuration-driven approach would allow new types without program changes.
3. Only type 3 uses batch job submission; all others are interactive. Consider moving all large reports to background jobs with status tracking.
4. The screen (STC546) is primarily a confirmation screen -- it shows the batch header and waits for Cmd 07. Modern UI could skip the intermediate screen and generate the report directly from a batch list selection.
5. MSGJOBQ call for type 3 is commented out. Business should decide whether job submission feedback is required.
6. Date display conversions (YMD to DMY) are manually coded for two date fields. A single date formatting service should handle this.

---

*End of Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC546_Teacher_Adjustment_Listing\*
