# SGM560 -- School Fee Term Table
## Business Rules Wiki

> **Module:** SGM560 -- School Fee Term Table Maintenance  
> **Primary Program:** SGM560CL  
> **Version:** 1.0  
> **Source Library:** BIBASSRC/SCSRC  
> **Last Analysed:** December 2026  
> **Audience:** Business Analysts, Functional Consultants, Solution Architects, Support Engineers

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [User Stories](#2-user-stories)
3. [Business Rules](#3-business-rules)
4. [Process Flows](#4-process-flows)
5. [Validation Rules](#5-validation-rules)
6. [Data Entities](#6-data-entities)
7. [External Interfaces](#7-external-interfaces)
8. [Security and Authorization](#8-security-and-authorization)
9. [Error Messages](#9-error-messages)
10. [Outstanding Questions](#10-outstanding-questions)
11. [User Story Map](#11-user-story-map)

---

## 1. System Overview

### Purpose

The SGM560 module provides maintenance of the **School Fee Term Table** (SGMFTM). It allows authorised school administrators to create, view, update, and delete fee term codes that define how student fees are charged over a school term. Each fee term record specifies a numeric code, a description, the starting month of charge, the number of months to charge, and a charge indicator that classifies the fee type. The module also supports a batch report (SGM562) and a subfile code-search facility (SGM561).

### Programs Analysed

| Program | Type | Lines | Purpose |
|---------|------|-------|---------|
| SGM560CL | CLP | 31 | Controller -- authenticates user then calls SGM560 |
| SGM560 | RPG OPM | 366 | Main fee term table maintenance program (SCRN1 + SCRN2) |
| SGM560FM | DDS DSPF | 158 | Display file: SCRN1 (code entry) and SCRN2 (detail entry/edit) |
| SGM561 | RPG OPM | 155 | Fee term search subfile (called on Cmd 03 from SCRN1) |
| SGM561FM | DDS DSPF | 87 | Search subfile display file |
| SGM562 | RPG OPM | 98 | Fee term table batch report program |
| SGM562RP | DDS PRTF | 141 | Printer file for the fee term report |
| SGMFTM | DDS PF | 14 | School Fee Term Table (master file, key: SFTCHC) |
| SCHUSR | DDS PF | 12 | School User Master file (key: SCHNUM) |

### Architecture Diagram

```mermaid
flowchart TD
    A[User / Menu] --> B[SGM560CL]
    B --> C[SGM580 - Auth]
    B --> D[SGM560 - Main]
    D --> E[SGM560FM - SCRN1 SCRN2]
    D --> F[SGM561 - Search Subfile]
    D --> G[SBMPGM - Batch Submit]
    G --> H[SGM562 - Report]
    H --> I[SGM562RP - Printer File]
    D --> J[DATE10 - System Date]
    D --> K[DAT507 - Date Format]
    D --> L[TBLF03 - Indicator Popup]
    D --> M[TBLF04 - Indicator Validate]
    D --> N[(SGMFTM)]
    D --> O[(MENUCTL)]
    D --> P[(TBLFLD)]
    D --> Q[(SCHUSR)]
```

---

## 2. User Stories

### US-001: Authenticate Before Accessing Fee Term Table

**User Story:**  
As a **School Administrator**,  
I want to be authenticated before I can access the Fee Term Table,  
So that only authorised users can maintain fee term data.

**Source:** `SGM560CL`, lines 20-23

**Acceptance Criteria:**
1. The system retrieves the current IBM i user profile automatically.
2. SGM580 is called with the user profile and minimum access level 1.
3. If authentication fails (CANCOD is not "OK"), the program ends immediately without displaying any maintenance screen.
4. If authentication succeeds, the Fee Term Table maintenance screen (SGM560) is displayed.

**Related Business Rules:** [[#BR-001|BR-001]], [[#BR-002|BR-002]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Authorised user | User profile exists in SCHUSR with level >= 1 | CL program runs | SGM560 maintenance screen displays |
| Unauthorised user | User profile not found or level < minimum | CL program runs | Program ends silently, no maintenance screen |

**Priority:** High

---

### US-002: Navigate the Fee Term Code Entry Screen

**User Story:**  
As a **School Administrator**,  
I want to enter or browse fee term codes on the first screen (SCRN1),  
So that I can quickly navigate to the record I need to maintain.

**Source:** `SGM560`, lines 36-100; `SGM560FM`, lines 13-65

**Acceptance Criteria:**
1. SCRN1 displays the current system date and time in the header.
2. The user can type a fee term code number to look it up directly.
3. Roll Up / Roll Down keys page through existing fee term codes sequentially.
4. Cmd 03 opens the Search subfile (SGM561) for searching by description.
5. Cmd 09 enters Add mode, clearing the code field and proceeding to SCRN2.
6. Cmd 07 (Accept) with a valid code proceeds to SCRN2 for detail entry.
7. Cmd 01 returns to the calling menu without saving.
8. Cmd 05 submits the batch report (SGM562) via SBMPGM and returns to SCRN1.

**Related Business Rules:** [[#BR-003|BR-003]], [[#BR-004|BR-004]], [[#BR-005|BR-005]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Enter code 0 | CHRCDE = 0 | Cmd 07 pressed | ERR-01 displayed, field highlighted, stays on SCRN1 |
| Enter valid code | CHRCDE = 5, record exists | Cmd 07 pressed | SCRN2 opens with full detail for code 5 |
| Enter non-existent code | CHRCDE = 99, no record | Cmd 07 pressed | ERR-03 displayed, stays on SCRN1 |
| Search by description | Any CHRCDE | Cmd 03 pressed | SGM561 search subfile opens |

**Priority:** High

---

### US-003: Search for a Fee Term Code by Description

**User Story:**  
As a **School Administrator**,  
I want to search for a fee term code using a partial description,  
So that I can quickly locate the correct code without memorising numbers.

**Source:** `SGM561`, lines 39-88; `SGM561FM`, lines 1-87

**Acceptance Criteria:**
1. The search screen (SGM561FM) shows a subfile of up to 14 records per page.
2. Each subfile row shows: code, description, starting month, number of months, charge indicator, user ID, time, and last updated date.
3. The user can type a code number in the "Start at Term Code" field to position the list.
4. The user selects a record by typing "X" in the selection column.
5. On selection, the chosen code is returned to SGM560 SCRN1.
6. Cmd 01 on the search screen returns to SCRN1 without selection.
7. Roll Up pages through additional records if more than 14 exist.

**Related Business Rules:** [[#BR-006|BR-006]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Select record | Subfile loaded, user types X | Cmd 07 / Enter | Code returned to SCRN1, search closes |
| No records | SGMFTM is empty | SGM561 opens | Subfile is empty, no records displayed |
| Return without selection | SGM561 open | Cmd 01 pressed | Returns to SCRN1, CHRCDE unchanged |

**Priority:** Medium

---

### US-004: Add a New Fee Term Code

**User Story:**  
As a **School Administrator**,  
I want to add a new fee term code to the table,  
So that new types of fee charging schedules can be supported.

**Source:** `SGM560`, lines 64-69, 300-350; `SGM560FM`, lines 67-158

**Acceptance Criteria:**
1. Cmd 09 on SCRN1 enters Add mode (ADDFLG = 'A').
2. SCRN2 opens with all fields blank, code field protected (display only).
3. The user enters a description, starting month, number of months, and a charge indicator.
4. All mandatory validations are enforced before saving.
5. If the code already exists, ERR-07 is displayed (duplicate add not permitted).
6. On successful save, the new record is written with current date, time, and user ID in the Created fields.
7. After saving, SCRN1 is redisplayed with ADDFLG cleared.

**Related Business Rules:** [[#BR-007|BR-007]], [[#BR-008|BR-008]], [[#BR-009|BR-009]], [[#BR-010|BR-010]], [[#BR-011|BR-011]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Add new code | Code not in SGMFTM, all fields valid | Cmd 07 pressed | Record written to SGMFTM, SCRN1 redisplayed |
| Duplicate code | Code already exists in SGMFTM | Cmd 07 pressed | ERR-07 displayed, record not written |
| Blank description | Description field empty | Cmd 07 pressed | ERR-02 displayed, field highlighted |

**Priority:** High

---

### US-005: Maintain an Existing Fee Term Record

**User Story:**  
As a **School Administrator**,  
I want to update the details of an existing fee term code,  
So that fee schedules can be corrected or adjusted over time.

**Source:** `SGM560`, lines 117-350

**Acceptance Criteria:**
1. Navigate to the code on SCRN1 and press Cmd 07 to open SCRN2 in update mode.
2. SCRN2 displays all existing field values including who created the record and when.
3. The user can modify the description, starting month, number of months, and charge indicator.
4. All mandatory validations are enforced on save.
5. On successful save, the Updated By ID, Updated Date, and Updated Time are automatically stamped with current user and date/time.
6. The original Created By fields remain unchanged on update.

**Related Business Rules:** [[#BR-008|BR-008]], [[#BR-009|BR-009]], [[#BR-010|BR-010]], [[#BR-011|BR-011]], [[#BR-012|BR-012]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Update description | Code exists, new description entered | Cmd 07 | Record updated, UPDDTE/UPDTIM/SFTUID stamped |
| Invalid starting month | CHRSTR > 12 | Cmd 07 | ERR-05 displayed, field highlighted |
| Zero months to charge | CHRMTH = 0 | Cmd 07 | ERR-06 displayed, field highlighted |

**Priority:** High

---

### US-006: Delete a Fee Term Code

**User Story:**  
As a **School Administrator**,  
I want to delete a fee term code that is no longer needed,  
So that obsolete codes do not appear in searches and reports.

**Source:** `SGM560`, lines 190-196

**Acceptance Criteria:**
1. Navigate to an existing code on SCRN2.
2. Press Cmd 24 to delete the currently displayed record.
3. The record is physically deleted from SGMFTM.
4. After deletion the display returns to SCRN1 with the code and description fields cleared.

**Related Business Rules:** [[#BR-013|BR-013]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Delete existing | Valid code loaded on SCRN2 | Cmd 24 pressed | Record deleted from SGMFTM, SCRN1 shown with blank code |
| Delete non-existent | Chain fails (IN99) | Cmd 24 pressed | No delete occurs (record not found on CHAIN) |

**Priority:** Medium

---

### US-007: Print the Fee Term Table Report

**User Story:**  
As a **School Administrator**,  
I want to print a full listing of all fee term codes,  
So that I can review or file the current fee schedule.

**Source:** `SGM560`, lines 45-49; `SGM562`, lines 1-98; `SGM562RP`, lines 1-141

**Acceptance Criteria:**
1. Cmd 05 on SCRN1 submits SGM562 as a batch job via SBMPGM.
2. The report lists all records in SGMFTM in key (fee term code) order.
3. Each report line shows: code, description, starting month, number of months, charge indicator, created by, created time, created date, updated by, updated time, updated date.
4. The report header shows the program name, centre name, date, time, and page number.
5. A page break is triggered after every 30 detail lines.
6. The report ends with "*** END OF REPORT ***".

**Related Business Rules:** [[#BR-014|BR-014]]

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Print non-empty table | SGMFTM has records | Cmd 05 | Report submitted as batch job, SCRN1 redisplayed |
| Print empty table | SGMFTM has no records | Cmd 05 | Report submitted, header and footer only on output |

**Priority:** Medium

---

## 3. Business Rules

### BR-001: User Authentication is Mandatory

**Description:**  
Before the fee term maintenance program can be accessed, the IBM i user profile is retrieved and passed to SGM580 for authentication against the School User Master. The minimum required access level is 1. If authentication does not return "OK", the session is terminated immediately.

**Source:** `SGM560CL`, lines 20-23

**Validation Logic:**
- RTVUSRPRF retrieves the current IBM i user profile into ASUSR.
- SGM580 is called with module code 'SCH', user profile, minimum level 1, and program name 'STC505'.
- If CANCOD returned by SGM580 is not equal to 'OK', the CL program branches to END.

**Business Impact:**
- If passes: SGM560 is called and maintenance screens are displayed.
- If fails: The CL program ends without calling SGM560 -- no maintenance is possible.

**Related User Stories:** [[#US-001|US-001]]

---

### BR-002: Access Level Minimum of 1 Required

**Description:**  
The minimum access level parameter passed to SGM580 is 1. This means only users registered in the School User Master with an access level of at least 1 may proceed.

**Source:** `SGM560CL`, line 6 (MINLVL VALUE(1)), line 21

**Validation Logic:**
- MINLVL is declared with VALUE(1) -- the minimum school access level accepted.
- SGM580 returns USRLVL with the user's actual level and CANCOD to signal pass/fail.

**Business Impact:**
- If passes: User proceeds to fee term maintenance.
- If fails: Unable to determine exact error message -- SGM580 source is not available.

**Related User Stories:** [[#US-001|US-001]]

---

### BR-003: Fee Term Code Must Not Be Zero

**Description:**  
A fee term code value of zero is not a valid entry. The user must enter a non-zero numeric code before proceeding from SCRN1 to SCRN2.

**Source:** `SGM560`, lines 95-100

**Validation Logic:**
- After Cmd 07 (Accept) on SCRN1, CHRCDE is tested for equal to 0.
- If CHRCDE equals 0, error message ERR,1 is moved to the ERROR field, indicator 21 is set (highlights field), and control returns to SCRN1.

**Business Impact:**
- If passes: Proceeds to SCRN2 processing.
- If fails: "Fee Charge Code cannot be zero !" is displayed on SCRN1, field is highlighted.

**Related User Stories:** [[#US-002|US-002]]

---

### BR-004: Fee Term Code Must Exist for Update/View

**Description:**  
When a user enters a code on SCRN1 and presses Cmd 07 to view or edit, the code must already exist in the SGMFTM file. If it does not exist, an error is shown.

**Source:** `SGM560`, lines 102-113

**Validation Logic:**
- CHRCDE is used to CHAIN to SGMFTM.
- Indicator 10 is set if the record is NOT found (note: RPG OPM convention -- N10 means record was found).
- If the chain finds no record (indicator 10 set), ERR,3 is displayed and processing returns to SCRN1.

**Business Impact:**
- If passes (record found): Detail is loaded into SCRN2 fields, SCRN2 is displayed.
- If fails (record not found): "Fee Charge Code not exist, please check !" is displayed on SCRN1.

**Related User Stories:** [[#US-002|US-002]], [[#US-005|US-005]]

---

### BR-005: Roll Keys Navigate SGMFTM Sequentially

**Description:**  
Roll Up (indicator 88) and Roll Down (indicator 89) keys on SCRN1 scroll through SGMFTM records one at a time. Roll Up reads the next sequential record; Roll Down reads the previous record.

**Source:** `SGM560`, lines 71-91; `SGM560FM`, lines 9-10

**Validation Logic:**
- Indicator 88 (ROLLUP) triggers a sequential READ forward on SGMFTM (indicator 55 = end-of-file). On EOF, CHRCDE is repositioned using SETLL.
- Indicator 89 (ROLLDOWN) triggers a READP backward on SGMFTM. On BOF, CHRCDE is repositioned using SETGT.
- After either operation, the matching code and description are loaded and control returns to SCRN1.

**Business Impact:**
- If passes: Next or previous fee term code and description are displayed on SCRN1.
- If fails (EOF/BOF reached): The file pointer wraps to the first or last record.

**Related User Stories:** [[#US-002|US-002]]

---

### BR-006: Search Subfile Returns Selected Code to SCRN1

**Description:**  
When the user activates the search subfile (Cmd 03 on SCRN1), SGM561 is called. The user selects a row by typing 'X'. The selected fee term code is passed back to SGM560 and loaded into the CHRCDE field on SCRN1.

**Source:** `SGM560`, lines 53-59; `SGM561`, lines 70-78

**Validation Logic:**
- SGM561 is called with CHRCDE as the input/output parameter.
- Inside SGM561, the SCRN2 subfile is read; when SEL = 'X' is found, SFTCHC (the code) is moved to INCDEX and control returns.
- If CHRCDE is not zero on return to SGM560, control jumps to TAG01 to load detail.

**Business Impact:**
- If passes (code returned): CHRCDE is populated from the search result, SCRN2 detail is loaded.
- If passes (no selection / Cmd 01): CHRCDE remains 0, control returns to SCRN1 without loading detail.

**Related User Stories:** [[#US-003|US-003]]

---

### BR-007: Description is Mandatory

**Description:**  
The Term Code Description (CHRDSC) field on SCRN2 must not be blank when saving a record.

**Source:** `SGM560`, lines 219-223

**Validation Logic:**
- CHRDSC is tested for IFEQ *BLANK after all other validations.
- If blank, ERR,2 is moved to ERROR, indicator 22 is set (highlights CHRDSC field), and control returns to SCRN2.

**Business Impact:**
- If passes: Validation continues to next check.
- If fails: "Description cannot be blank !" is displayed on SCRN2.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-008: Starting Month Must Be Between 1 and 12

**Description:**  
The Charges Starting Month (CHRSTR) must be a positive number and must not exceed 12 (the maximum number of calendar months).

**Source:** `SGM560`, lines 225-235

**Validation Logic:**
- If CHRSTR is less than 0, ERR,4 is displayed (indicator 23 set).
- If CHRSTR is greater than 12, ERR,5 is displayed (indicator 23 set).
- Both conditions return control to SCRN2 with the CHRSTR field highlighted.

**Business Impact:**
- If passes: Validation continues.
- If fails: "Starting Month cannot be less than zero !" or "Starting Month cannot be greater than 12 !" is displayed on SCRN2.

> **Note:** The source code tests CHRSTR IFLT 0 (less than zero), which means a value of 0 (zero months start) would be allowed by this check alone. The description is taken verbatim from the error message table.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-009: Number of Months to Charge Must Be Specified

**Description:**  
The Number of Months Charge (CHRMTH) must not be zero. At least one month of charge must be specified.

**Source:** `SGM560`, lines 237-241

**Validation Logic:**
- CHRMTH is tested IFEQ 0.
- If zero, ERR,6 is displayed (indicator 24 set), and control returns to SCRN2 with CHRMTH highlighted.

**Business Impact:**
- If passes: Validation continues.
- If fails: "Number Of Months charge must specify !" is displayed on SCRN2.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-010: Charge Indicator Must Not Be Blank

**Description:**  
The Charge Indicator (CHRIND) is a mandatory single-character field. It classifies the type of charge associated with the fee term code. It cannot be left blank.

**Source:** `SGM560`, lines 243-247

**Validation Logic:**
- CHRIND is tested IFEQ *BLANK.
- If blank, ERR,9 is displayed (indicator 25 set, INDDSC cleared), and control returns to SCRN2 with CHRIND highlighted.

**Business Impact:**
- If passes: Indicator value is validated against TBLFLD (see BR-011).
- If fails: "Charge Indicator must not be blank !" is displayed on SCRN2.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-011: Charge Indicator Must Be a Valid Code from TBLFLD

**Description:**  
The Charge Indicator must be a recognised value defined in the TBLFLD (Table Fields) file under the table name 'SFTIND'. TBLF04 is called to validate the entered indicator value. If the indicator is not found in TBLFLD, the entry is rejected.

**Source:** `SGM560`, lines 266-296

**Validation Logic:**
- If CHRIND = '?' (prompt character), TBLF03 is called to open a pop-up selection list of valid indicators, and the user's selection is moved back to CHRIND.
- TBLF04 is called with table name 'SFTIND' and the entered CHRIND value.
- TBLF04 returns TBLYN = 'Y' if the indicator is valid.
- If TBLYN is not 'Y', ERR,8 is displayed (indicator 25 set), and control returns to SCRN2.
- Additionally, a direct CHAIN to TBLFLD using the composite key (TBLNAM + TBLVAL) is performed; if not found (indicator 99), ERR,8 is displayed.

**Business Impact:**
- If passes: INDDSC (indicator description) is populated from TBLFLD and displayed on SCRN2.
- If fails: "Charge Indicator not exist, please check !" is displayed on SCRN2.

> **Note:** The '?' prompt character in the CHRIND field on SCRN2 is a special shortcut -- entering '?' opens a pick list of valid charge indicators via TBLF03. The '?' literal is defined in `SGM560FM`, line 156.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-012: Audit Trail -- Created and Updated Timestamps

**Description:**  
Every record in SGMFTM is stamped with the user ID, date, and time of both creation and last update. These values are automatically set by the program -- the user cannot manually enter them. The Created fields are only written on first save (Add mode); the Updated fields are written on every save.

**Source:** `SGM560`, lines 319-350

**Validation Logic:**
- For Add (indicator 10 set -- record not found before write):
  - SFTCTI = current time (TTIME), SFTCDT = current date (converted YMD via DAT507), SFTCID = INNUMB (user number from INNBR parameter).
  - Record is written with WRITER.
- For Update (N10 -- record existed):
  - SFTUTI = current time, SFTUDT = current date (converted), SFTUID = INNUMB.
  - Record is updated with UPDATR.
- Created fields are NOT overwritten on update.

**Business Impact:**
- If passes: Accurate audit trail of who created and last modified each fee term record.
- Not applicable for failure -- this is an automatic system action, not a user-driven validation.

**Related User Stories:** [[#US-004|US-004]], [[#US-005|US-005]]

---

### BR-013: Cmd 24 Physically Deletes the Record

**Description:**  
Cmd 24 (function key CF24) on SCRN2 permanently removes the displayed fee term record from SGMFTM. There is no soft-delete or undo mechanism.

**Source:** `SGM560`, lines 190-196; `SGM560FM`, line 69

**Validation Logic:**
- KY indicator (CF24) is tested.
- CHRCDE is used to CHAIN to SGMFTM (indicator 99 = not found).
- If found (N99), DELET removes the record.
- After deletion, CHRCDE and CHRDSC are cleared and control returns to SCRN1.

**Business Impact:**
- If passes (record found and deleted): Record is physically removed from SGMFTM, SCRN1 is shown with blank fields.
- If passes (record not found): Delete is skipped (chain indicator 99 prevents DELET), control still returns to SCRN1.

> **Warning:** Deletion is irreversible -- there is no archive or recycle mechanism in the source code.

**Related User Stories:** [[#US-006|US-006]]

---

### BR-014: Report is Submitted as a Background Batch Job

**Description:**  
The fee term table report (SGM562) is never run interactively. It is always submitted to the job queue via the SBMPGM utility. This frees the user's workstation immediately.

**Source:** `SGM560`, lines 45-49

**Validation Logic:**
- KE indicator (CF05) triggers CALL to SBMPGM with parameter 'SGM562'.
- After calling SBMPGM, control immediately returns to SCRN1 (GOTO START).

**Business Impact:**
- If passes: Report is submitted as a batch job; user can continue maintenance while report runs.
- If fails: Unable to determine -- SBMPGM source is not available.

**Related User Stories:** [[#US-007|US-007]]

---

### BR-015: Duplicate Fee Term Codes Are Not Permitted on Add

**Description:**  
When adding a new fee term code (ADDFLG = 'A'), the entered code must not already exist in SGMFTM. The system checks for a duplicate before writing.

**Source:** `SGM560`, lines 310-317

**Validation Logic:**
- If ADDFLG = 'A', CHRCDE is CHAINed to SGMFTM.
- If the chain succeeds (N10 -- record found), ERR,7 is displayed (indicator 21 set), and control returns to SCRN2.
- If the chain fails (indicator 10 set -- not found), the new record is written.

**Business Impact:**
- If passes (code is unique): New record is written to SGMFTM.
- If fails (duplicate): "Fee Charge Code is already exist, <ADD> not allow !" is displayed on SCRN2.

**Related User Stories:** [[#US-004|US-004]]

---

## 4. Process Flows

### Process: Fee Term Table Maintenance -- Main Flow

**Trigger:** A school administrator launches the SGM560CL program from a menu.

**Preconditions:** The user has an active IBM i session and a profile registered in the School User Master (SCHUSR).

**Flow:**

```mermaid
flowchart TD
    A[Start SGM560CL] --> B[Retrieve IBM i User Profile]
    B --> C[Call SGM580 - Authenticate]
    C --> D{CANCOD = OK}
    D -- No --> Z[End - Not Authorised]
    D -- Yes --> E[Call SGM560 with User Number]
    E --> F[Load MENUCTL Header]
    F --> G[Get System Date via DATE10]
    G --> H[Display SCRN1]
    H --> I{User Action}
    I -- Cmd 01 --> Z2[End - Return to Menu]
    I -- Cmd 05 --> J[Submit SGM562 Report via SBMPGM]
    J --> H
    I -- Cmd 03 --> K[Call SGM561 Search Subfile]
    K --> H
    I -- Cmd 09 --> L[Set ADDFLG=A, Clear Code]
    L --> M[Display SCRN2 - Add Mode]
    I -- Cmd 07 valid code --> N[Chain to SGMFTM]
    N --> M2[Display SCRN2 - Edit Mode]
    M --> O{Validate and Save}
    M2 --> O
    O -- Validation fails --> M
    O -- Cmd 01 --> H
    O -- Cmd 24 --> P[Delete Record]
    P --> H
    O -- Cmd 07 valid --> Q[Write or Update SGMFTM]
    Q --> H
```

**Steps:**

1. User profile is retrieved from the IBM i job.
2. SGM580 authenticates the user against the School User Master.
3. If not authorised, the program ends.
4. SGM560 loads MENUCTL for the screen header centre name.
5. DATE10 is called to get the system date with century.
6. SCRN1 is displayed -- the user can enter a fee term code or use function keys.
7. Roll keys navigate SGMFTM sequentially.
8. Cmd 03 opens the SGM561 search subfile.
9. Cmd 09 sets Add mode and proceeds to SCRN2 with blank fields.
10. Cmd 07 (valid code) chains to SGMFTM, loads existing values, then displays SCRN2.
11. On SCRN2, the user edits fields and presses Cmd 07 to save.
12. Validations are run; if any fail, SCRN2 is redisplayed with the error message.
13. If all validations pass, the record is written or updated in SGMFTM.
14. Control returns to SCRN1 for the next operation.

**Postconditions:** SGMFTM contains the new or updated record; audit trail fields are stamped.

**Related Rules:** [[#BR-003|BR-003]], [[#BR-007|BR-007]] through [[#BR-012|BR-012]]

---

### Process: Fee Term Code Search (SGM561)

**Trigger:** Cmd 03 on SCRN1.

**Preconditions:** SGM560 is active; CHRCDE may be zero or a partial code value.

**Flow:**

```mermaid
flowchart TD
    A[Enter SGM561] --> B[Open MENUCTL, Get DATE10]
    B --> C[Position SGMFTM at KEYCDE]
    C --> D[Load 14 records into subfile]
    D --> E[Display SCRN1 header + SCRN2 subfile]
    E --> F{User Action}
    F -- Cmd 01 --> G[Return code = 0 to SGM560]
    F -- Change start code --> H[Reposition and reload subfile]
    H --> E
    F -- Roll Up --> I[Load next 14 records]
    I --> E
    F -- Select X --> J[Return selected code to SGM560]
```

**Steps:**

1. MENUCTL is opened, chained to record 1 for screen header, then closed.
2. DATE10 is called for the system date.
3. SGMFTM is positioned using SETLL at the entered start code.
4. Up to 14 records are loaded into the subfile.
5. The subfile is displayed.
6. The user types 'X' next to a record to select it.
7. The selected SFTCHC (code) is returned to SGM560 as INCDEX.

**Postconditions:** CHRCDE in SGM560 is set to the selected code (or remains 0 if no selection).

**Related Rules:** [[#BR-006|BR-006]]

---

## 5. Validation Rules

| ID | Field / Condition | Rule | Error Action | Source |
|----|-------------------|------|--------------|--------|
| V-001 | CHRCDE on SCRN1 | Must not be zero | Display ERR-01, set IN21, return to SCRN1 | SGM560:95 |
| V-002 | CHRCDE on SCRN1 | Must exist in SGMFTM (for view/edit) | Display ERR-03, set IN21, return to SCRN1 | SGM560:102 |
| V-003 | CHRDSC on SCRN2 | Must not be blank | Display ERR-02, set IN22, return to SCRN2 | SGM560:219 |
| V-004 | CHRSTR on SCRN2 | Must not be less than 0 | Display ERR-04, set IN23, return to SCRN2 | SGM560:225 |
| V-005 | CHRSTR on SCRN2 | Must not be greater than 12 | Display ERR-05, set IN23, return to SCRN2 | SGM560:231 |
| V-006 | CHRMTH on SCRN2 | Must not be zero | Display ERR-06, set IN24, return to SCRN2 | SGM560:237 |
| V-007 | CHRIND on SCRN2 | Must not be blank | Display ERR-09, set IN25, return to SCRN2 | SGM560:243 |
| V-008 | CHRIND on SCRN2 | Must be a valid code in TBLFLD ('SFTIND') | Display ERR-08, set IN25, return to SCRN2 | SGM560:278 |
| V-009 | CHRCDE in Add mode | Must not already exist in SGMFTM | Display ERR-07, set IN21, return to SCRN2 | SGM560:311 |
| V-010 | User authentication | CANCOD from SGM580 must = 'OK' | End program without displaying screens | SGM560CL:23 |

---

## 6. Data Entities

### Entity: School Fee Term (SGMFTM)

**Business Definition:**  
The School Fee Term table is the central master file of this module. It defines the fee charging schedules used by the school. Each record represents one fee term type, identified by a numeric code, with rules for how fees are charged over a school term.

**Attributes:**

| Attribute | System Name | Type | Length | Description |
|-----------|-------------|------|--------|-------------|
| Fee Term Code | SFTCHC | Numeric | 2,0 | Unique identifier (key field) |
| Fee Term Description | SFTDSC | Character | 40 | Description of the fee term |
| Starting Month | SFTSTN | Numeric | 2,0 | Calendar month in which charging begins |
| Number of Months Charge | SFTMNU | Numeric | 2,0 | How many months the fee is charged |
| Charge Indicator | SFTIND | Character | 1 | Code classifying the charge type (validated against TBLFLD) |
| Creation Date | SFTCDT | Numeric | 8,0 | Date record was first created (YYYYMMDD format in file) |
| Creation Time | SFTCTI | Numeric | 6,0 | Time record was first created (HHMMSS) |
| Created By User ID | SFTCID | Numeric | 5,0 | Numeric user ID of the creating user |
| Last Updated Date | SFTUDT | Numeric | 8,0 | Date of last update (YYYYMMDD format in file) |
| Last Updated Time | SFTUTI | Numeric | 6,0 | Time of last update (HHMMSS) |
| Last Updated By User ID | SFTUID | Numeric | 5,0 | Numeric user ID of the updating user |

**Source:** `SGMFTM.PF`, lines 1-14

**Key:** SFTCHC (unique, ascending)

**Used By Processes:**
- [[#Process: Fee Term Table Maintenance -- Main Flow|Main Maintenance Flow]]
- [[#Process: Fee Term Code Search (SGM561)|Search Subfile]]
- [[#US-007|Report (SGM562)]]

---

### Entity: School User Master (SCHUSR)

**Business Definition:**  
The School User Master stores registered school system users. It is used in this module to resolve a numeric user ID into a human-readable name for display on SCRN2 (Created By and Updated By name fields).

**Attributes:**

| Attribute | System Name | Type | Length | Description |
|-----------|-------------|------|--------|-------------|
| User Number | SCHNUM | Numeric | 5,0 | Unique user identifier (key field) |
| User Name | SCHNAM | Character | 30 | Full name of the user |
| User Password | SCHPAS | Character | 12 | User password (not displayed in SGM560) |
| Created Date | SCHCDT | Numeric | 8,0 | Date user record was created |
| Created Time | SCHCTI | Numeric | 6,0 | Time user record was created |
| Created By | SCHCID | Numeric | 5,0 | User ID who created this record |
| Updated Date | SCHUDT | Numeric | 8,0 | Date of last update |
| Updated Time | SCHUTI | Numeric | 6,0 | Time of last update |
| Updated By | SCHUID | Numeric | 5,0 | User ID who last updated this record |

**Source:** `SCHUSR.PF`, lines 1-12

**Key:** SCHNUM (unique, ascending)

**Used By SGM560:** To look up CRENAM and UPDNAM from SFTCID and SFTUID -- lines 158-162 and 198-202.

---

## 7. External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Key Parameters | Available |
|----------------|--------|---------|----------------|-----------|
| SGM580 | SGM560CL | School user authentication | 'SCH', ASUSR, MINLVL(1), INNBR, USRLVL, PRGNM, CANCOD, STRNUM, SPELVL | Missing |
| DATE10 | SGM560, SGM561, SGM562 | Retrieve system date with century | Returns SCDATE (8-digit date) | Missing |
| DAT507 | SGM560, SGM561, SGM562 | Convert date format between YMD and DMY | INDATE, INFORM, OTFORM, OTDATE | Missing |
| SGM561 | SGM560 | Fee term code search subfile | CHRCDE (in/out) | Available (BIBASSRC/SCSRC) |
| SBMPGM | SGM560 | Submit batch job | 'SGM562' (program name) | Missing |
| TBLF03 | SGM560 | Charge indicator pop-up selection list | TBLNAM, TBLVAL | Available (BIBASSRC/MMSRC) |
| TBLF04 | SGM560 | Charge indicator validation | TBLNAM, TBLVAL, TBLDSC, TBLYN | Available (BIBASSRC/MMSRC) |

### File Interfaces

| File | Library | Access | Purpose | Key Fields |
|------|---------|--------|---------|------------|
| SGMFTM | BIBASSRC (via BIBASSYS) | Read / Update / Write / Delete | School Fee Term master data | SFTCHC |
| MENUCTL | BIBASSRC (via BIBASCTL) | Read | Screen header -- centre name and control info | Key 1 |
| TBLFLD | BIBASSRC (via MMSRC) | Read | Charge indicator code validation and description lookup | TBLNAM + TBLVAL (composite) |
| SCHUSR | BIBASSRC (via SCSRC) | Read | Resolve user ID to user name for audit display | SCHNUM |
| SCHPAL | BIBASSRC (via SCSRC) | Indirect | School Program Access Level (used by SGM580, not directly by SGM560) | Unknown |

---

## 8. Security and Authorization

{{info:title=Security Model}}
The SGM560 module uses a two-layer security model. First, the IBM i user profile is validated against the School User Master (SCHUSR) via SGM580. Second, the minimum access level (MINLVL = 1) gates entry to the maintenance function.
{{/info}}

| Function | Required Role | Mechanism | Source |
|----------|---------------|-----------|--------|
| Access fee term maintenance | School User, Level >= 1 | SGM580 called from SGM560CL with MINLVL=1 | SGM560CL:21 |
| Add / Update / Delete records | Same as access -- no additional role check | No second-level authorisation in SGM560 source | SGM560 (all) |
| Submit batch report | Same as access | No separate authorisation for Cmd 05 | SGM560:45 |

> **Note:** SGM580 source code is not available in BIBASSRC. The exact authentication logic (how USRLVL is checked, whether CANCOD values other than 'OK' are used) cannot be verified from the available source.

**Related User Stories:** [[#US-001|US-001]]

---

## 9. Error Messages

The following error messages are defined in the program table (OTable) of `SGM560.RPG`, lines 357-366:

| Error Ref | Indicator Set | Message Text | Field Highlighted | Source Line |
|-----------|---------------|--------------|-------------------|-------------|
| ERR,1 | IN21 | Fee Charge Code cannot be zero ! | CHRCDE on SCRN1 | SGM560:97-98 |
| ERR,2 | IN22 | Description cannot be blank ! | CHRDSC on SCRN2 | SGM560:220-221 |
| ERR,3 | IN21 | Fee Charge Code not exist, please check ! | CHRCDE on SCRN1 | SGM560:110-111 |
| ERR,4 | IN23 | Starting Month cannot be less than zero ! | CHRSTR on SCRN2 | SGM560:226-227 |
| ERR,5 | IN23 | Starting Month cannot be greater than 12 ! | CHRSTR on SCRN2 | SGM560:232-233 |
| ERR,6 | IN24 | Number Of Months charge must specify ! | CHRMTH on SCRN2 | SGM560:238-239 |
| ERR,7 | IN21 | Fee Charge Code is already exist, <ADD> not allow ! | CHRCDE on SCRN2 | SGM560:313-314 |
| ERR,8 | IN25 | Charge Indicator not exist, please check ! | CHRIND on SCRN2 | SGM560:213-214, 282-284 |
| ERR,9 | IN25 | Charge Indicator must not be blank ! | CHRIND on SCRN2 | SGM560:245-246 |

> **Note:** ERR,8 can be triggered in two places: once when TBLF04 returns TBLYN not equal to 'Y', and once when a direct CHAIN to TBLFLD fails. Both result in the same error message and indicator.

---

## 10. Outstanding Questions

{{danger:title=Unable to Determine from Source Code}}
The following items could not be fully resolved from the available source:

- **SGM580 (Missing):** The school user authentication program is not in BIBASSRC. The exact list of CANCOD values, the meaning of USRLVL, the access level hierarchy, and what happens if the user is not registered in SCHUSR cannot be determined.
- **DATE10 (Missing):** The system date utility is not in BIBASSRC. The exact format and logic of the 8-digit century-inclusive date cannot be verified.
- **DAT507 (Missing):** The date format conversion utility is not in BIBASSRC. The exact algorithm converting between YMD and DMY formats is unknown.
- **SBMPGM (Missing):** The batch submission utility is not in BIBASSRC. The job queue used, priority, and error handling are unknown.
- **MENUCTL content:** The MENUCTL file is used only to read the centre name (CTLCTR) for the screen header. The specific centre name value is a runtime data value, not determinable from source.
- **TBLFLD charge indicator values:** The valid values for the 'SFTIND' table in TBLFLD are runtime data values. The specific list of valid charge indicators cannot be determined from source code alone.
- **Starting Month = 0:** The validation checks CHRSTR IFLT 0 (less than zero), which technically allows a starting month of 0. It is unclear whether 0 is an intentional valid value or an oversight in the validation logic.
{{/danger}}

---

## 11. User Story Map

| Role | Story ID | Story | Priority | Status |
|------|----------|-------|----------|--------|
| School Administrator | US-001 | Authenticate before accessing Fee Term Table | High | Verified |
| School Administrator | US-002 | Navigate the fee term code entry screen | High | Verified |
| School Administrator | US-003 | Search for a fee term code by description | Medium | Verified |
| School Administrator | US-004 | Add a new fee term code | High | Verified |
| School Administrator | US-005 | Maintain an existing fee term record | High | Verified |
| School Administrator | US-006 | Delete a fee term code | Medium | Verified |
| School Administrator | US-007 | Print the fee term table report | Medium | Verified |

**Legend:**
- Priority: High | Medium | Low
- Status: Verified = directly traceable to source code

---

*Document generated from BIBASSRC/SCSRC source members: SGM560CL, SGM560, SGM560FM, SGM561, SGM561FM, SGM562, SGM562RP, SGMFTM, SCHUSR*  
*All business rules are traceable to specific line numbers in the source code.*  
*Missing dependencies (SGM580, DATE10, DAT507, SBMPGM) are flagged in Section 10.*
