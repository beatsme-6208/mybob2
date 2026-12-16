# SGM534 -- Opening Hours Administration
## Business Rules Wiki

> **Module:** SGM534 -- Opening Hours Header and Detail Maintenance
> **Primary Program:** SGM534CL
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

The SGM534 module provides maintenance of Opening Hours records for Yamaha Music school centres. It allows authorised school administrators to create, view, update, and delete Opening Hour Header records (SGMOPH) and their associated Detail records (SGMOPD). Each header record defines a named opening hours schedule (by code and description). Each detail record defines a specific day, start time, end time, and opening hour type for that schedule. The module also provides a search subfile (SGM547) for header codes, a time-slot enquiry subfile (SGM548) for details, and a batch report (SGM536).

**A key safety rule:** Before an opening hour header code can be deleted, the program checks whether that code is referenced in the Operation Hours Master table (SGMOPN). If any reference is found, deletion is blocked (ERR,4 displayed).

### Programs Analysed

| Program | Type | Lines | Purpose |
|---------|------|-------|---------|
| SGM534CL | CLP | 31 | Controller -- authenticates user then calls SGM534 |
| SGM534 | RPG OPM | 244 | Opening Hours Header Maintenance (SCRN1 + SCRN2) |
| SGM534FM | DDS DSPF | 110 | Display file: SCRN1 (code entry) and SCRN2 (header detail) |
| SGM535CL | CLP | 10 | Detail controller -- passes opening code to SGM535 |
| SGM535 | RPG OPM | 404 | Opening Hours Detail Maintenance (SCRN1 + SCRN2) |
| SGM535FM | DDS DSPF | 134 | Display file for SGM535: SCRN1 (key entry) and SCRN2 (detail edit) |
| SGM536 | RPG OPM | 107 | Opening Hours Header and Details batch report |
| SGM536RP | DDS PRTF | 131 | Printer file for the report |
| SGM547 | RPG OPM | 165 | Opening Hours Header search subfile (X=select, I=enquiry) |
| SGM547FM | DDS DSPF | 82 | Display file for SGM547 |
| SGM548 | RPG OPM | 214 | Opening Hours Details enquiry/search subfile |
| SGM548FM | DDS DSPF | 99 | Display file for SGM548 |
| SGMOPH | DDS PF | 11 | Opening Hours Header master file (key: SOPCOD 3A) |
| SGMOPD | DDS PF | 10 | Opening Hours Detail file (key: SOPCOD + SOPDAY + SOPSTI) |
| SGMOPN | DDS PF | 15 | Operation Hours Master (reference-check file, key: STRNUM + STREDT) |
| SCHUSR | DDS PF | 12 | School User Master (accessed for user name lookup) |

### Architecture Diagram

```mermaid
flowchart TD
    A[User / Menu] --> B[SGM534CL]
    B --> C[SGM580 - Auth]
    B --> D[SGM534 - Header Maint]
    D --> E[SGM534FM - SCRN1 SCRN2]
    D --> F[SGM547 - Header Search]
    D --> G[SGM535 - Detail Maint]
    G --> H[SGM535FM - SCRN1 SCRN2]
    G --> I[SGM548 - Detail Search]
    D --> J[SBMPGM - Batch Submit]
    J --> K[SGM536 - Report]
    K --> L[SGM536RP - Printer File]
    D --> M[DATE10 - System Date]
    D --> N[DAT507 - Date Format]
    D --> O[DEV500 - Record Lock Handler]
    D --> P[TBLF03 - Day/Type Popup]
    D --> Q[TBLF04 - Day/Type Validate]
    D --> R[(SGMOPH)]
    D --> S[(SGMOPD)]
    D --> T[(SGMOPN)]
    D --> U[(SCHUSR)]
    D --> V[(MENUCTL)]
```

---

## 2. User Stories

### US-001: Authenticate Before Accessing Opening Hours Administration

**User Story:**
As a **School Administrator**,
I want to be authenticated before I can access the Opening Hours maintenance screens,
So that only authorised users can maintain opening hours data.

**Source:** `SGM534CL`, lines 20-23

**Acceptance Criteria:**
1. The system retrieves the current IBM i user profile automatically.
2. SGM580 is called with the user profile and minimum access level 1.
3. If authentication fails (CANCOD is not "OK"), the program ends immediately without displaying any maintenance screen.
4. If authentication succeeds, SGM534 is called and the header maintenance screen displays.

**Related Business Rules:** BR-001, BR-002

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Authorised user | User profile exists in SCHUSR with level >= 1 | CL program runs | SGM534 header screen displays |
| Unauthorised user | User profile not found or level < minimum | CL program runs | Program ends silently, no maintenance screen |

**Priority:** High

---

### US-002: Navigate the Opening Hour Code Entry Screen (Header SCRN1)

**User Story:**
As a **School Administrator**,
I want to enter or browse opening hour codes on the first screen (SCRN1),
So that I can quickly navigate to the header record I need to maintain.

**Source:** `SGM534`, lines 39-106; `SGM534FM`, lines 12-60

**Acceptance Criteria:**
1. SCRN1 displays the current system date and time in the header from the centre name in MENUCTL.
2. The user can type a 3-character opening hour code to look it up directly.
3. Roll Up / Roll Down keys page through existing SGMOPH records sequentially.
4. Cmd 03 opens the Search subfile (SGM547) for searching by description.
5. Cmd 04 navigates to the Detail maintenance screen (SGM535) for the entered code.
6. Cmd 07 (Accept) with a valid code navigates to SCRN2 for header detail entry.
7. Cmd 01 returns to the calling menu without saving.
8. Cmd 05 submits the batch report (SGM536) via SBMPGM and returns to SCRN1.

**Related Business Rules:** BR-003, BR-004, BR-005

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Enter blank code | WOPCOD is blank | Cmd 04 or Cmd 07 | ERR-01 displayed, field highlighted, stays on SCRN1 |
| Enter valid code | WOPCOD = AAA, record exists | Cmd 04 | SGM535 opens for detail maintenance of code AAA |
| Enter non-existent code | WOPCOD = ZZZ, no record | Cmd 04 | ERR-03 displayed, stays on SCRN1 |
| Search by description | Any WOPCOD | Cmd 03 | SGM547 search subfile opens |

