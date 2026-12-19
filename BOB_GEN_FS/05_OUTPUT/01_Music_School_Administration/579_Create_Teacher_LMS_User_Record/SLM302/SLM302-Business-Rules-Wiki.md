# Create Teacher LMS User Record
## Business Rules Wiki (Business View)

> **Module:** Create Teacher LMS User Record (SLM302)
> **System:** Yamaha Music (Asia) AS/400
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## 1. About This Document

This wiki explains, in plain business language, the rules that govern how a
Teacher LMS User record is created in the Music School Administration system. It
is written for business owners, testers, and migration analysts; technical field
names appear only where they help locate a rule in the source.

All rules below are confirmed from the staged source of SLM302 (see the
provenance lines at the end of this document). Where a rule could not be
confirmed, the text says "Unable to determine from source code."

---

## 2. Table of Contents

1. About This Document
2. Table of Contents
3. Module Overview
4. How to Access the Module
5. User Story Summaries
6. Business Rules
7. Process Flow
8. Validation Rules
9. Data Entities
10. External Interfaces
11. Security
12. Error Messages (verbatim)
13. Known Gaps and Business Risks
14. Considerations for Modernisation

---

## 3. Module Overview

The Create Teacher LMS User Record module takes an existing teacher from the
Teacher Master and creates, for that teacher, a user record in the LMS User file
-- the library of user records handed to the Learning Management System. The
teacher's LMS email is taken from the teacher's active entry in the school LMS
file. The module is creation-only: it cannot edit, correct, or cancel records it
creates. A confirmation screen shows the teacher's details (name, email, join
date, SIS ID, LMS email) before the user commits the creation.

