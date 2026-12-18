# SXM604 -- Create New Achievement Test Schedule
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this doc |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this doc |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this doc |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.11 of this doc |

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Create New Achievement Test Schedule module (S473, program SXM604 under controller
SXM604CL) lets an authorised exam-administration user create one achievement test
schedule: centre, test date, studio, exam code (any valid exam -- no exam-type
restriction), examination grade, start/end times, and up to three examiners (examiner 1
required; examiners 2 and 3 optional). The program header states the module's design
intent: it deliberately does NOT check clashes for the school's own teacher/examiner
(the teaching teacher usually assesses the candidates, and all candidates take the test
at the same time in one studio); only a date-based cross-school examiner clash scan
exists, with no time-overlap test and no duplicate-schedule scan. Cmd07 (Grouping/Accept)
first runs the VALID routine, which copies matching exam-application rows (SXMEAPL2)
into the Exam Work File (WRKEXM) after an SXMECA fundamental-flag/status gate, then hands
the payload to SXM601CL, which is not staged. SXM604 itself writes only WRKEXM (inside
VALID, live code).

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM604CL.CLP | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604CL.CLP | CL controller (auth + call) |
| SXM604.RPG | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604.RPG | Main screen program (1019 lines, OPM RPG III; written 15 Feb 2007 TEECH; modified 18 Feb 2011 and 09 Mar 2012) |
| SXM604FM.DSPF | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604FM.DSPF | Display file (single record format SCRN1, 140 lines) |

### 1.2 Scope

In scope: the entry screen, all validation rules, the search helpers' call interfaces,
the VALID routine, and the Cmd07 hand-off. Out of scope (not staged): SXM601CL
(accept/save), SXM533 (studio search), SXM505 (exam code search), and all physical file
layouts of the exam masters.

---

## 2. Program Overview

### 2.1 SXM604CL -- CL Controller

Retrieves the IBM i user profile (RTVUSRPRF), calls SGM580 with program type 'SCH',
MINLVL 1, PRGNM 'SXM604'; if the returned code is not 'OK' the program ends. Otherwise
it calls SXM604 passing only the internal user number (INNBR). MINLVL is hardcoded to 1.

### 2.2 SXM604 -- Create New Achievement Test Schedule RPG

OPM RPG III full-screen program (written 15 Feb 2007; header records the no-own-clash
design intent). Parameter interface: INNUMB (user number). Structure:

- Initialisation: chain MENUCTL; DATE10 + DAT507 for the current YMD; clear variables
  (INITV subroutine, includes GCODE/GRDDSC/SCHSTS).
- Display loop (START tag): EXFMT SCRN1; clear error/indicators; route on last key.
- Command handlers: KB (Cmd02, SGM526 school search), KC (Cmd03, SXM533 studio search),
  KD (Cmd04, SXM505 exam code search), KE/KF/KH (Cmd05/06/08, SXM546 examiner searches
  for slots 1/2/3).
- Validation chain (inline): centre, authority (SGM527), date (SGM525 + SST510), studio
  (GMSTD + GMBSE), exam code (SGMEXML1, NO fundamental test), exam grade (GRDL1 +
  exam match), times, examiner 1/2/3 (SXMENR + STCMST/SXMTCH + SST508 + CHKNER),
  duplicate examiners (pairs 1-2, 1-3, 2-3), clash scan (SXMSDH/SDHL3 by date,
  same-school skipped, no time test).
- Cmd07 (KG): EXSR VALID (live), then CALL SXM601CL with 12 parameters; 'KA' redisplays,
  otherwise INITV reset.
- END: SETON LR.
- Subroutines: VALID (live -- scans SXMEAPL2, chains GMGRD and SXMECA, writes WRKEXM),
  CHKNER (invigilate-grade check), INITV (clear all fields).

### 2.3 SXM604FM -- Display File

Single record format SCRN1 (24x80), title 'Create New Achievement Test Schedule'.
Fields: system date (SCDATE, output), Achievement Test Centre (STRNO), centre short name
(CTRNAME, output), Achievement Test Date (SCHDTE), Studio For Test (STDNO), studio
description (STDDSC, output), Examination Code (EXAM), exam description (EXMDSC, output),
Examination Grade (GCODE), grade description (GRDDSC, output), start/end times
(SSTIME/SETIME), Schedule Batch Status (SCHSTS, input + STSDSC output -- not validated),
three examiner blocks (EN1-3 keyed; EXMN1-3, EXMNT1-3, EXNER1-3 output), error line
(ERROR, row 20 col 11, red). Function keys CF01-CF08 mapped to the command labels.

---

## 3. Functional Specification

### 3.1 SXM604CL -- User Authentication and Program Launch

Silent SGM580 gate (type 'SCH', MINLVL 1); on failure end silently. On success, call
SXM604 with the resolved user number (single parameter).

### 3.2 SXM604 -- Mainline Initialisation

Chain MENUCTL for header/footer; retrieve the current date with century (DATE10) and
convert to YMD (DAT507); initialise all fields via INITV.

### 3.3 SXM604 -- SCRN1 Command Key Routing

| Key | Handler | Action |
|---|---|---|
| Cmd01 | KA | End program |
| Cmd02 | KB | SGM526 authorised school search; fill centre |
| Cmd03 | KC | SXM533 studio search; fill studio/type/model; SXMSTD check |
| Cmd04 | KD | SXM505 exam code search; fill code; SGMEXML1 name resolution |
| Cmd05 | KE | SXM546 examiner search -> slot 1; resolve type/name |
| Cmd06 | KF | SXM546 examiner search -> slot 2; resolve type/name |
| Cmd07 | KG | EXSR VALID; CALL SXM601CL with full payload; 'KA' redisplay, else reset |
| Cmd08 | KH | SXM546 examiner search -> slot 3; resolve type/name |

### 3.4 SXM604 -- Enter Validation Chain

Runs in fixed order on every Enter that is not a command exit (first failure wins):

1. Centre blank -> ERR,1; centre not in TBLSTR -> ERR,2 (else CTRNAME = STSHRT).
2. SGM527 authority for the centre -> ERR,27 if not 'Y'. (SCHUAL check commented out
   09032C.)
3. Date blank -> ERR,3; SGM525 invalid -> ERR,4; SST510 reject -> its message.
   Past-date rejection message declared but never used. Convert to SCHYMD/YYMM.
4. Studio blank -> ERR,5; GMSTD chain (RTRSTD) not found -> ERR,6; found -> GMBSE chain
   (RTRBSE: type + base + 2 categories, all initialised to 0) -> ITYPE = SGBSNM (blank
   on miss, no error).
