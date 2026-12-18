# Teacher Leave Enquiry By Date
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teacher Leave Enquiry By Date module (STC775) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence.
This module is a read-only enquiry: it never creates, changes, or deletes any record.

**DDS screen references:** SCRN1 (search + relieved class list subfile, with SCRN3
footer), SCRN2 (subfile rows) -- confirmed from local read of STC775FM.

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

The Teacher Leave Enquiry By Date module lets authorised staff list the classes that a
teacher has been relieved from (relieved class records), for one teacher, optionally
restricted by class number, applied day of week, applied date range (Date From to Date
To), and leave type. Each list row shows the school, class number, course unit, leave
type, applied start date, applied day, class start/end times, relieved date, and the
reliever teacher name. Rows the user is not authorised to view are displayed locked.
Marking a row with I (in either entry mode) opens the relieved class detail screen (a
separate program, STC732).

The list is driven by the relieved class file (STCRELLA), positioned on (teacher
number, Date From); the class, day, and leave-type filters are applied while reading,
with each row's leave type obtained by joining the related leave application
(STCAPL). The teacher number is mandatory; the date range is mandatory and must be
well-formed with To not earlier than From.

| Property | Value |
|---|---|
| Module Name | Teacher Leave Enquiry By Date |
| Primary Program | STC775 |
| Controller | STC775CL (staged) |
| Screen File | STC775FM |
| DDS Record Formats | SCRN1 (search + list), SCRN2 (subfile rows), SCRN3 (footer) |
| Primary Database File | STCRELLA -- Relieved Class (keyed) |
| Related Files | STCMST (teacher master), STCAPL (leave application), MENUPRF (user preference), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher Leave Administration |

---

## 2. How to Access This Module

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Select the Teacher Leave Enquiry By Date option from the Music School Administration menu |
| 3 | The controller performs the standard system authentication (SGM580) for the School area at minimum level 1; if access is denied the program ends before any screen is shown |
| 4 | The enquiry screen (SCRN1) opens with a blank teacher number, default applied dates of From = first day of the current month and To = last day of the current month, and blank class, day, and leave type filters |

The RPG program can also be called directly by another program (program-call mode)
passing a teacher number and a mode flag; in that mode the teacher is pre-scoped from
the calling program and the "Cmd 02 = Search Teacher#" function and prompt are hidden.
The "I - Views Detail" prompt is shown in both modes.

---

## 3. User Stories

### US-001: Access the Teacher Leave Enquiry By Date

**As a** Music School Administration staff user,
**I want to** open the Teacher Leave Enquiry By Date module,
**so that** I can look up which classes a teacher was relieved from.

**Business Rules Covered:** BR-001, BR-003, BR-004, BR-005

#### User Interface

The enquiry screen opens (green-screen title: 'Teacher Leave Enquiry By Date-', DDS
record format: SCRN1). Header shows the system name, date and time.

---

### US-002: Search by Teacher

