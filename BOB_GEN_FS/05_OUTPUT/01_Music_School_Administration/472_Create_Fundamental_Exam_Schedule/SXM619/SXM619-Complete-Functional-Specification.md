# SXM619 -- Create Fundamental Exam Schedule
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

The Create Fundamental Exam Schedule module (S472, program SXM619 under controller
SXM619CL) lets an authorised exam-administration user create ONE subject-level schedule
session for the written fundamental exam: centre, date, studio, exam code (restricted to
the fundamental exam, course base 104), examination grade, subject to schedule, start/end
times, and up to two examiners. A written fundamental exam has multiple schedules created
by subjects; this module creates them one subject at a time. The inline validation chain
covers centre authority, date validity, studio/exam/grade/subject integrity, times,
examiner existence, invigilate-grade validity, duplicate examiners, and a date-based
cross-school examiner clash scan (no time-overlap test, no duplicate-schedule scan --
differences from the general Create New module). Cmd07 (Grouping/Accept) hands the
validated payload to SXM621CL, which is not staged; SXM619 itself writes nothing on any
live code path.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM619CL.CLP | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619CL.CLP | CL controller (auth + call) |
| SXM619.RPG | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619.RPG | Main screen program (954 lines, OPM RPG III; header: "COPY FROM SXM600", 13 Oct 2009) |
| SXM619FM.DSPF | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619FM.DSPF | Display file (single record format SCRN1) |

### 1.2 Scope

In scope: the entry screen, all validation rules, the search helpers' call interfaces, and
the Cmd07 hand-off. Out of scope (not staged): SXM621CL (accept/save), SXM620 (subject
search), SXM533 (studio search), SXM505 (exam code search), and all physical file layouts
of the exam masters.

---

## 2. Program Overview

### 2.1 SXM619CL -- CL Controller

Retrieves the IBM i user profile (RTVUSRPRF), calls SGM580 with program type 'SCH',
MINLVL 1, PRGNM 'SXM619'; if the returned code is not 'OK' the program ends. Otherwise it
calls SXM619 passing only the internal user number (INNBR). MINLVL is hardcoded to 1.

### 2.2 SXM619 -- Create Fundamental Exam Schedule RPG

OPM RPG III full-screen program, copied from SXM600 (Oct 2009). Parameter interface:
INNUMB (user number). Structure:

- Initialisation: chain MENUCTL; DATE10 + DAT507 for the current YMD; clear variables
  (INITV subroutine, includes GCODE/GRDDSC/SUBJET/SUBDSC).
- Display loop (START tag): EXFMT SCRN1; clear error/indicators; route on last key.
- Command handlers: KB (Cmd02, SGM526 school search), KC (Cmd03, SXM533 studio search),
  KD (Cmd04, SXM505 exam code search), KE/KF (Cmd05/06, SXM546 examiner searches for
  slots 1/2), KH (Cmd08, grade re-check then SXM620 subject search).
- Validation chain (inline): centre, authority (SGM527), date (SGM525 + SST510), studio
  (GMSTD + GMBSE), exam code (SGMEXML1 + fundamental test SGBNUM=104), exam grade (GRDL1 +
  exam match), subject (CHKSUJ over SXMSUJ), times, examiner 1/2 (SXMENR + STCMST/SXMTCH +
  SST508), invigilate grade (CHKNER over SXMIVG + GMGRD), duplicate examiner, clash scan
  (SXMSDH/SDHL3 by date, same-school skipped, no time test).
- Cmd07 (KG): CALL SXM621CL with 12 parameters; 'KA' redisplays, otherwise INITV reset.
- END: SETON LR.
- Subroutines: VALID (dead code -- call site commented out at line 723; reads SXMEAPL2,
  chains GMGRD and SXMECA, writes WRKEXM), CHKNER (invigilate-grade check), INITV (clear
  all fields), CHKSUJ (subject validity over SXMSUJ).

### 2.3 SXM619FM -- Display File

Single record format SCRN1 (24x80), title 'Create Written Fundamental Schedule'. Fields:
system date (SCDATE, output), Examination Centre (STRNO), centre short name (CTRNAME,
output), Examination Date (SCHDTE), Examination Studio (STDNO), studio description
(STDDSC, output), Examination Code (EXAM), exam description (EXMDSC, output), Examination
Grade (GCODE), grade description (GRDDSC, output), Subject To Schedule (SUBJET), subject
description (SUBDSC, output), start/end times (SSTIME/SETIME), two examiner blocks
(EN1-2 keyed; EXMN1-2, EXMNT1-2, EXNER1-2 output), error line (ERROR, row 19 col 11,
red), note at row 20: '*Written Fundamental Exam will have multiple schedule created by
Subjects'. Function keys CF01-CF08 mapped to the command labels.

---

## 3. Functional Specification

### 3.1 SXM619CL -- User Authentication and Program Launch

Silent SGM580 gate (type 'SCH', MINLVL 1); on failure end silently. On success, call
SXM619 with the resolved user number (single parameter).

### 3.2 SXM619 -- Mainline Initialisation

Chain MENUCTL for header/footer; retrieve the current date with century (DATE10) and
convert to YMD (DAT507); initialise all fields via INITV.

### 3.3 SXM619 -- SCRN1 Command Key Routing

| Key | Handler | Action |
|---|---|---|
| Cmd01 | KA | End program |
| Cmd02 | KB | SGM526 authorised school search; fill centre |
| Cmd03 | KC | SXM533 studio search; fill studio/type/model; XMSTD check |
| Cmd04 | KD | SXM505 exam code search; fill code; SGMEXML1 name resolution |
| Cmd05 | KE | SXM546 examiner search -> slot 1; resolve type/name |
| Cmd06 | KF | SXM546 examiner search -> slot 2; resolve type/name |
| Cmd07 | KG | CALL SXM621CL with full payload; 'KA' redisplay, else reset |
| Cmd08 | KH | Grade re-check (errors 30/31/32); SXM620 subject search; fill subject + description |

