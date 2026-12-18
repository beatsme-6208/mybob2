# Teacher Letter Of Appointment Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teacher Letter Of Appointment Maintenance module (STC653) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

A Letter Of Appointment (LA) record registers that a teacher was appointed from an
effective date, optionally to an end date, with the date the letter was signed and the
teacher's weekly teaching commitment split into peak hours and non-peak hours. The
module is a two-screen module: a quick-entry/browse screen (SCRN1) and a
maintenance screen (SCRN2). This module performs its own writes: it inserts, updates,
and deletes LA records directly, which makes it the only module in this batch with a
delete function.

**Important security note:** unlike every other module in this batch, this module has
NO School User authentication gate. The controller calls the main program directly
without any SGM580 check. See BR-001 and Known Gaps.

**DDS screen references:** SCRN1 (entry/browse), SCRN2 (maintenance with audit
display) -- confirmed from local read of
01_SOURCE_FILE\STC653_Teacher_Letter_Of_Appointment\STC653FM.DSPF.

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

The Teacher Letter Of Appointment Maintenance module allows users to maintain the
letter-of-appointment records of teachers. Each LA record identifies: the teacher, the
LA effective date (together with the teacher number these form the record key), an
optional LA end date, an optional LA signed date, and the weekly teaching hours split
into peak and non-peak hours. Records carry full creation and update audit details
(user number, date, time).

The module has two screens:

- **SCRN1 (entry and browse):** the user keys a teacher number and an LA effective
  date, then presses Accept (Cmd07) to move to the maintenance screen, or Add
  (Cmd09) to open a new LA record. The roll keys browse existing records. A picked
  record from the LA search (Cmd03) goes straight to the maintenance screen.
- **SCRN2 (maintenance):** shows the full record including the end date, the signed
  date, the peak/non-peak hours, the creation and update audit lines, and the
  teacher's joined and quit dates (for context). In Add mode the teacher and the
  effective date are entered here; in update mode they are locked and only the end
  date, the signed date, and the hours can be changed.

Key business controls:

- A teacher can have only one "active" LA (no end date) at a time.
- LA periods of one teacher may not overlap.
- Once an LA exists, its teacher and effective date cannot be changed; only the end
  date, the signed date, and the hours can be changed.
- Deletion of LA records IS allowed (Cmd24 on the maintenance screen), without a
  confirmation prompt.
- Peak hours, non-peak hours, and their total are each limited to 60 hours per
  week.

| Property | Value |
|---|---|
| Module Name | Teacher Letter Of Appointment Maintenance |
| Primary Program | STC653 |
| Controller | STC653CL |
| Screen File | STC653FM |
| DDS Record Formats | SCRN1 (entry/browse), SCRN2 (maintenance) |
| Primary Database File | STCLAP -- Teacher Letter Of Appointment (written directly: insert, update, delete) |
| Related Files | STCMST (Teacher Master), SCHUSR (School User), MENUPRF (Menu User Preference), MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

**There is no School User access check for this module.** The controller (STC653CL)
calls the main program immediately, passing a zero teacher number and a zero
effective date. Any user who can reach the menu option can open this module (see
BR-001).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Teacher Letter Of Appointment Maintenance |
| 3 | Select the option |
| 4 | The controller calls STC653 directly (no access check) with a zero teacher number and zero effective date |
| 5 | The entry screen (SCRN1) opens with blank fields |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC653-User-Stories.md.

- **US-001:** Open the module (no access check)
- **US-002:** Browse letter-of-appointment records with the roll keys
- **US-003:** Add a new letter of appointment (Cmd09)
- **US-004:** Update a letter of appointment: end date, signed date, hours (Cmd07)
- **US-005:** Delete a letter of appointment (Cmd24)
- **US-006:** Search an LA record or a teacher (Cmd03, Cmd04)
- **US-007:** Print the letter-of-appointment listing (Cmd05)

---

## 4. Business Rules

### BR-001: No School User Authentication Gate

**Rule:** This module performs no School User access check. The controller (STC653CL)
declares a teacher number and an effective date (both defaulting to zero) and calls
STC653 immediately. There is no RTVUSRPRF-based SGM580 call, no minimum access
level, and no silent rejection path. Access is therefore limited only by whatever
menu navigation the user can reach.

**Business Impact:**
- Any user who can select the menu option can view, add, update, and delete LA
  records.
- This differs from every other module in this batch, which gates access with SGM580
  at minimum level 1.