The program was written by TAYLH and last modified on 22 JUL 2025; the staged
source also carries an 08/05/2026 change ("Chk active LMS email exit then allow
create") that replaced the old "use the teacher master email" logic with the
"teacher must have an active LMS email in the school LMS file" logic and added
duplicate checks on both the teacher number and the LMS email.

---

## 4. How to Access the Module

The staged entry point for this module is the RPG program SLM302 directly. No CL
controller (CLP) is staged for this module, and no authentication program call
(SGM580, GETUSR, or any other) exists in the staged entry point. Access to this
module is therefore enforced by the calling menu and by IBM i object authority,
not by an in-program check. The exact menu that calls SLM302 is Unable to
determine from source code (no menu definition is staged).

---

## 5. User Story Summaries

| Story | Title |
|---|---|
| US-001 | Controlled access to the module |
| US-002 | Find and identify the teacher |
| US-003 | Review the teacher's LMS details before creation |
| US-004 | Create the Teacher LMS User record |
| US-005 | Prevent duplicate Teacher LMS User records |

---

## 6. Business Rules

### BR-001: No In-Program Authentication
The staged entry point (SLM302) makes no call to any authentication program.
There is no SGM580, no GETUSR, and no CL controller staged for this module. Who
may run the module is controlled by the calling menu and by IBM i object
authority on the program and its files.
Source: SLM302.RPG -- no CALL to any auth program; no CLP staged in
01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\.

### BR-002: Teacher Number Is Required
A teacher number must be entered (directly or via the Cmd02 search) before a
record can be created. A blank/zero teacher number is rejected.
Fail: "Teacher number cannot be zero."
Source: SLM302.RPG -- WTCNUM IFEQ 0 leads to ERR,1.

### BR-003: The Teacher Must Exist in the Teacher Master
The entered teacher number must exist in the Teacher Master (STCMST). Unknown
teacher numbers are rejected and the teacher is never loaded.
Fail: "Teacher number not valid."
Source: SLM302.RPG -- CHAIN STCMST by WTCNUM, not-found (92) leads to ERR,2.

### BR-004: The Teacher Must Have an Email Address
The teacher's email address in the Teacher Master (STEMIL) must not be blank.
The address is displayed on the confirmation screen but, in the current version,
is not the address stored on the LMS User record (see BR-012).
Fail: "Teacher does not have email address."
Source: SLM302.RPG -- STEMIL IFEQ *BLANK leads to ERR,4.

### BR-005: A Quit Teacher Cannot Be Created
If the teacher has a quit date in the Teacher Master (STQDAT is not zero), no
LMS User record can be created for that teacher.
Fail: "Teacher already quited."
Source: SLM302.RPG -- STQDAT IFNE 0 leads to ERR,5.

### BR-006: The Teacher Must Have an Active LMS Email in the School LMS File
The teacher must have at least one entry with status 'A' (active) in the school
LMS file (STCMSL) for their teacher number; the email of the first such entry is
used as the LMS email for the new record. If the teacher has no active entry,
creation is blocked. (This check was added by the 08/05/2026 change; before it,
the teacher master email was used and only the duplicate check existed.)
Fail: "Teacher LMS email not found in school system."
Source: SLM302.RPG -- SETLL/READ STCMSL by WTCNUM; loop stops at the first
record with SLTSTS = 'A' (MOVEL SLTEML WLSEML); if none found (indicator 11)
leads to ERR,8.

### BR-007: One Active "ADD" Record per Teacher
A Teacher LMS User record is created only if no existing LMS User record with
status 'ADD' and a blank reset field exists for the same teacher number and user
type 'Teacher'. (A record in another status, or with a reset value, does not
block creation.)
Fail: "Teacher LMS user alreay created."
Source: SLM302.RPG CRTLUS -- SETLL/READ SLCLUSL2 by (teacher number, 'Teacher');
SLSRST = *BLANK and SLSSTS = 'ADD' leads to ERR,6.

### BR-008: The LMS Email Must Not Already Be in Use
The teacher's active LMS email must not already appear on an existing LMS User
record with status 'ADD' and a blank reset field.
Fail: "LMS email already exist in LMS user record."
Source: SLM302.RPG CRTLUS -- SETLL/READ SLCLUSL1 by the LMS email (WLSEML);
SLSSTS = 'ADD' and SLSRST = *BLANK leads to ERR,7.

### BR-009: The Created Record Is a New "ADD" Record
The created LMS User record is always written with status 'ADD', a blank reset
field, and a blank transaction code. The user type is set to 'Teacher'. The
sequence number is the last sequence number found in the LMS User file at
program start, plus 1 (or 1 if the file is empty). The creation date is set to
the NEXT day (not the creation day) and the creation time to the current time.
Source: SLM302.RPG -- startup: XSEQ = *HIVAL, SETGT/READP SLCLUS, WSEQ = SLSSEQ
+ 1 (or 1); CRTLUS: SLSSTS = 'ADD', SLSRST/SLSTXC blank, SLSSEQ = WSEQ,
SLSCDT = WNXTDT (NXTDAT = today + 1 day), SLSCTI = TTIME.

### BR-010: The SIS ID Is Built From a Fixed Prefix and the Teacher Number
The SIS ID stored on the LMS User record is the fixed prefix "SGP-T" followed by
the teacher number zero-padded to 5 digits (for example, SGP-T00042).
Source: SLM302.RPG -- MOVEL 'SGP-T' WLSSID; CAT WLLTCH (5,0 copy of WTCNUM).

### BR-011: The Teacher's Name Is Stored in Three Forms
The first name (STFNAM) is stored as the given name, the last name (STLNAM) as
the last name, and the full name (first + last + other, concatenated) as the
surname field on the LMS User record. The combined display name on the screens
is built by the shared name builder SST508 from the first, last, and other name
fields.
Source: SLM302.RPG -- CALL SST508 (STFNAM, STLNAM, STONAM -> WTCNAM); CRTLUS:
SLSFNM = STFNAM, SLSLNM = STLNAM, SLSSNM = STFNAM + STLNAM:1 + STONAM:1.

### BR-012: The LMS Email Comes From the School LMS File, Not the Teacher Master
In the current (08/05/2026) version the LMS email stored on the record (SLSEML)
is the teacher's active LMS email from the school LMS file (STCMSL), not the
teacher master email (STEMIL). The teacher master email is still validated as
non-blank (BR-004) and shown on the confirmation screen, but its old assignment
to the record's login field (SLSLOG) is commented out in the staged source. A
replacement staged line assigns the same active LMS email to SLSLOG; the staging
prefix on that line is ambiguous, so the exact value written to the login field
(SLSLOG) is Unable to determine from source code -- it is either the active LMS
email or blank.
Source: SLM302.RPG -- line 08056: MOVEL WLSEML SLSEML (live); original
"MOVEL STEMIL SLSLOG" commented out; replacement staged line "MOVEL WLSEML
SLSLOG" carries an ambiguous staging prefix.

### BR-013: Creation Is Confirmed With a Message on the Entry Screen
After a successful creation, the user returns to the entry screen where the
message "Teacher LMS record created successfully." is displayed on the message
line. The teacher number field is NOT cleared, so pressing Accept again with the
same number will be blocked by the duplicate check (BR-007).
Source: SLM302.RPG -- indicator 01 set by CRTLUS; MOVEL ERR,3 ERROR; GOTO START
(SCRN1); WTCNUM is not reset.

### BR-014: Creation Only -- No Edit, Cancel, or Void
This module only creates LMS User records. It never updates, resets, or deletes
an existing record, and there is no user-accessible way to undo a creation from
this screen. (The reset and transaction code fields exist on the record but are
only ever written blank by this program.)
Source: SLM302.RPG -- only operation on SLCLUS is WRITER of a new record.

### BR-015: The LMS User File Is Opened for Update With the A Flag
The LMS User physical file is opened for update, keyed, with the A flag, so
record-level locking applies to the file access used by this program.
Source: SLM302.RPG -- F SLCLUS (UF E K DISK A).

### BR-016: Screen Header Text Comes From the System Control Record
Both screens display the centred system name and the control line from the
System Control file (MENUCTL), chained once at program start. If the control
record is missing, the header simply displays blank (the not-found indicator is
set but not tested).
Source: SLM302.RPG -- OPEN/CHAIN/CLOSE MENUCTL at startup; CHAIN not-found
indicator 99 never tested.

### BR-017: Dates Are Displayed as Day-Month-Year
The screen header date is the current system date (fetched with century by
DAT508) edited as day/month/year. The teacher's join date is stored in the
Teacher Master as year-month-day and converted to day-month-year for display on
the confirmation screen.
Source: SLM302.RPG -- CALL DAT508 (SCDATE); CALL DAT507 (STJDAT YMD -> WTCJDT
DMY).

### BR-018: Cmd02 Opens the Teacher Number Search Popup
On the entry screen, Cmd02 opens the shared teacher number search popup
(STC501). If the user selects a teacher, the teacher number is loaded into the
entry field and the screen re-displays; if nothing is selected, the entry screen
is simply re-displayed. The popup may be re-opened repeatedly while Cmd02 is
pressed.
Source: SLM302.RPG -- KB loop: CALL STC501 PARM QTCNUM; if QTCNUM is not 0,
WTCNUM = QTCNUM; GOTO START.

---

## 7. Process Flow

### 7.1 Flow Diagram

> **Figure: Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Calling menu starts SLM302 - no in-program auth] --> B[Start: load system date and time, next day date, last LMS user sequence number]
    B --> C[SCRN1: enter or search Teacher Number]
    C --> D{Which key was pressed}
    D -->|Cmd01 Return| E[End - return to menu]
    D -->|Cmd02 Search| F[STC501 teacher search popup fills Teacher Number]
    F --> C
    D -->|Any other key including Cmd07| G{Teacher Number is zero}
    G -->|Yes| H[Error: Teacher number cannot be zero]
    H --> C
    G -->|No| I{Teacher exists in Teacher Master}
    I -->|No| J[Error: Teacher number not valid]
    J --> C
    I -->|Yes| K[Build full name, take master email, find first active LMS email in school LMS file]
    K --> L{Active LMS email found}
    L -->|No| M[Error: Teacher LMS email not found in school system]
    M --> C
    L -->|Yes| N{Teacher has a quit date}
    N -->|Yes| O[Error: Teacher already quited]
    O --> C
    N -->|No| P{Teacher master email blank}
    P -->|Yes| Q[Error: Teacher does not have email address]
    Q --> C
    P -->|No| R{Cmd07 Accept pressed}
    R -->|No - plain Enter| C
    R -->|Yes| S[SCRN2: confirmation screen with name, email, join date, SIS ID, LMS email]
    S --> T{Key on SCRN2}
    T -->|Cmd01| C
    T -->|Cmd07 Create| U{Duplicate checks}
    U -->|Existing ADD record for this teacher| V[Error: Teacher LMS user alreay created]
    V --> S
    U -->|Email already in use by an ADD record| W[Error: LMS email already exist in LMS user record]
    W --> S
    U -->|No conflict| X[Write new LMS User record: type Teacher, status ADD, next sequence, creation date = next day]
    X --> Y[Return to SCRN1 with message: Teacher LMS record created successfully]
