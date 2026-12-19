# Create Staff LMS User Record
## Business Rules Wiki (Business View)

> **Module:** Create Staff LMS User Record (SLM303)
> **System:** Yamaha Music (Asia) AS/400
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

---

## 1. About This Document

This wiki explains, in plain business language, the rules that govern how a
Staff (HQ) LMS User record is created in the Music School Administration
system. It is written for business owners, testers, and migration analysts;
technical field names appear only where they help locate a rule in the source.

All rules below are confirmed from the staged source of SLM303 (see the
provenance lines at the end of this document). Where a rule could not be
confirmed, the text says "Unable to determine from source code."

This module is the staff-side sibling of S579 (SLM302, Create Teacher LMS User
Record). Both write into the same LMS User file (SLCLUS), with different user
types ('Teacher' and 'HQ').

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

The Create Staff LMS User Record module takes an existing staff member from the
staff master (SYSEMPL2) and creates, for that staff member, a user record in
the LMS User file with user type 'HQ'. The staff member's email address in the
staff master is used directly as the LMS email (and the LMS login) on the new
record. The module is creation-only: it cannot edit, correct, or cancel
records it creates. A confirmation screen shows the staff member's details
(name, email, join date, SIS ID, LMS email) before the user commits the
creation.

The program was written by TAYLH and last modified on 28 Aug 2026 (no change
log entries are listed in the header; the screen definition was generated on
31 Aug 2026). Unlike the teacher module (SLM302), this module has no search
popup key and no separate school LMS file: the staff master email is the LMS
email.

---

## 4. How to Access the Module

The staged entry point for this module is the RPG program SLM303 directly. No CL
controller (CLP) is staged for this module, and no authentication program call
(SGM580, GETUSR, or any other) exists in the staged entry point. Access to this
module is therefore enforced by the calling menu and by IBM i object authority,
not by an in-program check. The exact menu that calls SLM303 is Unable to
determine from source code (no menu definition is staged).

---

## 5. User Story Summaries

| Story | Title |
|---|---|
| US-001 | Controlled access to the module |
| US-002 | Find and identify the staff member |
| US-003 | Review the staff member's LMS details before creation |
| US-004 | Create the Staff (HQ) LMS User record |
| US-005 | Prevent duplicate Staff LMS User records |

---

## 6. Business Rules

### BR-001: No In-Program Authentication
The staged entry point (SLM303) makes no call to any authentication program.
There is no SGM580, no GETUSR, and no CL controller staged for this module. Who
may run the module is controlled by the calling menu and by IBM i object
authority on the program and its files.
Source: SLM303.RPG -- no CALL to any auth program; no CLP staged in
01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\.

### BR-002: Staff Number Is Required
A staff number must be entered before a record can be created (there is no
search popup key in this module). A blank/zero staff number is rejected.
Fail: "Staff number must be entered."
Source: SLM303.RPG -- WMPNUM IFEQ 0 leads to ERR,1.

### BR-003: The Staff Member Must Exist in the Staff Master
The entered staff number must exist in the staff master file (SYSEMPL2).
Unknown staff numbers are rejected and the staff record is never loaded.
Fail: "Staff number not valid."
Source: SLM303.RPG -- CHAIN SYSEMPL2 by WMPNUM, not-found (92) leads to ERR,2.

### BR-004: The Staff Member Must Have an Email Address
The staff member's email address in the staff master (EMPMAL) must not be
blank; it is the address used as the LMS email and LMS login on the new
record. (The check appears twice in the code -- once immediately after the
chain and once after the join-date conversion -- with the same result.)
Fail: "Staff does not have email address."
Source: SLM303.RPG -- EMPMAL IFNE *BLANK branch (WMPMAL and WLSEML loaded from
EMPMAL) and the repeat check after the join-date conversion; blank leads to
ERR,4.

### BR-005: A Quit Staff Member Cannot Be Created
If the staff member has a termination date in the staff master (EMPTDT is not
zero), no LMS User record can be created for that staff member.
Fail: "Staff already quited."
Source: SLM303.RPG -- EMPTDT IFNE 0 leads to ERR,5.

