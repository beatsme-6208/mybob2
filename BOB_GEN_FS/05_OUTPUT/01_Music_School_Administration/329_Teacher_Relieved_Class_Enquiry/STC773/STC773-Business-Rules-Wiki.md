# Teacher Relieved Class Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Relieved Class Enquiry module (STC773) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module is a read-only enquiry: it never creates, changes, or deletes any record. Its
purpose is to list the classes from which a specific teacher has been relieved (relief
records), filtered by course unit, teaching day, and a relieved date range, and to open the
behindlying leave application detail for any listed row.

**DDS screen references:** SCRN1 (search + relieved class list subfile, with SCRN3
footer), SCRN2 (subfile rows) -- confirmed from local read of STC773FM.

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

The Teacher Relieved Class Enquiry module lets authorised staff list all the class
relief records for one teacher within a relieved date range. For each relief record the
list shows the school, the class number, the course unit, the leave type that caused the
relief, the reliever (relief teacher) number, the last appointment date, the relieved
date and day, the class start and end times, and the number of students in the class.

The search is anchored on a mandatory, validated teacher number. Optional filters are the
course unit (searchable by short name), the teaching day, and the relieved date From/To
range. The date range is mandatory and both dates must be entered.

The module can also be called by another program with a pre-loaded teacher number and an
"called by program" flag; in that mode the teacher number field is locked and the teacher
search key is hidden.

| Property | Value |
|---|---|
| Module Name | Teacher Relieved Class Enquiry |
| Primary Program | STC773 |
| Controller | STC773CL |
| Screen File | STC773FM |
| DDS Record Formats | SCRN1 (search + list), SCRN2 (subfile rows), SCRN3 (footer) |
| Primary Database File | STCRELL9 -- Teacher Relieved Class (keyed by teacher number + relieved date) |
| Related Files | STCMST (teacher master), SGMCCUL1 (course unit view), STCAPL (leave application), MENUPRF (user preference), MENUCTL (screen header) |
| Business Area | Music School Administration -- Teacher Leave Administration |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu option number
Unable to determine from source code). Access requires a registered School User account
with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Teacher Relieved Class Enquiry option |
| 4 | The system silently checks your School User registration and access level |
| 5 | If authorised, the enquiry screen (SCRN1) opens with system-date-derived Date From/To defaults and a blank teacher number |

---

## 3. User Stories

### US-001: Secure Access to Teacher Relieved Class Enquiry

**As a** school administration user,
**I want to** be sure that only authorised school staff can open this module,
**so that** teacher relief data is protected from unauthorised viewing.

**Business Rules Covered:** BR-001, BR-002

---

### US-002: Look Up a Teacher's Relieved Classes

**As a** school administration user,
**I want to** enter a teacher number and see all classes that teacher was relieved from,
**so that** I can review the teacher's relief history.

**Business Rules Covered:** BR-003, BR-006, BR-007, BR-008, BR-009

---

### US-003: Refine the Search by Course Unit and Day

**As a** school administration user,
**I want to** restrict the list to a specific course unit (searchable by short name) and/or a teaching day,
**so that** I can focus on the relief records I need.

**Business Rules Covered:** BR-004, BR-005

---

### US-004: Browse the List and Open Leave Application Detail

**As a** school administration user,
**I want to** page through the list and open the leave application behind any listed relief record,
**so that** I can see why and how the relief was approved.

**Business Rules Covered:** BR-012, BR-013, BR-015

---

### US-005: Identify Rows I Am Not Authorised to View

**As a** school administration user,
**I want to** see which listed classes belong to schools I am not authorised to access,
**so that** I know which detail records I cannot open.

**Business Rules Covered:** BR-011

Full stories with acceptance criteria are in `STC773-User-Stories.md`.

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC773CL) retrieves the IBM i user profile and calls SGM580
before calling STC773. SGM580 checks whether the user matches a registered School User
record. If the check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the enquiry screen (SCRN1) opens.
- Fail: the program exits silently and the user returns to the calling menu.