**As a** Music School Administration staff user,
**I want to** enter a teacher number (or use the Search Teacher# function) and see
that teacher's relieved class records listed,
**so that** I can review the relief history for the teacher I am working on.

**Business Rules Covered:** BR-006, BR-007, BR-012

#### Acceptance Criteria

- A teacher number that does not exist is rejected with the message "Please enter
  valid teacher number." and the teacher field is highlighted.
- When a valid teacher is entered, the teacher's full name is shown next to the field.
- The Search Teacher# function (Cmd 02, menu mode only) opens the shared teacher
  search; the chosen teacher is loaded into the field and the list re-queries.

---

### US-003: Filter by Class Number, Applied Day, and Leave Type

**As a** Music School Administration staff user,
**I want to** restrict the list to a class number, an applied day of the week, and a
leave type,
**so that** I only see the relieved classes I need.

**Business Rules Covered:** BR-008, BR-009, BR-013, BR-014

#### Acceptance Criteria

- The Class# field is optional; when left blank all classes of the teacher are shown.
- The Applied Day field is optional; a day code entered is validated against the day
  code table, an invalid code is rejected ("Please eneter a valid day code"), and the
  day description is shown next to the field.
- The Leave Type field is optional; when left blank all leave types are shown. The
  leave type of each row is obtained from the related leave application; rows without
  a matching application show blank leave type.

---

### US-004: Use the '?' Prompts to Fill Day or Leave Type

**As a** Music School Administration staff user,
**I want to** use the '?' prompt next to the Applied Day and Leave Type fields,
**so that** a value is looked up from the system reference tables and filled in for me.

**Business Rules Covered:** BR-009, BR-013, BR-014

#### Acceptance Criteria

- When '?' is entered in the Applied Day or Leave Type field, a value is retrieved from
  the reference table and filled into the field; a blank result keeps the previous
  value.
- The filled day value is then validated as normal; the filled leave type is used as
  the filter as normal.

---

### US-005: Restrict by Applied Date Range

**As a** Music School Administration staff user,
**I want to** restrict the list to an applied start date range,
**so that** I only see relieved classes applied within my period of interest.

**Business Rules Covered:** BR-003, BR-010, BR-011

#### Acceptance Criteria

- The Date From and Date To fields are mandatory; blank values are rejected.
- Dates must be in DD/MM/YYYY format; invalid dates are rejected.
- Date To must not be earlier than Date From.
- At open, Date From defaults to the first day of the current month; Date To defaults
  to the last day of the current month (derived through a chain of date utilities --
  the exact To value is Unable to determine from source code because one utility,
  DAT512, is only a placeholder in the staged source).

---

### US-006: Review the List with Row-Level Access Control

**As a** Music School Administration staff user,
**I want to** see relieved class rows that I am authorised to view, with unauthorised
rows displayed locked,
**so that** I see the full context but can only open details I am allowed to.

**Business Rules Covered:** BR-015, BR-016

#### Acceptance Criteria

- Each row is checked against the user's authorised school access; rows for schools
  the user cannot access are displayed locked (reversed, underlined) and their
  selection column is protected (not changeable).
- The reliever teacher name is shown on each row from the teacher master.

---

### US-007: Page and View Relief Detail

**As a** Music School Administration staff user,
**I want to** page through the list and open the relief detail for a marked row,
**so that** I can inspect the complete relieved class record.

**Business Rules Covered:** BR-017, BR-018, BR-019

#### Acceptance Criteria

- The list shows 10 rows at a time; when the matching records run past one page the
  roll key becomes available and the next page loads.
- Marking a row with I and pressing Enter opens the relieved class detail program
  (STC732), receiving the school user number, the leave application number, and the
  class sequence number.
- After returning from the detail, the row's I mark is cleared; any other character in
  the selection column is silently cleared.
- Rows displayed locked cannot be marked.

---

## 4. Business Rules

### BR-001: Standard Authentication at Entry

**Rule:** The CL controller performs the standard system authentication (SGM580) for
the School ('SCH') area at minimum level 1 for the signing-on user; if the
authentication is cancelled the program ends immediately, before the enquiry screen is
shown.

**Business Impact:**
- Only users authorised for the School area at level 1 can reach the module; the exact
  menu option number is Unable to determine from source code.

---

### BR-002: Two Entry Modes

**Rule:** The RPG program accepts an optional teacher number and a mode flag. When
called from the menu controller, both are zero/blank, the user searches for the
teacher on screen, and the "Cmd 02 = Search Teacher#" function is available. When
called from another program with the flag set, the teacher is pre-scoped from the
calling program and the Cmd 02 function and its prompt are hidden. The "I - Views
Detail" prompt and the I-selection behaviour are the same in both modes.

**Business Impact:**
- The module serves both standalone menu use and delegated use from other screens;
  the delegated caller must supply a valid teacher number.

---

### BR-003: Default Search Values at Open

**Rule:** At start-up the teacher number is blank (zero), the class, day, and leave
type filters are blank, and the applied dates default to the current month: From =
first day of the current month (set directly from the system date); To = last day of
the current month, derived by computing the next month and subtracting one day through
a chain of date utilities (DATE10/DAT507/DAT512/DATE06). The exact To value is Unable
to determine from source code because one utility in the chain (DAT512) is only a
placeholder in the staged source.

**Business Impact:**
- Users land on the current month as the default applied-date window.

---

### BR-004: School User Number Resolved From the User Preference Register

**Rule:** At start-up the program chains the menu/user preference register (MENUPRF) on
the system user ID to obtain the school user number. If no preference record exists,
the school user number is zero. This number is used for per-row access checks and is
passed to the detail program.

**Business Impact:**
- Row-level access decisions and the detail screen context depend on the preference
  record; an unmapped user gets zero.

---

### BR-005: Module Is Strictly Read-Only

**Rule:** The module performs no writes, updates, or deletes against any data file.
All database access is read, chain, or setll for display purposes.

**Business Impact:**
- Enquiry use cannot corrupt relief or application data.

---

### BR-006: Teacher Number Is Mandatory and Must Exist

**Rule:** The teacher number field must reference an existing teacher master record;
otherwise the enquiry is not executed and the message "Please enter valid teacher
number." is shown. The teacher's full name is assembled from the teacher master and
displayed next to the field (refreshed again before each re-query).

**Business Impact:**
- The list is always scoped to one real teacher; typos are caught before file access.

---

### BR-007: Search Teacher# Function Loads the Chosen Teacher

**Rule:** The Cmd 02 (Search Teacher#) function, available in menu mode only, opens the
shared teacher search program (STC501). The teacher chosen there is loaded into the
teacher field and the list is re-queried (the CHGON path). The internal behaviour of
STC501 itself is outside this module's staged source.

**Business Impact:**
- Users without a memorised teacher number can pick one from the shared search.

---

### BR-008: Class Number Filter

**Rule:** When a class number is entered, only relieved class records of that class are
shown; a blank class number means all classes are shown.

**Business Impact:**
- The class filter narrows the list without a separate search.

---

### BR-009: Applied Day Code Validated Against the Day Code Table

**Rule:** When an applied day code is entered (other than blank and not a '?' prompt),
it must exist in the day code reference table ('SZDAYC'); an invalid code is rejected
with the message "Please eneter a valid day code" (note: source spelling). The day
description from the table is displayed next to the field. Blank means all days are
shown.

**Business Impact:**
- Invalid day codes are caught before any file access; the displayed description helps
  the user confirm the day selected.

---

### BR-010: Applied Date Range Is Mandatory, Well-Formed, and Ordered

**Rule:** Both Date From and Date To must be entered; each must be a valid date in
DD/MM/YYYY order (checked by the shared date validation utility SGM525); and Date To
must be greater than or equal to Date From.

**Business Impact:**
- The list always covers a valid, ordered applied-start-date window.

---

### BR-011: List Positioned by Teacher and Date From

**Rule:** The relieved class file is positioned (SETLL) on (teacher number, Date From)
before reading, so the read starts at or after the first record matching the teacher
and the From date. The exact key definition of STCRELLA is Unable to determine from
source code (file definition not staged); the positioning relies on the file being
keyed so that records are ordered by teacher and then by the applied date within a
teacher.

**Business Impact:**
- Only records of the requested teacher from the From date onward are considered.

---

### BR-012: Read Stops at the To Date Boundary; 'V' Status Skipped

**Rule:** During the page read, the read stops entirely once a record's class last
applied date is later than the To date (relying on the file's key order within the
teacher). Records whose class status is 'V' are skipped.

**Business Impact:**
- The list covers the applied-date window; the stop-early behaviour means the file
  must be keyed so records are date-ordered within a teacher. Note the boundary field
  (class last applied date) differs from the relieved date shown on the row.

---

### BR-013: Leave Type Filter via the Related Leave Application

**Rule:** For each candidate row the program chains the leave application file
(STCAPL) on the row's application number to obtain the leave type, application number,
and applied start date. When a leave type filter is entered, rows whose application
leave type differs are skipped. Rows whose application cannot be found are shown with
blank leave type and application fields.

**Business Impact:**
- The leave type filter depends on the application data; a missing application record
  produces a row with blank leave fields (the file simply shows the relief record).

---

### BR-014: '?' Prompts Fill Day or Leave Type From Reference Tables

**Rule:** Entering '?' in the Applied Day field invokes the day code reference table
('SZDAYC') via TBLF03 and fills the field with the value returned (or keeps the
previous value if the table returns blank). Entering '?' in the Leave Type field
invokes the leave type reference table ('SAPLVT') the same way.

**Business Impact:**
- The '?' prompts are a convenience lookup against the known reference tables.

---

### BR-015: Row-Level Access Check Per School

**Rule:** Each row is checked against the user's authorised school access (SGM527,
using the school user number and the row's school number). Rows the user is not
authorised for are displayed locked (reversed and underlined) and their selection
column is protected so they cannot be marked; rows the user is authorised for are
displayed normally.

**Business Impact:**
- Users see the full list context but can only act on rows in schools they are
  authorised for.

---

### BR-016: Reliever Teacher Name From the Teacher Master

**Rule:** Each row's reliever teacher name is assembled from the first, last, and other
name parts of the teacher master record for the reliever teacher number by the shared
name-assembly utility (SST508). If the teacher master record cannot be found, the name
is left blank.

**Business Impact:**
- Reliever names appear on every row consistent with the rest of the system.

---

### BR-017: Dates Stored as Numeric YYYYMMDD, Displayed DD/MM/YYYY

**Rule:** Class and applied dates are stored as 8-digit numeric values in year-month-day
order and converted to day-month-year display by the shared date conversion utility
(DAT507) at list-load time. Search dates are entered in DD/MM/YYYY and converted the
other way before use.

**Business Impact:**
- Migration or extract must reformat these numeric dates; display depends on the shared
  date utilities.

---

### BR-018: Subfile Pages of 10 Rows

**Rule:** The relieved class list is a subfile of 11 record slots showing 10 rows per
page. The Roll-Up key is enabled once the matching records run past one page (end of
data reached within the fill pass) and loads the next page.

**Business Impact:**
- Large result sets are browsed page by page; going back requires re-searching.

---

### BR-019: 'I' Selection Opens the Relief Detail Program

**Rule:** Marking a row with I and pressing Enter (in either entry mode) calls the
relieved class detail program (STC732) with the school user number (from BR-004), the
leave application number, and the class sequence number of the marked row. The
selection mark is cleared when control returns. Any other character entered in the
selection column is silently cleared.

**Business Impact:**
- Detail viewing is delegated to a separate program; the enquiry itself holds no detail
  screen.

---

## 5. Process Flow

1. The user selects Teacher Leave Enquiry By Date from the menu. The controller
   authenticates via SGM580 (School area, minimum level 1) and ends if denied.
2. The program initialises: default dates (From = first day of the current month; To =
   last day of the current month via the date utilities), the school user number is
   chained from MENUPRF on the system user ID (zero if missing); the screen header
   text is chained from MENUCTL; the first list page is loaded.
3. The list is loaded: the relieved class file is positioned on (teacher number, From
   date); records are read, skipping records with class status 'V', stopping when a
   record's class last applied date is after the To date, and skipping records that
   do not match the entered class number, applied day, or leave type (the leave type
   being joined from the related leave application). Each row shows school, class
   number, course unit, leave type, applied start date, applied day, class start/end
   times, relieved date, and reliever teacher name; the row is locked if the user has
   no access authority for the row's school.
4. On the list screen the user can:
   - **Cmd01 (Return):** exit the module.
   - **Cmd02 (Search Teacher#, menu mode only):** shared teacher search; the chosen
     teacher is loaded into the field and the list re-queries.
   - **Change any search field:** the list re-queries after validation.
   - **'?'** in the day or leave type field: fill a value from the reference table.
   - **Roll-Up:** load the next page (enabled once data exceeds one page).
   - **Mark a row I + Enter:** the detail program (STC732) opens for that relief
     record (both entry modes).
   - **Other selection codes:** silently cleared.
5. Validation (in order): teacher number exists (else error); day code valid when
   entered; From date present and a valid DD/MM/YYYY date; To date present, a valid
   DD/MM/YYYY date, and not earlier than From. Any failure displays the error on row 21
   and re-displays the screen without re-querying.
6. The user may repeat searches, paging, and detail views until pressing Cmd01 to exit.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher On Leave | Must be an existing teacher | "Please enter valid teacher number."; field highlighted |
| V-002 | SCRN1 | Applied Day | Value must exist in the day code table (when entered) | "Please eneter a valid day code"; field highlighted |
| V-003 | SCRN1 | Applied Date From | Must be entered | "Date From must be entered."; field highlighted |
| V-004 | SCRN1 | Applied Date From | Must be a valid DD/MM/YYYY date (SGM525) | "Date From must be in DDMMYYYY format."; field highlighted |
| V-005 | SCRN1 | Applied Date To | Must be entered | "Date To must be entered."; field highlighted |
| V-006 | SCRN1 | Applied Date To | Must be a valid DD/MM/YYYY date (SGM525) | "Date To must be in DDMMYYYY format."; field highlighted |
| V-007 | SCRN1 | Date To vs Date From | To must be >= From | "Date To must be >= Date From."; both date fields highlighted |
| V-008 | SCRN1 | Class# | (no value validation -- optional filter) | Not validated; blank means all |

---

## 7. Data Entities

### Relieved Class

**Purpose:** The central data store for this module (STCRELLA), keyed; each record is
one class relief applied for a teacher on leave. Read-only in this module.

| Business Field Name | Description | Rule |
|---|---|---|
| Teacher Number | 5-digit numeric teacher identifier | Primary search dimension; positioned on |
| Applied Date (From) | YYYYMMDD numeric | Positioning key element; range boundary |
| Class Last Applied Date | YYYYMMDD numeric | Read stop boundary (To date) |
| Class Status | 1-character status | Records with status 'V' are skipped |
| School Number | 3-digit numeric school | Row-level access check (SGM527) |
| Class Number | 8-digit numeric class identifier | Filter field; shown on list |
| Course Unit | Character course unit code | Shown on list |
| Application Number | 8-digit numeric related leave application | Chain key to leave application |
| Applied Day | 1-character day code | Filter field; shown on list |
| Applied Start/End Times | HHMM numeric each | Shown on list |
| Relieved Date | YYYYMMDD numeric | Shown formatted on list |
| Class Sequence | 3-digit numeric sequence | Passed to the detail program |
| Reliever Teacher Number | 5-digit numeric teacher | Chain key to teacher master (name shown) |

### Teacher Master

**Purpose:** Teacher reference data. Provides the name parts assembled into the display
name by SST508 for both the searched teacher (header) and the reliever (row).
Read-only.

| Business Field Name | Description |
|---|---|
| Teacher Number | Unique teacher identifier (5-digit numeric) |
| First / Last / Other Names | Name parts assembled into the display name via SST508 |

### Leave Application

**Purpose:** Leave application register (STCAPL). Chained per row on the application
number to provide the leave type, application number, and applied start date used by
the leave type filter and the list row. Read-only.

| Business Field Name | Description |
|---|---|
| Application Number | 8-digit numeric unique application identifier (chain key) |
| Leave Type | 2-character leave type code |
| Applied Start Date | YYYYMMDD numeric |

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
| SGM580 | Standard authentication (called by the controller) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| STC501 | Shared teacher search (Cmd 02) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| STC732 | Relieved class detail (called for 'I' selections) | Not found (source not staged) |
| SST508 | Assembles the teacher display name from name parts | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| DATE10 | Retrieve current system date with century | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; CTLSRC) |
| DAT507 | Date format conversion YMD<->DMY | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; CTLSRC) |
| DAT512 | Date century/6-digit conversion (To-date default) | Staged source is a placeholder -- implementation not available |
| DATE06 | Date difference calculation (To-date default) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM525 | Date format validity check (From/To) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| SGM527 | Per-row authorised school access check | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS) |
| TBLF03 | Reference table lookup for the '?' prompts | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; MMSRC) |
| TBLF04 | Reference table lookup with description (day code validation) | Available (staged: 01_SOURCE_FILE\_SUBPROGRAMS; MMSRC) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| STCRELLA | SCSRC | SETLL/READ (keyed) | Relieved class; key structure Unable to determine from source code (not staged) |
| STCMST | SCSRC | Read (chain) | Teacher name parts |
| STCAPL | SCSRC | Read (chain) | Leave application; per-row join |
| MENUPRF | SCSRC | Read (chain) | School user number per system user |
| MENUCTL | CTLSRC | Read (chain) | Screen header/footer text |
| STC775FM | SCSRC | Display file | SCRN1 (subfile control), SCRN2 (rows), SCRN3 (footer) |

