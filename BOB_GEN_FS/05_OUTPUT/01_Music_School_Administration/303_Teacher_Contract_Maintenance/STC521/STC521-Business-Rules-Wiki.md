# Teacher Contract Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Contract Maintenance module (STC521) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

A Teacher Contract record records that a teacher holds a contract of a given type, from a
start date and (optionally) to an end date. The module is a two-screen module: a
quick-entry/browse screen (SCRN1) and a maintenance screen (SCRN2). All writes are
performed directly by this module to the Teacher Contract file and, where the contract
ends, to the Teacher Fixed Pay file.

**DDS screen references:** SCRN1 (teacher / contract type / start date entry and
browse), SCRN2 (full maintenance with audit display) -- confirmed from local read of
01_SOURCE_FILE\STC521_Teacher_Contract_Maintenance\STC521FM.DSPF.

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

The Teacher Contract Maintenance module allows authorised users to maintain the contract
records of teachers. Each contract record identifies: the teacher, a single-character
contract type (with a description looked up from a reference table), a contract start
date, and an optional contract end (expired) date. Records carry full creation and
update audit details (user, name, date, time).

The module has two screens:

- **SCRN1 (entry and browse):** the user keys or searches a teacher, a contract type,
  and a contract start date, then presses Accept (Cmd07) to move to the maintenance
  screen, or Add (Cmd09) to open a new contract. The roll keys browse existing
  contracts. A picked record from the contract search (Cmd03) goes straight to the
  maintenance screen.
- **SCRN2 (maintenance):** shows the full record including the expired date, the
  creation and update audit lines, and allows the end date to be changed. A new
  contract (Add mode) is completed here: teacher, contract type, start date, and
  optionally the end date.

Key business controls:

- A teacher cannot have two "active" contracts (no end date) of the same contract type.
- Contract periods of the same type for the same teacher may not overlap.
- Once a contract exists, only its end date can be changed; the teacher, type, and
  start date are locked.
- A contract whose end date is in the past is read-only.
- Deletion of contract records is not allowed (the delete function was removed on
  16 Sept 2011).
- When a contract end date changes, the teacher's fixed-pay records whose pay period
  covers that end date are updated to close at the same date.

| Property | Value |
|---|---|
| Module Name | Teacher Contract Maintenance |
| Primary Program | STC521 |
| Controller | STC521CL |
| Screen File | STC521FM |
| DDS Record Formats | SCRN1 (entry/browse), SCRN2 (maintenance) |
| Primary Database File | STCCNT -- Teacher Contract (written directly) |
| Related Files | STCPYH (Teacher Fixed Pay, updated on end date), STCMST (Teacher Master), TBLFLD (Reference Table), SCHUSR (School User), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher Administration area of the Music School
Administration menu. The exact menu option number was not confirmed from source code.
Access requires a registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Contract Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1) |
| 5 | If authorised, the Teacher Contract entry screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC521-User-Stories.md.

- **US-001:** Secure access to Teacher Contract Maintenance
- **US-002:** Browse teacher contract records with the roll keys
- **US-003:** Add a new teacher contract (Cmd09)
- **US-004:** End a teacher contract by changing the expired date (Cmd07)
- **US-005:** Search a contract or a teacher (Cmd03, Cmd04, Cmd02)
- **US-006:** Print the teacher contract listing (Cmd05)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC521CL) retrieves the IBM i user profile and calls
SGM580 before launching STC521. If the check fails, the program ends silently with no
message.

**Business Impact:**
- Pass: SCRN1 opens.
- Fail: The program exits silently and the user returns to the calling menu.

Source: STC521CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580 MINLVL=1 PRGNM='STC521', IF &CANCOD *NE 'OK' GOTO END, CALL STC521 PARM &INNBR).

---

### BR-002: Minimum Access Level Is 1 (Hardcoded)

**Rule:** The required School User access level is fixed at 1 in the controller source.
Changing the threshold requires a code change and recompile.

Source: STC521CL.CLP line 6 (&MINLVL VALUE(1)).

---