Source: STC773CL lines 21-27 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1.

**Detail:** &MINLVL is declared as 1 in STC773CL and passed to SGM580. The value is fixed
in the controller; changing it requires a source code change.

Source: STC773CL line 5 (DCL &MINLVL VALUE(1)), line 22 (PARM list).

---

### BR-003: Teacher Number Must Be Valid

**Rule:** The relief teacher number entered on SCRN1 must exist in the Teacher Master
before the list can be produced.

**Business Impact:**
- Fail: "Please enter valid teacher number." is shown on SCRN1 (row 21) and the list is not (re)generated.
- Pass: the teacher name is looked up and displayed above the search fields.

Source: STC773 CHAIN STCMST by ZTCNUM, indicator 99 -> ERR,1; N99 branch calls SST508 to build the display name.

---

### BR-004: Course Unit Filter Must Be a Valid Course Unit

**Rule:** When a course unit short name is supplied, it must match a course unit record;
otherwise the search is rejected.

**Business Impact:**
- Fail: "Please eneter a valid course unit" (verbatim, typo in source) is shown on SCRN1.
- Pass: the course unit number and description are resolved and the list is restricted to rows for that course unit.

Source: STC773 KC branch (CALL SGM551, CHAIN SGMCCUL1); validation CHAIN SGMCCUL1 indicator 98 -> ERR,2; LDSFLE filter `ZGUSNM IFNE SCCRSC`.

---

### BR-005: Day Filter Must Be a Valid Day Code

**Rule:** When a relieved day is supplied, it must be a valid day code from the shared day
reference table. Typing the question mark sign loads the last day code value.

**Business Impact:**
- Fail: "Please eneter a valid day code" (verbatim, typo in source) is shown on SCRN1 and the day field display is cleared.
- Pass: the day description is shown and the list is restricted to rows for that day.

Source: STC773 ZDAY='?' branch (CALL TBLF03 partition SZDAYC); validation CALL TBLF04, TBLYN<>'Y' -> ERR,3; LDSFLE filter `ZDAY IFNE SCRDAY`.

---

### BR-006: Relieved Date From Is Mandatory

**Rule:** The relieved Date From field cannot be blank. It defaults to the day after the
system date.

**Business Impact:**
- Fail: "Date From must be entered." is shown on SCRN1.

Source: STC773 mainline (WFRDTE = system date + 1 day via QYMD8/QDD); validation ZFRDTE=0 -> ERR,5.

---

### BR-007: Relieved Date To Is Mandatory and Must Not Precede Date From

**Rule:** The relieved Date To field cannot be blank, must be a valid date, and must be
greater than or equal to Date From.

**Business Impact:**
- Fail (blank): "Date To must be entered."
- Fail (format): "Date To must be in DDMMYYYY format."
- Fail (range): "Date To must be >= Date From."

Source: STC773 validation block: ZTODTE=0 -> ERR,7; CALL SGM525 -> ERR,8; WTODTE < WFRDTE -> ERR,9 (indicators 25 and 26 both set).

---

### BR-008: Dates Must Be Well-Formed DDMMYYYY

**Rule:** Both relieved dates are validated by the shared date-check utility for valid
DDMMYYYY calendar dates (including leap-year handling).

**Business Impact:**
- Fail: "Date From must be in DDMMYYYY format." / "Date To must be in DDMMYYYY format."

Source: STC773 CALL SGM525 for ZFRDTE and ZTODTE; SGM525 returns 'Y' when the date is invalid (SGM525.rpg: month 1-12, day 1-days-in-month, leap year on Feb 29).

---

### BR-009: The List Is Positioned on Teacher Number + Date From and Reads Forward Only

**Rule:** The relieved class list is produced by positioning the relief file on the
teacher number and the Date From value, then reading forward until a record's relieved
date is later than Date To. Records for that teacher relieved before Date From are not
shown.

**Business Impact:**
- The result set is exactly: teacher = entered number, relieved date within [From, To].
- Changing the teacher number or Date From re-positions the list (the list is regenerated whenever any search field changes).