Database file definitions (PF sources) for STCRELLA, STCMST, and STCAPL are Not found
(source not staged) except MENUPRF (staged in _SUBPROGRAMS); field details above are
derived from RPG usage and the display file labels.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 authentication (School area, minimum level 1) in the CL controller; confirmed from source |
| Row-level access | SGM527 per-row school access check; unauthorised rows displayed locked and their selection protected (BR-015) |
| Record locking | Not applicable -- read-only module; no locks are taken for update |
| Data protection | Module is strictly read-only; no data can be changed from it |
| Main risk | Rows for schools without access authority are still displayed (locked), so some data visibility remains for unauthorised schools |

---

## 10. Error Messages

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please enter valid teacher number." | Teacher number not in the teacher master | SCRN3 row 21 (red) |
| ERR,2 | "Please eneter a valid course unit" | Defined in the message array; no active code path references it (residual from an earlier design) | SCRN3 row 21 (shared area) -- not reachable |
| ERR,3 | "Please eneter a valid day code" | Day code not in the day code table | SCRN3 row 21 |
| ERR,4 | "Please eneter a valid class status or blank." | Defined in the message array; no active code path references it (residual) | SCRN3 row 21 -- not reachable |
| ERR,5 | "Date From must be entered." | From date blank on search | SCRN3 row 21 |
| ERR,6 | "Date From must be in DDMMYYYY format." | From date fails the date validity check | SCRN3 row 21 |
| ERR,7 | "Date To must be entered." | To date blank on search | SCRN3 row 21 |
| ERR,8 | "Date To must be in DDMMYYYY format." | To date fails the date validity check | SCRN3 row 21 |
| ERR,9 | "Date To must be >= Date From." | To date earlier than From date | SCRN3 row 21 |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| To-date default not fully traceable | The default To date depends on DAT512, whose staged source is a placeholder; the derivation (next month minus one day) is traceable, but the exact value is Unable to determine from source code. | BR-003 |
| Class last applied vs relieved date | The read stops on the class last applied date, while the list displays the relieved date; the two are different fields and the window boundary is the former. | BR-012 |
| Missing application shows blank row fields | Rows without a matching leave application record are listed with blank leave type and application fields. | BR-013 |
| Key structure not staged | STCRELLA's key definition is not staged; the positioning and stop-early behaviour rely on key order that could not be independently confirmed. | BR-011, BR-012 |
| Detail program not staged | STC732 (relief detail) was not staged; its behaviour is outside this document. | BR-019 |
| Forward paging only | The list pages forward only (Roll-Up, enabled at end of data); going back requires re-searching. | BR-018 |
| Unauthorised rows still visible | Rows for schools without access authority are shown locked; the data is displayed, only the action is blocked. | BR-015 |
| Residual error messages | Two defined messages (course unit, class status) are not reachable in the current source; they document earlier design options. | V-002 area |
| Shared utility dependencies | Date display, validation, name assembly, access checks, and reference lookups depend on shared utility programs. | BR-015, BR-016, BR-017 |

---

## 12. Considerations for Modernisation

1. **Make the default date window explicit** (e.g. "current month") using native date
   arithmetic instead of the DATE10/DAT507/DAT512/DATE06 utility chain.
2. **Hide or summarise unauthorised rows** rather than displaying them locked, to
   reduce data visibility beyond access authority.
3. **Decide the treatment of rows without a matching leave application** (exclude,
   flag, or include as now).
4. **Add backward paging** (roll-down with wrap) to the list.
5. **Remove the residual (unreachable) error messages** or re-enable the validations
   they belong to (course unit, class status).
6. **Replace shared date/table utilities with built-ins** (native date handling and
   standard reference-table access).
7. **Stage the supporting definitions** (STCRELLA, STCMST, STCAPL, STC732) so the key
   structure and the detail screen can be fully specified.

---

*End of STC775 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775FM.DSPF*
*Business rules traced to local source: STC775.RPG, STC775CL.CLP*
*Document standard: Business View v2 | December 2026*