### 3.4 SXM619 -- Enter Validation Chain

Runs in fixed order on every Enter that is not a command exit (first failure wins):

1. Centre blank -> ERR,1; centre not in TBLSTR -> ERR,2 (else CTRNAME = STSHRT).
2. SGM527 authority for the centre -> ERR,27 if not 'Y'. (SCHUAL check commented out
   09032C.)
3. Date blank -> ERR,3; SGM525 invalid -> ERR,4; SST510 reject -> its message.
   Past-date rejection commented out. Convert to SCHYMD/YYMM.
4. Studio blank -> ERR,5; GMSTD chain (RTRSTD) not found -> ERR,6; found -> GMBSE chain
   (RTRBSE) -> ITYPE = SGBSNM.
5. Exam code blank -> ERR,7; SGMEXML1 chain: SGBNUM must be 104 (fundamental) else
   ERR,29; not found -> ERR,8; found -> EXMNUM/EXMDSC.
6. Grade blank -> ERR,30; GRDL1 chain not found -> ERR,31; grade exam must equal EXMNUM
   else ERR,32; found -> GRDNO = SXMGNU, GRDDSC = SXMGDS.
7. CHKSUJ: subject blank -> ERR,33; SXMSUJ chain (KEYSUB = GRDNO+SUBJET) not found ->
   ERR,34; found -> SUBDSC = SXSDSC.
8. Start time blank -> ERR,9; invalid -> ERR,18. End time blank -> ERR,10; invalid ->
   ERR,18. End <= start -> ERR,11. (No break fields in this module.)
9. Examiner 1: blank -> ERR,19; SXMENR not found -> ERR,21; type dispatch name resolution
   (NO quit-date check in this copy); CHKNER grade check -> ERR,20.
10. Examiner 2: optional; same checks (ERR,21 when keyed and not found; ERR,20 grade).
11. Duplicate examiner EN1=EN2 -> ERR,23.
12. Clash scan: SETLL/READE SXMSDH/SDHL3 at SCHYMD; skip 'V'; skip same school; EN1/EN2
    vs SXEEM1/2/3 -> ERR,28. NO time-overlap test.

### 3.5 SXM619 -- Cmd07 Hand-Off

CALL SXM621CL passing INNUMB, STRNO, STDNO, EXMNUM, GRDNO, SCHDTE, SSTIME, SETIME, EN1,
EN2, SUBJET, CMDKEY(2). CMDKEY='KA' -> redisplay; else EXSR INITV (clear form). SXM621CL
internals: Unable to determine from source code (not staged).

### 3.6 SXM619 -- Dead Code: VALID Subroutine

Reads SXMEAPL2 (RTRCAN = school + YYMM; rows whose grade matches GRDNO), chains GMGRD
(exam match), branches on SXMECA (SXEASF='N' with SXESTS 'S'/'A', else SXESTS='A'),
writes WRKEXM. The only call site ("EXSR VALID", line 723) is commented out.

---

## 4. Logical Application Structure

