# LMS Course Unit Book Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LMS Course
Unit Book Maintenance module (SGM736) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the source does not provide sufficient evidence
to make a definitive claim.

**DDS screen references:** SCRN1 (LMS Course Unit ID + Start Month entry), SCRN2 (book
detail entry and audit trail) -- confirmed from local read of the staged SGM736FM.DSPF.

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

The LMS Course Unit Book Maintenance module allows authorised users to manage the library
of LMS (Learning Management System) Course Unit Books. Each LMS Course Unit Book is
identified by the combination of an LMS Course Unit ID (an 8-character identifier that
must already exist in the LMS Course Unit Master maintained in the LMS Course Unit ID
Maintenance module, S577) and a Start Month (1 to 10). Each book record stores a Book #
(2 characters), a Blue Print (a 40-character layout string), and a status (Active 'A'
or Inactive 'I').

New books are always created with status Active -- the user cannot choose the initial
status. Existing books can be edited (Book #, Blue Print, and status). Books cannot be
deleted; obsolete books are set Inactive.

Every add or change is written to a change log with before and after images, so the
audit trail of who changed what is preserved.

| Property | Value |
|---|---|
| Module Name | LMS Course Unit Book Maintenance |
| Module No | S578 |
| Primary Program | SGM736 |
| Controller | SGM736CL |
| Screen File | SGM736FM |
| DDS Record Formats | SCRN1 (ID + Start Month entry), SCRN2 (detail + audit trail) |
| Primary Database File | SLMCCB -- LMS Course Unit Book (accessed via logical file SLMCCBL1) |
| Related Files | SLMCCT (LMS Course Unit Master, validation + description), SCHUSR (audit names), MENUPRF (user number), MENUCTL (screen header) |
| Business Area | Music School Administration -- LMS Interface |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu under the menu name
"LMS Course Unit Book Maintenance". The exact menu option number is not confirmed from
source code. Access requires a registered School User account with access level 1 or
higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the LMS Course Unit Book Maintenance option |
| 4 | The system silently checks your School User registration and access level (SGM580, minimum level 1, program name 'SGM736') |
| 5 | If authorised, the entry screen (SCRN1) opens |

---

## 3. User Stories

### US-001: Secure Access to LMS Course Unit Book Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open this module,
**so that** the LMS course unit book data is protected from unauthorised changes.

---

### US-002: Find and Browse LMS Course Unit Books

**As a** School Administrator,
**I want to** locate a specific LMS Course Unit Book by typing its LMS Course Unit ID
and Start Month, by searching, or by browsing with the roll keys,
**so that** I can quickly get to the book record I need.

---

### US-003: Create a New LMS Course Unit Book

**As a** School Administrator,
**I want to** create a new LMS Course Unit Book for an existing LMS Course Unit ID and
start month, with a Book # and Blue Print,
**so that** the LMS has a book record for this course unit term.

---

### US-004: Edit an Existing LMS Course Unit Book

**As a** School Administrator,
**I want to** update the Book #, Blue Print, or status of an existing book record,
**so that** the book data stays accurate as courses change.

---

### US-005: Control the Book Status

**As a** School Administrator,
**I want to** set a book Active or Inactive (with the valid values validated against the
shared status reference),
**so that** obsolete books can be retired without being deleted.

---

### US-006: Print the LMS Course Unit Book Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of the LMS Course Unit Book records,
**so that** management can review the book library on paper.

---

Full acceptance criteria for each story are in the User Stories document
(SGM736-User-Stories.md).

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SGM736CL) retrieves the IBM i user profile and calls
SGM580 with the School User group, the user profile, and program name 'SGM736' before
showing any screen. If the check fails (cancel code not 'OK'), the program ends silently
with no message.

**Business Impact:**
- Pass: SCRN1 (LMS Course Unit ID + Start Month entry screen) opens.
- Fail: The program exits silently. The user returns to the calling menu.

Source: SGM736CL lines 16-19 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1.

**Detail:** The access level threshold (&MINLVL) is fixed at 1 in the controller. It
cannot be changed through a configuration screen -- a source code change and recompile
are required.

