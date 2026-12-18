# Leave Application Enquiry By LeaveType
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Leave
Application Enquiry By Leave Type module (STC867) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence.
This module is a read-only enquiry: it never creates, changes, or deletes any record.

No controller (CL) program was supplied for STC867 in the staged source; the RPG program
and its display file are the only staged artefacts.

**DDS screen references:** SCRN1 (search + application list subfile, with SCRN3
footer), SCRN2 (subfile rows) -- confirmed from local read of STC867FM.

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
9. [Security and Authorization]
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Leave Application Enquiry By Leave Type module lets authorised staff list teacher
leave applications for a given leave type, optionally restricted by application status
and by an application start date range (Date From to Date To). Each list row shows the
application number, the teacher number and name, the leave type, the hours, the day/hour
flag, the application start and end dates, the start time, and the application status.
Marking a row with I opens the leave application detail screen (a separate program,
STC731).

The list is driven by the leave application file (STCAPLL3), positioned on the leave
type; the status and date-range filters are applied while reading. The leave type is
mandatory and must be a valid leave type; the date range is mandatory and must be
well-formed with To not earlier than From.

| Property | Value |
|---|---|
| Module Name | Leave Application Enquiry By LeaveType |
| Primary Program | STC867 |
| Controller | Not staged (no CL program supplied) |
| Screen File | STC867FM |
| DDS Record Formats | SCRN1 (search + list), SCRN2 (subfile rows), SCRN3 (footer) |
| Primary Database File | STCAPLL3 -- Leave Application (keyed view 3) |
| Related Files | STCLVT (leave type), STCMST (teacher master), MENUPRF (user preference), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher Leave Administration |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu option number
Unable to determine from source code). No controller program was staged, so the entry
path and any access gate are Unable to determine from source code; the RPG program itself
performs no user authentication.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Leave Application Enquiry By LeaveType option |
| 4 | The enquiry screen (SCRN1) opens with the default leave type 'MC', a blank status, and system-date-derived From/To defaults |

---

## 3. User Stories

### US-001: Access the Leave Application Enquiry

**As a** Music School Administration staff user,
**I want to** open the Leave Application Enquiry By Leave Type module,
**so that** I can look up leave applications raised by teachers.

**Business Rules Covered:** BR-001

#### User Interface