Source: STC773 NEWOPT (KLIST KREL1 = ZTCNUM + WFRDTE; SETLL STCRELL9); LDSFLE (READE STCRELL9; `SCRDTE IFGT WTODTE LEAVE`).

---

### BR-010: Records with Class Status 'V' Are Excluded From the List

**Rule:** Relief records whose class status is 'V' are skipped while loading the list.

**Detail:** The business meaning of status 'V' is Unable to determine from source code
(the status description table is not referenced by this program).

Source: STC773 LDSFLE: `SCRSTS IFEQ 'V' GOTO NXTREC`.

---

### BR-011: Rows for Schools Without User Access Are Flagged, Not Hidden

**Rule:** For every relief record, the system checks whether the current user is
authorised to access the school of that class. Rows for schools the user is not
authorised for are still listed, but are visually flagged: the row is shown in
protected blue and the selection column is marked with the value 1.

**Business Impact:**
- Users can see that a relief happened at a school they cannot access, but the row is not editable in colour terms (protected display) and the selection column carries the flag 1.
- The module does not block the user from marking such a row for detail; whether the detail program itself enforces authorisation is Unable to determine from source code (STC732 is not staged).

Source: STC773 LDSFLE: CALL SGM527 (user number, school number) -> OUTCD1; if not 'Y': IN62='1', SETON 62; DSPF SCRN2 SEL field attributes N62/62.

---

### BR-012: Marking a Row With I Opens the Leave Application Detail

**Rule:** Entering the letter I in the selection column of a listed row opens the
relief/leave application detail screen for that row (program STC732), passed the user
number, the appointment number, and the sequence number of the row.

**Business Impact:**
- The selection letter is cleared and the row updated when the detail returns.
- Any other letter typed in the selection column is silently cleared on the row.

Source: STC773 selection loop: SEL='I' -> CALL STC732 PARM INUSR#, MAPP#, APPSQ#; SEL not blank and not 'I' -> SEL cleared, UPDAT SCRN2.

---

### BR-013: The Leave Type Shown per Row Is Resolved From the Leave Application

**Rule:** Each list row shows the leave type that caused the relief. The leave type is
looked up from the leave application file using the appointment number stored on the
relief record. If no matching leave application exists, the leave type is shown blank.

Source: STC773 LDSFLE: CHAIN STCAPL by SCAPP#; N91 -> MOVEL SAPLVT WAPLVT; MAPP# = SCAPP#.

---

### BR-014: This Module Is Read-Only

**Rule:** The module never creates, updates, or deletes any database record. All file
access except the display file is read/lookup only.

Source: STC773 F-specs -- STCRELL9, STCMST, SGMCCUL1, STCAPL, MENUPRF all opened IF (read) with K (keyed); no WRITE/UPDAT/DELET against any disk file.

---

### BR-015: Only Forward Paging (Roll-Up) Is Available

**Rule:** The list displays 10 rows at a time (subfile size 11, page 10). The Roll-Up key
loads the next page of records. No Roll-Down key is defined on the screen, so the user
cannot page backward through the list.

**Business Impact:**
- To re-view earlier rows the user must re-enter the search (or narrow the date range).

Source: STC773FM SCRN1 (SFLSIZ(0011), SFLPAG(0010), ROLLUP(03); no ROLLDOWN); STC773 indicator 03 -> EXSR LDSFLE.

---

### BR-016: Called-By-Program Mode Locks the Teacher Number

**Rule:** The program accepts an entry flag. When called by another program with flag I,
the caller's teacher number is pre-loaded, the teacher number field is displayed as
protected (not editable), and the Cmd02 teacher search key is hidden. When called from
the menu controller (flag blank), the teacher number field is editable and Cmd02 is
available.

**Business Impact:**
- In menu use the user searches or types the teacher number freely.
- When embedded in another program's flow the teacher is fixed by the caller.