Source: SGM736CL line 3 (DCL &MINLVL VALUE(1)).

### BR-003: A Book Is Uniquely Identified by LMS Course Unit ID Plus Start Month

**Rule:** The key of the LMS Course Unit Book is the combination of the 8-character LMS
Course Unit ID and the 2-digit Start Month. One book per LMS Course Unit ID per start
month. The two key fields are fixed once the record exists: on the detail screen they
are displayed, not editable, in existing-record mode (the Start Month entry is only
editable in new-record mode, and the LMS Course Unit ID entry is only editable in
new-record mode; the detail-screen Cmd03 search is only offered in new-record mode).

**Business Impact:**
- A second book for the same LMS Course Unit ID + Start Month cannot be created: the
  detail-screen duplicate check rejects it.
- A book cannot be re-keyed to a different start month or course unit: edit and
  recreate instead.

Source: SGM736 -- KLIST KCCB (WLBUSM, WLBMTH) used for all CHAIN/SETLL/SETGT on SLMCCBL1; SCRN2 new-record validation CHAIN SLMCCBL1 found leads to ERR,5 "LMS course unit book already exist."; DSPF SCRN2 shows WLBUSM/WLBMTH positioned (not input) when indicator 51 is off.

### BR-004: The LMS Course Unit ID Must Exist in the LMS Course Unit Master

**Rule:** The LMS Course Unit ID entered on the entry screen (or saved on a new book)
must already exist in the LMS Course Unit Master (SLMCCT) -- the library maintained in
the LMS Course Unit ID Maintenance module (S577). Books cannot be created for unknown
course units.

**Business Impact:**
- Fail: "LMS course unit ID does not exist in LMS Course Unit Master." is shown; the
  user must create the LMS Course Unit ID first in S577.
- The course unit description is displayed read-only on the detail screen, resolved
  from the LMS Course Unit Master.

Source: SGM736 -- CHAIN SLMCCT by WLBUSM (entry path and new-record path) not found leads to ERR,10; SCRN2 load chains SLMCCT and loads SLCDSC into the description display.

### BR-005: Start Month Must Be Between 1 and 10

**Rule:** The Start Month must be a whole number from 1 to 10 inclusive. Months 11 and
12 are not allowed.

**Business Impact:**
- Fail: "Start month must be between 1 and 10." is shown; the user must correct the
  month.
- The limit is a business constraint (not a calendar constraint) hardwired in the
  program; changing it requires a source change.

Source: SGM736 -- WLBMTH IFLT 1 / ORGT 10 checks (entry path, indicator 22; new-record path, indicator 24) leading to ERR,4.

### BR-006: New Records Are Created Only via the Add Rec Key

**Rule:** A new book is started only by pressing Cmd09 (Add Rec) on the entry screen.
Pressing Enter on the entry screen with an LMS Course Unit ID + Start Month that has no
book record yet does not open a new-record screen; it shows an error instead (see the
Known Gaps note on the ERR,2 text mismatch).

**Business Impact:**
- The workflow is explicit: Cmd09 blanks the ID and Start Month and opens the detail
  screen in new-record mode.
- Entering an ID + month without an existing book and pressing Enter shows "LMS course
  unit book already exist." (mismatched text -- shown when the book does NOT exist)
  and the user stays on the entry screen.

Source: SGM736 -- KI (Cmd09) sets indicator 51 (new record), blanks the key fields, and tags GETREC; Enter path CHAIN SLMCCBL1 not found (indicator 99) leads to ERR,2 "LMS course unit book already exist."

### BR-007: Book # Is Mandatory

**Rule:** The Book # (2 characters) must not be blank when saving.

**Business Impact:**
- Fail: Error "Book# must be entered." is shown on SCRN2; the user must supply a Book #.

Source: SGM736 -- WLBBKN IFEQ *BLANKS check leading to ERR,6 (indicator 25).

### BR-008: Blue Print Is Mandatory

**Rule:** The Blue Print (40 characters) must not be blank when saving.

**Business Impact:**
- Fail: Error "Blue print must be entered." is shown on SCRN2; the user must supply a
  Blue Print.

