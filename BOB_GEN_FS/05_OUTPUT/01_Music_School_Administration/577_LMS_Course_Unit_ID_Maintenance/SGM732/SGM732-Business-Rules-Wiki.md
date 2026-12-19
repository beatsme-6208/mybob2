# LMS Course Unit ID Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LMS Course
Unit ID Maintenance module (SGM732) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (LMS Course Unit ID entry), SCRN2 (detail entry and audit
trail) -- confirmed from local read of BIBASSRC/SCSRC/SGM732FM.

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

The LMS Course Unit ID Maintenance module allows authorised users to manage the library of
LMS (Learning Management System) Course Unit IDs. Each LMS Course Unit ID is an 8-character
identifier that links a standard Course Unit (from the Course Unit Master) to the LMS. Each
record stores: the ID, a description, the Course Unit it maps to, a short abbreviation, an
LMS Class Type, and a status (Active 'A' or Inactive 'I').

Every add or change is written to a change log with before and after images, so the audit
trail of who changed what is preserved.

A guard prevents a Course Unit ID from being set Inactive while an Active LMS Course Unit
Book record still exists for it -- LMS course unit books that are actively in use must be
deactivated or removed first.

| Property | Value |
|---|---|
| Module Name | LMS Course Unit ID Maintenance |
| Module No | S577 |
| Primary Program | SGM732 |
| Controller | SGM732CL |
| Screen File | SGM732FM |
| DDS Record Formats | SCRN1 (ID entry), SCRN2 (detail + audit) |
| Primary Database File | SLMCCT -- LMS Course Unit Table |
| Related Files | SGMCCU (Course Unit Master, via SGMCCUL1), SLMCCB (LMS Course Unit Book, via SLMCCBL1, guard), SCHUSR (audit names), MENUPRF (user number), MENUCTL (screen header) |
| Business Area | Music School Administration -- LMS Interface |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu under the menu name
"LMS Course Unit ID Maintenance". The exact menu option number is not confirmed from source
code. Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the LMS Course Unit ID Maintenance option |
| 4 | The system silently checks your School User registration and access level (SGM580, minimum level 1, program name 'SGM732') |
| 5 | If authorised, the entry screen (SCRN1) opens |

---

## 3. User Stories

### US-001: Secure Access to LMS Course Unit ID Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open this module,
**so that** the LMS course unit mapping data is protected from unauthorised changes.

---

### US-002: Find and Browse LMS Course Unit IDs

**As a** School Administrator,
**I want to** locate a specific LMS Course Unit ID by typing it, by searching, or by
browsing with the roll keys,
**so that** I can quickly get to the record I need.

---

### US-003: Create a New LMS Course Unit ID

**As a** School Administrator,
**I want to** create a new LMS Course Unit ID mapped to a Course Unit with a description,
abbreviation, class type, and status,
**so that** the LMS can reference this course unit.

---

### US-004: Edit an Existing LMS Course Unit ID

**As a** School Administrator,
**I want to** update the description, Course Unit mapping, abbreviation, class type, or
status of an existing record,
**so that** the mapping stays accurate as courses change.

---

### US-005: Prevent Inactivating a Course Unit That Has Active Books

**As a** School Administrator,
**I want to** be stopped from setting a record Inactive while an Active LMS Course Unit
Book still references it,
**so that** active LMS course unit books are never left pointing at an inactive course
unit.

---

### US-006: Print the LMS Course Unit Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of the LMS Course Unit records,
**so that** management can review the mapping library on paper.

---

Full acceptance criteria for each story are in the User Stories document
(SGM732-User-Stories.md).

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SGM732CL) retrieves the IBM i user profile and calls SGM580
with the School User group, the user profile, and program name 'SGM732' before showing any
screen. If the check fails (cancel code not 'OK'), the program ends silently with no
message.

**Business Impact:**
- Pass: SCRN1 (LMS Course Unit ID entry screen) opens.
- Fail: The program exits silently. The user returns to the calling menu.

Source: SGM732CL lines 16-19 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1.

**Detail:** The access level threshold (&MINLVL) is fixed at 1 in the controller. It
cannot be changed through a configuration screen -- a source code change and recompile are
required.

Source: SGM732CL line 3 (DCL &MINLVL VALUE(1)).

### BR-003: LMS Course Unit ID Is an 8-Character Unique Identifier