Source: STC773 *ENTRY PLIST (XTCNUM, XFLG); XFLG='I' -> SETON 60; DSPF SCRN1 ZTCNUM attributes (60 PR; N60 UL) and N60 CF02 / N60 'Cmd 02 = Search Teacher#'; KB+N60 DO branch calls STC501.

---

### BR-017: The School User Number Is Resolved From the User Preference Register

**Rule:** The controller computes the authenticated school user number but passes 0 to
the program; the program itself looks up the current IBM i user profile in the User
Preference register to obtain the school user number used for the per-row access check.
If the profile is not found, the school user number is set to 0.

Source: STC773CL (CALL STC773 PARM(&TCHR# &FLAG) -- &INNBR not passed); STC773 CHAIN MENUPRF by USERID; N97 -> INUSR# = MENUSR, 97 -> INUSR# = 0.

---

### BR-018: Dates Are Stored as Plain Numeric YYYYMMDD and Displayed as DDMMYYYY

**Rule:** All relief dates are stored as 8-digit numeric values in year-month-day order
and converted to day-month-year display by the shared date conversion utility.

Source: STC773 CALL DAT507 (YMD -> DMY) for the relieved date (SCRDTE) and last appointment date (SCLADT) before writing each subfile row.

---

## 5. Process Flow

1. The user selects Teacher Relieved Class Enquiry from the menu.
2. STC773CL silently checks the School User account and access level (SGM580, level 1).
   - Not authorised: the program ends silently.
   - Authorised: STC773 is called with teacher number 0 and flag blank.
3. STC773 loads the screen header, resolves the school user number from the User
   Preference register, and computes default search dates (Date From = tomorrow; Date To
   derived by shared date utilities -- see BR-006/BR-007 and Known Gaps). The initial
   list load runs with a blank teacher number (no records until a teacher is entered).
4. On SCRN1 the user can:
   - **Cmd01 (Return):** exit the module.
   - **Cmd02 (Search Teacher#, menu mode only):** open the common teacher search popup (STC501); the selected teacher number is filled in and the list regenerates.
   - **Cmd03 (Course Unit):** open the course unit search popup (SGM551); the selected short name, unit number and description are filled in and the list regenerates.
   - **Roll-Up:** load the next page of the current list (no Roll-Down key exists).
   - **Enter:** validate the search fields and (re)generate the list.
5. On Enter, validation runs in this order:
   - Teacher number must exist in Teacher Master (else ERR,1).
   - If a course unit short name is present, it must be a valid course unit (else ERR,2).
   - If a day is present, '?' loads the last day code; the code must be valid (else ERR,3).
   - Date From must be present and a valid DDMMYYYY date (else ERR,5/ERR,6).
   - Date To must be present and a valid DDMMYYYY date (else ERR,7/ERR,8), and not earlier than Date From (else ERR,9).
   - Any failure displays the error on row 21 and returns to the search screen without listing.
6. On success, the list is positioned on teacher number + Date From and read forward to
   Date To. Each record is filtered (status 'V' skipped; course unit and day filters
   applied), the school access check (SGM527) is run per row, the leave type is resolved
   from the leave application file, and up to 10 rows are displayed.
7. The user marks a row with I and presses Enter: the leave application detail program
   (STC732) opens for that row. On return, the mark is cleared and the list is
   redisplayed.

### Figure Placeholder and Source

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Teacher Relieved Class Enquiry] --> B[STC773CL: SGM580 auth check, level 1]
    B --> C{Authorised}
    C -- no --> D[Exit silently to menu]
    C -- yes --> E[STC773 init: header, school user number, default dates]
    E --> F[SCRN1: search screen]
    F --> G{Key}
    G -- Cmd01 --> H[Exit]
    G -- Cmd02 menu mode --> I[Teacher search popup STC501]
    I --> F
    G -- Cmd03 --> J[Course unit search popup SGM551]
    J --> F
    G -- Roll-Up --> K[Load next page of list]
    K --> F
    G -- Enter --> L{Teacher number valid}
    L -- no --> M[ERR 1 on row 21]
    M --> F
    L -- yes --> N{Course unit valid if entered}
    N -- no --> O[ERR 2]
    O --> F
    N -- yes --> P{Day valid if entered}
    P -- no --> Q[ERR 3]
    Q --> F
    P -- yes --> R{Date From present and valid}
    R -- no --> S[ERR 5 or 6]
    S --> F
    R -- yes --> T{Date To present and valid and not before From}
    T -- no --> U[ERR 7 or 8 or 9]
    U --> F
    T -- yes --> V[Position relief file on teacher + From; read forward to To]
    V --> W[Filter rows: status V, course unit, day]
    W --> X[Per row: school access check SGM527; leave type from STCAPL]
    X --> Y[Display up to 10 rows]
    Y --> Z{Row marked I}
    Z -- yes --> AA[Open leave application detail STC732]
    AA --> Y
    Z -- no --> F
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Relief Teacher (Enter) | Must exist in Teacher Master | "Please enter valid teacher number." |
| V-002 | SCRN1 | Course Unit (Enter) | If entered, must be a valid course unit | "Please eneter a valid course unit" |
| V-003 | SCRN1 | Relieved Day (Enter) | If entered, must be a valid day code in the day reference table | "Please eneter a valid day code" |
| V-004 | SCRN1 | Relieved Date From (Enter) | Must not be blank | "Date From must be entered." |
| V-005 | SCRN1 | Relieved Date From (Enter) | Must be a valid DDMMYYYY calendar date | "Date From must be in DDMMYYYY format." |
| V-006 | SCRN1 | Relieved Date To (Enter) | Must not be blank | "Date To must be entered." |
| V-007 | SCRN1 | Relieved Date To (Enter) | Must be a valid DDMMYYYY calendar date | "Date To must be in DDMMYYYY format." |
| V-008 | SCRN1 | Relieved Date To (Enter) | Must be greater than or equal to Date From | "Date To must be >= Date From." |

---

## 7. Data Entities

### Teacher Relieved Class (STCRELL9)

**Purpose:** The central data store for this module. Each record is one class relief for
a teacher (the teacher was relieved from a specific class on a specific date). Read-only
here. The physical file definition was not staged; field meanings are inferred from RPG
and DDS usage.

| Business Field Name | Description | Rule |
|---|---|---|
| Relief Teacher Number | The teacher who was relieved | Part of the file key; the mandatory search anchor |
| Relieved Date | Date of the relief (YYYYMMDD numeric) | Part of the file key; drives the date-range filter |
| School Number | School of the relieved class | Used for the per-row access check (SGM527) |
| Class Number | Number of the relieved class | Shown on the row |
| Course Unit Short Name | Course unit of the class | Course unit filter compares against this |
| Teaching Day | Day of the class (1-character day code) | Day filter compares against this |
| Class Status | Status of the class (1 character) | Rows with status 'V' are excluded from the list |
| Appointment Number | Links the relief to the leave application | Key used to resolve the leave type |
| Application Sequence | Sequence of the relief within the application | Passed to the detail program STC732 |
| Reliever Teacher Number | Number of the relief (substitute) teacher | Shown on the row |
| Class Day | Day on which the relief class ran | Shown on the row |
| Class Start Time | Start time of the class (HHMM) | Shown on the row |
| Class End Time | End time of the class (HHMM) | Shown on the row |
| Number of Students | Students in the class | Shown on the row |
| Last Appointment Date | Date of the last appointment (YYYYMMDD numeric) | Displayed DDMMYYYY on the row |

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Used to validate the entered teacher number and to
obtain the name parts used to build the display name.

| Business Field Name | Description |
|---|---|
| Teacher Number | 5-digit numeric unique identifier; search anchor |
| Name Parts | First/last name fields consumed by the name-join utility (SST508) to produce the 40-character display name |

### Course Unit (SGMCCUL1 view over the course unit master)

**Purpose:** Course unit lookup. The search popup (SGM551) returns a course unit short
name; this view resolves it to the unit number and description, and validates it.

| Business Field Name | Description |
|---|---|
| Course Unit Short Name | 8-character key used for lookup |
| Course Unit Number | 6-digit numeric identifier resolved from the short name |
| Course Unit Description | 40-character description displayed next to the short name |

### Leave Application (STCAPL)

**Purpose:** Teacher leave applications. The relief record's appointment number is used
to look up the leave type that caused the relief.

| Business Field Name | Description |
|---|---|
| Appointment Number | 8-digit key of the leave application |
| Leave Type | 1-character leave type code shown on each list row |

### User Preference (MENUPRF)

**Purpose:** Maps the IBM i user profile to a school user number. The resolved number is
used for the per-row school access check.

### System Control (MENUCTL)

**Purpose:** Provides the system name and screen title shown in the header and footer of
SCRN1/SCRN3.

### Day Reference Table (shared reference table, partition SZDAYC)

**Purpose:** Valid day codes and their descriptions, looked up via the shared table
utilities (TBLF03 first value, TBLF04 value + description + valid flag).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='STC773') | Available (BIBASSRC/SCSRC) |
| STC501 | Common teacher search popup (Cmd02, menu mode only) | Available (BIBASSRC/SCSRC) |
| SGM551 | Course unit search popup (Cmd03, returns short name) | Available (BIBASSRC/SCSRC) |
| SST508 | Teacher name join (name parts to 40-char display name) | Available (BIBASSRC/SCSRC) |
| SGM527 | School access authority check per list row (user + school) | Available (BIBASSRC/SCSRC) |
| SGM525 | Calendar date validation (DDMMYYYY) | Available (BIBASSRC/SCSRC) |
| STC732 | Leave application / relief detail view (row marked I) | Not found (not in staged source) |
| DATE10 | Retrieve current date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY display) | Available (BIBASSRC/CTLSRC) |
| DAT512 | Date YYMMDD to YYYYMMDD conversion (default Date To build) | Available (BIBASSRC/CTLSRC) |
| DATE06 | JDA date subtractor (default Date To build, 3 months / 6 days) | Available (BIBASSRC/CTLSRC) |
| TBLF03 | Reference table first-value lookup (day code '?') | Available (BIBASSRC/MMSRC) |
| TBLF04 | Reference table value lookup with validity flag (day code) | Available (BIBASSRC/MMSRC) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| STCRELL9 | SCSRC | Read (keyed: SETLL/READ/READE) | Primary entity; keyed by teacher number + relieved date; DDS not staged |
| STCMST | SCSRC | Read (chain) | Teacher validation and name parts |
| SGMCCUL1 | SCSRC | Read (chain) | Course unit lookup/validate |
| STCAPL | SCSRC | Read (chain) | Leave type resolution; DDS not staged |
| MENUPRF | SCSRC | Read (chain) | School user number resolution |
| MENUCTL | CTLSRC | Read (chain) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='STC773' from STC773CL; silent exit on failure |
| Access level | Hardcoded as 1 in STC773CL; requires source change to modify |
| Row-level access | Per-row school access check via SGM527; unauthorised rows are flagged (protected blue, selection column value 1) but still listed |
| Detail access | STC732 (detail) is not staged; whether it repeats the access check is Unable to determine from source code |
| Data written | None -- read-only module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Please enter valid teacher number." | Teacher number not found in Teacher Master on Enter | SCRN1 row 21 |
| ERR,2 | "Please eneter a valid course unit" | Course unit short name not found on Enter | SCRN1 row 21 |
| ERR,3 | "Please eneter a valid day code" | Day code not valid in the day reference table on Enter | SCRN1 row 21 |
| ERR,4 | "Please eneter a valid class status or blank." | Defined but never referenced in the program | (unused) |
| ERR,5 | "Date From must be entered." | Date From blank on Enter | SCRN1 row 21 |
| ERR,6 | "Date From must be in DDMMYYYY format." | Date From fails calendar date validation | SCRN1 row 21 |
| ERR,7 | "Date To must be entered." | Date To blank on Enter | SCRN1 row 21 |
| ERR,8 | "Date To must be in DDMMYYYY format." | Date To fails calendar date validation | SCRN1 row 21 |
| ERR,9 | "Date To must be >= Date From." | Date To earlier than Date From | SCRN1 row 21 |

