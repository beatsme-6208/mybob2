# Create Licencee Exam Schedule
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S688 | Primary Program: SXM628 | Controller: SXM628CL | Batch: S681-S690 (batch 9)

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Create Licencee Exam Schedule** (menu option S688) is the interactive screen
through which an authorised school user creates a schedule for a licensee
(franchise-run) examination session. It is a **single-entry, entry-and-validation
panel**: one screen pass describes one examination session in one centre on one
date, with its start/end times, up to three breaks (tea break 1, lunch, tea break
2) and up to three named examiners. The operator keys every value by hand or
pulls them in with the screen's search keys (F2 exam store, F4 exam code,
F5/F6/F8 examiner 1/2/3), presses Enter to validate, and -- when every check
passes -- presses **F7 (Cmd 07 = Grouping/Accept)** to hand the completed
schedule to a partner program that performs the actual creation.

Key characteristics, all from the staged source:

- **The panel itself writes nothing.** SXM628 declares the schedule file (as a
  read-oriented key rename) but contains no write, update, delete or clear
  opcode anywhere; the creation is delegated to **SXM629CL** on F7, whose source
  is **not staged**. What is written on F7 is therefore "Unable to determine
  from source code." (section 23).
- **No change and no delete path.** The only write path in the module is the F7
  hand-off; there is no correction or cancellation of a saved schedule from this
  screen (that is S689's job).
- **No batch job.** The controller contains no SBMJOB, no message queue
  (MSGJOBQ) and no job queue (GETQJ); every step -- entry, validation, the F7
  call -- runs in the operator's interactive job.
- **The studio is not chosen.** The studio number and description are always
  force-copied from the centre; the former "search studio" function (F3) is
  printed as a legend but its program code is entirely commented out, so F3 does
  nothing.
- **Guard rails (in application order):** the centre must be keyed and exist;
  the date must be keyed, be a real calendar date and pass the system date
  check; the exam code must be keyed and exist; no overlapping non-verified
  schedule may already exist for the same exam/centre/date/studio; the session
  times and the three break pairs must be present as required, in range and in
  order; examiners 1 and 2 are mandatory and examiner 3 optional, each must
  exist, be authorized to invigilate this exam on this date, not be duplicated,
  and not already be booked in another school on that date.
- **Rejections are precise.** Every failure shows a specific message in the red
  message line and highlights the offending field(s); the keyed data is kept so
  the operator corrects and re-enters.
- **Batch entry.** After a successful F7 that does not return the review key,
  the screen is blanked so the operator can book the next session back to back.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SXM628CL.CLP | 32 | Controller: RTVUSRPRF, SGM580 authorization gate (SCH / min 1 / PRGNM 'SXM628'), CALL SXM628 with the internal user number and a dead second parameter |
| SXM628.RPG | 1233 | Entry/validation panel: captions, system date/time, blank-initialisation, the search-key handlers, the full validation chain, the F7 hand-off, the examiner-authorization subroutine, the 29-message table (331 col-7 comment lines, 0 col-7 dash lines) |
| SXM628FM.DSPF | 169 | Display file: single record SCRN1 (24x80), 8 function keys, legends, ROLLUP/ROLLDOWN (unreferenced) |
| SGM580.RPG | staged | shared school-user authorization program called by the controller |
| SXM629CL | not staged | the F7 partner program that performs the actual schedule creation |

### 1.2 Scope

In scope: the controller's authorization and parameter hand-off, every key path
in the panel (F1, F2, F4, F5, F6, F8, Enter, F7; F3 is a dead legend), the
display file behaviour, the 29 in-program messages, the examiner-authorization
subroutine, and the program's dead/defective code. Out of scope / not
traceable: SXM629CL (F7 writer, not staged), SXM505 (F4 exam search, not
staged), SXM546 (examiner search, not staged), SXM533 (F3 studio search, dead
and not staged), and the DDS of every referenced file (MENUCTL, SFCMST,
SGMEXML1, STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2, SXMSDHL3, RSXMSDH
-- all unstaged). Where those internals matter this document states: "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SXM628CL.CLP (CLP, controller, 32 lines)

```
RTVUSRPRF  RTNUSRPRF(&ASUSR)                       signed-on profile
CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR
       &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
  &MINLVL = 1   &PRGNM = 'SXM628'
IF &CANCOD *NE 'OK' THEN(GOTO CMDLBL(END))
CALL PGM(SXM628) PARM(&INNBR &ES#)                 &ES# = 0, unused by the panel
END: ENDPGM
```

- **Auth pattern**: the standard SGM580 school-user check -- user group **'SCH'**,
  minimum access level **1** (decimal 1 0), and **PRGNM 'SXM628'**, which is
  exactly the program actually called: **no PRGNM cross-naming quirk** (contrast
  SGM664CL, which passes 'SWS556', and the IU family, which uses GETUSR with
  USRGRP=EDU).
- The panel receives two positional parameters: the internal user number returned
  by SGM580 (used) and the value of the controller's &ES# (an uninitialized
  decimal, value 0) whose matching panel parameter is declared but never
  referenced (dead). The store number SGM580 returns is not used further.
- **No batch job is submitted**: no SBMJOB, no MSGJOBQ/GETQJ, no member
  services. Everything runs in the caller's job.
- Unused controller variables: &FLAG, &INCNTR, &NAME, &CMD.

### 2.2 SXM628.RPG (OPM RPG, 1233 lines)

**F-specs** (lines 7-25):

| File | Spec | Use |
|---|---|---|
| SXM628FM | CF E WORKSTN | the screen (SCRN1) |
| MENUCTL | IF E DISK | captions (CHAIN record 1 at start-up) |
| STCMST | IF E K DISK | teacher name (examiner type '1') |
| SXMTCH | IF E K DISK | licensee-teacher name (examiner type not '1') |
| SGMEXML1 | IF E K DISK | exam code + exam name (logical view) |
| SGMGRD | IF E K DISK | grade-to-exam mapping (authorization) |
| SXMENR | IF E K DISK | examiner number + type |
| SFCMST | IF E K DISK | examination centre + description |
| SXMIVG | IF E K DISK | examiner invigilation windows + grade |
| SXMSDHL2 | IF E K DISK | duplicate-schedule overlap check (logical view) |
| SXMSDHL3 | IF E K DISK | examiner cross-school clash check (logical view) |
| RSXMSDH | KRENAME SDHL3 | declared only -- **no write opcode exists** |
| GMBSE / XMEAPL2 / XMSTD / RKEXM / GMSTD / CHUAL | commented out (`F*...`) | dead file declarations |

**E-list** (line 27): `ERR 1 30 60` -- 29 in-program messages, texts at lines
1205-1233, numbers in columns 71-72.

**Structure**:
- Start-up (lines 36-56): *ENTRY PLIST (user number + dead parameter); CHAIN
  MENUCTL (captions, no miss handler); CALL DATE10 for the century date and the
  time; CALL DAT507 DMY-to-YMD (the result's only consumer is dead); the
  KLIST/PLIST definitions (several dead); EXSR INITV to blank/zero every screen
  field.
- Main loop TAG START (line 107): EXFMT SCRN1; clear the field-highlight
  indicators (21-41) and the message line.
- F1 (Cmd 01, line 114): GOTO END.
- F2 (Cmd 02, lines 119-131): search the authorised exam store (SGM526), fill
  the centre, look up the centre name, return to the screen.
- F3 (Cmd 03, lines 135-160): **entirely commented out** -- the studio search
  (SXM533 + the studio-file lookups) is gone; F3 does nothing.
- F4 (Cmd 04, lines 165-182): search the exam code (SXM505), fill the code,
  look up the exam number and name.
- F5 / F6 / F8 (Cmd 05/06/08, lines 186-322): search examiner 1/2/3 (SXM546),
  fill number, type and name (via SXMENR + STCMST or SXMTCH + SST508).
- Validation chain (lines 326-1035): centre, date, exam code, duplicate
  schedule, session and break times, examiners 1-3 (existence, authorization,
  duplication, cross-school clash) -- details in section 3 and section 10.
- F7 (Cmd 07, lines 1041-1071): "F7 not pressed -> redisplay" gate; with F7,
  CALL SXM629CL (17 parameters), review or blank by the returned key.
- Subroutines: CHKNER (lines 1111-1161) examiner authorization; INITV (lines
  1166-1200) field blanking.
- A fully commented-out "VALIDATE ENTRIES" block (lines 1078-1106) that would
  have written active exam applications to a work file.

### 2.3 SXM628FM.DSPF (169 lines)

Single control record **SCRN1**, 24x80, *DS3, CHGINPDFT, MSGLOC(24), PRINT,
KEEP. Function keys CF01-CF08 (all always available), plus **ROLLUP(88)** and
**ROLLDOWN(89)** -- the latter two are declared but the RPG has no handler for
them and the screen has no subfile, so they are inert. The layout is detailed in
section 14.

## 3. Functional Specification

### 3.1 What the module does (business language)

The operator who needs to create a licensee examination schedule opens this
screen, assembles one examination session -- its centre, date, code, start/end
times, up to three breaks and up to three named examiners -- either by typing or
by using the search keys. On a plain Enter the panel runs its full validation
chain; any failure returns a precise message and highlights the offending field,
keeping the operator's entries so they can be corrected. When everything passes
and the operator presses F7, the completed schedule is handed to the creation
program (SXM629CL). A review return leaves the data on screen; any other return
blanks the panel for the next session. The panel itself saves nothing and never
modifies or deletes an existing schedule.

### 3.2 Inputs (panel fields)

| Field | Position | Meaning |
|---|---|---|
| Examination Centre | row 3, col 31 | the centre number (mandatory); the centre name shows in blue next to it |
| Examination Date | row 4, col 31 | the exam date, keyed DD/MM/YYYY (mandatory) |
| Examination Studio | row 5, col 31 | forced equal to the centre (display only) |
| Examination Code | row 6, col 31 | the exam code (mandatory); the exam name shows in pink next to it |
| Schedule Start / End Time | row 8, cols 31 / 64 | session start and end, HHMM 24-hour (both mandatory) |
| Tea Break 1 Start / End | row 10, cols 31 / 64 | optional pair, must sit inside the session |
| Lunch Start / End | row 12, cols 31 / 64 | optional pair, between tea break 1 and tea break 2 |
| Tea Break 2 Start / End | row 14, cols 31 / 64 | optional pair, after lunch |
| Examiner 1/2/3 #/Type/Name | rows 16-18 | up to three examiners; 1 and 2 mandatory, 3 optional; type and name resolved from the registers |
| Schedule Batch Status | row 19, col 31 | displayed blank at all times (initialized, never assigned) |
| Function keys | -- | F1 return, F2 search store, F4 search exam, F5/F6/F8 search examiner 1/2/3, F7 accept (F3 is a dead legend) |

### 3.3 Processing

**Start-up:** the controller performs the SGM580 school-user check (section 2.1)
and calls the panel with the operator's internal user number. The panel loads
the central captions, takes the system date (with century) and time, blanks and
zeroes every screen field, and issues the schedule entry screen.

**Search-key paths (each returns straight to the screen without validating):**
- F2: call SGM526 for the operator's authorised exam store/school; if a store
  comes back it becomes the centre; the centre name is then looked up and shown.
- F4: call SXM505 for an exam code; when a code is returned the exam number and
  name are looked up and shown.
- F5/F6/F8: call SXM546 for examiner 1/2/3; the examiner's number, type and name
  are resolved (type '1' -> teacher master, any other type -> licensee-teacher
  file, via SST508) and shown.

**Enter path (the validation chain; the full table is in section 10):**
1. Centre keyed and exists (else messages 01/02).
2. Studio forced to the centre (no separate studio check).
3. Date keyed, a valid calendar date (SGM525), and passes the system check
   (SST510) (else 03/04 or SST510's own message). The date is converted to the
   internal YMD form.
4. Exam code keyed and exists (else 07/08).
5. No overlapping non-verified schedule for the same exam, centre, date and
   studio (else 26).
6. Session start and end times present, in range, in order (else 09/10/11/18).
7. Tea break 1, lunch and tea break 2 rules (else 13/14/17/18/22). A lunch start
   without a lunch end is NOT caught (section 23).
8. Examiner 1 and 2 keyed and existing; examiner 3 optional (else 19/21).
9. Each named examiner authorized to invigilate this exam on this date (else 20).
10. No examiner appears twice (else 23).
11. No examiner already booked in another school on that date (else 28).
12. Without F7: redisplay, keeping the keyed data.

**F7 path (F7 pressed after all checks pass):** call SXM629CL with the seventeen
values (operator user number, centre, studio, exam number, the date in its
DD/MM/YYYY display form, the session and three break time pairs, the three
examiner numbers, and a two-character return key). If the returned key is the
review code the screen is re-issued with the data retained; otherwise the panel
is blanked for the next schedule.

**F1 path:** end the program at any time.

### 3.4 Outputs

| Output | Where |
|---|---|
| 29 in-program messages (red, row 20) + field highlighting | panel |
| Centre / exam / examiner lookups (name, type) | panel |
| The 17-value schedule handed to SXM629CL on F7 | partner program (the only write path) |
| Printed/spooled output | none |
| Submitted jobs | none |

## 4. Logical Application Structure

```
Menu S688
  |
  +-- SXM628CL (CLP)
        |-- SGM580 ................ authorization gate, SCH / min 1 / 'SXM628'
        |      (MENUPRF, SCHUSR, SCHUAL, SCHPAL inside SGM580)
        +-- SXM628 (RPG) .......... the entry/validation panel
              |-- SXM628FM ........ SCRN1 display record
              |-- SGM526 .......... F2 authorised exam store search (staged: stub)
              |-- SXM505 .......... F4 exam code search (NOT staged)
              |-- SXM546 .......... F5/F6/F8 examiner search (NOT staged)
              |-- SXM629CL ........ F7 schedule creation (NOT staged)
              |-- DATE10 / DAT507 / SGM525 / SST508 / SST510 ... shared utilities
              |-- read files: MENUCTL, SFCMST, SGMEXML1, SXMENR, SXMIVG,
              |               SGMGRD, STCMST, SXMTCH, SXMSDHL2, SXMSDHL3
              +-- write files: none in SXM628 (RSXMSDH declared, never written)
```

Two layers: a thin CLP that owns authorization and passes the operator's user
number, and one RPG that is simultaneously the query layer (captions, lookups,
name resolution), the guard layer (the full validation chain) and the
dispatch layer (the F7 hand-off). The actual write layer lives outside the
module, in SXM629CL, so the module's own job performs no persistence at all.

## 5. Process Flow

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth check group SCH level 1] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP]
    B -- yes --> C[Call SXM628 with internal user number]
    C --> D[Load captions, system date and time, blank all fields]
    D --> E[Issue schedule entry screen]
    E --> F{Key pressed}
    F -- F1 Cmd 01 --> Z[End program]
    F -- F2 Cmd 02 --> G[SGM526 search authorised exam store, fill centre]
    F -- F4 Cmd 04 --> H[SXM505 search exam code, fill code and name]
    F -- F5/F6/F8 Cmd 05/06/08 --> I[SXM546 search examiner, fill number type name]
    G --> E
    H --> E
    I --> E
    F -- Enter --> J{Centre keyed and found}
    J -- no --> M1[Message 01 or 02, highlight centre] --> E
    J -- yes --> K{Date keyed, calendar valid, system check passed}
    K -- no --> M2[Message 03, 04 or the system message] --> E
    K -- yes --> L{Exam code keyed and found}
    L -- no --> M3[Message 07 or 08] --> E
    L -- yes --> N{Overlapping non-verified schedule}
    N -- yes --> M4[Message 26 duplicate schedule] --> E
    N -- no --> O{Session and break times valid}
    O -- no --> M5[Message 09 to 18 or 22] --> E
    O -- yes --> P{Examiners present, existing, authorised, unique, clash-free}
    P -- no --> M6[Message 19, 20, 21, 23 or 28] --> E
    P -- yes --> Q{F7 pressed}
    Q -- no --> E
    Q -- yes --> R[Call SXM629CL with 17 values]
    R --> S{Returned key is the review code}
    S -- yes --> E
    S -- no --> T[Blank screen for next schedule] --> E