**Priority:** High

---

### US-003: Search for an Opening Hour Code by Description

**User Story:**
As a **School Administrator**,
I want to search for an opening hour code using its description,
So that I can quickly locate the correct code without memorising 3-character codes.

**Source:** `SGM547`, lines 37-107; `SGM547FM`, lines 11-82

**Acceptance Criteria:**
1. The search screen (SGM547FM) shows a subfile of up to 14 records per page.
2. Each subfile row shows: code, description, last updated date, last updated by user ID.
3. The user can type a code in the "Start at" field to position the list.
4. The user selects a record by typing "X" in the selection column.
5. On X selection, the chosen code is returned to SGM534 SCRN1.
6. The user can type "I" to open a time-slot enquiry (SGM548) for that code.
7. Cmd 01 on the search screen returns to SCRN1 without selection.
8. Roll Up pages through additional records if more than 14 exist.

**Related Business Rules:** BR-006

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Select record (X) | Subfile loaded, user types X | Enter pressed | Code returned to SCRN1, search closes |
| Enquiry (I) | Subfile loaded, user types I | Enter pressed | SGM548 detail subfile opens for that code |
| No records | SGMOPH is empty | SGM547 opens | Subfile is empty, no records displayed |
| Return without selection | SGM547 open | Cmd 01 pressed | Returns to SCRN1, WOPCOD unchanged |

**Priority:** Medium

---

### US-004: Add or Update an Opening Hour Header Record

**User Story:**
As a **School Administrator**,
I want to add a new opening hour code or update an existing one,
So that opening schedules for school centres are accurately defined.

**Source:** `SGM534`, lines 119-218; `SGM534FM`, lines 62-110

**Acceptance Criteria:**
1. If the code is not found in SGMOPH (indicator 51 set = new record), SCRN2 opens in add mode with blank detail fields.
2. If the code exists, SCRN2 opens with existing values loaded including last updated by name, ID, date, and time.
3. The user enters or modifies the description (WOPDSC).
4. Description cannot be blank (ERR-02 shown if blank).
5. On successful save (Cmd 07), the Updated By user ID, date (converted YMD), and time are stamped automatically.
6. If the record is new (indicator 51), Created By, Created Date, and Created Time are also stamped.
7. After saving, control returns to SCRN1.

**Related Business Rules:** BR-007, BR-008, BR-009

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Add new code | Code not in SGMOPH, description entered | Cmd 07 | Record written to SGMOPH with created/updated audit stamps |
| Update existing | Code found, description modified | Cmd 07 | Record updated, updated audit stamps refreshed, created stamps unchanged |
| Blank description | Description field empty | Cmd 07 | ERR-02 displayed, field highlighted, stays on SCRN2 |

**Priority:** High

---

### US-005: Delete an Opening Hour Header and Its Details

**User Story:**
As a **School Administrator**,
I want to delete an opening hour code and all its detail records,
So that obsolete opening schedules are fully removed from the system.

**Source:** `SGM534`, lines 155-181

**Acceptance Criteria:**
1. Navigate to an existing code on SCRN2 and press Cmd 24.
2. The program first checks SGMOPN: if any record in SGMOPN references WOPCOD, deletion is blocked and ERR-04 is displayed.
3. If not referenced, the SGMOPH header record is physically deleted.
4. All associated SGMOPD detail records for that code are also physically deleted (cascade delete via READE loop).
5. After deletion, control returns to SCRN1 with the code and description fields cleared.

**Related Business Rules:** BR-010, BR-011

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Delete unreferenced code | WOPCOD not in SGMOPN | Cmd 24 | Header and all detail records deleted, SCRN1 shown |
| Delete referenced code | WOPCOD exists in SGMOPN | Cmd 24 | ERR-04 displayed, no deletion, stays on SCRN2 |

**Priority:** Medium

---

### US-006: Maintain Opening Hour Detail Records

**User Story:**
As a **School Administrator**,
I want to add or update individual time-slot detail records for an opening hour code,
So that each day's start time, end time, and type are accurately recorded.

**Source:** `SGM535`, lines 138-373; `SGM535FM`, lines 76-134

**Acceptance Criteria:**
1. Navigate to an existing header code on SGM534 SCRN1 and press Cmd 04 to open SGM535.
2. On SGM535 SCRN1, enter the Day Code (1-7), Start Time (0800-2100), and press Cmd 07.
3. Day Code must not be blank and must be a valid code from TBLFLD table SZDAYC.
4. Start Time must be between 0800 and 2100.
5. If the detail record (SGMOPD key: code+day+starttime) is locked, DEV500 is called to handle the lock.
6. SCRN2 opens showing End Time and Opening Hour Type fields.
7. End Time must be between 0800 and 2200 and must not be less than Start Time.
8. Opening Hour Type must not be blank and must be a valid code from TBLFLD table SOPTYP.
9. On Cmd 07, the detail record is updated (or created if new) in SGMOPD.
10. Cmd 24 on SCRN2 deletes the detail record.

**Related Business Rules:** BR-012, BR-013, BR-014, BR-015, BR-016

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Add new detail | Day + StartTime not in SGMOPD | Cmd 07 on SCRN1 | Blank SGMOPD record created, SCRN2 opens |
| Update detail | Day + StartTime exists in SGMOPD | Cmd 07 on SCRN2 | SGMOPD updated with new end time and type |
| Invalid day code | WOPDAY not in SZDAYC table | Cmd 07 | ERR-04 displayed, field highlighted |
| Start time out of range | WOPSTI < 0800 or > 2100 | Cmd 07 | ERR-06 displayed, field highlighted |
| End time less than start | WOPETI < WOPSTI | Cmd 07 | ERR-09 displayed, field highlighted |

**Priority:** High

---

### US-007: Enquire on Opening Hour Details via Subfile (SGM548)