Source: SGM736 -- WLBBPD IFEQ *BLANK check leading to ERR,7 (indicator 26).

### BR-009: Blue Print Cannot Have a Space in Between

**Rule:** The Blue Print must not contain a space that is followed by any non-blank
character (i.e. no internal spaces within the layout string). Trailing spaces at the end
of the entry are accepted.

**Detail:** The program scans the Blue Print for spaces; for each space it looks to the
end of the field -- if a non-blank character exists after the space, the entry is
rejected. The source comment refers to an "email address" (a copy-paste artifact from
another program); the actual check is on the Blue Print field.

**Business Impact:**
- Fail: Error "Blue print cannot have space in between." is shown on SCRN2.

Source: SGM736 CHKSPC subroutine -- SCAN ' ' in WLBBPD; per space, skip following blanks; if a non-blank is found within 40 positions (C2 IFLE 40) the error 9 message is set (indicator 26).

### BR-010: New Books Are Always Created Active

**Rule:** When a new book record is saved, the status is forced to 'A' (Active). The
user does not choose the initial status.

**Business Impact:**
- Every new book starts its life Active; to retire it later, the user must edit the
  record and set status 'I'.

Source: SGM736 -- SCR02: *IN51 IFEQ '1' (new-record mode): MOVEL 'A' WLBSTS before the status validation.

### BR-011: Status Must Be Entered and Must Be a Valid Status on Update

**Rule:** On an existing book, the Status must not be blank and must be a valid value
in the shared status reference table. Per the error message, the expected values are
'A' (Active) or 'I' (Inactive). The status description is displayed read-only next to
the entry.

**Detail:** The user may enter '?' in the field; the system then fills the field with
the first valid status from the reference table. An invalid (non-'?') value is
rejected.

**Business Impact:**
- Fail (blank or invalid): Error "Status  must be 'A'- Active or 'I' - Inactive." is
  shown on SCRN2.
- '?' auto-fills with the first valid value.

Source: SGM736 -- existing-record path: WLBSTS IFEQ *BLANK leads to ERR,8 (indicator 27); WLBSTS IFEQ '?' calls TBLF03 on table 'SZSTSF'; TBLF04 validation (TBLYN not 'Y') leads to ERR,8; description loaded into WLBSTT.

### BR-012: Creation Date Is Not Set on New Records

**Rule:** When a new book is written, the update audit fields (updated date, updated
time, updated by) and the creation time and created-by fields are populated, but the
creation DATE field is not set -- it remains zero from initialisation.

**Business Impact:**
- New books will show a zero/blank creation date while creation time and created by
  are populated. The creation date audit is incomplete.
- This is the same audit gap as in the LMS Course Unit ID Maintenance module (S577) --
  a data-integrity gap in the current implementation.

Source: SGM736 -- INITS2 zeroes SLBCDT, SLBCTI, SLBCID; the WRITER path sets SLBCTI (from the time), SLBCID (from the user number), and SLBUDT, SLBUTI, SLBUID, but SLBCDT is never assigned.

### BR-013: Update Audit Trail Recorded on Every Save

**Rule:** Every time a book is saved, the system records the current date, time, and
the saving user's number. On an existing book the update audit fields are refreshed;
the creation audit fields are preserved.

**Business Impact:**
- The audit trail on SCRN2 (Last Updated By name and number, Last Updated Date, Last
  Updated Time) always reflects the most recent save.
- The "Last Updated By" display name is resolved from the School User Master; if the
  user account no longer exists, only the number is shown.
- The audit section is hidden for new records (only shown in existing-record mode).