**Rule:** The LMS Course Unit ID is an 8-character alphanumeric code. It is the unique
identifier for each record in the LMS Course Unit Table.

**Business Impact:**
- The entry field on SCRN1 (8 characters) enforces the length.
- A duplicate ID cannot be created: attempting to add an ID that already exists is rejected.

Source: SGM732FM SCRN1 WLCNID (8A); SGM732 GETREC/SCR02 validation -- CHAIN SLMCCT found leads to ERR,5 "LMS course ID already exist."

### BR-004: New Records Are Created Only via the Add Rec Key

**Rule:** A new record is started only by pressing Cmd09 (Add Rec) on the entry screen.
Pressing Enter on the entry screen with an ID that does not exist produces an error, not a
new-record prompt.

**Business Impact:**
- The workflow is explicit: Cmd09 blanks the ID and opens the detail screen in new-record mode for the user to type the new ID.
- Entering an unknown ID and pressing Enter shows "LMS course unit ID does not exist."

Source: SGM732 -- KI (Cmd09) sets indicator 51 (new record) and tags GETREC; Enter path CHAIN SLMCCT not found leads to ERR,2.

### BR-005: LMS Course Unit ID Must Not Be Blank

**Rule:** The LMS Course Unit ID cannot be blank on the entry screen (Enter) or on the
detail screen (new record save).

**Business Impact:**
- Fail: Error "LMS course unit ID must be entered." is shown; the user must enter an ID.

Source: SGM732 -- WLCNID IFEQ *BLANK checks (entry path and new-record path) leading to ERR,1.

### BR-006: Description Is Mandatory

**Rule:** The Description field must not be blank when saving.

**Business Impact:**
- Fail: Error "Description must be entered." is shown on SCRN2; the user must supply a description.

Source: SGM732 -- WLCDSC IFEQ *BLANKS check leading to ERR,6.

### BR-007: A Valid Course Unit Must Be Selected

**Rule:** The Course Unit field must not be blank and must refer to an existing Course
Unit in the Course Unit Master. The Course Unit number and description are displayed
read-only next to the entry and are resolved from the Course Unit Master.

**Business Impact:**
- Fail (blank): Error "Course unit code must be entered."
- Fail (not in master): Error "Course unit code is not valid."
- The user can press Cmd03 on the detail screen to open the Course Unit search popup (SGM551) and pick a valid unit.

Source: SGM732 -- WLCUSM blank check (ERR,7); CHAIN SGMCCUL1 not found (ERR,8); KC on SCRN2 calls SGM551 and loads SGUDSC/SGUNUM.

### BR-008: Abbreviation Is Mandatory

**Rule:** The LMS Course Abbreviation must not be blank when saving.

**Business Impact:**
- Fail: Error "LMS course abbreviation must be entered." is shown on SCRN2.

Source: SGM732 -- WLCABM IFEQ *BLANK check leading to ERR,9.

### BR-009: LMS Class Type Must Be Entered and Must Be a Valid Class Type

**Rule:** The LMS Class Type must not be blank and must be a valid value in the shared
reference table for LMS class types. The class type description is displayed read-only
next to the entry.

**Detail:** The user may enter '?' in the field; the system then fills the field with the
first valid class type from the reference table. An invalid (non-'?') value is rejected.

**Business Impact:**
- Fail (blank): Error "LMS Class type must be entered."
- Fail (invalid): Error "LMS Class type is not valid class type."
- '?' auto-fills with the first valid value.

Source: SGM732 -- WLCCTY blank check (ERR,10); WLCCTY IFEQ '?' calls TBLF03 on table 'SLCCTY'; TBLF04 validation (TBLYN not 'Y') leads to ERR,11; description loaded into WLCCTT.

### BR-010: Status Must Be Active or Inactive and Must Be a Valid Status

**Rule:** The Status must not be blank and must be a valid value in the shared status
reference table. Per the error message, the expected values are 'A' (Active) or 'I'
(Inactive). The status description is displayed read-only next to the entry.

**Detail:** The user may enter '?' in the field; the system then fills the field with the
first valid status from the reference table. An invalid (non-'?') value is rejected.

**Business Impact:**
- Fail (blank or invalid): Error "Status  must be 'A'- Active or 'I' - Inactive." is shown on SCRN2.
- '?' auto-fills with the first valid value.