### BR-006: One Active "ADD" Record per Staff Member
A Staff (HQ) LMS User record is created only if no existing LMS User record
with status 'ADD' and a blank reset field exists for the same staff number and
user type 'HQ'. (A record in another status, or with a reset value, does not
block creation.)
Fail: "Staff LMS user alreay created."
Source: SLM303.RPG CEXIST -- SETLL/READ SLCLUSL2 by (staff number, 'HQ');
SLSRST = *BLANK and SLSSTS = 'ADD' leads to ERR,6.

### BR-007: The LMS Email Must Not Already Be in Use
The staff master email must not already appear on an existing LMS User record
with status 'ADD' and a blank reset field.
Fail: "LMS email already exist in LMS user record."
Source: SLM303.RPG CEXIST -- SETLL/READ SLCLUSL1 by the LMS email (WLSEML);
SLSSTS = 'ADD' and SLSRST = *BLANK leads to ERR,7.

### BR-008: The Created Record Is a New "ADD" Record With Type "HQ"
The created LMS User record is always written with status 'ADD', a blank reset
field, a blank transaction code, and user type 'HQ     ' (6 characters padded
to the field width). The sequence number is the last sequence number found in
the LMS User file at program start, plus 1 (or 1 if the file is empty) -- the
sequence space is shared with the teacher module. The creation date is set to
the NEXT day (not the creation day) and the creation time to the current time.
Source: SLM303.RPG -- startup: XSEQ = *HIVAL, SETGT/READP SLCLUS, WSEQ =
SLSSEQ + 1 (or 1); write block: SLSSTS = 'ADD', SLSRST/SLSTXC blank, SLSUTY =
'HQ     ', SLSSEQ = WSEQ, SLSCDT = WNXTDT, SLSCTI = TTIME.

### BR-009: The SIS ID Is Built From a Fixed Prefix and the Staff Number
The SIS ID stored on the LMS User record is the fixed prefix "SGP-H" followed
by the staff number zero-padded to 5 digits (for example, SGP-H00123). The
teacher sibling module uses the prefix "SGP-T" instead.
Source: SLM303.RPG -- MOVEL 'SGP-H' WLSSID; CAT QMPNUM:0 (5,0 copy of WMPNUM).

### BR-010: The Staff Name Is Stored in Two Name Fields
The staff master name (EMPNAM) is stored in the record's last-name field and in
the surname field; the given-name field is left blank. (The teacher sibling
module stores first, last, and concatenated full name separately, because the
teacher master has three name fields; the staff master has a single name
field.)
Source: SLM303.RPG write block -- SLSFNM blank, SLSLNM = EMPNAM, SLSSNM =
EMPNAM; display name WMPNAM = EMPNAM.

### BR-011: The LMS Email and LMS Login Are the Staff Master Email
Both the LMS email (SLSEML) and the LMS login (SLSLOG) on the new record are
set to the staff member's email address from the staff master (EMPMAL).
Source: SLM303.RPG write block -- MOVEL WLSEML SLSLOG and MOVEL WLSEML SLSEML
(WLSEML loaded from EMPMAL).

### BR-012: Creation Is Confirmed With a Message on the Entry Screen
After a successful creation, the user returns to the entry screen where the
message "Staff LMS record created successfully." is displayed on the message
line. The staff number field is NOT cleared, so pressing Accept again with the
same number will be blocked by the duplicate check (BR-006).
Source: SLM303.RPG write block -- MOVEL ERR,3 ERROR; GOTO START (SCRN1);
WMPNUM is not reset.

### BR-013: Creation Only -- No Edit, Cancel, or Void
This module only creates LMS User records. It never updates, resets, or deletes
an existing record, and there is no user-accessible way to undo a creation from
this screen. (The reset and transaction code fields exist on the record but are
only ever written blank by this program.)
Source: SLM303.RPG -- only operation on SLCLUS is WRITER of a new record.