Source: SGM736 -- WRITER/UPDATR paths set SLBUDT (WSYSD8), SLBUTI (TTIME), SLBUID (INUSR#); SCRN2 load resolves SLBUID to SCHNAM via CHAIN SCHUSR; DSPF rows 17-18 are conditional on N51 (existing records).

### BR-014: The Saving User Number Comes From the Menu User Preference

**Rule:** The user number recorded in the audit trail is not the IBM i user profile.
It is the 5-digit "user number" looked up from the Menu User Preference file by the IBM
i user ID. If the user ID has no preference record, the number is recorded as zero.

**Business Impact:**
- The audit trail ties to the internal school user numbering, not the system profile
  name.
- A user without a Menu User Preference record will have audit entries with user
  number 0.

Source: SGM736 -- CHAIN MENUPRF by USERID; found (N97): INUSR# = MENUSR, else INUSR# = 0.

### BR-015: Every Add and Change Is Written to a Change Log

**Rule:** Each save writes change log entries through the shared change log writer
(CHG001). For a new book, one entry of type '*ADD  ' is written. For an update, entries
of type '*CHG  ' are written. Each entry carries the file name ('SLMCCB'), the record
key (the LMS Course Unit ID -- the Start Month is not part of the log key), the program
name ('SGM736'), and before/after images built from the book record's own fields (Start
Month, Book #, Status, Blue Print, packed into 40 characters). A terminating '*END'
entry follows each save.

**Detail:** For the ADD entry the image is placed in the before-image position and the
after image is blank (the reverse of the sibling S577 module, which uses the after-image
position). For the CHG entry the before image is built from the record fields as read,
then the fields are overwritten and the after image is rebuilt.

**Business Impact:**
- A before/after audit of LMS Course Unit Book changes is available to whoever reads
  the change log.
- The change log key does not include the Start Month, so log entries for two books of
  the same course unit (different start months) share the same log key.

Source: SGM736 -- PRPLOG/WRTLOG subroutines; CALL CHG001 with LOGFIL 'SLMCCB  ', LOGKEY SLBUSM, LOGFLD '*ADD  '/'*CHG  ', LOGPGM 'SGM736', LBF, LAF; final CALL CHG001 with LOGFIL '*END    '.

### BR-016: Record Lock Protection While the Detail Screen Is Open

**Rule:** The LMS Course Unit Book file is opened for update with the A flag (record
locked while the detail screen is open, same pattern as the sibling S577 module). If
another user has the same book record locked, the program prompts the user (via the
record lock handler DEV500) with the message "Determine who is using LMS course id
before pressing Cmd 05." and offers to return to the entry screen or retry. The lock is
released when the user presses Cmd01 (Return) on the detail screen of an existing
record.

**Business Impact:**
- Two users cannot edit the same LMS Course Unit Book simultaneously.
- The prompt message text is a mismatch (it refers to Cmd 05 / printing) -- a cosmetic
  defect; the underlying behaviour is lock protection on open.

Source: SGM736 -- F-spec SLMCCBL1 (UF E K DISK A); GETREC: CHAIN SLMCCBL1 condition 98 (in use) leads to CALL DEV500 with PGMNAM 'SGM736', FILNAM 'SLMCCB', WRNMSG ERR,3; SCR02 Cmd01: N51 UNLCK SLMCCBL1.

### BR-017: Roll-Up Wraps from Last to First; Roll-Down Wraps from First to Last

**Rule:** On the entry screen, the Roll-Up key pages forward through all book records
and wraps to the first record at the end of the file. The Roll-Down key pages backward
and wraps to the last record at the beginning of the file. The current record's LMS
Course Unit ID and Start Month are loaded into the entry fields.

**Business Impact:**
- Users can browse continuously in both directions without hitting an end-of-file
  error.

Source: SGM736 -- indicator 88 (roll up): READ SLMCCBL1, on EOF (55) SETLL *LOVAL (blank key) and READ; indicator 89 (roll down): READP SLMCCBL1, on BOF (55) SETGT *HIVAL and READP.

### BR-018: Cmd05 Prints via a Batch Job

**Rule:** Pressing Cmd05 (Print File) on the entry screen submits the LMS Course Unit
Book report (SGM737) to run as a background batch job through the shared batch
submission utility (SBMPGM). The user is not blocked.

**Business Impact:**
- The user can continue working immediately; the print runs independently (the SGM737
  report logic is documented in module S585).

Source: SGM736 PRINT subroutine -- CALL SBMPGM PARM('SGM737' PGNAME 10).

### BR-019: Cmd03 Search Popups for Book and Course Unit ID

**Rule:** On the entry screen, Cmd03 opens the LMS Course Unit Book search popup
(SGM735); selecting an entry fills both the LMS Course Unit ID and the Start Month
fields. On the detail screen, Cmd03 (offered only in new-record mode) opens the LMS
Course Unit ID search popup (SGM733); selecting an entry fills the LMS Course Unit ID
field.

**Business Impact:**
- Users who do not remember exact IDs or start months can pick them from a list.
- In existing-record mode the detail-screen Cmd03 key is not offered (the key fields
  cannot be changed -- see BR-003).

Source: SGM736 -- KC on SCRN1: CALL SGM735 with WLBUSM/XLBUSM, WLBMTH/XLBMTH and mode 'X'; KC on SCRN2 (51): CALL SGM733 with WLBUSM/XLBUSM and mode 'X'; DSPF SCRN2 Cmd03 text conditional on 51.

### BR-020: Dates Stored as Plain Numeric in YYYYMMDD Format

**Rule:** Audit dates are stored internally as 8-digit numeric values in year-month-day
order. The detail screen displays the updated date converted to day-month-year format,
and the entry-screen header shows the system date in day-month-year format.

**Business Impact:**
- In a migration or data extract, audit date fields appear as 8-digit numbers unless
  converted.

Source: SGM736 -- DAT507 calls: startup converts SCDATE DMY to YMD (WSYSD8) for storage in SLBUDT; SCRN2 load converts SLBUDT YMD to DMY (VLBUDT) for display.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: LMS Course Unit Book Maintenance] --> B[SGM736CL: SGM580 auth check MINLVL 1]
    B -->|Not authorised| C[Exit silently to menu]
    B -->|Authorised| D[SGM736: load user number, system date, screen header]
    D --> E[SCRN1: enter or search or roll through LMS Course Unit ID and Start Month]
    E --> F{Which key was pressed}
    F -->|Cmd01| G[Exit to menu]
    F -->|Cmd03| H[SGM735 book search popup fills ID and Start Month]
    H --> E
    F -->|Cmd05| I[SBMPGM submits SGM737 batch print]
    I --> E
    F -->|Cmd09 Add Rec| J[Blank ID and Start Month, open SCRN2 in new-record mode]
    F -->|Roll Up or Roll Down| E
    F -->|Enter with existing book| K[Open SCRN2 with record loaded, locked, audit trail shown]
    F -->|Enter with blank ID| L[Error: ID must be entered]
    L --> E
    F -->|Enter with unknown course unit| M[Error: ID does not exist in LMS Course Unit Master]
    M --> E
    F -->|Enter with ID and month without a book| N[Error text: LMS course unit book already exist - use Cmd09 to create]
    N --> E
    F -->|Enter with invalid Start Month| O[Error: Start month must be between 1 and 10]
    O --> E
    J --> P[SCRN2: enter Book number, Blue Print, Start Month, and for new records the course unit ID]
    K --> Q[SCRN2: existing Book number, Blue Print, and Status editable]
    P --> R{Cmd07 Accept}
    Q --> R
    R -->|Validation fails| S[Error shown on SCRN2, stay on screen]
    S --> P
    S --> Q
    R -->|Valid new record| T[Write SLMCCB record, status forced Active, write ADD change log entry]
    R -->|Valid existing record| U[Update SLMCCB record, write CHG change log entries]
    T --> V[Return to SCRN1]
    U --> V