5. Exam code blank -> ERR,7; SGMEXML1 chain: not found -> ERR,8; found -> EXMNUM/EXMDSC.
   (Fundamental test SGBNUM=104 COMMENTED OUT -- no exam-type restriction.)
6. Grade blank -> ERR,30; GRDL1 chain not found -> ERR,31; grade exam must equal EXMNUM
   else ERR,32; found -> GRDNO = SXMGNU, GRDDSC = SXMGDS.
7. Start time blank -> ERR,9; invalid -> ERR,18. End time blank -> ERR,10; invalid ->
   ERR,18. End <= start -> ERR,11. (No break fields in this module.)
8. Examiner 1: blank -> ERR,19; SXMENR not found -> ERR,21; type dispatch name resolution
   (NO quit-date check in this program); CHKNER grade check -> ERR,20.
9. Examiner 2: optional; same checks (ERR,21 when keyed and not found; ERR,20 grade).
10. Examiner 3: optional; same checks (ERR,21 when keyed and not found; ERR,20 grade).
11. Duplicate examiners: EN1=EN2 -> ERR,23; EN1=EN3 -> ERR,23; EN2=EN3 -> ERR,23.
12. Clash scan: SETLL/READE SXMSDH/SDHL3 at SCHYMD; skip 'V'; skip same school; EN1/2/3
    vs SXEEM1/2/3 -> ERR,28. NO time-overlap test. NO duplicate-schedule scan (the
    schedule-key klist RTRSHE is declared but unused).

### 3.5 SXM604 -- Cmd07 Hand-Off

EXSR VALID runs first: SETLL/READE SXMEAPL2 (RTRCAN = school + YYMM); rows whose
SXGRDN equals GRDNO chain GMGRD (exam must equal EXMNUM) and SXMECA (miss -> skip;
SXEASF='N' with SXESTS 'S'/'A' -> pass; else SXESTS='A' -> pass). Passing rows copy
SXEAP#/SXNUMB/SXTYPE/SXGRDN/SXEINS/SXEMDL to W-prefix work fields and WRITE WRKEXM.
Then CALL SXM601CL passing INNUMB, STRNO, STDNO, EXMNUM, GRDNO, SCHDTE, SSTIME, SETIME,
EN1, EN2, EN3, CMDKEY(2). CMDKEY='KA' -> redisplay; else EXSR INITV (clear form).
SXM601CL internals: Unable to determine from source code (not staged).

---

## 4. Logical Application Structure

```
SXM604CL (CL)
  +-- SGM580            auth gate
  +-- SXM604 (RPG)
        +-- DATE10 / DAT507 / SGM525 / SST510   date utilities
        +-- SGM526     Cmd02 school search
        +-- SXM533     Cmd03 studio search      [Not found]
        +-- SXM505     Cmd04 exam code search   [Not found]
        +-- SXM546     Cmd05/06/08 examiner searches
        +-- SST508     name formatting
        +-- SGM527     school authority
        +-- SXM601CL   Cmd07 accept hand-off    [Not found]
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu launch -> SXM604CL -> SGM580 gate -> SXM604.
2. Blank form displayed; user keys/searches centre, date, studio, exam code, grade,
   times, and up to three examiners.
3. Every Enter re-runs the validation chain; first failure shows its message and
   highlights the failing field group.
4. Cmd07 after full validation -> VALID copies application rows -> SXM601CL hand-off;
   Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Create New Achievement Test Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM604: blank screen with system date, ready for entry]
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
    P -- yes --> R{Grade keyed, exists, and matches exam?}
    R -- no --> S[Grade error] --> D
    R -- yes --> T{Start/end times valid and ordered?}
    T -- no --> W[Time error] --> D
    T -- yes --> X{Examiner 1 keyed and exists, 2 and 3 exist?}
    X -- no --> Y[Examiner error] --> D
    X -- yes --> Z{Invigilate grade covers exam and date for each examiner?}
    Z -- no --> AA[Not allowed to invigilate error] --> D
    Z -- yes --> AB{No duplicate examiner across the three slots?}
    AB -- no --> AC[Duplicate examiner error] --> D
    AB -- yes --> AD{No other-school same-date schedule with same examiner?}
    AD -- no --> AE[Examiner clash error] --> D
    AD -- yes --> AF{Cmd07 pressed?}
    AF -- no --> D
    AF -- yes --> AG[VALID: copy matching application rows to work file]
    AG --> AH[Call SXM601CL with full schedule payload]
    AH --> AI{Return KA?}
    AI -- yes --> D
    AI -- no --> AJ[Clear all fields, reset screen] --> D
```

---

## 6. Decision Logic

### 6.1 Exit vs Accept
Cmd01 sets the last-key indicator and jumps to END (SETON LR). Cmd07 proceeds only after
the whole chain passes; otherwise the chain loops back to START with an error.

### 6.2 First-Failure Wins
The validation chain is linear; the first failing check shows its message and restarts the
screen. Later checks do not run.

### 6.3 Clash Scope
The clash scan is date-only (RTRENR = SCHYMD), skips void rows and same-school rows, and
has NO time-overlap test -- any other-school same-date row sharing an examiner blocks the
entry. The same-school exemption is deliberate per the program header.

### 6.4 No Exam-Type Restriction
The fundamental-exam test is commented out; any existing exam code is accepted (unlike
the fundamental module, which requires course base 104).

### 6.5 Three Examiner Slots
Slot 1 required; slots 2 and 3 optional. All three are checked for existence, name
resolution, invigilate grade, duplicates (three pairwise tests), and clash scan.

### 6.6 Examiner Type Dispatch
Type '1' -> teacher master. Any other type -> contract teacher master. Missing master
rows leave the name blank without error. No quit-date check exists in this program.

---

## 7. State Transitions

| Entity | State | Meaning | Transition in this module |
|---|---|---|---|
| Exam Schedule row | 'V' | Void | Skipped by the clash scan; created/voided elsewhere (Unable to determine from source code) |
| Exam Schedule row | (other) | Scheduled/other | Not interpreted here beyond the 'V' test |
| Schedule form | Blank -> Keyed -> Validated -> Handed off | User session | INITV resets on Cmd07 non-KA return |
| Exam Application row | Candidate -> Copied | VALID on Cmd07 | Passing rows copied field-for-field to WRKEXM |
| Invigilate grade window | Valid / Expired | Date window covers exam date? | Zero expiry = no expiry (99999999) |

---

## 8. Business Rules

(Embedded in full from SXM604-Business-Rules-Wiki.md)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM604CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH',
minimum access level 1, program name 'SXM604') before launching SXM604. If the check
fails, the program ends silently with no message. Pass: the schedule screen opens. Fail:
the program exits silently and the user returns to the calling menu.
Source: SXM604CL.CLP lines 21-24.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM604CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM604 as its only
parameter; the screen program uses it for the school-authority check.
Source: SXM604CL.CLP line 30; SXM604.RPG lines 52-53.