### BR-014: The LMS User File Is Opened for Update With the A Flag
The LMS User physical file is opened for update, keyed, with the A flag, so
record-level locking applies to the file access used by this program.
Source: SLM303.RPG -- F SLCLUS (UF E K DISK A).

### BR-015: Screen Header Text Comes From the System Control Record
Both screens display the centred system name and the control line from the
System Control file (MENUCTL), chained once at program start. If the control
record is missing, the header simply displays blank (the not-found indicator is
set but not tested).
Source: SLM303.RPG -- OPEN/CHAIN/CLOSE MENUCTL at startup; CHAIN not-found
indicator 99 never tested.

### BR-016: Dates Are Displayed as Day-Month-Year
The screen header date is the current system date (fetched with century by
DAT508) edited as day/month/year. The staff join date is stored in the staff
master as a 6-digit date plus a century field (EMPJCT/EMPJDT), reconstructed to
8 digits by DAT512, and converted to day-month-year for display on the
confirmation screen.
Source: SLM303.RPG -- CALL DAT508 (SCDATE); CALL DAT512 (EMPJCT, EMPJDT ->
WMPJDT 8 digits); CALL DAT507 (WMPJDT YMD -> VMPJDT DMY).

### BR-017: The Duplicate Check Runs When the Confirmation Screen Opens
The duplicate checks (BR-006, BR-007) are run both when the confirmation screen
is opened and again when Cmd07 is pressed on it (and on every re-display of the
confirmation screen). The record is written only after the checks pass at
Cmd07 time.
Source: SLM303.RPG -- SETOF 12 / EXSR CEXIST before the SCR02 tag and again in
the SCR02 key handling; write block runs only when indicator 12 is off after
Cmd07.

---

## 7. Process Flow

### 7.1 Flow Diagram

> **Figure: Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Calling menu starts SLM303 - no in-program auth] --> B[Start: load system date and time, next day date, last LMS user sequence number]
    B --> C[SCRN1: enter Staff Number]
    C --> D{Which key was pressed}
    D -->|Cmd01 Return| E[End - return to menu]
    D -->|Any other key including Cmd07| F{Staff Number entered}
    F -->|No| G[Error: Staff number must be entered]
    G --> C
    F -->|Yes| H{Staff exists in Staff Master}
    H -->|No| I[Error: Staff number not valid]
    I --> C
    H -->|Yes| J{Staff has an email address}
    J -->|No| K[Error: Staff does not have email address]
    K --> C
    J -->|Yes| L{Staff has a termination date}
    L -->|Yes| M[Error: Staff already quited]
    M --> C
    L -->|No| N{Cmd07 Accept pressed}
    N -->|No - plain Enter| C
    N -->|Yes| O[Duplicate checks: existing ADD record for staff, or email in use]
    O -->|Conflict found| P[Stay on entry screen - error shown after re-validation]
    O -->|No conflict| Q[SCRN2: confirmation screen with name, email, join date, SIS ID, LMS email]
    Q --> R{Key on SCRN2}
    R -->|Cmd01| C
    R -->|Cmd07 Create| S[Run duplicate checks again]
    S -->|Conflict found| T[Error on SCRN2, stay on screen]
    T --> Q
    S -->|No conflict| U[Write new LMS User record: type HQ, status ADD, next sequence, creation date = next day]
    U --> V[Return to SCRN1 with message: Staff LMS record created successfully]
