# SXM544 -- Create New Exam Schedule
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.7 of this doc |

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

The Create New Exam Schedule module (S471, program SXM544 under controller SXM544CL) lets
an authorised exam-administration user key a complete examination schedule for one exam
centre: date, studio, exam code, schedule window, optional tea-break and lunch windows,
and up to three examiners. A long inline validation chain runs on every Enter: centre
existence and user authority, date validity, studio and exam-code existence, duplicate
schedule scan, time/break ordering, examiner existence, teacher quit-date check,
invigilate-grade validity, duplicate-examiner check, and cross-school examiner clash
scan. Cmd07 (Grouping/Accept) hands the validated payload to SXM553CL, which is not
staged; SXM544 itself writes nothing to database files on any live code path.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM544CL.CLP | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544CL.CLP | CL controller (auth + call) |
| SXM544.RPG | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544.RPG | Main screen program (~1309 lines, OPM RPG III) |
| SXM544FM.DSPF | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544FM.DSPF | Display file (single record format SCRN1) |

### 1.2 Scope

In scope: the entry screen, all validation rules, the search helpers' call interfaces, and
the Cmd07 hand-off. Out of scope (not staged): SXM553CL (accept/save), SXM533 (studio
search), SXM505 (exam code search), and all physical file layouts of the exam masters.

---

## 2. Program Overview

### 2.1 SXM544CL -- CL Controller

Retrieves the IBM i user profile (RTVUSRPRF), calls SGM580 with program type 'SCH',
MINLVL 1, PRGNM 'SXM544'; if the returned code is not 'OK' the program ends. Otherwise it
calls SXM544 passing the internal user number (INNBR) and an empty schedule-reference slot
(ES#). MINLVL is hardcoded to 1.

### 2.2 SXM544 -- Create New Exam Schedule RPG

OPM RPG III full-screen program. Parameter interface: INNUMB (user number), ES# (unused
beyond passing). Structure:

- Initialisation: chain MENUCTL; DATE10 + DAT507 for the current YMD; clear variables
  (INITV subroutine).
- Display loop (START tag): EXFMT SCRN1; clear error/indicators; route on last key.
- Command handlers: KB (Cmd02, SGM526 school search), KC (Cmd03, SXM533 studio search),
  KD (Cmd04, SXM505 exam code search), KE/KF/KH (Cmd05/06/08, SXM546 examiner searches
  for slots 1/2/3).
- Validation chain (inline, ~700 lines): centre, authority (SGM527), date (SGM525 +
  SST510), studio (GMSTD + GMBSE), exam code (SGMEXML1), duplicate scan (SXMSDHL2),
  times/breaks, examiner 1/2/3 (SXMENR + STCMST/SXMTCH + SST508 + quit date), invigilate
  grade (CHKNER subroutine over SXMIVG + GMGRD), duplicate examiner, clash scan
  (SXMSDH/SDHL3).
- Cmd07 (KG): CALL SXM553CL with 17 parameters; 'KA' redisplays, otherwise INITV reset.
- END: SETON LR.
- Subroutines: VALID (dead code -- reads SXMEAPL2, writes WRKEXM; never called), CHKNER
  (invigilate-grade check), INITV (clear all fields).

### 2.3 SXM544FM -- Display File

Single record format SCRN1 (24x80). Fields: system date (SCDATE, output), Examination
Centre (STRNO), centre short name (CTRNAME, output), Examination Date (SCHDTE),
Examination Studio (STDNO), studio description (STDDSC, output), Examination Code (EXAM),
exam description (EXMDSC, output), start/end times (SSTIME/SETIME), tea break 1
(TB1STM/TB1ETM), lunch (LBSTM/LBetM), tea break 2 (TB2STM/TB2ETM), schedule batch status
(SCHSTS, output, never populated), status description (STSDSC, output, never populated),
three examiner blocks (EN1-3 keyed; EXMN1-3, EXMNT1-3, EXNER1-3 output), error line
(ERROR, row 20 col 11, red). Function keys CF01-CF08 mapped to the command labels.

---

## 3. Functional Specification

### 3.1 SXM544CL -- User Authentication and Program Launch

Silent SGM580 gate (type 'SCH', MINLVL 1); on failure end silently. On success, call
SXM544 with the resolved user number.

### 3.2 SXM544 -- Mainline Initialisation

Chain MENUCTL for header/footer; retrieve the current date with century (DATE10) and
convert to YMD (DAT507) for the CURYMD reference; initialise all fields via INITV.

### 3.3 SXM544 -- SCRN1 Command Key Routing

| Key | Handler | Action |
|---|---|---|
| Cmd01 | KA | End program |
| Cmd02 | KB | SGM526 authorised school search; fill centre |
| Cmd03 | KC | SXM533 studio search; fill studio/type/model; XMSTD check |
| Cmd04 | KD | SXM505 exam code search; fill code; SGMEXML1 name resolution |
| Cmd05 | KE | SXM546 examiner search -> slot 1; resolve type/name |
| Cmd06 | KF | SXM546 examiner search -> slot 2; resolve type/name |
| Cmd07 | KG | CALL SXM553CL with full payload; 'KA' redisplay, else reset |
| Cmd08 | KH | SXM546 examiner search -> slot 3; resolve type/name |

### 3.4 SXM544 -- Enter Validation Chain

Runs in fixed order on every Enter that is not a command exit (order matters -- the first
failure stops the chain):