```

1. The user selects LMS Course Unit Book Maintenance from the menu. SGM736CL performs
   the SGM580 School User check (minimum level 1, program 'SGM736') and, if passed,
   calls SGM736.
2. SGM736 chains the system control record for the screen header, looks up the user
   number from the Menu User Preference (zero if not found), gets the current date and
   time, and displays SCRN1.
3. SCRN1 shows the LMS Course Unit ID and Start Month entry. The user can:
   - Cmd01: exit.
   - Cmd03: open the SGM735 book search popup to pick an ID and Start Month.
   - Cmd05: submit the SGM737 print listing to batch.
   - Cmd09: start a new book (ID and Start Month blanked, detail screen opens in
     new-record mode).
   - Roll-Up / Roll-Down: browse all book records (wrapping at both ends).
   - Enter / Cmd07: open the detail screen for an existing book. A blank ID, an ID not
     in the LMS Course Unit Master, an ID + month with no book record, or an invalid
     Start Month produces an error and stays on the entry screen.
4. GETREC chains the book record (with DEV500 lock prompting on contention) and, for a
   found record, loads the fields and resolves the course unit description (SLMCCT),
   the status description (reference table), the formatted updated date, and the
   updated-by user name (School User Master), then displays SCRN2.
5. On SCRN2 the user edits the fields (Cmd03 in new-record mode opens the SGM733 LMS
   Course Unit ID search popup) and presses Cmd07. All validations run in sequence;
   the first failure shows the error and stays on SCRN2.
6. If valid, a new book is written (WRITER, status forced Active) or the existing book
   is updated (UPDATR), the update audit fields are refreshed, change log entries
   (*ADD / *CHG, plus *END) are written via CHG001, and control returns to SCRN1.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | LMS Course Unit ID (Enter/Cmd07) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-002 | SCRN1 | LMS Course Unit ID (Enter/Cmd07) | Must exist in SLMCCT (LMS Course Unit Master) | ERR,10 "LMS course unit ID does not exist in LMS Course Unit Master." |
| V-003 | SCRN1 | LMS Course Unit ID + Start Month (Enter/Cmd07) | A book record must exist | ERR,2 "LMS course unit book already exist." (mismatched text -- shown when the book does NOT exist; use Cmd09 to create) |
| V-004 | SCRN1 | Start Month (Enter/Cmd07) | Must be between 1 and 10 | ERR,4 "Start month must be between 1 and 10." |
| V-005 | SCRN2 | LMS Course Unit ID (new record) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-006 | SCRN2 | LMS Course Unit ID (new record) | Must exist in SLMCCT | ERR,10 "LMS course unit ID does not exist in LMS Course Unit Master." |
| V-007 | SCRN2 | Start Month (new record) | Must be between 1 and 10 | ERR,4 "Start month must be between 1 and 10." |
| V-008 | SCRN2 | LMS Course Unit ID + Start Month (new record) | Must not already exist | ERR,5 "LMS course unit book already exist." |
| V-009 | SCRN2 | Book # | Must not be blank | ERR,6 "Book# must be entered." |
| V-010 | SCRN2 | Blue Print | Must not be blank | ERR,7 "Blue print must be entered." |
| V-011 | SCRN2 | Blue Print | Must not have a space followed by a non-blank character (no internal spaces) | ERR,9 "Blue print cannot have space in between." |
| V-012 | SCRN2 | Status (existing record) | Must not be blank and must be a valid status ('A' or 'I') | ERR,8 "Status  must be 'A'- Active or 'I' - Inactive." |
| V-013 | SCRN2 (existing) | Record lock | Record must not be locked by another user | DEV500 prompt with ERR,3 text; user may return or retry |

---

## 7. Data Entities

### LMS Course Unit Book

**Purpose:** The central data store. Each record is one LMS Course Unit Book,
identified by LMS Course Unit ID + Start Month. Maintained on SCRN2.

| Business Field Name | Description | Rule |
|---|---|---|
| LMS Course Unit ID | 8-character course unit identifier (key part 1) | Mandatory; must exist in the LMS Course Unit Master |
| Start Month | 2-digit start month (key part 2) | Mandatory; between 1 and 10 |
| Book # | 2-character book number | Mandatory |
| Blue Print | 40-character book blue print layout string | Mandatory; no internal spaces |
| Status | 'A' Active / 'I' Inactive (1 character) | Forced 'A' on creation; valid reference value on update |
| Created Date / Time / By | Creation audit (stored as numeric date/time and user number) | Set to zero on new records except creation time and created by -- see Known Gaps |
| Updated Date / Time / By | Update audit (stored as numeric date/time and user number) | Refreshed on every save; name resolved from School User Master on display |

(Physical file: SLMCCB -- LMS Course Unit Book; accessed via logical file SLMCCBL1.
Neither definition is staged.)

### LMS Course Unit

**Purpose:** The LMS Course Unit Master maintained in S577. Read-only in this module:
the entered LMS Course Unit ID must exist (validation) and its description is
displayed on SCRN2.

| Business Field Name | Description |
|---|---|
| LMS Course Unit ID | 8-character unique identifier (key) |
| Description | Course unit description (displayed on SCRN2) |
| (other fields) | Maintained in S577; not used by this module |

(Physical file: SLMCCT -- LMS Course Unit Table)

### School User

**Purpose:** Register of authorised school staff. Used for access control (via SGM580)
and to resolve the "Last Updated By" user number into a display name on SCRN2.

(Physical file: SCHUSR -- School User Master)

### Menu User Preference

**Purpose:** Maps each IBM i user profile to a 5-digit school user number and default
menu settings. The user number is the value recorded in the audit trail.

(Physical file: MENUPRF)

### System Control

**Purpose:** Shared control record providing the screen header (centred system name)
and footer (screen title) text.

(Physical file: MENUCTL)

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SGM736') | Available (BIBASSRC/SCSRC) |
| DATE10 | Retrieve current date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY and vice versa) | Available (BIBASSRC/CTLSRC) |
| SGM735 | LMS Course Unit Book search popup (Cmd03 on SCRN1; returns ID + Start Month) | Staged (sibling module folder) |
| SGM733 | LMS Course Unit ID search popup (Cmd03 on SCRN2, new-record mode only) | Available (staged folder SGM733CL_LMS_Course_Unit_ID_Enquiry) |
| TBLF03 | Reference table lookup (first valid value for '?') | Available (MMSRC) |
| TBLF04 | Reference table validation and description | Available (MMSRC) |
| DEV500 | Record lock handler (prompt when record in use) | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print of SGM737) | Available (BIBASSRC/CTLSRC) |
| CHG001 | Change log writer (ADD/CHG/END entries) | Staged as placeholder only -- behaviour described from the call signature; Unable to determine from source code for internal detail |
| SGM737 | Batch print of LMS Course Unit Book listing (submitted by SBMPGM) | Staged (sibling module S585) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SLMCCB / SLMCCBL1 | SCSRC | Read/Write/Update (locked on edit) | Primary entity; WRITER/UPDATR reference SLMCCB while only SLMCCBL1 is defined in the staged F-specs -- see Known Gaps |
| SLMCCT | SCSRC | Read (chain by LMS Course Unit ID) | LMS Course Unit Master; validation and description display |
| SCHUSR | SCSRC | Read (chain) | Audit name resolution on SCRN2 |
| MENUPRF | CTLSRC | Read (chain) | User number for audit trail |
| MENUCTL | CTLSRC | Read (chain) | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SGM736' from SGM736CL |
| Access level | Hardcoded as 1 in SGM736CL; requires source change to modify |
| Record locking | SLMCCBL1 opened for update with the A flag; record locked while SCRN2 is displayed for an existing record; DEV500 prompt on contention; UNLCK on Cmd01 |
| Delete protection | There is no delete function in this module -- records are only added or updated |
| Audit | Every add/update writes change log entries (CHG001) with before/after images |
| Password storage | The School User Master stores passwords as plain text -- a system-wide security risk, not specific to this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 10 elements, 60 characters
each). The messages below are quoted verbatim from the source, including original
spelling and spacing.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "LMS course unit ID must be entered." | ID blank on SCRN1 Enter/Cmd07 or on SCRN2 new-record save | SCRN1 row 19 / SCRN2 row 21 |
| ERR,2 | "LMS course unit book already exist." | SCRN1 Enter/Cmd07 with an ID + Start Month that has NO book record (mismatched text -- see note) | SCRN1 row 19 |
| ERR,3 | "Determine who is using LMS course id before pressing Cmd 05." | Record is locked by another user (DEV500 prompt text) | DEV500 prompt |
| ERR,4 | "Start month must be between 1 and 10." | Start Month outside 1..10 | SCRN1 row 19 / SCRN2 row 21 |
| ERR,5 | "LMS course unit book already exist." | New record with an ID + Start Month that already exists | SCRN2 row 21 |
| ERR,6 | "Book# must be entered." | Book # blank on save | SCRN2 row 21 |
| ERR,7 | "Blue print must be entered." | Blue Print blank on save | SCRN2 row 21 |
| ERR,8 | "Status  must be 'A'- Active or 'I' - Inactive." | Status blank or invalid on update save | SCRN2 row 21 |
| ERR,9 | "Blue print cannot have space in between." | Blue Print has a space followed by non-blank text | SCRN2 row 21 |
| ERR,10 | "LMS course unit ID does not exist in LMS Course Unit Master." | LMS Course Unit ID not in SLMCCT | SCRN1 row 19 / SCRN2 row 21 |

> **Note:** ERR,2 and ERR,5 carry identical text ("LMS course unit book already
> exist."). ERR,2 is shown on the entry screen when the book does NOT exist (the
> not-found branch), so the text contradicts the situation -- a copied message that was
> never updated. ERR,3 message text refers to Cmd 05 but is used for the record-lock
> prompt -- see BR-016.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Creation date not recorded | New books have a zero creation date (only creation time and created-by are set). Creation date audit is incomplete. Same gap as S577. | BR-012 |
| ERR,2 text mismatch on entry screen | Pressing Enter with an ID + month that has no book shows "LMS course unit book already exist." even though the book does not exist. Confusing, but the workflow (use Cmd09) still works. | BR-006 |
| Lock prompt message mismatch | The record-lock prompt shows a message that refers to Cmd 05 / printing, which is confusing. The behaviour (lock protection) is correct. | BR-016 |
| No delete function | Books can be created and updated but never deleted. Obsolete books must be set Inactive. | -- |
| Change log key omits Start Month | The change log key is the LMS Course Unit ID only; two books of the same course unit (different start months) share the log key. | BR-015 |
| ADD log image in before-image slot | For new books the record image is written to the before-image position and the after image is blank (reversed relative to the sibling S577 module). Any tool consuming the change log must handle both layouts. | BR-015 |
| Start Month limited to 1..10 | Months 11-12 are rejected by hardwired validation; a business need to cover all 12 months requires a code change. | BR-005 |
| User number 0 for unmapped users | Users without a Menu User Preference record get audit entries with user number 0, which cannot be resolved to a name. | BR-014 |
| CHG001 source not available | The change log writer is staged only as a placeholder; its internal behaviour (log file name, retention) cannot be confirmed. | BR-015 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SGM736CL. | BR-002 |
| Shared reference tables required | Status validation depends on the shared reference table utility (TBLF03/TBLF04) and the 'SZSTSF' table partition. If the target environment lacks this, validation will fail. | BR-011 |
| SLMCCB write target not fully confirmed | The staged F-specs define SLMCCBL1 (logical) for update access, while the WRITER/UPDATR operations reference the physical file SLMCCB, which has no F-spec in the staged source. The intended write path and key structure are Unable to determine from source code. | -- |

---

## 12. Considerations for Modernisation

1. **Fix the creation audit.** Populate created date (and created by/time consistently)
   on new books so the audit trail is complete from first save.

2. **Fix the ERR,2 message.** The entry-screen not-found case should say the book does
   not exist (or offer to create it), not "LMS course unit book already exist."

3. **Fix the lock prompt message.** The record-lock prompt should say the record is in
   use by another user, not refer to Cmd 05.

4. **Include the Start Month in the change log key.** The log key currently
   distinguishes books of the same course unit poorly.

5. **Normalise the change log image layout.** The ADD entry puts the image in the
   before-image slot while CHG uses before/after -- pick one convention.

6. **Add a guarded delete or void function.** Currently obsolete books can only be
   deactivated.

7. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller.

8. **Replace shared date and reference-table utilities** (DATE10, DAT507,
   TBLF03/TBLF04, DEV500, CHG001, SBMPGM) with built-in or consolidated services.

9. **Address plain-text password storage in the School User Master.** System-wide risk.

---

*End of SGM736 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736FM.DSPF*
*Business rules traced to local source: SGM736.RPG, SGM736CL.CLP, SGM736FM.DSPF, MENUPRF.pf, SCHUSR.pf*
*Document standard: Business View v2 | December 2026*