> **Note:** ERR,2, ERR,3 and ERR,4 contain the spelling error "eneter" (should be
> "enter"). This is preserved verbatim as it appears in the source code. ERR,4 is
> defined but never used by the program.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| STC732 (detail program) not in staged source | The leave application detail opened by marking a row with I is documented only by its call parameters. Its own behaviour, screens and any internal access check are Unknown. | BR-012 |
| Primary file STCRELL9 DDS not staged | Field list, key definition, and status code meanings (including what status 'V' stands for) are inferred from RPG/DSPF usage. The meaning of status 'V' is Unable to determine from source code. | BR-010, BR-009 |
| STCAPL DDS not staged | The leave application file structure is inferred from usage (appointment number key, leave type field). | BR-013 |
| No Roll-Down key | The user cannot page backward through the list; earlier rows require re-searching or a narrower date range. | BR-015 |
| Forward-only date positioning | The list is positioned on Date From; relief records before Date From for the same teacher are not reachable (by design), but there is no way to page back to them without re-entering a different range. | BR-009 |
| Unauthorised rows still listed and selectable | Rows for schools without user access are shown (flagged) and can still be marked I; whether STC732 blocks the detail is Unable to determine from source code. | BR-011, BR-012 |
| Default Date To resolves in the past | The default Date To is built from the system date by a chain of shared date utilities (DAT512 century handling, DATE06 with a 3-month and 6-day difference, DAT507 conversion). In DATE06's source the month-difference loop is commented out (only the 6-day difference is applied), and the next-month value computed in STC773 is never used (dead code). The default Date To therefore resolves to about 5 days BEFORE the system date, so the default From/To range is inverted (To before From) and the first Enter attempt always fails with "Date To must be >= Date From." until the user corrects the dates. The originally intended default rule is Unable to determine from source code. | BR-006, BR-007 |
| No day rollover in default Date From | The default Date From is system date plus 1 day added to the day-of-month without month rollover; on a 31-day month the default can carry day 32, an invalid date that must be corrected by the user. | BR-006 |
| Spelling errors in error messages | "eneter" appears in three error messages (ERR,2/3/4). Cosmetic defect. | V-002, V-003 |
| Unused error message | ERR,4 (class status) is defined but never raised; no class status filter exists on the current screen. | -- |