1. Centre blank -> ERR,1; centre not in TBLSTR -> ERR,2 (else CTRNAME = STSHRT).
2. SGM527 authority for the centre -> ERR,27 if not 'Y'. (SCHUAL per-store check
   commented out 07032C.)
3. Date blank -> ERR,3; SGM525 invalid -> ERR,4; SST510 reject -> its message. Past-date
   rejection is commented out (allowed since 041203). Convert to SCHYMD/YYMM.
4. Studio blank -> ERR,5; GMSTD chain (RTRSTD) not found -> ERR,6; found -> GMBSE chain
   (RTRBSE) -> ITYPE = SGBSNM.
5. Exam code blank -> ERR,7; SGMEXML1 not found -> ERR,8; found -> EXMNUM/EXMDSC.
   (SXMECA fundamental-exam check commented out.)
6. Duplicate scan: SETLL/READE SXMSDHL2 (RTRSHE = exam+school+YMD+studio); skip 'V';
   three overlap tests vs SXSSTI/SXSETI -> ERR,26.
7. Start time blank -> ERR,9; invalid -> ERR,18. End time blank -> ERR,10; invalid ->
   ERR,18. End <= start -> ERR,11.
8. Tea break 1: pair rule; inside window; order. Lunch: pair rule; after TB1 end; before
   end; order. Tea break 2: pair rule; after lunch end; before end; order.
9. Examiner 1: blank -> ERR,19; SXMENR not found -> ERR,21; type dispatch name
   resolution; teacher quit date <= exam date -> ERR,30; CHKNER grade check -> ERR,20.
10. Examiner 2: optional; same checks (ERR,19 only when blank clears fields -- actually
    ERR,19 raised when EN2 zero? No: EN2 zero clears fields silently; ERR,21 when keyed
    and not found; ERR,30 quit date; ERR,20 grade).
11. Examiner 3: optional; same as 2 without the blank error.
12. Duplicate examiner across slots -> ERR,23.
13. Clash scan: SETLL/READE SXMSDH/SDHL3 at SCHYMD; skip 'V'; skip non-overlapping
    (15119C test); skip same school; examiner match vs SXEEM1/2/3 -> ERR,28.

### 3.5 SXM544 -- Cmd07 Hand-Off

CALL SXM553CL passing INNUMB, STRNO, STDNO, EXMNUM, SCHDTE, SSTIME, SETIME, TB1STM,
TB1ETM, LBSTM, LBETM, TB2STM, TB2ETM, EN1, EN2, EN3, CMDKEY(2). CMDKEY='KA' ->
redisplay; else EXSR INITV (clear form). SXM553CL internals: Unable to determine from
source code (not staged).

### 3.6 SXM544 -- Dead Code: VALID Subroutine

Reads SXMEAPL2 (RTRCAN = school + YYMM; status 'A' rows), chains GMGRD, filters by exam
number, writes WRKEXM. Never called by any code path.

---

## 4. Logical Application Structure