### BR-004: Achievement Test Centre Is Required and Must Exist

On every Enter the Achievement Test Centre (school number) must be keyed and must exist
in the School Master. When found, the centre short name is displayed beside the field.
Fail: "Examination Centre cannot be blank !" / "Examination Centre not found, please
check !".
Source: SXM604.RPG lines 346-358.

### BR-005: User Must Be Authorised for the Examined Centre

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the entered school (added 09 Mar 2012 for the sales-team/staff
file user access). If SGM527 does not return 'Y', the entry is rejected. (The older
per-store user-access file check SCHUAL was commented out in March 2009 in this copy.)
Fail: "You are not authorised to access this school."
Source: SXM604.RPG lines 360-373.

### BR-006: Achievement Test Date Is Required and Must Be a Valid Calendar Date

The Achievement Test Date must be keyed, must pass the shared calendar-date check
(SGM525), and must pass a second shared date check (SST510) that supplies its own
message text on rejection. Scheduling on past dates is allowed (the declared message
"Schedule for passed date is not allowed !" is never used). The date is converted to a
YMD number and a Y/M value for the clash scan and the VALID routine.
Fail: "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message.
Source: SXM604.RPG lines 377-411.

### BR-007: Studio For Test Is Required and Must Exist

The Studio For Test number must be keyed and must exist in the Studio Master (the
validation chain chains GMSTD; the Cmd03 search helper checks SXMSTD). When found, the
exam type / base name is resolved through the Exam Base file keyed by type, base, and
two category values; if the Exam Base record is missing the type is left blank without
error. Fail: "Examination Studio must not be blank !" / "Examination Studio not found,
please check !".
Source: SXM604.RPG lines 413-432 and 149-174.

### BR-008: Examination Code Must Exist (No Exam-Type Restriction)

The Examination Code must be keyed and must exist in the Exam Code Lookup (SGMEXML1).
Unlike the fundamental-exam module there is NO course-base restriction here -- the
"Only Fundamental Exam is allowed" test is commented out of the source, so any valid
exam code is accepted. Fail: "Examination Code must not be blank !" / "Examination Code
not found, please check !".
Source: SXM604.RPG lines 434-454 (fundamental test commented out at lines 441-445).

### BR-009: Examination Grade Is Required, Must Exist, and Must Match the Exam

The Examination Grade code must be keyed, must exist in the Grade Master lookup (record
format GRDL1), and the grade's exam number must equal the scheduled exam number. The
grade number and grade description are resolved for the schedule. Fail: "Examination
Grade must not be blanks !" / "Examination Grade not exist, please check !" /
"Examination Grade and Exam Code not match, please check !".
Source: SXM604.RPG lines 456-478.

### BR-010: Schedule Start and End Times Are Required and Ordered

Both times must be keyed. Each must be a valid time (0 to 2359 with minutes 00-59). The
end time must be later than the start time. This module has NO break-window fields (the
tea-break and lunch-break messages are declared but unused). Fail: "Schedule Start/End
Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later
than Start Time !".
Source: SXM604.RPG lines 480-530.

### BR-011: Examiner 1 Is Required; Examiners 2 and 3 Are Optional but Must Exist

Examiner slot 1 must be filled; slots 2 and 3 may be blank. Each keyed examiner number
must exist in the Examiner Master (SXMENR). Fail: "Examiner Number must not be blank !"
/ "Examiner not exist, please check !".
Source: SXM604.RPG lines 534-552 (EN1), 595-609 (EN2), 650-666 (EN3).

### BR-012: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

Each existing examiner is classified by type from the Examiner Master. Type '1' means a
teacher: the name is resolved from the Teacher Master (STCMST) through SST508. Any other
type means a contract teacher: the name is resolved from the Contract Teacher Master
(SXMTCH) through SST508. If the underlying master record is missing, the name is left
blank (no error). NOTE: this program does NOT check the teacher quit date.
Source: SXM604.RPG lines 553-585 (and repeated blocks for slots 2/3).

### BR-013: Examiner Must Hold a Valid Invigilate Grade for This Exam

Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid window
covers the examination date and whose grade entry (via the Grade Master, GMGRD) matches
the exam being scheduled. Expiry date zero means "no expiry" (treated as 99999999).
Fail: "Examiner not allow to invigilate this exam, please check!".
Source: SXM604.RPG CHKNER subroutine lines 897-947; called for EN1 (line 591), EN2 (line
646), EN3 (line 705).

### BR-014: No Duplicate Examiner Within the Schedule

The same examiner number may not appear in more than one examiner slot (pairs 1-2, 1-3,
2-3). Fail: "Duplicate Examiner, please check !".
Source: SXM604.RPG lines 710-731.

### BR-015: Examiner Cross-School Clash Check (Date-Based, No Time Test, No Same-School Check)

The program scans the schedule file (SXMSDH, record format SDHL3) for all non-void rows
on the SAME test date. Rows for the SAME school are skipped. For rows at OTHER schools,
if any of the new schedule's three examiners appears in any of the row's three examiner
slots, the entry is rejected. This implements the header's stated design: the module
deliberately does NOT check clashes for the school's own teacher/examiner, because the
teaching teacher usually assesses the candidates, and all candidates take the test at
the same time in one studio. There is also NO time-overlap test -- any other-school
same-date row sharing an examiner blocks the entry, even if the times do not overlap.
Fail: "Examiner schedule clashes with other school,please check !".
Source: SXM604.RPG lines 733-800; header comment lines 5-10.

### BR-016: Cmd02 Search for Authorised Exam School/Store

Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user. If a
school number is returned, it is copied into the Achievement Test Centre field and the
screen refreshes (the centre short name is resolved from the School Master).
Source: SXM604.RPG lines 131-143.

### BR-017: Cmd03 Search Exam Studio

Pressing Cmd03 opens the studio search (SXM533, not staged) passing the centre and
receiving the studio number, exam type, and model. If the returned studio exists in the
Studio search file (SXMSTD), the studio description is resolved and the screen
redisplays. If the studio is NOT found, the screen shows "You are not authorised to
access this school." -- a mislabelled message for a studio lookup failure.
Source: SXM604.RPG lines 149-174.

### BR-018: Cmd04 Search Exam Code

Pressing Cmd04 opens the exam code search (SXM505, not staged) and fills the
Examination Code. When the returned code exists in the Exam Code Lookup, the exam number
and description are resolved; a blank result clears the description.
Source: SXM604.RPG lines 179-196.