---

## 12. Considerations for Modernisation

1. **Add Roll-Down paging (or full list paging).** The absence of a backward key is an
   operational annoyance; a modern list should page in both directions or offer a
   scrollable grid.

2. **Clarify and enforce row-level access.** Decide whether rows for unauthorised schools
   should be hidden, read-only, or blockable at the detail level, and make the detail
   program (STC732) enforce the same check independently of the list.

3. **Document or replace status 'V' filtering.** The silent exclusion of a status code
   whose meaning is not visible anywhere in this module is a hidden business rule. Either
   surface the status in the UI with its description or document the exclusion.

4. **Fix the default Date To calculation.** Replace the multi-utility default derivation
   with an explicit, documented rule (for example, a fixed number of days forward from
   Date From) and add month-rollover handling to the Date From default.

5. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller.

6. **Fix the "eneter" typos** in the three error messages.

7. **Replace shared date and table utilities** (DATE10, DAT507, DAT512, DATE06, TBLF03,
   TBLF04, SGM525) with native date handling and a maintained reference-data service.

---

*End of STC773 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773FM.DSPF*
*Business rules traced to local source: STC773.RPG, STC773CL.CLP; interfaces traced to staged SGM551, SGM527, SGM525, STC501, SST508, STCLVT, SGMTRD, MENUPRF, STCMST, SGMCCUL1*
*Document standard: Business View v2 | December 2026*