```
SXM544CL (CL)
  +-- SGM580            auth gate
  +-- SXM544 (RPG)
        +-- DATE10 / DAT507 / SGM525 / SST510   date utilities
        +-- SGM526     Cmd02 school search
        +-- SXM533     Cmd03 studio search      [Not found]
        +-- SXM505     Cmd04 exam code search   [Not found]
        +-- SXM546     Cmd05/06/08 examiner search
        +-- SST508     name formatting
        +-- SGM527     school authority
        +-- SXM553CL   Cmd07 accept hand-off    [Not found]
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu launch -> SXM544CL -> SGM580 gate -> SXM544.
2. Blank form displayed; user keys/searches centre, date, studio, exam, times, breaks,
   examiners.
3. Every Enter re-runs the validation chain; first failure shows its message and
   highlights the failing field group.
4. Cmd07 after full validation -> SXM553CL hand-off; Cmd01 exits.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

### 6.1 Exit vs Accept
Cmd01 sets the last-key indicator and jumps to END (SETON LR). Cmd07 proceeds only after
the whole chain passes; otherwise the chain loops back to START with an error.

### 6.2 First-Failure Wins
The validation chain is linear; the first failing check shows its message and restarts the
screen. Later checks do not run.

### 6.3 Duplicate vs Clash Scope
The duplicate scan is keyed (exam+school+date+studio) via SXMSDHL2. The clash scan is
date-only via SDHL3 and skips same-school rows -- same-school protection is the
duplicate scan's job; cross-school protection is the clash scan's job.

### 6.4 Time Overlap
Three tests catch overlap: new start inside existing window, new end inside existing
window, new window contains existing window. The clash scan uses the inverse: skip when
new start > existing end OR new end < existing start.

### 6.5 Examiner Type Dispatch
Type '1' -> teacher master (quit-date rule). Any other type -> contract teacher master
(no quit-date rule). Missing master rows leave the name blank without error.

---

## 7. State Transitions

| Entity | State | Meaning | Transition in this module |
|---|---|---|---|
| Exam Schedule row | 'V' | Void | Skipped by both scans; created/voided elsewhere (Unable to determine from source code) |
| Exam Schedule row | (other) | Scheduled/other | Not interpreted here beyond the 'V' test |
| Schedule form | Blank -> Keyed -> Validated -> Handed off | User session | INITV resets on Cmd07 non-KA return |
| Invigilate grade window | Valid / Expired | Date window covers exam date? | Zero expiry = no expiry (99999999) |

---

## 8. Business Rules

(Embedded in full from SXM544-Business-Rules-Wiki.md)

### BR-001: School User Authentication Required

Only users with a registered School User account can open this module. The CL controller
(SXM544CL) retrieves the IBM i user profile and calls SGM580 (program type 'SCH', minimum
access level 1, program name 'SXM544') before launching SXM544. If the check fails, the
program ends silently with no message. Pass: the exam schedule screen opens. Fail: the
program exits silently and the user returns to the calling menu.
Source: SXM544CL.CLP lines 21-24.

### BR-002: Access Level Minimum of 1 Required

The minimum access level required to use this module is 1, fixed in the controller
program. It cannot be changed without a source code change and recompile.
Source: SXM544CL.CLP line 6 (DCL &MINLVL TYPE(*DEC) LEN(1 0) VALUE(1)).

### BR-003: User Number Passed to the Screen Program

The controller passes the internal user number resolved by SGM580 (plus an empty
schedule-reference slot) to SXM544; the screen program uses it for every school-authority
check.
Source: SXM544CL.CLP line 30; SXM544.RPG lines 63-65.

### BR-004: Examination Centre Is Required and Must Exist

On every Enter the Examination Centre (school number) must be keyed and must exist in the
School Master. When found, the centre short name is displayed beside the field. Fail:
"Examination Centre cannot be blank !" / "Examination Centre not found, please check !".
Source: SXM544.RPG lines 362-374.

### BR-005: User Must Be Authorised for the Examined Centre

The shared authority program SGM527 checks whether the signed-in user's internal user
number is authorised for the entered school. If SGM527 does not return 'Y', the entry is
rejected. (The older per-store user-access file check SCHUAL was commented out in March
2003.) Fail: "You are not authorised to access this school."
Source: SXM544.RPG lines 376-389.

### BR-006: Examination Date Is Required and Must Be a Valid Calendar Date

The Examination Date must be keyed, must pass the shared calendar-date check (SGM525),
and must pass a second shared date check (SST510) that supplies its own message text on
rejection. Fail: "Schedule Date cannot be blank !" / "Invalid Date keyed in !" / SST510
message.
Source: SXM544.RPG lines 393-418.

### BR-007: Scheduling on Past Dates Is Allowed

The check that would have rejected examination dates before the current system date was
deliberately disabled (change of 04/12/2003). Users may therefore create schedules for
past dates.
Source: SXM544.RPG lines 429-436 (commented-out block).

### BR-008: Examination Studio Is Required and Must Exist

The Examination Studio number must be keyed and must exist in the Studio Master (the
validation chain chains GMSTD; the Cmd03 search helper checks XMSTD). When found, the
exam type / base name is resolved through the Exam Base file. Fail: "Examination Studio
must not be blank !" / "Examination Studio not found, please check !".
Source: SXM544.RPG lines 438-460 and 165-190.

### BR-009: Examination Code Is Required and Must Exist

The Examination Code must be keyed and must exist in the Exam Code Lookup (SGMEXML1). The
exam number and exam name are resolved from the lookup. The related SXMECA
"fundamental exam" check was commented out, so error 29 is never raised. Fail:
"Examination Code must not be blank !" / "Examination Code not found, please check !".
Source: SXM544.RPG lines 462-489.

### BR-010: No Duplicate Overlapping Schedule for the Same School / Studio / Date / Exam

The program scans the schedule file (SXMSDHL2) for rows with the same exam number, school
number, examination date (YMD), and studio number. Rows with status 'V' (void) are
skipped. For each remaining row, if the new start/end time overlaps the existing schedule
window, the entry is rejected. Fail: "Duplicate Schedule for same school/studio, please
check !".
Source: SXM544.RPG lines 491-527.

### BR-011: Schedule Start and End Times Are Required and Ordered

Both times must be keyed. Each must be a valid time (0 to 2359 with minutes 00-59). The
end time must be later than the start time. Fail: "Schedule Start/End Time must not be
blank !" / "Invalid Time entered !" / "Schedule End Time must be later than Start Time !".
Source: SXM544.RPG lines 529-579.

### BR-012: Break Windows Are Optional but Must Be Paired, Ordered, and Inside the Schedule

Tea Break 1, Lunch, and Tea Break 2 are each optional as a pair: if either time of a pair
is keyed, both must be keyed. Each keyed time must be a valid time. Within a pair the end
must be later than the start. Every break window must fall strictly inside the schedule
window (after start, before end) and in sequence: Tea Break 1 before Lunch before Tea
Break 2.
Source: SXM544.RPG lines 581-817.

### BR-013: Examiner 1 Is Required; Examiners 2 and 3 Are Optional but Must Exist

Examiner slot 1 must be filled; slots 2 and 3 may be blank. Each keyed examiner number
must exist in the Examiner Master (SXMENR). Fail: "Examiner Number must not be blank !" /
"Examiner not exist, please check !".
Source: SXM544.RPG lines 821-965.

### BR-014: Examiner Name and Type Are Resolved from Teacher or Contract-Teacher Master

Each existing examiner is classified by type from the Examiner Master. Type '1' means a
teacher: the name is resolved from the Teacher Master (STCMST) through SST508. Any other
type means a contract teacher: the name is resolved from the Contract Teacher Master
(SXMTCH) through SST508. If the underlying master record is missing, the name is left
blank (no error).
Source: SXM544.RPG lines 842-876.

### BR-015: Terminated Teachers Cannot Invigilate

When an examiner is a teacher (type '1') whose quit date on the Teacher Master is non-zero
and on or before the examination date, the schedule is rejected. Fail: "Examiner already
terminated. Not allow to invigilate."
Source: SXM544.RPG lines 855-860 (and 920-925, 981-986 for slots 2/3).

### BR-016: Examiner Must Hold a Valid Invigilate Grade for This Exam

Each keyed examiner must have an invigilate-grade record (SXMIVG) whose valid window
covers the examination date and whose grade entry (via the Grade Master, GMGRD) matches
the exam being scheduled. Expiry date zero means "no expiry" (treated as 99999999). Added
16 August 2005. Fail: "Examiner not allow to invigilate this exam, please check!".
Source: SXM544.RPG CHKNER subroutine lines 1186-1236.

### BR-017: No Duplicate Examiner Within the Schedule

The same examiner number may not be keyed in two of the three examiner slots. Fail:
"Duplicate Examiner, please check !".
Source: SXM544.RPG lines 1015-1036.

### BR-018: Examiner Cross-School Time-Clash Check

The program scans the schedule file (SXMSDH, record format SDHL3) for all non-void rows on
the same examination date whose time window overlaps the new schedule. Rows for the SAME
school are skipped. For rows at OTHER schools, if any of the new schedule's examiners
appears in any of the row's three examiner slots, the entry is rejected. Overlap test
added 15 Nov 2019. Fail: "Examiner schedule clashes with other school,please check !".
Source: SXM544.RPG lines 1040-1110.

### BR-019: Cmd02 Search for Authorised Exam School/Store

Pressing Cmd02 opens the shared school search (SGM526) for the signed-in user. If a school
number is returned, it is copied into the Examination Centre field and the screen refreshes
(the centre short name is resolved from the School Master).
Source: SXM544.RPG lines 147-159.

### BR-020: Cmd03/Cmd04/Cmd05/Cmd06/Cmd08 Search Helpers

Cmd03 opens the studio search (SXM533); Cmd04 opens the exam code search (SXM505);
Cmd05/Cmd06/Cmd08 open the examiner search (SXM546) for examiner 1/2/3. SXM546 is staged
in its own module folder; SXM533 and SXM505 are not staged.
Source: SXM544.RPG lines 165-357.

### BR-021: Cmd07 (Grouping/Accept) Hands the Schedule to SXM553CL

After validation passes, pressing Cmd07 calls SXM553CL with 16 parameters plus a
command-key slot. If SXM553CL returns 'KA' the screen redisplays unchanged; otherwise all
entry fields are cleared. The actual grouping/accept/save behaviour is inside SXM553CL,
which is NOT staged: Unable to determine from source code.
Source: SXM544.RPG lines 1118-1146.

### BR-022: Cmd01 (Return) Exits

Pressing Cmd01 at any point ends the program; the controller then ends.
Source: SXM544.RPG lines 141, 1150-1151.

---

## 9. User Stories

(Embedded in full from SXM544-User-Stories.md)

### US-001 | Secure Access to Exam Schedule Creation

**As a** School administration user, **I want to** be sure that only authorised staff can
create exam schedules, **so that** schedules can only be created for schools the user is
authorised for. Priority: P0.

Acceptance criteria: SGM580 gate (type 'SCH', level 1+); silent exit on failure; SGM527
per-centre check on every Enter ("You are not authorised to access this school."); Cmd02
returns only authorised schools.

Business Rules Covered: BR-001, BR-002, BR-003, BR-005, BR-019.

### US-002 | Key a New Exam Schedule

**As a** Exam administration user, **I want to** key a complete exam schedule -- centre,
date, studio, exam code, start/end times, tea-break and lunch windows -- in one screen,
**so that** the exam session is recorded exactly as planned. Priority: P0.

Acceptance criteria: centre short name resolved; date validated (SGM525 + SST510), past
dates allowed; studio validated (GMSTD) with exam type resolved; exam code validated
(SGMEXML1) with name displayed; times required/valid/ordered; break pairs required,
ordered, inside window.

Business Rules Covered: BR-004, BR-006, BR-007, BR-008, BR-009, BR-011, BR-012.

### US-003 | Search Helpers for Centre, Studio, Exam Code, and Examiners

**As a** Exam administration user, **I want to** pick values from search screens instead
of remembering codes, **so that** I can key the schedule faster and with fewer errors.
Priority: P1.

Acceptance criteria: Cmd02 -> SGM526; Cmd03 -> SXM533 (not staged); Cmd04 -> SXM505 (not
staged); Cmd05/06/08 -> SXM546 filling examiner slots with type/name.

Business Rules Covered: BR-019, BR-020.

### US-004 | Assign Examiners with Validity and Clash Protection

**As a** Exam administration user, **I want to** assign up to three examiners and have the
system verify each one, **so that** only valid, available, qualified examiners are
scheduled. Priority: P0.

Acceptance criteria: slot 1 required; examiner must exist; type/name resolved; terminated
teachers blocked; invigilate grade must cover exam and date; no duplicate examiners across
slots; no cross-school overlapping assignment.

Business Rules Covered: BR-013, BR-014, BR-015, BR-016, BR-017, BR-018.

### US-005 | Duplicate-Schedule and Time-Clash Protection

**As a** Exam administration user, **I want to** be blocked from creating a schedule that
clashes with an existing one, **so that** no studio or examiner is double-booked.
Priority: P0.

Acceptance criteria: overlapping non-void schedules at the same school/studio/date/exam
block with "Duplicate Schedule for same school/studio, please check !"; void rows do not
block; every non-void overlapping row is tested.

Business Rules Covered: BR-010.

### US-006 | Grouping/Accept Hand-Off to the Follow-On Chain

**As a** Exam administration user, **I want to** accept the validated schedule so the
system creates it, **so that** the schedule becomes part of the exam timetable. Priority:
P0. Confidence: Low (SXM553CL not staged).

Acceptance criteria: Cmd07 calls SXM553CL with the full payload; 'KA' redisplays; other
returns clear the form; Cmd01 exits without accepting. Actual save behaviour: Unable to
determine from source code (SXM553CL not staged).

Business Rules Covered: BR-021, BR-022.

---

## 9A. Embedded ERD (Business View)

(Embedded in full from SXM544-ERD.md)

### 9A.1 Entity Overview

Sixteen files are referenced by the SXM544 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 and logical SXMSDHL2 for the
two scan checks). The other files are read-only reference masters used for validation and
name resolution. Two declarations (SXMEAPL2 read, WRKEXM write) belong to dead code only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan), exam+school+date+studio (logical) | Duplicate-schedule scan (via SXMSDHL2) and examiner clash scan (via SDHL3) |
| Exam Schedule Logical 2 | SXMSDHL2 | SCSRC | Exam number + school + YMD + studio | Duplicate-schedule SETLL/READE scan; definition not staged |
| Exam Schedule Logical 3 | SXMSDHL3 | SCSRC | (declared) | Declared on the F-spec but not referenced by any operation |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter; exam type resolution |
| Exam Studio (search copy) | XMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base number | Exam-type description (SGBSNM) resolution |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) | Exam code validation; exam number/name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name and quit date |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves the exam number of a grade entry |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | DEAD CODE: read only inside uncalled subroutine VALID |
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
        numeric StartTime
        numeric EndTime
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
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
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
        numeric QuitDate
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
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber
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
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER_VIEW : "code view over exam master"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER : "grade entry"
    GRADE_MASTER }o--|| EXAM_CODE_LOOKUP : "grade belongs to exam"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Exam Schedule Header (SXMSDH / SXMSDHL2 / SXMSDHL3)

The exam schedule records. Duplicate check via logical SXMSDHL2 keyed exam number + school
+ YMD + studio; examiner clash scan via SXMSDH record format SDHL3 positioned at the
schedule date. Rows with status 'V' are skipped in both scans.

> **Gap:** none of these file sources are staged. Fields below are provable from SXM544.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | via logical key | Numeric 6,0 (inferred) | Part of RTRSHE key | First component of the duplicate-check key |
| School Number | SXSSTR | Numeric 3,0 (inferred) | Part of RTRSHE key | Matched against the entered centre; same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via logical key / RTRENR | Numeric 8,0 | Part of both keys | Converted from the keyed date via DAT507 |
| Studio Number | via logical key | Numeric 3,0 (inferred) | Part of RTRSHE key | Matched against the entered studio |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped in both scans |
| Start Time | SXSSTI | Numeric 4,0 (inferred) | -- | Overlap tests against the new schedule |
| End Time | SXSETI | Numeric 4,0 (inferred) | -- | Overlap tests against the new schedule |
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

#### 9A.3.4 Exam Code Lookup (SGMEXML1)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM / chain field | Character 8 | PK (inferred) | The keyed/searched Examination Code |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Stored as EXMNUM; used in both scans |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

#### 9A.3.5 School Master (TBLSTR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Examination Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

#### 9A.3.6 Examiner Master (SXMENR)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2/EN3 / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher |

#### 9A.3.7 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) |
| Quit Date | STQDAT | Numeric 8,0 (inferred) | -- | Non-zero and <= exam date blocks the schedule (ERR,30) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

#### 9A.3.8 Examiner Invigilate Grade (SXMIVG)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero = 99999999 |

#### 9A.3.9 Grade Master (GMGRD)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXIGNU (chain field) | Numeric (inferred) | PK (inferred) | Resolved from the invigilate-grade record |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number |

#### 9A.3.10 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

#### 9A.3.11 Dead-Code Entities: Exam Application List (SXMEAPL2) and Exam Work File (WRKEXM)

SXMEAPL2 is read (rows with status 'A' for the school + year-month, matched to the exam
through the Grade Master) and WRKEXM is written -- but only inside subroutine VALID, which
no code path ever calls. No live behaviour involves either file. Unable to determine from
source code (layouts not staged).

### 9A.4 Relationship Descriptions

All relationships are application-enforced only; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDHL2 -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains XMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist; exam number/name resolved. |
| R-003 | Exam Schedule Header | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot must reference an existing examiner; clash scan compares slots against existing rows. |
| R-005 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master (quit-date check); other types to the contract teacher master. |
| R-006 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | At least one grade window must cover the exam date and exam. |
| R-007 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-008 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | Code-keyed view over the exam master family (not staged; inferred). |
| R-009 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two-scan validation | Duplicate check uses logical SXMSDHL2 (exact key); clash check scans SXMSDH/SDHL3 by date only and filters in-program. |
| Status-gated rows | Schedule rows with status 'V' (void) are ignored by both scans. Other status values: Unable to determine from source code. |
| Time overlap logic | Three overlap conditions (start inside, end inside, containment). |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher (quit-date rule); any other type = contract teacher. |
| Best-effort name resolution | Missing master rows leave the name blank without error. |
| No writes on live paths | The only write statement (WRITE WRKEXM) sits in dead code; persistence is delegated to SXM553CL (not staged). |
| Dates converted at runtime | Keyed dates displayed DD/MM/YYYY; scans use YMD numerics via DAT507. |

---

## 10. Validation Rules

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

## 11. Business Objects

| Object | Type | Purpose |
|---|---|---|
| Exam schedule session | Screen transaction | The keyed schedule (centre, date, studio, exam, window, breaks, examiners) |
| Validation chain | Inline logic | 15 ordered checks protecting schedule integrity |
| Search helpers | External programs | SGM526, SXM533, SXM505, SXM546 value pickers |
| Accept hand-off | External program call | SXM553CL receives the validated payload on Cmd07 |

---

## 12. Database Analysis

### 12.1 SXMSDH (Exam Schedule Header, record format SDHL3)

Read via SETLL/READE positioned at the schedule YMD for the examiner clash scan. Fields
touched: SXSSTS, SXSSTI, SXSETI, SXSSTR, SXEEM1/2/3. Definition not staged.

### 12.2 SXMSDHL2 (Exam Schedule Logical 2)

Read via SETLL/READE keyed exam number + school + YMD + studio for the duplicate scan.
Fields touched: SXSSTS, SXSSTI, SXSETI. Definition not staged.

### 12.3 SXMSDHL3

Declared on the F-spec; no operation in this program references it.

### 12.4 GMSTD / XMSTD (Exam Studio Master)

Chained for studio validation (GMSTD) and the Cmd03 search check (XMSTD). Fields touched:
studio description (SXIDSC). Definitions not staged.

### 12.5 GMBSE (Exam Base)

Chained via RTRBSE to resolve the exam-type description (SGBSNM). Definition not staged.

### 12.6 SGMEXML1 (Exam Code Lookup)

Chained on the exam code; fields touched: SXMNUM, SXMNAM. Definition not staged.

### 12.7 TBLSTR (School Master)

Chained on the centre; fields touched: STSHRT. Staged copy: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

### 12.8 SXMENR / STCMST / SXMTCH (Examiner, Teacher, Contract Teacher Masters)

Examiner chained for existence/type/real number; teacher/contract-teacher chained for name
parts (SST508) and quit date (STQDAT). Definitions not staged.

### 12.9 SXMIVG / GMGRD (Invigilate Grade / Grade Master)

SXMIVG scanned per examiner for validity windows; GMGRD chained to resolve the grade's
exam number. Definitions not staged.

### 12.10 MENUCTL (System Control)

Chained on key 1 for CTLCTR/CTLSCR. Staged copy: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 12.11 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

(See section 9A.2 for the full mermaid ERD source.)

---

## 13. Data Flow

1. User profile -> SGM580 -> internal user number -> SXM544 parameter.
2. Keyed screen values -> validation chain reading TBLSTR, SXMENR, STCMST/SXMTCH, GMSTD,
   GMBSE, SGMEXML1, SXMSDHL2, SXMSDH, SXMIVG, GMGRD.
3. Validated payload -> SXM553CL (Cmd07). No file writes by SXM544.
4. MENUCTL -> screen header/footer. DATE10/DAT507 -> current date display.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record (SXM544FM)

| Screen Field | Row/Col | Type | Notes |
|---|---|---|---|
| Program ID 'SXM544' | 1,2 | Constant | Header |
| System name centred (CTLCTR) | 1,18 | Output | From MENUCTL |
| Title 'Create New Examination Schedule' | 2,18 | Constant | Header |
| Date / Time | 1-2,65 | Output | System date (SCDATE) and clock (TIME) |
| Footer title (CTLSCR) | 21,2 | Output | From MENUCTL, underlined |
| ERROR message | 20,11 | Output 60A | Red error line |
| Examination Centre (STRNO) | 3,31 | Input 3Y 0B | Required; Cmd02 fills |
| Centre name (CTRNAME) | 3,35 | Output 8A | STSHRT |
| Examination Date (SCHDTE) | 4,31 | Input 8Y 0B | Edit '  /  /    ' (DD/MM/YYYY) |
| Examination Studio (STDNO) | 5,31 | Input 3Y 0B | Required; Cmd03 fills |
| Studio description (STDDSC) | 5,35 | Output 40A | Blue |
| Examination Code (EXAM) | 6,31 | Input 8A B | Required; Cmd04 fills |
| Exam description (EXMDSC) | 6,40 | Output 40A | Pink |
| Schedule Start Time (SSTIME) | 8,31 | Input 4Y 0B | Edit '  :  ' |
| Schedule End Time (SETIME) | 8,64 | Input 4Y 0B | Edit '  :  ' |
| Tea Break Start/End Time 1 (TB1STM/TB1ETM) | 10,31/64 | Input 4Y 0B | Pair |
| Lunch Start/End Time (LBSTM/LBetM) | 12,31/64 | Input 4Y 0B | Pair |
| Tea Break Start/End Time 2 (TB2STM/TB2ETM) | 14,31/64 | Input 4Y 0B | Pair |
| Schedule Batch Status (SCHSTS) | 19,31 | Input 1A B | Display-only in practice (never populated) |
| Status description (STSDSC) | 19,33 | Output 15A | Never populated |
| Examiner 1 number (EN1) | 16,31 | Input 8Y 0B | Required |
| Examiner 1 real#/type/name (EXMN1/EXMNT1/EXNER1) | 16,40/46/48 | Output | Resolved |
| Examiner 2 block | 17 | Input/Output | Optional |
| Examiner 3 block | 18 | Input/Output | Optional |
| Command labels | 22-24 | Constant | Cmd01 Return, Cmd02 Srch Exam Store, Cmd03 Srch Studio, Cmd04 Srch Exam, Cmd05/06/08 Srch Exmner1/2/3, Cmd07 Grouping/Accept (red) |

Highlighting: indicators 21-36 mark the failing field group (row-level DSPATR RI/PC with
turquoise color).

---

## 15. Reports

No reports are produced by this module.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| SGM580 | SXM544CL | Auth gate | Available (SCSRC) |
| DATE10 | SXM544 | Current date with century | Available (CTLSRC) |
| DAT507 | SXM544 | Date conversion DMY<->YMD | Available (CTLSRC; staged _SUBPROGRAMS) |
| SGM526 | SXM544 (Cmd02) | Authorised school search | Available (_SUBPROGRAMS) |
| SXM533 | SXM544 (Cmd03) | Studio search | Not found |
| SXM505 | SXM544 (Cmd04) | Exam code search | Not found |
| SXM546 | SXM544 (Cmd05/06/08) | Examiner search | Available (staged folder) |
| SST508 | SXM544 | Name formatting | Available (_SUBPROGRAMS) |
| SGM525 | SXM544 | Calendar date validation | Available (_SUBPROGRAMS) |
| SST510 | SXM544 | Second date check with message | Available (_SUBPROGRAMS) |
| SGM527 | SXM544 | School authority check | Available (_SUBPROGRAMS) |
| SXM553CL | SXM544 (Cmd07) | Accept/grouping hand-off | Not found |

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SXM544FM | SCRN1 | SXM544 |

---

## 17. Error Handling

- All validation errors go to the SCRN1 error line (row 20, col 11, red) via the ERR
  compile-time array (30 entries); the failing field group is highlighted with indicators
  21-36; the screen redisplays with the user's input intact.
- SST510 supplies its own message text (ERRMSG field) which is shown verbatim.
- The controller fails silently on an auth failure (no message).
- Five declared messages are never shown: ERR,12, ERR,15, ERR,16 (never assigned),
  ERR,25 (past-date check commented out), ERR,29 (SXMECA check commented out).

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 (type 'SCH', MINLVL=1, PRGNM 'SXM544') from SXM544CL |
| Access level | Hardcoded 1 in SXM544CL |
| Per-school authority | SGM527 on every Enter (ERR,27) |
| Internal user number | SGM580 output passed as INNUMB |
| Write authority | None on live paths (WRKEXM write is dead code) |
| Failure behaviour | Silent exit on auth failure |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration Menu] --> CLP[SXM544CL controller]
    CLP --> AUTH[SGM580 auth gate]
    CLP --> RPG[SXM544 screen program]
    RPG --> DT1[DATE10]
    RPG --> DT2[DAT507]
    RPG --> S526[SGM526 school search]
    RPG --> S533[SXM533 studio search - Not found]
    RPG --> S505[SXM505 exam code search - Not found]
    RPG --> S546[SXM546 examiner search]
    RPG --> ST8[SST508 name format]
    RPG --> S525[SGM525 date check]
    RPG --> ST10[SST510 date check]
    RPG --> S527[SGM527 authority]
    RPG --> S553[SXM553CL accept hand-off - Not found]
```