### BR-019: Cmd05 / Cmd06 / Cmd08 Search Examiners 1 / 2 / 3

Cmd05, Cmd06 and Cmd08 open the examiner search (SXM546) for examiner slots 1, 2 and 3
respectively. Each passes the user number, receives the examiner number plus a grade and
an exam date placeholder, then resolves the examiner's real number, type, and name from
the Teacher or Contract-Teacher Master exactly as the Enter chain does.
Source: SXM604.RPG lines 201-243 (Cmd05), 248-292 (Cmd06), 297-341 (Cmd08).

### BR-020: Cmd07 (Grouping/Accept) Runs VALID Then Hands the Schedule to SXM601CL

After validation passes, pressing Cmd07 first runs the VALID routine, which scans the
Exam Application List (SXMEAPL2) for the centre and year-month: rows whose grade number
matches the keyed grade and whose exam matches the scheduled exam are copied into the
Exam Work File (WRKEXM) after checking the Exam Fundamental Flag file (SXMECA) -- a row
passes when SXMECA says the exam is not a fundamental exam (flag 'N') with application
status 'S' or 'A', or when the status is 'A'. VALID then calls SXM601CL with 12
parameters (user number, centre, studio, exam number, grade number, date, start time,
end time, examiner 1, examiner 2, examiner 3, command key). If SXM601CL returns 'KA' the
screen redisplays unchanged; otherwise all entry fields are cleared. The actual
accept/save behaviour is inside SXM601CL, which is NOT staged: Unable to determine from
source code.
Source: SXM604.RPG lines 808-835 (accept block) and 843-892 (VALID routine).

### BR-021: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM604.RPG lines 125, 837-838.

### BR-022: Schedule Batch Status Field Is Displayed But Not Validated

The screen carries a "Schedule Batch Status" input field and its description, but no
validation reads it and the Cmd07 hand-off does not pass it; INITV clears it on reset.
Its business purpose: Unable to determine from source code.
Source: SXM604FM.DSPF lines 88-94; SXM604.RPG line 969 (INITV clear only).

---

## 9. User Stories

(Embedded in full from SXM604-User-Stories.md)

### US-001 | Secure Access to Achievement Test Schedule Creation

**As a** School administration user, **I want to** be sure that only authorised staff can
create achievement test schedules, **so that** schedules can only be created for schools
the user is authorised for. Priority: P0.

Acceptance criteria: SGM580 gate (type 'SCH', level 1+); silent exit on failure; SGM527
per-centre check on every Enter ("You are not authorised to access this school.").

Business Rules Covered: BR-001, BR-002, BR-003, BR-005.

### US-002 | Key One Achievement Test Schedule in a Single Screen

**As a** Exam administration user, **I want to** key one achievement test schedule --
centre, test date, studio, exam code, grade, times, and examiners -- in one screen,
**so that** the test session can be created quickly. Priority: P0.

Acceptance criteria: centre short name resolved; date validated (SGM525 + SST510), past
dates allowed; studio validated (GMSTD, type resolved via Exam Base); exam code must
exist (no exam-type restriction); grade must exist and match the exam; times required,
valid, ordered; no break fields; Schedule Batch Status displayed but not validated.

Business Rules Covered: BR-004, BR-006, BR-007, BR-008, BR-009, BR-010, BR-022.

### US-003 | Search Helpers for Centre, Studio, Exam Code, and Examiners

**As a** Exam administration user, **I want to** pick values from search screens instead
of remembering codes, **so that** I can key the schedule faster and with fewer errors.
Priority: P1.

Acceptance criteria: Cmd02 -> SGM526; Cmd03 -> SXM533 (not staged; failure shows a
mislabelled authority message); Cmd04 -> SXM505 (not staged); Cmd05/06/08 -> SXM546 for
slots 1/2/3 with type and name resolution.

Business Rules Covered: BR-016, BR-017, BR-018, BR-019.

### US-004 | Assign Up to Three Examiners with Validity Protection

**As a** Exam administration user, **I want to** assign up to three examiners (first
required, others optional) and have the system verify each one, **so that** only valid,
qualified, available examiners are scheduled. Priority: P0.

Acceptance criteria: examiner 1 required, 2 and 3 optional; each keyed examiner must
exist; type/name resolved; invigilate grade must cover exam and date; no duplicate
examiners across the three slots; date-based cross-school clash check only (no
same-school check, no time test -- deliberate per the program header); no quit-date check
in this module.

Business Rules Covered: BR-011, BR-012, BR-013, BR-014, BR-015.

### US-005 | Grade and Exam Integrity Rules

**As a** Exam administration user, **I want to** be blocked from scheduling a grade that
does not belong to the keyed exam, **so that** test schedules stay consistent with the
exam structure. Priority: P0.

Acceptance criteria: grade must exist (ERR,31) and match the exam (ERR,32); grade number
and description resolved for the schedule.

Business Rules Covered: BR-009.

### US-006 | Accept With Application-List Copy and Hand-Off to the Follow-On Chain

**As a** Exam administration user, **I want to** accept the validated schedule so the
system stages the related exam applications and creates the schedule, **so that** the
achievement test becomes part of the exam timetable. Priority: P0. Confidence: Low
(SXM601CL not staged).

Acceptance criteria: Cmd07 first runs VALID (copies matching SXMEAPL2 application rows
to WRKEXM after the SXMECA fundamental-flag/status test), then calls SXM601CL with the
full payload; 'KA' redisplays; other returns clear the form; Cmd01 exits without
accepting. Actual save behaviour: Unable to determine from source code (SXM601CL not
staged).

Business Rules Covered: BR-020, BR-021.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SXM604-ERD.md)

### 9A.1 Entity Overview