**User Story:**
As a **School Administrator**,
I want to browse a subfile of all time-slot detail records for a specific opening hour code,
So that I can quickly view the full schedule without entering each record individually.

**Source:** `SGM548`, lines 67-214; `SGM548FM`, lines 11-99

**Acceptance Criteria:**
1. The enquiry can be opened from SGM547 by typing "I" next to a header code, or from SGM535 by pressing Cmd 03.
2. The subfile shows: opening hour code, description, day, start time, end time, and type per row.
3. When invoked from SGM535 (Cmd 03), the selection returns code, day, and start time to SGM535 for direct navigation.
4. When invoked as pure enquiry (I from SGM547), the selection column is protected (read-only mode, indicator 60 off).
5. Roll Up pages through records; Cmd 01 exits.

**Related Business Rules:** BR-006

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Enquiry from SGM547 (I) | OUTCD4 = I on entry | SGM548 opens | Selection column is protected (read-only) |
| Search from SGM535 (Cmd 03) | OUTCD4 not I | SGM548 opens | Selection column is input-capable, X returns record to SGM535 |

**Priority:** Medium

---

### US-008: Print the Opening Hours Report

**User Story:**
As a **School Administrator**,
I want to print a full listing of all opening hour codes and their detail records,
So that I can review or file the current opening hours schedule.

**Source:** `SGM534`, lines 81-85; `SGM535`, lines 99-103; `SGM536`, lines 1-107; `SGM536RP`, lines 1-131

**Acceptance Criteria:**
1. Cmd 05 on either SGM534 SCRN1 or SGM535 SCRN1 submits SGM536 as a batch job via SBMPGM.
2. The report lists all SGMOPH headers, and for each header all SGMOPD details in key order.
3. Each header line shows: opening hour code, description, last updated by user ID, last updated date.
4. Each detail line shows: day code, start time, end time, opening hour type, type description.
5. The report header shows programme name, centre name, date, time, page number.
6. The report ends with **** END OF REPORT ****.

**Related Business Rules:** BR-017

**Example Scenarios:**

| Scenario | Given | When | Then |
|----------|-------|------|------|
| Print non-empty table | SGMOPH has records | Cmd 05 | Report submitted as batch job, screen redisplayed |
| Print empty table | SGMOPH has no records | Cmd 05 | Report submitted, header and footer only on output |

**Priority:** Medium

---

## 3. Business Rules

### BR-001: User Authentication is Mandatory

**Description:**
Before the opening hours maintenance program can be accessed, the IBM i user profile is retrieved and passed to SGM580 for authentication against the School User Master. The minimum required access level is 1. If authentication does not return "OK", the session is terminated immediately.

**Source:** `SGM534CL`, lines 20-23

**Validation Logic:**
- RTVUSRPRF retrieves the current IBM i user profile into ASUSR.
- SGM580 is called with module code 'SCH', user profile, minimum level 1 (MINLVL), and program name 'SGM534'.
- If CANCOD returned by SGM580 is not equal to 'OK', the CL program branches to END.

**Business Impact:**
- If passes: SGM534 is called with the user's numeric ID (INNBR) and maintenance screens are displayed.
- If fails: The CL program ends without calling SGM534 -- no maintenance is possible.

**Related User Stories:** US-001

---

### BR-002: Access Level Minimum of 1 Required

**Description:**
The minimum access level parameter passed to SGM580 is 1. Only users registered in the School User Master with an access level of at least 1 may access the opening hours maintenance function.

**Source:** `SGM534CL`, line 6 (MINLVL VALUE(1)), line 21

**Validation Logic:**
- MINLVL is declared with VALUE(1).
- SGM580 returns USRLVL with the user's actual level and CANCOD to signal pass/fail.

**Business Impact:**
- If passes: User proceeds to opening hours maintenance.
- If fails: Unable to determine exact error message -- SGM580 source is not available.

**Related User Stories:** US-001

---

### BR-003: Opening Hour Code Must Not Be Blank on SCRN1

**Description:**
When the user presses Cmd 04 (Mtd Opening Hours) or Cmd 07 (Accept) on SCRN1 of SGM534, the WOPCOD field must not be blank.

**Source:** `SGM534`, lines 63-66 (Cmd 04 path) and lines 110-115 (default path)

**Validation Logic:**
- WOPCOD is tested IFEQ *BLANKS.
- If blank, ERR,1 is moved to ERROR, indicator 21 is set (highlights field), and control returns to SCRN1.

**Business Impact:**
- If passes: Proceeds to chain or detail screen.
- If fails: "Opening hour code must be entered." is displayed on SCRN1.

**Related User Stories:** US-002

---

### BR-004: Opening Hour Code Must Exist in SGMOPH for Detail Maintenance

**Description:**
When Cmd 04 is pressed on SGM534 SCRN1 to navigate to detail maintenance (SGM535), the entered code must already exist in SGMOPH. If it does not exist, ERR,3 is displayed.

**Source:** `SGM534`, lines 68-73

**Validation Logic:**
- WOPCOD is CHAINed to SGMOPH.
- Indicator 99 is set if the record is NOT found (RPG OPM convention -- N99 means found).
- If chain fails (indicator 99 set), ERR,3 is displayed and processing returns to SCRN1.

**Business Impact:**
- If passes (record found): SGM535 is called with WOPCOD.
- If fails: "Opening hour code is not valid." is displayed on SCRN1.

**Related User Stories:** US-002

---

### BR-005: Roll Keys Navigate SGMOPH Sequentially

**Description:**
Roll Up (indicator 88) and Roll Down (indicator 89) keys on SGM534 SCRN1 scroll through SGMOPH records one at a time, forward and backward.

**Source:** `SGM534`, lines 88-106

**Validation Logic:**
- Indicator 88 (ROLLUP): READ forward on SGMOPH. On EOF (indicator 55), SETLL repositions to first record, then READ again.
- Indicator 89 (ROLLDOWN): READP backward on SGMOPH. On BOF (indicator 55), *HIVAL SETGT repositions to last record, then READP again.
- After each operation, SOPCOD is moved to WOPCOD and control returns to SCRN1.