```
SXM619CL (CL)
  +-- SGM580            auth gate
  +-- SXM619 (RPG)
        +-- DATE10 / DAT507 / SGM525 / SST510   date utilities
        +-- SGM526     Cmd02 school search
        +-- SXM533     Cmd03 studio search      [Not found]
        +-- SXM505     Cmd04 exam code search   [Not found]
        +-- SXM546     Cmd05/06 examiner search
        +-- SXM620     Cmd08 subject search     [Not found]
        +-- SST508     name formatting
        +-- SGM527     school authority
        +-- SXM621CL   Cmd07 accept hand-off    [Not found]
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu launch -> SXM619CL -> SGM580 gate -> SXM619.
2. Blank form displayed; user keys/searches centre, date, studio, exam code (fundamental
   only), grade, subject, times, and up to two examiners.
3. Every Enter re-runs the validation chain; first failure shows its message and
   highlights the failing field group.
4. Cmd07 after full validation -> SXM621CL hand-off; Cmd01 exits.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Create Fundamental Exam Schedule] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM619: blank screen with system date, ready for entry]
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
    N -- yes --> P{Exam code keyed, exists, and is the fundamental exam?}
    P -- no --> Q[Exam code error or fundamental-only error] --> D
    P -- yes --> R{Grade keyed, exists, and matches exam?}
    R -- no --> S[Grade error] --> D
    R -- yes --> T{Subject keyed and valid for grade?}
    T -- no --> U[Subject error] --> D
    T -- yes --> V{Start/end times valid and ordered?}
    V -- no --> W[Time error] --> D
    V -- yes --> X{Examiner 1 keyed and exists, 2 exists?}
    X -- no --> Y[Examiner error] --> D
    X -- yes --> Z{Invigilate grade covers exam and date?}
    Z -- no --> AA[Not allowed to invigilate error] --> D
    Z -- yes --> AB{No duplicate examiner in slots?}
    AB -- no --> AC[Duplicate examiner error] --> D
    AB -- yes --> AD{No other-school same-date schedule with same examiner?}
    AD -- no --> AE[Examiner clash error] --> D
    AD -- yes --> AF{Cmd07 pressed?}
    AF -- no --> D
    AF -- yes --> AG[Call SXM621CL with full schedule payload]
    AG --> AH{Return KA?}
    AH -- yes --> D
    AH -- no --> AI[Clear all fields, reset screen] --> D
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
entry.

### 6.4 Fundamental Gate
The exam's course base number (SGBNUM) must equal the literal 104; otherwise ERR,29.

### 6.5 Grade/Subject Chain
Grade code -> grade number -> subject code; each step validates against its master before
the next runs, and Cmd08 repeats the grade check before the subject search.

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
| Invigilate grade window | Valid / Expired | Date window covers exam date? | Zero expiry = no expiry (99999999) |

---

## 8. Business Rules

(Embedded in full from SXM619-Business-Rules-Wiki.md)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM619CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SXM619') before launching SXM619. If the check fails, the
program ends silently with no message. Pass: the schedule screen opens. Fail: the program
exits silently and the user returns to the calling menu.
Source: SXM619CL.CLP lines 21-24.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM619CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 to SXM619 as its only
parameter; the screen program uses it for the school-authority check.
Source: SXM619CL.CLP line 30; SXM619.RPG lines 49-50.

### BR-004: Examination Centre Is Required and Must Exist

On every Enter the Examination Centre (school number) must be keyed and must exist in the
School Master. When found, the centre short name is displayed beside the field. Fail:
"Examination Centre cannot be blank !" / "Examination Centre not found, please check !".
Source: SXM619.RPG lines 337-349.

### BR-005: User Must Be Authorised for the Examined Centre

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the entered school. If SGM527 does not return 'Y', the entry is
rejected. (The older per-store user-access file check SCHUAL was commented out in March
2009 in this copy.) Fail: "You are not authorised to access this school."
Source: SXM619.RPG lines 351-364.

### BR-006: Examination Date Is Required and Must Be a Valid Calendar Date

The Examination Date must be keyed, must pass the shared calendar-date check (SGM525), and
must pass a second shared date check (SST510) that supplies its own message text on
rejection. Scheduling on past dates is allowed (the past-date check is commented out,
inherited from SXM544's 2003 change). Fail: "Schedule Date cannot be blank !" / "Invalid
Date keyed in !" / SST510 message.
Source: SXM619.RPG lines 368-393 and 404-411.

### BR-007: Examination Studio Is Required and Must Exist

The Examination Studio number must be keyed and must exist in the Studio Master (the
validation chain chains GMSTD; the Cmd03 search helper checks XMSTD). When found, the exam
type / base name is resolved through the Exam Base file. Fail: "Examination Studio must
not be blank !" / "Examination Studio not found, please check !".
Source: SXM619.RPG lines 413-435 and 146-171.

### BR-008: Examination Code Must Exist and Must Be the Fundamental Exam

The Examination Code must be keyed and must exist in the Exam Code Lookup (SGMEXML1). In
addition, its course base number must equal 104 -- only the fundamental (written) exam may
be scheduled here. Fail: "Examination Code must not be blank !" / "Examination Code not
found, please check !" / "Only Fundamental Exam is allowed for SCHEDULE !".
Source: SXM619.RPG lines 437-457.

### BR-009: Examination Grade Is Required, Must Exist, and Must Match the Exam

The Examination Grade code must be keyed, must exist in the Grade Master lookup (record
format GRDL1), and the grade's exam number must equal the scheduled exam number. The grade
number and grade description are resolved for the schedule. Fail: "Examination Grade must
not be blanks !" / "Examination Grade not exist, please check !" / "Examination Grade and
Exam Code not match, please check !".
Source: SXM619.RPG lines 461-481.

### BR-010: Subject To Schedule Is Required and Must Be a Valid Subject for the Grade

The Subject To Schedule code must be keyed and must exist in the Exam Subject file
(SXMSUJ) keyed by grade number + subject code. The subject description is displayed when
found. The same check runs inside the Cmd08 subject search so the picked subject is always
consistent with the keyed grade. Fail: "Subject To Schedule must not be blank !" /
"Subject To Schedule is inCorrect, please check !".
Source: SXM619.RPG CHKSUJ subroutine lines 899-917 and lines 290-331.

### BR-011: Schedule Start and End Times Are Required and Ordered

Both times must be keyed. Each must be a valid time (0 to 2359 with minutes 00-59). The
end time must be later than the start time. This module has NO break-window fields. Fail:
"Schedule Start/End Time must not be blank !" / "Invalid Time entered !" / "Schedule End
Time must be later than Start Time !".
Source: SXM619.RPG lines 485-535.

### BR-012: Examiner 1 Is Required; Examiner 2 Is Optional but Must Exist

Examiner slot 1 must be filled; slot 2 may be blank. Each keyed examiner number must exist
in the Examiner Master (SXMENR). There is no third examiner slot. Fail: "Examiner Number
must not be blank !" / "Examiner not exist, please check !".
Source: SXM619.RPG lines 539-557 and 598-614.

### BR-013: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

Each existing examiner is classified by type from the Examiner Master. Type '1' means a
teacher: the name is resolved from the Teacher Master (STCMST) through SST508. Any other
type means a contract teacher: the name is resolved from the Contract Teacher Master
(SXMTCH) through SST508. If the underlying master record is missing, the name is left blank
(no error). NOTE: unlike the general module, this program does NOT check the teacher quit
date.
Source: SXM619.RPG lines 560-590.

### BR-014: Examiner Must Hold a Valid Invigilate Grade for This Exam

Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid window
covers the examination date and whose grade entry (via the Grade Master, GMGRD) matches
the exam being scheduled. Expiry date zero means "no expiry" (treated as 99999999). Fail:
"Examiner not allow to invigilate this exam, please check!".
Source: SXM619.RPG CHKNER subroutine lines 810-860.

### BR-015: No Duplicate Examiner Within the Schedule

The same examiner number may not be keyed in both examiner slots. Fail: "Duplicate
Examiner, please check !".
Source: SXM619.RPG lines 656-661.

### BR-016: Examiner Cross-School Clash Check (Date-Based, No Time Test)

The program scans the schedule file (SXMSDH, record format SDHL3) for all non-void rows on
the SAME examination date. Rows for the SAME school are skipped. For rows at OTHER schools,
if either of the new schedule's examiners appears in any of the row's three examiner slots,
the entry is rejected. IMPORTANT: this module performs NO time-overlap test -- any
other-school schedule for the same date with the same examiner in any slot blocks the
entry, even if the times do not overlap. Fail: "Examiner schedule clashes with other
school,please check !".
Source: SXM619.RPG lines 665-713.

### BR-017: Cmd02 Search for Authorised Exam School/Store

Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user. If a school
number is returned, it is copied into the Examination Centre field and the screen refreshes
(the centre short name is resolved from the School Master).
Source: SXM619.RPG lines 130-142.

### BR-018: Cmd03/Cmd04/Cmd05/Cmd06/Cmd08 Search Helpers

Cmd03 opens the studio search (SXM533); Cmd04 opens the exam code search (SXM505);
Cmd05/Cmd06 open the examiner search (SXM546) for examiner 1/2; Cmd08 opens the
grade-subject search (SXM620): it first re-verifies the keyed Examination Grade
(existence and exam match, errors 30/32/31), then calls SXM620 with the grade code and
grade number, and fills the Subject To Schedule code with its description resolved from
the Exam Subject file. SXM546 is staged in its own module folder; SXM533, SXM505 and SXM620
are not staged.
Source: SXM619.RPG lines 146-331.

### BR-019: Cmd07 (Grouping/Accept) Hands the Schedule to SXM621CL

After validation passes, pressing Cmd07 calls SXM621CL with 11 parameters (user number,
centre, studio, exam number, grade number, date, start time, end time, examiner 1, examiner
2, subject) plus a command-key slot. If SXM621CL returns 'KA' the screen redisplays
unchanged; otherwise all entry fields are cleared. The actual grouping/accept/save
behaviour is inside SXM621CL, which is NOT staged: Unable to determine from source code.
Source: SXM619.RPG lines 721-746.

### BR-020: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM619.RPG lines 126, 750-751.

---

## 9. User Stories

(Embedded in full from SXM619-User-Stories.md)

### US-001 | Secure Access to Fundamental Schedule Creation

**As a** School administration user, **I want to** be sure that only authorised staff can
create fundamental exam schedules, **so that** schedules can only be created for schools
the user is authorised for. Priority: P0.

Acceptance criteria: SGM580 gate (type 'SCH', level 1+); silent exit on failure; SGM527
per-centre check on every Enter ("You are not authorised to access this school.").

Business Rules Covered: BR-001, BR-002, BR-003, BR-005.

### US-002 | Key One Subject-Level Fundamental Exam Schedule

**As a** Exam administration user, **I want to** key one fundamental exam schedule per
subject -- centre, date, studio, exam code, grade, subject, times, and examiners -- in one
screen, **so that** each subject of the written fundamental exam has its own schedule
session. Priority: P0.

Acceptance criteria: centre short name resolved; date validated (SGM525 + SST510), past
dates allowed; studio validated (GMSTD); exam code must exist AND be the fundamental exam
(course base 104); grade must exist and match the exam; subject must be valid for the
grade; times required/valid/ordered; no break fields.

Business Rules Covered: BR-004, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011.

### US-003 | Search Helpers for Centre, Studio, Exam Code, Examiners, and Subjects

**As a** Exam administration user, **I want to** pick values from search screens instead
of remembering codes, **so that** I can key the schedule faster and with fewer errors.
Priority: P1.

Acceptance criteria: Cmd02 -> SGM526; Cmd03 -> SXM533 (not staged); Cmd04 -> SXM505 (not
staged); Cmd05/06 -> SXM546; Cmd08 -> grade re-check then SXM620 subject search (not
staged).

Business Rules Covered: BR-017, BR-018.

### US-004 | Assign Examiners with Validity and Clash Protection

**As a** Exam administration user, **I want to** assign up to two examiners and have the
system verify each one, **so that** only valid, qualified, available examiners are
scheduled. Priority: P0.

Acceptance criteria: slot 1 required, slot 2 optional; examiner must exist; type/name
resolved; invigilate grade must cover exam and date; no duplicate examiners; date-based
cross-school clash check (no time test); no quit-date check in this module.

Business Rules Covered: BR-012, BR-013, BR-014, BR-015, BR-016.

### US-005 | Grade and Subject Integrity Rules

**As a** Exam administration user, **I want to** be blocked from scheduling a grade or
subject that does not belong to the keyed exam, **so that** subject schedules stay
consistent with the fundamental exam structure. Priority: P0.

Acceptance criteria: grade must exist (ERR,31) and match the exam (ERR,32); subject must
be valid for the grade (ERR,33/34); Cmd08 repeats the grade verification before the
subject search.

Business Rules Covered: BR-009, BR-010, BR-018.

### US-006 | Grouping/Accept Hand-Off to the Follow-On Chain

**As a** Exam administration user, **I want to** accept the validated schedule so the
system creates it, **so that** the subject schedule becomes part of the exam timetable.
Priority: P0. Confidence: Low (SXM621CL not staged).

Acceptance criteria: Cmd07 calls SXM621CL with the full payload; 'KA' redisplays; other
returns clear the form; Cmd01 exits without accepting. Actual save behaviour: Unable to
determine from source code (SXM621CL not staged).

Business Rules Covered: BR-019, BR-020.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SXM619-ERD.md)

### 9A.1 Entity Overview

Sixteen files are referenced by the SXM619 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 for the examiner clash scan).
The other files are read-only reference masters used for validation and name resolution.
Three declarations (SXMEAPL2 read, SXMECA read, WRKEXM write) belong to dead code only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan) | Examiner clash scan: non-void rows for the schedule date |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter |
| Exam Studio (search copy) | XMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base number | Exam-type description; course base number for the fundamental test (must be 104) |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) | Exam code validation; exam number/name resolution |
| Grade Master Lookup | GMGRD (record format GRDL1) | SCSRC | Grade code | Grade validation, grade number/description, exam-match test |
| Exam Subject File | SXMSUJ | SCSRC | Grade number + subject code | Subject validation and description |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name (no quit-date check in this module) |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves the exam number of a grade entry (CHKNER) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | DEAD CODE: read only inside uncalled subroutine VALID |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | DEAD CODE: read only inside uncalled subroutine VALID |
| Exam Work File | WRKEXM | -- | (keyed output) | DEAD CODE: written only inside uncalled subroutine VALID |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric ExamNumber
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
        numeric BaseNumber PK
        string BaseName
        numeric CourseBaseNumber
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
    EXAM_SUBJECT {
        numeric GradeNumber
        string SubjectCode PK
        string SubjectDescription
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
    GRADE_MASTER_LOOKUP ||--o{ EXAM_SUBJECT : "grade has subjects"
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER_VIEW : "code view over exam master"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER_LOOKUP : "grade entry"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Header (SXMSDH, record format SDHL3)

The exam schedule records. One scan: the examiner clash scan via SXMSDH record format
SDHL3 positioned at the schedule date. Rows with status 'V' are skipped. Start/end times
are NOT read by this module.

> **Gap:** the SXMSDH file source is not staged. Fields below are provable from SXM619.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via RTRENR key | Numeric 8,0 | Scan key | Converted from the keyed date via DAT507 |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped |
| Examiner Slot 1 | SXEEM1 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 2 | SXEEM2 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 3 | SXEEM3 | Numeric (inferred) | -- | Cross-school clash test |

#### 9A.3.2 Exam Studio Master (GMSTD; XMSTD for the search check)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Studio Number | STDNO / key field | Numeric 3,0 (inferred) | PK with school (inferred) | The keyed Examination Studio |
| School Number | STRNO / key field | Numeric 3,0 (inferred) | PK with studio (inferred) | The entered centre |
| Studio Description | SXIDSC | Character (inferred) | -- | Displayed as STDDSC (Cmd03 path) |

#### 9A.3.3 Exam Base (GMBSE)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type | SXITYP (key field) | Character/numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Number | SBASE (key field) | Numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Name | SGBSNM | Character (inferred) | -- | Resolved into the exam-type display field |
| Course Base Number | SGBNUM | Numeric (inferred) | -- | Must equal 104 for the fundamental exam (ERR,29) |

#### 9A.3.4 Exam Code Lookup (SGMEXML1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM / chain field | Character 8 | PK (inferred) | The keyed/searched Examination Code |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used in grade-match and invigilate checks |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

#### 9A.3.5 Grade Master Lookup (GMGRD, record format GRDL1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | GCODE / chain field | Character 8 (inferred) | PK (inferred) | The keyed Examination Grade |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number (ERR,32) |
| Grade Number | SXMGNU | Numeric (inferred) | -- | Stored as GRDNO; passed to Cmd08 and SXM621CL |
| Grade Description | SXMGDS | Character (inferred) | -- | Displayed as GRDDSC |

#### 9A.3.6 Exam Subject File (SXMSUJ)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | GRDNO / KEYSUB field 1 | Numeric (inferred) | PK part (inferred) | From the validated grade |
| Subject Code | SUBJET / KEYSUB field 2 | Character 8 (inferred) | PK part (inferred) | The keyed/searched Subject To Schedule |
| Subject Description | SXSDSC | Character (inferred) | -- | Displayed as SUBDSC |

#### 9A.3.7 School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Examination Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

#### 9A.3.8 Examiner Master (SXMENR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2 / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/EXMN2 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher |

#### 9A.3.9 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

#### 9A.3.10 Examiner Invigilate Grade (SXMIVG)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero = 99999999 |

#### 9A.3.11 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

#### 9A.3.12 Dead-Code Entities: SXMEAPL2, SXMECA, WRKEXM

The VALID subroutine reads SXMEAPL2 (exam applications for the grade/exam), chains GMGRD
for the exam match, branches on SXMECA (fundamental-flag field SXEASF and application
status SXESTS), and writes WRKEXM -- but the only call site ("EXSR VALID", line 723) is
commented out. No live behaviour involves any of these files. Unable to determine from
source code (layouts not staged).

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDH -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains XMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDH -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist and be the fundamental exam (course base 104). |
| R-003 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot must reference an existing examiner; clash scan compares slots against same-date other-school rows. |
| R-005 | Exam Code Lookup | Grade Master Lookup | SGMEXML1 -> GMGRD (GRDL1) | One-to-many, read-only | Confirmed | The keyed grade code must exist and its exam number must equal the scheduled exam. |
| R-006 | Grade Master Lookup | Exam Subject File | GMGRD -> SXMSUJ | One-to-many, read-only | Confirmed | The subject must exist for the validated grade number. |
| R-007 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master; other types to the contract teacher master. No quit-date check here. |
| R-008 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | At least one grade window must cover the exam date and exam. |
| R-009 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-010 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | Code-keyed view over the exam master family (not staged; inferred). |
| R-011 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| One scan only | The single schedule scan (SXMSDH/SDHL3 by date) is for the examiner clash check; there is NO duplicate-schedule scan (unlike SXM544) and NO time-overlap test. |
| Status-gated rows | Schedule rows with status 'V' (void) are ignored by the clash scan. Other status values: Unable to determine from source code. |
| Fundamental gate | The exam's course base number must equal the literal 104; any other exam is rejected with ERR,29. |
| Grade/subject chain | Grade code -> grade number -> subject code; each step validates against its master before the next runs. |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher; any other type = contract teacher. Name resolution never errors on missing master rows. |
| No writes on live paths | The only write statement (WRITE WRKEXM) sits in dead code; persistence is delegated to SXM621CL (not staged). |
| Dates converted at runtime | Keyed dates displayed DD/MM/YYYY; the clash scan uses YMD numerics via DAT507. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Examination Centre (every Enter) | Not blank; exists in School Master | "Examination Centre cannot be blank !" / "Examination Centre not found, please check !" |
| V-003 | SCRN1 | Examination Centre (every Enter) | SGM527 authority for the user | "You are not authorised to access this school." |
| V-004 | SCRN1 | Examination Date (every Enter) | Not blank; valid calendar date (SGM525); SST510 check | "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510 message |
| V-005 | SCRN1 | Examination Studio (every Enter) | Not blank; exists in Studio Master | "Examination Studio must not be blank !" / "Examination Studio not found, please check !" |
| V-006 | SCRN1 | Examination Code (every Enter) | Not blank; exists in Exam Code Lookup; course base = 104 (fundamental) | "Examination Code must not be blank !" / "Examination Code not found, please check !" / "Only Fundamental Exam is allowed for SCHEDULE !" |
| V-007 | SCRN1 | Examination Grade (every Enter) | Not blank; exists in Grade Master; grade's exam matches exam code | "Examination Grade must not be blanks !" / "Examination Grade not exist, please check !" / "Examination Grade and Exam Code not match, please check !" |
| V-008 | SCRN1 | Subject To Schedule (every Enter) | Not blank; exists in Exam Subject file keyed grade+subject | "Subject To Schedule must not be blank !" / "Subject To Schedule is inCorrect, please check !" |
| V-009 | SCRN1 | Start / End Time | Not blank; valid 0-2359 with minutes 00-59; end > start | "Schedule Start/End Time must not be blank !" / "Invalid Time entered !" / "Schedule End Time must be later than Start Time !" |
| V-010 | SCRN1 | Examiner 1 | Not blank; exists in Examiner Master | "Examiner Number must not be blank !" / "Examiner not exist, please check !" |
| V-011 | SCRN1 | Examiner 2 (when keyed) | Exists in Examiner Master | "Examiner not exist, please check !" |
| V-012 | SCRN1 | Each examiner | Invigilate grade valid for exam and date | "Examiner not allow to invigilate this exam, please check!" |
| V-013 | SCRN1 | Examiner slots | Both slots do not hold the same examiner | "Duplicate Examiner, please check !" |
| V-014 | SCRN1 | Examiner clash | No other-school same-date schedule with the same examiner (no time test) | "Examiner schedule clashes with other school,please check !" |

---

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Subject-level schedule session | Screen transaction | The keyed schedule (centre, date, studio, exam, grade, subject, window, examiners) |
| Validation chain | Inline logic | 14 ordered checks protecting schedule integrity |
| Search helpers | External programs | SGM526, SXM533, SXM505, SXM546, SXM620 value pickers |
| Accept hand-off | External program call | SXM621CL receives the validated payload on Cmd07 |

---

## 12. Database Analysis

### 12.1 SXMSDH (Exam Schedule Header, record format SDHL3)

Read via SETLL/READE positioned at the schedule YMD for the examiner clash scan. Fields
touched: SXSSTS, SXSSTR, SXEEM1/2/3. Definition not staged.

### 12.2 GMSTD / XMSTD (Exam Studio Master)

Chained for studio validation (GMSTD) and the Cmd03 search check (XMSTD). Fields touched:
studio description (SXIDSC). Definitions not staged.

### 12.3 GMBSE (Exam Base)

Chained via RTRBSE to resolve the exam-type description (SGBSNM) and the course base
number (SGBNUM, fundamental test = 104). Definition not staged.

### 12.4 SGMEXML1 (Exam Code Lookup)

Chained on the exam code; fields touched: SXMNUM, SXMNAM. Definition not staged.

### 12.5 GMGRD (Grade Master, record format GRDL1)

Chained on the grade code; fields touched: SXMNUM (exam match), SXMGNU (grade number),
SXMGDS (grade description). Also chained from SXMIVG in CHKNER. Definition not staged.

### 12.6 SXMSUJ (Exam Subject File)

Chained via KEYSUB (grade number + subject code); fields touched: SXSDSC (subject
description). Definition not staged.

### 12.7 TBLSTR (School Master)

Chained on the centre; fields touched: STSHRT. Staged copy:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.8 SXMENR / STCMST / SXMTCH (Examiner, Teacher, Contract Teacher Masters)

Examiner chained for existence/type/real number; teacher/contract-teacher chained for name
parts (SST508). No quit-date read. Definitions not staged.

### 12.9 SXMIVG (Examiner Invigilate Grade)

Scanned per examiner for validity windows; GMGRD chained to resolve the grade's exam
number. Definitions not staged.

### 12.10 MENUCTL (System Control)

Chained on key 1 for CTLCTR/CTLSCR. Staged copy: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.11 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See section 9A.2 for the full mermaid ERD source.)

---

## 13. Data Flow

1. User profile -> SGM580 -> internal user number -> SXM619 parameter (single).
2. Keyed screen values -> validation chain reading TBLSTR, SGMEXML1, GMBSE, GMSTD, GMGRD,
   SXMSUJ, SXMENR, STCMST/SXMTCH, SXMIVG, SXMSDH.
3. Validated payload -> SXM621CL (Cmd07). No file writes by SXM619.
4. MENUCTL -> screen header/footer. DATE10/DAT507 -> current date display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM619FM)

| Screen Field | Row/Col | Type | Notes |
|---|---|---|---|
| Program ID 'SXM619' | 1,2 | Constant | Header |
| System name centred (CTLCTR) | 1,18 | Output | From MENUCTL |
| Title 'Create Written Fundamental Schedule' | 2,18 | Constant | Header |
| Date / Time | 1-2,65 | Output | System date (SCDATE) and clock (TIME) |
| Footer title (CTLSCR) | 21,2 | Output | From MENUCTL, underlined |
| ERROR message | 19,11 | Output 60A | Red error line |
| Examination Centre (STRNO) | 4,31 | Input 3Y 0B | Required; Cmd02 fills |
| Centre name (CTRNAME) | 4,35 | Output 8A | STSHRT |
| Examination Date (SCHDTE) | 6,31 | Input 8Y 0B | Edit '  /  /    ' (DD/MM/YYYY) |
| Examination Studio (STDNO) | 7,31 | Input 3Y 0B | Required; Cmd03 fills |
| Studio description (STDDSC) | 7,35 | Output 40A | Blue |
| Examination Code (EXAM) | 9,31 | Input 8A B | Required; Cmd04 fills |
| Exam description (EXMDSC) | 9,40 | Output 40A | Pink |
| Examination Grade (GCODE) | 10,31 | Input 8A B | Required; yellow field |
| Grade description (GRDDSC) | 10,40 | Output 40A | Resolved from GRDL1 |
| Subject To Schedule (SUBJET) | 12,31 | Input 8A B | Required; Cmd08 fills; turquoise |
| Subject description (SUBDSC) | 12,40 | Output 40A | Blue |
| Schedule Start Time (SSTIME) | 14,31 | Input 4Y 0B | Edit '  :  ' |
| Schedule End Time (SETIME) | 14,64 | Input 4Y 0B | Edit '  :  ' |
| Examiner 1 number (EN1) | 16,31 | Input 8Y 0B | Required |
| Examiner 1 real#/type/name (EXMN1/EXMNT1/EXNER1) | 16,40/46/48 | Output | Resolved |
| Examiner 2 block | 17 | Input/Output | Optional |
| Note '*Written Fundamental Exam will have multiple schedule created by Subjects' | 20,2 | Constant | Blue |
| Command labels | 22-24 | Constant | Cmd01 Return, Cmd02 Srch Exam Store, Cmd03 Srch Studio, Cmd04 Srch Exam, Cmd05/06 Srch Exmner1/2, Cmd07 Grouping/Accept (red), Cmd08 Srch Subject |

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
| SGM580 | SXM619CL | Auth gate | Available (SCSRC) |
| DATE10 | SXM619 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM619 | Date conversion DMY<->YMD | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM526 | SXM619 (Cmd02) | Authorised school search | Available (_SUBPROGRAMS) |
| SXM533 | SXM619 (Cmd03) | Studio search | Not found |
| SXM505 | SXM619 (Cmd04) | Exam code search | Not found |
| SXM546 | SXM619 (Cmd05/06) | Examiner search | Available (staged folder) |
| SXM620 | SXM619 (Cmd08) | Grade-subject search | Not found |
| SST508 | SXM619 | Name formatting | Available (_SUBPROGRAMS) |
| SGM525 | SXM619 | Calendar date validation | Available (_SUBPROGRAMS) |
| SST510 | SXM619 | Second date check with message | Available (_SUBPROGRAMS) |
| SGM527 | SXM619 | School authority check | Available (_SUBPROGRAMS) |
| SXM621CL | SXM619 (Cmd07) | Accept/grouping hand-off | Not found |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SXM619FM | SCRN1 | SXM619 |

---

## 17. Error Handling

- All validation errors go to the SCRN1 error line (row 19, col 11, red) via the ERR
  compile-time array (34 entries); the failing field group is highlighted with indicators
  21-37; the screen redisplays with the user's input intact.
- SST510 supplies its own message text (ERRMSG field) which is shown verbatim.
- The controller fails silently on an auth failure (no message).
- Nine declared messages are never shown: ERR,12-17 (break messages, no break fields),
  ERR,22 (never assigned), ERR,25 (past-date check commented out), ERR,26 (no
  duplicate-schedule scan in this module).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM619') from SXM619CL |
| Access level | Hardcoded 1 in SXM619CL |
| Per-school authority | SGM527 on every Enter (ERR,27) |
| Internal user number | SGM580 output passed as the single parameter INNUMB |
| Write authority | None on live paths (WRKEXM write is dead code) |
| Failure behaviour | Silent exit on auth failure |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM619CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM619 screen program]
    RPG --> DT1[DATE10]
    RPG --> DT2[DAT507]
    RPG --> S526[SGM526 school search]
    RPG --> S533[SXM533 studio search - Not found]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> S546[SXM546 examiner search]
    RPG --> S620[SXM620 subject search - Not found]
    RPG --> ST8[SST508 name format]
    RPG --> S525[SGM525 date check]
    RPG --> ST10[SST510 date check]
    RPG --> S527[SGM527 authority]
    RPG --> S621[SXM621CL accept hand-off - Not found]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launches SXM619CL |
| 1 | SXM619CL | Auth + call |
| 2 | SXM619 | Screen program |
| 3 | SGM526, SXM533, SXM505, SXM546, SXM620, SST508, SGM525, SST510, SGM527, DATE10, DAT507, SXM621CL | Callee programs |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM619CLC[SXM619CL.CLP] --> SXM619R[SXM619.RPG]
    SXM619R --> SXM619FM[SXM619FM.DSPF]
    SXM619R --> MENUCTL[MENUCTL.pf]
    SXM619R --> TBLSTR[TBLSTR.pf]
    SXM619R --> SXMENR[SXMENR]
    SXM619R --> STCMST[STCMST]
    SXM619R --> SXMTCH[SXMTCH]
    SXM619R --> GMSTD[GMSTD]
    SXM619R --> GMBSE[GMBSE]
    SXM619R --> SGMEXML1[SGMEXML1]
    SXM619R --> GMGRD[GMGRD]
    SXM619R --> SXMSUJ[SXMSUJ]
    SXM619R --> SXMSDH[SXMSDH]
    SXM619R --> SXMIVG[SXMIVG]
    SXM619R -.dead.-> SXMEAPL2[SXMEAPL2]
    SXM619R -.dead.-> SXMECA[SXMECA]
    SXM619R -.dead.-> WRKEXM[WRKEXM]
```