```

## 6. Decision Logic

| # | Decision | Outcomes |
|---|---|---|
| D1 | F1 (Cmd 01) pressed? | yes -> end program; no -> next decision |
| D2 | F2 (Cmd 02) pressed? | yes -> SGM526 store search, fill centre and name, redisplay |
| D3 | F4 (Cmd 04) pressed? | yes -> SXM505 exam search, fill code, number and name, redisplay |
| D4 | F5 / F6 / F8 pressed? | yes -> SXM546 examiner search for that slot, fill number/type/name, redisplay |
| D5 | centre blank or zero (Enter)? | yes -> message 01, redisplay; no -> chain the centre master |
| D6 | centre found? | no -> message 02, redisplay; yes -> continue |
| D7 | exam date zero? | yes -> message 03, redisplay; no -> calendar + system check |
| D8 | SGM525 flags the date invalid? | yes -> message 04, redisplay; no -> SST510 check |
| D9 | SST510 flags the date (returns Y)? | yes -> show SST510's message, redisplay; no -> convert date, continue |
| D10 | exam code blank? | yes -> message 07, redisplay; no -> chain the exam master |
| D11 | exam code found? | no -> message 08, redisplay; yes -> continue |
| D12 | overlapping non-verified schedule exists? | yes -> message 26, redisplay; no -> continue |
| D13 | session times present, in range, in order? | no -> message 09/10/11/18, redisplay; yes -> break rules |
| D14 | tea break 1 rules hold? | no -> message 13/14/18/22, redisplay; yes -> lunch rules |
| D15 | lunch rules hold? | no -> message 17/18/22, redisplay; yes -> tea break 2 rules (a lunch start-only entry is not caught) |
| D16 | tea break 2 rules hold? | no -> message 13/14/18/22, redisplay; yes -> examiner checks |
| D17 | examiner 1 keyed and existing? | no -> message 19/21, redisplay; yes -> examiner 2 |
| D18 | examiner 2 keyed and existing? | no -> message 19/21, redisplay; yes -> examiner 3 (if keyed) |
| D19 | examiner 3 (if keyed) existing? | no -> message 21, redisplay; yes -> authorization |
| D20 | each named examiner authorized for this exam on this date? | no -> message 20, redisplay; yes -> duplication + clash |
| D21 | any examiner duplicated? | yes -> message 23, redisplay; no -> cross-school clash |
| D22 | any examiner already booked in another school that date? | yes -> message 28, redisplay; no -> F7 check |
| D23 | F7 (Cmd 07) pressed? | no -> redisplay (data kept); yes -> call SXM629CL |
| D24 | SXM629CL returned the review key? | yes -> redisplay (data kept); no -> blank the panel |

## 7. State Transitions

This module creates data by delegation and performs no state change of its own.
The only status that matters inside the panel is the schedule status read by the
two guard scans:

| Status value | Meaning in this module | Where used |
|---|---|---|
| V (verified) | schedule rows with this status are **skipped** by both guard scans -- only non-verified rows count as potential duplicates or clashes | duplicate-schedule check; examiner cross-school clash check |
| any other | rows with a non-verified status are the ones that can trigger the duplicate (message 26) and cross-school clash (message 28) rejections | the same two checks |

The full meaning of the other status values, and the status the created schedule
is written with, is "Unable to determine from source code." (the schedule file's
DDS and SXM629CL are not staged).

The "Schedule Batch Status" field on the panel is initialized blank at start-up
and is never assigned or read; its intended link to a schedule status is
untraceable.

No record is ever deleted; there is no reverse (un-void) transition anywhere in
the module.

## 8. Business Rules


# Create Licencee Exam Schedule
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S688 | Primary Program: SXM628 | Controller: SXM628CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Create
Licencee Exam Schedule** module (menu S688). The screen is a single-entry
schedule form: the operator keys (or searches) an examination centre, exam
date, exam code, a session start/end time, up to three breaks (tea break 1,
lunch, tea break 2) and up to three examiners, presses Enter, and -- when
every check passes -- presses F7 ("Cmd 07 = Grouping/Accept") to hand the
schedule to a partner program which performs the actual creation.

The screen title is "Create Licencee New Examination Schedule"
(SXM628FM.DSPF lines 29-30) and the program's own header comment reads
"To Create Licencee New Examination Schedule" (SXM628.RPG line 5).

**This program writes no business file itself.** It opens the schedule file
`RSXMSDH` (renamed logical view `SDHL3`) but contains no write or update
opcode anywhere; the actual schedule creation is delegated to `SXM629CL` on
F7. The source of `SXM629CL` is not in the staged set, so what gets written
on F7 is "Unable to determine from source code." (see section 11).

The content is derived strictly from the staged source:

- `SXM628CL.CLP` (controller, 32 lines)
- `SXM628.RPG` (interactive program, 1233 lines; 331 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- the rest is active code)
- `SXM628FM.DSPF` (display file, 169 lines; one record format: SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation
13. Modification History

## 1. System Overview

Examination schedules for licensee (franchise-run) schools are created on
this single form. One screen entry describes one examination session in one
studio of one centre on one date, with its timing structure and its
examiners:

- **Header** -- system date and time (yellow, line 1), the programme
  captions from the central menu control file.
- **What is examined where and when** -- Examination Centre (line 3),
  Examination Date (line 4), Examination Studio (line 5, forced),
  Examination Code plus its description (line 6).
- **Timing** -- Schedule Start/End Time (line 8), Tea Break 1 start/end
  (line 10), Lunch start/end (line 12), Tea Break 2 start/end (line 14), all
  in HHMM 24-hour form.
- **Examiners** -- up to three examiner number/type/name rows (lines
  16-18). The type column shows the examiner's category from the examiner
  register; the name is resolved from the teacher master or the licensee
  teacher file depending on that type.
- **Schedule Batch Status** (line 19) is displayed blank at all times -- the
  field is initialized but never assigned anywhere in the program.
- There is **no change and no delete path** on this screen: the only write
  path is F7, which hands the data to SXM629CL.
- The operator may enter every field by hand, or use the screen's function
  keys to search: F2 for an authorised exam store, F4 for the exam code,
  F5/F6/F8 for examiner 1/2/3. (The F3 legend "Cmd 03 = Srch Studio" is
  printed on the screen, but the corresponding program code is entirely
  commented out -- F3 does nothing.)
- After a successful F7, the screen is re-issued blank so the operator can
  key the next schedule in the same run.

## 2. How to Access This Module

- Menu: S688 -- Create Licencee Exam Schedule.
- The controller `SXM628CL` performs the authorization before the screen
  ever appears:
  1. `RTVUSRPRF RTNUSRPRF(&ASUSR)` retrieves the signed-on user profile
     (CLP lines 21).
  2. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
     &CANCOD &STRNUM &SPELVL)` where `&MINLVL = 1` (decimal 1 0) and
     `&PRGNM = 'SXM628'` (CLP lines 6, 14, 22-23). User group **SCH**,
     minimum access level **1**, and the program name matches the program
     actually called (`SXM628`) -- there is no cross-naming quirk in this
     module.
  3. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other result
     ends the program before SXM628 is reached (CLP line 24).
  4. `CALL PGM(SXM628) PARM(&INNBR &ES#)` (CLP line 30). The internal user
     number returned by SGM580 is the only parameter the RPG program uses;
     `&ES#` is declared in the CLP without an initial value and the
     corresponding RPG parameter is never referenced -- dead.
- The RPG program runs **in the interactive job** -- the CLP contains no
  `SBMJOB`; nothing in this module runs as a batch job.

## 3. User Stories

Short summary (full stories with acceptance criteria are in the companion
User Stories document):

- As an exam administrator I can create a licensee examination schedule, so
  that an exam session is bookable with a centre, date, time structure and
  named examiners.
- As an exam administrator I get search assists (exam store, exam code,
  examiner), so that I do not have to remember internal numbers.
- As an exam administrator I am stopped -- with a precise message -- when
  the data is wrong, a schedule already overlaps, an examiner is missing,
  unauthorized, duplicated or already booked in another school, so that the
  schedule file stays clean.
- As an exam administrator I can schedule several sessions back to back:
  after an accepted schedule the screen blanks out for the next one.

## 4. Business Rules

### BR-01 -- Access requires a passed school-user authorization

Only a user in school-user group **SCH** with access level at least **1**
for program **SXM628** reaches the screen. The controller calls `SGM580`
with the user group, minimum level, internal user number, user level,
program name, cancel code, school number and special level; if the returned
cancel code is not `OK` the program ends.

Evidence: SXM628CL.CLP lines 6, 14, 21-24.

### BR-02 -- The module runs in the interactive job

The controller calls the RPG program directly; there is no `SBMJOB` and no
spooled output. All screen activity and the F7 hand-off happen in the user's
job.

Evidence: SXM628CL.CLP lines 30-31 (no SBMJOB anywhere in the 32-line CLP).

### BR-03 -- Screen captions come from the central menu control file

At start-up the program chains record 1 of `MENUCTL` to load the top and
bottom caption lines (`CTLCTR` at line 1 col 18, `CTLSCR` at line 21 col 2,
both `REFFLD`-referenced from MENUCTL). There is **no miss handler** on the
chain: if record 1 is missing the captions simply display blank and the
program continues -- it never exits on this condition.

Evidence: SXM628.RPG line 42; SXM628FM.DSPF lines 26-33.

### BR-04 -- The header shows the system date and time

At start-up the program calls `DATE10` to obtain the system date with
century (displayed yellow on line 1, `EDTWRD('  /  /    ')`) and takes the
system time with the `TIME` opcode (line 2, yellow). The same date is also
converted (DMY to YMD) into the working value `CURYMD` -- a conversion whose
only remaining consumer is dead code (see section 11).

Evidence: SXM628.RPG lines 46-56; SXM628FM.DSPF lines 38-46.

### BR-05 -- The examination centre is mandatory and must exist

The centre number is required; a blank/zero centre is rejected with error 1
("Examination Centre cannot be blank !"). A non-blank centre must be found
in the examination centre master `SFCMST`; the centre description is shown
in blue next to the number, and a missing centre is rejected with error 2
("Examination Centre not found, please check !").

Evidence: SXM628.RPG lines 326-338; SXM628FM.DSPF lines 74-78, 145.

### BR-06 -- The studio is forced to be the same as the centre

The studio number and its description are always set equal to the centre
number and centre description; the operator cannot key a different studio.
The old "search studio" path (screen legend "Cmd 03 = Srch Studio") is
entirely commented out, including the calls to `SXM533` and the lookups in
the studio files -- F3 does nothing, yet its legend is still printed on the
screen.

Evidence: SXM628.RPG lines 340-343 (force), lines 135-160 (commented-out
search block); SXM628FM.DSPF lines 83-86, 147.

### BR-07 -- The exam date is mandatory, must be a real calendar date, and must pass the system date check

Three consecutive checks on the keyed date (DD/MM/YYYY display form):

1. Zero date is rejected with error 3 ("Schedule Date cannot be blank !").
2. `SGM525` is called with the date; it returns flag `Y` when the date is
   not a valid calendar date (month not 01-12, or day not 1 to the maximum
   days of that month with leap years handled), which is rejected with error
   4 ("Invalid Date keyed in !"). `SGM525` is a format/validity checker --
   it does not compare the date against today.
3. `SST510` is called with the date and returns a flag plus a 40-character
   message; when the flag is `Y` the program displays SST510's own message
   in the error line. The exact restriction SST510 enforces is "Unable to
   determine from source code." (the staged copy of SST510 is a placeholder
   stub).