The enquiry screen opens (green-screen title: 'Leave Application Enquiry By Leave-
Type', DDS record format: SCRN1). Header shows the system name, date and time.

---

### US-002: Search Leave Applications by Leave Type

**As a** Music School Administration staff user,
**I want to** enter a leave type and see all applications of that type listed,
**so that** I can review the applications for the leave type I am working on.

**Business Rules Covered:** BR-002, BR-004, BR-007, BR-008, BR-015

#### Acceptance Criteria

- The leave type field is pre-filled with the default leave type at open; the matching
  leave description is shown next to it.
- An empty leave type is rejected with the message "Leave type must be entered."
- A leave type that does not exist is rejected with "Leave type is not valid."
- Each list row shows application number, teacher number, teacher name, leave type,
  hours, day/hour flag, start date, end date, start time, and status.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (green-screen title: 'Leave
Application Enquiry By Leave- Type', DDS record format: SCRN1). 'Leave Type...' on row 3;
list from row 9 with 13 visible rows.

---

### US-003: Filter by Application Status and Start Date Range

**As a** Music School Administration staff user,
**I want to** restrict the list to a specific application status and to an application
start date range,
**so that** I only see the applications I need.

**Business Rules Covered:** BR-006, BR-014, BR-015

#### Acceptance Criteria

- The Leave Status field is optional; when left blank the list shows all statuses.
- The Date From and Date To fields are mandatory; blank values are rejected.
- Dates must be in DD/MM/YYYY format; invalid dates are rejected.
- Date To must not be earlier than Date From.
- When a status is entered, only applications with that status are shown.
- Applications whose start date falls outside the From..To range are not shown.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'Leave
Status.:' on row 4; 'Application Start Date :' From on row 6 column 27, To on row 6
column 41.

---

### US-004: Use the '?' Prompts to Fill Leave Type or Status

**As a** Music School Administration staff user,
**I want to** use the '?' prompt next to the Leave Type and Leave Status fields,
**so that** a value is looked up from the system reference tables and filled in for me.

**Business Rules Covered:** BR-005

#### Acceptance Criteria

- When '?' is entered in the Leave Type field, a value is retrieved from the reference
  table and filled into the field; the field is then re-validated against the leave
  type master.
- When '?' is entered in the Leave Status field, a value is retrieved from the
  reference table and filled into the field.
- The exact reference table consulted for the '?' lookup is Unable to determine from
  source code (the table-name assignment is present only in disabled code).

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). '?'
prompts shown in blue at row 3 column 20 (leave type) and row 4 column 20 (status).

---

### US-005: Page Through the Application List

**As a** Music School Administration staff user,
**I want to** page forward through the application list,
**so that** I can review all matching applications even when there are more than 13.

**Business Rules Covered:** BR-010

#### Acceptance Criteria

- The list shows 13 rows at a time.
- The Roll-Up key loads the next page of matching records.
- When no records match, no list rows are shown and no row can be selected.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'Roll
Keys to Page' shown at row 24.

---

### US-006: View Application Detail

**As a** Music School Administration staff user,
**I want to** mark an application row with I and have the full application detail
opened,
**so that** I can inspect the complete application.

**Business Rules Covered:** BR-011, BR-012

#### Acceptance Criteria

- I mark a list row with I and press Enter; the application detail program (STC731)
  opens for that application, receiving the school user number and the application
  number.
- After returning from the detail, the row's I mark is cleared.
- Any other character entered in the selection column is silently cleared.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'I = View
Detail' shown in red at row 24; detail is displayed by the separate program STC731.

---

## 4. Business Rules

### BR-001: No Controller Supplied; No Authentication in the Program

**Rule:** No CL controller was staged for this module, and the RPG program performs no
School User authentication itself. The menu option path and any access gate are Unable
to determine from source code.

**Business Impact:**
- Access control for this module (if any) is enforced, if at all, at the menu level,
  which is not visible in the staged source.

---

### BR-002: Default Search Values at Open

**Rule:** At start-up the leave type defaults to 'MC', the status defaults to blank with
the caption "(Blank for all)", and the From/To dates are derived from the system date:
the From default is the first day of the next month (day 01, month + 1); the To default
is computed by a sequence of date utilities (DAT512/DATE06) from the same month value --
the exact To value is Unable to determine from source code because one utility (DAT512)
is only a placeholder in the staged source.

**Business Impact:**
- Users land on a sensible next-month window for the default leave type; the From
  default is determinable, the To default is not precisely traceable.

---

### BR-003: School User Number Resolved From the User Preference Register

**Rule:** At start-up the program chains the menu/user preference register (MENUPRF) on
the system user ID to obtain the school user number. If no preference record exists, the
school user number is zero. This number is passed to the detail program for each 'I'
selection.

**Business Impact:**
- The detail screen context (which school user is viewing) depends on the preference
  record; an unmapped user gets zero.

---

### BR-004: Leave Type Is Mandatory and Must Exist

**Rule:** The leave type field must not be blank and must exist in the leave type
master; otherwise the enquiry is not executed and the appropriate error is shown. The
matching leave description is displayed next to the field.

**Business Impact:**
- The list is always scoped to one real leave type; typos are caught before any file
  access.

---

### BR-005: '?' Prompt Fills Values From Reference Tables

**Rule:** Entering '?' in the leave type field (or in the status field) invokes a shared
reference-table lookup (TBLF03) and fills the field with the value returned. The
table-name assignment that would identify the table is present only in disabled
(commented-out) code, so the exact table consulted is Unable to determine from source
code.

**Business Impact:**
- The '?' prompts are a convenience lookup; their exact source table cannot be
confirmed from the staged source.

---

### BR-006: Date Range Is Mandatory, Well-Formed, and Ordered

**Rule:** Both Date From and Date To must be entered; each must be a valid date in
DD/MM/YYYY order (checked by the shared date validation utility SGM525); and Date To
must be greater than or equal to Date From.

**Business Impact:**
- The list always covers a valid, ordered start-date window.

---

### BR-007: List Positioned by Leave Type

**Rule:** The application file is positioned (SETLL) on the leave type and the To date
before reading, so the read starts within the requested leave type.

**Business Impact:**
- Only records of the requested leave type are considered; positioning uses the
  To-date value as the second key element (key structure of STCAPLL3 is not staged --
  Unable to determine from source code exactly).

---

### BR-008: Teacher Name Assembled From the Teacher Master

**Rule:** Each row's teacher name is assembled from the first, last, and other name
parts of the teacher master record by the shared name-assembly utility (SST508). If the
teacher master record cannot be found, the name is left blank.

**Business Impact:**
- Full teacher names appear on every row consistent with the rest of the system; a
  missing teacher master yields a blank name.

---

### BR-009: Dates Stored as Numeric YYYYMMDD, Displayed DD/MM/YYYY

**Rule:** Application start/end dates are stored as 8-digit numeric values in
year-month-day order and converted to day-month-year display by the shared date
conversion utility (DAT507) at list-load time. Search dates are entered in DD/MM/YYYY
and converted the other way before use.

**Business Impact:**
- Migration or extract must reformat these numeric dates; display depends on the shared
  date utilities.

---

### BR-010: Subfile Pages of 13 Rows

**Rule:** The application list is a subfile of 14 record slots showing 13 rows per page.
The Roll-Up key loads the next page.

**Business Impact:**
- Large result sets are browsed page by page; there is no roll-down implemented in the
  current source.

---

### BR-011: 'I' Selection Opens the Application Detail Program

**Rule:** Marking a row with I and pressing Enter calls the leave application detail
program (STC731) with the school user number (from BR-003) and the application number of
the marked row. The selection mark is cleared when control returns.

**Business Impact:**
- Detail viewing is delegated to a separate program; the enquiry itself holds no detail
  screen.

---

### BR-012: Other Selection Codes Are Silently Cleared

**Rule:** Any character other than I (or blank) entered in the selection column is
cleared and the subfile row updated, with no message.

**Business Impact:**
- Mis-typed selection codes do not cause errors; they are simply ignored.

---

### BR-013: Module Is Strictly Read-Only

**Rule:** The module performs no writes, updates, or deletes against any data file. All
database access is read, chain, or setll for display purposes.

**Business Impact:**
- Enquiry use cannot corrupt application data.

---

### BR-014: Status Filter Applied During Read

**Rule:** When a status is entered, records whose stored status differs are skipped
during the page read; a blank status means all statuses are shown (hence the default
caption "(Blank for all)").

**Business Impact:**
- The status filter narrows the list without a separate search.

---

### BR-015: Date Range Applied During Read; Read Stops Before From

**Rule:** During the page read, records whose application start date is later than the
To date are skipped, and the read stops entirely once a record's application start date
is earlier than the From date (relying on the file's key order within the leave type).
Blank dates would disable the corresponding filter, but both dates are mandatory
(BR-006).

**Business Impact:**
- The list covers the From..To start-date window; the stop-early behaviour means the
  file must be keyed so that start dates are ordered within a leave type -- Unable to
  determine from source code (STCAPLL3 definition not staged).

---

## 5. Process Flow

1. The user selects Leave Application Enquiry By LeaveType from the menu. (No controller
   is staged; the entry path is Unable to determine from source code.)
2. The program initialises: default leave type 'MC', blank status with caption "(Blank
   for all)", system date retrieved (DAT508) and converted (DAT507); From default =
   first day of next month; To default derived via the date utilities; the school user
   number is chained from MENUPRF on the system user ID (zero if missing); the leave
   type description is chained from STCLVT; the first list page is loaded.
3. The list is loaded: the application file is positioned by (leave type, To date); up
   to 13 rows are read, skipping records with a different status, records whose start
   date is after the To date, and stopping when a record's start date is before the From
   date. Each row shows the application number, teacher number and name (via STCMST +
   SST508), leave type, hours, day/hour flag, formatted start/end dates, start time, and
   status.
4. On the list screen the user can:
   - **Cmd01 (Return):** exit the module.
   - **Change any search field:** the list re-queries after validation.
   - **'?':** in the leave type or status field, fill a value from the reference table.
   - **Roll-Up:** load the next page.
   - **Mark a row I + Enter:** the detail program (STC731) opens for that application.
   - **Other selection codes:** silently cleared.
5. Validation (in order): leave type not blank; leave type exists in the leave type
   master; From date present and a valid DD/MM/YYYY date; To date present, a valid
   DD/MM/YYYY date, and not earlier than From. Any failure displays the error on row 22
   and re-displays the screen without re-querying.
6. The user may repeat searches and detail views until pressing Cmd01 to exit.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Type | Must not be blank | "Leave type must be entered." (row 22, red); field highlighted |
| V-002 | SCRN1 | Leave Type | Must exist in the leave type master | "Leave type is not valid."; field highlighted |
| V-003 (disabled) | SCRN1 | Leave Status | Value must be one of the allowed statuses | "Status input is not VALID, try again !" -- validation block is disabled (commented out) in the current source |
| V-004 | SCRN1 | Application Start Date From | Must be entered | "Date From must be entered."; field highlighted |
| V-005 | SCRN1 | Application Start Date From | Must be a valid DD/MM/YYYY date (SGM525) | "Date From must be in DDMMYYYY format."; field highlighted |
| V-006 | SCRN1 | Application Start Date To | Must be entered | "Date To must be entered."; field highlighted |
| V-007 | SCRN1 | Application Start Date To | Must be a valid DD/MM/YYYY date (SGM525) | "Date To must be in DDMMYYYY format."; field highlighted |
| V-008 | SCRN1 | Date To vs Date From | To must be >= From | "Date To must be >= Date From."; both date fields highlighted |

---

## 7. Data Entities

### Leave Application

**Purpose:** The central data store for this module, accessed through the keyed view
STCAPLL3. Each record is one teacher leave application. Read-only in this module.

| Business Field Name | Description | Rule |
|---|---|---|
| Application Number | 8-digit numeric unique application identifier | Shown on list; passed to the detail program |
| Leave Type | 2-character leave type code | Primary search dimension; positioned on |
| Teacher Number | 5-digit numeric teacher identifier | Shown on list; chain key to teacher master |
| Application Status | 1-character status code | Filter field; shown on list |
| Application Start Date | YYYYMMDD numeric | Range filter (From/To); shown formatted |
| Application End Date | YYYYMMDD numeric | Shown formatted on list |
| Start Time | HHMM numeric | Shown on list |
| Hours | 3-digit numeric hours | Shown on list |
| Day/Hour Flag | 1-character flag | Shown on list |

### Teacher Master

**Purpose:** Teacher reference data. Provides the name parts assembled into the display
name by SST508. Read-only.

| Business Field Name | Description |
|---|---|
| Teacher Number | Unique teacher identifier (5-digit numeric) |
| First / Last / Other Names | Name parts assembled into the display name via SST508 |

### Leave Type

**Purpose:** Register of leave types with descriptions. Chained at start-up and after
every '?' fill to validate the leave type and display its description.

| Business Field Name | Description |
|---|---|
| Leave Type Code | 2-character leave type code (chain key) |
| Leave Description | Displayed next to the leave type field |

### Menu / User Preference

**Purpose:** Stores the school user number per system user ID. Chained at start-up to
resolve the viewing user's school user number.

| Business Field Name | Description |
|---|---|
| System User ID | IBM i user profile (chain key) |
| School User Number | 5-digit numeric; zero used if no record |

### System Control

**Purpose:** Provides the system name (centred) and screen footer title. Read-only.

| Business Field Name | Description |
|---|---|
| System Name (centred) | Shown in the screen header |
| Screen Title | Shown in the screen footer |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC731 | Leave application detail (called for 'I' selections) | Not found (source not staged) |
| SST508 | Assembles the teacher display name from name parts | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT507 | Date format conversion YMD<->DMY | Available (BIBASSRC/CTLSRC) |
| DAT508 | Retrieve current system date with century | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DAT512 | Date century/6-digit conversion (To-date default) | Staged source is a placeholder -- implementation not available |
| DATE06 | Date difference calculation (To-date default) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM525 | Date format validity check (From/To) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| TBLF03 | Reference table lookup for the '?' prompts | Available (BIBASSRC/MMSRC) |
| TBLF04 | Reference table lookup -- parameter list defined but called only in disabled code | Available (BIBASSRC/MMSRC) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| STCAPLL3 | SCSRC | SETLL/READ (keyed view 3) | Leave application; key structure Unable to determine from source code (not staged) |
| STCLVT | SCSRC | Read (chain) | Leave type validation + description |
| STCMST | SCSRC | Read (chain) | Teacher name parts |
| MENUPRF | SCSRC | Read (chain) | School user number per system user |
| MENUCTL | CTLSRC | Read (chain) | Screen header/footer text |
| STC867FM | SCSRC | Display file | SCRN1 (subfile control), SCRN2 (rows), SCRN3 (footer) |

Database file definitions (PF sources) for STCAPLL3, STCMST, STCLVT, MENUPRF are Not
found (source not staged) except MENUPRF (staged in _SUBPROGRAMS); field details above
are derived from RPG usage and the display file labels.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | Unable to determine from source code -- no controller staged and no authentication call in the RPG |
| Access level | Not checked within the staged source |
| Record locking | Not applicable -- read-only module; no locks are taken for update |
| Data protection | Module is strictly read-only; no data can be changed from it |
| Main risk | Absence of a visible authentication gate in the staged source |

---

## 10. Error Messages

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please select by 'I' the record !" | Defined in the message array; no active code path references it in the staged source | SCRN3 row 22 (shared error area) |
| ERR,2 | "Status input is not VALID, try again !" | Disabled (commented-out) status validation only | SCRN3 row 22 |
| ERR,3 | "Leave type must be entered." | Leave type blank on search | SCRN3 row 22 (red) |
| ERR,4 | "Leave type is not valid." | Leave type not in the leave type master | SCRN3 row 22 |
| ERR,5 | "Date From must be entered." | From date blank on search | SCRN3 row 22 |
| ERR,6 | "Date From must be in DDMMYYYY format." | From date fails the date validity check | SCRN3 row 22 |
| ERR,7 | "Date To must be entered." | To date blank on search | SCRN3 row 22 |
| ERR,8 | "Date To must be in DDMMYYYY format." | To date fails the date validity check | SCRN3 row 22 |
| ERR,9 | "Date To must be >= Date From." | To date earlier than From date | SCRN3 row 22 |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No controller staged | The CL controller (if any) was not supplied; the menu path and access gate cannot be confirmed from the staged source. | BR-001 |
| Authentication not visible | No authentication call exists in the staged source; access control (if any) is outside the staged code. | BR-001 |
| To-date default not fully traceable | The default To date depends on DAT512, whose staged source is a placeholder; the exact default value is Unable to determine from source code. | BR-002 |
| '?' lookup table unknown | The reference table used by the '?' prompts is set only in disabled code; the exact table is Unable to determine from source code. | BR-005 |
| Status validation disabled | The status value validation (and its message) exists in the source but is commented out; any status character is accepted by the program (the file simply contains no matching records). | BR-014 |
| Key structure not staged | STCAPLL3's key definition is not staged; the stop-early read behaviour relies on key order that could not be independently confirmed. | BR-007, BR-015 |
| Detail program not staged | STC731 (application detail) was not staged; its behaviour is outside this document. | BR-011 |
| No roll-down / no wrap | The list only pages forward (Roll-Up); going back requires re-searching. | BR-010 |
| Shared utility dependencies | Date display and validation depend on DAT507, DAT508, DAT512, DATE06, SGM525; name assembly depends on SST508. | BR-008, BR-009 |

---

## 12. Considerations for Modernisation

1. **Confirm and document the entry path and access control** (controller not staged);
   align with the standard authentication pattern used by other modules.
2. **Make the To-date default deterministic and testable** -- replace the
   DAT512/DATE06 sequence with native date arithmetic.
3. **Fix or remove the '?' lookup wiring** -- the table-name assignment is disabled, so
   the prompts may not behave as intended; decide the intended reference tables.
4. **Re-enable or remove the status validation** (message "Status input is not VALID,
   try again !") to give users feedback on bad status codes.
5. **Add roll-down and wrap-around paging** for the application list.
6. **Replace shared date/table utilities with built-ins** (native date handling and
   standard reference-table access).
7. **Stage the supporting definitions** (STCAPLL3, STC731) so the key structure and the
   detail screen can be fully specified.

---

*End of STC867 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\STC867FM.DSPF*
*Business rules traced to local source: STC867.RPG (controller CL not staged)*
*Document standard: Business View v2 | December 2026*