### BR-003: Two-Screen Workflow -- Quick Entry First, Maintenance Second

**Rule:** Contract maintenance is a two-step process. SCRN1 captures teacher, contract
type, and start date (and browses existing records). Pressing Accept on SCRN1 runs the
entry validation and moves to SCRN2, where the record is displayed in full (with the
expired date and the audit lines) and the final save (Cmd07) happens. Pressing plain
Enter on either screen only validates and re-displays; nothing is saved.

**Business Impact:**
- The user sees the complete record, including audit history, before the save is
  committed.

Source: STC521.RPG lines 169-221 (SCRN1 validation, NKG GOTO START2 at line 221) and 265-416 (SCRN2 loop under START2).

---

### BR-004: Teacher, Contract Type, and Start Date Are Locked Once a Contract Exists

**Rule:** In maintenance mode for an existing contract, the Teacher Number, Contract
Type, and Contract Start Date fields are displayed but protected (cannot be edited).
Only the Contract Expired Date can be changed. In Add mode (a new contract), all three
fields are editable, and the teacher can still be picked from the teacher search (Cmd02
on SCRN2).

**Business Impact:**
- A contract's identity (who, which type, from when) cannot be silently rewritten; to
  change the teacher or the type, the old contract must be ended first.

Source: STC521FM.DSPF lines 124, 162, 168 (indicator 33 DSPATR(PR) on TCHNUM/CTRTYP/STRDTE), STC521.RPG lines 256-263 (SETON 3334 in ASSIGN path, cleared only in Add mode).

---

### BR-005: Teacher Number Is Mandatory and Must Exist

**Rule:** On both screens, the Teacher Number must be non-zero and must exist in the
Teacher Master. The teacher's display name is resolved from the three name parts when
found.

**Business Impact:**
- Fail: "Teacher Number cannot be zero !" or "Teacher Number not exist, please check !"
  with the field highlighted.

Source: STC521.RPG lines 169-174 (SCRN1), 303-317 (SCRN2), subroutine RTRTCH lines 612-624 (CHAIN STCMST, CALL SST508).

---

### BR-006: Contract Type Is Mandatory and Must Exist in the Reference Table

**Rule:** The Contract Type (a single character) must not be blank and must exist in
the reference table (table name 'STNCNT'). The description is shown next to the type.
Typing '?' in the Contract Type field opens a popup of all valid types to pick from
(then a description lookup popup).

**Business Impact:**
- Fail: "Contract Type cannot be blank !" or "Contract Type not exist, please check !".
- The '?' prompt is shown in red on both screens as a hint.

Source: STC521.RPG lines 178-193 (SCRN1), 321-334 (SCRN2), subroutine RTRFLD lines 650-672 (CHAIN TBLFLD; CTRTYP='?' -> CALL TBLF03 then TBLF04); DSPF lines 73, 175 (red '?' labels).

---

### BR-007: Contract Start Date Is Mandatory and Must Be a Valid Calendar Date

**Rule:** On the maintenance screen, the Contract Start Date must be present and must
pass the shared calendar-date check (valid month, valid day, leap-year handling).

**Business Impact:**
- Fail: "Contract Start Date must not be blank !" or "Invalid Date input, please check !".

Source: STC521.RPG lines 336-350 (STRDTE IFEQ 0 -> ERR,6; CALL SGM525 PARM STRDTE, FLG 'Y' -> ERR,7).

---

### BR-008: Contract Expired Date Is Optional, Must Not Precede the Start Date

**Rule:** The Contract Expired Date may be left blank (the contract then has no end and
is "active"). If entered, it must not be earlier than the start date.

**Known defect:** the calendar-date check for the expired date actually re-validates
the START date (the program passes the start date to the date checker instead of the
expired date). So a nonsensical expired date such as 31/02/2021 is NOT rejected by the
calendar check; only the "not before start date" comparison applies. See Known Gaps.

**Business Impact:**
- Fail (order check): "Expired Date must be equal or later than Start Date !".
- Calendar-invalid expired dates may be stored because of the defect.

