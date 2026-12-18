# Exam Schedule Details Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Schedule Details Enquiry module (SXM541CL/SXM541) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a single-record enquiry screen ("Examination Schedule Enquiry" on screen).
The user enters (or searches for) an Examination Schedule Batch number; the module then
loads the batch header and displays its full detail: centre and date, studio, exam code
and name, schedule start/end times, tea break and lunch times, batch status (with a
resolved description), up to three examiner lines (number, type, resolved name), and the
creation/update audit trail. Cmd02 opens the Exam Schedule Batch search popup (SXM558)
to pick the batch; Cmd09 launches the Create New Exam Schedule program (SXM544);
Roll-Up/Roll-Down step the batch number forward/backward through the schedule batch
file with wrap-around.

**DDS screen references:** SCRN1 (single control record -- batch number input, all
detail fields, error line, command-key labels) -- confirmed from local read of
01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541FM.DSPF.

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

The Exam Schedule Details Enquiry module shows the complete detail of one Examination
Schedule Batch. The screen is a single form (no list): the user keys an 8-digit
Examination Batch number (or searches for one with Cmd02) and the batch header record
drives the whole display.

Displayed content: the centre (number and short name, or the literal text 'Licencee'
when the centre code is not found in the centre table), the schedule date (converted to
day/month/year), the exam studio number, the exam code and exam name (resolved from the
Exam Master), the schedule start and end times, tea break 1 start/end, lunch start/end,
and tea break 2 start/end times, the batch status character with its description
(resolved through the shared field-description table), three examiner lines (examiner
number, examiner type character, and the examiner name -- resolved either from the
teacher/examiner master for internal staff or via the shared name-lookup utility for
external examiners), and the creation/update audit trail (user id, resolved user name,
date, and time for both create and update).

Module actions:

- **Cmd01 (Return):** exit.
- **Cmd02 (Srch Schedule Batch):** zero the batch number and open the Exam Schedule
  Batch search popup (SXM558); the popup returns the chosen batch number.
- **Cmd09 (New Schedule):** launch Create New Exam Schedule (SXM544) with the incoming
  school/centre parameter and the current batch number.
- **Roll-Up / Roll-Down:** step the batch number to the next / previous record in the
  schedule batch file, wrapping from end-of-file back to the first record and from
  before-start back to the last record.
- **Cmd07 (Accept to View Detl):** the screen labels this key and the program contains a
  "Display Only" branch that calls the schedule view program SXM542 with option '2'
  (view); the condition under which this branch is reached is not provable from the
  staged source (see BR-012).

The module performs no writes to any database file. Authentication is enforced by the
controller: SXM541CL calls the shared school-user authority check SGM580 (program id
'SXM541', minimum level 1) and exits if the check does not return 'OK'.

| Property | Value |
|---|---|
| Module Name | Exam Schedule Details Enquiry |
| Primary Program | SXM541 |
| Controller | SXM541CL |
| Screen File | SXM541FM (record format SCRN1) |
| Primary Database File | SXMSDH -- Examination Schedule Batch Header (keyed logical) |
| Related Files | TBLSTR (centre table), SGMEXM (exam master), SXMENR (examiner register), SXMTCH (teacher/examiner master), STCMST (staff master), SCHUSR (school user names), TBLFLD (field descriptions), MENUCTL (system control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs a
school-user authority check before launching the module.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Schedule Details Enquiry |
| 3 | Select the option; SXM541CL runs |
| 4 | SXM541CL retrieves the running user profile and calls SGM580 (school user authority check, program 'SXM541', minimum level 1) |
| 5 | If the check does not return 'OK', the controller ends without launching the module |
| 6 | Otherwise SXM541 is called with the incoming 5-digit parameter (school/centre number); the enquiry screen opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM541-User-Stories.md.

- **US-001:** Reach the module through the menu with authority check
- **US-002:** Enquire a schedule batch by batch number
- **US-003:** Search for a schedule batch with the batch search popup (Cmd02)
- **US-004:** Step through batches with Roll-Up / Roll-Down
- **US-005:** Read the resolved detail (centre, exam, times, status, examiners, audit trail)
- **US-006:** Launch Create New Exam Schedule from the enquiry (Cmd09)
- **US-007:** Exit the enquiry (Cmd01)

---

## 4. Business Rules

### BR-001: The Controller Enforces a School-User Authority Check

**Rule:** SXM541CL retrieves the current user profile, then calls the shared authority
program SGM580 with the school user group ('SCH'), the user profile, minimum level 1,
and program name 'SXM541'. If the check does not return the 'OK' result code, the
controller ends immediately and the module never opens.

**Business Impact:** Only education users with at least the minimum level for program
'SXM541' can reach the schedule enquiry.

Source: SXM541CL.CLP lines 20-23 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD ...); IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))).

