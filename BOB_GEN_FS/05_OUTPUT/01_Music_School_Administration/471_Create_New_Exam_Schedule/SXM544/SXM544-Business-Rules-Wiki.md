# Create New Exam Schedule
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Create New
Exam Schedule module (SXM544) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user key a new examination schedule for one exam centre:
exam date, exam studio, exam code, schedule start/end times, optional tea-break and lunch
break windows, and up to three examiners. On every Enter the program runs a long validation
chain (centre authority, date, studio, exam code, duplicate-schedule and time-clash
scans, examiner existence, examiner invigilate grade, examiner cross-school clashes).
Cmd07 (Grouping/Accept) hands the fully validated schedule to the follow-on program
SXM553CL, which performs the actual grouping/accept action; the save itself is not done by
this program.

**DDS screen references:** SCRN1 (single full-screen record with all entry fields, error
line, and command-key labels) -- confirmed from local read of
01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544FM.DSPF.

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

The Create New Exam Schedule module ("Create New Examination Schedule" on screen) lets an
authorised user key a complete exam schedule session for one exam centre and one exam.

Entry fields: Examination Centre (school number), Examination Date, Examination Studio,
Examination Code, Schedule Start Time, Schedule End Time, Tea Break Start/End Time 1,
Lunch Start/End Time, Tea Break Start/End Time 2, and three examiner slots (Examiner
Number, with resolved Examiner Type and Name shown for each). The Schedule Batch Status
field is display-only and is never populated by this program.

Search helpers: Cmd02 opens the authorised-school search (SGM526); Cmd03 opens the studio
search (SXM533); Cmd04 opens the exam code search (SXM505); Cmd05/Cmd06/Cmd08 open the
examiner search (SXM546) for examiner 1/2/3. Cmd07 (Grouping/Accept) calls SXM553CL with
the full validated schedule payload; Cmd01 (Return) exits.

Every Enter (that is not a command-key exit) re-runs the complete validation chain in a
fixed order: centre, authority, date, studio, exam code, duplicate schedule scan, times
and breaks, examiner 1/2/3 resolution and checks, duplicate-examiner check, and
examiner cross-school clash scan. Only when all checks pass does Cmd07 hand off.

| Property | Value |
|---|---|
| Module Name | Create New Exam Schedule |
| Primary Program | SXM544 |
| Controller | SXM544CL |
| Screen File | SXM544FM (record format SCRN1) |
| Primary Database Files | SXMSDH (schedule header, record format SDHL3), SXMSDHL2 (duplicate check), GMSTD (studio), SXMENR (examiner master) |
| Related Files | TBLSTR (School Master), STCMST (Teacher Master), SXMTCH (Contract Teacher Master), SGMEXML1 (Exam Code Lookup), GMBSE (Exam Base), GMGRD (Grade Master), SXMIVG (Examiner Invigilate Grade), SXMEAPL2 (exam application list -- dead code), WRKEXM (work file -- dead code), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. Access requires a registered
School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Create New Exam Schedule |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM544') |
| 5 | If authorised, the Create New Examination Schedule screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM544-User-Stories.md.

- **US-001:** Secure access to exam schedule creation
- **US-002:** Key a new exam schedule (centre, date, studio, exam, times, breaks)
- **US-003:** Search helpers for school, studio, exam code, and examiners
- **US-004:** Examiner assignment with validity and clash protection
- **US-005:** Duplicate-schedule and time-clash protection
- **US-006:** Grouping/Accept hand-off to the schedule follow-on chain

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SXM544CL) retrieves the IBM i user profile and calls SGM580
(program type 'SCH', minimum access level 1, program name 'SXM544') before launching
SXM544. If the check fails, the program ends silently with no message.