Source: STC521.RPG lines 361-371 (ENDDTE IFNE 0; CALL SGM525 PARM STRDTE -- start date, not end date; FLG 'Y' -> ERR,7) and 381-386 (WTNEDT IFLT WTNSDT -> ERR,8).

---

### BR-009: Accepting on the Entry Screen Requires the Contract Record to Already Exist

**Rule:** On SCRN1, after the teacher/type/start-date checks pass, the system looks up
the contract by the full key (teacher + type + start date). If it does not exist, the
operation is rejected. New contracts are created only through Add (Cmd09) or by picking
a record in the contract search (Cmd03).

**Business Impact:**
- Fail: "Teacher Contract record not exist, please check !".

Source: STC521.RPG lines 198-219 (KLIST CTRKEY TCHNUM/CTRTYP/STRDT1, DAT507 DMY->YMD, CHAIN STCCNT not found -> ERR,2).

---

### BR-010: A Contract In Use by Another User Triggers a Lock-Prompt Retry Loop

**Rule:** Before the maintenance screen is shown, the system re-checks (chains) the
contract. If the record is locked by another user, the shared lock-identification
program (DEV500) is called to display who is using the record (with the message
"Determine who is using TEACHER Contract. press Cmd 05."). The user is then asked
whether to quit or try again: choosing quit ends the program; choosing try again
re-runs the check in a loop until the record is free.

**Business Impact:**
- The user is not allowed to edit a contract while someone else holds it.
- If the record has disappeared between the entry screen and the maintenance screen,
  "Teacher Contract record not exist, please check !" is shown.

Source: STC521.RPG tag RETRY lines 225-254 (CHAIN CTRKEY; 98 -> CALL DEV500 PGM 'STC521' FIL 'STCCNT' CMD01='Y' WRNMSG ERR,12; CMDKEY '1' -> END else GOTO RETRY; 99 -> ERR,2).

---

### BR-011: An Active Contract of the Same Type Blocks Adding a New Contract

**Rule:** When adding a new contract, the system scans all existing contracts of the
same teacher and contract type. If any of them has no end date (still active), the add
is rejected.

**Business Impact:**
- Fail: "Teacher Contract is active. Not allow to add new rec."
- One ongoing contract per teacher per contract type.

Source: STC521.RPG lines 391-399 (CTRKY2 SETLL STCCNT by teacher+type, READ loop; STNEDT IFEQ 0 AND ADDFLG='A' -> ERR,10, SETON 21, GOTO START2).

---

### BR-012: Overlapping Contract Periods of the Same Type Are Rejected

**Rule:** When saving a contract (add or end-date change), if the record being edited
has a different start date from the one on screen, the system compares the screen
period (start to end) against every existing contract of the same teacher and type.
If the two periods overlap in any way (the new start falls inside an existing period,
the new end falls inside an existing period, or the new period fully covers an
existing period), the save is rejected.

**Business Impact:**
- Fail: "Teacher Contract clashes with existing record."
- Contracts of the same type for one teacher form a non-overlapping timeline.

Source: STC521.RPG lines 400-410 (STRDT1 IFNE STNSDT; multi-condition overlap test on WTNSDT/WTNEDT vs STNSDT/STNEDT -> ERR,11, SETON 21, GOTO START2) and 412-413 (READ next, ENDDO).

---

### BR-013: Add Is Rejected If the Contract Record Already Exists

**Rule:** On the maintenance screen, the final save re-looks-up the contract by the
full key (teacher + type + start date). If the record exists and the operation is an
Add, the save is rejected with "Teacher Contract record already eixts, <ADD> is not
allowed!" (spelling as in source: "eixts").

**Business Impact:**
- The Add path cannot duplicate a record that was created elsewhere in the meantime.
- If the record does not exist, a new record is written with full creation and update
  audit fields set to the current user, date, and time.

Source: STC521.RPG lines 420-427 (CHAIN CTRKEY, found + ADDFLG='A' -> ERR,9) and 483-519 (not found -> WRITER STCCNT with audit fields).

---

### BR-014: Changing the End Date Closes the Teacher's Fixed-Pay Records