---

### BR-002: A Batch Number Is Required Before Details Can Load

**Rule:** After every screen interaction the module checks the Examination Batch number.
If it is zero (blank), the module raises error message '01' ("Examination Schedule
Batch# cannot be blank !") on the red error line and redisplays the screen. No detail
lookup is attempted.

Source: SXM541.RPG lines 118-122 (ES# IFEQ 0 -> ERROR = ERR,1; SETON 21; GOTO START) and O-spec line 415 (ERR table entry 01).

---

### BR-003: A Non-Existent Batch Number Raises Error Message '02'

**Rule:** When the batch number is entered, the module chains the Examination Schedule
Batch Header file (SXMSDH) by that number. If no record exists, every display field is
cleared and error message '02' ("Examination Schedule Batch# not exist, please
check!") is shown on the red error line; the screen redisplays.

Source: SXM541.RPG lines 151-152 (ES# CHAIN SXMSDH 91), 358-408 (91-not-found branch: blank all fields, ERROR = ERR,2, SETON 21, GOTO START) and O-spec line 416 (ERR table entry 02).

---

### BR-004: Cmd02 Opens the Schedule Batch Search Popup

**Rule:** Pressing Cmd02 zeroes the batch number and calls SXM558 (Exam Schedule Batch
Enquiry / batch search popup) with the batch-number field. After the popup returns, the
module proceeds with the (now possibly filled) batch number -- a selected batch loads
its details through the normal path; a still-blank number raises error '01' (BR-002).

Source: SXM541.RPG lines 74-81 (KB block: Z-ADD *ZERO ES#; CALL 'SXM558' PARM ES#) and SXM558 staged folder (same batch, module S452).

---

### BR-005: Roll-Up / Roll-Down Step the Batch Number with Wrap-Around

**Rule:** Roll-Up (indicator 88) positions the batch file at the current batch number,
reads the next header record, and sets the batch number to that record's batch number;
if the read hits end-of-file the batch number is reset to zero. Roll-Down (indicator 89)
reads the previous header record, and if the read hits the start of file the batch
number is set to the highest value and the file is repositioned at the end before reading
the last record (wrap-around to the last batch). Either key then reloads the screen from
START.

Source: SXM541.RPG lines 94-103 (88 roll-up block: READ SXMSDH; on 55 ES# = 0; else SETLL by ES#, READ, ES# = SXSBCH, GOTO START) and lines 105-114 (89 roll-down block: READP; on 55 ES# = *HIVAL, SETGT, READP, ES# = SXSBCH, GOTO START).

---

### BR-006: Centre Display Falls Back to the Literal Text 'Licencee'

**Rule:** The centre number comes from the batch header. The centre table (TBLSTR) is
chained by that number: when found, the centre short name is displayed; when NOT found,
the centre name field shows the literal text 'Licencee' instead. This fallback was added
by the 15-Mar-2011 modification noted in the program header.

Source: SXM541.RPG lines 153-158 (STRNO = SXSSTR; CHAIN TBLSTR 92; found -> CTRNAM = STSHRT; not found -> CTRNAM = 'Licencee') and header comment lines 17-19.

---

### BR-007: Exam Code and Name Are Resolved Best-Effort from the Exam Master

**Rule:** The exam number from the batch header chains the Exam Master (SGMEXM): when
found, the exam short code and exam name are displayed; when not found, both fields are
blanked -- no error is raised.

Source: SXM541.RPG lines 168, 170-179 (EXMNUM = SXEXMN; CHAIN SGMEXM 84; found -> EXAM = SXMSNM, EXMDSC = SXMNAM; 84 -> blanks).

---

### BR-008: The Batch Status Description Comes from the Shared Field-Description Table

**Rule:** The batch header carries a 1-character status code. The module looks it up in
the shared field-description table TBLFLD using the field identifier 'SXSSTS' together
with the status character: when a description is found it is displayed next to the
status code; when not found the description field is blank. No error is raised.

Source: SXM541.RPG lines 189-204 (SCHSTS moved from header; key 'SXSSTS' + status; CHAIN TBLFLD 99; found -> STSDSC = TBLDSC; 99 -> blank).

---

### BR-009: Each of the Three Examiner Lines Resolves Number, Type, and Name

**Rule:** The batch header carries up to three examiner references (numbers
SXEEM1/SXEEM2/SXEEM3). For each:

- The examiner register (SXMENR) is chained by the number: when found, the examiner
  number and type character are displayed; when not found, the number is zeroed and the
  type is blanked.
- If the type character is '0' (external examiner): the teacher/examiner master (SXMTCH)
  is chained by the number and, when found, the shared name-lookup utility SST508 is
  called with the first/last/other name fields to build the displayed name (40 chars).
- Otherwise (internal staff): the staff master (STCMST) is chained by the number and,
  when found, SST508 is called with the staff name fields.
- A missing master record leaves the examiner name blank -- no error.

Source: SXM541.RPG lines 206-245 (examiner 1), 247-286 (examiner 2), 288-327 (examiner 3): CHAIN SXMENR 93; EXMNT = '0' -> CHAIN SXMTCH 98 + CALL SST508; ELSE -> CHAIN STCMST 97 + CALL SST508; 98/97 -> blank name.

---

### BR-010: Creation and Update Audit Trail Is Displayed with Resolved User Names

**Rule:** The batch header's create user id, create date, and create time are displayed,
as are the update user id, update date, and update time. The create date and update date
are converted from year-month-day to day/month/year by the shared utility DAT507. The
user names behind the two user ids are resolved by chaining the school user file
(SCHUSR); a missing user record leaves the name blank.

Source: SXM541.RPG lines 329-355 (creator/updater fields moved to display fields; DAT507 YMD -> DMY for both dates; CHAIN SCHUSR by create id -> CRENAM = SCHNAM; CHAIN SCHUSR by update id -> UPDNAM = SCHNAM; 88/89 -> blanks).

---

### BR-011: Cmd09 Launches Create New Exam Schedule

**Rule:** Pressing Cmd09 sets the internal add-flag to 'A' and calls SXM544 (Create New
Exam Schedule) with the module's incoming 5-digit parameter and the current batch
number. After that program returns, normal screen processing resumes.

Source: SXM541.RPG lines 84-92 (KI block: MOVEL 'A' ADDFLG; CALL 'SXM544' PARM INNUMB PARM ES#) and DSPF row 23 ('Cmd 09 = New Schedule').

---

### BR-012: The Cmd07 "Display Only" Branch Exists but Its Entry Condition Is Not Provable

**Rule:** The screen declares Cmd07 with the label 'Cmd 07 = Accept to View Detl', and
the program contains a "Display Only" branch (TAG02) that sets option '2' and calls the
schedule view program SXM542 with the batch number, runtime, from/to dates, base number,
and exam-type parameters, then returns to the screen. However, in the staged source the
branch is reached only by falling through a test on indicator KG, and no statement in
SXM541 ever sets KG. The condition that actually gates this branch: Unable to determine
from source code. SXM542 itself is not staged, so its behaviour cannot be documented
either.

Source: SXM541.RPG lines 126-142 (NKG GOTO START; TAG02: MOVEL '2' OPT; CALL 'SXM542' PARM ES# PARM RTIME PARM FRDTE PARM TODTE PARM BASE# PARM OPT PARM ETYPE; GOTO START); grep of the staged source finds no SETON/other statement setting KG.

---

### BR-013: The Module Is Read-Only

**Rule:** Every database file is opened input-only. The module writes, updates, and
deletes nothing -- it is a pure enquiry screen whose only "actions" are launching other
programs (SXM558 search, SXM544 create, SXM542 view).

Source: SXM541.RPG F-specs lines 21-32 (all file specifications end with IF = input
only; the work-station file SXM541FM is the only output device).

---

### BR-014: Two File Definitions Are Declared but Commented Out

**Rule:** The staged source contains two commented-out file declarations (XMEAP and
XMSDD, both keyed input files). They have no effect on behaviour; they are noted here so
migration analysts do not mistake them for live dependencies.

Source: SXM541.RPG lines 25 and 28 (F-spec lines beginning with a comment star in column 7: F*XMEAP, F*XMSDD).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu] --> B[SXM541CL: retrieve user, call SGM580 authority check]
    B --> C{Result OK?}
    C -- no --> D[Controller ends, module never opens]
    C -- yes --> E[Call SXM541 with incoming 5-digit parameter]
    E --> F[Init: header text, screen date, clear batch number and error line]
    F --> G[SCRN1: Examination Schedule Enquiry screen]
    G --> H{User action}
    H -- Cmd01 --> I[End]
    H -- Cmd02 --> J[Zero batch number, call SXM558 batch search popup] --> K
    H -- Cmd09 --> L[Call SXM544 Create New Exam Schedule] --> K
    H -- Roll-Up --> M[Next batch in SXMSDH, wrap not allowed: blank at end of file] --> K
    H -- Roll-Down --> N[Previous batch in SXMSDH, wrap to last record at start] --> K
    H -- Cmd07 labelled Accept to View Detl --> O[Display-only branch calls SXM542 view with option 2 -- entry condition not provable from staged source]
    K{Batch number zero?} -- yes --> P[Error 01: Batch number cannot be blank, redisplay] --> G
    K -- no --> Q[Chain SXMSDH by batch number]
    Q -- not found --> R[Clear all fields, error 02: Batch not exist, redisplay] --> G
    Q -- found --> S[Resolve centre, date, studio, exam name, times, status description, three examiner names, audit trail]
    S --> T[Redisplay screen with full detail] --> G
```

Narrative:

1. The menu launches SXM541CL, which authority-checks the user through SGM580 and then
   calls SXM541.
2. The program reads the system header text and screen date, clears the batch number and
   error line, and displays the enquiry screen.
3. The user keys a batch number, searches with Cmd02, or steps with Roll-Up / Roll-Down.
4. A non-zero batch number chains the schedule batch header; a found record fills every
   display field (with best-effort lookups for centre name, exam name, status
   description, examiner names, and user names); a missing record shows error '02'.
5. Cmd01 ends; Cmd09 launches the create-schedule program; the Cmd07 display-only branch
   calls SXM542 but its entry condition is not provable from the staged source (BR-012).

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Examination Batch number | Must not be blank/zero after any interaction | Error line shows "Examination Schedule Batch# cannot be blank !"; screen redisplays; no lookup attempted |
| ERR-02 | SCRN1 | Examination Batch number vs SXMSDH | Batch header record must exist for the entered number | Error line shows "Examination Schedule Batch# not exist, please check!"; all detail fields cleared; screen redisplays |

No other validation is performed. Lookups (centre, exam, examiner masters, status
description, user names) are best-effort: a missing reference simply leaves the
corresponding display field blank or applies the 'Licencee' fallback (BR-006).

---

## 7. Data Entities

### Examination Schedule Batch Header (SXMSDH)

**Purpose:** The central data store: one record per examination schedule batch, keyed by
batch number. Read-only in this module. Fields provable from this module's source:
batch number (SXSBCH), centre/store number (SXSSTR), schedule date (SXSDTE), studio
number (SXSSTD), exam number (SXEXMN), schedule start time (SXSSTS), schedule end time
(SXSETI), tea break 1 start/end (SXEB1S/SXEB1E), lunch start/end (SXELCS/SXELCE), tea
break 2 start/end (SXEB2S/SXEB2E), batch status character (moved to SCHSTS -- see
Technical Observations), up to three examiner numbers (SXEEM1/SXEEM2/SXEEM3), and the
create/update audit fields. Full physical layout: Unable to determine from source code
(SXMSDH file source is not staged).

### Centre Table (TBLSTR)

**Purpose:** Store/centre register. Read-only; chained by centre number to resolve the
centre short name. Provable fields: store short name (STSHRT). Full layout: Unable to
determine from source code beyond this usage (staged at
01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf).

### Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only; chained by exam number to resolve exam short
code (SXMSNM) and exam name (SXMNAM). Full layout: Unable to determine from source code.

### Examiner Register (SXMENR)

**Purpose:** Examiner reference file. Read-only; chained by examiner number to resolve
the examiner number (SXRTNU) and examiner type character (SXETTY). Full layout: Unable
to determine from source code.

### Teacher/Examiner Master (SXMTCH) and Staff Master (STCMST)

**Purpose:** Name sources for examiners. SXMTCH holds external examiner names
(SXFNAM/SXLNAM/SXONAM); STCMST holds internal staff names (STFNAM/STLNAM/STONAM). Both
read-only, chained by number; names assembled by the shared utility SST508. Full
layouts: Unable to determine from source code.

### School User File (SCHUSR)

**Purpose:** User-name directory. Read-only; chained by user id to resolve the display
name (SCHNAM) for the create/update audit trail. Staged at
01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### Field Description Table (TBLFLD)

**Purpose:** Shared field-description table. Read-only; chained by field identifier
('SXSSTS') plus value to resolve the status description (TBLDSC). Staged at
01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR)
shown on the screen. Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM541CL | Controller: authority check via SGM580, then launch SXM541 | This module |
| SXM541 | Main enquiry program | This module |
| SGM580 | School user authority check (called by the controller) | Available |
| SXM558 | Exam Schedule Batch search popup (Cmd02) | Available (staged, module S452) |
| SXM544 | Create New Exam Schedule (Cmd09) | Available (staged, module S471) |
| SXM542 | Schedule view program (Cmd07 display-only branch) | Not found |
| SST508 | Name assembly utility (examiner/staff names) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMSDH | Read (chain by batch number; sequential read for roll keys) | Primary entity; schedule batch header; definition not staged |
| TBLSTR | Read (chain by centre number) | Centre short name; staged in _SUBPROGRAMS |
| SGMEXM | Read (chain by exam number) | Exam code/name resolution; definition not staged |
| SXMENR | Read (chain by examiner number) | Examiner number/type resolution; definition not staged |
| SXMTCH | Read (chain by number) | External examiner name source; definition not staged |
| STCMST | Read (chain by number) | Internal staff name source; definition not staged |
| SCHUSR | Read (chain by user id) | Audit user names; staged in _SUBPROGRAMS |
| TBLFLD | Read (chain by field id + value) | Status description; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header/footer; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SXM541CL calls SGM580 (school user check, group 'SCH', program 'SXM541', minimum level 1) with the running user profile; non-'OK' result ends the controller before the module opens |
| Access level | Minimum level 1 as declared in the controller (&MINLVL VALUE(1)) |
| Write authority | None -- the module only reads |
| Delete | No delete function |
| Launched functions | Cmd09 can launch SXM544 (create schedule); SXM544's own authority behaviour is out of scope for this module |

---

## 10. Error Messages

| Code | Text | Trigger |
|---|---|---|
| 01 | Examination Schedule Batch# cannot be blank ! | Batch number is zero/blank when the module checks it after a screen interaction |
| 02 | Examination Schedule Batch# not exist, please check! | No SXMSDH header record exists for the entered batch number |

Both messages display on the 60-character red error line at row 20 of SCRN1 (the ERR
record maps columns 1-15 of the 60-character message area). No other messages are
defined. File-level or message-queue errors would fall through to operating system
default handling: Unable to determine from source code (no monitoring is coded).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Cmd07 branch entry condition unprovable | The screen advertises Cmd07 = 'Accept to View Detl' and the program has a display-only branch calling SXM542, but no statement in the staged source sets the indicator (KG) that gates it; whether users can actually reach that branch from this source cannot be proven. | BR-012 |
| SXM542 not staged | The view program called by the Cmd07 branch is not in staging; its interface is documented only from the call parameters. | BR-012 |
| Primary file definition missing | SXMSDH (and SGMEXM, SXMENR, SXMTCH, STCMST) are not staged; complete record layouts and key definitions cannot be confirmed. | BR-003, BR-005 to BR-010 |
| Status field naming ambiguity | Line 189 moves a status character to SCHSTS from a field name that the staged source also uses for the schedule start time (line 181); the exact physical status field name cannot be confirmed beyond the staged text. | BR-008 |
| Roll-up has no wrap-around at end of file | Roll-Up at end of file blanks the batch number (error '01' on next check); only Roll-Down wraps (to the last record). | BR-005 |
| 'Licencee' literal fallback | Centres missing from TBLSTR display the hard-coded text 'Licencee' -- a data-quality smell that can mask centre-setup errors. | BR-006 |
| Best-effort lookups everywhere | Missing exam, examiner, or user references silently blank fields; no data-integrity warnings. | BR-007 to BR-010 |

---

## 12. Considerations for Modernisation

1. **Resolve or remove the Cmd07 branch:** confirm against the live system whether the
   KG-gated display-only path is reachable; if yes, recover SXM542 and document its
   interface; if no, delete the dead code.
2. **Recover the master file definitions** (SXMSDH, SGMEXM, SXMENR, SXMTCH, STCMST) from
   the live system before migration.
3. **Replace the 'Licencee' literal fallback** with a proper centred-name resolution or a
   data-quality warning.
4. **Add referential integrity or at least warning messages** for missing centre, exam,
   examiner, and user references.
5. **Keep the SGM580 authority contract** (group 'SCH', program id, minimum level) when
   re-hosting; the PRGNM value 'SXM541' matches the module.
6. **Replace shared date utilities** (DATE10, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM541 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM541_Exam_Schedule_Details_Enquiry\SXM541FM.DSPF*
*Business rules traced to local staged source: SXM541.RPG, SXM541CL.CLP, SXM541FM.DSPF, plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS (TBLSTR.pf, SCHUSR.pf, TBLFLD.pf, SST508.rpg)*
*Document standard: Business View v2 | December 2026*