Source: SGM732 -- WLMSTS blank check (ERR,4); WLMSTS IFEQ '?' calls TBLF03 on table 'SZSTSF'; TBLF04 validation (TBLYN not 'Y') leads to ERR,4; description loaded into WLMSTT.

### BR-011: Cannot Set Inactive While an Active LMS Course Unit Book Exists

**Rule:** When the status being saved is 'I' (Inactive), the system scans the LMS Course
Unit Book records for the same LMS Course Unit ID. If any book record has status 'A'
(Active), the save is blocked.

**Business Impact:**
- Fail: Error "Active LMS cours unit book exist, not allow to set inactive." is shown on SCRN2. The user must deactivate or remove the active books first (in the LMS Course Unit Book Maintenance module, S578).
- Pass: The save proceeds with status 'I'.

Source: SGM732 -- WLMSTS IFEQ 'I': SETLL SLMCCBL1 at WLCNID; READE loop; SLBSTS IFEQ 'A' leads to ERR,12.

### BR-012: Creation Date Is Not Set on New Records

**Rule:** When a new record is written, the update audit fields (updated date, updated
time, updated by) and the creation time and created-by fields are populated, but the
creation DATE field is not set -- it remains zero from initialisation.

**Business Impact:**
- New records will show a zero/blank creation date while creation time and created by are populated. The creation date audit is incomplete.
- This is a data-integrity gap in the current implementation.

Source: SGM732 -- INITS2 zeroes SLMCDT, SLMCTI, SLMCID; the WRITER path sets SLMCTI (from the time) and SLMCID (from the user number) plus SLMUDT, SLMUTI, SLMUID, but SLMCDT is never assigned.

### BR-013: Update Audit Trail Recorded on Every Save

**Rule:** Every time a record is saved, the system records the current date, time, and the
saving user's number. On an existing record the update audit fields are refreshed; the
creation audit fields are preserved.

**Business Impact:**
- The audit trail on SCRN2 (Last Updated By name and number, Last Updated Date, Last
  Updated Time) always reflects the most recent save.
- The "Last Updated By" display name is resolved from the School User Master; if the user
  account no longer exists, only the number is shown.