**Rule:** When a contract update changes the end date (and the new end date is not
blank), every fixed-pay record of the teacher whose pay period covers the new end date
is updated: its end date is set to the contract end date, and its update audit fields
(user, date, time) are refreshed.

**Detail:** a fixed-pay record with a blank end date is treated as open-ended (equivalent
to 99999999) for the coverage test. Note: in the staged source, the conditional that
selects the pay record to close has two branches that perform the identical assignment,
so the effective behaviour is: any pay period covering the new end date is closed at
that date.

**Business Impact:**
- Ending a contract automatically stops the associated fixed pay at the same date,
  keeping payroll consistent with the contract.
- The update happens in the same transaction as the contract update (same program, no
  commit boundary in between).

Source: STC521.RPG lines 455-478 (IF XTNEDT<>STNEDT AND STNEDT<>0: SETLL STCPYH by teacher, READ loop; STYEDT zero -> 99999999; IF STNEDT<=STYEDT AND STNEDT>=STYSDT -> STYEDT=STNEDT, audit, UPDATR STCPYH).

---

### BR-015: Expired Contracts Are Read-Only

**Rule:** When a contract is loaded and its end date is earlier than today, the
maintenance screen becomes read-only: the Accept key (Cmd07) is hidden, the expired
date field is protected, and none of the maintenance validations run. The user can
only go back (Cmd01) or browse to another record.

**Business Impact:**
- Historical contracts cannot be re-opened or re-dated through this module.

Source: STC521.RPG subroutine ASSIGN lines 552-557 (IF STNEDT < WSYSDT AND STNEDT<>0 -> SETON 34 33); STC521FM.DSPF lines 86, 116, 145, 173 (CF07 and Cmd07 label under N34, ENDDTE protected by 34); STC521.RPG line 302 (validation block under N34).

---

### BR-016: Deletion of Contract Records Is Not Allowed

**Rule:** The delete function (Cmd09/F24 on the maintenance screen) was removed on
16 Sept 2011 ("Do Not allow DELETION of records"). The entire delete handler is
commented out in the staged source; there is no way to delete a contract record from
this module. Contracts end by setting the expired date instead.

Source: STC521.RPG header lines 7-9 (16th Sept 2011 "Do Not allow DELETION of records") and lines 293-299 (delete block entirely commented out with column-7 stars).

---

### BR-017: Roll-Up / Roll-Down Browse Wraps at Both Ends

**Rule:** The roll keys on the entry screen page through all teacher contract records
sequentially. Forward past the last record wraps to the first; backward past the first
wraps to the last. Each browsed record shows the teacher number and name, the contract
type and description, and the start date converted from year-month-day to
day/month/year.

Source: STC521.RPG lines 127-167 (SETOF/READ and SETOF/READP with wrap via SETLL TCHNUM / SETGT *HIVAL; DAT507 YMD->DMY; EXSR RTRTCH/RTRCTR).

---

### BR-018: Print (Cmd05) Submits the Listing Program to Batch

**Rule:** Pressing Cmd05 (Print) on the entry screen submits the teacher contract
listing program STC523 to run in the background via the shared batch submission
utility (SBMPGM). The user is not blocked while the report runs. The contents and
layout of the listing are defined in STC523: Unable to determine from source code
(STC523 not staged).

Source: STC521.RPG lines 121-125 (KE -> CALL SBMPGM PARM 'STC523', GOTO START).

---

### BR-019: Search Functions -- Contract Search Jumps to Maintenance, Teacher Search Fills the Number

**Rule:**
- **Cmd03 (Srch Tchr Contract, SCRN1):** opens the teacher contract enquiry program
  STC524, passing the current teacher, contract type, and start date. If the user
  cancels (no teacher returned), the entry screen re-displays. If a contract is
  picked, the start date is converted and the record goes straight to the maintenance
  screen (SCRN2) in update mode -- it is NOT saved automatically.
- **Cmd04 (Srch Tchr, SCRN1):** opens the teacher search program STC501. On cancel
  (no teacher returned) the entry screen re-displays; on pick, the Teacher Number is
  filled and normal validation continues.