---

## 21. Logical Architecture

Three layers: (1) CL controller for authentication; (2) OPM RPG III full-screen program
carrying the entire validation chain inline; (3) external utility/search/accept programs.
Persistence is fully delegated to SXM621CL -- this module is a pure validation and
hand-off front end.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| fig1_process_flow.jpg | Process flow | Section 5.2 |
| fig2_component_graph.jpg | Component dependency | Section 20 |
| fig3_call_hierarchy.jpg | Call hierarchy | Section 19 |
| fig4_erd.jpg | ERD | Sections 9A.2, 12.11 |

---

## 23. Technical Observations

### 23.1 Code Complexity

The validation chain is ~380 lines of inline RPG III with 34 message slots, indicator
groups up to 37, and 12 chained/scanned files. The program is a copy of SXM600 (Oct 2009)
with later edits; three create-module variants (SXM544, SXM619, SXM604) share large
duplicated blocks, so fixes must be applied in several places.

### 23.2 Notable Patterns

- SETLL/READE key-list scan (RTRENR) for the clash check; chains everywhere else.
- Compile-time ERR array indexed by number (MOVEL ERR,n ERROR).
- Indicator-group highlighting (SETON 3435 style) for multi-field errors.
- Type dispatch on examiner type ('1' teacher vs contract) duplicated four times
  (2 Cmd handlers + 2 validation blocks).
