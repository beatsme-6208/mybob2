# SST861 -- To Inform Teacher On MC
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.17 and Section 9A |

---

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
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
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

The To Inform Teacher On MC module (SST861, controlled by SST861CL) is an
interactive SMS module of the Music School Administration system. When a class is
cancelled (MC), an authorised school user informs the class's students by SMS: the
user selects the class, states the class cancel date/time and the class resume
date/time (both defaulted from the class schedule, both editable and heavily
validated), resolves the school SMS contact (the name that appears in the SMS and
the contact phone), reviews the list of enrolled students with a resolved mobile
phone per student (own mobile, or household contact fallback), selects the
recipients, and on Accept the selected students and the fully assembled message are
written to per-session work files and handed to the SMS sending program (SST895,
called by the CL controller). The message wording comes entirely from a hardcoded
SMS template (template number 2); the program substitutes the teacher name, the
cancel date/weekday/time, the resume date/time, the school contact name, and the
contact phone into the template text.

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| SST861CL.CLP | CL controller | 50 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861CL.CLP |
| SST861.RPG | OPM RPG screen program | 1340 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861.RPG |
| SST861FM.DSPF | Display file (SCRN1-SCRN4) | 236 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861FM.DSPF |

### 1.2 Scope

In scope: the CL controller, the screen program (all subroutines), the display
file, and the behaviour of the module's direct callees as far as their staged
sources allow. Out of scope / not staged: SST895 (SMS sending), SST862 (school
contact selection), CHKMBL (mobile validation), DAT513 (next weekday occurrence) --
behaviour of these is documented only at the interface level; where the source
cannot prove a statement, this document says "Unable to determine from source
code."

---

## 2. Program Overview

### 2.1 SST861CL.CLP -- CL controller (50 lines)

Sequence:

1. Declares session variables: message header (&MSGSRC 6, &MSGTYP 3, &REFSRC 1),
   school (&SCH dec 3 0), message text (&MSGTX1 256, &MSGTX2 203), minimum access
   level (&MINLVL = 1), program name (&PRGNM = 'SST861'), and the work-file member
   name (&MBR1).
2. `RTVUSRPRF` retrieves the signed-in user id.
3. `CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
   &SPELVL)` -- school user authority check, program type 'SCH', minimum level 1,
   program name 'SST861' (the controller's own name). Returns the school user
   number (&INNBR), the default school number (&STRNUM), and the access level
   (&USRLVL).
4. If &CANCOD is not 'OK': jump to ENDALL -- program ends silently.
5. START: `CALL MBRGET(&MBR1)`; `CALL ADDMBR PARM('WRKLBL' &MBR1)`; `CALL ADDMBR
   PARM('WRKFIL' &MBR1)`; `CALL ADDLFMBR PARM('WRKLBLL1' 'WRKLBL' &MBR1)`;
   `OVRDBF` for WRKLBL, WRKLBLL1, and WRKFIL to &MBR1 with SHARE(*YES).
6. `CALL SST861 PARM(&INNBR &STRNUM &MSGSRC &MSGTYP &REFSRC &SCH &MSGTX1 &MSGTX2
   &CANCOD)` -- the screen program.
7. If &CANCOD is not 'OK': jump to END (skip the send).
8. `CALL SST895 PARM(&MSGSRC &MSGTYP &SCH &REFSRC &MSGTX1 &MSGTX2)` -- the SMS
   sending program; the work-file overrides are still in force, so SST895 works on
   the same per-session members.
9. END: `DLTOVR FILE(*ALL)`; `CALL ZAPMBR` for WRKLBLL1, WRKLBL, WRKFIL.
10. ENDALL: `ENDPGM`.

### 2.2 SST861.RPG -- screen program (1340 lines, OPM)

Header (lines 1-23): "PROGRAM NAME: SST861 (copy from SST875). DESCRIPTION: Send
SMS to Teacher on MC with class resume date/time with default and can be input."
Written 10/08/2010 (Janice Tay). Change history: 27/01/2011 TEECH (do not default
the resume date/time if the user has entered them); 02/12/2013 TAYLH (add YAMAHA
in front of the school name since the sender name changed to the sender number);
25/08/2015 TAYLH (skip future start date students); 24/11/2022 TAYLH (changed the
household phone read to the new household file); 13/12/2024 TAYLH (message text
change requested by EDU/MD; if age is below the household limit, send to parent or
guardian). Note line: "Hard code message template number 2".

File specifications (lines 24-47): display file SST861FMCF (work station; record
names SCRN1, SCRN3 (subfile record, KSFILE), SCRN4); read-only key-chained files
MENUCTL, OPTIONE, OPTIONS, TBLSTR, INVCAL, SGMOPN, SGMOPD, SGMCLS, SGMCLJ,
SGMCLJL1 (record name RSGMCLJ renamed WGMCLJL1), SGMCCU, SSTMSX, SSTMST, SSTHHYL1
(change 241122), STCMSX, SSTMTML2, MKTSMT, MKTSTE; and update work files WRKLBLL1
and WRKFIL. The *STHHD file spec of the same 241122 change (line 40) is a comment
(column 7 = '*'), so that file is not opened.

Parameter list (lines 138-147): user id, default school number, message source
(6), message type (3), source type (1), out school (30), message text 1 (256),
message text 2 (203), cancel code (2, returned 'OK'/'NK').

Subroutines (BEGSR): LDSFLE (build the student subfile), GETPHN (auto-resolve the
school contact when unique), GETALP (numeric to alphabetic via the GETALP
program), CHKOPN (cancel time within operation hours), CHKNXT (resume time within
operation hours), GETCDT (default cancel date = next occurrence of the class day),
NXTLES (default resume date = the following occurrence of the class day), INTDTL
(initialise a subfile row), GETHHY (household phone fallback), GETTYP (relationship
to display text).

### 2.3 SST861FM.DSPF -- display file (236 lines, source data areas)

Record formats:

- **SCRN1 (entry screen):** title "SST861"; menu control field; system date/time;
  error line (68 chars, row 20); command-key line ("Cmd 01 = Return", "Cmd 07 =
  Accept"); the notice "Please be reminded that all SMS sent will be logged. You
  are responsible for the message contents sent."; the message preview field
  (WMHTXT, 300 chars, rows 5-9); Class # (YCLSNM, 8, required when a class is
  entered); Class Cancel Date (WCANCD, DDMMYYYY) with weekday display (WDAYT);
  Class Cancel Time (WCANCT, hhmm); School Contact# (WTEPHN, 20) enabled once a
  class is validated; the "Name Appeared in SMS" (TSNAM, 8); Class Resume Date
  (REDATE) with weekday display (REDAY); Class Resume Time (RETIME). Command keys:
  Cmd01 Return, Cmd02 Search Class #, Cmd03 School Contact# (enabled with the
  class), Cmd05 View Class Detail (enabled with the class), Cmd07 Accept.
- **SCRN3 (subfile record):** Sel (1, X/check), Student # (YSNUMB), Student Name
  (YSNAME), enrolment start date (YSMCSD), enrolment end date (YSMCED), Mobile
  Phone (YSPAGR), phone source (YHPTYP); hidden QSNAME.
- **SCRN2 (subfile control):** title "SST861-2"; class header: class number,
  school name, course unit name/description, actual start/end dates, meeting day,
  start/end times, teacher #/name; the message preview (WMHTXT); the subfile
  (8 rows displayed, page of 7) with column headings "Sel / # / Name / Student
  Start Date / End Date / Mobile Phone From"; command keys Cmd01 Return, Cmd03
  Class Details, Cmd07 Accept (enabled when the subfile has rows), "Roll Keys to
  Page".
- **SCRN4 (overlay):** error line and the command-key row overlaid on SCRN2.

---

## 3. Functional Specification

### 3.1 Entry and startup (CLP + RPG lines 138-216)

- The controller authenticates the user (SGM580), prepares the per-session work
  files, and starts SST861 with the user id, default school, and message header
  variables.