The passed-date rejection that used to exist here ("Schedule for passed
date is not allowed !", error 25) is commented out with the note
"Allow user input passed date TAYLH 4/12/03" -- back-dated schedules are
therefore accepted by this screen.

Evidence: SXM628.RPG lines 347-372 (checks), 383-390 (commented-out
passed-date check); SGM525.RPG lines 25-48 (date validity algorithm).

### BR-08 -- The exam code is mandatory and must exist

A blank exam code is rejected with error 7 ("Examination Code must not be
blank !"). A keyed code must be found in the exam master logical file
`SGMEXML1`; the exam number and exam name are then carried forward and the
name is shown in pink next to the code. A missing code is rejected with
error 8 ("Examination Code not found, please check !"). A commented-out
block that used to block fundamental exams (error 29) is dead -- see
section 11.

Evidence: SXM628.RPG lines 416-443 (checks), 426-435 (commented-out
fundamental-exam block).

### BR-09 -- No overlapping schedule may already exist for the same exam, centre and date

Before timing validation, the program positions to the schedule logical
file `SXMSDHL2` on the key (exam number, centre number, schedule YMD,
studio number) and reads forward. Every record whose status is `V` is
skipped; any other record whose session window overlaps the keyed window
(start-to-start / end-to-end containment or crossing in either direction)
is rejected with error 26 ("Duplicate Schedule for same school/studio,
please check !"), highlighting the centre, date, studio, exam and start-time
fields.

Source-observable risk: the read loop has no end condition short of end-of-
file and no re-filter on the key, so records of **other dates, exams or
centres** that merely overlap in clock time can also trigger error 26.

Evidence: SXM628.RPG lines 90-94 (key), 445-481 (loop).

### BR-10 -- Session start and end times are mandatory, in range, and in order

Start time zero is rejected with error 9; end time zero with error 10. Each
time must be in the range 0000-2359 with minutes 00-59 (violations give
error 18 "Invalid Time entered !"). The start time must be strictly before
the end time, else error 11 ("Schedule End Time must be later than Start
Time !").

Evidence: SXM628.RPG lines 483-533.

### BR-11 -- Tea Break 1 rules

- Enter start only, or end only: rejected with error 18 (partial entry).
- Start time, when present, must be in range with valid minutes (error 18).
- When present, the tea break 1 start must fall **strictly inside** the
  session (after session start and before session end); otherwise error 22
  ("The timing keyed in is out of range, please check !").
- Start present with end zero: rejected with error 13.
- End time, when present, must be in range with valid minutes (error 18).
- End must be strictly after the tea break 1 start (error 14 "Tea Break End
  Time must be later than Start Time !").
- End must be before the session end (error 22).

Evidence: SXM628.RPG lines 535-606.

### BR-12 -- Lunch break rules (with one missing check)

- Enter end only (start zero, end non-zero): rejected with error 18.
- Start time, when present: must be in range with valid minutes (error 18);
  must not be before the session start (error 22); must be after the tea
  break 1 end (error 22); must be before the session end (error 22).
- End time, when present: must be in range with valid minutes (error 18);
  must be strictly after the lunch start (error 17 "Lunch Break End Time
  must be later than Start Time !"); must be before the session end
  (error 22).
- **Missing check**: unlike tea breaks 1 and 2, there is no test for
  "lunch start present with lunch end zero". A half-entered lunch (start
  only) passes all checks and is handed to SXM629CL as-is. This is why
  error 16 ("Lunch Break End Time must not be blank !") is never raised.

Evidence: SXM628.RPG lines 608-682 (no `LBSTM <> 0 AND LBETM = 0` test
anywhere in the active code).

### BR-13 -- Tea Break 2 rules

- Enter start only, or end only: rejected with error 18.
- Start time, when present: must be in range with valid minutes (error 18);
  must be after the lunch end (error 22); must be before the session end
  (error 22); a start before the session start is rejected with error 18
  (not 22 -- a message/field inconsistency, see section 11).
- Start present with end zero: rejected with error 13.
- End time, when present: must be in range with valid minutes (error 18);
  must be strictly after the tea break 2 start (error 14); must be before
  the session end (error 22).

Evidence: SXM628.RPG lines 684-765.

### BR-14 -- Examiner 1 is mandatory and must exist

A blank examiner 1 number is rejected with error 19 ("Examiner Number must
not be blank !"). A keyed number must be found in the examiner register
`SXMENR`; the examiner's internal number and type are shown, and a missing
examiner is rejected with error 21 ("Examiner not exist, please check !").

Evidence: SXM628.RPG lines 769-787.

### BR-15 -- Examiner 2 is mandatory and must exist

Same rules as examiner 1: blank gives error 19 (highlighting the examiner 2
row), not found gives error 21.

Evidence: SXM628.RPG lines 828-846.

### BR-16 -- Examiner 3 is optional

If examiner 3 is blank the row is silently cleared and the rest of the
examiner-3 checks are skipped. If a number is keyed it must exist in
`SXMENR` (missing gives error 21) and it passes the same authorization and
duplicate checks as examiners 1 and 2.

Evidence: SXM628.RPG lines 885-933.

### BR-17 -- Examiner names are resolved by examiner type

For each named examiner the program reads the type from the examiner
register (`SXETTY`). Type `1` means a system teacher: the name is taken
from the teacher master `STCMST` (first/middle/last name parts of 12/16/16
characters). Any other type means a licensee teacher: the name is taken
from the licensee teacher file `SXMTCH` (name parts of 12/16/16
characters). In both cases the three parts are passed to `SST508` to build
the 40-character display name; when the referenced teacher record is not
found the name displays blank instead of an error.

Evidence: SXM628.RPG lines 793-817 (examiner 1), 852-876 (examiner 2),
907-931 (examiner 3).

### BR-18 -- Each examiner must be authorized to invigilate this exam for the schedule date

For each named examiner the program walks that examiner's invigilation
records in `SXMIVG` (positioned on the examiner number):

- A record whose end date is zero is treated as "no expiry" (99999999).
- Records whose date window does not cover the schedule date (schedule date
  on/after the end date, or on/before the start date) are ignored.
- For each remaining record, the grade code (`SXIGNU`) must exist in the
  grade master `SGMGRD`, and that grade's exam number must equal the exam
  number being scheduled.
- If no record satisfies all three conditions, the examiner is rejected with
  error 20 ("Examiner not allow to invigilate this exam, please check!").

Evidence: SXM628.RPG lines 1111-1161 (CHKNER subroutine), called at lines
822-824, 881-883, 937-941.

### BR-19 -- The same examiner may not appear twice in one schedule

Examiner 1 vs examiner 2, examiner 1 vs examiner 3, and examiner 2 vs
examiner 3 are compared; any equality is rejected with error 23
("Duplicate Examiner, please check !"), highlighting the two rows involved.

Evidence: SXM628.RPG lines 945-966.

### BR-20 -- An examiner may not already be booked in another school on that date

The program positions the schedule logical file `SXMSDHL3` (opened with key
schedule YMD) on the schedule date and reads forward. Records with status
`V` are skipped, and records of the **same school** are skipped (the clash
check is cross-school only). If any remaining record lists one of the
keyed examiners in its examiner 1/2/3 slots, the entry is rejected with
error 28 ("Examiner schedule clashes with other school,please check !").

Source-observable risk: as with the duplicate-schedule check, the loop runs
to end-of-file without re-filtering on the date key, so a booking in another
school on a **later date** can also trigger error 28.

Evidence: SXM628.RPG lines 96-97 (key), 968-1035 (loop).

### BR-21 -- Validation runs only on plain Enter

Every function-key handler (F2 search store, F4 search exam, F5/F6/F8
search examiner) ends with an unconditional jump back to the screen **before
reaching the validation block**. The full validation chain -- centre, date,
exam, duplicate schedule, times, examiners -- therefore executes only when
the operator presses Enter with no function key. The F7 test is the very
last check: the schedule is handed on only after everything else has
passed.

Evidence: SXM628.RPG lines 130, 181, 227, 274, 321 (handlers return to
START), 1041 (F7 test after all validations).

### BR-22 -- F7 creates the schedule through the partner program

With F7 pressed and all validations passed, the program calls `SXM629CL`
with seventeen parameters in this order: internal user number, centre,
studio, exam number, schedule date (still in the DD/MM/YYYY display form),
start time, end time, tea break 1 start/end, lunch start/end, tea break 2
start/end, examiners 1/2/3, and a 2-character command key.

- If the partner program returns the command key `KA`, the screen is
  re-issued with all data **retained** (operator can review or press F7
  again).
- Any other return (or a program that does not set the key) blanks the whole
  screen via the initialization routine, ready for the next schedule.

What SXM629CL actually writes, or which return values it produces, is
"Unable to determine from source code." (its source is not staged).

Evidence: SXM628.RPG lines 1043-1071 (call and return handling).

### BR-23 -- This program itself writes no business record

The file declaration `F RSXMSDH KRENAME SDHL3` exists, but the program
contains no `WRITE`, `UPDAT`, `DELET` or `CLEAR` opcode anywhere in its
active code (verified by a full opcode scan). SXM628 is a pure entry and
validation panel; all persistence happens inside SXM629CL.

Evidence: SXM628.RPG line 22 (declaration), zero write-family opcodes in
the active code.

### BR-24 -- Errors are shown in the red message line with field highlighting

Every error is raised by loading `ERROR,n` (30-character text from the
message table at the foot of the program) into the 60-character red field on
screen line 20, and by switching on the indicators that highlight the
offending field(s) (DSPF `PC` attribute). Before every screen issue the
program clears indicators 21 through 41 and blanks the error line, so no
stale highlight survives.

Evidence: SXM628.RPG lines 108-112 (clearing), 1205-1233 (message table);
SXM628FM.DSPF line 49 (error line), per-field indicator/PC attributes.

## 5. Process Flow

1. Controller retrieves the user profile and calls SGM580 (group SCH,
   minimum level 1, program SXM628). Cancel code other than OK ends the
   run.
2. Controller calls SXM628 with the internal user number.
3. SXM628 loads the MENUCTL captions, takes the system date and time, and
   initializes the screen fields to blank/zero.
4. The schedule entry screen is issued.
5. Function keys: F1 ends the program. F2 searches an authorised exam
   store (SXM526) and fills the centre. F4 searches the exam code (SXM505)
   and fills code and description. F5/F6/F8 search examiner 1/2/3 (SXM546)
   and fill number, type and name. Each returns directly to the screen
   without validating.
6. On plain Enter the program validates, in order: centre exists; date is
   blank-checked, calendar-validated (SGM525) and system-checked (SST510);
   exam code exists; no overlapping non-verified schedule (SXMSDHL2);
   session times required/in-range/in-order; tea break 1, lunch, tea break
   2 rules; examiner 1 required and existing; examiner 2 required and
   existing; examiner 3 optional, existing if keyed; each named examiner
   authorized for this exam on this date (SXMIVG + SGMGRD); no duplicate
   examiner; no cross-school examiner clash (SXMSDHL3).
7. Any failure loads the error text, highlights the field(s), and re-issues
   the screen with the keyed data kept.
8. When everything passes: without F7 the screen is re-issued (data kept);
   with F7 the program calls SXM629CL with all 17 values.
9. SXM629CL returns key KA: screen re-issued with data retained. Otherwise:
   the screen is blanked for the next schedule.
10. F1 ends the program.

```mermaid
flowchart TD
    A[CLP: RTVUSRPRF then SGM580 auth check group SCH level 1] --> B{Cancel code is OK}
    B -- no --> Z0[Exit CLP]
    B -- yes --> C[Call SXM628 with internal user number]
    C --> D[Load MENUCTL captions, system date/time, blank all fields]
    D --> E[Issue schedule entry screen]
    E --> F{Key pressed}
    F -- F1 Cmd 01 --> Z[End program]
    F -- F2 Cmd 02 --> G[SXM526 search authorised exam store, fill centre]
    F -- F4 Cmd 04 --> H[SXM505 search exam code, fill code and name]
    F -- F5/F6/F8 Cmd 05/06/08 --> I[SXM546 search examiner, fill number type name]
    G --> E
    H --> E
    I --> E
    F -- Enter --> J{Centre keyed and found in SFCMST}
    J -- no --> M1[Error 01 or 02, highlight centre] --> E
    J -- yes --> K{Date keyed, calendar valid, SST510 check passed}
    K -- no --> M2[Error 03, 04 or SST510 message] --> E
    K -- yes --> L{Exam code keyed and found in SGMEXML1}
    L -- no --> M3[Error 07 or 08] --> E
    L -- yes --> N{Overlapping non-verified schedule in SXMSDHL2}
    N -- yes --> M4[Error 26 duplicate schedule] --> E
    N -- no --> O{Session and break times valid}
    O -- no --> M5[Error 09 to 18 or 22] --> E
    O -- yes --> P{Examiners present, existing, authorised, unique, clash-free}
    P -- no --> M6[Error 19, 20, 21, 23 or 28] --> E
    P -- yes --> Q{F7 pressed}
    Q -- no --> E
    Q -- yes --> R[Call SXM629CL with 17 parameters]
    R --> S{Returned key is KA}
    S -- yes --> E
    S -- no --> T[Blank screen for next schedule] --> E
```

## 6. Validation Rules

All checks run only on plain Enter, in the listed order (BR-21). "Ind." =
the screen fields highlighted when the rule fails.

| # | Rule | Failure message | Ind. | Source lines |
|---|---|---|---|---|
| V01 | Centre number keyed | ERR,01 | 21 | 326-329 |
| V02 | Centre exists in SFCMST | ERR,02 | 21 | 331-337 |
| V03 | Exam date keyed | ERR,03 | 22 | 347-350 |
| V04 | Date is a valid calendar date (SGM525) | ERR,04 | 22 | 353-359 |
| V05 | Date passes SST510 system check (message from SST510) | ERRMSG | 22 | 362-369 |
| V06 | Exam code keyed | ERR,07 | 24 | 416-419 |
| V07 | Exam code exists in SGMEXML1 | ERR,08 | 24 | 421-442 |
| V08 | No overlapping non-verified schedule (same exam, centre, date, studio) | ERR,26 | 21 22 23 24 25 | 445-481 |
| V09 | Session start time keyed | ERR,09 | 25 | 483-487 |
| V10 | Session start time 0000-2359 | ERR,18 | 25 | 491-496 |
| V11 | Session start time minutes 00-59 | ERR,18 | 25 | 498-504 |
| V12 | Session end time keyed | ERR,10 | 26 | 506-510 |
| V13 | Session end time 0000-2359 | ERR,18 | 26 | 514-519 |
| V14 | Session end time minutes 00-59 | ERR,18 | 26 | 521-527 |
| V15 | Session start before session end | ERR,11 | 25 26 | 529-533 |
| V16 | Tea break 1 not half-entered | ERR,18 | 27 28 | 535-540 |
| V17 | Tea break 1 start 0000-2359 (when present) | ERR,18 | 27 | 544-550 |
| V18 | Tea break 1 start minutes 00-59 | ERR,18 | 27 | 552-558 |
| V19 | Tea break 1 start strictly inside session | ERR,22 | 25 26 27 | 560-567 |
| V20 | Tea break 1 not start-only | ERR,13 | 28 | 569-575 |
| V21 | Tea break 1 end 0000-2359 (when present) | ERR,18 | 28 | 579-585 |
| V22 | Tea break 1 end minutes 00-59 | ERR,18 | 28 | 587-593 |
| V23 | Tea break 1 end after tea break 1 start | ERR,14 | 27 28 | 595-599 |
| V24 | Tea break 1 end before session end | ERR,22 | 26 28 | 601-606 |
| V25 | Lunch not end-only | ERR,18 | 29 30 | 608-613 |
| V26 | Lunch start 0000-2359 (when present) | ERR,18 | 29 | 617-623 |
| V27 | Lunch start not before session start | ERR,22 | 29 30 | 625-630 |
| V28 | Lunch start minutes 00-59 | ERR,18 | 29 | 632-638 |
| V29 | Lunch start after tea break 1 end | ERR,22 | 28 29 | 640-644 |
| V30 | Lunch start before session end | ERR,22 | 26 29 | 646-651 |
| V31 | Lunch end 0000-2359 (when present) | ERR,18 | 30 | 655-661 |
| V32 | Lunch end minutes 00-59 | ERR,18 | 30 | 663-669 |
| V33 | Lunch end after lunch start | ERR,17 | 29 30 | 671-675 |
| V34 | Lunch end before session end | ERR,22 | 26 30 | 677-682 |
| V35 | (MISSING) Lunch not start-only -- no such check exists; error 16 is never raised | n/a | n/a | 608-682 (absence) |
| V36 | Tea break 2 not half-entered | ERR,18 | 31 32 | 684-689 |
| V37 | Tea break 2 start 0000-2359 (when present) | ERR,18 | 31 | 693-699 |
| V38 | Tea break 2 start minutes 00-59 | ERR,18 | 31 | 701-707 |
| V39 | Tea break 2 start after lunch end | ERR,22 | 30 31 | 709-713 |
| V40 | Tea break 2 start before session end | ERR,22 | 26 31 | 715-719 |
| V41 | Tea break 2 start not before session start (message mismatch: error 18) | ERR,18 | 25 31 | 721-726 |
| V42 | Tea break 2 not start-only | ERR,13 | 32 | 728-734 |
| V43 | Tea break 2 end 0000-2359 (when present) | ERR,18 | 32 | 738-744 |
| V44 | Tea break 2 end minutes 00-59 | ERR,18 | 32 | 746-752 |
| V45 | Tea break 2 end after tea break 2 start | ERR,14 | 31 32 | 754-758 |
| V46 | Tea break 2 end before session end | ERR,22 | 27 31 (indicator quirk) | 760-765 |
| V47 | Examiner 1 keyed | ERR,19 | 34 | 769-776 |
| V48 | Examiner 1 exists in SXMENR | ERR,21 | 34 | 778-787 |
| V49 | Examiner 2 keyed | ERR,19 | 35 | 828-835 |
| V50 | Examiner 2 exists in SXMENR | ERR,21 | 35 | 837-846 |
| V51 | Examiner 3 (when keyed) exists in SXMENR | ERR,21 | 36 | 891-901 |
| V52 | Examiner 1 authorized for this exam on this date | ERR,20 | 34 | 822-824, 1111-1161 |
| V53 | Examiner 2 authorized for this exam on this date | ERR,20 | 35 | 881-883, 1111-1161 |
| V54 | Examiner 3 (when keyed) authorized for this exam on this date | ERR,20 | 36 | 937-941, 1111-1161 |
| V55 | Examiner 1 not equal examiner 2 | ERR,23 | 34 35 | 945-950 |
| V56 | Examiner 1 not equal examiner 3 | ERR,23 | 34 36 | 952-958 |
| V57 | Examiner 2 not equal examiner 3 | ERR,23 | 35 36 | 960-966 |
| V58 | No examiner clash in another school on this date | ERR,28 | 34 / 35 / 36 | 968-1035 |

## 7. Data Entities

| Entity (business term) | Physical/logical file | How this module uses it |
|---|---|---|
| Menu control | MENUCTL (record 1) | Read: screen captions |
| Exam centre | SFCMST | Read: validate centre, get description |
| Exam (master) | SGMEXML1 (logical) | Read: validate exam code, get exam number and name |
| Teacher | STCMST | Read: examiner name when examiner type is 1 |
| Licensee teacher | SXMTCH | Read: examiner name for other examiner types |
| Examiner register | SXMENR | Read: validate examiners, get type |
| Examiner invigilation | SXMIVG | Read: authorization check (window + grade) |
| Grade master | SGMGRD | Read: grade-to-exam mapping in the authorization check |
| Exam schedule | SXMSDHL2 / SXMSDHL3 (logical views of the schedule file) | Read: duplicate-schedule and examiner-clash checks |
| Exam schedule (write target) | RSXMSDH (logical, renamed SDHL3) | Declared only -- no write/update opcode exists in this program |
| Schedule entry screen | SXM628FM (display file, SCRN1) | The panel itself |

## 8. External Interfaces

| Program | Called from | Parameters (order) | Role |
|---|---|---|---|
| SGM580 | SXM628CL line 22 | user group 'SCH', user profile, min level (1), internal no, user level, program name 'SXM628', cancel code, school no, special level | School-user authorization |
| DATE10 | SXM628.RPG line 46 | system date out (with century) | System date |
| DAT507 | SXM628.RPG lines 50, 374 | in-date, 'DMY', 'YMD', out-date | Date format conversion |
| SGM526 | SXM628.RPG line 121 (F2) | user no out 50, school no out 30 | Search authorised exam store (staged copy is a stub -- selection behaviour "Unable to determine from source code.") |
| SXM505 | SXM628.RPG line 167 (F4) | exam code (in/out) | Search exam code -- source not staged |
| SXM546 | SXM628.RPG lines 190, 236, 283 (F5/F6/F8) | examiner no (in/out), grade out, examiner start date out | Search examiner, returns number, grade, start date (grade and date are never used afterwards) |
| SST508 | SXM628.RPG (name builds) | three name parts in, 40-char name out | Name assembly (staged copy is a stub) |
| SGM525 | SXM628.RPG line 353 | date in, flag out | Calendar-date validity (month 01-12, day within month, leap-year aware) |
| SST510 | SXM628.RPG line 362 | date in, flag out, 40-char message out | System date restriction check (staged copy is a stub -- rule "Unable to determine from source code.") |
| SXM629CL | SXM628.RPG line 1045 (F7) | 17 parameters: user no, centre, studio, exam no, date (DD/MM/YYYY form), start, end, TB1 start, TB1 end, lunch start, lunch end, TB2 start, TB2 end, examiners 1-3, command key (2) | Performs the actual schedule creation -- source not staged |
| SXM533 | commented out (lines 137-141) | centre, studio, type, model (15) | Former studio search -- dead |

## 9. Security and Authorization

- Pattern: **SGM580** (the standard school-user check), called from the CLP
  before the RPG program starts.
- Parameters: user group **SCH**, user profile (RTVUSRPRF), minimum level
  **1** (decimal 1 0), internal user number (out), user level (out), program
  name **'SXM628'**, cancel code (out), school number (out), special level
  (out).
- Cross-naming quirk: **none** -- the program name passed ('SXM628') matches
  the program actually called (SXM628).
- Denial: cancel code not `OK` ends the CLP immediately; the screen is never
  shown.
- In-program: no further authorization checks. The user number obtained by
  SGM580 is passed to SXM526 (F2 store search) and to SXM629CL (F7), so the
  partner programs see the same authorized user.
- The screen carries no record-selection authorization; everything the user
  sees is read-only master data plus the user's own keyed input.

## 10. Error Messages

The message table (SXM628.RPG lines 1205-1233) defines 29 messages, numbers
in columns 71-72. Texts below are verbatim from source, including original
spelling and punctuation.

| # | Message (verbatim) | Status | Used at (RPG line) |
|---|---|---|---|
| 01 | Examination Centre cannot be blank ! | ACTIVE | 327 |
| 02 | Examination Centre not found, please check ! | ACTIVE | 334 |
| 03 | Schedule Date cannot be blank ! | ACTIVE | 348 |
| 04 | Invalid Date keyed in ! | ACTIVE | 357 |
| 05 | Examination Studio must not be blank ! | DEAD | commented out, 393 |
| 06 | Examination Studio not found, please check ! | DEAD | commented out, 410 |
| 07 | Examination Code must not be blank ! | ACTIVE | 417 |
| 08 | Examination Code not found, please check ! | ACTIVE | 439 |
| 09 | Schedule Start Time must not be blank ! | ACTIVE | 484 |
| 10 | Schedule End Time must not be blank ! | ACTIVE | 507 |
| 11 | Schedule End Time must be later than Start Time ! | ACTIVE | 530 |
| 12 | Tea Break Start Time must not be blank ! | DEAD | never used (partial entry uses 18) |
| 13 | Tea Break End Time must not be blank ! | ACTIVE | 571, 730 (start-only cases) |
| 14 | Tea Break End Time must be later than Start Time ! | ACTIVE | 596, 755 |
| 15 | Invalid Lunch Break Start Time ! | DEAD | never used |
| 16 | Lunch Break End Time must not be blank ! | DEAD | never used (the lunch start-only check is missing) |
| 17 | Lunch Break End Time must be later than Start Time ! | ACTIVE | 672 |
| 18 | Invalid Time entered ! | ACTIVE | 494, 502, 517, 525, 537, 548, 556, 583, 591, 610, 621, 636, 659, 667, 686, 697, 705, 723, 742, 750 |
| 19 | Examiner Number must not be blank ! | ACTIVE | 773, 832 |
| 20 | Examiner not allow to invigilate this exam, please check! | ACTIVE | 1142, 1148, 1154 |
| 21 | Examiner not exist, please check ! | ACTIVE | 784, 843, 898 |
| 22 | The timing keyed in is out of range, please check ! | ACTIVE | 564, 603, 628, 642, 648, 679, 711, 717, 762 |
| 23 | Duplicate Examiner, please check ! | ACTIVE | 947, 955, 963 |
| 24 | You are not authorised to access this school. | DEAD | commented out, 153 |
| 25 | Schedule for passed date is not allowed ! | DEAD | commented out, 387 |
| 26 | Duplicate Schedule for same school/studio, please check ! | ACTIVE | 458, 466, 474 |
| 27 | You are not authorised to access this school. | DEAD | no usage at all |
| 28 | Examiner schedule clashes with other school,please check ! | ACTIVE | 985, 990, 995, 1002, 1007, 1012, 1019, 1024, 1029 |
| 29 | Fundamental Exam Schedule is not allowd to create here ! | DEAD | commented out, 431 |

Nine messages (05, 06, 12, 15, 16, 24, 25, 27, 29) are defined but never
raised by the active code.

## 11. Known Gaps and Business Risks

1. **Persistence is outside the staged source.** SXM629CL (the F7 target) is
   not staged: which file is written, in what status, and which return keys
   it uses are "Unable to determine from source code." The program's only
   declared write-capable file, RSXMSDH, is never written by SXM628 itself.
2. **Back-dated schedules are accepted.** The passed-date rejection
   (error 25) was deliberately commented out on 4/12/03 ("Allow user input
   passed date TAYLH"). Whether that is safe depends entirely on checks
   inside SXM629CL -- untraceable here.
3. **Duplicate-schedule check over-scan.** The SXMSDHL2 read loop runs to
   end-of-file without re-testing the key, so records of other dates/exams/
   centres whose clock times overlap can false-fire error 26 (lines
   445-481).
4. **Examiner-clash check over-scan.** The same pattern on SXMSDHL3 means an
   examiner booked in another school on a later date can false-fire error
   28 (lines 968-1035).
5. **Lunch break half-entry passes.** Unlike both tea breaks, a lunch start
   without a lunch end is not rejected; the data reaches SXM629CL incomplete
   (section 4, BR-12). Error 16 exists for exactly this case but is never
   raised.
6. **Message/indicator mismatches.** Tea break 2 "start before session
   start" raises error 18 (the generic invalid-time text) instead of error
   22 (line 723). The tea break 2 end-time-out-of-range failure highlights
   indicators 27 and 31 instead of 26 and 32 (lines 761-762).
7. **Dead code of note.** Fully commented-out: the studio search (Cmd 03,
   lines 135-160), the studio validation (lines 392-414), the passed-date
   check (lines 383-390), the fundamental-exam check (lines 426-435), and a
   "VALIDATE ENTRIES" block that would list active exam applications into
   WRITERWRKEXM (lines 1081-1106). Active-but-unused: the TBLF03/TBLF04
   PLISTs, the RTRCAN/KEYSTR/TYPCDE/RTRSTD KLISTs, the QJOBN/QUSER SDS
   entries, the flags ADDFLG, YYMM, CURYMD (consumer dead), TTIME (DATE10
   timeout) and the ES# parameter. The screen field "Schedule Batch Status"
   (SCHSTS) is blanked at initialization but never assigned or read.
8. **Dead screen legend.** "Cmd 03 = Srch Studio" is printed (DSPF line
   147) but the function is gone; F3 does nothing.
9. **Stub dependencies.** The staged copies of SGM526, SST508 and SST510
   are 3-line placeholders; SXM505 and SXM629CL are absent. Their internal
   behaviour (F2 store list, name format, date-restriction rule, F7 write)
   is "Unable to determine from source code."
10. **Staging corruption.** 53 non-ASCII (U+FFFD) bytes sit in the sequence-
    number and comment areas of SXM628.RPG; none affect active code. The
    CLP and DSPF are clean.
11. **Unreferenced DSPF features.** ROLLUP(88)/ROLLDOWN(89) and PRINT are
    declared (lines 8-10) but the screen has no subfile; no page-up/
    page-down behaviour exists.

## 12. Considerations for Modernisation

- Rebuild the F7 hand-off as a real service call with a defined contract
  (fields, statuses, return codes); today the 17-parameter positional call
  to an un-staged CLP is the single biggest unknown in the module.
- Replace the two SETLL-to-EOF scans with proper keyed range queries (or
  indexed overlap queries) so the duplicate and clash checks test only the
  intended date/centre scope.
- Restore the missing lunch half-entry check (or remove error 16) and fix
  the two message/indicator mismatches.
- Move the 29-message table from the RPG source into a proper message file
  and fix the verbatim typos ("not allow to invigilate", "allowd", missing
  spaces) at the same time.
- Remove or re-purpose the dead F3 legend, the dead messages, the
  commented-out code blocks and the unused KLISTs/PLISTs/SDS entries.
- Add a miss handler (or a fallback caption) for the MENUCTL chain, and
  decide whether "Schedule Batch Status" is still a required display field.
- The DD/MM/YYYY date is passed to SXM629CL in display form while internal
  checks use YMD; a single canonical date type would remove that
  dual-representation.

## 13. Modification History

Evidence comes from the source headers and in-line notes (no separate
history file is staged).

| Date (as recorded) | Author (as recorded) | Change | Evidence |
|---|---|---|---|
| 2011-02-21 | TEECH | Program created ("To Create Licencee New Examination Schedule"); DSPF generated | RPG lines 2-5; DSPF line 1, 14 |
| 91/05/15 09:42:41 | VINCENT (REL-R03M00) | DSPF amended (year as recorded; system-clock era ambiguous) | DSPF lines 2, 11 |
| (same day) 13:19:47 | QPGMR (REL-R08M00) | DSPF regenerated | DSPF line 3, 12 |
| 4/12/03 (pre-creation note preserved in code) | TAYLH | Passed-date rejection commented out ("Allow user input passed date") | RPG lines 383-390 |

The 2003 note predates the recorded 2011 creation date; it is preserved in
the staged source as-is and may carry over from a predecessor program. No
further change notes are recorded in the staged source.

## 9. User Stories

# Create Licencee Exam Schedule

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Create
Licencee Exam Schedule module (SXM628CL/SXM628) from the point of view of
the people who use it. Stories are written in plain business language and
grouped by theme so that business stakeholders, product owners and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Two boundaries matter when reading the criteria:

1. The module itself only **collects, validates and dispatches**. The
   actual creation of the schedule record is performed by SXM629CL on F7;
   its source is not staged, so criteria about what that program writes stop
   at the call ("Unable to determine from source code.").
2. There is no change and no delete path in this module, so no story
   promises a correction or a cancellation of a saved schedule.

---

## Metadata

| Field | Value |
|---|---|
| Module | Create Licencee Exam Schedule (S688) |
| Primary Program | SXM628 (entry/validation panel, 1233 source lines) |
| Controller | SXM628CL (32 source lines) |
| Display File | SXM628FM (single record format SCRN1, 169 source lines) |
| Called writer | SXM629CL (performs the schedule creation on F7) -- source not staged |
| Batch job | none -- everything runs in the interactive job (no SBMJOB) |
| Menu | S688 Create Licencee Exam Schedule |
| Business Area | Music School Administration -- licensee examination scheduling |
| Primary Users | Exam administration staff with school-user group SCH and access level 1 or higher |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM628CL.CLP, SXM628.RPG, SXM628FM.DSPF (staged); SGM580.RPG, DATE10, DAT507.RPG, SGM525.RPG (staged references); MENUCTL, SFCMST, SGMEXML1, STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2, SXMSDHL3, RSXMSDH (files referenced, no DDS staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Getting to the panel safely | US-01, US-02 | Authorized entry, a screen I can trust |
| E2 -- Booking an exam session | US-03, US-04, US-05 | Key it, search it, accept it |
| E3 -- Keeping the schedule clean | US-06, US-07 | Clear rejections, examiner governance |

---

## Epic E1 -- Getting to the panel safely

### US-01 -- Only authorized exam administrators can open the panel

**As a** exam administrator,
**I want to** be checked against my school-user rights before the schedule
panel appears,
**so that** nobody without exam-scheduling authority can start creating
examination schedules.

**Acceptance criteria**

1. Before the screen is shown, the controller performs the standard
   school-user check (SGM580) for user group SCH, minimum access level 1,
   program name SXM628 (BR-01).
2. If the check returns anything other than OK, the program ends
   immediately and the screen is never displayed (BR-01).
3. The whole run, including the F7 hand-off, happens in my own interactive
   job -- no background job is started (BR-02).

### US-02 -- The panel shows reliable context before I start typing

**As a** exam administrator,
**I want to** see the standard programme captions and today's date and time
at the top of the panel,
**so that** I am working in the right programme and I know the current date
while I key exam dates.

**Acceptance criteria**

1. The top and bottom caption lines come from the central menu control file
   (MENUCTL, record 1) -- the same captions used across the examination
   menus (BR-03).
2. The system date (with century) is shown on line 1 and the system time on
   line 2, both in yellow (BR-04).
3. If the menu control record is missing, the captions show blank and the
   panel still opens -- the missing record does not stop the session
   (BR-03; source-observable behaviour, no miss handler exists).

---

## Epic E2 -- Booking an exam session

### US-03 -- I can key one full exam session in one screen pass

**As a** exam administrator,
**I want to** key the centre, exam date, exam code, the session times, up
to three breaks and up to three examiners on a single screen,
**so that** one exam session is fully described without leaving the panel.

**Acceptance criteria**

1. The screen offers: Examination Centre (line 3), Examination Date
   (line 4), Examination Studio (line 5), Examination Code with its
   description (line 6), Schedule Start/End Time (line 8), Tea Break 1
   (line 10), Lunch (line 12), Tea Break 2 (line 14), and three
   Examiner#/Type/Name rows (lines 16-18).
2. The studio is always the same as the centre -- it is filled in for me
   and the former "search studio" function is no longer active (BR-06).
3. Times are keyed in 24-hour HHMM form; breaks are optional in pairs but
   must stay inside the session and in the order tea break 1, lunch, tea
   break 2 (BR-10 to BR-13).
4. Examiners 1 and 2 are mandatory; examiner 3 is optional (BR-14 to
   BR-16).
5. Back-dated exam dates are accepted by this panel -- the old
   passed-date rejection has been switched off (BR-07; gap section 11.2 of
   the Business Rules Wiki).
6. The panel itself saves nothing: SXM628 contains no write operation; the
   "Schedule Batch Status" line stays blank (BR-23).

### US-04 -- I can search for the values I do not remember

**As a** exam administrator,
**I want to** use the panel's function keys to look up the exam store, the
exam code and each examiner,
**so that** I do not have to remember internal numbers.

**Acceptance criteria**

1. F2 ("Cmd 02 = Srch Exam Store") asks the exam-store search program
   (SGM526) for my authorised exam store and fills the Examination Centre
   field; the centre description is then shown (BR-05; SGM526 selection
   behaviour "Unable to determine from source code." -- staged copy is a
   stub).
2. F4 ("Cmd 04 = Srch Exam") asks the exam search program (SXM505) for the
   exam code and fills the code and its description (SXM505 source not
   staged).
3. F5/F6/F8 ("Cmd 05/06/08 = Srch Exmner1/2/3") each ask the examiner
   search program (SXM546) and fill the examiner number, type and name for
   that examiner row (BR-17).
4. After any search the screen returns to the same panel with my other
   entries untouched, and no validation is triggered by a search (BR-21).
5. The F3 legend "Cmd 03 = Srch Studio" is still printed, but F3 does
   nothing -- the function has been removed (BR-06, gap section 11.8).

### US-05 -- I accept a schedule with F7 and can book the next one back to back

**As a** exam administrator,
**I want to** press F7 to hand the completed, fully checked schedule to the
scheduling program, and then continue straight into the next schedule,
**so that** I can batch-book a whole exam day quickly.

**Acceptance criteria**

1. F7 ("Cmd 07 = Grouping/Accept") works only after every validation has
   passed on a plain Enter (BR-21, BR-22).
2. The schedule is handed to SXM629CL with: my user number, the centre,
   the studio, the exam number, the date, the session start/end, the three
   break pairs, the three examiner numbers, and a return key field
   (BR-22). What SXM629CL writes is "Unable to determine from source
   code." (source not staged).
3. If the scheduling program returns the key KA, my data stays on screen
   for review; otherwise the panel blanks out ready for the next schedule
   (BR-22).
4. F1 ("Cmd 01 = Return") ends the program at any time (BR-21).

---

## Epic E3 -- Keeping the schedule clean

### US-06 -- I get a precise, well-placed rejection when my data is wrong

**As a** exam administrator,
**I want to** get one clear message in the red line at the bottom, with the
offending field(s) highlighted, when anything I keyed is invalid,
**so that** I can correct exactly the right field without guessing.

**Acceptance criteria**

1. Every rejection shows a specific message in the red message line
   (line 20) and highlights the field or fields involved (BR-24).
2. Rejections cover: centre missing or unknown (errors 01/02), date missing,
   not a real calendar date, or failing the system date check (errors
   03/04 plus the system's own message), exam code missing or unknown
   (errors 07/08), session and break time problems (errors 09-18, 22), and
   examiner problems (errors 19-21, 23, 28) (BR-05 to BR-20).
3. My keyed data is kept on screen after a rejection, so I correct and
   re-Enter without re-typing (BR-21).
4. A schedule that would overlap an existing non-verified schedule for the
   same exam, centre, date and studio is rejected as a duplicate (error
   26) (BR-09).
5. Known imperfections the business accepts today: the overlap and clash
   scans can over-react to later-dated records, a lunch start without a
   lunch end passes, and two break checks use a generic message or the
   wrong highlight (Business Rules Wiki, gaps 11.3 to 11.6).

### US-07 -- Only the right examiners can be booked, once, and only where free

**As a** exam administrator,
**I want to** the panel to refuse an examiner who does not exist, who is
not authorized to invigilate this exam on this date, who appears twice, or
who is already booked in another school on the same day,
**so that** the published schedule only contains qualified and available
examiners.

**Acceptance criteria**

1. Examiners 1 and 2 are required; a blank number is rejected (error 19),
   and a number not in the examiner register is rejected (error 21)
   (BR-14, BR-15). Examiner 3 may be left blank (BR-16).
2. Each named examiner must hold an invigilation record that covers the
   schedule date (a zero end date means no expiry) and whose grade maps to
   exactly this exam; otherwise the examiner is rejected (error 20)
   (BR-18).
3. The same examiner cannot be keyed in two of the three rows (error 23)
   (BR-19).
4. An examiner who already appears on a non-verified schedule of another
   school on that date is rejected (error 28); bookings within the same
   school do not clash (BR-20).
5. The examiner's type is shown on screen, and the name is resolved from
   the teacher master for type 1 examiners and from the licensee teacher
   file for the others; a missing referenced teacher shows a blank name
   rather than an error (BR-17).

---

## Traceability

| Story | Business rules | Source evidence (staged files) |
|---|---|---|
| US-01 | BR-01, BR-02 | SXM628CL.CLP lines 6, 14, 21-30 |
| US-02 | BR-03, BR-04 | SXM628.RPG lines 42-56; SXM628FM.DSPF lines 26-46 |
| US-03 | BR-05, BR-06, BR-07, BR-10 to BR-16, BR-23 | SXM628.RPG lines 326-443, 483-765, 769-933; SGM525.RPG lines 25-48; SXM628FM.DSPF lines 52-144 |
| US-04 | BR-05, BR-06, BR-17, BR-21 | SXM628.RPG lines 119-182, 186-322; SXM628FM.DSPF lines 36, 47, 147-151, 166-168 |
| US-05 | BR-21, BR-22, BR-23 | SXM628.RPG lines 1041-1071, 122 (declaration only) |
| US-06 | BR-05 to BR-20, BR-24 | SXM628.RPG lines 326-1035, 1205-1233; SXM628FM.DSPF line 49, per-field indicators |
| US-07 | BR-14 to BR-20 | SXM628.RPG lines 769-1035, 1111-1161 (CHKNER) |

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SXM628CL_Create_Licencee_Exam_Schedule\*

## 9A. Embedded ERD (Business View)

# Create Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** Create Licencee Exam Schedule (SXM628CL / SXM628)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SXM628CL_Create_Licencee_Exam_Schedule)
> **Physical Files:** MENUCTL, SFCMST, SGMEXML1 (logical), STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2/SXMSDHL3 (logical), RSXMSDH (logical, declared but never written); SXM628FM is a display file (not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | AS/400 user profile (RTVUSRPRF) | user profile name | Supplies the profile to SGM580; the internal user number it returns identifies the operator throughout |
| MENU_CONTROL | MENUCTL (record 1) | control record no | Top and bottom screen captions |
| EXAM_CENTRE | SFCMST | centre number | Validates the Examination Centre field; supplies the centre description |
| EXAM | SGMEXML1 (logical; physical file DDS not staged) | exam code | Validates the Examination Code field; supplies the exam number and exam name |
| EXAMINER | SXMENR | examiner number | Validates examiners 1-3; supplies internal number and examiner type |
| TEACHER | STCMST | teacher number | Examiner name when the examiner type is '1' |
| LICENSEE_TEACHER | SXMTCH | licensee teacher number | Examiner name for every other examiner type |
| EXAMINER_INVIGILATION | SXMIVG | examiner number (NER#) | Authorization: which grades each examiner may invigilate, and the date window |
| GRADE | SGMGRD | grade code (SXIGNU) | Maps the invigilation grade to the exam number it belongs to |
| EXAM_SCHEDULE | schedule file, read through logical views SXMSDHL2 and SXMSDHL3 (DDS not staged) | SXMSDHL2: exam no, centre no, schedule YMD, studio no; SXMSDHL3: schedule YMD | Read-only: duplicate-schedule overlap check and cross-school examiner-clash check |
| EXAM_SCHEDULE_TARGET | RSXMSDH (logical, renamed SDHL3; declared, never written by SXM628) | n/a from source | The intended write target -- all persistence happens inside SXM629CL, which is not staged |
| SCHEDULE_CREATE_REQUEST | (no physical file -- 17-parameter call handed to SXM629CL on F7) | n/a | One request per accepted screen: user, centre, studio, exam no, date, 6 break/session times, 3 examiners, return key |
| STORE_SEARCH_REQUEST | (no physical file -- 2-parameter call handed to SGM526 on F2) | n/a | One request per F2: user number out, store number out |
| EXAM_SEARCH_REQUEST | (no physical file -- 1-parameter call handed to SXM505 on F4) | n/a | One request per F4: exam code in/out |
| EXAMINER_SEARCH_REQUEST | (no physical file -- 3-parameter call handed to SXM546 on F5/F6/F8) | n/a | One request per search: examiner no in/out, grade out, start date out |

Note: this module **writes no business file at all**. Every file SXM628
opens is input-only (or, for RSXMSDH, declared without any write/update
opcode). The only write path is the F7 call to SXM629CL, whose source is
not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ SCHEDULE_CREATE_REQUEST : "keys and accepts schedules"
    USER ||--o| STORE_SEARCH_REQUEST : "F2 search for authorised exam store"
    USER ||--o| EXAMINER_SEARCH_REQUEST : "F5/F6/F8 search for an examiner"
    EXAM_CENTRE ||--o{ EXAM_SCHEDULE : "sessions are held at a centre"
    EXAM ||--o{ EXAM_SCHEDULE : "sessions run one exam"
    EXAM ||--o{ EXAMINER_INVIGILATION : "grade maps to exam"
    GRADE ||--o{ EXAMINER_INVIGILATION : "invigilation carries a grade"
    EXAMINER ||--o{ EXAMINER_INVIGILATION : "examiner holds invigilation records"
    EXAMINER ||--o{ EXAM_SCHEDULE : "named in examiner slots 1 to 3"
    EXAMINER ||--o| TEACHER : "type 1 examiner is a teacher"
    EXAMINER ||--o| LICENSEE_TEACHER : "other type examiner is a licensee teacher"
    EXAM_SCHEDULE ||--o| SCHEDULE_CREATE_REQUEST : "accepted screen handed to SXM629CL"
    EXAM_CENTRE ||--o{ SCHEDULE_CREATE_REQUEST : "centre and studio carried in request"
    EXAM ||--o{ SCHEDULE_CREATE_REQUEST : "exam number carried in request"
    MENU_CONTROL ||--o| SCHEDULE_CREATE_REQUEST : "captions shown while scheduling"

    USER {
        string PROFILE "signed-on user profile"
        numeric INNUMB "internal user number returned by SGM580"
    }

    MENU_CONTROL {
        numeric CTLREC "record 1"
        string CTLCTR "top caption"
        string CTLSCR "bottom caption"
    }

    EXAM_CENTRE {
        numeric STRNO "centre number"
        string SFFRDS "centre description"
    }

    EXAM {
        string EXAM "exam code, 8 characters"
        numeric SXMNUM "exam number"
        string SXMNAM "exam name"
    }

    EXAMINER {
        numeric SXENO "examiner number keyed on screen"
        numeric SXRTNU "internal examiner number"
        string SXETTY "examiner type, 1 means teacher"
    }

    TEACHER {
        numeric STTNO "teacher number"
        string STFNAM "first name"
        string SXLNAM "middle name"
        string STONAM "last name"
    }

    LICENSEE_TEACHER {
        numeric SXTNO "licensee teacher number"
        string SXFNAM "first name"
        string SXLNAM "middle name"
        string SXONAM "last name"
    }

    EXAMINER_INVIGILATION {
        numeric NERX "examiner number, file key"
        numeric SXISDT "authorization start date"
        numeric SXIEDT "authorization end date, zero means open"
        string SXIGNU "grade code"
    }

    GRADE {
        string SXGRDN "grade code"
        numeric SXMNUM "exam number the grade belongs to"
    }

    EXAM_SCHEDULE {
        numeric EXMNUM "exam number"
        numeric SXSSTR "centre number"
        numeric SCHYMD "schedule date YMD"
        numeric SXSSTD "studio number"
        numeric SXSSTI "session start time"
        numeric SXSETI "session end time"
        numeric SXEEM1 "examiner 1"
        numeric SXEEM2 "examiner 2"
        numeric SXEEM3 "examiner 3"
        string SXSSTS "schedule status, V verified"
    }

    EXAM_SCHEDULE_TARGET {
        string NOTE "declared as RSXMSDH, never written by SXM628"
    }

    SCHEDULE_CREATE_REQUEST {
        numeric INNUMB "internal user number"
        numeric STRNO "centre"
        numeric STDNO "studio, forced equal to centre"
        numeric EXMNUM "exam number"
        string SCHDTE "date in DD/MM/YYYY display form"
        numeric SSTIME "session start"
        numeric SETIME "session end"
        numeric TB1STM "tea break 1 start"
        numeric TB1ETM "tea break 1 end"
        numeric LBSTM "lunch start"
        numeric LBETM "lunch end"
        numeric TB2STM "tea break 2 start"
        numeric TB2ETM "tea break 2 end"
        numeric EN1 "examiner 1"
        numeric EN2 "examiner 2"
        numeric EN3 "examiner 3"
        string CMDKEY "2-character return key from SXM629CL"
    }

    STORE_SEARCH_REQUEST {
        string OUTNMA "user number out, 50 characters"
        string ZTRNUM "store number out, 30 characters"
    }

    EXAM_SEARCH_REQUEST {
        string EXAM "exam code in and out"
    }

    EXAMINER_SEARCH_REQUEST {
        numeric ENX "examiner number in and out"
        numeric GRDX "grade out, unused afterwards"
        numeric ESTDX "examiner start date out, unused afterwards"
    }
```

## 3. Entity Definitions

### 3.1 USER

The signed-on AS/400 profile. The controller retrieves it with RTVUSRPRF
and passes it to SGM580; the internal user number SGM580 returns (INNUMB)
is used by SXM628 to identify the operator (passed on to SGM526 on F2 and
to SXM629CL on F7).

### 3.2 MENU_CONTROL

Record 1 of MENUCTL. Two fields (CTLCTR, CTLSCR) are referenced into the
screen by REFFLD and display as the top (line 1, col 18) and bottom
(line 21, col 2) captions. Read at start-up with no miss handler.

### 3.3 EXAM_CENTRE

Examination centre master SFCMST, keyed by centre number. The keyed centre
must exist; the description (SFFRDS, 40 characters) displays in blue on
line 3 and is also copied into the studio description.

### 3.4 EXAM

Exam master read through the logical file SGMEXML1, keyed by the 8-character
exam code. A hit supplies the exam number (SXMNUM) used by every later
check and the exam name (SXMNAM) shown in pink on line 6. The physical file
DDS is not staged.

### 3.5 EXAMINER

Examiner register SXMENR, keyed by the examiner number keyed on screen.
Supplies the internal number (SXRTNU, shown) and the type (SXETTY, shown).
Type '1' means the examiner is a system teacher; any other value means a
licensee teacher -- the two determine which name file is referenced.

### 3.6 TEACHER / LICENSEE_TEACHER

Teacher master STCMST and licensee teacher file SXMTCH, both keyed by the
examiner's internal number. Each holds three name parts of 12/16/16
characters which SST508 assembles into the 40-character display name. A
miss blanks the name -- no error.

### 3.7 EXAMINER_INVIGILATION

Invigilation file SXMIVG, keyed by examiner number (NER#). Each row says:
this examiner may invigilate grade SXIGNU between SXISDT and SXIEDT (zero
end date means no expiry). The CHKNER subroutine walks the rows for each
named examiner and requires at least one row whose window covers the
schedule date.

### 3.8 GRADE

Grade master SGMGRD, keyed by the grade code SXIGNU. The authorization
check chains this file and requires the grade's exam number (SXMNUM) to
equal the exam being scheduled -- an examiner may only be booked for an
exam their invigilation grade maps to.

### 3.9 EXAM_SCHEDULE

The schedule file, read through two logical views:

- SXMSDHL2, key (exam number, centre number, schedule YMD, studio number)
  -- the duplicate-schedule overlap check positions on this key and scans
  forward, skipping records with status 'V'.
- SXMSDHL3, key (schedule YMD) -- the examiner-clash check positions on the
  schedule date and scans forward, skipping 'V' records and records of the
  same school, comparing the three examiner slots.

Both scans run to end-of-file without re-filtering on the key (see Key
Design Notes). No DDS for the underlying physical file is staged.

### 3.10 EXAM_SCHEDULE_TARGET

Declared as `F RSXMSDH KRENAME SDHL3` (line 22) but never written: the
program has no WRITE, UPDAT, DELET or CLEAR opcode. It is shown as an
entity for completeness of the logical design; the real write happens
inside SXM629CL.

### 3.11 SCHEDULE_CREATE_REQUEST

The logical object created on F7: seventeen positional parameters handed
to SXM629CL (see the attribute list in the diagram). Note the date travels
in the DD/MM/YYYY display form, not in the YMD form used by the internal
checks. The returned 2-character command key decides whether the screen is
retained (KA) or blanked.

### 3.12 STORE_SEARCH_REQUEST / EXAM_SEARCH_REQUEST / EXAMINER_SEARCH_REQUEST

Logical request objects for the F2/F4/F5-F6-F8 search assists. Each is a
positional parameter call to an external program (SGM526, SXM505,
SXM546); none corresponds to a file in this module.

## 4. Relationship Descriptions

- One USER may create many SCHEDULE_CREATE_REQUEST over time; each request
  belongs to exactly one user.
- One EXAM_CENTRE hosts many EXAM_SCHEDULE rows; a schedule row is held at
  exactly one centre (and, since the studio is forced equal to the centre,
  in exactly one "studio").
- One EXAM is run by many EXAM_SCHEDULE rows; each row runs exactly one
  exam.
- One EXAMINER holds zero or more EXAMINER_INVIGILATION rows; each row
  references exactly one EXAMINER and one GRADE.
- One GRADE is referenced by many EXAMINER_INVIGILATION rows; each grade
  belongs to exactly one EXAM (via SGMGRD.SXMNUM).
- Each EXAM_SCHEDULE row names up to three EXAMINERs (slots 1/2/3); an
  examiner may appear on many schedule rows, but only once per row.
- An EXAMINER of type '1' references one TEACHER; any other type references
  one LICENSEE_TEACHER. The reference is optional at display time -- a miss
  shows a blank name.
- MENU_CONTROL record 1 captions the panel during all scheduling activity.
- One accepted screen yields exactly one SCHEDULE_CREATE_REQUEST; that
  request carries one centre, one exam and up to three examiners.

## 5. Key Design Notes

1. **Read-only module.** SXM628 is a pure entry/validation panel: 11
   input-only (or key-only) files plus one declared-but-unused write
   target. All persistence sits in SXM629CL.
2. **Two scan keys, one physical file family.** The duplicate check and
   the clash check read the schedule data through two differently-keyed
   logical views (SXMSDHL2, SXMSDHL3), and the unused write declaration
   renames a third logical view (SDHL3) onto RSXMSDH.
3. **The studio is not a separate entity.** The studio number and
   description are force-copies of the centre number and description; the
   studio master files that used to back the F3 search are commented out of
   the source.
4. **Status 'V' = verified.** Both guard scans skip schedule rows whose
   status is 'V', i.e. only non-verified rows count as potential clashes.
   The meaning of the other status values is "Unable to determine from
   source code." (no DDS, and SXM629CL not staged).
5. **Authorization is by grade-to-exam mapping, not by a direct
   examiner-exam link.** The join is EXAMINER -> EXAMINER_INVIGILATION
   (date window) -> GRADE -> EXAM, all resolved inside the CHKNER
   subroutine.
6. **Date duality.** Internal checks use YMD (SCHYMD); the F7 request
   carries the original DD/MM/YYYY display value (SCHDTE).

## 6. Known Gaps and Migration Notes

1. **No DDS staged for any referenced file.** MENUCTL, SFCMST, SGMEXML1,
   STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2/3 and RSXMSDH have no
   staged definitions; field names and keys above are those referenced by
   SXM628's active code.
2. **SXM629CL not staged.** The write path -- file, fields, initial
   status, return keys other than KA -- is "Unable to determine from
   source code."
3. **SGM526, SST508, SST510 staged as stubs; SXM505 and SXM533 absent.**
   The search-assist and message-format internals are "Unable to determine
   from source code."
4. **Over-scan risk in both guard scans** (no key re-filter, reads to
   end-of-file) -- see Business Rules Wiki gaps 11.3/11.4. In a
   re-implementation these should become keyed range queries.
5. **RSXMSDH declaration is dead** and can be removed in any rebuild; the
   ERD keeps it only to document the apparent original intent.
6. **The "Schedule Batch Status" field (SCHSTS)** on the screen is
   blanked at initialization and never set or read; its intended link to a
   schedule status is untraceable.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | mermaid source embedded in section 2; rendered image to be created separately |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged sources in 01_SOURCE_FILE\SXM628CL_Create_Licencee_Exam_Schedule. ASCII only, no rendered images; mermaid fenced block for Figure 4. |

## 10. Validation Rules

All checks run only on a plain Enter, in the listed order (the search-key
handlers return to the screen first; F7 is the final gate). "On-screen effect"
is always: the red message on line 20, the named field(s) highlighted, and a
redisplay that keeps the keyed data.

| # | Test | Failure message |
|---|---|---|
| V0 | SGM580 (SCH, min level 1, PRGNM 'SXM628') returns OK (CLP) | controller exits at END; SGM580's own error screen, panel never runs |
| V1 | centre keyed (not blank/zero) | 01 "Examination Centre cannot be blank !" |
| V2 | centre exists in SFCMST | 02 "Examination Centre not found, please check !" |
| V3 | exam date keyed | 03 "Schedule Date cannot be blank !" |
| V4 | date is a real calendar date (SGM525) | 04 "Invalid Date keyed in !" |
| V5 | date passes the SST510 system check | SST510's own message |
| V6 | exam code keyed | 07 "Examination Code must not be blank !" |
| V7 | exam code exists in SGMEXML1 | 08 "Examination Code not found, please check !" |
| V8 | no overlapping non-verified schedule (exam/centre/date/studio) | 26 "Duplicate Schedule for same school/studio, please check !" |
| V9 | session start time keyed | 09 "Schedule Start Time must not be blank !" |
| V10 | session start time 0000-2359, minutes 00-59 | 18 "Invalid Time entered !" |
| V11 | session end time keyed | 10 "Schedule End Time must not be blank !" |
| V12 | session end time 0000-2359, minutes 00-59 | 18 |
| V13 | session start strictly before session end | 11 "Schedule End Time must be later than Start Time !" |
| V14 | tea break 1 not half-entered; start in range | 18 |
| V15 | tea break 1 start strictly inside the session | 22 "The timing keyed in is out of range, please check !" |
| V16 | tea break 1 not start-only | 13 "Tea Break End Time must not be blank !" |
| V17 | tea break 1 end in range, after its start, before session end | 14 / 18 / 22 |
| V18 | lunch not end-only; start in range and ordered | 18 / 22 |
| V19 | (MISSING) lunch not start-only -- no such check exists; message 16 is never raised | n/a |
| V20 | lunch end in range, after its start, before session end | 17 / 18 / 22 |
| V21 | tea break 2 not half-entered; start in range and ordered | 18 / 22 |
| V22 | tea break 2 start not before session start (message mismatch: 18) | 18 |
| V23 | tea break 2 not start-only | 13 |
| V24 | tea break 2 end in range, after its start, before session end | 14 / 18 / 22 |
| V25 | examiner 1 keyed | 19 "Examiner Number must not be blank !" |
| V26 | examiner 1 exists in SXMENR | 21 "Examiner not exist, please check !" |
| V27 | examiner 2 keyed | 19 |
| V28 | examiner 2 exists in SXMENR | 21 |
| V29 | examiner 3 (when keyed) exists in SXMENR | 21 |
| V30 | examiner 1 authorized for this exam on this date | 20 "Examiner not allow to invigilate this exam, please check!" |
| V31 | examiner 2 authorized | 20 |
| V32 | examiner 3 (when keyed) authorized | 20 |
| V33 | examiner 1 not equal examiner 2 | 23 "Duplicate Examiner, please check !" |
| V34 | examiner 1 not equal examiner 3 | 23 |
| V35 | examiner 2 not equal examiner 3 | 23 |
| V36 | no examiner clash in another school on this date | 28 "Examiner schedule clashes with other school,please check !" |

All failures redisplay the panel; none abort the job.

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Exam schedule (to be created) | the 17-value F7 request to SXM629CL | the unit of work of the screen; the panel itself stores nothing |
| Examination session | one screen pass (date, times, breaks) | the thing being described |
| Examination centre | SFCMST | validates the centre, supplies the description; the studio is forced equal to it |
| Examination (code) | SGMEXML1 (logical) | validates the code, supplies the exam number and name |
| Examiner | SXMENR + (STCMST or SXMTCH) + SST508 | validates examiners 1-3, supplies type and name |
| Examiner authorization | SXMIVG + SGMGRD | which exams an examiner may invigilate and over what date window |
| Existing schedule rows | SXMSDHL2 / SXMSDHL3 (logical views) | read-only: duplicate-schedule and cross-school-clash guards |
| Screen captions | MENUCTL record 1 | start-up only |
| Operator identity | the internal user number from SGM580 | passed to the store search and to SXM629CL |
| System date/time | DATE10 + TIME | header display + the calendar-check input |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SXM628FM | DSPF | CF E WORKSTN | SCRN1 only; the only "output file" (display) |
| MENUCTL | PF (staged) | IF E DISK, CHAIN record 1 (start-up) | captions; the chain's hit/miss is not consumed (no miss handler) |
| SFCMST | PF (not staged) | IF E K DISK, CHAIN by centre | centre validation + description |
| SGMEXML1 | LF (not staged) | IF E K DISK, CHAIN by exam code | exam number + name |
| SXMENR | PF (not staged) | IF E K DISK, CHAIN by examiner number (x3) | examiner number + type |
| STCMST | PF (staged copy) | IF E K DISK, CHAIN (examiner type '1') | teacher name parts |
| SXMTCH | PF (not staged) | IF E K DISK, CHAIN (examiner type not '1') | licensee-teacher name parts |
| SXMIVG | PF (not staged) | IF E K DISK, SETLL + READE by examiner (CHKNER) | invigilation windows + grade |
| SGMGRD | PF (not staged) | IF E K DISK, CHAIN by grade (CHKNER) | grade-to-exam mapping |
| SXMSDHL2 | LF (not staged) | IF E K DISK, SETLL + READE (key: exam, centre, date, studio) | duplicate-schedule guard |
| SXMSDHL3 | LF (not staged) | IF E K DISK, SETLL + READE (key: schedule date) | examiner cross-school clash guard |
| RSXMSDH | PF/LF (not staged) | KRENAME SDHL3, **no write opcode** | declared write target -- dead in SXM628 |
| GMBSE / XMEAPL2 / XMSTD / RKEXM / GMSTD / CHUAL | -- | commented out of the F-specs | dead file declarations |

### 12.2 Key relationships

See section 9A (embedded ERD). In short: the **centre**, **exam**, **schedule
date** and **examiners** form the hub of the screen. The centre drives the
studio (forced copy) and is validated against the centre master; the exam code
resolves to an exam number used by every later check; the date and exam number,
together with the centre, drive the duplicate-schedule scan; and each examiner
fans out to the examiner register (type), then to the teacher master or
licensee-teacher file (name), and to the invigilation and grade files
(authorization). The schedule status 'V' is the one attribute the two guard
scans read. Authorization sits entirely outside these entities (SGM580 + its
files). No file is written by this module.

### 12.3 Field layouts

The attribute-level layout of every referenced file is "Unable to determine from
source code." -- no DDS is staged for any of them, and the one write target
(RSXMSDH) is never written here. The embedded ERD (section 9A) lists the
attributes the program actually touches, by reference.

## 13. Data Flow

1. Signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL) -> internal
   user number + 'OK' (CLP lines 21-24).
2. CLP -> SXM628: the internal user number and the controller's &ES# value
   (0; never used by the panel) (CLP line 30).
3. Start-up: MENUCTL record 1 -> captions (via the display file's REFFLD);
   DATE10 -> SCDATE (system date with century) + the time; DAT507 DMY->YMD ->
   CURYMD (whose only consumer is commented out, section 23.9).
4. INITV: every panel field blanked or zeroed before the first display.
5. Every pass: SCRN1 input -> key dispatch (F1 / F2 / F4 / F5 / F6 / F8 /
   Enter / F7). F3 is a legend with no handler.
6. F2: user number + current store number out to SGM526 (both by reference);
   chosen store number back in -> centre; SFCMST -> centre description.
7. F4: exam search panel (SXM505, not staged) -> code; SGMEXML1 -> exam
   number + name.
8. F5/F6/F8: examiner search panel (SXM546, not staged) -> number; SXMENR ->
   type; STCMST (type '1') or SXMTCH (any other type) + SST508 -> name.
9. Enter: the keyed date is checked by SGM525 and SST510 and converted by
   DAT507 (DMY->YMD); the validation chain then reads SFCMST, SGMEXML1 and
   SXMSDHL2, per named examiner SXMENR + SXMIVG + SGMGRD, and finally
   SXMSDHL3 (section 10).
10. F7: the seventeen values out to SXM629CL -- user number, centre, studio,
    exam number, schedule date, session start/end, the six break times, the
    three examiner numbers, and a two-character return key (by reference);
    the return key back in: 'KA' keeps the data on screen (review), anything
    else blanks the panel for the next schedule.
11. No other data leaves or enters the job; **this module writes no file**
    and nothing is spooled.

## 14. User Interface Analysis

A 24x80 green-screen single-record panel (SCRN1, KEEP), eight
always-available function keys, and the (inert) ROLLUP/ROLLDOWN legends:

- Row 1: literal 'SXM628' (white) + CTLCTR caption (REFFLD MENUCTL, RI,
  white) at col 18 + 'Date:' at col 65 + SCDATE 8Y 0 EDTWRD('  /  /    ')
  yellow HI at col 71.
- Row 2: title 'Create Licencee New Examination Schedule' (white, wraps at
  40 characters) + 'Time:' at col 65 + DDS TIME yellow at col 71.
- Row 3: 'Examination Centre...:' label (white); STRNO 3Y 0 B EDTCDE(Z)
  turquoise at 3,31 (indicator 21); CTRNAM 40A blue at 3,35.
- Row 4: 'Examination Date.....:'; SCHDTE 8Y 0 B EDTWRD('  /  /    ')
  turquoise at 4,31 (indicator 22).
- Row 5: 'Examination Studio...:'; STDNO 3 0 **O** (output only) EDTCDE(Z)
  turquoise at 5,31 (indicator 23) -- not a keyed field, it is force-copied
  from the centre; STDDSC 40A blue at 5,35.
- Row 6: 'Examination Code.....:'; EXAM 8A B turquoise at 6,31 (indicator
  24); EXMDSC 40A pink at 6,40.
- Row 8: 'Schedule Start Time..:' / 'Schedule End Time..:'; SSTIME 4Y 0 B
  EDTWRD('  :  ') turquoise at 8,31 (indicator 25); SETIME at 8,64
  (indicator 26).
- Row 10: 'Tea Break Start Time1:' / 'Tea Break End Time1:'; TB1STM at 10,31
  (indicator 27); TB1ETM at 10,64 (indicator 28).
- Row 12: 'Lunch Start Time.....:' / 'Lunch End Time.....:'; LBSTM at 12,31
  (indicator 29); LBETM at 12,64 (indicator 30).
- Row 14: 'Tea Break Start Time2:' / 'Tea Break End Time2:'; TB2STM at 14,31
  (indicator 31); TB2ETM at 14,64 (indicator 32).
- Rows 16-18: 'Examiner#/Type/Name..:'; ENn 8Y 0 B EDTCDE(Z) turquoise at
  col 31 (indicators 34/35/36) -- the keyed examiner number; EXMNn 5Y 0 O
  EDTCDE(Z) pink at col 40 (display copy); EXMNTn 1A O green at col 46
  (type); EXNERn 32A O blue at col 48 (name).
- Row 19: 'Schedule Batch Status:'; SCHSTS 1A B turquoise at 19,31
  (indicator 33, never populated); STSDSC 15A blue at 19,33.
- Row 20: **ERROR** 60A **red** at 20,11 -- the in-program message line
  (MSGLOC(24) reserves row 24 for system messages).
- Row 21: CTLSCR caption (REFFLD MENUCTL, underline).
- Row 22: 'Cmd 01 = Return' (22,2), 'Cmd 02 = Srch Exam Store' (22,30),
  'Cmd 03 = Srch Studio' (22,59) -- all white.
- Row 23: 'Cmd 04 = Srch Exam' (23,2), 'Cmd 05 = Srch Exmner1' (23,30),
  'Cmd 06 = Srch Exmner2' (23,59) -- all white.
- Row 24: 'Cmd 07 = Grouping/Accept' (24,2) -- **red**, the only legend
  rendered in an alarm colour -- + 'Cmd 08 = Srch Exmner3' (24,59) white.
- Keys: CF01-CF08 all unconditional; KEEP; PRINT (operator screen copies
  only); ROLLUP(88) / ROLLDOWN(89) declared, but no RPG handler exists and
  the screen has no subfile, so both are inert.

## 15. Reports

None. This module produces no printed or spooled output; `PRINT` on the DSPF
merely permits operator screen copies. There is no report to hand over to a
batch job, and no batch job exists (section 16).

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 (from CLP) | CALL | in: 'SCH', AS/400 user id, MINLVL 1, PRGNM 'SXM628'; out: internal user number, user level, CANCOD 'OK'/'NO', store number, special level |
| SGM526 | CALL | F2: in: user number + current store number (both by reference); out: chosen store number into the same 3-digit parameter |
| SXM505 | CALL | F4: exam search panel; returns the chosen exam code; **source not staged** -- exact parameter list untraceable |
| SXM546 | CALL | F5/F6/F8: examiner search panel; returns the chosen examiner number; **source not staged** |
| SXM629CL | CALL | F7: 17 parameters -- user number, centre, studio, exam number, schedule date, session start/end, six break times, three examiner numbers, 2-character return key (by reference); out: return key ('KA' = review, keep data; anything else = blank the panel); **source not staged** |
| DATE10 | CALL | out: SCDATE (system date with century), time |
| DAT507 | CALL | start-up: SCDATE DMY->YMD into CURYMD (only consumer commented out); once per Enter pass: keyed date DMY->YMD into the internal date used by the file lookups |
| SGM525 | CALL | Enter: calendar validity of the keyed date |
| SST510 | CALL | Enter: system check of the keyed date; on failure SST510's own message is shown |
| SST508 | CALL | F5/F6/F8: name build (first/middle/last parts -> 40-char result) for each examiner found |
| SFCMST / SGMEXML1 / SXMENR / STCMST / SXMTCH / SXMIVG / SGMGRD / SXMSDHL2 / SXMSDHL3 / MENUCTL | file CHAIN / SETLL+READE | read-only lookups |

No SBMJOB, no job queue, no message queue, no data area, no OVRDBF, no
member services, no FTP/OLE/mail. **The module is entirely in-job
interactive**, and the module's own job writes no file at all (RSXMSDH is
declared with a key rename and never written).

## 17. Error Handling

- Twenty-nine in-program messages in the `ERR` E-list (E-spec line 27,
  `ERR 1 30 60`; texts at lines 1205-1233, indicator numbers in columns
  71-72). **Nine are dead**: 05 and 06 (studio blank / not found -- the
  studio checks are commented out, section 23.3), 12 (tea-break start
  blank -- tea breaks are optional and no such test exists), 15 (invalid
  lunch start -- the lunch-start tests raise 18/22 instead), 16 (lunch end
  blank -- the lunch start-only case is never tested, section 23.4), 24 and
  27 (school authorization -- no such check exists in this panel; both
  texts are identical duplicates of each other), 25 (passed date --
  deliberately commented out, section 23.3), 29 (fundamental exam -- no
  fundamental gate exists on this create screen; the S689 void screen
  carries the analogue).
- A failure never stops the program: `MOVEL ERR,n ERROR`, SETON the
  highlight indicator(s), `GOTO START` (redisplay, keyed data kept). The
  message line and indicators 21-41 are cleared at the top of every pass
  (lines 109-112).
- The examiner-authorization failure is raised inside the CHKNER subroutine
  (lines 1139-1158) with per-slot highlighting (34/35/36).
- Where a lookup miss has no message of its own, the panel area simply stays
  blank or keeps its keyed value and the flow continues to the next check,
  which reports the business consequence (centre 02, exam 08, examiner
  existence 21, authorization 20). The MENUCTL chain's hit/miss is never
  tested: the captions arrive via the display file's REFFLD, not via this
  chain.
- The OPM idiom `Nnn DO ... GOTO START ... ENDDO` is used for every I/O-fail
  branch (standard OPM polarity: the file indicator is set when the I/O
  **fails**, so `N94 DO` = record found).
- No MONITOR, no *PSSR, no escape handling in CLP or RPG. Since the panel
  itself writes nothing, an escape inside a lookup ends the job with the
  keyed schedule lost (the screen is not preserved across the error); the
  only write in the module happens inside SXM629CL, whose error handling is
  "Unable to determine from source code."
- SGM580 (which runs before this program) shows its own screen with one of
  four texts: "School User not exist !", "Access Level is lower than Min
  Access Level !", "User Access Level not being set !", "Program Access
  Level is needed !".

## 18. Security

- **Entry gate (the only effective gate)**: SGM580 with user group **'SCH'**,
  minimum level **1**, program name **'SXM628'** -- called from the CLP after
  `RTVUSRPRF` (line 21). The **PRGNM has no cross-naming quirk**: 'SXM628' is
  exactly the program the CLP calls (contrast the family exceptions
  SGM664CL -> 'SWS556', and the IU family's GETUSR with USRGRP='EDU',
  MINLVL='C').
- **In-job, no batch**: the controller contains no SBMJOB/MSGJOBQ/GETQJ; the
  panel and the F7 call run in the menu job. (The batch-print CLPs of the
  family that use MBRGET/ADDMBR/ZAPMBR do not apply to this module.)
- **PRGNM-level check**: inside SGM580, a SCHPAL row for 'SXM628' (if
  present) is compared against the user's level; without a row the user level
  is compared against the minimum (1). The staged SGM580 source confirms this
  sequence.
- **Store scoping via F2 only**: the centre is free entry, but the F2 search
  (SGM526) lists only the operator's authorised exam stores; nothing further
  in the panel restricts a keyed centre to that list, so whether a keyed
  centre outside the operator's authorisation is blocked happens -- if at
  all -- inside SXM629CL ("Unable to determine from source code.").
- **No step confirmation on F7**: F7 hands the schedule straight to SXM629CL
  (no prompt, no summary); the only feedback is the review/blank behaviour of
  the returned key.
- **Direct-call path**: calling SXM628 directly bypasses SGM580; INNUMB would
  be whatever the caller passes (0 in practice), and that value is passed on
  to SGM526 and SXM629CL. Object authority on the objects is the only
  protection on that path.
- **Dead authorization text**: messages 24/27 ("You are not authorised to
  access this school.") have no live reference in the panel -- the family's
  school-authority re-check pattern (the CHUAL/SCHUAL files) is present here
  only as a commented-out F-spec (line 24).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S688] --> CLP[SXM628CL]
  CLP --> S580[SGM580 school user authorization]
  S580 --> MP[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SXM628]
  PGM --> D10[DATE10 system date and time]
  PGM --> D507[DAT507 date format conversion]
  PGM --> S525[SGM525 calendar date check]
  PGM --> S510[SST510 system date check]
  PGM --> S508[SST508 name concatenation]
  PGM --> F526[SGM526 authorised store search, F2]
  PGM --> F505[SXM505 exam search, F4, NOT STAGED]
  PGM --> F546[SXM546 examiner search, F5/F6/F8, NOT STAGED]
  PGM --> W629[SXM629CL schedule creation, F7, NOT STAGED]
  PGM --> RF[(MENUCTL SFCMST SGMEXML1 SXMENR STCMST SXMTCH SXMIVG SGMGRD SXMSDHL2 SXMSDHL3)]
```

Figure 3 -- call hierarchy (render separately). SGM580's internals are
outside this module's scope; SXM629CL, SXM505 and SXM546 are not staged, so
anything below them is "Unable to determine from source code."

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S688c [S688 components]
    CLP[SXM628CL]
    PGM[SXM628]
    DSP[SXM628FM]
  end
  CLP --> AUTH[SGM580]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> DSP
  PGM --> MCT[(MENUCTL)]
  PGM --> CF[(SFCMST)]
  PGM --> EXF[(SGMEXML1)]
  PGM --> ENF[(SXMENR)]
  PGM --> TRF[(SXMTCH)]
  PGM --> STF[(STCMST)]
  PGM --> INV[(SXMIVG)]
  PGM --> GRD[(SGMGRD)]
  PGM --> D2[(SXMSDHL2)]
  PGM --> D3[(SXMSDHL3)]
  PGM --> U1[DATE10 DAT507 SGM525 SST510 SST508]
  PGM --> F526[SGM526 staged stub]
  PGM --> F505[SXM505 NOT STAGED]
  PGM --> F546[SXM546 NOT STAGED]
  PGM --> W629[SXM629CL NOT STAGED]
```

Figure 2 -- component dependency (render separately). Solid edges are proven
by F-specs and operations in SXM628, and every file edge is **read** access:
RSXMSDH is declared (KRENAME SDHL3, line 22) but no write opcode exists, so
it carries no edge.

## 21. Logical Architecture

Two-tier OPM, but the reverse of the S689 pattern: the **write layer is
pushed out entirely**. The single RPG is simultaneously the query layer
(captions, the search-key lookups, name resolution), the guard layer (the
validation chain of section 10) and the dispatch layer (the F7 hand-off) --
yet it contains no write, update, delete or clear opcode. Consequences:

- The interactive job is the transaction boundary, and this module performs
  no transaction at all: the only persistence happens inside SXM629CL, whose
  commit behaviour is "Unable to determine from source code."
- Coupling to the helper programs (SGM526, SXM505, SXM546, SXM629CL) is by
  positional parameter convention with at most a two-character key returned;
  three of the four are not staged and are black boxes.
- The authorization tier is a shared library program (SGM580) reached from a
  32-line CLP; the module's own security surface is therefore one CALL and a
  single 'OK' test.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Key handling and indicator hygiene

The panel keys map to indicators exactly as the screen legend claims:
KA = F1 (GOTO END, line 114), KB = F2 (SGM526), KD = F4 (SXM505),
KE/KF/KH = F5/F6/F8 (SXM546), KG = F7 (SXM629CL, gated by `NKG GOTO START`
at line 1041). There is **no KC handler**: the 'Cmd 03 = Srch Studio' legend
(22,59) has no code -- the former F3 block (lines 135-160) is entirely
commented out, yet the legend is still printed every pass. ROLLUP(88) /
ROLLDOWN(89) are declared on the screen but have no handler and the screen
has no subfile: inert. Field-highlight indicators 21-41 are batch-cleared at
the top of every pass with three `MOVEA '0000000' *IN,n` (lines 109-111) and
the message line is blanked at line 112. Every search-key handler ends in
GOTO START **before** any validation: pressing F2/F4/F5/F6/F8 returns to a
blank-message screen; the full chain runs only on plain Enter, and the F7
test is the last one (line 1041).

### 23.2 No write path in the panel

SXM628 declares RSXMSDH (line 22, `KRENAME SDHL3`) as its one
write-capable file, but the program contains no WRITE, UPDAT, DELET or CLEAR
opcode anywhere; the file is never used. The schedule creation itself is
SXM629CL's job (F7, lines 1045-1062, seventeen parameters). What SXM629CL
writes, with what status, and how it handles failures is "Unable to
determine from source code." (not staged). The F7 return contract (lines
1064-1069): CMDKEY = 'KA' (the F1 key code) -> redisplay with the data kept
(review); anything else -> EXSR INITV blanks the panel for the next
schedule.

### 23.3 Deliberately removed checks: passed date (25) and studio (05/06)

Line 383 carries the change comment `* Allow user input passed date   TAYLH
4/12/03`; the check itself (lines 386-390: `SCHYMD IFLT CURYMD` -> ERR,25 +
highlight 22) is commented out with column-7 asterisks. **Back-dated
schedules are therefore accepted**, and CURYMD (the converted system date,
line 56) has no remaining consumer. In the same area (from line 392) the
studio blank/exists pair (ERR,5/ERR,6, with the old XMSTD chain) is
commented out: the studio is now force-copied from the centre, so it can
never be blank or absent.

### 23.4 The lunch start-only case is never caught (message 16 dead)

The tea-break pairs are tested for the start-without-end case (message 13),
but the lunch pair has **no** corresponding test: a keyed lunch start with a
zero lunch end passes validation and goes to SXM629CL. Message 16 ("Lunch
Break End Time must not be blank !") has no live reference anywhere in the
program.

### 23.5 The two guard scans over-scan (false-positive risk, 26/28)

The duplicate-schedule check (SXMSDHL2) and the examiner cross-school clash
check (SXMSDHL3) are SETLL + READE-to-EOF scans. The scan keys are built
from the panel's own values (exam, centre, date, studio for the duplicate
check; the date for the clash check), but inside the loop body only the
schedule status is re-tested (verified rows skipped): the key is not. Any
non-verified record at or after the seek point is a candidate for rejection,
so a row that merely sits later in key order -- without matching the
schedule or examiner being created -- can raise message 26 or 28. The exact
key columns of the two logical files are "Unable to determine from source
code." (no DDS staged).

### 23.6 Message/indicator mismatches

- Line 723: the tea-break-2 start-before-session-start test raises ERR,18
  ("Invalid Time entered !") where the message table gives 22 ("The timing
  keyed in is out of range, please check !") for out-of-position timings.
- Lines 761-762: the tea-break-2 end out-of-range branch highlights
  indicators 27/31 (the two tea-break **start** fields) instead of 26/32
  (the **end** fields).
- Messages 24 and 27 carry identical texts and are both dead (section 17) --
  a copy/paste residue of the family's authorization pair.

### 23.7 Dead code inventory

- **ERR 05, 06, 12, 15, 16, 24, 25, 27, 29** -- nine of the twenty-nine
  in-program messages (section 17).
- **F-specs** (lines 11, 12, 15, 18, 23, 24): GMBSE, XMEAPL2, XMSTD, GMSTD,
  RKEXM, CHUAL -- six file declarations disabled in the F-specs (XMEAPL2 and
  RKEXM belong to the commented-out VALIDATE ENTRIES block below; CHUAL is
  the former authority file).
- **F3 block** (lines 135-160): the whole studio search (SXM533 + the studio
  file lookups) commented out; the legend remains.
- **VALIDATE ENTRIES block** (lines 1078-1106): a commented-out subroutine
  that would have scanned active exam applications (XMEAPL2 + SGMGRD) and
  written them to a work file (RKEXM).
- **ADDFLG** (line 40, `MOVEL *BLANKS ADDFLG 1`): set at start-up, never
  read.
- **QPROG / QPARMS / QJOBN / QUSER I-specs** (lines 31-34): declared, never
  used.
- **CURYMD** (line 56): the DAT507 result whose only consumer (line 386) is
  commented out.
- **CLP variables** &FLAG, &INCNTR, &NAME, &CMD and &ES#: declared (the
  last one passed to the panel); the panel's second parameter (ES#, PARM
  line 38) is never referenced.
- **MENUCTL chain** (line 42, indicator 99): hit/miss never tested; the
  captions arrive via the display file's REFFLD.
- **CHKNER name blanking** (lines 1141, 1147, 1153): `MOVEL *BLANKS EXNER1`
  commented out in all three slots.

### 23.8 Column-7 / change-marker audit

`SXM628.RPG` (1233 lines): **331** lines are comments by the column-7 rule
(column 7 = `*`), **0** lines have column 7 = `-`; every other line is
active code (change marks with a blank column 7 are active code, not
comments). Fifty-three U+FFFD replacement characters (EBCDIC-derived)
survive, one each on lines 1, 4-6, 26, 28, 44, 104, 116, 118, 132, 134, 162,
164, 183, 185, 229, 231, 276, 278, 323, 325, 346, 490, 497, 499, 505, 513,
520, 522, 543, 551, 553, 578, 586, 588, 616, 624, 631, 633, 654, 662, 664,
692, 700, 702, 737, 745, 747, 1037, 1039, 1108, 1110 -- all in
sequence/H-spec/comment areas, none in active code; Appendix B renders each
as a single space. The staged member carries CRLF line endings (1233 CR
bytes); Appendix B normalises to LF. `SXM628FM.DSPF` (169 lines) carries
four WDS/PW1/UT1 timestamp lines (`%%TS` / `%%EC`) and is otherwise clean
ASCII; `SXM628CL.CLP` (32 lines) is clean ASCII.

### 23.9 Commented-out code and superseded logic (Modification History input)

- Lines 135-160: the F3 studio search (KC DO ... ENDDO, including the SXM533
  call and the studio file lookups), disabled; the screen legend
  'Cmd 03 = Srch Studio' remains.
- Lines 383-390: "Allow user input passed date TAYLH 4/12/03" + the ERR,25
  passed-date check, disabled (back-dating now allowed by design).
- Lines 392 ff.: the ERR,5/ERR,6 studio blank/exists checks (with the old
  XMSTD chain), disabled (studio force-copied from the centre).
- Lines 1078-1106: the VALIDATE ENTRIES subroutine (XMEAPL2/SGMGRD
  application scan writing to a work file), disabled.
- Lines 1141/1147/1153: the EXNER1 name blanking inside CHKNER, disabled.
- The only dated change comment found in the member is line 383 (TAYLH
  4/12/03).

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SXM628CL | CLP | Available (staged, this module folder) | controller for menu S688 |
| SXM628 | RPG | Available (staged, this module folder) | the panel program |
| SXM628FM | DSPF | Available (staged, this module folder) | screen (SCRN1) |
| SGM580 | RPG | Available (_SUBPROGRAMS; CTLSRC) | school-user authorization (called by the CLP) |
| SGM526 | RPG | Available (_SUBPROGRAMS; 3-line stub) | F2 authorised exam store search |
| SGM525 | RPG | Available (_SUBPROGRAMS) | calendar validity of the keyed date |
| DATE10 | RPG | Available (_SUBPROGRAMS; CTLSRC) | system date (with century) + time |
| DAT507 | RPG | Available (_SUBPROGRAMS; CTLSRC) | date format conversion (DMY<->YMD) |
| SST508 | RPG | Available (_SUBPROGRAMS; 3-line stub) | name concatenation (examiner name build) |
| SST510 | RPG | Available (_SUBPROGRAMS; 3-line stub) | system check of the keyed date |
| SXM629CL | CLP | **Not found** (not in any staged folder) | F7 schedule creation -- the module's only write path |
| SXM505 | RPG | **Not found** | F4 exam code search |
| SXM546 | RPG | **Not found** | F5/F6/F8 examiner search |
| SXM533 | RPG | **Not found** (and dead in the code) | former F3 studio search (commented out) |
| MENUCTL | PF | Available (_SUBPROGRAMS; CTLSRC) | panel captions (CHAIN rec 1; REFFLD on the screen) |
| SFCMST | PF | **Not found** | examination centre + description |
| SGMEXML1 | LF | **Not found** | exam code -> exam number + name |
| SXMENR | PF | **Not found** | examiner number + type |
| STCMST | PF | Available (staged copy in the SST930 folder) | teacher name (examiner type '1') |
| SXMTCH | PF | **Not found** | licensee-teacher name (examiner type not '1') |
| SXMIVG | PF | **Not found** | examiner invigilation windows + grade (CHKNER) |
| SGMGRD | PF | **Not found** | grade-to-exam mapping (CHKNER) |
| SXMSDHL2 | LF | **Not found** | duplicate-schedule guard (read-only) |
| SXMSDHL3 | LF | **Not found** | examiner cross-school clash guard (read-only) |
| RSXMSDH | PF/LF | **Not found** (declared with KRENAME SDHL3, never written) | intended write target -- dead in SXM628 |
| GMBSE / XMEAPL2 / XMSTD / RKEXM / GMSTD / CHUAL | -- | **Not found** (referenced only in commented-out F-specs) | dead file declarations |
| MENUPRF / SCHUSR / SCHPAL / SCHUAL | PF | Available (_SUBPROGRAMS) | SGM580 internals |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders `01_SOURCE_FILE` and
`01_SOURCE_FILE\_SUBPROGRAMS`. Per the project rule, utilities confirmed in
`BIBASSRC/CTLSRC` or `BIBASSRC/MMSRC` count as available (DATE10, DAT507 and
MENUCTL are CTLSRC-confirmed). The not-found entries are the F7 writer
(SXM629CL), the two live search panels (SXM505, SXM546), the former studio
search (SXM533) and the business files whose source is not staged.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. They are verbatim
except for two normalisations: (1) the 53 non-ASCII (EBCDIC-derived, U+FFFD
replacement) characters that survive in the RPG sequence/comment areas (one
on each of lines 1, 4-6, 26, 28, 44, 104, 116, 118, 132, 134, 162, 164, 183,
185, 229, 231, 276, 278, 323, 325, 346, 490, 497, 499, 505, 513, 520, 522,
543, 551, 553, 578, 586, 588, 616, 624, 631, 633, 654, 662, 664, 692, 700,
702, 737, 745, 747, 1037, 1039, 1108, 1110) have each been replaced by a
single space, so fixed-format column alignment is preserved one-for-one and
this document stays ASCII-only; (2) CRLF line endings are normalised to LF
and trailing blanks are trimmed. No line was added, removed or re-ordered --
line numbers in this document refer to the original staged members and match
the listings below.

### B.1 SXM628CL.CLP (controller, 32 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&ES#) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SXM628')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SXM628) PARM(&INNBR &ES#)

 END:        ENDPGM
```

### B.2 SXM628.RPG (panel program, 1233 lines)

```
     H****************************************************************
     H* Program Name : SXM628
     H* Written By   : TEECH
     H* Written On   : 21 Feb 2011                                   *
     H* NOTE         : To Create Licencee New Examination Schedule   *
     H*--------------------------------------------------------------*
     FSXM628FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSTCMST  IF  E           K        DISK
     FSXMTCH  IF  E           K        DISK
     F*GMBSE  IF  E           K        DISK
     F*XMEAPL2IF  E           K        DISK
     FSGMEXML1IF  E           K        DISK
     FSGMGRD  IF  E           K        DISK
     F*XMSTD  IF  E           K        DISK
     FSXMENR  IF  E           K        DISK
     FSFCMST  IF  E           K        DISK
     F*GMSTD  IF  E           K        DISK
     FSXMIVG  IF  E           K        DISK
     FSXMSDHL2IF  E           K        DISK
     FSXMSDHL3IF  E           K        DISK
     F            RSXMSDH                           KRENAMESDHL3
     F*RKEXM  O   E           K        DISK
     F*CHUAL  IF  E           K        DISK
     F*
     F*******************************************************
     E                    ERR     1  30 60               ERROR MESSAGE
     E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           ES#     80
     C*
     C                     MOVEL*BLANKS   ADDFLG  1
     C*
     C           1         CHAINMENUCTL              99
     C*
     C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C*
     C                     Z-ADDOTDATE    CURYMD  80
     C*
     C           RTRSTD    KLIST
     C                     KFLD           STRNO
     C                     KFLD           STDNO
     C*
     C*          RTRBSE    KLIST
     C*                    KFLD           SXITYP
     C*                    KFLD           SBASE   30
     C*                    KFLD           CAT     30
     C*                    KFLD           SCAT    30
     C*
     C           RTRCAN    KLIST
     C                     KFLD           STRNO
     C                     KFLD           YYMM    60
     C*
     C*                    Z-ADD0         SBASE
     C*                    Z-ADD0         CAT
     C*                    Z-ADD0         SCAT
     C*
     C           TBLF03    PLIST
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C*
     C           TBLF04    PLIST
     C                     PARM           TBLNAM
     C                     PARM           TBLVAL
     C                     PARM           TBLDSC 35
     C                     PARM           TBLYN   1
     C*
     C           TYPCDE    KLIST
     C                     KFLD           FLD1    6
     C                     KFLD           FLD2    6
     C*
     C           RTRSHE    KLIST
     C                     KFLD           EXMNUM
     C                     KFLD           STRNO
     C                     KFLD           SCHYMD
     C                     KFLD           STDNO
     C*
     C           RTRENR    KLIST
     C                     KFLD           SCHYMD
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INNUMB
     C                     KFLD           STRNO
     C*
     C*Initialise variables
     C*
     C                     EXSR INITV
     C*
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEA'0000000' *IN,28
     C                     MOVEA'0000000' *IN,35
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                GOTO END                        CMD 01
     C*
     C*=====================================================
     C*CMD 02 = Search For Authorised Exam School/Store
     C*=====================================================
     C   KB                DO
     C*                    Z-ADD*ZEROS    STRNO
     C                     CALL 'SGM526'
     C                     PARM INNUMB    OUTNMA  50       User#
     C                     PARM STRNO     ZTRNUM  30       Sch#
     C           ZTRNUM    IFNE *ZEROS
     C                     Z-ADDZTRNUM    STRNO
     C                     ENDIF
     C                     MOVEL*BLANK    CTRNAM
     C           STRNO     CHAINSFCMST               94
     C  N94                MOVELSFFRDS    CTRNAM
     C                     GOTO START
     C                     ENDDO
     C*=====================================================
     C*CMD 03 = Search Exam Studio
     C*=====================================================
     C*  KC                DO
     C*
     C*                    CALL 'SXM533'
     C*                    PARM           STRNO
     C*                    PARM           STDNO
     C*                    PARM           ITYPE
     C*                    PARM           MODEL  15
     C*
     C*                    SETOF                     9198
     C*          RTRSTD    CHAINSXMSTD               91
     C* N91                DO
     C*                    MOVELSXIDSC    STDDSC
     C*          STRNO     CHAINSFCMST               98
     C* N98                MOVELSFFRDS    CTRNAM
     C*                    GOTO START
     C*                    ENDDO
     C*  91                DO
     C*                    MOVEL*BLANKS   STDDSC
     C*                    MOVELERR,24    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C*
     C*                    GOTO START
     C*
     C*                    ENDDO
     C*
     C*=====================================================
     C*CMD 04 = Search Exam CODE
     C*=====================================================
     C   KD                DO
     C*
     C                     CALL 'SXM505'
     C                     PARM           EXAM
     C*
     C           EXAM      IFEQ *BLANK
     C                     MOVEL*BLANK    EXMDSC
     C                     GOTO START
     C                     ENDIF
     C                     SETOF                     95
     C           EXAM      CHAINSGMEXML1             95
     C  N95                DO
     C                     Z-ADDSXMNUM    EXMNUM
     C                     MOVELSXMNAM    EXMDSC
     C                     ENDDO
     C*
     C                     GOTO START
     C                     ENDDO
     C*=====================================================
     C*CMD 05 = Search EXAMINER 1
     C*=====================================================
     C   KE                DO
     C                     Z-ADD0         E1      80
     C                     Z-ADD0         GRD#    60
     C                     Z-ADD0         ESTD    80
     C                     CALL 'SXM546'
     C                     PARM           E1               Examiner#
     C                     PARM           GRD#             GRADE
     C                     PARM           ESTD             EXAMNER SDATE
     C                     Z-ADDE1        EN1
     C                     SETOF                     99
     C           E1        CHAINSXMENR              N99
     C  N99                DO
     C                     Z-ADDSXRTNU    EXMN1
     C                     MOVELSXETTY    EXMNT1
     C*
     C           EXMNT1    IFEQ '1'
     C                     SETOF                     89
     C           EXMN1     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME  40
     C                     MOVELTNAME     EXNER1
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER1
     C                     ELSE
     C                     SETOF                     93
     C           EXMN1     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER1
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER1
     C                     ENDIF
     C                     ENDDO
     C                     GOTO START
     C                     ENDDO
     C*=====================================================
     C*CMD 06 = Search EXAMINER 2
     C*=====================================================
     C   KF                DO
     C                     Z-ADD0         E2      80
     C                     Z-ADD0         GRD#    60
     C                     Z-ADD0         ESTD    80
     C                     CALL 'SXM546'
     C                     PARM           E2               Examiner#
     C                     PARM           GRD#             GRADE
     C                     PARM           ESTD             EXAMNER SDATE
     C                     Z-ADDE2        EN2
     C*
     C                     SETOF                     99
     C           E2        CHAINSXMENR              N99
     C  N99                DO
     C                     Z-ADDSXRTNU    EXMN2
     C                     MOVELSXETTY    EXMNT2
     C*
     C           EXMNT2    IFEQ '1'
     C                     SETOF                     89
     C           EXMN2     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME  40
     C                     MOVELTNAME     EXNER2
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER2
     C                     ELSE
     C                     SETOF                     93
     C           EXMN2     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER2
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER2
     C                     ENDIF
     C                     ENDDO
     C                     GOTO START
     C                     ENDDO
     C*=====================================================
     C*CMD 08 = Search EXAMINER 3
     C*=====================================================
     C   KH                DO
     C                     Z-ADD0         E3      80
     C                     Z-ADD0         GRD#    60
     C                     Z-ADD0         ESTD    80
     C                     CALL 'SXM546'
     C                     PARM           E3               Examiner#
     C                     PARM           GRD#             GRADE
     C                     PARM           ESTD             EXAMNER SDATE
     C                     Z-ADDE3        EN3
     C*
     C                     SETOF                     99
     C           EN3       CHAINSXMENR              N99
     C  N99                DO
     C                     Z-ADDSXRTNU    EXMN3
     C                     MOVELSXETTY    EXMNT3
     C*
     C           EXMNT3    IFEQ '1'
     C                     SETOF                     89
     C           EXMN3     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME  40
     C                     MOVELTNAME     EXNER3
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER3
     C                     ELSE
     C                     SETOF                     93
     C           EXMN3     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER3
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER3
     C                     ENDIF
     C                     ENDDO
     C                     GOTO START
     C                     ENDDO
     C*================================================================
     C*Check Input values
     C*================================================================
     C           STRNO     IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C           STRNO     CHAINSFCMST               98
     C  N98                MOVELSFFRDS    CTRNAM
     C   98                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C*Studio to be same as Licencee centre
     C*
     C                     Z-ADDSTRNO     STDNO
     C                     MOVELCTRNAM    STDDSC
     C*
     C*To validate date input
     C*
     C           SCHDTE    IFEQ 0
     C                     MOVELERR,03    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C                     MOVEL*BLANK    FLG     1
     C                     CALL 'SGM525'
     C                     PARM           SCHDTE
     C                     PARM           FLG
     C           FLG       IFEQ 'Y'
     C                     MOVELERR,04    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
     C                     MOVEL*BLANK    FLG1    1
     C                     CALL 'SST510'
     C                     PARM           SCHDTE
     C                     PARM           FLG1
     C                     PARM           ERRMSG 40
     C           FLG1      IFEQ 'Y'
     C                     MOVELERRMSG    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C*
     C                     CALL 'DAT507'
     C                     PARM SCHDTE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C*
     C                     Z-ADDOTDATE    SCHYMD  80
     C                     MOVELOTDATE    YYMM
     C*
     C* Allow user input passed date   TAYLH 4/12/03
     C*schedule for passed date not allowed *********
     C*
     C*******    SCHYMD    IFLT CURYMD
     C*                    MOVELERR,25    ERROR
     C*                    SETON                     22
     C*                    GOTO START
     C*******              ENDIF
     C*
     C*          STDNO     IFEQ 0
     C*                    MOVELERR,5     ERROR
     C*                    SETON                     23
     C*                    GOTO START
     C*                    ELSE
     C*                    SETOF                     97
     C*          RTRSTD    CHAINSXMSTD               97
     C* N97                DO
     C*                    MOVELSXIDSC    STDDSC
     C*          RTRSTD    CHAINSGMSTD               97
     C* N97                DO
     C*                    MOVELSTDDSC    STDDSC
     C*                    SETOF                     96
     C*          RTRBSE    CHAINSGMBSE               96
     C* N96                MOVELSGBSNM    ITYPE   8
     C*  96                MOVEL*BLANKS   ITYPE
     C*                    ENDDO
     C*  97                DO
     C*                    MOVELERR,6     ERROR
     C*                    SETON                     23
     C*                    GOTO START
     C*                    ENDDO
     C*                    ENDIF
     C*
     C           EXAM      IFEQ *BLANKS
     C                     MOVELERR,7     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ELSE
     C           EXAM      CHAINSGMEXML1             95
     C  N95                DO
     C                     Z-ADDSXMNUM    EXMNUM
     C                     MOVELSXMNAM    EXMDSC
     C*
     C*Check SXMECA, if SXEASF='N' and SXMEAP.SXESTS='S','A', continue
     C*
     C*          EXMNUM    CHAINSXMECA               86
     C* N86                DO
     C*          SXEASF    IFEQ 'N'
     C*                    MOVELERR,29    ERROR
     C*                    SETON                     24
     C*                    GOTO START
     C*                    ENDIF
     C*                    ENDDO
     C*
     C                     ENDDO
     C   95                DO
     C                     MOVELERR,8     ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C*Check For duplicate schedule- Exam#,STR#,ScheduleYMD,Studio#
     C*
     C           RTRSHE    SETLLSXMSDHL2
     C           EXAMS     TAG
     C           RTRSHE    READESXMSDHL2                 86
     C*          RTRSHE    CHAINSXMSDHL2             86
     C  N86                DO
     C           SXSSTS    IFEQ 'V'
     C                     GOTO EXAMS
     C                     ENDIF
     C*
     C           SSTIME    IFGE SXSSTI
     C           SSTIME    ANDLTSXSETI
     C                     MOVELERR,26    ERROR
     C                     SETON                     212223
     C                     SETON                     2425
     C                     GOTO START
     C                     ENDIF
     C*
     C           SETIME    IFGT SXSSTI
     C           SETIME    ANDLESXSETI
     C                     MOVELERR,26    ERROR
     C                     SETON                     212223
     C                     SETON                     2425
     C                     GOTO START
     C                     ENDIF
     C*
     C           SSTIME    IFLE SXSSTI
     C           SETIME    ANDGESXSETI
     C                     MOVELERR,26    ERROR
     C                     SETON                     212223
     C                     SETON                     2425
     C                     GOTO START
     C                     ENDIF
     C*
     C                     GOTO EXAMS
     C                     ENDDO
     C*
     C           SSTIME    IFEQ 0
     C                     MOVELERR,9     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           SSTIME    IFLT 0
     C           SSTIME    ORGT 2359
     C                     SETON                     25
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDSSTIME    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     25
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           SETIME    IFEQ 0
     C                     MOVELERR,10    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           SETIME    IFLT 0
     C           SETIME    ORGT 2359
     C                     SETON                     26
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDSETIME    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     26
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           SSTIME    IFGE SETIME
     C                     MOVELERR,11    ERROR
     C                     SETON                     2526
     C                     GOTO START
     C                     ENDIF
     C*
     C           TB1STM    IFEQ 0
     C           TB1ETM    ANDNE0
     C                     MOVELERR,18    ERROR
     C                     SETON                     2728
     C                     GOTO START
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           TB1STM    IFNE 0
     C           TB1STM    IFLT 0
     C           TB1STM    ORGT 2359
     C                     SETON                     27
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDTB1STM    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     27
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           TB1STM    IFGT SSTIME
     C           TB1STM    ANDLTSETIME
     C                     ELSE
     C                     SETON                     252627
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           TB1STM    IFNE 0
     C           TB1ETM    IFEQ 0
     C                     MOVELERR,13    ERROR
     C                     SETON                     28
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           TB1ETM    IFNE 0
     C           TB1ETM    IFLT 0
     C           TB1ETM    ORGT 2359
     C                     SETON                     28
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDTB1ETM    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     28
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           TB1ETM    IFLE TB1STM
     C                     MOVELERR,14    ERROR
     C                     SETON                     2728
     C                     GOTO START
     C                     ENDIF
     C*
     C           TB1ETM    IFGE SETIME
     C                     SETON                     2628
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           LBSTM     IFEQ 0
     C           LBETM     ANDNE0
     C                     MOVELERR,18    ERROR
     C                     SETON                     2930
     C                     GOTO START
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           LBSTM     IFNE 0
     C           LBSTM     IFLT 0
     C           LBSTM     ORGT 2359
     C                     SETON                     29
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C           LBSTM     IFNE 0
     C           LBSTM     ANDLTSSTIME
     C                     SETON                     2930
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDLBSTM     XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     29
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           LBSTM     IFLE TB1ETM
     C                     SETON                     2829
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C*
     C           LBSTM     IFGE SETIME
     C                     SETON                     2629
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           LBETM     IFNE 0
     C           LBETM     IFLT 0
     C           LBETM     ORGT 2359
     C                     SETON                     30
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDLBETM     XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     30
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           LBETM     IFLE LBSTM
     C                     MOVELERR,17    ERROR
     C                     SETON                     2930
     C                     GOTO START
     C                     ENDIF
     C*
     C           LBETM     IFGE SETIME
     C                     SETON                     2630
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           TB2STM    IFEQ 0
     C           TB2ETM    ANDNE0
     C                     MOVELERR,18    ERROR
     C                     SETON                     3132
     C                     GOTO START
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           TB2STM    IFNE 0
     C           TB2STM    IFLT 0
     C           TB2STM    ORGT 2359
     C                     SETON                     31
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDTB2STM    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     31
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           TB2STM    IFLE LBETM
     C                     SETON                     3031
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C*
     C           TB2STM    IFGE SETIME
     C                     SETON                     2631
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C*
     C           TB2STM    IFLT SSTIME
     C                     SETON                     2531
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           TB2STM    IFNE 0
     C           TB2ETM    IFEQ 0
     C                     MOVELERR,13    ERROR
     C                     SETON                     32
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C*Validate Time
     C*
     C           TB2ETM    IFNE 0
     C           TB2ETM    IFLT 0
     C           TB2ETM    ORGT 2359
     C                     SETON                     32
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
     C*
     C                     Z-ADDTB2ETM    XMINUT  20       minutes
     C*
     C           XMINUT    IFGT 59
     C                     SETON                     32
     C                     MOVELERR,18    ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
     C*
     C           TB2ETM    IFLE TB2STM
     C                     MOVELERR,14    ERROR
     C                     SETON                     3132
     C                     GOTO START
     C                     ENDIF
     C*
     C           TB2ETM    IFGE SETIME
     C                     SETON                     2731
     C                     MOVELERR,22    ERROR
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C*1st examiner
     C*
     C           EN1       IFEQ 0
     C                     Z-ADD*ZERO     EXMN1
     C                     MOVEL*BLANK    EXMNT1
     C                     MOVEL*BLANKS   EXNER1
     C                     MOVELERR,19    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDIF
     C*
     C                     SETOF                     99
     C           EN1       CHAINSXMENR               99
     C   99                DO
     C                     Z-ADD*ZERO     EXMN1
     C                     MOVEL*BLANK    EXMNT1
     C                     MOVEL*BLANKS   EXNER1
     C                     MOVELERR,21    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDDO
     C  N99                DO
     C*
     C                     Z-ADDSXRTNU    EXMN1
     C                     MOVELSXETTY    EXMNT1
     C*
     C           EXMNT1    IFEQ '1'
     C                     SETOF                     89
     C           EXMN1     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME  40
     C                     MOVELTNAME     EXNER1
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER1
     C                     ELSE
     C                     SETOF                     93
     C           EXMN1     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER1
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER1
     C                     ENDIF
     C                     ENDDO
     C*
     C*Check examiner invigilate grade
     C*
     C                     Z-ADDEN1       NER#    80
     C                     Z-ADD1         NERNO   10
     C                     EXSR CHKNER
     C*
     C*2nd examiner
     C*
     C           EN2       IFEQ 0
     C                     Z-ADD*ZERO     EXMN2
     C                     MOVEL*BLANK    EXMNT2
     C                     MOVEL*BLANKS   EXNER2
     C                     MOVELERR,19    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDIF
     C*
     C                     SETOF                     99
     C           EN2       CHAINSXMENR               99
     C   99                DO
     C                     Z-ADD*ZERO     EXMN2
     C                     MOVEL*BLANK    EXMNT2
     C                     MOVEL*BLANKS   EXNER2
     C                     MOVELERR,21    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDDO
     C*
     C  N99                DO
     C                     Z-ADDSXRTNU    EXMN2
     C                     MOVELSXETTY    EXMNT2
     C*
     C           EXMNT2    IFEQ '1'
     C                     SETOF                     89
     C           EXMN2     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER2
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER2
     C                     ELSE
     C                     SETOF                     93
     C           EXMN2     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER2
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER2
     C                     ENDIF
     C                     ENDDO
     C*
     C*Check examiner invigilate grade
     C*
     C                     Z-ADDEN2       NER#
     C                     Z-ADD2         NERNO   10
     C                     EXSR CHKNER
     C*
     C           EN3       IFEQ 0
     C                     Z-ADD*ZERO     EXMN3
     C                     MOVEL*BLANK    EXMNT3
     C                     MOVEL*BLANKS   EXNER3
     C                     ENDIF
     C*
     C           EN3       IFNE 0
     C                     SETOF                     99
     C           EN3       CHAINSXMENR               99
     C   99                DO
     C                     Z-ADD*ZERO     EXMN3
     C                     MOVEL*BLANK    EXMNT3
     C                     MOVEL*BLANKS   EXNER3
     C                     MOVELERR,21    ERROR
     C                     SETON                     36
     C                     GOTO START
     C                     ENDDO
     C*
     C  N99                DO
     C                     Z-ADDSXRTNU    EXMN3
     C                     MOVELSXETTY    EXMNT3
     C*
     C           EXMNT3    IFEQ '1'
     C                     SETOF                     89
     C           EXMN3     CHAINSTCMST               89
     C  N89                DO
     C                     CALL 'SST508'
     C                     PARM           STFNAM 12
     C                     PARM           STLNAM 16
     C                     PARM           STONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER3
     C                     ENDDO
     C   89                MOVEL*BLANKS   EXNER3
     C                     ELSE
     C                     SETOF                     93
     C           EXMN3     CHAINSXMTCH               93
     C  N93                DO
     C                     CALL 'SST508'
     C                     PARM           SXFNAM 12
     C                     PARM           SXLNAM 16
     C                     PARM           SXONAM 16
     C                     PARM           TNAME
     C                     MOVELTNAME     EXNER3
     C                     ENDDO
     C   93                MOVEL*BLANKS   EXNER3
     C                     ENDIF
     C                     ENDDO
     C                     ENDIF
     C*
     C*Check examiner invigilate grade
     C*
     C           EN3       IFNE 0
     C                     Z-ADDEN3       NER#
     C                     Z-ADD3         NERNO   10
     C                     EXSR CHKNER
     C                     ENDIF
     C*
     C*Check no inputting of same examiner
     C*
     C           EN1       IFEQ EN2
     C                     MOVEL*BLANKS   EXNER3
     C                     MOVELERR,23    ERROR
     C                     SETON                     3435
     C                     GOTO START
     C                     ENDIF
     C*
     C           EN3       IFNE 0
     C           EN1       ANDEQEN3
     C*                    MOVEL*BLANKS   EXNER3
     C                     MOVELERR,23    ERROR
     C                     SETON                     3436
     C                     GOTO START
     C                     ENDIF
     C*
     C           EN3       IFNE 0
     C           EN2       ANDEQEN3
     C*                    MOVEL*BLANKS   EXNER3
     C                     MOVELERR,23    ERROR
     C                     SETON                     3536
     C                     GOTO START
     C                     ENDIF
     C*
     C*CHECK EXAMINER CLASHES
     C*
     C           RTRENR    SETLLSDHL3
     C           AENR      TAG
     C           RTRENR    READESDHL3                    85
     C  N85                DO
     C           SXSSTS    IFEQ 'V'
     C                     GOTO AENR
     C                     ENDIF
     C*
     C*Clashes for examiner only check on clashes in other school
     C*
     C           SXSSTR    IFEQ STRNO
     C                     GOTO AENR
     C                     ENDIF
     C           EN1       IFNE 0
     C           EN1       IFEQ SXEEM1
     C                     MOVELERR,28    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDIF
     C           EN1       IFEQ SXEEM2
     C                     MOVELERR,28    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDIF
     C           EN1       IFEQ SXEEM3
     C                     MOVELERR,28    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C           EN2       IFNE 0
     C           EN2       IFEQ SXEEM1
     C                     MOVELERR,28    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDIF
     C           EN2       IFEQ SXEEM2
     C                     MOVELERR,28    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDIF
     C           EN2       IFEQ SXEEM3
     C                     MOVELERR,28    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C           EN3       IFNE 0
     C           EN3       IFEQ SXEEM1
     C                     MOVELERR,28    ERROR
     C                     SETON                     36
     C                     GOTO START
     C                     ENDIF
     C           EN3       IFEQ SXEEM2
     C                     MOVELERR,28    ERROR
     C                     SETON                     36
     C                     GOTO START
     C                     ENDIF
     C           EN3       IFEQ SXEEM3
     C                     MOVELERR,28    ERROR
     C                     SETON                     36
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C                     GOTO AENR
     C                     ENDDO
     C*
     C*================================================================
     C*Cmd 07 - VIEW AND ACCEPT SCHEDULE
     C*================================================================
     C*
     C  NKG                GOTO START
     C*
     C   KG                DO
     C*
     C                     CALL 'SXM629CL'
     C                     PARM           INNUMB
     C                     PARM           STRNO
     C                     PARM           STDNO
     C                     PARM           EXMNUM
     C                     PARM           SCHDTE
     C                     PARM           SSTIME
     C                     PARM           SETIME
     C                     PARM           TB1STM
     C                     PARM           TB1ETM
     C                     PARM           LBSTM
     C                     PARM           LBETM
     C                     PARM           TB2STM
     C                     PARM           TB2ETM
     C                     PARM           EN1
     C                     PARM           EN2
     C                     PARM           EN3
     C                     PARM           CMDKEY  2
     C*
     C           CMDKEY    IFEQ 'KA'
     C                     GOTO START
     C                     ELSE
     C                     EXSR INITV
     C                     GOTO START
     C                     ENDIF
     C*
     C                     ENDDO
     C*
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
     C*
     C********************************************************************
     C* VALIDATE ENTRIES                                                 *
     C********************************************************************
     C*          VALID     BEGSR
     C*          RTRCAN    SETLLSXMEAPL2
     C*          NEXT      TAG
     C*          RTRCAN    READESXMEAPL2                 94
     C* N94                DO
     C*          SXESTS    IFNE 'A'
     C*                    GOTO NEXT
     C*                    ENDIF
     C*          SXGRDN    CHAINSGMGRD               92
     C* N92                DO
     C*          SXMNUM    IFNE EXMNUM
     C*                    GOTO NEXT
     C*                    ENDIF
     C*                    Z-ADDSXEAP#    WXEAP#
     C*                    Z-ADDSXNUMB    WXNUMB
     C*                    MOVELSXTYPE    WXTYPE
     C*                    Z-ADDSXGRDN    WXGRDN
     C*                    Z-ADDSXEINS    WXEINS
     C*                    MOVELSXEMDL    WXEMDL
     C*                    WRITERWRKEXM
     C*                    GOTO NEXT
     C*                    ENDDO
     C*  92                GOTO NEXT
     C*                    ENDDO
     C*
     C*                    ENDSR
     C*
     C*================================================================
     C*Check Examiner Invigilate Grade
     C*================================================================
     C           CHKNER    BEGSR
     C                     MOVEL*BLANK    FOUND   1
     C           NER#      SETLLSXMIVG
     C           MORE      TAG
     C           NER#      READESXMIVG                   88
     C  N88                DO
     C*
     C           SXIEDT    IFEQ *ZEROS
     C                     Z-ADD99999999  SXIEDT
     C                     ENDIF
     C*
     C           SCHYMD    IFGE SXIEDT
     C           SCHYMD    ORLE SXISDT
     C                     GOTO MORE
     C                     ENDIF
     C*
     C           SXIGNU    CHAINSGMGRD               87
     C  N87                DO
     C           SXMNUM    IFNE EXMNUM
     C                     GOTO MORE
     C                     ENDIF
     C                     ENDDO
     C   87                GOTO MORE
     C*
     C                     MOVEL'Y'       FOUND
     C                     GOTO OUT
     C                     ENDDO
     C*
     C           FOUND     IFEQ *BLANK
     C           NERNO     IFEQ 1
     C*                    MOVEL*BLANKS   EXNER1
     C                     MOVELERR,20    ERROR
     C                     SETON                     34
     C                     GOTO START
     C                     ENDIF
     C           NERNO     IFEQ 2
     C*                    MOVEL*BLANKS   EXNER1
     C                     MOVELERR,20    ERROR
     C                     SETON                     35
     C                     GOTO START
     C                     ENDIF
     C           NERNO     IFEQ 3
     C*                    MOVEL*BLANKS   EXNER1
     C                     MOVELERR,20    ERROR
     C                     SETON                     36
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
     C*
     C           OUT       TAG
     C                     ENDSR
     C*
     C********************************************************************
     C* Initialise Variables                                             *
     C********************************************************************
     C           INITV     BEGSR
     C                     Z-ADD0         STRNO
     C                     MOVEL*BLANKS   CTRNAM
     C                     Z-ADD0         SCHDTE
     C*
     C                     Z-ADD0         STDNO
     C                     MOVEL*BLANKS   STDDSC
     C                     MOVEL*BLANKS   EXAM
     C                     Z-ADD0         EXMNUM  60
     C*
     C                     MOVEL*BLANKS   EXMDSC
     C*
     C                     Z-ADD0         SSTIME
     C                     Z-ADD0         SETIME
     C                     Z-ADD0         TB1STM
     C                     Z-ADD0         TB1ETM
     C                     Z-ADD0         LBSTM
     C                     Z-ADD0         LBETM
     C                     Z-ADD0         TB2STM
     C                     Z-ADD0         TB2ETM
     C                     MOVEL*BLANKS   SCHSTS
     C                     Z-ADD0         EN1
     C                     Z-ADD0         EXMN1
     C                     MOVEL*BLANKS   EXMNT1
     C                     MOVEL*BLANKS   EXNER1
     C                     Z-ADD0         EN2
     C                     Z-ADD0         EXMN2
     C                     MOVEL*BLANKS   EXMNT2
     C                     MOVEL*BLANKS   EXNER2
     C                     Z-ADD0         EN3
     C                     Z-ADD0         EXMN3
     C                     MOVEL*BLANKS   EXMNT3
     C                     MOVEL*BLANKS   EXNER3
     C*
     C                     ENDSR
     C*
     O* T A B L E S
     O*=====================================================================
**
             Examination Centre cannot be blank !           01
          Examination Centre not found, please check !      02
                  Schedule Date cannot be blank !           03
                     Invalid Date keyed in !                04
             Examination Studio must not be blank !         05
             Examination Studio not found, please check !   06
             Examination Code must not be blank !           07
             Examination Code not found, please check !     08
            Schedule Start Time must not be blank !         09
            Schedule End Time must not be blank !           10
      Schedule End Time must be later than Start Time !     11
           Tea Break Start Time must not be blank !         12
           Tea Break End Time must not be blank !           13
      Tea Break End Time must be later than Start Time !    14
               Invalid Lunch Break Start Time !             15
         Lunch Break End Time must not be blank !           16
    Lunch Break End Time must be later than Start Time !    17
                   Invalid Time entered !                   18
            Examiner Number must not be blank !             19
  Examiner not allow to invigilate this exam, please check! 20
             Examiner not exist, please check !             21
    The timing keyed in is out of range, please check !     22
            Duplicate Examiner, please check !              23
     You are not authorised to access this school.          24
         Schedule for passed date is not allowed !          25
 Duplicate Schedule for same school/studio, please check !  26
     You are not authorised to access this school.          27
 Examiner schedule clashes with other school,please check ! 28
  Fundamental Exam Schedule is not allowd to create here !  29
```

### B.3 SXM628FM.DSPF (display file, 169 lines)

```
     A*%%TS  SD  20110221  153722  TEECH       REL-V5R4M0  5722-WDS
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      ROLLUP(88)
     A                                      ROLLDOWN(89)
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20110221  153722  TEECH       REL-V5R4M0  5722-WDS
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF05
     A                                      CF03
     A                                      CF04
     A                                      CF06
     A                                      CF08
     A                                      KEEP
     A                                  1  2'SXM628'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'Create Licencee New Examination Sc-
     A                                      hedule'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 30'Cmd 02 = Srch Exam Store'
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 20 11COLOR(RED)
     A                                 24  2'Cmd 07 = Grouping/Accept'
     A                                      COLOR(RED)
     A                                 10  8'Tea Break Start Time1:'
     A                                      COLOR(WHT)
     A                                  4  8'Examination Date.....:'
     A                                      COLOR(WHT)
     A                                  6  8'Examination Code.....:'
     A                                      COLOR(WHT)
     A                                  5  8'Examination Studio...:'
     A                                      COLOR(WHT)
     A                                  8  8'Schedule Start Time..:'
     A                                      COLOR(WHT)
     A                                  8 43'Schedule End Time..:'
     A                                      COLOR(WHT)
     A                                 10 43'Tea Break End Time1:'
     A                                      COLOR(WHT)
     A                                 12  8'Lunch Start Time.....:'
     A                                      COLOR(WHT)
     A                                 12 43'Lunch End Time.....:'
     A                                      COLOR(WHT)
     A                                 14  8'Tea Break Start Time2:'
     A                                      COLOR(WHT)
     A                                 14 43'Tea Break End Time2:'
     A                                      COLOR(WHT)
     A            STRNO          3Y 0B  3 31EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            CTRNAM        40A  O  3 35COLOR(BLU)
     A            SCHDTE         8Y 0B  4 31EDTWRD('  /  /    ')
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            STDNO          3  0O  5 31EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            EXAM           8A  B  6 31
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            SSTIME         4Y 0B  8 31EDTWRD('  :  ')
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            SETIME         4Y 0B  8 64EDTWRD('  :  ')
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            TB1STM         4Y 0B 10 31EDTWRD('  :  ')
     A  27                                  DSPATR(RI)
     A  27                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            TB1ETM         4Y 0B 10 64EDTWRD('  :  ')
     A  28                                  DSPATR(RI)
     A  28                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            LBSTM          4Y 0B 12 31EDTWRD('  :  ')
     A  29                                  DSPATR(RI)
     A  29                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            LBETM          4Y 0B 12 64EDTWRD('  :  ')
     A  30                                  DSPATR(RI)
     A  30                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            TB2STM         4Y 0B 14 31EDTWRD('  :  ')
     A  31                                  DSPATR(RI)
     A  31                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            TB2ETM         4Y 0B 14 64EDTWRD('  :  ')
     A  32                                  DSPATR(RI)
     A  32                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            EXMDSC        40A  O  6 40COLOR(PNK)
     A                                 19  8'Schedule Batch Status:'
     A                                      COLOR(WHT)
     A            SCHSTS         1A  B 19 31
     A  33                                  DSPATR(RI)
     A  33                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            STSDSC        15A  O 19 33COLOR(BLU)
     A                                 16  8'Examiner#/Type/Name..:'
     A                                      COLOR(WHT)
     A            EXMN1          5Y 0O 16 40EDTCDE(Z)
     A                                      COLOR(PNK)
     A            EXMN2          5Y 0O 17 40EDTCDE(Z)
     A                                      COLOR(PNK)
     A            EXMN3          5Y 0O 18 40EDTCDE(Z)
     A                                      COLOR(PNK)
     A            EXMNT1         1A  O 16 46COLOR(GRN)
     A            EXMNT2         1A  O 17 46COLOR(GRN)
     A            EXMNT3         1A  O 18 46COLOR(GRN)
     A            EXNER1        32A  O 16 48COLOR(BLU)
     A            EXNER2        32A  O 17 48COLOR(BLU)
     A            EXNER3        32A  O 18 48COLOR(BLU)
     A                                  3  8'Examination Centre...:'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 03 = Srch Studio'
     A                                      COLOR(WHT)
     A                                 23 30'Cmd 05 = Srch Exmner1'
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 04 = Srch Exam'
     A                                      COLOR(WHT)
     A            STDDSC        40A  O  5 35COLOR(BLU)
     A            EN1            8Y 0B 16 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A  34                                  DSPATR(RI)
     A  34                                  DSPATR(PC)
     A            EN2            8Y 0B 17 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A  35                                  DSPATR(RI)
     A  35                                  DSPATR(PC)
     A            EN3            8Y 0B 18 31COLOR(TRQ)
     A                                      EDTCDE(Z)
     A  36                                  DSPATR(RI)
     A  36                                  DSPATR(PC)
     A                                 23 59'Cmd 06 = Srch Exmner2'
     A                                      COLOR(WHT)
     A                                 24 59'Cmd 08 = Srch Exmner3'
     A                                      COLOR(WHT)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch prompt (col-7 comment rule included) | 2026-12-21 | Rebuilt for S688 from staged sources (SXM628CL_Create_Licencee_Exam_Schedule) with the three FINAL standalone markdown files (Business Rules Wiki, User Stories, ERD) embedded verbatim as sections 8, 9 and 9A; ASCII only, no rendered images; mermaid fenced blocks for all figures. Delivered as 05_OUTPUT\01_Music_School_Administration\688_Create_Licencee_Exam_Schedule\SXM628\SXM628-Complete-Functional-Specification.md. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu option S688 | SXM628CL | CALL | entry |
| SXM628CL | SGM580 | CALL | always, before the panel (user group SCH, MINLVL 1, PRGNM 'SXM628') |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL | file CHAIN / EXFMT | inside the authorization check |
| SXM628CL | SXM628 | CALL | only when CANCOD='OK'; PARM(&INNBR &ES#), &ES# unused by the panel |
| SXM628 | MENUCTL | CHAIN rec 1 | start-up only (hit/miss not tested; captions via REFFLD) |
| SXM628 | DATE10 | CALL | start-up (century date + time) |
| SXM628 | DAT507 | CALL | start-up once (SCDATE DMY to YMD) + once per Enter pass (keyed date DMY to YMD) |
| SXM628 | SXM628FM | EXFMT SCRN1 | every pass |
| SXM628 | SGM526 | CALL | F2 (Cmd 02) -- user number + store number by reference (**staged stub**) |
| SXM628 | SXM533 | CALL | **never** -- the F3 block is commented out (dead legend) |
| SXM628 | SXM505 | CALL | F4 (Cmd 04) -- **source not staged** |
| SXM628 | SXM546 | CALL | F5/F6/F8 (Cmd 05/06/08) -- **source not staged** |
| SXM628 | SGM525 | CALL | Enter -- calendar validity of the keyed date |
| SXM628 | SST510 | CALL | Enter -- system check of the keyed date |
| SXM628 | SXM629CL | CALL | F7 (Cmd 07), after all validation passes -- 17 parameters (**source not staged**) |
| SXM628 | SFCMST | CHAIN (centre) | F2 (description) + Enter (centre exists) |
| SXM628 | SGMEXML1 | CHAIN (exam code) | F4 (number + name) + Enter (exam exists) |
| SXM628 | SXMSDHL2 | SETLL + READE to EOF | Enter -- duplicate-schedule guard |
| SXM628 | SXMENR | CHAIN x3 | F5/F6/F8 (type) + Enter (existence) |
| SXM628 | STCMST / SXMTCH | CHAIN | F5/F6/F8 (name parts, by examiner type) |
| SXM628 | SST508 | CALL (up to 3) | F5/F6/F8 (name build) |
| SXM628 | SXMIVG | SETLL + READE | Enter -- CHKNER, per named examiner |
| SXM628 | SGMGRD | CHAIN | Enter -- CHKNER, per invigilation window row |
| SXM628 | SXMSDHL3 | SETLL + READE to EOF | Enter -- cross-school clash guard |
| SXM628 | RSXMSDH | (none) | declared only -- no write opcode exists |

No SBMJOB, no job-queue service (MSGJOBQ/GETQJ) and no member services
(MBRGET/ADDMBR/ZAPMBR) appear anywhere in this module: the call matrix is
entirely in-job.