```

> Note on the entry-screen path: the duplicate check is invoked as part of the
> entry flow before the confirmation screen is offered; a conflict at that
> point sends the user back to the entry screen (the duplicate message is then
> visible after the next key press re-runs the validation, because the message
> line is cleared on every entry-screen display).

### 7.2 Numbered Narrative

1. The calling menu starts SLM303. There is no in-program authentication (see
   BR-001).
2. At start the program loads the system control header (MENUCTL), the current
   date (DAT508) and time, computes the next day's date (NXTDAT), and determines
   the next LMS User sequence number (last SLSSEQ + 1, or 1 if the file is
   empty).
3. SCRN1 shows the Staff Number entry field (and the resolved staff name once a
   valid number is present). Cmd01 ends the program. There is no search popup
   key in this module.
4. On any other key press (Enter or Cmd07), the staff member is validated in
   sequence: number entered, number exists in the staff master, email not
   blank (the email is also loaded for use as the LMS email), no termination
   date, and a repeat email check. Any failure displays the matching error and
   re-displays SCRN1.
5. If Cmd07 (Accept) was the key pressed and all validations pass, the
   duplicate checks (CEXIST) run: no existing 'ADD' record for this staff
   number + type 'HQ', and no existing 'ADD' record using this email. A
   conflict at this stage sends the user back to SCRN1. With no conflict,
   SCRN2 (confirmation) opens showing the staff number, name (yellow), email
   (green), join date (day-month-year), SIS ID (pink), and the LMS email to be
   used (pink).
6. On SCRN2, Cmd07 re-runs the duplicate checks (as does any re-display of the
   screen); a conflict displays the error on SCRN2 and stays there.
7. With no conflict, a new LMS User record is written (BR-008 to BR-011) and
   control returns to SCRN1, where the success message is displayed (BR-012).
   The staff number is not cleared.

---

## 8. Validation Rules

| ID | Screen | What is Checked | Error Shown |
|---|---|---|---|
| V-001 | SCRN1 | Staff Number entered (not zero) | "Staff number must be entered." |
| V-002 | SCRN1 | Staff Number exists in the staff master (SYSEMPL2) | "Staff number not valid." |
| V-003 | SCRN1 | Staff email (EMPMAL) not blank (checked twice) | "Staff does not have email address." |
| V-004 | SCRN1 | Staff has no termination date (EMPTDT is zero) | "Staff already quited." |
| V-005 | Entry flow / SCRN2 | No existing LMS User record with status 'ADD' and blank reset for this staff number + type 'HQ' | "Staff LMS user alreay created." |
| V-006 | Entry flow / SCRN2 | No existing LMS User record with status 'ADD' and blank reset using this email | "LMS email already exist in LMS user record." |

---

## 9. Data Entities

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS User | SLCLUS (logicals SLCLUSL1 by LMS email, SLCLUSL2 by user number + user type) | Sequence number (SLSSEQ) | Central -- one new record created; also searched for duplicates (shared with S579) |
| Staff Master | SYSEMPL2 | Staff Number | Source and validation -- name, email, join date (6 digits + century), termination date |
| System Control | MENUCTL | (single control record) | Screen header text |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| DAT508 | Current system date with century | Not found (not staged; shared date utility) |
| DAT507 | Date format conversion (YMD and DMY) | Available (CTLSRC) |
| DAT512 | Reconstruct 8-digit date from 6-digit date + century (join date) | Not found (not staged; shared date utility) |
| DAT505 | Date add/convert (used by NXTDAT) | Not found (not staged; shared date utility) |
| DATCHG | Date format change (used by NXTDAT) | Not found (not staged; shared date utility) |
| DATE02 | Date difference/add (used by NXTDAT) | Not found (not staged; shared date utility) |
| SYSEMPL2 | Staff master | Not found (definition not staged; usage confirmed) |
| SLCLUS / SLCLUSL1 / SLCLUSL2 | LMS User file and logicals | Not found (definitions not staged; usage confirmed) |
| MENUCTL | System Control | Available (CTLSRC) |

No search popup and no name-builder program is called in this module (unlike
the teacher module, which calls STC501 and SST508).

---

## 11. Security

- No in-program authentication: the staged entry point makes no auth call;
  access is controlled by the calling menu and IBM i object authority (BR-001).
- The LMS User file is opened for update with the A flag (BR-014).
- There is no delete or edit function in this module (BR-013), so records
  created here cannot be altered from this screen.
- The job name and user ID are captured into program data structures at start
  (QJOBN, QUSER) but are not used anywhere in the visible code.
- No audit "created by" field is written on the LMS User record; only the
  creation date (next day) and creation time are recorded.
- The staff email address (EMPMAL) is displayed in full on the confirmation
  screen and stored on the record.

---

## 12. Error Messages (verbatim)

The following messages are quoted exactly as they appear in the staged source,
including original spelling:

| No | Message |
|---|---|
| 01 | Staff number must be entered. |
| 02 | Staff number not valid. |
| 03 | Staff LMS record created successfully. |
| 04 | Staff does not have email address. |
| 05 | Staff already quited. |
| 06 | Staff LMS user alreay created. |
| 07 | LMS email already exist in LMS user record. |

The error table is declared with 10 slots; slots 8 to 10 carry no message text
(unlike the teacher module, which defines 8 messages). Message 03 is a success
message displayed on the same message line as errors.

---

## 13. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| No in-program access check | Access relies entirely on the calling menu and IBM i object authority. Any user with program authority can run it. |
| No way to undo a creation | Records are creation-only. A mistaken creation cannot be edited or cancelled from this module; it can only be handled by another (unstaged) process or a direct file update. |
| Creation date is the next day | The record's creation date is set to the day after the actual creation, which skews reporting that filters on creation date. |
| No created-by audit | The record stores creation date and time but no user identity; who created a record cannot be determined from the record itself. |
| Given name field left blank | The staff record stores the staff master name only in the last-name and surname fields; the given-name field is blank, which can confuse reports that expect a given name. |
| Duplicate check ignores reset records | A staff member whose previous record has a reset value (or non-ADD status) can be created again, producing a second ADD record. |
| Sequence number is not unique-safe | The next sequence number is computed once at program start from the last record in the file (shared sequence space with the teacher module); two sessions started before either commits can compute the same number. |
| Success message uses the error line | "Staff LMS record created successfully." is displayed on the red message line, which can be mistaken for a failure. |
| Entry-flow duplicate error visibility | If a conflict is found during the entry flow (before the confirmation screen), control returns to the entry screen, which clears the message line on display -- the duplicate error may not be visible to the user until the next key press re-runs the flow. |
| Redundant email check | The email-not-blank check appears twice in the code (after the chain and after the join-date conversion); the second is redundant but harmless. |
| Staff number not cleared after success | Re-pressing Accept after a success re-runs the flow for the same staff member and shows the duplicate error; the user must enter a new number. |
| Shared date utilities not staged | DAT508, DAT512, DAT505, DATCHG, DATE02 are not staged; the exact next-day algorithm of NXTDAT cannot be fully verified (the subroutine name and comment state "Get Next Day Date"). |

---

## 14. Considerations for Modernisation

1. **Add an authentication gate** (or confirm the calling menu enforces one) so
   access is explicit and auditable.
2. **Set the creation date to the actual creation day** and add a created-by
   field so records are fully auditable.
3. **Provide a guarded cancel/void** for mistaken creations instead of direct
   file edits.
4. **Store the staff name in the given-name field as well** (or split the name
   at the source) so downstream reports are consistent with teacher records.
5. **Make the duplicate check consider reset records explicitly** (decide the
   business policy: block, warn, or re-use).
6. **Generate the sequence number at write time** (or use the database's own
   uniqueness) to avoid collisions between concurrent sessions -- the space is
   shared with the teacher module.
7. **Display the success message on a success line**, not the red error line;
   ensure the entry-flow duplicate error is actually visible to the user.
8. **Clear the staff number after a successful creation** so the next staff
   member can be entered cleanly.
9. **Consolidate the shared date utilities** (DAT508, DAT512, DAT505, DATCHG,
   DATE02) into a single built-in date service.
10. **Consider a search popup** for the staff number (the teacher module has
    Cmd02 / STC501; this module requires the user to know the number).

---

*End of SLM303 Business Rules Wiki -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\SLM303.RPG, SLM303FM.DSPF*
*No CLP staged for this module; no auth program call exists in the staged entry point.*