Fifteen files are referenced by the SXM604 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 for the examiner clash
scan). The **Exam Application List** (SXMEAPL2) and **Exam Work File** (WRKEXM) become
active on the Cmd07 accept path: VALID copies matching application rows into the work
file before SXM601CL is called. The remaining files are read-only reference masters used
for validation and name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan) | Examiner clash scan: non-void rows for the schedule date |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter |
| Exam Studio (search copy) | SXMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base + 2 categories | Exam-type description resolution (type, base, and two category values keyed) |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) | Exam code validation; exam number/name resolution |
| Grade Master Lookup | GMGRD (record format GRDL1) | SCSRC | Grade code | Grade validation, grade number/description, exam-match test |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves exam number of grade entries (VALID and CHKNER) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name (no quit-date check in this module) |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | VALID scan on Cmd07: candidate application rows |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | VALID gate: fundamental flag / application status test |
| Exam Work File | WRKEXM | -- | Keyed output | VALID writes matching application rows here on Cmd07 |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
    }
    EXAM_STUDIO_MASTER {
        numeric StudioNumber PK
        numeric SchoolNumber
        string StudioDescription
    }
    EXAM_BASE {
        string ExamType
        numeric BaseNumber
        numeric CategoryOne
        numeric CategoryTwo
        string BaseName
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    GRADE_MASTER_LOOKUP {
        string GradeCode PK
        numeric ExamNumber
        numeric GradeNumber
        string GradeDescription
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    EXAMINER_MASTER {
        numeric ExaminerNumber PK
        numeric ExaminerRealNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    CONTRACT_TEACHER_MASTER {
        numeric ContractTeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    EXAMINER_INVIGILATE_GRADE {
        numeric ExaminerNumber
        numeric GradeExamNumber
        numeric ValidFromDate
        numeric ValidToDate
    }
    EXAM_APPLICATION_LIST {
        numeric SchoolNumber
        numeric YearMonth
        numeric GradeNumber
        numeric ExamNumber
        numeric ApplicationNumber
        string ApplicationStatus
        string FundamentalFlag
    }
    EXAM_FUNDAMENTAL_FLAG {
        numeric ExamNumber PK
        string FundamentalFlag
        string ApplicationStatus
    }
    EXAM_WORK_FILE {
        numeric ApplicationNumber
        numeric ExamNumber
        string EntryType
        numeric GradeNumber
        numeric EntryNumber
        string ExamModel
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER }o--|| EXAM_STUDIO_MASTER : "held in studio"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_CODE_LOOKUP : "references exam"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--o{ EXAMINER_MASTER : "staffed by examiners"
    EXAM_STUDIO_MASTER }o--|| SCHOOL_MASTER : "located at school"
    EXAM_CODE_LOOKUP ||--o{ GRADE_MASTER_LOOKUP : "exam has grades"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER_LOOKUP : "grade entry"
    EXAM_APPLICATION_LIST }o--|| GRADE_MASTER_LOOKUP : "grade number"
    EXAM_APPLICATION_LIST }o--|| EXAM_FUNDAMENTAL_FLAG : "exam flag gate"
    EXAM_APPLICATION_LIST ||--o| EXAM_WORK_FILE : "copied by VALID"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Header (SXMSDH, record format SDHL3)

The exam schedule records. One scan: the examiner clash scan via SXMSDH record format
SDHL3 positioned at the schedule date. Rows with status 'V' are skipped and same-school
rows are skipped by design. Start/end times are NOT read by this module.

> **Gap:** the SXMSDH file source is not staged. Fields below are provable from SXM604.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via RTRENR key | Numeric 8,0 | Scan key | Converted from the keyed date via DAT507 |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped |
| Examiner Slot 1 | SXEEM1 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 2 | SXEEM2 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 3 | SXEEM3 | Numeric (inferred) | -- | Cross-school clash test |

#### 9A.3.2 Exam Studio Master (GMSTD; SXMSTD for the search check)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Studio Number | STDNO / key field | Numeric 3,0 (inferred) | PK with school (inferred) | The keyed Studio For Test |
| School Number | STRNO / key field | Numeric 3,0 (inferred) | PK with studio (inferred) | The entered centre |
| Studio Description | SXIDSC | Character (inferred) | -- | Displayed as STDDSC (Cmd03 path) |

#### 9A.3.3 Exam Base (GMBSE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type | SXITYP (key field 1) | Character/numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Number | SBASE (key field 2) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0; never re-keyed in this module |
| Category One | CAT (key field 3) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0 |
| Category Two | SCAT (key field 4) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0 |
| Base Name | SGBSNM | Character (inferred) | -- | Resolved into the exam-type display field (8 chars) |

#### 9A.3.4 Exam Code Lookup (SGMEXML1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM / chain field | Character 8 | PK (inferred) | The keyed/searched Examination Code |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Stored as EXMNUM; used in grade-match and invigilate checks |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

#### 9A.3.5 Grade Master Lookup (GMGRD, record format GRDL1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | GCODE / chain field | Character 8 (inferred) | PK (inferred) | The keyed Examination Grade |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number (ERR,32) |
| Grade Number | SXMGNU | Numeric (inferred) | -- | Stored as GRDNO; passed to SXM601CL |
| Grade Description | SXMGDS | Character (inferred) | -- | Displayed as GRDDSC |

#### 9A.3.6 School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Achievement Test Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

#### 9A.3.7 Examiner Master (SXMENR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2/EN3 / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher |

#### 9A.3.8 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

#### 9A.3.9 Examiner Invigilate Grade (SXMIVG)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero = 99999999 |

#### 9A.3.10 Exam Application List (SXMEAPL2)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNO / key field 1 | Numeric 3,0 (inferred) | PK part (inferred) | From RTRCAN |
| Year-Month | YYMM / key field 2 | Character 6 (inferred) | PK part (inferred) | Left 6 digits of the schedule YMD |
| Grade Number | SXGRDN | Numeric (inferred) | -- | Must equal the keyed grade number |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Resolved via GMGRD; must equal EXMNUM |
| Application Number | SXEAP# | Numeric (inferred) | -- | Copied to WRKEXM (WXEAP#) |
| Application Number (work) | SXNUMB | Numeric (inferred) | -- | Copied to WRKEXM (WXNUMB) |
| Entry Type | SXTYPE | Character (inferred) | -- | Copied to WRKEXM (WXTYPE) |
| Entry Number | SXEINS | Numeric (inferred) | -- | Copied to WRKEXM (WXEINS) |
| Exam Model | SXEMDL | Character (inferred) | -- | Copied to WRKEXM (WXEMDL) |

#### 9A.3.11 Exam Fundamental Flag (SXMECA)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM / chain field | Numeric 6,0 (inferred) | PK (inferred) | The scheduled exam number |
| Fundamental Flag | SXEASF | Character 1 (inferred) | -- | 'N' = not fundamental; widens the status test |
| Application Status | SXESTS | Character 1 (inferred) | -- | 'S'/'A' pass when flag is 'N'; 'A' always passes |

#### 9A.3.12 Exam Work File (WRKEXM)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Application Number | WXEAP# | Numeric (inferred) | From SXEAP# |
| Exam Number | WXNUMB | Numeric (inferred) | From SXNUMB |
| Entry Type | WXTYPE | Character (inferred) | From SXTYPE |
| Grade Number | WXGRDN | Numeric (inferred) | From SXGRDN |
| Entry Number | WXEINS | Numeric (inferred) | From SXEINS |
| Exam Model | WXEMDL | Character (inferred) | From SXEMDL |

Downstream consumer: Unable to determine from source code (SXM601CL not staged).

#### 9A.3.13 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDH -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains SXMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDH -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist; no exam-type restriction is applied. |
| R-003 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot must reference an existing examiner; clash scan compares slots against same-date other-school rows only. |
| R-005 | Exam Code Lookup | Grade Master Lookup | SGMEXML1 -> GMGRD (GRDL1) | One-to-many, read-only | Confirmed | The keyed grade code must exist and its exam number must equal the scheduled exam. |
| R-006 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master; other types to the contract teacher master. No quit-date check here. |
| R-007 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | At least one grade window must cover the exam date and exam. |
| R-008 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-009 | Exam Application List | Grade Master Lookup | SXMEAPL2 -> GMGRD | Many-to-one, read-only | Confirmed | VALID resolves each row's grade number to an exam and requires it to match the scheduled exam. |
| R-010 | Exam Application List | Exam Fundamental Flag | SXMEAPL2 -> SXMECA | Many-to-one, read-only | Confirmed | VALID gates each row on the fundamental flag / application status. |
| R-011 | Exam Application List | Exam Work File | SXMEAPL2 -> WRKEXM | One-to-many, write | Confirmed | VALID copies passing rows field-for-field on Cmd07. |
| R-012 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | Code-keyed view over the exam master family (not staged; inferred). |
| R-013 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| No same-school clash check | Deliberate per the program header: the teaching teacher usually assesses the candidates, and all candidates take the test at the same time in one studio. Same-school schedule rows are skipped by the clash scan. |
| No time-overlap test | Any other-school same-date row sharing an examiner blocks the entry, even if the times do not overlap. |
| No duplicate-schedule scan | The schedule-key klist (exam + centre + date + studio) is declared but unused; the duplicate-schedule message is never shown. |
| No exam-type restriction | The fundamental-exam test is commented out; any existing exam code is accepted. |
| VALID is live code | Unlike the fundamental module, VALID runs on every Cmd07 and writes WRKEXM; this is the only file write on a live path. |
| Grade/subject chain stops at grade | There is no subject dimension in this module (no subject file is referenced). |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher; any other type = contract teacher. Name resolution never errors on missing master rows. |
| Dates converted at runtime | Keyed dates displayed DD/MM/YYYY; the clash scan and VALID use YMD/YM numerics via DAT507. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Achievement Test Centre (every Enter) | Not blank; exists in School Master | "Examination Centre cannot be blank !" / "Examination Centre not found, please check !" |
| V-003 | SCRN1 | Achievement Test Centre (every Enter) | SGM527 authority for the user | "You are not authorised to access this school." |
| V-004 | SCRN1 | Achievement Test Date (every Enter) | Not blank; valid calendar date (SGM525); SST510 check | "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message |
| V-005 | SCRN1 | Studio For Test (every Enter) | Not blank; exists in Studio Master | "Examination Studio must not be blank !" / "Examination Studio not found, please check !" |
| V-006 | SCRN1 | Examination Code (every Enter) | Not blank; exists in Exam Code Lookup (no type restriction) | "Examination Code must not be blank !" / "Examination Code not found, please check !" |
| V-007 | SCRN1 | Examination Grade (every Enter) | Not blank; exists in Grade Master; grade's exam matches exam code | "Examination Grade must not be blanks !" / "Examination Grade not exist, please check !" / "Examination Grade and Exam Code not match, please check !" |
| V-008 | SCRN1 | Start / End Time | Not blank; valid 0-2359 with minutes 00-59; end > start | "Schedule Start/End Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later than Start Time !" |
| V-009 | SCRN1 | Examiner 1 | Not blank; exists in Examiner Master | "Examiner Number must not be blank !" / "Examiner not exist, please check !" |
| V-010 | SCRN1 | Examiner 2 / 3 (when keyed) | Exists in Examiner Master | "Examiner not exist, please check !" |
| V-011 | SCRN1 | Each examiner | Invigilate grade valid for exam and date | "Examiner not allow to invigilate this exam, please check!" |
| V-012 | SCRN1 | Examiner slots | No examiner repeated across the three slots | "Duplicate Examiner, please check !" |
| V-013 | SCRN1 | Examiner clash | No other-school same-date schedule with the same examiner (no time test) | "Examiner schedule clashes with other school,please check !" |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Test schedule session | Screen transaction | The keyed schedule (centre, date, studio, exam, grade, window, up to 3 examiners) |
| Validation chain | Inline logic | 13 ordered checks protecting schedule integrity |
| Search helpers | External programs | SGM526, SXM533, SXM505, SXM546 value pickers |
| VALID routine | Inline subroutine | Copies matching exam-application rows to the work file on Cmd07 |
| Accept hand-off | External program call | SXM601CL receives the validated payload on Cmd07 |

---

## 12. Database Analysis

### 12.1 SXMSDH (Exam Schedule Header, record format SDHL3)

Read via SETLL/READE positioned at the schedule YMD for the examiner clash scan. Fields
touched: SXSSTS, SXSSTR, SXEEM1/2/3. Definition not staged.

### 12.2 GMSTD / SXMSTD (Exam Studio Master)

Chained for studio validation (GMSTD) and the Cmd03 search check (SXMSTD). Fields
touched: studio description (SXIDSC). Definitions not staged.

### 12.3 GMBSE (Exam Base)

Chained via RTRBSE (type + base + 2 categories, all initialised to 0) to resolve the
exam-type description (SGBSNM, 8 chars). Definition not staged.

### 12.4 SGMEXML1 (Exam Code Lookup)

Chained on the exam code; fields touched: SXMNUM, SXMNAM. Definition not staged.

### 12.5 GMGRD (Grade Master, record format GRDL1)

Chained on the grade code; fields touched: SXMNUM (exam match), SXMGNU (grade number),
SXMGDS (grade description). Also chained (unrenamed) from VALID and CHKNER. Definition
not staged.

### 12.6 TBLSTR (School Master)

Chained on the centre; fields touched: STSHRT. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.7 SXMENR / STCMST / SXMTCH (Examiner, Teacher, Contract Teacher Masters)

Examiner chained for existence/type/real number; teacher/contract-teacher chained for
name parts (SST508). No quit-date read. SXMTCH address fields widened 30 -> 40 chars on
18 Feb 2011 (recompile note). Definitions not staged.

### 12.8 SXMIVG (Examiner Invigilate Grade)

Scanned per examiner for validity windows; GMGRD chained to resolve the grade's exam
number. Definitions not staged.

### 12.9 SXMEAPL2 (Exam Application List)

Scanned by VALID on Cmd07 (school + YYMM); rows matched on grade number, exam, and the
SXMECA gate are copied to WRKEXM. Definition not staged.

### 12.10 SXMECA (Exam Fundamental Flag)

Chained on the exam number inside VALID; fields touched: SXEASF (fundamental flag),
SXESTS (application status). Definition not staged.

### 12.11 WRKEXM (Exam Work File)

Written by VALID on Cmd07 (the module's only live write). Fields touched: WXEAP#,
WXNUMB, WXTYPE, WXGRDN, WXEINS, WXEMDL. Definition not staged.

### 12.12 MENUCTL (System Control)

Chained on key 1 for CTLCTR/CTLSCR. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.13 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See section 9A.2 for the full mermaid ERD source.)

---

## 13. Data Flow

1. User profile -> SGM580 -> internal user number -> SXM604 parameter (single).
2. Keyed screen values -> validation chain reading TBLSTR, SGMEXML1, GMBSE, GMSTD, GMGRD,
   SXMENR, STCMST/SXMTCH, SXMIVG, SXMSDH.
3. Cmd07: SXMEAPL2 scan + GMGRD/SXMECA chains -> WRKEXM write (VALID).
4. Validated payload -> SXM601CL (Cmd07). No other file writes by SXM604.
5. MENUCTL -> screen header/footer. DATE10/DAT507 -> current date display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM604FM)

| Screen Field | Row/Col | Type | Notes |
|---|---|---|---|
| Program ID 'SXM604' | 1,2 | Constant | Header |
| System name centred (CTLCTR) | 1,18 | Output | From MENUCTL |
| Title 'Create New Achievement Test Schedule' | 2,18 | Constant | Header |
| Date / Time | 1-2,65 | Output | System date (SCDATE) and clock (TIME) |
| Footer title (CTLSCR) | 21,2 | Output | From MENUCTL, underlined |
| ERROR message | 20,11 | Output 60A | Red error line |
| Achievement Test Centre (STRNO) | 4,33 | Input 3Y 0B | Required; Cmd02 fills |
| Centre name (CTRNAME) | 4,37 | Output 8A | STSHRT |
| Achievement Test Date (SCHDTE) | 6,31 | Input 8Y 0B | Edit '  /  /    ' (DD/MM/YYYY) |
| Studio For Test (STDNO) | 8,31 | Input 3Y 0B | Required; Cmd03 fills |
| Studio description (STDDSC) | 8,35 | Output 40A | Blue |
| Examination Code (EXAM) | 10,31 | Input 8A B | Required; Cmd04 fills |
| Exam description (EXMDSC) | 10,40 | Output 40A | Pink |
| Examination Grade (GCODE) | 11,31 | Input 8A B | Required; yellow field |
| Grade description (GRDDSC) | 11,40 | Output 40A | Resolved from GRDL1 |
| Schedule Start Time (SSTIME) | 13,31 | Input 4Y 0B | Edit '  :  ' |
| Schedule End Time (SETIME) | 13,64 | Input 4Y 0B | Edit '  :  ' |
| Schedule Batch Status (SCHSTS) | 18,31 | Input 1A | NOT validated; purpose unknown |
| Batch status description (STSDSC) | 18,33 | Output 15A | Blue |
| Examiner 1 number (EN1) | 15,31 | Input 8Y 0B | Required; turquoise |
| Examiner 1 real#/type/name (EXMN1/EXMNT1/EXNER1) | 15,40/46/48 | Output | Resolved |
| Examiner 2 block | 16 | Input/Output | Optional |
| Examiner 3 block | 17 | Input/Output | Optional; Cmd08 fills |
| Command labels | 22-24 | Constant | Cmd01 Return, Cmd02 Srch Exam Store, Cmd03 Srch Studio, Cmd04 Srch Exam, Cmd05 Srch Exmner1, Cmd06 Srch Exmner2, Cmd07 Grouping/Accept (red), Cmd08 Srch Exmner3 |

Highlighting: indicators 21-37 mark the failing field group (row-level DSPATR RI/PC with
turquoise color).

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM604CL | Auth gate | Available (SCSRC) |
| DATE10 | SXM604 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM604 | Date conversion DMY<->YMD | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM526 | SXM604 (Cmd02) | Authorised school search | Available (_SUBPROGRAMS) |
| SXM533 | SXM604 (Cmd03) | Studio search | Not found |
| SXM505 | SXM604 (Cmd04) | Exam code search | Not found |
| SXM546 | SXM604 (Cmd05/06/08) | Examiner search | Available (staged folder) |
| SST508 | SXM604 | Name formatting | Available (_SUBPROGRAMS) |
| SGM525 | SXM604 | Calendar date validation | Available (_SUBPROGRAMS) |
| SST510 | SXM604 | Second date check with message | Available (_SUBPROGRAMS) |
| SGM527 | SXM604 | School authority check | Available (_SUBPROGRAMS) |
| SXM601CL | SXM604 (Cmd07) | Accept hand-off | Not found |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SXM604FM | SCRN1 | SXM604 |

---

## 17. Error Handling

- All validation errors go to the SCRN1 error line (row 20, col 11, red) via the ERR
  compile-time array (32 entries); the failing field group is highlighted with indicators
  21-37; the screen redisplays with the user's input intact.
- SST510 supplies its own message text (ERRMSG field) which is shown verbatim.
- The controller fails silently on an auth failure (no message).
- Eight declared messages are never shown: ERR,12-17 (break messages, no break fields),
  ERR,22 (never assigned), ERR,25 (past-date check not implemented), ERR,26 (no
  duplicate-schedule scan in this module), ERR,29 (fundamental test commented out).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM604') from SXM604CL |
| Access level | Hardcoded 1 in SXM604CL |
| Per-school authority | SGM527 on every Enter (ERR,27; added 09 Mar 2012) |
| Internal user number | SGM580 output passed as the single parameter INNUMB |
| Write authority | WRKEXM written by VALID on Cmd07 (only live write) |
| Failure behaviour | Silent exit on auth failure |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM604CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM604 screen program]
    RPG --> DT1[DATE10]
    RPG --> DT2[DAT507]
    RPG --> S526[SGM526 school search]
    RPG --> S533[SXM533 studio search - Not found]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> S546[SXM546 examiner search x3]
    RPG --> ST8[SST508 name format]
    RPG --> S525[SGM525 date check]
    RPG --> ST10[SST510 date check]
    RPG --> S527[SGM527 authority]
    RPG --> S601[SXM601CL accept hand-off - Not found]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launches SXM604CL |
| 1 | SXM604CL | Auth + call |
| 2 | SXM604 | Screen program |
| 3 | SGM526, SXM533, SXM505, SXM546, SST508, SGM525, SST510, SGM527, DATE10, DAT507, SXM601CL | Callee programs |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM604CLC[SXM604CL.CLP] --> SXM604R[SXM604.RPG]
    SXM604R --> SXM604FM[SXM604FM.DSPF]
    SXM604R --> MENUCTL[MENUCTL.pf]
    SXM604R --> TBLSTR[TBLSTR.pf]
    SXM604R --> SXMENR[SXMENR]
    SXM604R --> STCMST[STCMST]
    SXM604R --> SXMTCH[SXMTCH]
    SXM604R --> GMSTD[GMSTD]
    SXM604R --> SXMSTD[SXMSTD]
    SXM604R --> GMBSE[GMBSE]
    SXM604R --> SGMEXML1[SGMEXML1]
    SXM604R --> GMGRD[GMGRD]
    SXM604R --> SXMSDH[SXMSDH]
    SXM604R --> SXMIVG[SXMIVG]
    SXM604R --> SXMEAPL2[SXMEAPL2]
    SXM604R --> SXMECA[SXMECA]
    SXM604R --> WRKEXM[WRKEXM write]
```

---

## 21. Logical Architecture

Three layers: (1) CL controller for authentication; (2) OPM RPG III full-screen program
carrying the entire validation chain inline plus the live VALID routine; (3) external
utility/search/accept programs. Persistence is split: VALID writes WRKEXM directly on
Cmd07; schedule creation itself is delegated to SXM601CL -- this module's screen path is
otherwise a pure validation and hand-off front end.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.13 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The validation chain is ~450 lines of inline RPG III with 32 message slots, indicator
groups up to 37, and 15 chained/scanned files. The program shares large duplicated blocks
with the other create-module variants (SXM544, SXM619), so fixes must be applied in
several places. The examiner name-resolution block is duplicated six times (3 Cmd
handlers + 3 validation blocks).

### 23.2 Notable Patterns

- SETLL/READE key-list scan (RTRENR) for the clash check; chains everywhere else.
- Compile-time ERR array indexed by number (MOVEL ERR,n ERROR).
- Indicator-group highlighting (SETON 3435 style) for multi-field errors.
- Type dispatch on examiner type ('1' teacher vs contract) duplicated six times.
- VALID is LIVE here (unlike SXM619 where the equivalent is dead code) -- the only live
  write path in the module.
- Unused klists: RTRSHE (schedule duplicate scan) and TYPCDE are declared but never used.

### 23.3 Missing Documentation

- SXM601CL, SXM533, SXM505 not staged -- accept and two search flows undocumented.
- All exam master/schedule file layouts not staged.
- Schedule Batch Status field purpose unknown (no logic reads it).

### 23.4 Commented-out / Removed Code

| Location | Code | Note |
|---|---|---|
| Line 41 | SCHUAL file declaration | 09032F: per-store user-access file removed |
| Lines 361-373 | KEYSTR CHAIN SCHUAL block | 09032C: replaced by unconditional SGM527 check |
| Lines 441-445 | SGBNUM=104 fundamental test (ERR,29) | Commented out -- no exam-type restriction |
| Line 421 | MOVEL STDDSC in validation | Commented out (type resolution only) |
| Lines 719, 727, 927, 933, 939 | MOVEL*BLANKS EXNER-n in duplicate/grade errors | Commented out |

Additional observation: the Cmd03 studio-search failure shows ERR,24 ("You are not
authorised to access this school."), which mislabels a studio lookup failure.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read | Available (CTLSRC; staged _SUBPROGRAMS) |
| TBLSTR | Read | Available (staged _SUBPROGRAMS) |
| GMSTD | Read | Not found |
| SXMSTD | Read | Not found |
| GMBSE | Read | Not found |
| SGMEXML1 | Read | Not found |
| GMGRD (recfmt GRDL1) | Read | Not found |
| SXMSDH (recfmt SDHL3) | Read (scan) | Not found |
| SXMENR | Read | Not found |
| STCMST | Read | Not found |
| SXMTCH | Read | Not found |
| SXMIVG | Read (scan) | Not found |
| SXMEAPL2 | Read (scan, VALID) | Not found |
| SXMECA | Read (VALID) | Not found |
| WRKEXM | Write (VALID) | Not found |
| SCHUAL | Commented out | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM604CL / SXM604 / SXM604FM | This module (staged) |
| SGM580 | Available (SCSRC) |
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM526 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| SGM527 | Available (staged _SUBPROGRAMS) |
| SST508 | Available (staged _SUBPROGRAMS) |
| SST510 | Available (staged _SUBPROGRAMS) |
| SXM546 | Available (staged folder SXM546_Examiner_Invigilate_Grade_Enquiry) |
| SXM533 | Not found |
| SXM505 | Not found |
| SXM601CL | Not found |
| TBLF03 / TBLF04 | Available (CTLSRC/MMSRC) -- declared as PLIST in SXM604 but never called |

### A.3 Display Files

| File | Record Formats | Availability |
|---|---|---|
| SXM604FM | SCRN1 | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

16 database files referenced (15 live + 1 commented-out), 12 external programs called
(3 Not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM604CL.CLP | 32 | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604CL.CLP |
| SXM604.RPG | 1019 | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604.RPG |
| SXM604FM.DSPF | 140 | 01_SOURCE_FILE\SXM604CL_Create_Achievement_Test_Schedule\SXM604FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; sections 8/9/9A embed BR wiki, user stories, and full ERD |

---

## Appendix D: Program Call Matrix

### D.1 SXM604CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | BIBASSRC/SCSRC |
| SXM604 | Screen program | This folder |

### D.2 SXM604 (11 active external calls)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion | _SUBPROGRAMS\DAT507.rpg |
| SGM526 | Cmd02 school search | _SUBPROGRAMS\SGM526.rpg |
| SXM533 | Cmd03 studio search | Not found |
| SXM505 | Cmd04 exam code search | Not found |
| SXM546 | Cmd05/06/08 examiner search (x3) | Staged folder SXM546_* |
| SST508 | Name formatting (x6) | _SUBPROGRAMS\SST508.rpg |
| SGM525 | Date check | _SUBPROGRAMS\SGM525.rpg |
| SST510 | Date check + message | _SUBPROGRAMS\SST510.rpg |
| SGM527 | Authority check | _SUBPROGRAMS\SGM527.rpg |
| SXM601CL | Cmd07 accept hand-off | Not found |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| External programs called (active) | 11 distinct |
| Not-found dependencies | 3 (SXM533, SXM505, SXM601CL) |
| Database files (live references) | 15 |
| Validation messages (declared) | 32 |
| Validation messages (actually shown) | 24 |

---

*End of SXM604 Complete Functional Specification (Business View v2.0)*
*All statements traced to staged source: SXM604CL.CLP, SXM604.RPG, SXM604FM.DSPF*
*Document standard: Business View v2 | December 2026*