Source: SXM544CL.CLP lines 21-24 (RTVUSRPRF, CALL SGM580 PARM 'SCH' ... 'SXM544', IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: SXM544CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

---

### BR-003: User Number Passed to the Screen Program

**Rule:** The controller passes the internal user number resolved by SGM580 (plus an empty
schedule-reference slot) to SXM544; the screen program uses it for every school-authority
check.

Source: SXM544CL.CLP lines 30 (CALL PGM(SXM544) PARM &INNBR &ES#) and SXM544.RPG lines 63-65 (*ENTRY PLIST PARM INNUMB, PARM ES#).

---

### BR-004: Examination Centre Is Required and Must Exist

**Rule:** On every Enter the Examination Centre (school number) must be keyed and must
exist in the School Master. When found, the centre short name is displayed beside the
field.

**Business Impact:**
- Fail (blank): "Examination Centre cannot be blank !"
- Fail (not found): "Examination Centre not found, please check !"

Source: SXM544.RPG lines 362-374 (STRNO IFEQ 0 -> ERR,1; CHAIN TBLSTR not found -> ERR,2; found -> CTRNAM = STSHRT).

---

### BR-005: User Must Be Authorised for the Examined Centre

**Rule:** The shared authority program SGM527 checks whether the signed-in user's internal
user number is authorised for the entered school. If SGM527 does not return 'Y', the
entry is rejected before any other validation continues. (The older per-store user-access
file check SCHUAL was commented out in March 2003 and is no longer performed.)

**Business Impact:**
- Fail: "You are not authorised to access this school."

Source: SXM544.RPG lines 376-389 (CALL SGM527 with INNUMB, STRNO, OUTCDA; OUTCDA *NE 'Y' -> ERR,27; lines 377-389 SCHUAL chain commented out with 07032C*** markers).

---

### BR-006: Examination Date Is Required and Must Be a Valid Calendar Date

**Rule:** The Examination Date must be keyed, must pass the shared calendar-date check
(SGM525), and must pass a second shared date check (SST510) that supplies its own message
text on rejection.

**Business Impact:**
- Fail (blank): "Schedule Date cannot be blank !"
- Fail (SGM525): "Invalid Date keyed in !"
- Fail (SST510): the message supplied by SST510 is shown.

Source: SXM544.RPG lines 393-418 (SCHDTE IFEQ 0 -> ERR,3; SGM525 FLG 'Y' -> ERR,4; SST510 FLG1 'Y' -> ERRMSG).

---

### BR-007: Scheduling on Past Dates Is Allowed

**Rule:** The check that would have rejected examination dates before the current system
date was deliberately disabled (change of 04/12/2003: "Allow user to input passed exam
date"). Users may therefore create schedules for past dates.

Source: SXM544.RPG lines 429-436 (commented-out block "schedule for passed date not
allowed", SCHYMD IFLT CURYMD -> ERR,25; header change note line 8).

---

### BR-008: Examination Studio Is Required and Must Exist

**Rule:** The Examination Studio number must be keyed and must exist in the Studio Master
(the validation chain chains GMSTD; the Cmd03 search helper checks XMSTD). When found, the
exam type / base name is resolved through the Exam Base file.

**Business Impact:**
- Fail (blank): "Examination Studio must not be blank !"
- Fail (not found): "Examination Studio not found, please check !"

Source: SXM544.RPG lines 438-460 (STDNO IFEQ 0 -> ERR,5; CHAIN GMSTD via RTRSTD; not found -> ERR,6; found -> CHAIN GMBSE via RTRBSE, ITYPE = SGBSNM) and lines 165-190 (Cmd03: SXM533 search, CHAIN XMSTD; not found -> ERR,24 shown with studio-search failure).

---

### BR-009: Examination Code Is Required and Must Exist

**Rule:** The Examination Code must be keyed and must exist in the Exam Code Lookup
(SGMEXML1). The exam number and exam name are resolved from the lookup.

**Business Impact:**
- Fail (blank): "Examination Code must not be blank !"
- Fail (not found): "Examination Code not found, please check !"

Source: SXM544.RPG lines 462-489 (EXAM IFEQ *BLANKS -> ERR,7; CHAIN SGMEXML1; not found -> ERR,8; found -> EXMNUM = SXMNUM, EXMDSC = SXMNAM). The related SXMECA "fundamental exam" check was commented out (lines 474-481), so error 29 is never raised.

---

### BR-010: No Duplicate Overlapping Schedule for the Same School / Studio / Date / Exam

**Rule:** Before times are validated, the program scans the schedule file (SXMSDHL2) for
rows with the same exam number, school number, examination date (YMD), and studio number.
Rows with status 'V' (void) are skipped. For each remaining row, if the new start/end time
overlaps the existing schedule window (start inside, end inside, or new window containing
the existing window), the entry is rejected.

**Business Impact:**
- Fail: "Duplicate Schedule for same school/studio, please check !"

Source: SXM544.RPG lines 491-527 (SETLL/READE SXMSDHL2 via RTRSHE = EXMNUM+STRNO+SCHYMD+STDNO; SXSSTS 'V' skip; three overlap tests -> ERR,26).

---

### BR-011: Schedule Start and End Times Are Required and Ordered

**Rule:** Both times must be keyed. Each must be a valid time (0 to 2359 with minutes
00-59). The end time must be later than the start time.

**Business Impact:**
- Fail (start blank): "Schedule Start Time must not be blank !"
- Fail (end blank): "Schedule End Time must not be blank !"
- Fail (invalid): "Invalid Time entered !"
- Fail (order): "Schedule End Time must be later than Start Time !"

Source: SXM544.RPG lines 529-579 (SSTIME zero -> ERR,9; out of range / minutes -> ERR,18; SETIME zero -> ERR,10; SSTIME GE SETIME -> ERR,11).

---

### BR-012: Break Windows Are Optional but Must Be Paired, Ordered, and Inside the Schedule

**Rule:** Tea Break 1, Lunch, and Tea Break 2 are each optional as a pair: if either time
of a pair is keyed, both must be keyed. Each keyed time must be a valid time. Within a
pair the end must be later than the start. Every break window must fall strictly inside
the schedule window (after start, before end) and in sequence: Tea Break 1 before Lunch
before Tea Break 2.

**Business Impact:**
- Fail (half-pair or out of range): "Invalid Time entered !" / "The timing keyed in is out of range, please check !"
- Fail (pair order): "Tea Break End Time must be later than Start Time !" / "Lunch Break End Time must be later than Start Time !"
- Fail (sequence or outside window): "The timing keyed in is out of range, please check !"

Source: SXM544.RPG lines 581-817 (TB1 pair ERR,18/13/14/22; Lunch ERR,18/17/22; TB2 ERR,18/14/22; the mandatory lunch-end-zero check at lines 699-703 is commented out).

---

### BR-013: Examiner 1 Is Required; Examiners 2 and 3 Are Optional but Must Exist

**Rule:** Examiner slot 1 must be filled; slots 2 and 3 may be blank. Each keyed examiner
number must exist in the Examiner Master (SXMENR).

**Business Impact:**
- Fail (examiner 1 blank): "Examiner Number must not be blank !"
- Fail (examiner not found): "Examiner not exist, please check !"

Source: SXM544.RPG lines 821-839 (EN1 zero -> ERR,19; CHAIN SXMENR not found -> ERR,21), lines 886-904 (EN2 optional, ERR,19/21 on same fields), lines 949-965 (EN3 optional when zero; ERR,21 when keyed and not found).

---

### BR-014: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

**Rule:** Each existing examiner is classified by type from the Examiner Master. Type '1'
means a teacher: the name is resolved from the Teacher Master (STCMST) through SST508.
Any other type means a contract teacher: the name is resolved from the Contract Teacher
Master (SXMTCH) through SST508. If the underlying master record is missing, the name is
left blank (no error).

Source: SXM544.RPG lines 842-876 (EXMNT1 = SXETTY; '1' -> CHAIN STCMST -> CALL SST508 -> EXNER1; ELSE -> CHAIN SXMTCH -> CALL SST508; chain failures blank the name).

---

### BR-015: Terminated Teachers Cannot Invigilate

**Rule:** When an examiner is a teacher (type '1') whose quit date on the Teacher Master
is non-zero and on or before the examination date, the schedule is rejected.

**Business Impact:**
- Fail: "Examiner already terminated. Not allow to invigilate."

Source: SXM544.RPG lines 855-860 (010716 change: STQDAT *NE 0 AND STQDAT LE SCHYMD -> ERR,30; same check for examiners 2 and 3 at lines 920-925 and 981-986).

---

### BR-016: Examiner Must Hold a Valid Invigilate Grade for This Exam

**Rule:** Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid
window covers the examination date and whose grade entry (via the Grade Master, GMGRD)
matches the exam being scheduled. Expiry date zero means "no expiry" (treated as
99999999). This rule was added 16 August 2005 ("Do not allowed if an examiner's invigilate
grade is expiry").

**Business Impact:**
- Fail: "Examiner not allow to invigilate this exam, please check!"

Source: SXM544.RPG CHKNER subroutine lines 1186-1236 (SETLL/READE SXMIVG by examiner number; SXIEDT zero -> 99999999; SCHYMD must be >= SXISDT and <= SXIEDT; CHAIN GMGRD by SXIGNU; grade's exam number must equal the scheduled exam; no match -> ERR,20 for slot 1/2/3).

---

### BR-017: No Duplicate Examiner Within the Schedule

**Rule:** The same examiner number may not be keyed in two of the three examiner slots.

**Business Impact:**
- Fail: "Duplicate Examiner, please check !"

Source: SXM544.RPG lines 1015-1036 (EN1=EN2 -> ERR,23; EN1=EN3 -> ERR,23; EN2=EN3 -> ERR,23).

---

### BR-018: Examiner Cross-School Time-Clash Check

**Rule:** The program scans the schedule file (SXMSDH, record format SDHL3) for all
non-void rows on the same examination date whose time window overlaps the new schedule.
Rows for the SAME school are skipped (they were covered by the duplicate-schedule scan).
For rows at OTHER schools, if any of the new schedule's examiners appears in any of the
row's three examiner slots, the entry is rejected. The overlap test was added 15 Nov 2019
("Check Schedule Start/End Time clash").

**Business Impact:**
- Fail: "Examiner schedule clashes with other school,please check !"

Source: SXM544.RPG lines 1040-1110 (RTRENR = SCHYMD; SETLL/READE SDHL3; SXSSTS 'V' skip; 15119C overlap test: new start > row end OR new end < row start -> skip; SXSSTR = STRNO -> skip; EN1/EN2/EN3 vs SXEEM1/2/3 -> ERR,28).

---

### BR-019: Cmd02 Search for Authorised Exam School/Store

**Rule:** Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user.
If a school number is returned, it is copied into the Examination Centre field and the
screen refreshes (the centre short name is resolved from the School Master).

Source: SXM544.RPG lines 147-159 (CALL SGM526 with INNUMB and STRNO; ZTRNUM non-zero -> STRNO = ZTRNUM; CHAIN TBLSTR for CTRNAM; GOTO START).

---

### BR-020: Cmd03/Cmd04/Cmd05/Cmd06/Cmd08 Search Helpers

**Rule:** Cmd03 opens the studio search (SXM533) for the entered school and fills the
studio number plus exam type/model; Cmd04 opens the exam code search (SXM505) and fills
the exam code with its name resolved from the exam lookup; Cmd05, Cmd06 and Cmd08 open
the examiner search (SXM546) for examiner 1, 2 and 3 respectively and fill the examiner
number, type, and name. The layouts of SXM533, SXM505 and SXM546 cannot be documented
here beyond their call interfaces (SXM546 is staged in its own module folder; SXM533 and
SXM505 are not staged).

Source: SXM544.RPG lines 165-190 (Cmd03, CALL SXM533 STRNO/STDNO/ITYPE/MODEL, CHAIN XMSTD), 195-212 (Cmd04, CALL SXM505 EXAM, CHAIN SGMEXML1), 217-357 (Cmd05/06/08, CALL SXM546 E#/GRD#/ESTD, then the same master resolution as BR-013/BR-014).

---

### BR-021: Cmd07 (Grouping/Accept) Hands the Schedule to SXM553CL

**Rule:** After validation passes, pressing Cmd07 calls SXM553CL with 16 parameters
(user number, centre, studio, exam number, date, the six time-pair fields, and the three
examiner numbers) plus a command-key slot. If SXM553CL returns 'KA' the screen redisplays
unchanged; otherwise all entry fields are cleared and the screen resets. The actual
grouping/accept/save behaviour is inside SXM553CL, which is NOT staged: Unable to
determine from source code.

Source: SXM544.RPG lines 1118-1146 (CALL 'SXM553CL' 17 PARMs; CMDKEY IFEQ 'KA' -> GOTO START; ELSE EXSR INITV, GOTO START).

---

### BR-022: Cmd01 (Return) Exits

**Rule:** Pressing Cmd01 at any point sets the last-key indicator and ends the program;
the controller then ends.

Source: SXM544.RPG lines 141 (KA DO -> GOTO END, CMD 01) and 1150-1151 (END TAG, SETON LR).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Create New Exam Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM544: blank screen with system date, ready for entry]
    D --> E{User action}
    E -- Cmd01 Return --> F[End program]
    E -- Cmd02/03/04/05/06/08 search --> G[Open search helper, fill field, redisplay] --> D
    E -- Enter or Cmd07 --> H{Centre keyed and exists?}
    H -- no --> I[Centre error, redisplay] --> D
    H -- yes --> J{User authorised for school, SGM527?}
    J -- no --> K[Not authorised error] --> D
    J -- yes --> L{Date keyed, valid calendar date, SST510 ok?}
    L -- no --> M[Date error] --> D
    L -- yes --> N{Studio keyed and exists, exam type resolved?}
    N -- no --> O[Studio error] --> D
    N -- yes --> P{Exam code keyed and exists?}
    P -- no --> Q[Exam code error] --> D
    P -- yes --> R{No overlapping schedule at same school/studio/date/exam?}
    R -- no --> S[Duplicate schedule error] --> D
    R -- yes --> T{Start/end times valid and ordered?}
    T -- no --> U[Time error] --> D
    T -- yes --> V{Breaks paired, ordered, inside window?}
    V -- no --> W[Break time error] --> D
    V -- yes --> X{Examiner 1 keyed and exists, 2 and 3 exist?}
    X -- no --> Y[Examiner error] --> D
    X -- yes --> Z{Teacher quit date ok?}
    Z -- no --> AA[Terminated examiner error] --> D
    Z -- yes --> AB{Invigilate grade covers exam and date?}
    AB -- no --> AC[Not allowed to invigilate error] --> D
    AB -- yes --> AD{No duplicate examiner in slots?}
    AD -- no --> AE[Duplicate examiner error] --> D
    AD -- yes --> AF{No cross-school examiner clash?}
    AF -- no --> AG[Examiner clash error] --> D
    AF -- yes --> AH{Cmd07 pressed?}
    AH -- no --> D
    AH -- yes --> AI[Call SXM553CL with full schedule payload]
    AI --> AJ{Return KA?}
    AJ -- yes --> D
    AJ -- no --> AK[Clear all fields, reset screen] --> D
```

Narrative:

1. The user selects the module from the menu. SXM544CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. SXM544 displays the entry screen with the current system date. The user keys or
   searches centre, studio, exam code, times, breaks, and examiners.
3. Every Enter re-runs the validation chain in fixed order; the first failure stops the
   chain and shows its message on the error line (rows 21-36 are highlighted per field
   group).
4. Cmd07 (Grouping/Accept) calls SXM553CL with the full validated payload; the schedule
   itself is created/handled by that follow-on program (not staged). If SXM553CL returns
   'KA' the screen redisplays; otherwise the form is cleared for a fresh entry.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Centre (every Enter) | Not blank; exists in School Master | "Examination Centre cannot be blank !" / "Examination Centre not found, please check !" |
| V-003 | SCRN1 | Examination Centre (every Enter) | SGM527 authority for the user | "You are not authorised to access this school." |
| V-004 | SCRN1 | Examination Date (every Enter) | Not blank; valid calendar date (SGM525); SST510 check | "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message |
| V-005 | SCRN1 | Examination Studio (every Enter) | Not blank; exists in Studio Master | "Examination Studio must not be blank !" / "Examination Studio not found, please check !" |
| V-006 | SCRN1 | Examination Code (every Enter) | Not blank; exists in Exam Code Lookup | "Examination Code must not be blank !" / "Examination Code not found, please check !" |
| V-007 | SCRN1 | Schedule (duplicate scan) | No non-void overlapping schedule at same school/studio/date/exam | "Duplicate Schedule for same school/studio, please check !" |
| V-008 | SCRN1 | Start / End Time | Not blank; valid 0-2359 with minutes 00-59; end > start | "Schedule Start/End Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later than Start Time !" |
| V-009 | SCRN1 | Break windows | Paired; valid times; end > start; inside schedule window and in sequence | "Invalid Time entered !" / "The timing keyed in is out of range, please check !" / break-end ordering messages |
| V-010 | SCRN1 | Examiner 1 | Not blank; exists in Examiner Master | "Examiner Number must not be blank !" / "Examiner not exist, please check !" |
| V-011 | SCRN1 | Examiner 2/3 (when keyed) | Exists in Examiner Master | "Examiner not exist, please check !" |
| V-012 | SCRN1 | Teacher examiners | Quit date zero or after exam date | "Examiner already terminated. Not allow to invigilate." |
| V-013 | SCRN1 | Each examiner | Invigilate grade valid for exam and date | "Examiner not allow to invigilate this exam, please check!" |
| V-014 | SCRN1 | Examiner slots | No two slots hold the same examiner | "Duplicate Examiner, please check !" |
| V-015 | SCRN1 | Examiner clash | No other-school overlapping schedule with the same examiner | "Examiner schedule clashes with other school,please check !" |

---

## 7. Data Entities

### Exam Schedule Header (SXMSDH, record format SDHL3; logical SXMSDHL2 / SXMSDHL3)

**Purpose:** The exam schedule records. SXM544 reads it for the duplicate-schedule scan
(SXMSDHL2: exam number + school + YMD + studio) and the examiner clash scan (SXMSDH via
record format SDHL3: all rows for the date). Fields provable from this module's source:
schedule status (SXSSTS, 'V' = void), start time (SXSSTI), end time (SXSETI), school
number (SXSSTR), examiner slots 1-3 (SXEEM1, SXEEM2, SXEEM3). Full layout: Unable to
determine from source code (file sources are not staged).

### Exam Studio Master (GMSTD; also XMSTD for the Cmd03 search check)

**Purpose:** Register of exam studios. Read-only. Fields provable from usage: studio
number, school number, studio description (SXIDSC). Full layout: Unable to determine from
source code.

### Exam Base (GMBSE)

**Purpose:** Exam base/type register, chained by type + base number for the exam-type
description. Full layout: Unable to determine from source code.

### Exam Code Lookup (SGMEXML1)

**Purpose:** Code-keyed view over the exam master family. Fields provable from usage:
exam code, exam number (SXMNUM), exam name (SXMNAM).

### School Master (TBLSTR)

**Purpose:** Register of schools/stores; centre validation and short-name display.

### Examiner Master (SXMENR)

**Purpose:** Register of examiners. Fields provable from usage: examiner real number
(SXRTNU), examiner type (SXETTY).

### Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display. Teacher records carry a quit date
(STQDAT); name formatting is done by SST508.

### Examiner Invigilate Grade (SXMIVG)

**Purpose:** Per-examiner invigilate-grade validity window. Fields provable from usage:
examiner number, exam number of the grade entry (SXIGNU), grade valid-from date (SXISDT),
grade valid-to date (SXIEDT, zero = no expiry).

### Grade Master (GMGRD)

**Purpose:** Grade register; chained from the invigilate-grade file to resolve the grade's
exam number for the match test.

### System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Read-only.

### Dead-code files: SXMEAPL2 and WRKEXM

**Purpose:** SXMEAPL2 (exam application list) is read and WRKEXM (work file) is written
only inside subroutine VALID, which is never called by any code path in this program.
See Technical Observations.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1), called by SXM544CL | Available (SCSRC) |
| SXM544 | Main screen program | This module |
| SGM526 | Authorised school/store search (Cmd02) | Available (staged in _SUBPROGRAMS: SGM526.rpg, SGM526FM.dspf) |
| SXM533 | Exam studio search (Cmd03) | Not found |
| SXM505 | Exam code search (Cmd04) | Not found |
| SXM546 | Examiner search (Cmd05/06/08) | Available (staged folder SXM546_Examiner_Invigilate_Grade_Enquiry) |
| SST508 | Teacher/examiner name formatting | Available (staged in _SUBPROGRAMS: SST508.rpg) |
| SGM525 | Calendar date validation | Available (staged in _SUBPROGRAMS: SGM525.rpg) |
| SST510 | Second date check with message | Available (staged in _SUBPROGRAMS: SST510.rpg) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS: SGM527.rpg) |
| SXM553CL | Grouping/Accept follow-on (Cmd07) | Not found |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC, staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (chain key 1) | Screen header/footer |
| TBLSTR | Read (chain) | Centre validation and short name |
| GMSTD | Read (chain) | Studio validation |
| GMBSE | Read (chain) | Exam type/base description |
| SGMEXML1 | Read (chain) | Exam code validation, exam number/name |
| SXMSDHL2 | Read (SETLL/READE by exam+school+date+studio) | Duplicate-schedule scan; definition not staged |
| SXMSDH (record format SDHL3) | Read (SETLL/READE by date) | Examiner clash scan; definition not staged |
| SXMSDHL3 | Declared | Declared on the F-spec but no operation references it in this program |
| SXMENR | Read (chain) | Examiner existence, type, real number |
| STCMST | Read (chain) | Teacher name and quit date |
| SXMTCH | Read (chain) | Contract teacher name |
| SXMIVG | Read (SETLL/READE by examiner) | Invigilate grade validity window |
| GMGRD | Read (chain) | Grade exam-number resolution |
| SXMEAPL2 | Read (dead code) | Only inside uncalled subroutine VALID |
| WRKEXM | Write (dead code) | Only written inside uncalled subroutine VALID |
| SCHUAL | Commented out | Per-store user-access check removed 07032C |
| XMECA | Commented out | Fundamental-exam (SXMECA) file declaration commented out |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM544CL with program type 'SCH' and MINLVL=1 |
| Access level | Hardcoded as 1 in SXM544CL; requires a source change to modify |
| Per-school authority | SGM527 checked for the entered Examination Centre on every Enter (error 27) |
| Internal user number | Resolved by SGM580 and passed to SXM544 as parameter INNUMB |
| Write authority | SXM544 writes nothing to database files on any live code path (the WRKEXM write lives in dead code) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 30 elements, 60 characters
each).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Examination Centre cannot be blank !" | Centre blank on any Enter |
| ERR,2 | "Examination Centre not found, please check !" | Centre not in School Master |
| ERR,3 | "Schedule Date cannot be blank !" | Date blank |
| ERR,4 | "Invalid Date keyed in !" | SGM525 rejects the date |
| ERR,5 | "Examination Studio must not be blank !" | Studio blank |
| ERR,6 | "Examination Studio not found, please check !" | Studio not in Studio Master |
| ERR,7 | "Examination Code must not be blank !" | Exam code blank |
| ERR,8 | "Examination Code not found, please check !" | Exam code not in lookup |
| ERR,9 | "Schedule Start Time must not be blank !" | Start time blank |
| ERR,10 | "Schedule End Time must not be blank !" | End time blank |
| ERR,11 | "Schedule End Time must be later than Start Time !" | End <= start |
| ERR,12 | "Tea Break Start Time must not be blank !" | Declared; never assigned in this program |
| ERR,13 | "Tea Break End Time must not be blank !" | Start keyed, end blank (tea 1 / tea 2) |
| ERR,14 | "Tea Break End Time must be later than Start Time !" | Tea pair order wrong |
| ERR,15 | "Invalid Lunch Break Start Time !" | Declared; never assigned in this program |
| ERR,16 | "Lunch Break End Time must not be blank !" | Declared; never assigned in this program |
| ERR,17 | "Lunch Break End Time must be later than Start Time !" | Lunch pair order wrong |
| ERR,18 | "Invalid Time entered !" | Any invalid time value or half-pair |
| ERR,19 | "Examiner Number must not be blank !" | Examiner 1 (or 2) blank |
| ERR,20 | "Examiner not allow to invigilate this exam, please check!" | Invigilate grade check fails |
| ERR,21 | "Examiner not exist, please check !" | Keyed examiner not in Examiner Master |
| ERR,22 | "The timing keyed in is out of range, please check !" | Break window outside/sequence violation |
| ERR,23 | "Duplicate Examiner, please check !" | Same examiner in two slots |
| ERR,24 | "You are not authorised to access this school." | Also shown on Cmd03 studio-search failure (see Technical Observations) |
| ERR,25 | "Schedule for passed date is not allowed !" | Declared; the past-date check is commented out, so never shown |
| ERR,26 | "Duplicate Schedule for same school/studio, please check !" | Overlapping schedule exists |
| ERR,27 | "You are not authorised to access this school." | SGM527 rejects the centre |
| ERR,28 | "Examiner schedule clashes with other school,please check !" | Cross-school examiner clash |
| ERR,29 | "Fundamental Exam Schedule is not allowd to create here !" | Declared; the SXMECA check is commented out, so never shown |
| ERR,30 | "Examiner already terminated. Not allow to invigilate." | Teacher quit date on/before exam date |

> **Note:** The error line (SCRN1 row 20, column 11, red) shows the current message.
> Indicators 21-36 highlight the failing field group (21-24 centre/authority/date,
> 23 studio, 24-25 exam/time, 26 end time, 27-32 breaks, 34-36 examiners).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Save/hand-off program not staged | Cmd07 delegates everything to SXM553CL, which is not in staging. What "grouping/accept" actually stores cannot be documented. | BR-021 |
| Search helpers not staged | SXM533 (studio search) and SXM505 (exam code search) are actively called but their source is unavailable. | BR-020 |
| Exam data files not staged | SXMSDH/SXMSDHL2/SXMSDHL3, SXMENR, SXMIVG, GMSTD, GMBSE, GMGRD, SGMEXML1, STCMST, SXMTCH layouts are not staged; only the fields this module touches are known. | BR-010, BR-016, BR-018 |
| Past dates allowed | The past-date rejection was deliberately removed in 2003; users can create schedules for past dates. | BR-007 |
| Dead code writes to a work file | Subroutine VALID (reads SXMEAPL2, writes WRKEXM) is never called; the work file stays untouched on every live path. | -- |
| Studio inconsistency | Cmd03 validates the picked studio against XMSTD, but the Enter chain validates against GMSTD. The two files may disagree. | BR-008 |
| Mislabelled error on studio-search failure | When Cmd03's studio search fails to resolve, the program shows ERR,24 ("You are not authorised to access this school."), which does not describe a studio problem. | BR-008 |
| Three declared-but-unused messages | ERR,12, ERR,15, ERR,16 (and the disabled ERR,25 / ERR,29) are never shown. | BR-012 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SXM544CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Recover or rebuild SXM553CL.** Without it the create flow cannot be reproduced; the
   grouping/accept rules are entirely inside that program.

2. **Unify the studio masters.** Make Cmd03 and the Enter chain validate against the same
   studio file (GMSTD or XMSTD, whichever is authoritative).

3. **Remove dead code.** Subroutine VALID, the WRKEXM file declaration, the SCHUAL/SXMECA
   commented blocks, and the unused ERR entries should be deleted or re-enabled
   deliberately.

4. **Fix the studio-search error message.** ERR,24 should not be reused for a studio
   lookup failure.

5. **Extract the validation chain.** The ~700-line inline validation block is a single
   linear chain; converting it to a table-driven or sub-procedure design would make the
   rules maintainable.

6. **Replace shared date utilities.** DATE10, DAT507, SGM525, and SST510 can be replaced
   by native IBM i RPG IV date types and built-in functions.

---

*End of SXM544 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544FM.DSPF*
*Business rules traced to local staged source: SXM544.RPG, SXM544CL.CLP, SXM544FM.DSPF*
*Document standard: Business View v2 | December 2026*