**Business Impact:**
- Pass: Next or previous opening hour code and description are displayed on SCRN1.
- Fail (EOF/BOF): File pointer wraps to the first or last record.

**Related User Stories:** US-002

---

### BR-006: Search Subfile Returns Selected Code to SCRN1

**Description:**
When Cmd 03 on SGM534 SCRN1 opens the SGM547 search subfile, the user selects a record by typing 'X'. The selected code is returned to WOPCOD on SCRN1 and processing jumps to SCR01 tag. The 'I' option in SGM547 opens SGM548 for detail enquiry without returning a code.

**Source:** `SGM534`, lines 49-57; `SGM547`, lines 72-96

**Validation Logic:**
- SGM547 is called with INCODE as the in/out parameter.
- Inside SGM547, when SEL = 'X', SOPCOD is moved to INCDE1 and control returns.
- If INCODE is not blank on return to SGM534, it is moved to WOPCOD and control jumps to SCR01.

**Business Impact:**
- Pass (code returned): WOPCOD is populated from the search result.
- Pass (no selection / Cmd 01): INCODE remains blank, control returns to START (SCRN1).

**Related User Stories:** US-003

---

### BR-007: Description is Mandatory on SCRN2

**Description:**
The Opening Hour Description (WOPDSC) field on SCRN2 of SGM534 must not be blank when saving a header record.

**Source:** `SGM534`, lines 183-188

**Validation Logic:**
- WOPDSC is tested IFEQ *BLANKS after Cmd 07 is pressed.
- If blank, ERR,2 is moved to ERROR, indicator 22 is set (highlights WOPDSC), and control returns to SCRN2.

**Business Impact:**
- If passes: Validation continues to save logic.
- If fails: "Description must be entered." is displayed on SCRN2.

**Related User Stories:** US-004

---

### BR-008: Audit Trail -- Updated Timestamps on Every Save

**Description:**
On every save (Cmd 07) of a header record, the Updated By user ID (SOHUID), Updated Date (SOHUDT converted YMD), and Updated Time (SOHUTI) are automatically stamped with the current user and date/time. These values cannot be manually entered.

**Source:** `SGM534`, lines 196-205

**Validation Logic:**
- DAT507 is called to convert the current date from DMY to YMD format before storing.
- SOHUDT = converted OTDATE, SOHUTI = TTIME (current time), SOHUID = INNUMB (numeric user ID from SGM580).
- UPDATR is used for existing records (N51N99 condition).

**Business Impact:**
- Accurate audit trail of who last modified each opening hours header record.
- This is an automatic system action, not a user-driven validation.

**Related User Stories:** US-004

---

### BR-009: Audit Trail -- Created Timestamps on New Record Only

**Description:**
On first save (Add mode, indicator 51 set), the Created By user ID (SOHCID), Created Date (SOHCDT converted YMD), and Created Time (SOHCTI) are stamped once. These values are never overwritten on subsequent updates.

**Source:** `SGM534`, lines 206-216

**Validation Logic:**
- If indicator 51 is on (new record), DAT507 converts the date, then SOHCDT = OTDATE, SOHCTI = TTIME, SOHCID = INNUMB.
- WRITER is used to create the new record.

**Business Impact:**
- The creation audit trail is permanent -- it records when and by whom the record was first created.

**Related User Stories:** US-004

---

### BR-010: Deletion Blocked if Code Referenced in SGMOPN

**Description:**
Before deleting an SGMOPH header record (Cmd 24 on SGM534 SCRN2), the program reads through SGMOPN to check if any record references the opening hour code (SOPCOD = WOPCOD). If a reference is found, deletion is blocked.

**Source:** `SGM534`, lines 155-168

**Validation Logic:**
- SETLL *LOVAL positions SGMOPN at the start.
- DOWEQ '0' on indicator 91 reads through SGMOPN records one at a time.
- If SOPCOD in any SGMOPN record equals WOPCOD, ERR,4 is displayed (indicator 22 set) and control goes to SCR02.
- Only if no references are found does the program proceed to delete.

**Business Impact:**
- If blocked: "Opening hour code exist in sch operation hour table." is displayed; no deletion occurs.
- If not referenced: Header and all detail records are deleted.

**Related User Stories:** US-005

---

### BR-011: Header Deletion Cascades to All Detail Records

**Description:**
When a header record is deleted (Cmd 24, no SGMOPN reference), all SGMOPD detail records with the same opening hour code (SOPCOD = WOPCOD) are also physically deleted in a cascade loop.

**Source:** `SGM534`, lines 170-179

**Validation Logic:**
- CHAIN to SGMOPH to get the header record (indicator 99).
- If found (N99): DELET on SGMOPH header.
- SETLL on SGMOPD using WOPCOD.
- READE loop: while records with WOPCOD key exist (indicator 95 = 0), DELETR SGMOPD.
- After loop exits, control returns to START (SCRN1).

**Business Impact:**
- Ensures referential consistency: no orphan detail records exist after a header deletion.
- Deletion is irreversible -- there is no archive or undo mechanism.

**Related User Stories:** US-005

---

### BR-012: Day Code is Mandatory and Must Be Valid in SZDAYC Table

**Description:**
In SGM535 SCRN1, the Day Code (WOPDAY) must not be blank and must be a valid single-character day code defined in the TBLFLD table under name 'SZDAYC'.

**Source:** `SGM535`, lines 154-188

**Validation Logic:**
- WOPDAY is tested IFEQ *BLANK: if blank, ERR,3 displayed (indicator 22 set).
- If WOPDAY = '?', TBLF03 is called to open a pop-up selection list (table SZDAYC). The user's selection is moved to WOPDAY.
- TBLF04 is called with table name 'SZDAYC' and WOPDAY value. If TBLYN is not 'Y', ERR,4 is displayed (indicator 22 set).
- If valid, TBLDSC (day description) is moved to WOPDAT for display.

**Business Impact:**
- If passes: Day description (WOPDAT) is displayed next to the code field.
- If fails: "Day code must be entered." or "Day code must between 1 to 7." is displayed on SGM535 SCRN1.