Source: SGM732 -- WRITER/UPDATR paths set SLMUDT (WSYSD8), SLMUTI (TTIME), SLMUID (INUSR#); SCRN2 load resolves SLMUID to SCHNAM via CHAIN SCHUSR.

### BR-014: The Saving User Number Comes From the Menu User Preference

**Rule:** The user number recorded in the audit trail is not the IBM i user profile. It is
the 5-digit "user number" looked up from the Menu User Preference file by the IBM i user
ID. If the user ID has no preference record, the number is recorded as zero.

**Business Impact:**
- The audit trail ties to the internal school user numbering, not the system profile name.
- A user without a Menu User Preference record will have audit entries with user number 0.

Source: SGM732 -- CHAIN MENUPRF by USERID; N97 (found): INUSR# = MENUSR; else INUSR# = 0.

### BR-015: Every Add and Change Is Written to a Change Log

**Rule:** Each save writes change log entries through the shared change log writer
(CHG001). For a new record, one entry of type '*ADD ' is written. For an update, entries
of type '*CHG ' are written. Each entry carries the file name ('SLMCCT'), the record key
(LMS Course Unit ID), the program name ('SGM732'), and before/after images built from the
related Course Unit fields (course unit number, course number, level, class type, short
name, next course unit, certificate type). A terminating '*END' entry follows each save.

**Business Impact:**
- A complete before/after audit of LMS Course Unit ID changes is available to whoever reads the change log.
- The before/after image content is the Course Unit master snapshot, not the LMS record's own fields -- see Known Gaps.

Source: SGM732 -- PRPLOG/WRTLOG subroutines; CALL CHG001 with LOGFIL 'SLMCCT  ', LOGKEY SLCNID, LOGFLD '*ADD '/'*CHG ', LOGPGM 'SGM732', LBF, LAF; final CALL CHG001 with LOGFIL '*END    '.

### BR-016: Record Lock Protection While the Detail Screen Is Open

**Rule:** The LMS Course Unit Table is opened with auto-lock. When the detail screen is
displayed for an existing record, the record is locked. If another user has the same record
locked, the program prompts the user (via the record lock handler DEV500) with the message
"Determine who is using LMS course id before pressing Cmd 05." and offers to return to the
entry screen or retry.

**Business Impact:**
- Two users cannot edit the same LMS Course Unit ID simultaneously.
- The prompt message text is a mismatch (it refers to Cmd 05 / printing) -- a cosmetic defect; the underlying behaviour is lock protection on open.

Source: SGM732 -- F-spec SLMCCT with A (auto-lock); GETREC: CHAIN 98 (in use) leads to CALL DEV500 with WRNMSG ERR,3.

### BR-017: Roll-Up Wraps from Last to First; Roll-Down Wraps from First to Last

**Rule:** On the entry screen, the Roll-Up key pages forward through all records and wraps
to the first record at the end of the file. The Roll-Down key pages backward and wraps to
the last record at the beginning of the file.

**Business Impact:**
- Users can browse continuously in both directions without hitting an end-of-file error.

Source: SGM732 -- indicator 88 (roll up): READ SLMCCT, on EOF (55) SETLL *LOVAL and READ; indicator 89 (roll down): READP SLMCCT, on BOF (55) SETGT *HIVAL and READP.

### BR-018: Cmd05 Prints via a Batch Job

**Rule:** Pressing Cmd05 (Print File) on the entry screen submits the LMS Course Unit
report (SGM734) to run as a background batch job through the shared batch submission
utility (SBMPGM). The user is not blocked.

**Business Impact:**
- The user can continue working immediately; the print runs independently.

Source: SGM732 PRINT subroutine -- CALL SBMPGM PARM('SGM734', PGNAME).

### BR-019: Cmd03 Search Popups for ID and Course Unit

**Rule:** On the entry screen, Cmd03 opens the LMS Course Unit ID search popup (SGM733);
selecting an entry fills the LMS Course Unit ID field. On the detail screen, Cmd03 opens
the Course Unit search popup (SGM551); selecting an entry fills the Course Unit field and
refreshes the displayed course unit number and description.

**Business Impact:**
- Users who do not remember exact IDs or course units can pick them from a list.

Source: SGM732 -- KC on SCRN1: CALL SGM733 with WLCNID and mode 'X'; KC on SCRN2: CALL SGM551, loads XLCUSM into WLCUSM and resolves SGUDSC/SGUNUM.

### BR-020: Dates Stored as Plain Numeric in YYYYMMDD Format

**Rule:** Audit dates are stored internally as 8-digit numeric values in year-month-day
order. The detail screen displays the updated date converted to day-month-year format.

**Business Impact:**
- In a migration or data extract, audit date fields appear as 8-digit numbers unless converted.

Source: SGM732 -- DAT507 calls: startup converts SCDATE DMY to YMD (WSYSD8) for storage; SCRN2 load converts SLMUDT YMD to DMY (VLMUDT) for display.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: LMS Course Unit ID Maintenance] --> B[SGM732CL: SGM580 auth check MINLVL 1]
    B -->|Not authorised| C[Exit silently to menu]
    B -->|Authorised| D[SGM732: load user number, system date, screen header]
    D --> E[SCRN1: enter or search or roll through LMS Course Unit IDs]
    E --> F{Which key was pressed}
    F -->|Cmd01| G[Exit to menu]
    F -->|Cmd03| H[SGM733 search popup fills the ID]
    H --> E
    F -->|Cmd05| I[SBMPGM submits SGM734 batch print]
    I --> E
    F -->|Cmd09 Add Rec| J[Blank ID, open SCRN2 in new-record mode]
    F -->|Roll Up or Roll Down| E
    F -->|Enter with existing ID| K[Open SCRN2 with record loaded, locked, audit trail shown]
    F -->|Enter with blank ID| L[Error: ID must be entered]
    L --> E
    F -->|Enter with unknown ID| M[Error: ID does not exist]
    M --> E
    J --> N[SCRN2: enter description, course unit, abbreviation, class type, status]
    K --> N
    N --> O{Cmd07 Accept}
    O -->|Validation fails| P[Error shown on SCRN2, stay on screen]
    P --> N
    O -->|Valid new record| Q[Write SLMCCT record, write ADD change log entry]
    O -->|Valid existing record| R[Update SLMCCT record, write CHG change log entries]
    R --> S{Status set to Inactive}
    S -->|Active LMS Course Unit Book exists| T[Error: cannot set inactive, stay on screen]
    S -->|No active book| U[Save complete]
    Q --> U
    U --> V[Return to SCRN1]