### Hierarchy Table

| Level | Program | Role |
|---|---|---|
| 0 | Menu | Launches SXM544CL |
| 1 | SXM544CL | Auth + call |
| 2 | SXM544 | Screen program |
| 3 | SGM526, SXM533, SXM505, SXM546, SST508, SGM525, SST510, SGM527, DATE10, DAT507, SXM553CL | Callee programs |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SXM544CLC[SXM544CL.CLP] --> SXM544R[SXM544.RPG]
    SXM544R --> SXM544FM[SXM544FM.DSPF]
    SXM544R --> MENUCTL[MENUCTL.pf]
    SXM544R --> TBLSTR[TBLSTR.pf]
    SXM544R --> SXMENR[SXMENR]
    SXM544R --> STCMST[STCMST]
    SXM544R --> SXMTCH[SXMTCH]
    SXM544R --> GMSTD[GMSTD]
    SXM544R --> GMBSE[GMBSE]
    SXM544R --> SGMEXML1[SGMEXML1]
    SXM544R --> SXMSDHL2[SXMSDHL2]
    SXM544R --> SXMSDH[SXMSDH]
    SXM544R --> SXMIVG[SXMIVG]
    SXM544R --> GMGRD[GMGRD]
    SXM544R -.dead.-> SXMEAPL2[SXMEAPL2]
    SXM544R -.dead.-> WRKEXM[WRKEXM]