- SST861 initialises the message header: source '1 ' (by class #), type 'SCH'
  (from school), source type 'C' (student). It reads the menu control text, the
  SMS balance quantity (option record 0183; zero if absent), and the household
  age limit (option record 8220; used in the age-based household routing, BR-017;
   default 0 when the record is absent), and converts the
  system date to YYYYMMDD.
- It deletes residual rows from its work-file members, sets the message preview
  initially hidden, and loads SMS template number 2 into the message buffers.

### 3.2 Stage 1 -- entry screen (SCRN1, lines 217-772)

The screen loops (EXFMT SCRN1) until Cmd07 is pressed:

- **Cmd01 (Return):** sets the cancel code to 'NK' and leaves; the controller
  skips the send.
- **Cmd02 (Search Class #):** resolves the typed class reference through SGM602
  into a class number. The class is then validated (exists, active) and, when it
  belongs to a school other than the user's default school, the user's authority
  for that school is checked (SGM527). On success the class schedule row covering
  the cancel date is loaded (meeting day, lesson times, teacher) and the cancel
  date/time (and, if not already entered, the resume date/time) are defaulted.
- **Cmd03 (School Contact#):** opens SST862 to select the school SMS contact;
  returns the phone and the 8-character name.
- **Cmd05 (View Class Detail):** opens the SGM601 class detail popup.
- **Per-pass validation:** template existence/active status; cancel date (present,
  format, year range, on/after today, within the class actual period, calendar
  existence); cancel time (range, not-past-today, within operation hours);
  resume date (present, format, year range, on/after today, after the cancel
  date, within the class actual period, calendar existence); resume time (range,
  not-past-today, within operation hours); one-time confirmation prompts when the
  cancel or resume day/time differs from the class schedule; school contact phone
  and name resolution (auto single contact, else SST862).
- **On full validation success:** the message is assembled from the three
  template fragments with substitutions, the preview is shown, and the student
  subfile is built (LDSFLE). The selectable count is checked against the SMS
  balance; if zero students are selectable the user stays on the screen.

### 3.3 Stage 2 -- student selection (SCRN2/SCRN3/SCRN4, lines 775-907)

- Header block resolved: school name (TBLSTR), course unit name/description
  (SGMCCU), actual start/end dates formatted for display.
- The screen loops (overlay SCRN4 on SCRN2) until Cmd07:
  - **Cmd01 (Return):** back to stage 1 without sending.
  - **Cmd03 (Class Details):** SGM601 popup.
  - **Subfile checks:** list non-empty; at least one selectable student; Sel marks
    restricted to blank or 'X' (other marks raise the error and are reset).
- **Cmd07 (Accept):** for each 'X' row, one row is written to WRKLBL (student
  number, name, resolved phone, class, school, teacher name, lesson start/end
  times) and one row to WRKFIL (student number key, name, assembled message text,
  raw template text). The cancel code is set to 'OK' and the program returns.

### 3.4 Recipient list build (LDSFLE, lines 912-1039)

- Positioned on SSTMTML2 by class number; each registration is included when it is
  not a zero-length period, has not ended before today, and starts on or before
  the cancel date (future start dates are skipped -- change 25/08/2015).
- Student name from SSTMSX; phone and birthdate from SSTMST; the age is computed
  by SST509 from the birthdate and the system date when a birthdate exists.
- Age-based routing (change 13/12/2024, BR-017): if the student's age is below
  the household age limit (option record 8220), the own-phone path is skipped and
  the household fallback (GETHHY) is used directly.
- Phone resolution (when the own phone is attempted): own phone must be stored
  with the "+65" prefix (stripped) and pass the CHKMBL mobile validation;
  otherwise the household fallback (GETHHY) walks the household contact records
  (SSTHHYL1) and uses the first valid phone, with the relationship
  (Father/Mother/Guardian) as the phone source. A student with no resolved phone
  is listed but unselectable (lines 1023-1026, active code).
- Selectable rows are pre-marked 'X' and counted; the count drives the SMS balance
  check.

### 3.5 Hand-off (lines 869-904; CLP lines 39-43)

On success the controller calls SST895 with the message header fields and the
school number; the per-session work files (still overridden) carry the selected
students and the messages. SST895's internal behaviour is unable to determine
from source code (source not staged). Cleanup (DLTOVR, ZAPMBR) runs regardless.

---

## 4. Logical Application Structure

```
SST861CL (controller)
+-- SGM580                  school user authority check
+-- MBRGET / ADDMBR x2 / ADDLFMBR   per-session work-file member setup
+-- OVRDBF x3               file overrides to session members
+-- SST861 (screen program)
|   +-- SGM602              class reference resolution (Cmd02)
|   +-- SGM527              per-school authority check
|   +-- SST862              school SMS contact selection (Cmd03 / auto)
|   +-- SGM601              class detail popup (Cmd05 / Cmd03 stage 2)
|   +-- DATE10 / DAT507 / SGM525 / DAT506 / DAT512   date utilities
|   +-- DAT513              next weekday occurrence (GETCDT)
|   +-- SST509              student age (feeds the age-based household routing)
|   +-- TBLF04 / GETALP     day-name table / numeric-to-alpha
|   +-- CHKMBL              mobile phone validation
|   +-- subroutines: LDSFLE, GETPHN, GETALP, CHKOPN, CHKNXT,
|   |                GETCDT, NXTLES, INTDTL, GETHHY, GETTYP
|   +-- writes: WRKLBL (selected students), WRKFIL (messages)
+-- SST895                  SMS sending program (source not staged)
+-- DLTOVR / ZAPMBR x3      cleanup
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu launches SST861CL. The controller retrieves the user profile and
   calls SGM580 (type 'SCH', min level 1, program 'SST861'); failure ends the
   program silently.
2. The controller creates per-session members for WRKLBL/WRKFIL/WRKLBLL1 and
   overrides the files to them, then starts SST861.
3. SST861 loads template 2, the SMS balance, and the system date, clears its work
   files, and displays the entry screen.
4. The user searches the class (Cmd02). The class must exist and be active; if its
   school differs from the user's default school, the user must be authorised for
   it. The covering schedule row provides the meeting day, lesson times, and
   teacher, and defaults the cancel date/time (next class-day occurrence at
   lesson start) and, if not already entered, the resume date/time (following
   class-day occurrence at lesson start).
5. The user resolves the school SMS contact (auto when unique, else Cmd03).
6. Each screen pass validates the cancel date/time and resume date/time (format,
   range, not past, within class period, calendar existence, operation hours,
   not-past-today) and shows one-time confirmation prompts when either pair
   differs from the class schedule.
7. When everything is valid, the message is assembled from the template
   fragments (teacher name, cancel date/weekday/time, resume date/time, contact
   name, contact phone), the preview is shown, and the student list is built with
   per-student phone resolution (own mobile, then household fallback).
8. If the selectable count exceeds the SMS balance, or is zero, the user stays on
   the entry screen. Otherwise Cmd07 opens the selection screen.
9. On the selection screen the user adjusts the Sel marks (X only) and presses
   Cmd07 (Accept). Each selected student is written to WRKLBL and WRKFIL; the
   program returns 'OK'.
10. The controller calls SST895 (send), releases the overrides, deletes the work
    members, and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option To Inform Teacher On MC] --> B[CL controller SST861CL starts]
    B --> C[Retrieve user profile]
    C --> D[CALL SGM580 school user check, program type SCH, min level 1]
    D --> E{Check returned OK}
    E -- no --> F[End program silently, no screen]
    E -- yes --> G[Create per-session work file members and file overrides]
    G --> H[Open entry screen, template 2 text pre-loaded]
    H --> I{User command on entry screen}
    I -- Cmd01 Return --> J[Return code NK, controller skips send, cleanup]
    I -- Cmd02 Search Class --> K[SGM602 resolves class number]
    K --> N{Class exists, active, and authorised}
    N -- no --> H
    N -- yes --> O[Load class schedule, default cancel and resume date/time]
    I -- Cmd03 School Contact --> L[SST862 selects school SMS contact]
    I -- Cmd05 View Class --> M[SGM601 class detail popup]
    O --> P{Cancel date/time valid}
    P -- no --> H
    P -- yes --> Q{Resume date/time valid}
    Q -- no --> H
    Q -- yes --> R{School contact phone and name resolved}
    R -- no --> H
    R -- yes --> S[Assemble message from template fragments, show preview]
    S --> T[Build student list, resolve phone per student]
    T --> U{Selectable count within SMS balance}
    U -- no --> H
    U -- yes --> V{At least one student selectable}
    V -- no --> H
    I -- Cmd07 Accept --> W[Open student selection screen]
    W --> X{Sel marks valid and at least one X}
    X -- no --> W
    X -- yes --> Y[Write selected students and message to work files]
    Y --> Z[Controller calls SST895 to send SMS]
    Z --> AA[Release file overrides, delete work members, end]
    L --> H
    M --> H
```

---

## 6. Decision Logic

| # | Decision | Inputs | Outcomes |
|---|---|---|---|
| 1 | SGM580 result (CLP) | user profile, program 'SST861', min level 1 | 'OK' -> continue; else silent exit |
| 2 | Class number zero after SGM602 | resolved number | 0 -> error 02; else continue |
| 3 | Class in master? | CHAIN SGMCLS | no -> error 03 (alpha class ref); yes -> continue |
| 4 | Class active? | status = 'A' | no -> error 20; yes -> continue |
| 5 | School = default school? | class school vs default school | yes -> continue; no -> SGM527 check |
| 6 | SGM527 authorised? | user, school | 'Y' -> continue; else error 01 |
| 7 | Schedule row covering cancel date? | SGMCLJ start/end dates vs cancel date | yes -> defaults; no -> teacher from SGMCLJL1 fallback, no time defaults |
| 8 | Resume date already entered? | resume date zero? | yes (entered) -> keep user value; no -> default resume date/time |
| 9 | Cancel date valid? | presence, format, year range, >= today, within class period, calendar | any fail -> matching error |
| 10 | Cancel time valid? | 0000-2359, minutes <= 59, > now if today, within operation hours | any fail -> matching error |
| 11 | Cancel day/time = schedule? | day code / time vs schedule | differ -> one-time confirm prompt (suppressed after first confirm) |
| 12 | Resume date valid? | presence, format, year range, >= today, > cancel date, within class period, calendar | any fail -> matching error |
| 13 | Resume time valid? | 0000-2359, minutes <= 59, > now if today, within operation hours | any fail -> matching error |
| 14 | Resume day/time = schedule? | time vs schedule (with the cancel weekday code) | differ -> one-time confirm prompt |
| 15 | School contact unique? | MKTSTE 'S' contacts for the school | exactly one -> auto; else SST862 selection |
| 16 | Contact phone and name present? | resolved values | missing -> error 10 / 32 |
| 17 | Template exists and active? | MKTSMT record 2 | missing -> error (message 01 reused); inactive -> error 14 |
| 18 | Registration eligible? | period not zero-length, not ended before today, start <= cancel date | excluded otherwise |
| 19 | Student phone usable? | age vs household age limit (8220); +65 prefix; mobile validation | age below limit -> household lookup directly; else usable -> own phone, else household fallback |
| 20 | Household phone found? | first valid SSTHHYL1 record | yes -> household phone + relationship; no -> row unselectable |
| 21 | Selectable count <= SMS balance? | count vs option 0183 | no -> error 08; yes -> continue |
| 22 | Any selectable student? | count > 0 | no -> error 09 |
| 23 | Sel marks valid? | each row mark blank or 'X' | other -> error 12, mark reset |
| 24 | Any row selected? | count of 'X' > 0 | no -> error 09; yes -> write work files, return 'OK' |

---

## 7. State Transitions

The module has no persisted state; its state is screen-session state:

| State | Entered by | Exits to |
|---|---|---|
| Unauthenticated | program start | Silent exit (SGM580 fail) / Entry |
| Entry (SCRN1, no class) | startup | Entry (class) on Cmd02 success; Exit (Cmd01) |
| Entry (SCRN1, class set) | class validation passed | Selection (Cmd07 when fully valid) / Entry (any failed validation) |
| Message preview shown | full validation + list build | Selection (Cmd07) / Entry (balance or count failure) |
| Selection (SCRN2) | Cmd07 from entry | Entry (Cmd01) / Sent (Cmd07 with selection) |
| Sent | work files written, 'OK' returned | Cleanup and end (controller: SST895 call, DLTOVR, ZAPMBR) |
| Aborted | Cmd01 at entry | Cleanup and end (send skipped) |

---

## 8. Business Rules

Full business rules (same content as SST861-Business-Rules-Wiki.md, section 4).

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.
The CL controller retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SST861') before preparing the work
files and launching SST861. The resolved school user number and the user's default
school number are passed into the screen program.

Source: SST861CL.CLP lines 25-27 and lines 39-40.

### BR-002: Access Level Minimum of 1 Required; Silent Exit on Failure

**Rule:** The minimum access level is 1, fixed in the controller. If SGM580
returns anything other than 'OK', the controller jumps to program end -- the user
sees no error message and no screen.

Source: SST861CL.CLP line 12, lines 28-29, line 50.

### BR-003: Per-Session Work Files Are Created and Cleaned Up

**Rule:** The controller asks MBRGET for a free member name, adds it to WRKLBL,
WRKFIL, and WRKLBLL1 (ADDMBR/ADDLFMBR), overrides all three files to the member
(shared), and after the screen program returns releases all overrides and deletes
the members (ZAPMBR). The screen program also clears residual rows from its
work-file members before the first display.

Source: SST861CL.CLP lines 32-38 and 45-48; SST861.RPG lines 183-195.

### BR-004: The Message Uses a Hardcoded SMS Template (Number 2)

**Rule:** The module is locked to SMS template number 2 (hardcoded at two points;
header note "Hard code message template number 2"). The template must exist (on
every pass and before preview assembly) and must be active (status 'A') or no
message can be sent. Missing template raises the reused message 01 text; inactive
template raises "Template Message is not active, not allow to send."

Source: SST861.RPG lines 203-215, 229-242, 695-707.

### BR-005: The Message Is Assembled From Three Template Fragments With Substitutions

**Rule:** The 256-character template is split into fragments 1-49, 50-106, and
107-256. Substitutions: teacher name (fragments 1 and 3), cancel date DD/MM/YY
with weekday, cancel time HH:MM, resume date DD/MM/YY, resume time HH:MM, school
contact name, and school contact phone (fragment 2). The sent message is
fragment 1 + 3 + 2 (up to 256 chars); the on-screen preview appends the raw
template text; on Accept the raw template text is also written to the second text
field of the message work file. How SST895 uses that field is unable to determine
from source code.

Source: SST861.RPG lines 89-131, 701-753, 886-893.

### BR-006: The Class Must Be Entered, Must Exist, and Must Be Active

**Rule:** Cmd02 resolves the class reference via SGM602; the number must be
non-zero, must exist in the class master, and the status must be active ('A').
Errors: "Please enter a valid class number." / "Class # does not exist !" /
"Class is not active, not allow to send message."

Source: SST861.RPG lines 245-279.

### BR-007: School Authorisation Check for Non-Default Schools

**Rule:** If the class's school differs from the user's default school, SGM527
must authorise the user for it; otherwise "You are not authorised to send sms for
this class."

Source: SST861.RPG lines 280-293.

### BR-008: Cancel Date and Time Default From the Class Schedule

**Rule:** The schedule row covering the cancel date drives the display (day,
times, teacher). When the class changes, the cancel date defaults to the next
occurrence of the class meeting day on/after today and the cancel time to the
lesson start time. Fallback: teacher from the alternate schedule view when no
covering row exists.

Source: SST861.RPG lines 300-362, 1139-1172.

### BR-009: Resume Date and Time Default Only If the User Has Not Entered Them

**Rule:** The resume date defaults to the following occurrence of the class
meeting day and the resume time to the lesson start time, only if the user has
not entered a resume date (change 27/01/2011; the old unconditional defaulting
line is preserved as a comment).

Source: SST861.RPG lines 327-343 (line 333 commented), 1176-1225; header note.

### BR-010: Class Cancel Date Validation

**Rule:** Present, valid calendar date, within the allowed year range, on/after
today, between the class actual start and end dates, and present in the school
calendar (weekday determinable). Errors 05/06/(range text)/07/11/13.

Source: SST861.RPG lines 383-430, 432-468.

### BR-011: Class Cancel Time Validation

**Rule:** Present, 0000-2359 with minutes <= 59, later than the current time when
the cancel date is today, within the school operation hours for the weekday;
one-time confirmation prompt when day/time differs from the class schedule.
Errors 17/16/18 and prompt 19.

Source: SST861.RPG lines 470-504 (CHKOPN at 1077-1102), 507-515.

### BR-012: Class Resume Date and Time Validation

**Rule:** Resume date: present, valid, year range, on/after today, strictly after
the cancel date, within the class actual period, calendar existence (errors
21/22/(range text)/23/31/24/25). Resume time: present, 0000-2359 with minutes <=
59, later than the current time when the resume date is today, within operation
hours (errors 26/27/28/29); one-time confirmation prompt when it differs from the
schedule (prompt 30).

Source: SST861.RPG lines 519-650 (CHKNXT at 1106-1135), 653-661.

### BR-013: School Contact Resolution and Required Phone and Name

**Rule:** A single 'S'-type contact is auto-resolved; otherwise SST862 (Cmd03)
selects, and is re-invoked when the phone or name is still blank. Both phone
(error 10) and name (error 32) are mandatory before the message assembles.

Source: SST861.RPG lines 1043-1062, 365-374, 664-691.

### BR-014: Student Recipient Eligibility

**Rule:** Registrations from the class are included when not zero-length, not
ended before today, and starting on/before the cancel date (future start dates
skipped, change 25/08/2015). Students without a resolvable phone are listed but
not selectable.

Source: SST861.RPG lines 924-935, 972-990, 1023-1026.

### BR-015: Student Phone Must Be a Valid Mobile in the Expected Format

**Rule:** The student's own phone is used only if stored with the "+65" prefix
(stripped before use) and passing the CHKMBL mobile validation; otherwise the
student is not selectable via the own phone. Selectable students are pre-marked
'X'.

Source: SST861.RPG lines 976-1003.

### BR-016: Household Phone Fallback (Current Behaviour)

**Rule:** When the own phone fails, the first valid household contact phone
(SSTHHYL1, keyed by household number) is used, with the relationship (Father /
Mother / Guardian) shown as the phone source. Change 24/11/2022 moved the read
from the old household file (*STHHD) to SSTHHYL1; both the old file spec
(line 40) and the old chain (lines 1015-1017) are commented out, so *STHHD is
not opened at all.

Source: SST861.RPG lines 1011-1031, 1243-1285, 1289-1301; file specs lines 40-41;
commented lines 1015-1017.

### BR-017: Age-Based Routing to the Household Phone (Change 131224)

**Rule:** When the student's contact record (SSTMST) carries a birthdate, the age
is computed by SST509 from the birthdate and the system date. If the age is below
the household age limit (option record 8220; default 0 when the record is absent,
which makes the test never fire), the student's own phone is skipped and the
household phone lookup (GETHHY on SSTHHYL1) is applied directly, so the message
goes to the parent or guardian. Otherwise the own phone is attempted first
(BR-015) and the household fallback applies only when it is missing or invalid
(BR-016). This routing is active code introduced in the 13/12/2024 change
(header note "If age < household limit will send to Parent or guardian"): lines
968-971 have column 7 space (active) with change markers in columns 1-5 -- they
are not commented out; only lines 966-967 (descriptive comments) are comments.

Source: SST861.RPG lines 957-971 (SSTMST chain, SST509 age call, active age test
"AGE IFLT WAGEL -> SETON 61 -> GOTO HHYHP"), lines 163-165 (WAGEL loaded from
OPTIONS record 8220), and header change notes lines 18-20 (131224 TAYLH).

### BR-018: SMS Balance Quantity Must Cover the Recipient Count

**Rule:** The SMS balance quantity (option record 0183; zero when the record is
absent) must be at least the selectable student count; otherwise
"SMS bal qty is not sufficient for this class to send message."

Source: SST861.RPG lines 159-161, 760-764.

### BR-019: Students Must Be Selected With the Mark X

**Rule:** Sel marks are blank or 'X' only (error 12 otherwise, mark reset); at
least one selected row is required (error 09); an empty list raises error 04.

Source: SST861.RPG lines 820-857, 899-903.

### BR-020: Accept Writes Work Files and Hands Off to the SMS Sending Chain

**Rule:** On Accept, per selected student: one WRKLBL row (student number, name,
phone, class, school, teacher name, lesson start/end times) and one WRKFIL row
(student key, name, assembled message, raw template text). The program returns
'OK'; the controller then calls SST895 with the message header (source '1 ',
type 'SCH', source type 'C') and the school. SST895's internals are unable to
determine from source code.

Source: SST861.RPG lines 869-904, 149-153, 778; SST861CL.CLP lines 39-43.

### BR-021: Return Without Sending

**Rule:** Cmd01 aborts without sending: at stage 1 the program returns 'NK' and
the controller skips SST895; at stage 2 it returns to stage 1.

Source: SST861.RPG lines 223-226, 810; SST861CL.CLP line 41.

---

## 9. User Stories

Full user stories (same content as SST861-User-Stories.md).

### US-001 | Secure access to the teacher-MC SMS module

**As a** school administration user with an authorised school account, **I want
to** open the module only when my account is a registered school user with at
least the minimum access level, **so that** only authorised staff can send
class-cancellation SMS to students.

Acceptance criteria: SGM580 (type 'SCH', min level 1, program 'SST861') is called
before any screen; failure ends the program with no message; the school user
number and default school are passed in; a non-default class school requires
SGM527 authorisation.

### US-002 | Pick the class and see its schedule-based defaults

**As a** school administration user, **I want to** enter the cancelled class and
see its meeting day, lesson times, teacher, and pre-filled cancel/resume
date/time, **so that** routine details are not retyped.

Acceptance criteria: Cmd02 resolves via SGM602; class must exist and be active;
cancel date/time default to the next class-day occurrence at lesson start; resume
date/time default to the following occurrence only when not entered; header
details (school, course unit, actual dates, day, times, teacher) are displayed;
Cmd05 opens the class detail popup.

### US-003 | State the class cancel date and time

**As a** school administration user, **I want to** confirm or change the cancel
date and time, **so that** students are told exactly when the missed lesson
occurs.

Acceptance criteria: cancel date validated for presence, format, year range,
not-past, class period, and calendar existence; cancel time validated for range,
not-past-today, and operation hours; one-time confirmation prompt when
day/time differs from the schedule.

### US-004 | State the class resume date and time

**As a** school administration user, **I want to** confirm or change the resume
date and time, **so that** students know when the lesson resumes.

Acceptance criteria: resume date validated for presence, format, year range,
not-past, strictly after the cancel date, class period, and calendar existence;
resume time validated for range, not-past-today, and operation hours; one-time
confirmation prompt when it differs from the schedule.

### US-005 | Resolve the school SMS contact (name and phone shown in the message)

**As a** school administration user, **I want to** have the contact resolved
automatically when unique and selectable otherwise, **so that** the message
carries the right sender identity.

Acceptance criteria: a single 'S' contact is auto-used; Cmd03 opens SST862;
re-invocation when blank; errors 10 (phone) and 32 (name).

### US-006 | Review the message preview assembled from the fixed template

**As a** school administration user, **I want to** see the exact message that
will be sent, **so that** I can verify the content (I am responsible for the
contents per the screen notice).

Acceptance criteria: template 2 (hardcoded) must exist and be active; the preview
shows the assembled message with teacher name, cancel date/weekday/time, resume
date/time, contact name, and phone substituted; the logging notice is displayed.

### US-007 | Review the student list with resolved mobile phones

**As a** school administration user, **I want to** see the enrolled students at
the cancel date with the phone that will receive the SMS and its source, **so
that** I know who will be contacted.

Acceptance criteria: list from the class registrations (not ended, start on/
before the cancel date); rows show Sel, number, name, start/end dates, phone,
source; own phone only in the expected format and passing mobile validation;
household fallback with relationship shown; unresolvable students unselectable.

### US-008 | Select the students to be informed

**As a** school administration user, **I want to** mark recipients with "X" and
adjust the pre-selection, **so that** I control exactly who is contacted.

Acceptance criteria: selectable students pre-marked 'X'; only blank/'X' accepted;
empty list / no selection errors; selectable count must not exceed the SMS
balance; Cmd01 returns, Cmd03 opens class details.

### US-009 | Accept and hand the message to the SMS sending chain

**As a** school administration user, **I want to** press Cmd07 to hand the
selection and message to the sending program, **so that** students are informed.

Acceptance criteria: per selected student, WRKLBL and WRKFIL rows are written;
'OK' returned with the school number; the controller calls SST895; work members
released and deleted; SST895's send/logging internals are unable to determine
from source code.

### US-010 | Return without sending

**As a** school administration user, **I want to** press Cmd01 at any stage to
abort, **so that** no student is contacted.

Acceptance criteria: stage-1 Cmd01 returns 'NK' and the controller skips SST895;
stage-2 Cmd01 returns to stage 1.

---

## 9A. Embedded ERD (Business View)

Full ERD content (same as SST861-ERD.md).

### 9A.1 Entity Overview

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Class Master | SGMCLS | Class # | Existence, active status, school, course unit, actual start/end dates |
| Class Schedule | SGMCLJ (view SGMCLJL1) | Class # (+ period) | Meeting day, start/end times, teacher; drives the default cancel/resume dates |
| School Master | TBLSTR | School # | School name shown on the selection screen |
| Course Unit | SGMCCU | Course Unit # | Course unit name and description shown on the selection screen |
| Teacher Master | STCMSX | Teacher # | Teacher name substituted into the SMS |
| Student-Class Registration | SSTMTML2 | Class # (+ student) | Which students belong to the class and for which dates |
| Student Master | SSTMSX | Student # | Student name |
| Student Contact | SSTMST | Student # | Student phone and birthdate (age) |
| Household Contact | SSTHHYL1 | Household # | Fallback phone (father/mother/guardian) and relationship |
| SMS Template | MKTSMT | Template # | Template number 2 text and active status |
| SMS School Contact | MKTSTE | School # (+ contact) | School contact phone and the name appeared in the SMS |
| School Operation Hours | SGMOPN (period) / SGMOPD (daily) | School # (+ day) | Operation period and daily time windows used in validation |
| Calendar | INVCAL | Century + YYMMDD | Date-to-weekday lookup for cancel and resume dates |
| SMS Options | OPTIONE (0183) / OPTIONS (8220) | Option code | SMS balance quantity; household age limit (used in the age-based household routing, BR-017) |
| Selection Work List | WRKLBL (view WRKLBLL1) | per-session member | One row per selected student, handed to the SMS sender |
| Message Work File | WRKFIL | per-session member | Assembled message text per student, handed to the SMS sender |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD (Business View)**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_MASTER : "runs"
    CLASS_MASTER ||--o{ CLASS_SCHEDULE : "has meeting times"
    CLASS_MASTER }o--|| COURSE_UNIT : "teaches"
    CLASS_SCHEDULE }o--|| TEACHER_MASTER : "assigned to"
    CALENDAR ||--o{ CLASS_SCHEDULE : "covers dates of"
    CLASS_MASTER ||--o{ STUDENT_CLASS_REG : "enrols"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_REG : "belongs to"
    STUDENT_MASTER ||--o| STUDENT_CONTACT : "holds phone and birthdate"
    STUDENT_CONTACT ||--o{ HOUSEHOLD_CONTACT : "member of household"
    SCHOOL_MASTER ||--o{ SMS_SCHOOL_CONTACT : "provides"
    SCHOOL_MASTER ||--o{ SCHOOL_OPER_HOURS : "defines"
    CALENDAR ||--o{ SCHOOL_OPER_HOURS : "validates dates of"
    SMS_TEMPLATE ||--o{ SELECTION_WORK_LIST : "words the message for"
    SMS_SCHOOL_CONTACT ||--o{ MESSAGE_WORK_FILE : "name and phone in"
    STUDENT_CLASS_REG ||--o{ SELECTION_WORK_LIST : "source of"
    SELECTION_WORK_LIST ||--|| MESSAGE_WORK_FILE : "paired with"

    CLASS_MASTER {
        string ClassNumber
        string SchoolNumber
        string CourseUnitNumber
        string ClassStatus
        date ActualStartDate
        date ActualEndDate
    }
    CLASS_SCHEDULE {
        string ClassNumber
        date ScheduleStartDate
        date ScheduleEndDate
        string MeetingDayCode
        time LessonStartTime
        time LessonEndTime
        string TeacherNumber
    }
    STUDENT_CLASS_REG {
        string ClassNumber
        string StudentNumber
        date RegistrationStartDate
        date RegistrationEndDate
    }
    STUDENT_CONTACT {
        string StudentNumber
        string Phone
        date BirthDate
    }
    HOUSEHOLD_CONTACT {
        string HouseholdNumber
        string RelationshipType
        string Phone
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string TemplateText
        string Status
    }
    SMS_SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SCHOOL_OPER_HOURS {
        string SchoolNumber
        date PeriodStart
        date PeriodEnd
        string DayCode
        time WindowStart
        time WindowEnd
    }
    SELECTION_WORK_LIST {
        string StudentNumber
        string StudentName
        string Phone
        string ClassNumber
        string SchoolNumber
        string TeacherName
        time LessonStartTime
        time LessonEndTime
    }
    MESSAGE_WORK_FILE {
        string StudentNumber
        string StudentName
        string MessageText
        string TemplateText
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Class Master (SGMCLS)

Chained by class number; supplies status, school, course unit, and actual
start/end dates.

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | The class being cancelled |
| School # | numeric | School that runs the class |
| Course Unit # | numeric | Link to the course unit |
| Class Status | char | Must be 'A' (active) |
| Actual Start Date | date (YYYYMMDD) | Earliest allowed cancel/resume date |
| Actual End Date | date (YYYYMMDD) | Latest allowed cancel/resume date |

Source: SST861.RPG lines 261-299, 786-799.

#### 9A.3.2 Class Schedule (SGMCLJ; view SGMCLJL1)

Positioned by class number; the covering row supplies day, times, and teacher;
the view is the teacher fallback.

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | Link to the class |
| Schedule Start Date | date | Period of the schedule row |
| Schedule End Date | date | Period of the schedule row |
| Meeting Day Code | char | Weekday the class meets |
| Lesson Start Time | time (hhmm) | Default for cancel/resume times |
| Lesson End Time | time (hhmm) | Displayed |
| Teacher # | numeric | Link to the teacher master |

Source: SST861.RPG lines 300-362.

#### 9A.3.3 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The school key |
| School Name | char | Displayed on the selection screen |

Source: SST861.RPG lines 775-777.

#### 9A.3.4 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course Unit # | numeric | Link from the class master |
| Course Unit Name | char | Displayed |
| Course Unit Description | char | Displayed |

Source: SST861.RPG lines 783-785.

#### 9A.3.5 Teacher Master (STCMSX)

| Field | Type | Business meaning |
|---|---|---|
| Teacher # | numeric | From the schedule row |
| Teacher Name | char | Substituted into the message |

Source: SST861.RPG lines 345-346, 708-709.

#### 9A.3.6 Student-Class Registration (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| Class # | numeric | Link to the class |
| Student # | numeric | Link to the student |
| Registration Start Date | date (YYYYMMDD) | Must be on/before the cancel date |
| Registration End Date | date (YYYYMMDD) | Zero or future means ongoing |

Source: SST861.RPG lines 924-948.

#### 9A.3.7 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The student key |
| Student Name | char | Shown and stored in work files |

Source: SST861.RPG lines 954-956.

#### 9A.3.8 Student Contact (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The student key |
| Phone | char | Must start with "+65" for use |
| Birth Date | date | Age computed; if below the household age limit, forces the household phone routing (BR-017) |

Source: SST861.RPG lines 957-1003.

#### 9A.3.9 Household Contact (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| Household # | numeric | Link from the student record |
| Relationship Type | char | F / M / G |
| Phone | char | Must start with "+65" and pass validation |

Source: SST861.RPG lines 1243-1301. (The old household file *STHHD is not
opened -- its file spec (line 40) and its old read (lines 1015-1017) are both
commented out -- change 241122.)

#### 9A.3.10 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template # | numeric | Hardcoded to 2 |
| Template Text | char (256) | Split at characters 50 and 107 |
| Template Status | char | Must be 'A' |

Source: SST861.RPG lines 203-215, 89-94, 229-242.

#### 9A.3.11 SMS School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The class's school |
| Contact Type | char | 'S' = SMS contact |
| Contact Phone | char (20) | Given to students in the message |
| Contact Name | char (8) | The name that appears in the SMS |

Source: SST861.RPG lines 1043-1062, 365-374.

#### 9A.3.12 School Operation Hours (SGMOPN / SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| School # | numeric | The class's school |
| Period Start / End Date | date | Validity window of the daily times (zero end = open-ended) |
| Day Code | char | Weekday the window applies to |
| Window Start / End Time | time (hhmm) | Daily opening/closing |

Source: SST861.RPG lines 1077-1135.

#### 9A.3.13 Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century | numeric | Date key part 1 |
| YYMMDD | numeric | Date key part 2 |
| Day Code | char | Weekday of the date |
| Backup Date | date | Used by the next-occurrence scan |

Source: SST861.RPG lines 442-447, 1150-1165, 1188-1211.

#### 9A.3.14 SMS Options (OPTIONE / OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option Code | numeric | 0183 (SMS balance), 8220 (household age limit) |
| Value | numeric | Balance quantity / age limit (read as CTLQNV) |

Source: SST861.RPG lines 159-165, 967-971.

#### 9A.3.15 Selection Work List (WRKLBL; view WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student # | numeric | The selected student |
| Student Name | char | Display name |
| Phone | char | Resolved recipient phone |
| Class # | char | The cancelled class |
| School # | numeric | The class's school |
| Teacher Name | char | The class teacher |
| Lesson Start / End Time | time | From the class schedule |

Source: SST861.RPG lines 869-881.

#### 9A.3.16 Message Work File (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| Student # (key) | numeric | Pairs with the selection row |
| Student Name | char | Recipient name |
| Message Text | char (256) | The assembled SMS |
| Template Text | char (203) | Raw template 2 text; usage by the sender unable to determine from source code |

Source: SST861.RPG lines 883-893.

### 9A.4 Relationship Descriptions

- SCHOOL_MASTER runs CLASS_MASTER (1 to many): the class's school drives the
  per-school authority check.
- CLASS_MASTER has meeting times CLASS_SCHEDULE (1 to many): the row covering the
  cancel date is used for defaults.
- CLASS_SCHEDULE assigned to TEACHER_MASTER (many to 1): the teacher is named in
  the SMS.
- CALENDAR covers dates of CLASS_SCHEDULE (1 to many): the meeting day is a
  calendar weekday; defaults scan the calendar.
- CLASS_MASTER enrols STUDENT_CLASS_REG (1 to many): the recipient list is the
  registrations of the class starting on/before the cancel date and not ended.
- STUDENT_MASTER belongs to STUDENT_CLASS_REG (1 to many).
- STUDENT_MASTER holds phone and birthdate STUDENT_CONTACT (1 to 0..1): the own
  phone is the primary recipient number when valid.
- STUDENT_CONTACT member of household HOUSEHOLD_CONTACT (1 to many): fallback
  phone with the relationship shown.
- SCHOOL_MASTER provides SMS_SCHOOL_CONTACT (1 to many): one 'S' contact
  auto-resolved, otherwise selected.
- SCHOOL_MASTER defines SCHOOL_OPER_HOURS (1 to many): constrains both times.
- SMS_TEMPLATE words the message for SELECTION_WORK_LIST (1 to many): template 2
  is the single wording source.
- SMS_SCHOOL_CONTACT name and phone in MESSAGE_WORK_FILE (1 to many): substituted
  into the message text.
- STUDENT_CLASS_REG source of SELECTION_WORK_LIST (1 to many).
- SELECTION_WORK_LIST paired with MESSAGE_WORK_FILE (1 to 1 per student): both
  consumed by the SMS sending program.

### 9A.5 Key Design Notes

- **Read-mostly module with two work files:** all reference files are read-only;
  writes go only to the per-session work files; send and logging happen in SST895.
- **Per-session work-file isolation** via the MBRGET/ADDMBR/OVRDBF/ZAPMBR pattern.
- **Template-driven message:** the user never types the message body; fragment
  boundaries (characters 50 and 107) must be respected by the template content.
- **Schedule-driven defaulting** for both date/time pairs; resume defaults
  suppressed once entered (change 27/01/2011).
- **Two-tier phone resolution:** own mobile, then household contact; the
  age-based forced household routing applies from change 131224 (a student whose
  age is below the household age limit goes straight to the household contact;
  BR-017).
- **Deep validation** of both dates and times, plus one-time confirmation prompts
  for schedule mismatches.
- **Legacy file spec:** *STHHD is not opened -- both its file spec (line 40) and
  its old read (lines 1015-1017) are commented out (change 241122).

---

## 10. Validation Rules

The full validation catalogue (field, rule, error) is given in the Business Rules
Wiki section 6 and summarised here:

| Area | Rules enforced |
|---|---|
| Access | SGM580 school user, min level 1, program 'SST861' (silent exit); SGM527 per-school authority for non-default schools |
| Class | non-zero; exists in class master; status active |
| Cancel date | present; valid DDMMYYYY; allowed year range; on/after system date; within class actual start/end; exists in calendar |
| Cancel time | 0000-2359; minutes <= 59; later than current time when today; within school operation hours; schedule-mismatch one-time confirm |
| Resume date | present; valid DDMMYYYY; allowed year range; on/after system date; strictly after cancel date; within class actual start/end; exists in calendar |
| Resume time | 0000-2359; minutes <= 59; later than current time when today; within school operation hours; schedule-mismatch one-time confirm |
| Contact | phone resolved (auto unique or SST862); name resolved |
| Template | exists; active ('A') |
| Recipients | registrations not ended and starting on/before cancel date; phone in expected format; mobile validation; selectable count <= SMS balance; at least one selectable |
| Selection | Sel mark blank or 'X'; at least one 'X' |

---

## 11. Business Objects

| Business Object | Description | Backing data |
|---|---|---|
| Cancellation Notice (per class) | The class, cancel date/time, and resume date/time that form the subject of the SMS run | SGMCLS, SGMCLJ, user input |
| SMS Message | The template-2 text with teacher, cancel date/weekday/time, resume date/time, contact name, and phone substituted | MKTSMT + resolved values |
| School SMS Contact | The contact identity (name + phone) presented in the SMS | MKTSTE / SST862 result |
| Recipient Student | An enrolled student with a resolved mobile phone and phone source | SSTMTML2 + SSTMSX/SSTMST/SSTHHYL1 |
| Recipient Selection | The set of 'X'-marked recipients accepted for sending | WRKLBL rows |
| Message Dispatch | The pair of work-file rows (selection row + message row) handed to the sender | WRKLBL + WRKFIL rows |
| SMS Balance | The remaining send quantity limiting each run | OPTIONE record 0183 |
| Operation Window | The school opening period and daily time windows constraining the times | SGMOPN / SGMOPD |

---

## 12. Database Analysis

All files are used exactly as listed in section 9A.3 (entity definitions); each
file's role, key usage, and access mode (K = key-chained read-only, UF = update
work file, WS = work station display) is captured there and in Appendix A. The
work files WRKLBL and WRKFIL are the only files written by the screen program, and
they are overridden to per-session members created by the controller.

### 12.17 ERD Diagram

See Section 9A.2 -- the Figure 4 ERD (mermaid source) is embedded there and
referenced by the Diagram Files table; the same diagram serves as the database
view for this section.

---

## 13. Data Flow

1. **In from the controller:** user id, default school number, message header
   variables (by-reference: source '1 ', type 'SCH', source type 'C'), out school
   (returned), message text areas (returned), cancel code (returned).
2. **Read:** MENUCTL (titles), OPTIONE 0183 (balance), OPTIONS 8220 (age limit
   for the age-based household routing), MKTSMT 2 (template), SGMCLS (class),
   SGMCLJ/SGMCLJL1 (schedule),
   STCMSX (teacher), MKTSTE (contacts), SGMOPN/SGMOPD (operation hours), INVCAL
   (calendar), TBLSTR (school name), SGMCCU (course unit), SSTMTML2
   (registrations), SSTMSX (names), SSTMST (phones/ages), SSTHHYL1 (household
   phones).
3. **Call-out data:** SGM602 (class reference -> class number), SGM527 (user,
   school -> authorisation), SST862 (school -> phone + name), SGM601 (class
   number -> detail popup), DATE10/DAT507/SGM525/DAT506/DAT512/DAT513 (date
   conversions and checks), SST509 (birthdate, system date -> age), TBLF04
   (day-code -> name), GETALP (number -> alpha), CHKMBL (phone -> valid flag).
4. **Out (on Accept):** WRKLBL rows (student, name, phone, class, school, teacher
   name, lesson times); WRKFIL rows (student key, name, assembled message, raw
   template); returned school number and 'OK' code to the controller.
5. **Out from the controller:** message header + school to SST895 (send); work
   members deleted after the send.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- entry screen

| Field (business term) | Type | Behaviour |
|---|---|---|
| Message preview | 300-char text, 5 rows | Hidden until full validation; shows the assembled message plus the raw template |
| Class # | 8-digit numeric | Entered/updated by Cmd02 (search); drives all downstream defaults |
| Class Cancel Date | DDMMYYYY | Defaulted from the schedule; validated per BR-010; weekday shown beside it |
| Class Cancel Time | hhmm | Defaulted to the lesson start time; validated per BR-011 |
| School Contact# | 20-char phone | Resolved auto (unique contact) or via Cmd03 (SST862); required |
| Name Appeared in SMS | 8-char name | From the contact; required |
| Class Resume Date | DDMMYYYY | Defaulted to the following class-day occurrence unless entered; validated per BR-012; weekday shown |
| Class Resume Time | hhmm | Defaulted to the lesson start time unless entered; validated per BR-012 |
| Error line | 68 chars | One of the 32 catalogued messages |
| Command keys | -- | Cmd01 Return; Cmd02 Search Class #; Cmd03 School Contact# (enabled with class); Cmd05 View Class Detail (enabled with class); Cmd07 Accept |

Header: title "SST861", system date/time, menu control field, and the logging
notice ("Please be reminded that all SMS sent will be logged. You are responsible
for the message contents sent.").

### 14.2 SCRN2/SCRN3 -- student selection

| Field (business term) | Type | Behaviour |
|---|---|---|
| Class header | -- | Class number, school name, course unit name/description, actual start/end dates, meeting day, start/end times, teacher #/name |
| Message preview | 300-char text | The assembled message |
| Sel | 1-char | 'X' to select; CHECK(ER) on entry; unselectable rows dimmed |
| Student # | numeric | From the registration |
| Student Name | char | From the student master |
| Student Start Date | DDMMYYYY | Registration start |
| End Date | DDMMYYYY | Registration end |
| Mobile Phone | char | Resolved phone (own or household) |
| Phone From | 8-char | 'Student' or the relationship (Father/Mother/Guardian) |

Subfile: 8 rows displayed, page of 7. Command keys: Cmd01 Return (to entry),
Cmd03 Class Details (SGM601), Cmd07 Accept (enabled when the subfile has rows),
"Roll Keys to Page". Overlay SCRN4 carries the error line and the key row.

---

## 15. Reports

This module produces no printed reports. Its output is the SMS dispatch written to
the work files and consumed by the SMS sending program (SST895); any logging
listing produced downstream is unable to determine from source code.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Caller | Parameters (in -> out) | Purpose |
|---|---|---|---|
| SGM580 | SST861CL | user id, type 'SCH', min level 1, program 'SST861' -> school user no., default school, access level, cancel code | School user authority check |
| MBRGET | SST861CL | -> member name | Free work-file member name |
| ADDMBR | SST861CL | file, member name | Add member to WRKLBL / WRKFIL |
| ADDLFMBR | SST861CL | logical, file, member name | Add member to WRKLBLL1 |
| SST861 | SST861CL | user id, default school, msg header, out school, msg texts, cancel code | The screen program |
| SST895 | SST861CL | msg header (source, type, school, source type), msg texts | SMS sending (source not staged) |
| ZAPMBR | SST861CL | file, member name | Delete work members |
| SGM602 | SST861 | class reference -> class number | Class search (Cmd02) |
| SGM527 | SST861 | user id, school -> status flag | Per-school authority |
| SST862 | SST861 | school, flag -> phone (20), name (8) | School contact selection (Cmd03; source not staged) |
| SGM601 | SST861 | class number | Class detail popup (Cmd05 / Cmd03 stage 2) |
| DATE10 | SST861 | 0 -> DDMMYYYY system date | Date utility |
| DAT507 | SST861 | date, in/out format -> converted date | Format conversion (many calls) |
| SGM525 | SST861 | date (DMY) -> error flag | Date format validation |
| DAT506 | SST861 | date (DMY) -> error flag, error text | Year-range validation |
| DAT512 | SST861 | date -> century + YYMMDD (and rebuild) | Century split |
| DAT513 | SST861 | century, YYMMDD, weekday -> next occurrence | Next weekday occurrence (source not staged) |
| SST509 | SST861 | birthdate, system date -> age | Age computation |
| TBLF04 | SST861 | table 'SZDAYC', value -> description | Day-code to name |
| GETALP | SST861 (via subprogram) | number -> alpha string | Numeric to alphabetic |
| CHKMBL | SST861 | phone -> valid flag | Mobile validation (source not staged) |

### 16.2 Display Files

| Display file | Member | Formats | Use |
|---|---|---|---|
| SST861FMCF (opened name) | SST861FM | SCRN1, SCRN2, SCRN3, SCRN4 | Entry, selection, subfile row, overlay |

No printer files are used by this module.

---

## 17. Error Handling

- **Screen-level:** a 32-entry error message table (source lines 1302-1340) feeds
  the error line (MSGLOC 24) on SCRN1/SCRN4. Every failed validation sets the
  message and returns to the relevant screen loop; no abnormal end is raised from
  validation. The full catalogue with triggers is in the Business Rules Wiki
  section 10.
- **Controller-level:** an SGM580 failure or a 'NK' return from the screen
  program simply skips the send and proceeds to cleanup (DLTOVR + ZAPMBR); there
  is no user-visible error in either case.
- **Work-file cleanup:** cleanup runs on the normal path after the send call;
  whether work members are cleaned up on an abnormal interrupt (e.g. system
  cancel between ADDMBR and ZAPMBR) is handled, if at all, by the utility
  programs' own retry logic -- unable to determine from source code for this
  module.
- **Notable message reuse:** the missing-template condition displays message 01
  ("You are not authorised to send sms for this class.") -- see Technical
  Observations.

---

## 18. Security

- Entry is gated by SGM580 (school user, program type 'SCH', minimum access level
  1, program name 'SST861'); failure is a silent exit.
- Per-school authority: SGM527 when the class's school differs from the user's
  default school.
- Data isolation: per-session work-file members (MBRGET/ADDMBR/ADDLFMBR/OVRDBF,
  ZAPMBR at the end) keep each user's selection and message rows private.
- Accountability: the screen warns that all SMS sent will be logged and that the
  user is responsible for the message contents; the logging mechanism itself
  resides in the sending chain (SST895, source not staged).
- No group-profile check (GETUSR) is used; no authorisation of individual students
  or teachers is performed beyond the school-level checks.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S610 To Inform Teacher On MC] --> C[SST861CL controller]
    C --> A[SGM580 school user check]
    C --> MG[MBRGET member name]
    C --> AM[ADDMBR x2 work members]
    C --> AL[ADDLFMBR logical member]
    C --> P[SST861 screen program]
    C --> S895[SST895 SMS send, source not staged]
    C --> Z[ZAPMBR x3 cleanup]
    P --> S602[SGM602 class search]
    P --> S527[SGM527 school authority]
    P --> S862[SST862 contact selection, source not staged]
    P --> S601[SGM601 class detail popup]
    P --> D10[DATE10]
    P --> D507[DAT507]
    P --> S525[SGM525 date format check]
    P --> D506[DAT506 year range check]
    P --> D512[DAT512 century split]
    P --> D513[DAT513 next weekday, source not staged]
    P --> S509[SST509 age]
    P --> T4[TBLF04 day name table]
    P --> GA[GETALP numeric to alpha]
    P --> CM[CHKMBL mobile check, source not staged]
```

| Level | Program | Called by |
|---|---|---|
| 0 | (menu) | user |
| 1 | SST861CL | menu |
| 2 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST861, SST895, ZAPMBR | SST861CL |
| 3 | SGM602, SGM527, SST862, SGM601, DATE10, DAT507, SGM525, DAT506, DAT512, DAT513, SST509, TBLF04, GETALP, CHKMBL | SST861 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu, option S610] --> CLP[SST861CL controller]
    CLP --> AUTH[SGM580 school user check]
    CLP --> MBR[MBRGET / ADDMBR / ADDLFMBR member setup]
    CLP --> RPG[SST861 screen program]
    CLP --> SND[SST895 SMS sending, source not staged]
    CLP --> ZAP[ZAPMBR member cleanup]
    RPG --> DSPF[SST861FM display, SCRN1 to SCRN4]
    RPG --> SEAR[SGM602 class search]
    RPG --> VCLS[SGM601 class detail popup]
    RPG --> AUTH2[SGM527 school authority]
    RPG --> CONT[SST862 contact selection, source not staged]
    RPG --> DATEU[DATE10 / DAT507 / SGM525 / DAT506 / DAT512 date utilities]
    RPG --> NEXT[DAT513 next weekday, source not staged]
    RPG --> AGE[SST509 age]
    RPG --> TBLU[TBLF04 / GETALP table utilities]
    RPG --> MOB[CHKMBL mobile validator, source not staged]
    RPG --> DB[SGMCLS, SGMCLJ, TBLSTR, SGMCCU, STCMSX, SSTMTML2, SSTMSX, SSTMST, SSTHHYL1, MKTSMT, MKTSTE, SGMOPN, SGMOPD, INVCAL, OPTIONE, OPTIONS, MENUCTL]
    RPG --> WK[WRKLBL, WRKLBLL1, WRKFIL work files]
    SND --> WK
```

---

## 21. Logical Architecture

- **Presentation:** OPM display-file screens (two logical stages: entry and
  selection) driven by command keys and per-pass validation; message preview is a
  read-only assembled text.
- **Application logic:** a single monolithic screen program; the recipient build
  (LDSFLE), phone resolution (GETPHN/GETHHY/GETTYP), operation-hours checks
  (CHKOPN/CHKNXT), and date defaulting (GETCDT/NXTLES) are subroutines; all
  external behaviour is via program calls.
- **Data:** reference masters read-only; two transient work files as the
  integration surface with the sending program; per-session member isolation.
- **Integration:** the CL controller is the integration point -- it owns
  authentication, work-file lifecycle, and the hand-off to SST895. The module
  itself never sends anything; it only prepares the dispatch.

---

## 22. Diagram Index

| Figure | Title | Section | File (to be rendered separately) |
|---|---|---|---|
| Figure 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD (Business View) | 9A.2 / 12.17 | diagrams/fig4_erd.jpg |

---

## 23. Technical Observations

### 23.1 Code Complexity

- The RPG is 1340 lines with a long linear main section (lines 138-907) and nine
  subroutines; the cancel-date and resume-date validation blocks are near
  duplicates (about 150 lines each). The main loop mixes input, validation,
  defaulting, message assembly, and list build in one flow, which makes the
  schedule-mismatch prompt (a per-session once-only confirmation) and the
  template re-check easy to miss.
- The controller is a standard 50-line CL wrapper; its only branching is the
  two 'OK' checks.

### 23.2 Notable Patterns

- **Copy-adapt provenance:** the header states "copy from SST875"; the error-
  table text (e.g. "replacement time" wording in a cancel/resume context) and the
  message-1 reuse for missing template are artifacts of that adaptation.
- **Per-session work-file members** (MBRGET/ADDMBR/ADDLFMBR/OVRDBF/ZAPMBR) --
  the house pattern for handing a selected list to a separate sending program.
- **Template fragment substitution:** fixed cut points (characters 50 and 107) in
  a 256-character template, with named sub-fields for every dynamic value.
- **Option-record configuration:** SMS balance (0183) and household age limit
  (8220) are read from option records with hardcoded codes and values defaulted
  when the records are absent.
- **Silent security failure:** an auth failure produces no user feedback.

### 23.3 Missing Documentation

- SST895 (sender), SST862 (contact selection), CHKMBL (mobile validator), and
  DAT513 (next weekday occurrence) are not staged; their behaviour is documented
  only at the interface level here.
- Physical DDS for the reference files and the work files is not staged; field
  lists in this document are reconstructed from program usage.
- The meaning of the message header values ('1 ', 'SCH', 'C') is inferred from
  the initialisation comments in the source ("By Class#", "Frm School",
  "C=Student"); the consuming side (SST895) cannot be checked.

### 23.4 Commented-out / removed code

- Line 333: "Z-ADD SCJSTI RETIME" -- the old unconditional resume-time default,
  superseded by the 27/01/2011 "do not default if user input" logic.
- Lines 968-971: NOT commented out -- the active age-based household routing
  added in change 131224 (column 7 space; change markers in columns 1-5); see
  BR-017. (Audit correction: previously misread as removed dead code.)
- Lines 1015-1017: the old *STHHD household chain, replaced by the SSTHHYL1 read
  in change 241122 (genuine comments, column 7 '*'). The *STHHD file spec at
  line 40 is also commented out (column 7 '*'), so the file is not opened.
- Lines 1023-1026: NOT commented out -- an active IF: when no phone (own or
  household) was resolved, the row's Sel mark is set blank and the row becomes
  unselectable. (Audit correction: previously misread as dead code.)
- Lines 129-130 vs 125/131: the earlier TMSG41/TSCHM layout is superseded by the
  MSGTEL/TSCHM positions added in change 13124.
- Line 1193: "GOTO DONE" and line 1196: an alternative condition inside NXTLES,
  preserved as comments from an earlier scan strategy.
- Line 1300: NOT commented out -- the active ENDIF closing the 'G' (guardian)
  relationship branch in GETTYP (column 7 space, change marker in columns 1-5).
  (Audit correction: previously misread as a comment.)
- Message 15 ("Replacement time must not be blank.") is defined but not
  referenced by the current code (the blank cancel-time check raises message 17).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Mark | Note |
|---|---|---|---|
| SST861FMCF (display, member SST861FM) | WS | Available (staged) | This module's screens |
| MENUCTL | K | Available (CTLSRC) | Titles / control text |
| OPTIONE | K | Not found (DDS) | Record 0183 SMS balance; file definition not staged |
| OPTIONS | K | Not found (DDS) | Record 8220 household age limit; file definition not staged |
| TBLSTR | K | Available (staged PF) | School master |
| INVCAL | K | Not found (DDS) | Calendar |
| SGMOPN / SGMOPD | K | Not found (DDS) | Operation period / daily times |
| SGMCLS | K | Not found (DDS) | Class master |
| SGMCLJ / SGMCLJL1 | K | Not found (DDS) | Class schedule / view |
| SGMCCU | K | Not found (DDS) | Course unit |
| STCMSX | K | Not found (DDS) | Teacher master |
| SSTMTML2 | K | Not found (DDS) | Student-class registration |
| SSTMSX | K | Not found (DDS) | Student master |
| SSTMST | K | Not found (DDS) | Student contact |
| *STHHD | -- | Not found (DDS) | Old household file (file spec and read both commented out; not opened) |
| SSTHHYL1 | K | Not found (DDS) | Household contacts |
| MKTSMT | K | Not found (DDS) | SMS template |
| MKTSTE | K | Not found (DDS) | SMS school contacts |
| WRKLBL / WRKLBLL1 | UF | Not found (DDS) | Per-session selection work file |
| WRKFIL | UF | Not found (DDS) | Per-session message work file |

### A.2 Programs

| Program | Mark | Where staged / confirmed |
|---|---|---|
| SST861CL / SST861 | Available | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC |
| SGM580 | Available | SCSRC (also _SUBPROGRAMS) |
| MBRGET | Available (CTLSRC) | _SUBPROGRAMS |
| ADDMBR | Available (CTLSRC) | _SUBPROGRAMS |
| ADDLFMBR | Available (CTLSRC) | _SUBPROGRAMS |
| ZAPMBR | Available (CTLSRC) | _SUBPROGRAMS |
| SST895 | Not found | Searched staging -- absent |
| SGM602 | Available | 01_SOURCE_FILE\SGM602_Class_Master_Enquiry |
| SGM527 | Available | _SUBPROGRAMS |
| SST862 | Not found | Searched staging -- absent |
| SGM601 | Available | _SUBPROGRAMS |
| DATE10 | Available (CTLSRC) | _SUBPROGRAMS |
| DAT507 | Available (CTLSRC) | _SUBPROGRAMS |
| SGM525 | Available | _SUBPROGRAMS |
| DAT506 | Available (CTLSRC) | _SUBPROGRAMS |
| DAT512 | Available (CTLSRC) | _SUBPROGRAMS |
| DAT513 | Not found | Searched staging -- absent |
| SST509 | Available | _SUBPROGRAMS |
| TBLF04 | Available | _SUBPROGRAMS |
| GETALP | Available (MMSRC) | _SUBPROGRAMS |
| CHKMBL | Not found | Searched staging -- absent |

### A.3 Display Files

| Display file | Mark |
|---|---|
| SST861FM (opened as SST861FMCF) | Available (staged) |

### A.4 Printer Files

None used by this module.

### A.5 Summary

- Staged and analysed: 3 files of the module (CLP, RPG, DSPF).
- Available callees: 16 programs (SGM580, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR,
  SGM602, SGM527, SGM601, DATE10, DAT507, SGM525, DAT506, DAT512, SST509, TBLF04,
  GETALP) -- see table A.2.
- Not found: SST895, SST862, DAT513, CHKMBL (behaviour documented at interface
  level only; "Unable to determine from source code." where required).
- File definitions (DDS) not staged for the reference/work files; field lists are
  reconstructed from program usage.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST861CL.CLP | 50 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861CL.CLP |
| SST861.RPG | 1340 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861.RPG |
| SST861FM.DSPF | 236 | 01_SOURCE_FILE\SST861CL_To_Inform_Teacher_On_MC\SST861FM.DSPF |

Full text is in the staged source folder; line references throughout this
document point to those staged files.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 functional specification for S610 To Inform Teacher On MC (SST861); generated from staged source only (no live AS400 access); diagrams as mermaid source blocks to be rendered separately |

---

## Appendix D: Program Call Matrix

### D.1 SST861CL.CLP

| Target | Purpose | Staged |
|---|---|---|
| SGM580 | School user authority check (type 'SCH', min 1, 'SST861') | Available |
| MBRGET | Free member name | Available (CTLSRC) |
| ADDMBR (x2) | Add members to WRKLBL / WRKFIL | Available (CTLSRC) |
| ADDLFMBR | Add member to WRKLBLL1 | Available (CTLSRC) |
| SST861 | The screen program | Available (this folder) |
| SST895 | SMS send | Not found |
| ZAPMBR (x3) | Delete work members | Available (CTLSRC) |

### D.2 SST861.RPG

| Target | Purpose | Staged |
|---|---|---|
| SGM602 | Class reference -> class number (Cmd02) | Available |
| SGM527 | Per-school authority check | Available |
| SST862 | School contact selection (Cmd03 / auto) | Not found |
| SGM601 | Class detail popup | Available |
| DATE10 | System date DMY | Available (CTLSRC) |
| DAT507 | Date format conversion (many calls) | Available (CTLSRC) |
| SGM525 | Date format validation | Available |
| DAT506 | Year-range validation | Available (CTLSRC) |
| DAT512 | Century/YYMMDD split and rebuild | Available (CTLSRC) |
| DAT513 | Next weekday occurrence (GETCDT) | Not found |
| SST509 | Student age | Available |
| TBLF04 | Day-code -> name (table SZDAYC) | Available |
| GETALP | Numeric -> alpha (subprogram) | Available (MMSRC) |
| CHKMBL | Mobile phone validation | Not found |