**Related User Stories:** US-006

---

### BR-013: Start Time Must Be Between 0800 and 2100

**Description:**
The Start Time (WOPSTI) on SGM535 SCRN1 must not be zero and must fall between 0800 and 2100 (inclusive range: >= 0800 and <= 2100).

**Source:** `SGM535`, lines 191-202

**Validation Logic:**
- WOPSTI IFEQ *ZEROS: ERR,5 displayed (indicator 23 set).
- WOPSTI IFLT 0800 OR IFGT 2100: ERR,6 displayed (indicator 23 set).
- Both conditions return control to SCRN1 with WOPSTI highlighted.

**Business Impact:**
- If passes: Proceeds to GETREC to load/create the SGMOPD record and open SCRN2.
- If fails: "Start time must be entered." or "Start time must be between 0800 and 2100." displayed.

**Related User Stories:** US-006

---

### BR-014: Record Lock Handling via DEV500

**Description:**
If the SGMOPD record (keyed by opening code + day + start time) is locked by another job (indicator 98 set on CHAIN), the program calls DEV500 to inform the user and offer a retry or cancel option.

**Source:** `SGM535`, lines 211-230

**Validation Logic:**
- CHAIN to KEYDTL in SGMOPD. If indicator 98 is set (record locked), DEV500 is called.
- DEV500 parameters: CMDKEY (1=cancel, other=retry), PGMNAM ('SGM535'), FILNAM ('SGMOPD'), CMD01 ('Y'), WRNMSG (ERR,12).
- If CMDKEY = '1' (user chose cancel), control goes to SCR01 (back to detail entry screen).
- Otherwise, control loops to RETRY tag for another chain attempt.

**Business Impact:**
- Prevents data corruption when two users attempt to maintain the same detail record concurrently.
- NOTE: DEV500 source is NOT available in BIBASSRC -- exact lock handling logic cannot be verified.

**Related User Stories:** US-006

---

### BR-015: End Time Must Be Valid and Not Less Than Start Time

**Description:**
The End Time (WOPETI) on SGM535 SCRN2 must not be zero, must fall between 0800 and 2200, and must be greater than or equal to the Start Time (WOPSTI).

**Source:** `SGM535`, lines 303-319

**Validation Logic:**
- WOPETI IFEQ *ZEROS: ERR,7 displayed (indicator 24 set).
- WOPETI IFLT 0800 OR IFGT 2200: ERR,8 displayed (indicator 24 set).
- WOPETI IFLT WOPSTI: ERR,9 displayed (indicator 24 set).
- All conditions return control to SCRN2 with WOPETI highlighted.

**Business Impact:**
- If passes: Proceeds to validate Opening Hour Type.
- If fails: "End time must be entered.", "End time must be between 0800 and 2200.", or "End time must be >= Start time." displayed.

**Related User Stories:** US-006

---

### BR-016: Opening Hour Type is Mandatory and Must Be Valid in SOPTYP Table

**Description:**
The Opening Hour Type (WOPTYP) on SGM535 SCRN2 must not be blank and must be a valid single-character type code defined in the TBLFLD table under name 'SOPTYP'.

**Source:** `SGM535`, lines 321-357

**Validation Logic:**
- WOPTYP IFEQ *BLANK: ERR,10 displayed (indicator 25 set).
- If WOPTYP = '?', TBLF03 is called to open a pop-up list (table SOPTYP). The selection is moved to WOPTYP.
- TBLF04 is called with table 'SOPTYP' and WOPTYP. If TBLYN is not 'Y', ERR,11 displayed (indicator 25 set).
- If valid, TBLDSC (type description) is moved to WOPTYT for display.

**Business Impact:**
- If passes: WOPTYT (type description) is displayed next to the type code field.
- If fails: "Open hour type must be entered." or "Opend hour type is not valid." displayed.

**Related User Stories:** US-006

---

### BR-017: Report is Submitted as a Background Batch Job

**Description:**
The opening hours report (SGM536) is never run interactively. It is always submitted to the job queue via the SBMPGM utility when Cmd 05 is pressed on either SGM534 SCRN1 or SGM535 SCRN1.

**Source:** `SGM534`, lines 82-85; `SGM535`, lines 99-103

**Validation Logic:**
- KE indicator (CF05) triggers CALL to SBMPGM with parameter 'SGM536'.
- After calling SBMPGM, control immediately returns to SCRN1 (GOTO START / GOTO SCR01).

**Business Impact:**
- Pass: Report is submitted as a batch job; user can continue maintenance while report runs.
- Fail: Unable to determine -- SBMPGM source is not available.

**Related User Stories:** US-008

---

## 4. Process Flows

### Process: Opening Hours Header Maintenance -- Main Flow

**Trigger:** A school administrator launches the SGM534CL program from a menu.

**Preconditions:** The user has an active IBM i session and a profile registered in the School User Master (SCHUSR).

**Process Steps:**

1. User profile is retrieved from the IBM i job.
2. SGM580 authenticates the user against the School User Master.
3. If not authorised, the program ends.
4. SGM534 loads MENUCTL for the screen header centre name.
5. DATE10 is called to get the system date with century.
6. SCRN1 is displayed -- the user can enter a 3-character opening hour code or use function keys.
7. Roll keys navigate SGMOPH sequentially.
8. Cmd 03 opens the SGM547 search subfile.
9. Cmd 04 (after code validation) calls SGM535 for detail maintenance.
10. Cmd 07 (valid code) chains to SGMOPH, loads existing values, then displays SCRN2.
11. On SCRN2, the user edits the description and presses Cmd 07 to save.
12. Description validation is run; if blank, SCRN2 is redisplayed with error.
13. If validation passes, the record is written or updated in SGMOPH with audit stamps.
14. Control returns to SCRN1 for the next operation.

**Postconditions:** SGMOPH contains the new or updated header record; audit trail fields are stamped.

**Related Rules:** BR-003, BR-007, BR-008, BR-009

---