```

---

## 21. Logical Architecture

Three layers: (1) CL controller for authentication; (2) OPM RPG III full-screen program
carrying the entire validation chain inline; (3) external utility/search/accept programs.
Persistence is fully delegated to SXM553CL -- this module is a pure validation and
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

The validation chain is ~700 lines of inline RPG III with 30 message slots, 16 indicator
groups, and 13 chained/scanned files. High maintenance risk; first-failure semantics mean
test coverage must exercise every branch.

### 23.2 Notable Patterns

- SETLL/READE key-list scans (RTRSHE, RTRENR) instead of chains for range scans.
- Compile-time ERR array indexed by number (MOVEL ERR,n ERROR).
- Indicator-group highlighting (SETON 212223 style) for multi-field errors.
- Type dispatch on examiner type ('1' teacher vs contract) duplicated six times
  (3 Cmd handlers + 3 validation blocks).

### 23.3 Missing Documentation

- SXM553CL, SXM533, SXM505 not staged -- accept and two search flows undocumented.
- All exam master/schedule file layouts not staged.

### 23.4 Commented-out / Removed Code

| Location | Code | Note |
|---|---|---|
| Lines 51-52 | SCHUAL, XMECA file declarations | 07032F: per-store user-access file and fundamental-exam file removed |
| Lines 377-389 | KEYSTR CHAIN SCHUAL block | 07032C: replaced by unconditional SGM527 check |
| Lines 432-436 | Past-date rejection (ERR,25) | Disabled 041203 ("Allow user to input passed exam date") |
| Lines 444-446 | RTRSTD CHAIN XMSTD in validation | Replaced by GMSTD chain |
| Lines 474-481 | SXMECA fundamental-exam check (ERR,29) | Commented out |
| Lines 496 | CHAIN SXMSDHL2 alternative | Replaced by SETLL/READE |
| Lines 699-703 | Mandatory lunch-end-zero check | Commented out (lunch pair may be fully blank) |
| Lines 1024, 1032 | MOVEL*BLANKS EXNER3 in duplicate-examiner errors | Commented out |
| Lines 1156-1181 | VALID subroutine | Dead code -- never called; only WRKEXM write in the program |

Additional observation: the Cmd03 studio-search failure shows ERR,24 ("You are not
authorised to access this school."), which mislabels a studio lookup failure. The Cmd08
handler chains EN3 (not E3) to SXMSHMR... -- actually chains EN3 to SXMENR, consistent
with the other handlers which chain the E# variable; Cmd05/06 chain E1/E2 but Cmd08 chains
EN3 -- a minor inconsistency (EN3 equals E3 after the Z-ADD, so behaviour is unaffected).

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
| SXMSDHL2 | Read (scan) | Not found |
| SXMSDH (recfmt SDHL3) | Read (scan) | Not found |
| SXMSDHL3 | Declared only | Not found |
| SXMENR | Read | Not found |
| STCMST | Read | Not found |
| SXMTCH | Read | Not found |
| SXMIVG | Read (scan) | Not found |
| GMGRD | Read | Not found |
| SXMEAPL2 | Read (dead code) | Not found |
| WRKEXM | Write (dead code) | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SXM544CL / SXM544 / SXM544FM | This module (staged) |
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
| SXM553CL | Not found |
| TBLF03 / TBLF04 | Available (CTLSRC/MMSRC) -- declared as PLIST in SXM544 but never called |

### A.3 Display Files

| File | Record Formats | Availability |
|---|---|---|
| SXM544FM | SCRN1 | This module (staged) |

### A.4 Printer Files

None.

### A.5 Summary

16 database files referenced (14 live + 2 dead-code), 13 external programs called (3 Not
found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM544CL.CLP | 32 | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544CL.CLP |
| SXM544.RPG | 1309 | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544.RPG |
| SXM544FM.DSPF | 169 | 01_SOURCE_FILE\SXM544CL_Create_New_Exam_Schedule\SXM544FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source |
| 2.0 | December 2026 | Business View v2; sections 8/9/9A embed BR wiki, user stories, and full ERD |

---

## Appendix D: Program Call Matrix

### D.1 SXM544CL (2 called programs)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | Auth gate | BIBASSRC/SCSRC |
| SXM544 | Screen program | This folder |

### D.2 SXM544 (11 active external calls + 1 dead)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATE10 | Current date | CTLSRC |
| DAT507 | Date conversion | _SUBPROGRAMS\DAT507.rpg |
| SGM526 | Cmd02 school search | _SUBPROGRAMS\SGM526.rpg |
| SXM533 | Cmd03 studio search | Not found |
| SXM505 | Cmd04 exam code search | Not found |
| SXM546 | Cmd05/06/08 examiner search (x3) | Staged folder SXM546_* |
| SST508 | Name formatting (x9) | _SUBPROGRAMS\SST508.rpg |
| SGM525 | Date check | _SUBPROGRAMS\SGM525.rpg |
| SST510 | Date check + message | _SUBPROGRAMS\SST510.rpg |
| SGM527 | Authority check | _SUBPROGRAMS\SGM527.rpg |
| SXM553CL | Cmd07 accept hand-off | Not found |

### D.3 Summary Statistics

| Metric | Value |
|---|---|
| External programs called (active) | 11 distinct |
| Not-found dependencies | 3 (SXM533, SXM505, SXM553CL) |
| Database files (live references) | 14 |
| Dead-code file references | 2 (SXMEAPL2, WRKEXM) |
| Validation messages (declared) | 30 |
| Validation messages (actually shown) | 25 |

---

*End of SXM544 Complete Functional Specification (Business View v2.0)*
*All statements traced to staged source: SXM544CL.CLP, SXM544.RPG, SXM544FM.DSPF*
*Document standard: Business View v2 | December 2026*