- **Cmd02 (Srch Tchr, SCRN2):** available only in Add mode; same teacher search
  (STC501).

**Business Impact:**
- A contract search pick lands on the maintenance screen ready for review or
  end-dating; the user still presses Accept to save.

Source: STC521.RPG lines 77-98 (Cmd03: CALL STC524 PARM TCHNUM/CTRTYP/CSTRDT; TCHNUM=0 -> START else DAT507 DMY->YMD -> STRDT1, GOTO RETRY; former GOTO NEXTRC commented at line 96), 102-108 (Cmd04), 279-287 (Cmd02 under ADDFLG='A').

---

### BR-020: Dates Are Stored as Year-Month-Day Numerics and Displayed as Day/Month/Year

**Rule:** All stored contract dates are 8-digit numerics in year-month-day order. The
screens show and accept day/month/year. Conversion is done by the shared date format
program (DAT507) on every read, validation, and write path. The current system date
is obtained with the shared DAT508 utility and converted once at start-up (used for
the "expired -> read-only" test).

Source: STC521.RPG lines 44-53 (CALL DAT508 PARM SCDATE; CALL DAT507 SCDATE DMY->YMD -> WSYSDT), and DAT507 calls at lines 86-91, 136-141, 205-210, 352-359, 373-379, 429-448, 487-506, 537-549, 564-576.

---

### BR-021: Full Audit Trail on Every Record and on Every Write

**Rule:** Each contract record stores the creation user, creation date and time, the
last-updating user, and last-update date and time. The maintenance screen displays the
creating and updating user names (resolved from the School User file; blank if the
user no longer exists). Every write (add or update) stamps the current user number,
date, and time into the update audit fields (new records also get creation fields).

Source: STC521.RPG lines 443-453 (update audit + UPDATR), 501-515 (creation/update audit + WRITER), subroutine ASSIGN lines 559-584 (audit display, CHAIN SCHUSR -> CRENAM/UPDNAM).

---

### BR-022: Reference Names Are Best-Effort During Browse

**Rule:** When a record is reached by the roll keys, the teacher name and contract
description are looked up; if a reference record is missing the fields are simply left
blank -- no error is shown on the browse path.

Source: STC521.RPG subroutines RTRTCH (612-624) and RTRCTR (629-644) -- both leave blank fields when the chain fails.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Contract Maintenance] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC523 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add --> H[Add mode: clear fields, open SCRN2 in Add mode]
    E -- Cmd03 Srch Tchr Contract --> I[Open contract search STC524] --> I2{Contract picked?}
    I2 -- no --> D
    I2 -- yes --> L
    E -- Cmd04 Srch Tchr --> I3[Open teacher search STC501] --> I4{Teacher picked?}
    I4 -- no --> D
    I4 -- yes --> J
    E -- Roll keys --> K[Page through contracts with wrap, refresh names and dates] --> D
    E -- Enter or Cmd07 --> J{Teacher, type, start date valid?}
    J -- no --> M[Error message, stay on SCRN1] --> D
    J -- yes --> N{Contract exists for teacher + type + start date?}
    N -- no --> O[Error: record not exist, stay on SCRN1] --> D
    N -- yes --> L{Record locked by another user?}
    L -- yes --> L2[DEV500: who is using it; quit or retry] --> L2q{User choice}
    L2q -- quit --> F
    L2q -- retry --> L
    L -- no --> P[SCRN2: maintenance screen; read-only if contract already expired]
    P --> Q{User action on SCRN2}
    Q -- Cmd01 Return --> D
    Q -- Cmd02 Srch Tchr (Add mode only) --> R[Teacher search STC501, fill Teacher Number] --> Q
    Q -- Enter --> S[Validate; stay on SCRN2] --> Q
    Q -- Cmd07 Accept --> T{Teacher and type valid?}
    T -- no --> U[Error, stay on SCRN2] --> Q
    T -- yes --> V{Start date present and valid?}
    V -- no --> U
    V -- yes --> W{Expired date before start date?}
    W -- yes --> U
    W -- no --> X{Add while an active contract of same type exists?}
    X -- yes --> U2[Error: contract is active, add not allowed] --> Q
    X -- no --> Y{Periods overlap an existing contract of same type?}
    Y -- yes --> U3[Error: contract clashes with existing record] --> Q
    Y -- no --> Z{Contract record exists for the key?}
    Z -- yes, and it is an Add --> U4[Error: record already exists] --> Q
    Z -- yes, update --> AA[Update contract end dates and audit; close covering fixed-pay records] --> AB[Clear screen, return to SCRN1]
    Z -- no --> AC[Write new contract with audit fields] --> AB