Source: STC653CL.CLP lines 4-8 (DCL &TCHR# 5,0; DCL &EFFDT 8,0; CALL PGM(STC653)
PARM(&TCHR# &EFFDT); no other logic).

---

### BR-002: The Audit User Number Comes From The Menu User Preference Record

**Rule:** Because there is no SGM580 gate, the internal user number stamped on writes
is obtained by looking up the Menu User Preference record for the current OS user ID
(MENUPRF chain by QUSER). If the record is found, its internal user number is used;
if it is not found, zero is used.

**Business Impact:**
- Writes made by a user who has no Menu User Preference record are stamped with user
  number 0, so the audit trail cannot identify who made them.

Source: STC653.RPG lines 34-36 (CHAIN MENUPRF by QUSER; found -> INUSR# = MENUSR
5,0; not found -> INUSR# = 0).

---

### BR-003: Two-Screen Workflow -- Quick Entry First, Maintenance Second

**Rule:** LA maintenance is a two-step process. SCRN1 captures teacher number and LA
effective date (and browses existing records). Pressing Accept (Cmd07) on SCRN1 runs
the entry validation, requires the record to exist, checks that it is not locked by
another user, and moves to SCRN2, where the full record is displayed and the final
save (Cmd07) or delete (Cmd24) happens. Pressing plain Enter on either screen only
validates and re-displays; nothing is saved.

Source: STC653.RPG lines 150-190 (SCRN1 validation, NKG GOTO SCR01 at line 190) and
225-454 (SCRN2 loop under tag SCR02).

---

### BR-004: Teacher Number And Effective Date Are Locked Once A Record Exists

**Rule:** The LA record is keyed by Teacher Number plus LA Effective Date. In
maintenance mode for an existing record (update mode), both fields are displayed but
protected; only the End Date, the LA Signed Date, and the peak/non-peak hours can be
changed. In Add mode (a new record) the teacher and the effective date are editable,
and the teacher can be picked from the teacher search (Cmd04 on SCRN2).

Source: STC653FM.DSPF lines 105-111 and 119-124 (indicator N51 DSPATR(PR) on
WTCNUM/WTLAED in SCRN2), STC653.RPG lines 458-478 (update path never writes STCNUM
or STLAED).

---

### BR-005: Teacher Number Is Mandatory and Must Exist

**Rule:** On both screens the Teacher Number must be non-zero and must exist in the
Teacher Master. The teacher's display name is resolved from the three name parts, and
the teacher's joined and quit dates are shown on the maintenance screen for
context.

**Business Impact:**
- Fail: "Teacher Number cannot be zero." or "Teacher Number not exist, please check
  !" with the field highlighted.

Source: STC653.RPG lines 150-164 (SCRN1) and 257-271 (SCRN2), subroutine RTRTCH
lines 591-616 (CHAIN STCMST, CALL SST508, join date STJDAT and quit date STQDAT
converted for display).

---

### BR-006: LA Effective Date Is Mandatory and Must Be a Valid Calendar Date in the Allowed Year Range

**Rule:** On both screens the LA Effective Date must be present (not zero) and must
pass two checks: the shared calendar-date check (valid month/day, leap years) and
the shared year-range check. On the entry screen only the "not zero" check applies
before the record lookup.

**Business Impact:**
- Fail (entry screen): "Effective date cannot be zeros."
- Fail (maintenance screen): "Effective date must be in DDMMYYYY format." or the
  year-range message supplied by the shared year-range check.

Source: STC653.RPG lines 166-179 (SCRN1: WTLAED IFEQ 0 -> ERR,3; else DAT507
DMY->YMD), 273-307 (SCRN2 add path: ERR,3, CALL SGM525 -> ERR,7, CALL DAT506 with
its own message, DAT507 conversion).

---

### BR-007: Accepting on the Entry Screen Requires the LA Record to Already Exist

**Rule:** On SCRN1, after the teacher and effective date checks pass, the system looks
up the LA record by the 2-part key (teacher + effective date). If it does not exist,
the operation is rejected. New records are created only through Add (Cmd09).

**Business Impact:**
- Fail: "Teacher's letter of appointment record does not exist."

Source: STC653.RPG lines 181-190 (KEYS1 CHAIN STCLAP; not found -> ERR,4,
indicators 21 and 22 set, GOTO SCR01).

---

### BR-008: An LA Record In Use by Another User Triggers a Lock-Prompt Retry Loop

**Rule:** When Accept (Cmd07) is pressed on SCRN1, the record is re-chained before
the maintenance screen is shown. If it is locked by another user, the shared
lock-identification program (DEV500) is called to display who is using the record
(with the message "Determine who is using LA record before pressing Cmd 05."). The
user is then asked whether to quit or try again: choosing quit ends the program;
choosing try again re-runs the check in a loop until the record is free.

**Business Impact:**
- The user is not allowed to edit an LA record while someone else holds it.
- If the record has disappeared between entry and the lock check, "Teacher's letter
  of appointment record does not exist." is shown.

Source: STC653.RPG tag RETRY lines 194-221 (CHAIN 9998; 98 -> CALL DEV500 PGM
'STC653' FIL 'STCLAP' CMD01='Y' WRNMSG ERR,5; CMDKEY '1' -> END else GOTO RETRY;
99 -> ERR,4).

---

### BR-009: A Teacher Can Have Only One Active (Open-Ended) LA Record

**Rule:** When adding a new LA record, all existing LA records of the teacher are
scanned. If any of them has no end date (still active), the add is rejected.

**Business Impact:**
- Fail: "Teacher has active LA record. Not allow to add new rec."
- One ongoing LA per teacher.

Source: STC653.RPG lines 318-330 (SETLL STCLAP by teacher, READ loop; STLAND IFEQ 0
-> ERR,13, indicators 21/22, GOTO SCR02).

---

### BR-010: Overlapping LA Periods Are Rejected

**Rule:** When saving a record (add or update), the screen period (effective date to
end date, with a blank end date treated as 99999999) is compared with every other
existing LA record of the same teacher. If the new period overlaps an existing period
(the new effective date is on or before the existing end date, and the new end date is
on or after the existing effective date), the save is rejected. The record being
edited is recognised by its key and skipped.

**Business Impact:**
- Fail: "Teacher's LA active period clashes with other rec."
- LA periods of one teacher form a non-overlapping timeline.

Source: STC653.RPG lines 435-452 (SETLL by teacher, READ loop; STLAND zero ->
99999999; ZTLAED<>STLAED AND ZTLAED<=STLAND AND ZTLAND>=STLAED -> ERR,14,
indicators 21/22/23, GOTO SCR02).

---

### BR-011: Add Is Rejected If the LA Record Already Exists

**Rule:** On the maintenance screen in Add mode, after the field checks, the record is
looked up by the 2-part key; if it exists, the add is rejected.

**Business Impact:**
- Fail: "Teacher's letter of appointment record already exist."
- A record cannot be duplicated by the Add path.

Source: STC653.RPG lines 309-316 (KEYS1 CHAIN STCLAP; found -> ERR,6, indicators
21/22, GOTO SCR02).

---

### BR-012: LA End Date Is Optional; If Entered It Must Be Valid and On or After the Effective Date

**Rule:** The LA End Date may be left blank, in which case the record is treated as
open-ended (value 99999999 used in period tests). If entered, it must pass the
calendar-date check and the year-range check, and must not be earlier than the
effective date.

**Business Impact:**
- Fail: "End date must be in DDMMYYYY format." or the year-range message, or "End
  date must be >= effective date."

Source: STC653.RPG lines 332-368 (Z-ADD0 ZTLAND; WTLAND IFEQ 0 -> ZTLAND 99999999;
else SGM525 -> ERR,8, DAT506, DAT507, ZTLAND IFLT ZTLAED -> ERR,9, indicators
21/22/23).

---

### BR-013: LA Signed Date Is Optional; If Entered It Must Be Valid and Before the End Date

**Rule:** The LA Signed Date may be blank. If entered, it must pass the calendar-date
check and the year-range check, and it must be strictly earlier than the end date (a
blank end date is treated as 99999999, so any valid signed date passes).

**Business Impact:**
- Fail: "LA signed date must be in DDMMYYYY format." or the year-range message, or
  "LA signed date must not >= LA end date."

Source: STC653.RPG lines 370-405 (Z-ADD0 ZTLAPD; WTLAPD IFNE 0: SGM525 -> ERR,10,
DAT506, DAT507, ZTLAPD IFGE ZTLAND -> ERR,17, indicators 23/24).

---

### BR-014: Peak Hours Are Limited To 60 Per Week

**Rule:** The Peak Hours value must not exceed 60.

**Business Impact:**
- Fail: "Peak hours must not greater than 60 hours per week."

Source: STC653.RPG lines 406-411 (WTLPKH IFGT 60 -> ERR,11, indicator 25).

---

### BR-015: Non-Peak Hours Are Limited To 60 Per Week

**Rule:** The Non-Peak Hours value must not exceed 60.

**Business Impact:**
- Fail: "Non-peak hours must not greater than 60 hours per week."

Source: STC653.RPG lines 412-417 (WTLNPH IFGT 60 -> ERR,12, indicator 26).

---

### BR-016: At Least One Of Peak Or Non-Peak Hours Must Be Entered

**Rule:** The two hours fields may not both be zero.

**Business Impact:**
- Fail: "Either Peak hours or Non-peak hours must be enter." (wording as in source)

Source: STC653.RPG lines 419-425 (WTLPKH IFEQ 0 AND WTLNPH IFEQ 0 -> ERR,15,
indicators 25/26).

---

### BR-017: The Total Of Peak And Non-Peak Hours Is Limited To 60

**Rule:** Peak hours plus non-peak hours must not exceed 60 in total.

**Business Impact:**
- Fail: "Total of peak & non-peak hours must not > 60 hours."

Source: STC653.RPG lines 427-433 (WTOTHR 9,2 = WTLPKH + WTLNPH; IFGT 60 -> ERR,16,
indicators 25/26).

---

### BR-018: Deletion Of LA Records Is Allowed (No Confirmation)

**Rule:** On the maintenance screen for an existing record (update mode), Cmd24
(Delete) removes the LA record if it still exists for the key. There is no
confirmation prompt in the program source. After deletion the module returns to the
entry screen.

**Business Impact:**
- An LA record, and with it the end-date, signed-date, and hours information, can be
  removed permanently by this action.
- Unlike the Teacher Contract module (STC521), deletion here was never removed.

Source: STC653.RPG lines 246-252 (KYN51: KEYS1 CHAIN STCLAP; if found DELET, GOTO
START); STC653FM.DSPF line 79 (CF24 under N51) and line 177 ('Cmd 24 = Delete', red).

---

### BR-019: Roll-Up / Roll-Down Browse Wraps at Both Ends

**Rule:** The roll keys on the entry screen page through all LA records sequentially.
Forward past the last record wraps to the first; backward past the first wraps to the
last. Each browsed record shows the teacher number, the teacher name, the joined and
quit dates, and the effective date converted from year-month-day to day/month/year.

Source: STC653.RPG lines 116-148 (SETOF/READ and SETOF/READP with wrap via
SETLL at the lowest key / SETGT at the highest value; DAT507 YMD->DMY; EXSR RTRTCH).

---

### BR-020: Print (Cmd05) Runs The Listing Program In The Foreground

**Rule:** Pressing Cmd05 (Print) on the entry screen calls the listing controller
STC655CL directly as a foreground call -- the user waits for the listing program to
finish before the entry screen re-displays. This is different from the other modules
in this batch, which submit their listing to a background job via the shared batch
utility (SBMPGM). The contents and layout of the listing are defined in STC655CL:
Unable to determine from source code (STC655CL not staged).

Source: STC653.RPG lines 110-114 (KE -> CALL 'STC655CL', GOTO SCR01).

---

### BR-021: Search Functions -- Cancel Re-Prompts The Search

**Rule:**
- **Cmd03 (Srch Letter Appointment, SCRN1):** opens the LA search program STC654,
  passing the current teacher, effective date, and the flag 'M' (maintenance mode;
  STC654 also supports 'I' enquiry mode). If the user cancels (no teacher returned),
  the search screen re-opens -- the user is not returned to the entry screen. If a
  record is picked, the teacher and effective date are filled and the record goes
  straight to the maintenance screen (SCRN2) via the lock check.
- **Cmd04 (Srch Tchr, SCRN1):** opens the teacher search program STC501. On cancel
  the search re-opens; on pick the Teacher Number is filled (with the name, joined
  date, and quit date) and the entry screen re-displays.
- **Cmd04 (Srch Tchr, SCRN2, Add mode only):** same teacher search (STC501); on pick
  the Teacher Number is filled and the maintenance screen re-displays.

Source: STC653.RPG lines 72-89 (Cmd03: CALL STC654 PARM teacher/effective date/'M';
cancel -> ENDDO re-loop, pick -> GOTO RETRY), 91-100 (Cmd04 SCRN1), 235-244 (Cmd04
SCRN2 under indicator 51).

---

### BR-022: Dates Are Stored As Year-Month-Day Numerics and Displayed As Day/Month/Year

**Rule:** All stored dates (effective, end, signed, creation, update, teacher joined,
teacher quit) are 8-digit numerics in year-month-day order. The screens show and
accept day/month/year. Conversion is done by the shared date format program (DAT507)
on every read, validation, and write path. The current system date is obtained with
the shared DAT508 utility, converted once at start-up (WSYSD), and used to stamp the
creation/update date fields on every write.

Source: STC653.RPG lines 40-59 (DAT508, DAT507 start-up) and all DAT507 call sites
(Appendix D of the Functional Specification).

---

### BR-023: Full Audit Trail On Every Record And On Every Write

**Rule:** Each LA record stores the creating user number, creation date and time, the
last-updating user number, and last-update date and time. The maintenance screen
displays the creating and updating user numbers and their names (resolved from the
School User file; blank if the user no longer exists). Every write (add or update)
stamps the current internal user number, the system date, and the current time into
the update audit fields (new records also get creation fields).

Source: STC653.RPG lines 473-477 (update audit + UPDATR), 499-505 (creation/update
audit + WRITER), subroutine LDHDR lines 518-560 (audit display, CHAIN SCHUSR ->
WTLCIT/WTLUIT).

---

### BR-024: Reference Names Are Best-Effort During Browse

**Rule:** When a record is reached by the roll keys, the teacher name and the joined/
quit dates are looked up; if the teacher record is missing the fields are simply left
blank -- no error is shown on the browse path.

Source: STC653.RPG subroutine RTRTCH lines 591-616 (CHAIN STCMST; if not found the
name and dates are blank).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Teacher Letter Of Appointment Maintenance] --> B[STC653CL calls STC653 with zero teacher and zero effective date, no access check]
    B --> D[SCRN1: entry screen opens blank]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Run STC655CL listing in the foreground, wait for it to finish] --> D
    E -- Cmd09 Add --> H[Add mode: clear fields, open SCRN2 in Add mode]
    E -- Cmd03 Srch Letter Appointment --> I[Open LA search STC654 in maintenance mode] --> I2{Record picked?}
    I2 -- no, search re-opens --> I
    I2 -- yes --> L
    E -- Cmd04 Srch Tchr --> I3[Open teacher search STC501] --> I4{Teacher picked?}
    I4 -- no, search re-opens --> I3
    I4 -- yes --> J
    E -- Roll keys --> K[Page through LA records with wrap, refresh name and dates] --> D
    E -- Enter or Cmd07 --> J{Teacher and effective date valid?}
    J -- no --> M[Error message, stay on SCRN1] --> D
    J -- yes --> N{LA record exists for teacher + effective date?}
    N -- no --> O[Error: record does not exist, stay on SCRN1] --> D
    N -- yes --> L{Record locked by another user?}
    L -- yes --> L2[DEV500: who is using it; quit or retry] --> L2q{User choice}
    L2q -- quit --> F
    L2q -- retry --> L
    L -- no --> P[SCRN2: maintenance screen with audit lines; update mode]
    P --> Q{User action on SCRN2}
    Q -- Cmd01 Return --> D
    Q -- Cmd04 Srch Tchr (Add mode only) --> R[Teacher search STC501, fill Teacher Number] --> Q
    Q -- Cmd24 Delete (update mode) --> R2{Record still exists?}
    R2 -- yes --> R3[Delete record, return to SCRN1] --> D
    R2 -- no --> Q
    Q -- Enter --> S[Validate; stay on SCRN2] --> Q
    Q -- Cmd07 Accept --> T{Teacher exists? Effective date valid?}
    T -- no --> U[Error, stay on SCRN2] --> Q
    T -- yes --> X{Add mode only: record already exists?}
    X -- yes --> U4[Error: record already exist] --> Q
    X -- yes --> X2{Add mode only: teacher has an active open-ended LA?}
    X2 -- yes --> U2[Error: active LA record exists, add not allowed] --> Q
    X2 -- no --> V{End date, signed date, and hours all valid?}
    V -- no --> U
    V -- yes --> Y{Periods overlap another LA of this teacher?}
    Y -- yes --> U3[Error: LA period clashes with other record] --> Q
    Y -- no --> Z{Final save: record exists?}
    Z -- yes, and it is an Add --> U4
    Z -- yes, update --> AA[Update end date, signed date, hours, and audit] --> AB[Clear screen, return to SCRN1]
    Z -- no, and it is an Add --> AC[Write new LA record with audit fields] --> AB
```

Narrative:

1. The user selects the module from the menu. STC653CL calls STC653 directly with a
   zero teacher number and zero effective date -- there is no access check.
2. SCRN1 opens blank. The user may: exit (Cmd01); print (Cmd05, foreground listing);
   start a new LA (Cmd09); search an LA (Cmd03, STC654) or a teacher (Cmd04,
   STC501); browse (roll keys); or key in teacher + effective date and press Enter
   (validate only) or Cmd07 (validate and continue).
3. On Cmd07 at SCRN1 the entry validation runs and the record must exist (teacher +
   effective date). The record is then re-chained: if locked, the DEV500 prompt
   offers quit or retry. On success SCRN2 opens in update mode with the full record
   and audit lines. A Cmd03 pick goes through the same lock check.
4. On SCRN2 the user may: go back (Cmd01); in Add mode, complete the record
   (teacher, effective date, end date, signed date, hours; Cmd04 teacher search); in
   update mode, change the end date, signed date, and hours, or delete the record
   (Cmd24, no confirmation). Cmd07 runs the maintenance validation (including the
   no-active-duplicate and no-clash scans in Add mode, and the no-clash scan in both
   modes) and the final save.
5. After the save the maintenance screen is cleared and SCRN1 is re-displayed.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number (Enter or Cmd07) | Must not be zero | "Teacher Number cannot be zero." |
| V-002 | SCRN1 | Teacher Number (Enter or Cmd07) | Must exist in Teacher Master (STCMST) | "Teacher Number not exist, please check !" |
| V-003 | SCRN1 | Effective Date (Enter or Cmd07) | Must not be zero | "Effective date cannot be zeros." |
| V-004 | SCRN1 | LA record (Enter or Cmd07) | Must exist for teacher + effective date | "Teacher's letter of appointment record does not exist." |
| V-005 | SCRN2 | Teacher Number | Must not be zero | "Teacher Number cannot be zero." |
| V-006 | SCRN2 | Teacher Number | Must exist in Teacher Master | "Teacher Number not exist, please check !" |
| V-007 | SCRN2 (Add mode) | Effective Date | Must not be zero | "Effective date cannot be zeros." |
| V-008 | SCRN2 (Add mode) | Effective Date | Must be a valid calendar date (SGM525) | "Effective date must be in DDMMYYYY format." |
| V-009 | SCRN2 (Add mode) | Effective Date | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-010 | SCRN2 (Add mode) | LA record | Must not already exist for the key | "Teacher's letter of appointment record already exist." |
| V-011 | SCRN2 (Add mode) | LA records of the teacher | No active (open-ended) LA record may exist | "Teacher has active LA record. Not allow to add new rec." |
| V-012 | SCRN2 | End Date (if entered) | Must be a valid calendar date (SGM525) | "End date must be in DDMMYYYY format." |
| V-013 | SCRN2 | End Date (if entered) | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-014 | SCRN2 | End Date (if entered) | Must be on or after the effective date | "End date must be >= effective date." |
| V-015 | SCRN2 | LA Signed Date (if entered) | Must be a valid calendar date (SGM525) | "LA signed date must be in DDMMYYYY format." |
| V-016 | SCRN2 | LA Signed Date (if entered) | Must be within the allowed year range (DAT506) | Year-range message supplied by DAT506 |
| V-017 | SCRN2 | LA Signed Date (if entered) | Must be strictly before the end date (blank end date = 99999999) | "LA signed date must not >= LA end date." |
| V-018 | SCRN2 | Peak Hours | Must not exceed 60 | "Peak hours must not greater than 60 hours per week." |
| V-019 | SCRN2 | Non-Peak Hours | Must not exceed 60 | "Non-peak hours must not greater than 60 hours per week." |
| V-020 | SCRN2 | Peak + Non-Peak Hours | At least one must be non-zero | "Either Peak hours or Non-peak hours must be enter." |
| V-021 | SCRN2 | Peak + Non-Peak Hours | Total must not exceed 60 | "Total of peak & non-peak hours must not > 60 hours." |
| V-022 | SCRN2 | LA period | Must not overlap another LA record of the same teacher | "Teacher's LA active period clashes with other rec." |

Note: V-005 to V-011 and V-012 to V-022 run in Add mode; in update mode the
teacher and effective-date checks (V-005, V-006, V-007 to V-011) are not re-run
because the fields are protected, while the end-date, signed-date, hours, and clash
checks still apply.

---

## 7. Data Entities

### Teacher Letter Of Appointment (STCLAP)

**Purpose:** The central data store, written directly by this module (insert, update,
delete). Each record registers a teacher's letter of appointment with effective date,
optional end date, optional signed date, and weekly teaching hours.

| Business Field Name | Description | Rule |
|---|---|---|
| Teacher Number | Links the record to a teacher | Part 1 of the key; must reference the Teacher Master |
| LA Effective Date | Date from which the appointment applies (stored YYYYMMDD) | Part 2 of the key; mandatory; displayed DD/MM/YYYY |
| LA End Date | Date to which the appointment applies (stored YYYYMMDD) | Blank = open-ended; displayed DD/MM/YYYY |
| LA Signed Date | Date the letter was signed (stored YYYYMMDD) | Optional; must precede the end date |
| Peak Hours | Weekly peak teaching hours (decimal) | 0 to 60 |
| Non-Peak Hours | Weekly non-peak teaching hours (decimal) | 0 to 60; peak + non-peak at least one non-zero and at most 60 |
| Created By / Date / Time | Audit of who created the record | Stamped at write |
| Updated By / Date / Time | Audit of the last writer | Refreshed on every update |

Key used by this module: Teacher Number + LA Effective Date (2-part). The scans
(active-LA check, clash check) position by Teacher Number only. The complete
physical layout is Unable to determine from source code (STCLAP file source is not
staged).

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module; used to validate the
teacher number, resolve the display name (via SST508), and show the joined and quit
dates on the maintenance screen.

### School User (SCHUSR)

**Purpose:** Register of school user accounts. Read-only in this module; used to
resolve the creating/updating user names displayed on SCRN2 (blank if the user no
longer exists).

### Menu User Preference (MENUPRF)

**Purpose:** Maps an OS user ID to an internal user number and menu preferences.
Read-only in this module; used at start-up to obtain the internal user number that
is stamped on every write (zero when no record is found).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen title shown on both screens.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC654 | LA search popup, called in maintenance mode ('M' flag) (Cmd03) | Available (SCSRC, staged in own folder) |
| STC501 | Teacher search popup (Cmd04 on SCRN1, Cmd04 on SCRN2 Add mode) | Available (SCSRC, staged in _SUBPROGRAMS) |
| STC655CL | LA listing controller (Cmd05, called in the foreground) | Not found |
| SST508 | Concatenate the three teacher name parts into a 40-character display name | Available (SCSRC, staged in _SUBPROGRAMS) |
| SGM525 | Calendar date validation (date in, valid-flag out) | Available (staged in _SUBPROGRAMS; library not recorded) |
| DAT506 | Year-range date check (date in, valid-flag and message out) | Available (staged in _SUBPROGRAMS) |
| DEV500 | Record-in-use lock identification and quit/retry prompt | Available (CTLSRC) |
| DAT508 | Retrieve current date with century (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC) |

Note: STC564 (Teacher Search Enquiry) is mentioned in the modification history
(13/07/12 "Add parameter for STC564") and is the context for the 'M' flag passed to
STC654; STC653 itself does not call STC564. STC564 is staged and available.

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCLAP | Update (UF, keyed, update allowed) | Primary entity; written and deleted directly by this module |
| STCMST | Read | Teacher existence check, name, joined/quit dates |
| SCHUSR | Read | Audit user name resolution |
| MENUPRF | Read | Internal user number for audit stamping |
| MENUCTL | Read | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE -- the controller calls STC653 directly with zeroed parameters; there is no SGM580 call and no access level |
| User identity | Internal user number from the MENUPRF chain by OS user ID; zero when no record is found |
| Write authority | STC653 itself writes STCLAP (insert, update, delete) |
| Delete | Allowed (Cmd24, update mode, no confirmation prompt) |
| Concurrent use | Record-in-use check via DEV500 on the Accept (Cmd07) path; quit or retry |
| Audit reliability | Audit stamps are only as reliable as the MENUPRF record; without one, writes are stamped with user 0 |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 17 elements, 60 characters
each). All 17 messages are assigned.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Teacher Number cannot be zero." | Teacher Number is zero | SCRN1 row 19 / SCRN2 row 20 |
| ERR,2 | "Teacher Number not exist, please check !" | Teacher not found in Teacher Master | SCRN1 row 19 / SCRN2 row 20 |
| ERR,3 | "Effective date cannot be zeros." | Effective Date is zero | SCRN1 row 19 / SCRN2 row 20 |
| ERR,4 | "Teacher's letter of appointment record does not exist." | Record not found for teacher + effective date (entry validation, or vanished at the lock check) | SCRN1 row 19 |
| ERR,5 | "Determine who is using LA record before pressing Cmd 05." | Passed to DEV500 when the record is locked by another user | DEV500 prompt |
| ERR,6 | "Teacher's letter of appointment record already exist." | Add mode: record already exists for the key | SCRN2 row 20 |
| ERR,7 | "Effective date must be in DDMMYYYY format." | SGM525 flags the effective date as invalid | SCRN2 row 20 |
| ERR,8 | "End date must be in DDMMYYYY format." | SGM525 flags the end date as invalid | SCRN2 row 20 |
| ERR,9 | "End date must be >= effective date." | End date earlier than the effective date | SCRN2 row 20 |
| ERR,10 | "LA signed date must be in DDMMYYYY format." | SGM525 flags the signed date as invalid | SCRN2 row 20 |
| ERR,11 | "Peak hours must not greater than 60 hours per week." | Peak hours greater than 60 | SCRN2 row 20 |
| ERR,12 | "Non-peak hours must not greater than 60 hours per week." | Non-peak hours greater than 60 | SCRN2 row 20 |
| ERR,13 | "Teacher has active LA record. Not allow to add new rec." | Add while an open-ended LA of the teacher exists | SCRN2 row 20 |
| ERR,14 | "Teacher's LA active period clashes with other rec." | LA periods overlap another record of the same teacher | SCRN2 row 20 |
| ERR,15 | "Either Peak hours or Non-peak hours must be enter." | Both hours fields are zero | SCRN2 row 20 |
| ERR,16 | "Total of peak & non-peak hours must not > 60 hours." | Peak + non-peak hours greater than 60 | SCRN2 row 20 |
| ERR,17 | "LA signed date must not >= LA end date." | Signed date on or after the end date | SCRN2 row 20 |

Note: the year-range failures (DAT506) do not use this table; the shared program
writes its own message text into the error line.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No access check | This module has no School User gate (no SGM580, no minimum level). Any user who can reach the menu option can add, update, and delete LA records. This is an outlier in the module family. | BR-001 |
| Audit can be stamped with user 0 | The audit user number comes from the Menu User Preference record; if the OS user has none, writes are stamped with user number 0 and cannot be attributed. | BR-002, BR-023 |
| Delete without confirmation | Cmd24 deletes the record immediately; there is no confirmation prompt in the program source. A mistaken key press removes the record permanently. | BR-018 |
| Listing program missing from staging | STC655CL (Cmd05 print target) has no staged source; the listing layout cannot be documented or re-implemented from staging alone. | BR-020 |
| Print blocks the user | The print path is a foreground call (the user waits), unlike the batch submission used by the other modules in this batch. | BR-020 |
| Primary file definition missing | The STCLAP physical file source is not staged; the complete record layout and key definitions cannot be confirmed. | BR-004, BR-010 |
| Search cancel re-prompts the search | Cancelling the LA or teacher search re-opens the search screen instead of returning to the entry screen; the user must cancel again (or the search may have its own exit key) to leave. Behaviour is per source. | BR-021 |
| DEV500 prompt wording refers to "Cmd 05" | The lock message says "before pressing Cmd 05" but Cmd05 on this screen is Print; the message describes the lock check on the Accept path. Wording may confuse users. | BR-008 |
| Shared date utilities are dependencies | DAT507, DAT508, DAT506, SGM525 are shared utility programs. If they are unavailable in the target environment, date display, validation, and storage will not work. | BR-006, BR-012, BR-013, BR-022 |

---

## 12. Considerations for Modernisation

1. **Add the missing access gate.** Bring this module in line with the rest of the
   family: SGM580 with a minimum access level in the controller, and a reliable
   internal user number for audit stamping (never zero).

2. **Add a delete confirmation.** A confirmation step (or a soft-delete / audit log)
   would protect against accidental permanent deletion.

3. **Recover the missing artifacts.** STC655CL (print) and the STCLAP file
   definition must be located or rebuilt before any migration can guarantee identical
   behaviour.

4. **Move the listing to batch.** The foreground print call blocks the user; a
   batch-submitted listing (as in the sibling modules) would restore parity.

5. **Replace shared date utilities with built-in date handling.** DAT507, DAT508,
   DAT506 and SGM525 can be replaced by native IBM i RPG IV date types and built-in
   functions, removing external dependencies.

6. **Fix the lock message wording.** The DEV500 message references "Cmd 05" which is
   the Print key on this screen; the message should name the actual action.

7. **Make the hours limits configurable.** The 60-hour limits are hardcoded
   comparisons; a configuration value would adapt to business changes without a code
   change.