- Grade re-verification duplicated between the Enter chain and the Cmd08 handler.

### 23.3 Missing Documentation

- SXM621CL, SXM620, SXM533, SXM505 not staged -- accept and three search flows
  undocumented.
- All exam master/schedule file layouts not staged.

### 23.4 Commented-out / Removed Code

| Location | Code | Note |
|---|---|---|
| Line 37 | SCHUAL file declaration | 09032F: per-store user-access file removed |
| Lines 352-364 | KEYSTR CHAIN SCHUAL block | 09032C: replaced by unconditional SGM527 check |
| Lines 404-411 | Past-date rejection (ERR,25) | Disabled (inherited from SXM544's 041203 change) |
| Lines 419-421 | RTRSTD CHAIN XMSTD in validation | Replaced by GMSTD chain |
| Lines 657, 840, 846, 852 | MOVEL*BLANKS EXNER-n in duplicate/grade errors | Commented out |
| Line 723 | "EXSR VALID" call site | Commented out -- VALID subroutine is dead code |
| Lines 882 | SCHSTS clear in INITV | Commented out |

Additional observation: the Cmd03 studio-search failure shows ERR,24 ("You are not
authorised to access this school."), which mislabels a studio lookup failure. The Cmd08
handler chains GRDL1 before SXM620 so the subject search always runs against a verified
grade.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read | Available (CTLSRC; staged _SUBPROGRAMS) |
| TBLSTR | Read | Available (staged _SUBPROGRAMS) |
| GMSTD | Read | Not found |
| XMSTD | Read | Not found |
| GMBSE | Read | Not found |
| SGMEXML1 | Read | Not found |
| GMGRD (recfmt GRDL1) | Read | Not found |
| SXMSUJ | Read | Not found |
| SXMSDH (recfmt SDHL3) | Read (scan) | Not found |
| SXMENR | Read | Not found |
| STCMST | Read | Not found |
| SXMTCH | Read | Not found |
| SXMIVG | Read (scan) | Not found |
| SXMEAPL2 | Read (dead code) | Not found |
| SXMECA | Read (dead code) | Not found |
| WRKEXM | Write (dead code) | Not found |
| SCHUAL | Commented out | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM619CL / SXM619 / SXM619FM | This module (staged) |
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
| SXM620 | Not found |
| SXM621CL | Not found |
| TBLF03 / TBLF04 | Available (CTLSRC/MMSRC) -- declared as PLIST in SXM619 but never called |

### A.3 Display Files

| File | Record Formats | Availability |
|---|---|---|
| SXM619FM | SCRN1 | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

16 database files referenced (13 live + 3 dead-code, plus 1 commented-out), 13 external
programs called (4 Not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM619CL.CLP | 32 | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619CL.CLP |
| SXM619.RPG | 954 | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619.RPG |
| SXM619FM.DSPF | 137 | 01_SOURCE_FILE\SXM619CL_Create_Fundamental_Exam_Schedule\SXM619FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; sections 8/9/9A embed BR wiki, user stories, and full ERD |

---

## Appendix D: Program Call Matrix

### D.1 SXM619CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | BIBASSRC/SCSRC |
| SXM619 | Screen program | This folder |

### D.2 SXM619 (11 active external calls)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion | _SUBPROGRAMS\DAT507.rpg |
| SGM526 | Cmd02 school search | _SUBPROGRAMS\SGM526.rpg |
| SXM533 | Cmd03 studio search | Not found |
| SXM505 | Cmd04 exam code search | Not found |
| SXM546 | Cmd05/06 examiner search (x2) | Staged folder SXM546_* |
| SXM620 | Cmd08 subject search | Not found |
| SST508 | Name formatting (x4) | _SUBPROGRAMS\SST508.rpg |
| SGM525 | Date check | _SUBPROGRAMS\SGM525.rpg |
| SST510 | Date check + message | _SUBPROGRAMS\SST510.rpg |
| SGM527 | Authority check | _SUBPROGRAMS\SGM527.rpg |
| SXM621CL | Cmd07 accept hand-off | Not found |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| External programs called (active) | 12 distinct |
| Not-found dependencies | 4 (SXM533, SXM505, SXM620, SXM621CL) |
| Database files (live references) | 13 |
| Dead-code file references | 3 (SXMEAPL2, SXMECA, WRKEXM) |
| Validation messages (declared) | 34 |
| Validation messages (actually shown) | 25 |

---

*End of SXM619 Complete Functional Specification (Business View v2.0)*
*All statements traced to staged source: SXM619CL.CLP, SXM619.RPG, SXM619FM.DSPF*
*Document standard: Business View v2 | December 2026*