```

### 7.2 Numbered Narrative

1. The calling menu starts SLM302. There is no in-program authentication (see
   BR-001).
2. At start the program loads the system control header (MENUCTL), the current
   date (DAT508) and time, computes the next day's date (NXTDAT), and determines
   the next LMS User sequence number (last SLSSEQ + 1, or 1 if the file is
   empty).
3. SCRN1 shows the Teacher Number entry field (and the resolved teacher name and
   email once a valid number is present). Cmd01 ends the program. Cmd02 opens
   the STC501 teacher search popup.
4. On any other key press (Enter or Cmd07), the teacher is validated in
   sequence: number not zero, number exists in the Teacher Master, the teacher
   has an active LMS email in the school LMS file, the teacher has no quit date,
   and the teacher master email is not blank. Any failure displays the matching
   error and re-displays SCRN1.
5. If Cmd07 (Accept) was the key pressed and all validations pass, SCRN2 is
   shown: teacher number, full name, teacher email (green), join date, SIS ID
   (pink), and the LMS email that will be used (pink). Cmd01 returns to SCRN1.
6. On SCRN2, Cmd07 runs the duplicate checks: no existing 'ADD' record for this
   teacher number + type 'Teacher' (BR-007) and no existing 'ADD' record using
   this LMS email (BR-008). A conflict displays the error on SCRN2 and stays on
   the screen.
7. If there is no conflict, a new LMS User record is written (BR-009 to BR-012)
   and control returns to SCRN1, where the success message is displayed
   (BR-013). The teacher number is not cleared.

---

## 8. Validation Rules

| ID | Screen | What is Checked | Error Shown |
|---|---|---|---|
| V-001 | SCRN1 | Teacher Number not zero | "Teacher number cannot be zero." |
| V-002 | SCRN1 | Teacher Number exists in the Teacher Master | "Teacher number not valid." |
| V-003 | SCRN1 | Teacher has an active (status 'A') LMS email in the school LMS file | "Teacher LMS email not found in school system." |
| V-004 | SCRN1 | Teacher has no quit date in the Teacher Master | "Teacher already quited." |
| V-005 | SCRN1 | Teacher master email not blank | "Teacher does not have email address." |
| V-006 | SCRN2 | No existing LMS User record with status 'ADD' and blank reset for this teacher number + type 'Teacher' | "Teacher LMS user alreay created." |
| V-007 | SCRN2 | No existing LMS User record with status 'ADD' and blank reset using this LMS email | "LMS email already exist in LMS user record." |

---

## 9. Data Entities

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Master | STCMST | Teacher Number | Source of name, email, join date, quit date; validation |
| Teacher LMS Email (school LMS file) | STCMSL | Teacher Number (multiple records per teacher) | Source of the active LMS email used on the new record |
| LMS User | SLCLUS (logicals SLCLUSL1 by email, SLCLUSL2 by user number + type) | Sequence number (SLSSEQ) | Target -- new record created; also searched for duplicates |
| System Control | MENUCTL | (single control record) | Screen header text |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher number search popup (Cmd02) | Not found (not staged) |
| SST508 | Full-name builder (first + last + other) | Not found (not staged) |
| DAT508 | Current system date with century | Not found (not staged; shared date utility) |
| DAT507 | Date format conversion (YMD and DMY) | Available (CTLSRC) |
| DAT505 | Date add/convert (used by NXTDAT) | Not found (not staged; shared date utility) |
| DATCHG | Date format change (used by NXTDAT) | Not found (not staged; shared date utility) |
| DATE02 | Date difference/add (used by NXTDAT) | Not found (not staged; shared date utility) |
| STCMST | Teacher Master | Not found (definition not staged; usage confirmed) |
| STCMSL | School LMS file per teacher | Not found (definition not staged; usage confirmed) |
| SLCLUS / SLCLUSL1 / SLCLUSL2 | LMS User file and logicals | Not found (definitions not staged; usage confirmed) |
| MENUCTL | System Control | Available (CTLSRC) |

---

## 11. Security

- No in-program authentication: the staged entry point makes no auth call;
  access is controlled by the calling menu and IBM i object authority (BR-001).
- The LMS User file is opened for update with the A flag (BR-015).
- There is no delete or edit function in this module (BR-014), so records
  created here cannot be altered from this screen.
- The job name and user ID are captured into program data structures at start
  (QJOBN, QUSER) but are not used anywhere in the visible code.
- No audit "created by" field is written on the LMS User record; only the
  creation date (next day) and creation time are recorded.

---

## 12. Error Messages (verbatim)

The following messages are quoted exactly as they appear in the staged source,
including original spelling:

| No | Message |
|---|---|
| 01 | Teacher number cannot be zero. |
| 02 | Teacher number not valid. |
| 03 | Teacher LMS record created successfully. |
| 04 | Teacher does not have email address. |
| 05 | Teacher already quited. |
| 06 | Teacher LMS user alreay created. |
| 07 | LMS email already exist in LMS user record. |
| 08 | Teacher LMS email not found in school system. |

The error table is declared with 10 slots; slots 9 and 10 carry no message text.
Message 03 is a success message displayed on the same message line as errors.

---

## 13. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| No in-program access check | Access relies entirely on the calling menu and IBM i object authority. Any user with program authority can run it. |
| No way to undo a creation | Records are creation-only. A mistaken creation cannot be edited or cancelled from this module; it can only be handled by another (unstaged) process or a direct file update. |
| Creation date is the next day | The record's creation date is set to the day after the actual creation, which skews reporting that filters on creation date. |
| No created-by audit | The record stores creation date and time but no user identity; who created a record cannot be determined from the record itself. |
| Login field (SLSLOG) value ambiguous | The staging of the 08/05/2026 change leaves the exact value written to the LMS login field uncertain (active LMS email or blank); it must be confirmed on the live system. |
| Duplicate check ignores reset records | A teacher whose previous record has a reset value (or non-ADD status) can be created again, producing a second ADD record. |
| Sequence number is not unique-safe | The next sequence number is computed once at program start from the last record in the file; two sessions started before either commits can compute the same number. |
| Success message uses the error line | "Teacher LMS record created successfully." is displayed on the red error line, which can be mistaken for a failure. |
| Teacher number not cleared after success | Re-pressing Accept after a success re-runs the flow for the same teacher and shows the duplicate error; the user must enter a new number. |
| Commented-out legacy check | The original in-create duplicate/email check (chain Teacher Master + email blank check) is still present in the source as commented lines; the effective checks are the two logical-file searches. |
| Shared date utilities not staged | DAT508, DAT505, DATCHG, DATE02 are not staged; the exact next-day algorithm of NXTDAT cannot be fully verified (the subroutine name and comment state "Get Next Day Date"). |

---

## 14. Considerations for Modernisation

1. **Add an authentication gate** (or confirm the calling menu enforces one) so
   access is explicit and auditable.
2. **Set the creation date to the actual creation day** and add a created-by
   field so records are fully auditable.
3. **Provide a guarded cancel/void** for mistaken creations instead of direct
   file edits.
4. **Make the duplicate check consider reset records explicitly** (decide the
   business policy: block, warn, or re-use).
5. **Generate the sequence number at write time** (or use the database's own
   uniqueness) to avoid collisions between concurrent sessions.
6. **Display the success message on a success line**, not the red error line.
7. **Clear the teacher number after a successful creation** so the next teacher
   can be entered cleanly.
8. **Consolidate the five shared date utilities** (DAT508, DAT507, DAT505,
   DATCHG, DATE02) into a single built-in date service.

---

*End of SLM302 Business Rules Wiki -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\SLM302.RPG, SLM302FM.DSPF*
*No CLP staged for this module; no auth program call exists in the staged entry point.*