### Process: Opening Hours Detail Maintenance (SGM535)

**Trigger:** Cmd 04 on SGM534 SCRN1 (after code validated) or standalone via SGM535CL.

**Preconditions:** The opening hour code exists in SGMOPH.

**Process Steps:**

1. SGM535 is called with WOPCOD as the input parameter.
2. MENUCTL is opened, chained, and closed for the screen header.
3. DATE10 is called for the current date.
4. If the code exists in SGMOPH, its description is loaded.
5. SCRN1 of SGM535 is displayed -- user enters Day Code and Start Time.
6. Day Code must not be blank and must be in SZDAYC table (via TBLF04).
7. Start Time must be between 0800 and 2100.
8. The SGMOPD record is located by key (code + day + start time).
9. If the record is locked, DEV500 handles the lock with retry/cancel options.
10. If the record does not exist, a blank record is written then chained.
11. SCRN2 of SGM535 opens with End Time and Opening Hour Type fields.
12. End Time and Type are validated; if any fail, SCRN2 is redisplayed.
13. On successful save (Cmd 07), the SGMOPD record is updated.
14. Control returns to SGM535 SCRN1 for the next detail entry.
15. Cmd 24 on SCRN2 deletes the current SGMOPD detail record.
16. Cmd 01 on SCRN2 returns to SCRN1; if the record is new (indicator 51), it is deleted first.

**Postconditions:** SGMOPD contains the new or updated detail record.

**Related Rules:** BR-012, BR-013, BR-014, BR-015, BR-016

---

## 5. Validation Rules

| ID | Field / Condition | Program | Rule | Error Action | Source |
|----|-------------------|---------|------|--------------|--------|
| V-001 | WOPCOD on SGM534 SCRN1 | SGM534 | Must not be blank | Display ERR-01, set IN21, return to SCRN1 | SGM534:63,110 |
| V-002 | WOPCOD on SGM534 SCRN1 | SGM534 | Must exist in SGMOPH (for Cmd 04) | Display ERR-03, set IN21, return to SCRN1 | SGM534:68 |
| V-003 | WOPDSC on SGM534 SCRN2 | SGM534 | Must not be blank | Display ERR-02, set IN22, return to SCRN2 | SGM534:184 |
| V-004 | SGMOPN reference check | SGM534 | WOPCOD must not exist in SGMOPN before delete | Display ERR-04, set IN22, block deletion | SGM534:159-166 |
| V-005 | WOPCOD on SGM535 SCRN1 | SGM535 | Must not be blank | Display ERR-01, set IN21, return to SCRN1 | SGM535:140 |
| V-006 | WOPCOD on SGM535 SCRN1 | SGM535 | Must exist in SGMOPH | Display ERR-02, set IN21, return to SCRN1 | SGM535:145 |
| V-007 | WOPDAY on SGM535 SCRN1 | SGM535 | Must not be blank | Display ERR-03, set IN22, return to SCRN1 | SGM535:156 |
| V-008 | WOPDAY on SGM535 SCRN1 | SGM535 | Must be valid in TBLFLD (SZDAYC) | Display ERR-04, set IN22, return to SCRN1 | SGM535:181 |
| V-009 | WOPSTI on SGM535 SCRN1 | SGM535 | Must not be zero | Display ERR-05, set IN23, return to SCRN1 | SGM535:192 |
| V-010 | WOPSTI on SGM535 SCRN1 | SGM535 | Must be between 0800 and 2100 | Display ERR-06, set IN23, return to SCRN1 | SGM535:197 |
| V-011 | WOPETI on SGM535 SCRN2 | SGM535 | Must not be zero | Display ERR-07, set IN24, return to SCRN2 | SGM535:304 |
| V-012 | WOPETI on SGM535 SCRN2 | SGM535 | Must be between 0800 and 2200 | Display ERR-08, set IN24, return to SCRN2 | SGM535:309 |
| V-013 | WOPETI on SGM535 SCRN2 | SGM535 | Must be >= WOPSTI | Display ERR-09, set IN24, return to SCRN2 | SGM535:315 |
| V-014 | WOPTYP on SGM535 SCRN2 | SGM535 | Must not be blank | Display ERR-10, set IN25, return to SCRN2 | SGM535:323 |
| V-015 | WOPTYP on SGM535 SCRN2 | SGM535 | Must be valid in TBLFLD (SOPTYP) | Display ERR-11, set IN25, return to SCRN2 | SGM535:349 |
| V-016 | User authentication | SGM534CL | CANCOD from SGM580 must = OK | End program without displaying screens | SGM534CL:23 |

---

## 6. Data Entities

### Entity: Opening Hours Header (SGMOPH)

**Business Definition:**
The Opening Hours Header file stores the master list of opening hour schedule codes. Each record defines a named schedule (by 3-character code and description). The detail records in SGMOPD provide the specific day/time slots for each header.

**Attributes:**

| Attribute | System Name | Type | Length | Description |
|-----------|-------------|------|--------|-------------|
| Opening Hour Code | SOPCOD | Character | 3 | Unique identifier (key field) |
| Description | SOPDSC | Character | 40 | Description of the opening hours schedule |
| Creation Date | SOHCDT | Numeric | 8,0 | Date record was first created (YYYYMMDD) |
| Creation Time | SOHCTI | Numeric | 6,0 | Time record was first created (HHMMSS) |
| Created By User ID | SOHCID | Numeric | 5,0 | Numeric user ID of the creating user |
| Last Updated Date | SOHUDT | Numeric | 8,0 | Date of last update (YYYYMMDD) |
| Last Updated Time | SOHUTI | Numeric | 6,0 | Time of last update (HHMMSS) |
| Last Updated By User ID | SOHUID | Numeric | 5,0 | Numeric user ID of the updating user |

**Source:** `SGMOPH.PF`, lines 1-11

**Key:** SOPCOD (unique, ascending)

---

### Entity: Opening Hours Detail (SGMOPD)

**Business Definition:**
The Opening Hours Detail file stores the individual time-slot records for each opening hour schedule. Each record defines one specific day's start time, end time, and opening hour type for a given schedule code.