```

1. The user selects LMS Course Unit ID Maintenance from the menu. SGM732CL performs the
   SGM580 School User check (minimum level 1) and, if passed, calls SGM732.
2. SGM732 looks up the user number from the Menu User Preference, gets the current date
   and time, and reads the screen header.
3. SCRN1 shows the LMS Course Unit ID entry. The user can:
   - Cmd01: exit.
   - Cmd03: open the SGM733 search popup to pick an ID.
   - Cmd05: submit the SGM734 print listing to batch.
   - Cmd09: start a new record (ID blanked, detail screen opens in new mode).
   - Roll-Up / Roll-Down: browse all IDs (wrapping at both ends).
   - Enter: open the detail screen for an existing ID (blank or unknown IDs produce errors).
4. SCRN2 shows the detail: ID, description, course unit (+ number and description),
   abbreviation, LMS class type (+ description), status (+ description), and (for existing
   records) the last updated by / date / time. Cmd03 on SCRN2 opens the SGM551 course unit
   search popup.
5. On Cmd07 (Accept), all validations run in sequence (ID, description, course unit,
   abbreviation, class type, status, then the active-book guard for Inactive status).
6. If valid, the record is written or updated, the change log entries are produced, and
   control returns to SCRN1.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | LMS Course Unit ID (Enter) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-002 | SCRN1 | LMS Course Unit ID (Enter) | Must exist in SLMCCT | ERR,2 "LMS course unit ID does not exist." |
| V-003 | SCRN2 | LMS Course Unit ID (new record) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-004 | SCRN2 | LMS Course Unit ID (new record) | Must not already exist | ERR,5 "LMS course ID already exist." |
| V-005 | SCRN2 | Description | Must not be blank | ERR,6 "Description must be entered." |
| V-006 | SCRN2 | Course Unit | Must not be blank | ERR,7 "Course unit code must be entered." |
| V-007 | SCRN2 | Course Unit | Must exist in Course Unit Master | ERR,8 "Course unit code is not valid." |
| V-008 | SCRN2 | Abbreviation | Must not be blank | ERR,9 "LMS course abbreviation must be entered." |
| V-009 | SCRN2 | LMS Class Type | Must not be blank | ERR,10 "LMS Class type must be entered." |
| V-010 | SCRN2 | LMS Class Type | Must be a valid value in the class type reference table | ERR,11 "LMS Class type is not valid class type." |
| V-011 | SCRN2 | Status | Must not be blank and must be a valid status ('A' or 'I') | ERR,4 "Status  must be 'A'- Active or 'I' - Inactive." |
| V-012 | SCRN2 | Status = 'I' | No Active LMS Course Unit Book may exist for this ID | ERR,12 "Active LMS cours unit book exist, not allow to set inactive." |
| V-013 | SCRN2 (existing) | Record lock | Record must not be locked by another user | DEV500 prompt with ERR,3 text; user may return or retry |

---

## 7. Data Entities

### LMS Course Unit

**Purpose:** The central data store. Each record is one LMS Course Unit ID mapped to a
Course Unit. Maintained on SCRN2.

| Business Field Name | Description | Rule |
|---|---|---|
| LMS Course Unit ID | 8-character unique identifier | Mandatory; entered on SCRN1; must be unique |
| Description | Full description (up to 60 characters) | Mandatory |
| Course Unit | Standard course unit code (8 characters) | Mandatory; must exist in Course Unit Master |
| Abbreviation | Short LMS course abbreviation (8 characters) | Mandatory |
| LMS Class Type | Class type code (10 characters) | Mandatory; must be a valid reference value |
| Status | 'A' Active / 'I' Inactive (1 character) | Mandatory; valid reference value; Inactive blocked if active books exist |
| Created Date / Time / By | Creation audit (stored as numeric date/time and user number) | Set to zero on new records except creation time and created by -- see Known Gaps |
| Updated Date / Time / By | Update audit (stored as numeric date/time and user number) | Refreshed on every save; name resolved from School User Master on display |

(Physical file: SLMCCT -- LMS Course Unit Table)

### Course Unit

**Purpose:** The standard Course Unit Master that the LMS Course Unit ID maps to. Read-only
in this module (chained by course unit code). Provides the displayed course unit number
and description.

| Business Field Name | Description |
|---|---|
| Course Unit | 6-digit course unit number (key) |
| Description | Course unit description (displayed on SCRN2) |
| Short Name | 8-character short name |
| Level, Class Type, Certificate Type | Class attributes shown in the change log before/after image |
| Next Course Unit | Link to the next course unit in the sequence |

(Physical file: SGMCCU -- Course Unit Master; accessed via logical file SGMCCUL1)

### LMS Course Unit Book

**Purpose:** LMS course unit book records. Read-only in this module, used as a guard: an
Active book for the same LMS Course Unit ID blocks setting the record Inactive.

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | Links the book to its course unit ID |
| Book Status | 'A' Active blocks inactivation of the parent record |

(Physical file: SLMCCB, accessed via logical file SLMCCBL1 -- physical definition not staged)

### School User

**Purpose:** Register of authorised school staff. Used for access control (via SGM580) and
to resolve the "Last Updated By" user number into a display name on SCRN2.

(Physical file: SCHUSR -- School User Master)

### Menu User Preference

**Purpose:** Maps each IBM i user profile to a 5-digit school user number and default menu
settings. The user number is the value recorded in the audit trail.

(Physical file: MENUPRF)

### System Control

**Purpose:** Shared control record providing the screen header (centred system name) and
footer (screen title) text.

(Physical file: MENUCTL)

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SGM732') | Available (BIBASSRC/SCSRC) |
| DATE10 | Retrieve current date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (BIBASSRC/CTLSRC) |
| SGM733 | LMS Course Unit ID search popup (Cmd03 on SCRN1) | Available (staged folder SGM733CL_LMS_Course_Unit_ID_Enquiry) |
| SGM551 | Course Unit search popup (Cmd03 on SCRN2) | Available (staged folder SGM551_Course_Unit_Search) |
| TBLF03 | Reference table lookup (first valid value for '?') | Available (MMSRC) |
| TBLF04 | Reference table validation and description | Available (MMSRC) |
| DEV500 | Record lock handler (prompt when record in use) | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print of SGM734) | Available (BIBASSRC/CTLSRC) |
| CHG001 | Change log writer (ADD/CHG/END entries) | Staged as placeholder only -- behaviour described from the call signature; Unable to determine from source code for internal detail |
| SGM734 | Batch print of LMS Course Unit listing (submitted by SBMPGM) | Available (staged folder SGM734_Print_LMS_Course_Unit_List) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SLMCCT | SCSRC | Read/Write/Update (auto-lock) | Primary entity; locked while SCRN2 is displayed |
| SGMCCU / SGMCCUL1 | SCSRC | Read (chain by course unit) | Course Unit Master; logical file keyed by short name |
| SLMCCB / SLMCCBL1 | SCSRC | Read (SETLL/READE guard) | LMS Course Unit Book; guard for Inactive status |
| SCHUSR | SCSRC | Read (chain) | Audit name resolution on SCRN2 |
| MENUPRF | CTLSRC | Read (chain) | User number for audit trail |
| MENUCTL | CTLSRC | Read (chain) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SGM732' from SGM732CL |
| Access level | Hardcoded as 1 in SGM732CL; requires source change to modify |
| Record locking | SLMCCT opened with auto-lock; record locked while SCRN2 is displayed for an existing record; DEV500 prompt on contention |
| Delete protection | There is no delete function in this module -- records are only added or updated |
| Audit | Every add/update writes change log entries (CHG001) with before/after images |
| Password storage | The School User Master stores passwords as plain text -- a system-wide security risk, not specific to this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 12 elements, 60 characters
each). The messages below are quoted verbatim from the source, including original
spelling and spacing.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "LMS course unit ID must be entered." | ID blank on SCRN1 Enter or on SCRN2 new-record save | SCRN1 row 19 / SCRN2 row 21 |
| ERR,2 | "LMS course unit ID does not exist." | Enter on SCRN1 with an ID not in SLMCCT | SCRN1 row 19 |
| ERR,3 | "Determine who is using LMS course id before pressing Cmd 05." | Record is locked by another user (DEV500 prompt text) | DEV500 prompt |
| ERR,4 | "Status  must be 'A'- Active or 'I' - Inactive." | Status blank or invalid | SCRN2 row 21 |
| ERR,5 | "LMS course ID already exist." | New record with an ID that already exists | SCRN2 row 21 |
| ERR,6 | "Description must be entered." | Description blank on save | SCRN2 row 21 |
| ERR,7 | "Course unit code must be entered." | Course Unit blank on save | SCRN2 row 21 |
| ERR,8 | "Course unit code is not valid." | Course Unit not in Course Unit Master | SCRN2 row 21 |
| ERR,9 | "LMS course abbreviation must be entered." | Abbreviation blank on save | SCRN2 row 21 |
| ERR,10 | "LMS Class type must be entered." | LMS Class Type blank on save | SCRN2 row 21 |
| ERR,11 | "LMS Class type is not valid class type." | LMS Class Type not a valid reference value | SCRN2 row 21 |
| ERR,12 | "Active LMS cours unit book exist, not allow to set inactive." | Saving status 'I' while an Active LMS Course Unit Book exists for this ID | SCRN2 row 21 |

> **Note:** ERR,12 contains spelling errors ("cours unit", "exist" instead of "exists").
> Preserved verbatim as it appears in the source code and the running system.
> ERR,3 message text refers to Cmd 05 but is used for the record-lock prompt -- see BR-016.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Creation date not recorded | New records have a zero creation date (only creation time and created-by are set). Creation date audit is incomplete. | BR-012 |
| Change log image is the Course Unit snapshot | The before/after images written to the change log are built from the Course Unit master fields (number, course number, level, class type, short name, next unit, certificate type), not from the LMS record's own fields (description, abbreviation, status). The log does not capture changes to the LMS-specific fields. | BR-015 |
| Lock prompt message mismatch | The record-lock prompt shows a message that refers to Cmd 05 / printing, which is confusing. The behaviour (lock protection) is correct. | BR-016 |
| No delete function | Records can be created and updated but never deleted. Obsolete LMS Course Unit IDs must be set Inactive instead. | -- |
| Inactive guard checks books only | The guard only covers LMS Course Unit Book records with status 'A'. Other references to the LMS Course Unit ID (if any) are not checked. | BR-011 |
| Spelling errors in error messages | ERR,12 has "cours unit" and "exist". Cosmetic defects. | BR-011 |
| User number 0 for unmapped users | Users without a Menu User Preference record get audit entries with user number 0, which cannot be resolved to a name. | BR-014 |
| CHG001 source not available | The change log writer is staged only as a placeholder; its internal behaviour (log file name, retention) cannot be confirmed. | BR-015 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SGM732CL. | BR-002 |
| Shared reference tables required | Class type and status validation depends on the shared reference table utility (TBLF03/TBLF04) and the 'SLCCTY' / 'SZSTSF' table partitions. If the target environment lacks these, validation will fail. | BR-009, BR-010 |

---

## 12. Considerations for Modernisation

1. **Fix the creation audit.** Populate created date (and created by/time consistently) on
   new records so the audit trail is complete from first save.

2. **Log the LMS record's own fields.** The change log before/after image should capture
   the LMS Course Unit fields that actually change (description, course unit,
   abbreviation, class type, status), not only the Course Unit master snapshot.

3. **Fix the lock prompt message.** The record-lock prompt should say the record is in use
   by another user, not refer to Cmd 05.

4. **Fix the spelling in ERR,12.** "Active LMS cours unit book exist" should read "Active
   LMS course unit book exists".

5. **Add a delete or void function (with a full referential guard).** Currently obsolete
   records can only be deactivated, and the deactivation guard checks books only. A guarded
   void/delete covering all references would be cleaner.

6. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller.

7. **Replace shared date and reference-table utilities** (DATE10, DAT507, TBLF03/TBLF04,
   DEV500, CHG001, SBMPGM) with built-in or consolidated services.

8. **Address plain-text password storage in the School User Master.** System-wide risk.

---

*End of SGM732 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732FM.dspf*
*Business rules traced to local source: SGM732.rpg, SGM732CL.clp, SGM732FM.dspf, SGMCCU.pf, MENUPRF.pf, SCHUSR.pf*
*Document standard: Business View v2 | December 2026*