```

Narrative:

1. The user selects the module from the menu. STC521CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user can: exit (Cmd01); print (Cmd05, batch); add a new contract
   (Cmd09); search a contract (Cmd03) or a teacher (Cmd04); browse (roll keys); or
   key in teacher + contract type + start date and press Enter (validate only) or
   Cmd07 (validate and continue).
3. On Cmd07 at SCRN1 the system validates the entry, requires the contract to exist
   (teacher + type + start date), then checks that the record is not locked by
   another user (DEV500 prompt loop). On success SCRN2 opens.
4. On SCRN2 the full record is shown with audit lines. If the contract has already
   expired it is read-only. Otherwise the user may change the expired date and press
   Cmd07. The save re-validates everything (including the no-overlap and no-active-
   duplicate rules), updates the record, and closes any covering fixed-pay records.
5. A new contract (Cmd09 at SCRN1, or the Add flow) is completed on SCRN2 in Add
   mode: teacher, type, start date, optional expired date; the write creates the
   record with full audit fields.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be zero !" |
| V-002 | SCRN1 | Teacher Number (Enter or Cmd07) | Must exist in Teacher Master (STCMST) | "Teacher Number not exist, please check !" |
| V-003 | SCRN1 | Contract Type (Enter or Cmd07) | Must not be blank | "Contract Type cannot be blank !" |
| V-004 | SCRN1 | Contract Type (Enter or Cmd07) | Must exist in Reference Table ('STNCNT') | "Contract Type not exist, please check !" |
| V-005 | SCRN1 | Contract (Enter or Cmd07) | Record must exist for teacher + type + start date | "Teacher Contract record not exist, please check !" |
| V-006 | SCRN2 | Teacher Number | Must not be zero | "Teacher Number cannot be zero !" |
| V-007 | SCRN2 | Teacher Number | Must exist in Teacher Master | "Teacher Number not exist, please check !" |
| V-008 | SCRN2 | Contract Type | Must not be blank and must exist | "Contract Type cannot be blank !" / "Contract Type not exist, please check !" |
| V-009 | SCRN2 | Contract Start Date | Must not be blank | "Contract Start Date must not be blank !" |
| V-010 | SCRN2 | Contract Start Date | Must be a valid calendar date (SGM525) | "Invalid Date input, please check !" |
| V-011 | SCRN2 | Contract Expired Date (if entered) | Calendar check is applied to the start date by defect; order check applies | "Invalid Date input, please check !" (start date re-check) |
| V-012 | SCRN2 | Contract Expired Date (if entered) | Must be equal to or later than the start date | "Expired Date must be equal or later than Start Date !" |
| V-013 | SCRN2 | Contract (Add only) | No active (endless) contract of the same type for this teacher | "Teacher Contract is active. Not allow to add new rec." |
| V-014 | SCRN2 | Contract periods | No overlap with existing contracts of the same type for this teacher | "Teacher Contract clashes with existing record." |
| V-015 | SCRN2 | Contract (Add only, final save) | Record must not already exist for the key | "Teacher Contract record already eixts, <ADD> is not allowed!" |

Note: the SCRN2 validations (V-006 to V-014) are skipped entirely for an expired
(read-only) contract (see BR-015).

---

## 7. Data Entities

### Teacher Contract (STCCNT)

**Purpose:** The central data store, written directly by this module. Each record
registers a teacher contract of a given type with a start date and an optional end
date.

| Business Field Name | Description | Rule |
|---|---|---|
| Teacher Number | Links the record to a teacher | Must reference the Teacher Master |
| Contract Type | Single-character type code | Must reference the Reference Table ('STNCNT') |
| Contract Start Date | Date from which the contract applies (stored YYYYMMDD) | Part of the 3-part key; displayed DD/MM/YYYY |
| Contract End Date | Date to which the contract applies (stored YYYYMMDD) | Blank = active/open-ended; displayed DD/MM/YYYY |
| Creation By / Date / Time | Audit of who created the record | Stamped at write |
| Update By / Date / Time | Audit of the last writer | Refreshed on every update |

Key used by this module: Teacher Number + Contract Type + Start Date (3-part). The
secondary scan (no-active / overlap checks) positions by Teacher Number + Contract
Type only. The complete physical layout is Unable to determine from source code
(STCCNT file source is not staged).

### Teacher Fixed Pay (STCPYH)

**Purpose:** Teacher fixed-pay records, updated by this module when a contract end
date is set. Fields confirmed from this module's source: Teacher Number (key), pay
start date (STYSDT), pay end date (STYEDT, blank treated as open-ended), and update
audit fields (STYUDT, STYUTI, STYUID). The complete physical layout is Unable to
determine from source code (STCPYH file source is not staged).

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number and resolve the display name (via SST508).

### Reference Table (TBLFLD)

**Purpose:** General reference values. The contract types are stored under the table
name 'STNCNT'. Read-only in this module; used to validate the contract type, resolve
the description, and to feed the '?' pick-list popup (TBLF03).

### School User (SCHUSR)

**Purpose:** Register of school user accounts. Read-only in this module; used to
resolve the creating/updating user names displayed on SCRN2 (blank if the user no
longer exists).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen title shown on both screens.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by STC521CL | Available (SCSRC) |
| STC524 | Teacher contract enquiry/search popup (Cmd03) | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search popup (Cmd04 on SCRN1, Cmd02 on SCRN2) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC523 | Teacher contract listing (Cmd05, submitted via SBMPGM) | Not found |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS) |
| TBLF03 | Reference-table pick-list popup ('?' on Contract Type) | Available (MMSRC) |
| TBLF04 | Reference-table description popup ('?' on Contract Type) | Available (MMSRC) |
| SGM525 | Calendar date validation (date in, valid-flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DEV500 | Record-in-use lock identification and quit/retry prompt | Available (CTLSRC) |
| DAT508 | Retrieve current date with century (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print) | Available (CTLSRC) |

Note: the earlier DATE10 call is commented out in the staged source and replaced by
DAT508 (modification 050521 "Amend logic").

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCCNT | Update (UF, keyed, update allowed) | Primary entity; written directly by this module |
| STCPYH | Update (UF, keyed, update allowed) | Fixed-pay close-out when a contract ends |
| STCMST | Read | Teacher existence check and name resolution |
| TBLFLD | Read | Contract type validation, description, pick-list |
| SCHUSR | Read | Audit user name resolution |
| MENUCTL | Read | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 from STC521CL |
| Access level | Hardcoded as 1 in STC521CL; requires a source change to modify |
| Write authority | STC521 itself writes STCCNT and STCPYH; the updating user is stamped on every write |
| Concurrent use | Record-in-use check via DEV500 before the maintenance screen; quit or retry |
| Delete | Not allowed (function removed 16 Sept 2011); contracts end via the expired date |
| Historical data | Expired contracts are read-only on the maintenance screen |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each). Twelve messages are assigned.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero !" | Teacher Number is zero | SCRN1 row 19 / SCRN2 row 20 |
| ERR,2 | "Teacher Contract record not exist, please check !" | Contract not found for teacher + type + start date (entry validation, or record vanished at the lock check) | SCRN1 row 19 |
| ERR,3 | "Contract Type cannot be blank !" | Contract Type blank | SCRN1 row 19 / SCRN2 row 20 |
| ERR,4 | "Teacher Number not exist, please check !" | Teacher not found in Teacher Master (maintenance screen) | SCRN2 row 20 |
| ERR,5 | "Contract Type not exist, please check !" | Contract Type not found in Reference Table | SCRN1 row 19 / SCRN2 row 20 |
| ERR,6 | "Contract Start Date must not be blank !" | Start date blank on the maintenance screen | SCRN2 row 20 |
| ERR,7 | "Invalid Date input, please check !" | SGM525 flags the start date (or, by defect, the re-checked start date when an expired date is present) as invalid | SCRN2 row 20 |
| ERR,8 | "Expired Date must be equal or later than Start Date !" | Expired date earlier than start date | SCRN2 row 20 |
| ERR,9 | "Teacher Contract record already eixts, <ADD> is not allowed!" | Final save in Add mode finds the record already exists (spelling as in source) | SCRN2 row 20 |
| ERR,10 | "Teacher Contract is active. Not allow to add new rec." | Add while an active (endless) contract of the same type exists | SCRN2 row 20 |
| ERR,11 | "Teacher Contract clashes with existing record." | Contract periods overlap an existing contract of the same type | SCRN2 row 20 |
| ERR,12 | "Determine who is using TEACHER Contract.  press Cmd 05." | Passed to DEV500 when the record is locked by another user | DEV500 prompt |

> **Note:** messages ERR,13 through ERR,15 are declared in the array but never
> assigned in the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Expired date is not calendar-validated | The date check for the Contract Expired Date actually re-checks the start date (wrong parameter passed to SGM525). A calendar-impossible expired date (e.g. 31/02) can be stored; only the order check (end >= start) protects the data. | BR-008 |
| Primary file definitions missing | The STCCNT and STCPYH physical file sources are not staged; the complete record layouts and key definitions cannot be confirmed. | BR-009, BR-014 |
| Listing program missing from staging | STC523 (Cmd05 print target) has no staged source; the listing layout cannot be documented or re-implemented from staging alone. | BR-018 |
| Fixed-pay close-out conditional is redundant | In the STCPYH update, the branch that selects a pay record has two identical assignments (set pay end date = contract end date in both branches). The effective rule is: every pay period covering the new end date is closed at that date. If the original intent was different (e.g. only the latest pay period), the source does not show it. | BR-014 |
| Contract type is a single character | Only 36 (or fewer) contract types are possible. Growth beyond that requires a data change. | BR-006 |
| Deletion removed, ending is the only lifecycle action | Records accumulate forever; historical data is read-only but cannot be purged from this module. | BR-016 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in STC521CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |
| Date utilities are shared dependencies | DAT507, DAT508, SGM525 are shared utility programs. If they are unavailable in the target environment, date display, validation, and storage will not work. | BR-007, BR-020 |
| DEV500 prompt wording refers to "Cmd 05" | The lock message tells the user to "press Cmd 05" to determine who is using the contract; the actual behaviour is driven by the DEV500 prompt response, and Cmd05 on this screen is Print. Wording may confuse users. | BR-010 |

---

## 12. Considerations for Modernisation

1. **Fix the expired-date validation.** Pass the expired date (not the start date) to
   the calendar checker, so impossible end dates are rejected at entry.

2. **Tidy the fixed-pay close-out conditional.** The two identical branches of the
   pay-record selection should be reviewed with payroll owners and reduced to one
   clear rule (or the missing original condition restored).

3. **Reconcile the lock message wording.** "press Cmd 05" in the DEV500 message does
   not match the key layout of this screen; the message should name the actual action.

4. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller. A
   modern system should keep per-menu authority in a configuration table.

5. **Replace shared date utilities with built-in date handling.** DAT507, DAT508 and
   SGM525 can be replaced by native IBM i RPG IV date types and built-in functions,
   removing external dependencies.

6. **Recover the missing file definitions and listing program.** STCCNT, STCPYH, and
   STC523 must be located or rebuilt before any migration can guarantee identical
   behaviour.

7. **Widen the contract type field or move to a coded table lookup.** A single
   character limits the number of contract types; a numeric code with a lookup table
   would scale and simplify validation.