**Attributes:**

| Attribute | System Name | Type | Length | Description |
|-----------|-------------|------|--------|-------------|
| Opening Hour Code | SOPCOD | Character | 3 | Foreign key to SGMOPH (part of composite key) |
| Day Code | SOPDAY | Character | 1 | Day of the week code (validated against TBLFLD SZDAYC) |
| Start Time | SOPSTI | Numeric | 4,0 | Opening start time in HHMM format (key field) |
| End Time | SOPETI | Numeric | 4,0 | Opening end time in HHMM format |
| Opening Hour Type | SOPTYP | Character | 1 | Type code (validated against TBLFLD SOPTYP) |

**Source:** `SGMOPD.PF`, lines 1-10

**Key:** SOPCOD + SOPDAY + SOPSTI (composite unique)

---

### Entity: Operation Hours Master (SGMOPN)

**Business Definition:**
The Operation Hours Master stores school-centre-level operational hours assignments. It is used in this module only as a reference-check file: before deleting an SGMOPH record, the program reads SGMOPN to ensure the opening hour code is not currently assigned to any school centre.

**Attributes:**

| Attribute | System Name | Type | Length | Description |
|-----------|-------------|------|--------|-------------|
| Store Number | STRNUM | Numeric | 3,0 | Key field: school store number |
| Effective Start Date | STREDT | Numeric | 8,0 | Key field: effective start date |
| Effective End Date | STRNDT | Numeric | 8,0 | Effective end date |
| Opening Hour Code | SOPCOD | Character | 3 | Opening hours code assigned to this period |
| Closing Hour Code | SCLCOD | Character | 3 | Closing hours code assigned to this period |
| Created/Updated audit fields | (6 fields) | Various | Various | Standard audit trail (SOPCDT, SOPCTI, SOPCID, SOPUDT, SOPUTI, SOPUID) |

**Source:** `SGMOPN.PF`, lines 1-15

**Key:** STRNUM + STREDT (composite unique)

**Used By SGM534:** Read-only sequential scan to check if SOPCOD references WOPCOD before allowing header deletion.

---

### Entity: School User Master (SCHUSR)

**Business Definition:**
Stores registered school system users. Used in SGM534 to resolve the numeric user ID (SOHUID) returned from the last update into a human-readable name (SCHNAM) for display on SCRN2.

**Source:** `SCHUSR.PF` (key: SCHNUM, 5,0 numeric)

**Used By SGM534:** CHAIN on SOHUID to get SCHNAM for display as WOHUIT -- lines 136-137.

---

## 7. External Interfaces

### Program Calls

| Called Program | Caller | Purpose | Key Parameters | Available |
|----------------|--------|---------|----------------|-----------|
| SGM580 | SGM534CL | School user authentication | SCH, ASUSR, MINLVL(1), INNBR, USRLVL, PRGNM, CANCOD, STRNUM, SPELVL | Missing |
| DATE10 | SGM534, SGM535, SGM536, SGM547, SGM548 | Retrieve system date with century | Returns SCDATE (8-digit date) | Missing |
| DAT507 | SGM534, SGM535, SGM536, SGM547 | Convert date format between YMD and DMY | INDATE, INFORM, OTFORM, OTDATE | Missing |
| SGM535 | SGM534 | Detail maintenance for opening hour code | WOPCOD (input) | Available (BIBASSRC/SCSRC) |
| SGM547 | SGM534, SGM535 | Opening hours header search subfile | INCODE (in/out) | Available (BIBASSRC/SCSRC) |
| SGM548 | SGM535, SGM547 | Opening hours detail search/enquiry subfile | OUTCD1, OUTCD2, OUTNM3, OUTCD4 | Available (BIBASSRC/SCSRC) |
| SBMPGM | SGM534, SGM535 | Submit batch report job | SGM536 (program name) | Missing |
| TBLF03 | SGM535 | Day code / type pop-up selection list | TBLNAM, TBLVAL | Available (BIBASSRC/MMSRC) |
| TBLF04 | SGM535, SGM536, SGM547, SGM548 | Day code / type validation and description lookup | TBLNAM, TBLVAL, TBLDSC, TBLYN | Available (BIBASSRC/MMSRC) |
| DEV500 | SGM535 | Record lock handler | CMDKEY, PGMNAM, FILNAM, CMD01, WRNMSG | Missing |

### File Interfaces

| File | Library | Access | Purpose | Key Fields |
|------|---------|--------|---------|------------|
| SGMOPH | BIBASSRC (via BIBASSYS) | Read / Update / Write / Delete | Opening Hours Header master data | SOPCOD |
| SGMOPD | BIBASSRC (via BIBASSYS) | Read / Update / Write / Delete | Opening Hours Detail records | SOPCOD + SOPDAY + SOPSTI |
| SGMOPN | BIBASSRC (via BIBASSYS) | Read (sequential scan) | Reference check before header delete | STRNUM + STREDT |
| SCHUSR | BIBASSRC (via SCSRC) | Read | Resolve user ID to user name for audit display | SCHNUM |
| MENUCTL | BIBASSRC (via BIBASCTL) | Read | Screen header -- centre name and control info | Key 1 |
| TBLFLD | BIBASSRC (via MMSRC) | Read | Day code and type code validation | TBLNAM + TBLVAL (composite) |

---

## 8. Security and Authorization

The SGM534 module uses a two-layer security model. First, the IBM i user profile is validated against the School User Master (SCHUSR) via SGM580. Second, the minimum access level (MINLVL = 1) gates entry to the maintenance function.

| Function | Required Role | Mechanism | Source |
|----------|---------------|-----------|--------|
| Access opening hours maintenance | School User, Level >= 1 | SGM580 called from SGM534CL with MINLVL=1 | SGM534CL:21 |
| Add / Update / Delete header records | Same as access -- no additional role check | No second-level authorisation in SGM534 source | SGM534 (all) |
| Add / Update / Delete detail records | Same as access -- no additional role check | No second-level authorisation in SGM535 source | SGM535 (all) |
| Submit batch report | Same as access | No separate authorisation for Cmd 05 | SGM534:82, SGM535:100 |

> **Note:** SGM580 source code is not available in BIBASSRC. The exact authentication logic cannot be verified from the available source.

**Related User Stories:** US-001

---

## 9. Error Messages

### SGM534 Error Messages (OTable, lines 240-243)

| Error Ref | Indicator Set | Message Text | Field Highlighted | Source Line |
|-----------|---------------|--------------|-------------------|-------------|
| ERR,1 | IN21 | Opening hour code must be entered. | WOPCOD on SCRN1 | SGM534:64,112 |
| ERR,2 | IN22 | Description must be entered. | WOPDSC on SCRN2 | SGM534:185 |
| ERR,3 | IN21 | Opening hour code is not valid. | WOPCOD on SCRN1 | SGM534:70 |
| ERR,4 | IN22 | Opening hour code exist in sch operation hour table. | WOPDSC on SCRN2 | SGM534:163 |

### SGM535 Error Messages (OTable, lines 392-404)

| Error Ref | Indicator Set | Message Text | Field Highlighted | Source Line |
|-----------|---------------|--------------|-------------------|-------------|
| ERR,1 | IN21 | Opening hour code must be entered. | WOPCOD on SCRN1 | SGM535:141 |
| ERR,2 | IN21 | Openign hour code is not valid. | WOPCOD on SCRN1 | SGM535:148 |
| ERR,3 | IN22 | Day code must be entered. | WOPDAY on SCRN1 | SGM535:157 |
| ERR,4 | IN22 | Day code must between 1 to 7. | WOPDAY on SCRN1 | SGM535:182 |
| ERR,5 | IN23 | Start time must be entered. | WOPSTI on SCRN1 | SGM535:193 |
| ERR,6 | IN23 | Start time must be between 0800 and 2100. | WOPSTI on SCRN1 | SGM535:199 |
| ERR,7 | IN24 | End time must be entered. | WOPETI on SCRN2 | SGM535:305 |
| ERR,8 | IN24 | End time must be between 0800 and 2200. | WOPETI on SCRN2 | SGM535:311 |
| ERR,9 | IN24 | End time must be >= Start time. | WOPETI on SCRN2 | SGM535:316 |
| ERR,10 | IN25 | Open hour type must be entered. | WOPTYP on SCRN2 | SGM535:324 |
| ERR,11 | IN25 | Opend hour type is not valid. | WOPTYP on SCRN2 | SGM535:350 |
| ERR,12 | (WRNMSG) | Determine who is using subject no. before pressing Cmd 05 | Passed to DEV500 | SGM535:218 |

> **Note:** ERR,2 in SGM535 contains a spelling error ("Openign") -- this is verbatim from the source code.

---

## 10. Outstanding Questions

UNABLE TO DETERMINE FROM SOURCE CODE -- The following items could not be fully resolved from the available source:

1. **SGM580 (Missing):** The school user authentication program is not in BIBASSRC. The exact list of CANCOD values, the meaning of USRLVL, the access level hierarchy, and what happens if the user is not registered in SCHUSR cannot be determined.
2. **DATE10 (Missing):** The system date utility is not in BIBASSRC. The exact format and logic of the 8-digit century-inclusive date cannot be verified.
3. **DAT507 (Missing):** The date format conversion utility is not in BIBASSRC. The exact algorithm converting between YMD and DMY formats is unknown.
4. **SBMPGM (Missing):** The batch submission utility is not in BIBASSRC. The job queue used, priority, and error handling are unknown.
5. **DEV500 (Missing):** The record lock handler called by SGM535 is COMPLETELY MISSING -- not in BIBASSRC or MMSRC. The exact retry/cancel behaviour and UI presented to the user cannot be determined.
6. **MENUCTL content:** The MENUCTL file is used only to read the centre name (CTLCTR) for the screen header. The specific centre name value is a runtime data value, not determinable from source.
7. **TBLFLD SZDAYC values:** The valid values for the day code table 'SZDAYC' in TBLFLD are runtime data. The specific day codes (whether 1-7 map to Mon-Sun or Sun-Sat, etc.) cannot be determined from source code alone.
8. **TBLFLD SOPTYP values:** The valid opening hour type codes in TBLFLD table 'SOPTYP' are runtime data. The specific type codes and their descriptions cannot be determined from source code alone.
9. **SGM534 SCRN2 record lock:** When SGM534 chains to SGMOPH to load SCRN2, the record is locked (UPDATE-capable file). If the user presses Cmd 01 to cancel, UNLCK SGMOPH is executed (line 151) only if N51N99 (record was found and not new). This implicit lock management is not surfaced to the user.

---

## 11. User Story Map

| Role | Story ID | Story | Priority | Status |
|------|----------|-------|----------|--------|
| School Administrator | US-001 | Authenticate before accessing Opening Hours Administration | High | Verified |
| School Administrator | US-002 | Navigate the opening hour code entry screen | High | Verified |
| School Administrator | US-003 | Search for an opening hour code by description | Medium | Verified |
| School Administrator | US-004 | Add or update an opening hour header record | High | Verified |
| School Administrator | US-005 | Delete an opening hour header and its details | Medium | Verified |
| School Administrator | US-006 | Maintain opening hour detail records | High | Verified |
| School Administrator | US-007 | Enquire on opening hour details via subfile | Medium | Verified |
| School Administrator | US-008 | Print the opening hours report | Medium | Verified |

**Legend:**
- Priority: High | Medium | Low
- Status: Verified = directly traceable to source code

---

*Document generated from BIBASSRC/SCSRC source members: SGM534CL, SGM534, SGM534FM, SGM535CL, SGM535, SGM535FM, SGM536, SGM536RP, SGM547, SGM547FM, SGM548, SGM548FM, SGMOPH, SGMOPD, SGMOPN, SCHUSR*
*All business rules are traceable to specific line numbers in the source code.*
*Missing dependencies (SGM580, DATE10, DAT507, SBMPGM, DEV500) are flagged in Section 10.*
