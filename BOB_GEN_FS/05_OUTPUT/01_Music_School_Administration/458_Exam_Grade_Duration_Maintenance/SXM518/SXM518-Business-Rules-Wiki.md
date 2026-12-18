# Exam Grade Duration Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Grade Duration Master Maintenance module (SXM518) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains Examination Duration records -- each record links an examination
grade (by grade number) to a duration in minutes (valid range 1-59) and a record status
(A = Active, I = Inactive). The user locates a record on the header screen by Exam Grade
Code (resolved against the Examination Grade master), then maintains the detail screen:
duration in minutes, record status, and duration description. Cmd02 searches duration
records (companion program SXM520), Cmd03 searches grade codes (SXM508), Cmd05 submits
the duration listing print job (SXM519 via SBMPGM), Cmd07 accepts (opens the detail
screen from the header, or saves on the detail screen), Cmd24 deletes on the detail
screen, Cmd01 returns.

**DDS screen references:** SCRN1 (header/lookup screen, 'SXM518-1') and SCRN2
(detail/maintenance screen, 'SXM518-2') -- confirmed from local read of
01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518FM.DSPF.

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

The Exam Grade Duration Master Maintenance module ("Maintain Examination Duration Master"
on screen) lets an authorised user maintain examination duration records.

The module works on two screens:

- **Header screen (SCRN1):** the user enters an Exam Grade Code (8 characters). The grade
  code is resolved against the Examination Grade master: when it exists, the grade
  description and grade number are displayed; when it does not exist, "Examiniation Grade
  not exist !" (the source spelling) is shown. Cmd02 searches duration records (SXM520),
  Cmd03 searches grade codes (SXM508), Cmd05 submits the duration listing print job.
  Cmd07 (Accept) with a valid grade code opens the detail screen for the grade's duration
  record; a grade with no duration record triggers the DEV500 "Determine who is using
  Exam Duration" prompt loop. Roll keys page through duration records.
- **Detail screen (SCRN2):** shows and maintains the duration record -- duration in
  minutes (1-59), record status (A/I), and duration description. Read-only display of the
  grade code/number, grade description, examination code and name, and full creation and
  update audit information. Cmd07 saves (update or, when no record exists, create),
  Cmd24 deletes, Cmd01 returns without saving.

Duration records are keyed by grade number; this module has NO add function on the header
screen (no Cmd09) -- a source-level create branch exists on the detail screen but is not
reachable through the staged flow (see Known Gaps).

| Property | Value |
|---|---|
| Module Name | Exam Grade Duration Master Maintenance |
| Primary Program | SXM518 |
| Controller | SXM518CL |
| Screen File | SXM518FM (record formats SCRN1, SCRN2) |
| Primary Database Files | SGMDUR (Examination Duration records) |
| Related Files | SGMGRD (Examination Grade master, read), SGMEXM (Examination Master, read), TBLFLD n/a, SCHUSR (School User master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM518') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Grade Duration Master Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM518') |
| 5 | If authorised, the Maintain Examination Duration Master header screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM518-User-Stories.md.

- **US-001:** Secure access to the duration maintenance
- **US-002:** Locate a duration record by grade code
- **US-003:** Search helpers for duration records and grade codes
- **US-004:** Update the duration, status, and description
- **US-005:** Delete a duration record
- **US-006:** Print the duration listing
- **US-007:** Page through duration records with the roll keys

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM518CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM518') before launching SXM518. If the
check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the maintenance screen opens; the controller passes the resolved internal user
  number to the program.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SXM518CL.CLP lines 13-29 (DCL &PRGNM 'SXM518'; RTVUSRPRF &ASUSR; CALL SGM580
PARM 'SCH' ...; IF &CANCOD *NE 'OK' GOTO END; CALL PGM(SXM518) PARM(&INNBR)).

---

### BR-002: The Internal User Number Is Used for Audit Stamping

**Rule:** The internal user number passed by the controller (parameter INNUMB) is stamped
into the record's creation-by (new records) and update-by (update and new records)
fields; the program resolves the users' names from the School User master (SCHUSR) for
the audit display on the detail screen.

Source: SXM518.RPG lines 25-26 (PARM INNUMB 50), 240/259/263 (Z-ADD INNUMB ->
SXDUID/SXDCID), 323-329 (CHAIN SCHUSR on SXDCID/SXDUID -> SCHNAM for CRENAM/UPDNAM).

---

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

**Rule:** The header screen (SCRN1) locates the duration record by Exam Grade Code; the
detail screen (SCRN2) maintains it. On the header, a blank grade code shows "Exam
Duration must not be blank !" (ERR,1). A grade code that does not exist in the
Examination Grade master shows "Examiniation Grade not exist !" (ERR,6, source spelling).
A valid grade code resolves the grade description and grade number on the header; pressing
Enter alone only refreshes the header -- Cmd07 (Accept) opens the detail screen. Cmd01 on
the detail screen returns to the header WITHOUT saving.

Source: SXM518.RPG lines 126-147 (blank check -> ERR,1; CHAIN SGMGRD by SHRTNM -> found:
GRDDSC/EXGRNO; not found: ERR,6; NKG -> START), 150-178 (Cmd07 path: CHAIN SGMDUR,
DEV500 loop, ASSVAL, TAG02 EXFMT SCRN2), 180-184 (KA: UNLCK SGMDUR, SETOF 33, START).

---

### BR-004: Grade Without a Duration Record Triggers the DEV500 Prompt Loop

**Rule:** When Cmd07 is pressed on the header with a grade code that has no duration
record, the module calls DEV500 with the program name 'SXM518', file name 'SGMDUR', and
the warning text "Determine who is using Exam Duration before pressing Cmd 05" (ERR,5).
If the operator answers '1' the module returns to the header screen; any other answer
loops back into the prompt.

Source: SXM518.RPG lines 150-169 (EXGRNO CHAIN SGMDUR 9998; 98 DO: CALL 'DEV500'
PARM CMDKEY PGMNAM('SXM518') FILNAM('SGMDUR') CMD01('Y') WRNMSG(ERR,5); CMDKEY='1' ->
START; ELSE -> GOTO GETREC).

---

### BR-005: Cmd02 -- Search Duration Records (Companion Program SXM520)

**Rule:** Cmd02 calls companion program SXM520 (Exam Duration Records Search), which
returns a value into the grade code field. A blank return clears the grade description
and returns to the header. A returned code clears the add state, runs the record load
(ASSVAL): the grade number, duration, status, description, and audit information are
loaded and the detail screen opens. SXM520's source is NOT staged -- its internal
behaviour is Unable to determine from source code.

Source: SXM518.RPG lines 50-64 (KB: CALL 'SXM520' PARM SHRTNM; blank -> EXGRDS blank +
START; ELSE SETOF 33, EXSR ASSVAL, GOTO TAG02); ASSVAL lines 276-345.

---

### BR-006: Cmd03 -- Search Exam Grade Code (Companion Program SXM508)

**Rule:** Cmd03 calls companion program SXM508 (Examination Grade Master Search), which
returns a grade code. The handling mirrors Cmd02: blank return resets the header; a
returned code loads the record and opens the detail screen. SXM508's source is NOT
staged -- its internal behaviour is Unable to determine from source code.

Source: SXM518.RPG lines 70-84 (KC: CALL 'SXM508' PARM SHRTNM; same pattern as KB).

---

### BR-007: Cmd05 -- Print the Duration Listing via Batch Print Utility

**Rule:** Cmd05 (header screen) calls the shared batch-print utility SBMPGM with program
name 'SXM519', submitting the examination duration listing as a batch print job. The
print program SXM519 is NOT staged -- its behaviour is Unable to determine from source
code.

Source: SXM518.RPG lines 90-94 (KE: CALL 'SBMPGM' PARM 'SXM519' PGMNAM 10); DSPF label
'Cmd 05 = Print' at row 23, col 2.

---

### BR-008: Duration Must Be Between 1 and 59 Minutes

**Rule:** The Examination Duration field is validated at save: a zero (blank) duration
shows "Examination Duration must not be blank !" (ERR,1, indicator 21); a duration less than
or equal to zero or greater than or equal to 60 shows "Invalid Duration keyed in !"
(ERR,4, indicator 21). The screen hint reads "( in Min eg.15,22,59 )".

Source: SXM518.RPG lines 196-207 (DUR IFEQ *ZERO -> ERR,1/21; DUR IFLE *ZERO ORGE 60 ->
ERR,4/21); DSPF row 9 col 34 hint text.

---

### BR-009: Record Status Must Be A (Active) or I (Inactive)

**Rule:** The Record Status field is validated at save: blank shows "Exam Duration record
status must not be blank !" (ERR,3, indicator 23); any value other than 'A' or 'I' shows
"Please key in A=Active , I=Inactive only !" (ERR,2, indicator 23).

Source: SXM518.RPG lines 209-220 (EXMSTS IFEQ *BLANK -> ERR,3/23; EXMSTS IFNE 'A' ANDNE
'I' -> ERR,2/23); DSPF row 13 col 33 hint "( A=Active, I=Inactive )".

---

### BR-010: Cmd07 on the Detail Screen Saves -- Update Existing or Create When Missing

**Rule:** On Cmd07 (Accept) from the detail screen, after validation passes:
- If the duration record EXISTS for the grade number: it is UPDATED with the entered
  duration, description, and status; the update audit fields carry the current screen
  date (converted YMD), the current time, and the current user number.
- If the record does NOT exist: a new record is WRITTEN with the entered grade number,
  duration, status, description, and full creation and update audit stamps.
After saving the module returns to the header screen.

Note: the header Cmd07 path cannot reach the create branch (BR-004 loops on a missing
record), but the create branch IS reachable when the detail screen is opened via Cmd02
or Cmd03 for a grade that has no duration record yet (ASSVAL then clears the fields).
See Known Gaps.

Source: SXM518.RPG lines 226-268 (EXGRNO CHAIN SGMDUR 10; N10 (found): move fields +
update stamps + UPDAT SGMDUR; 10 (not found): SXDGNU = EXGRNO + creation/update stamps +
WRIT SGMDUR; SETOF 33; GOTO START).

---

### BR-011: Cmd24 -- Delete a Duration Record

**Rule:** On the detail screen, Cmd24 (Delete) chains the duration record by grade
number; when the record exists it is DELETED and the module returns to the header. No
confirmation prompt is visible in the staged source.

Source: SXM518.RPG lines 190-194 (KY: EXGRNO CHAIN SGMDUR 99; N99 (found): DELE SGMDUR;
GOTO START); DSPF SCRN2 key CF24 with label 'Cmd 24 = Delete' (row 22, col 66, pink).

---

### BR-012: Roll Keys Page Through Duration Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one duration record at a time: Roll-Up reads the NEXT record after the current
position and Roll-Down the PREVIOUS record, resolving the grade code from the Examination
Grade master and refreshing the header (grade code, grade number, duration description).

Source: SXM518.RPG lines 96-124 (88: READ SGMDUR, SETLL/READ on 55; 89: READP, SETGT
*HIVAL, READP; CHAIN SGMGRD by EXGRNO -> SHRTNM = SXMGNM; EXGRDS = SXDDTX; GOTO START);
DSPF ROLLUP(88) ROLLDOWN(89).

---

### BR-013: Each Duration Record Links to an Examination Grade

**Rule:** Every duration record carries the grade number (SXDGNU) of its examination
grade. The module resolves the grade code and description from the Examination Grade
master (SGMGRD, keyed by grade number in ASSVAL and by grade code on the header) and the
examination code/name from the Examination Master (SGMEXM, chained by the grade's exam
number) for display on the detail screen.

Source: SXM518.RPG lines 277-321 (ASSVAL: CHAIN GRDTBL by SHRTNM -> EXGRNO = SXMGNU;
CHAIN SGMGRD by EXGRNO -> EXMNO/GRDDSC/SHRTNM; CHAIN SGMEXM by EXMNO -> EXMSHT/EXAMNM).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Duration Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM518: header screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd02 --> G[Call SXM520 duration search, load record, open SCRN2]
    E -- Cmd03 --> H[Call SXM508 grade search, load record, open SCRN2]
    E -- Cmd05 --> I[Submit SXM519 listing via SBMPGM batch print]
    E -- Roll keys --> J[Page duration records, refresh header] --> D
    E -- Enter --> K{Grade code blank?}
    K -- yes --> L[ERR,1 grade code blank] --> D
    K -- no --> M{Grade code in grade master?}
    M -- no --> N[ERR,6 Examiniation Grade not exist] --> D
    M -- yes --> O[Show grade description and number] --> D
    E -- Cmd07 --> P{Duration record exists for grade number?}
    P -- yes --> Q[ASSVAL load, open detail SCRN2]
    P -- no --> R[DEV500 prompt: Determine who is using Exam Duration]
    R -- answer 1 --> D
    R -- other answer --> R
    Q --> S{User action on SCRN2}
    S -- Cmd01 --> T[Unlock, return without saving] --> D
    S -- Cmd24 --> U{Record exists?}
    U -- yes --> V[Delete record] --> D
    U -- no --> W[No delete action] --> S
    S -- Cmd07 --> X{Validate duration 1-59 and status A or I}
    X -- invalid --> Y[Error message, field highlighted, redisplay SCRN2] --> S
    X -- valid --> Z{Record exists?}
    Z -- yes --> AA[Update record with update audit stamp] --> D
    Z -- no --> AB[Write new record with creation and update stamps] --> D
```

Narrative:

1. The user selects the module from the menu. SXM518CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The header screen opens. The user keys a grade code (Enter refreshes the header and
   resolves the grade), or uses Cmd02/Cmd03 (searches), or Cmd05 (print).
3. Cmd07 on the header with a valid grade code opens the detail screen when a duration
   record exists; a missing record triggers the DEV500 prompt loop.
4. On the detail screen Cmd07 validates (duration 1-59, status A/I) and saves; Cmd24
   deletes; Cmd01 returns without saving.
5. Roll keys page through duration records on the header screen.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Exam Grade Code | Must not be blank | ERR,1 "Examination Duration must not be blank !", field highlighted (21) |
| V-003 | SCRN1 | Grade code existence | Chain SGMGRD by grade code | ERR,6 "Examiniation Grade not exist !", highlight (21) |
| V-004 | SCRN1 (Cmd07) | Duration record existence | Chain SGMDUR by grade number | DEV500 prompt with ERR,5 text; answer 1 returns to header |
| V-005 | SCRN2 | Examination Duration | Not blank; 1 to 59 minutes | ERR,1 / ERR,4 "Invalid Duration keyed in !", indicator 21 |
| V-006 | SCRN2 | Record Status | Not blank; 'A' or 'I' only | ERR,3 / ERR,2, indicator 23 |

---

## 7. Data Entities

### Examination Duration Records (SGMDUR)

**Purpose:** The central data store: examination duration records, keyed and
update-capable (UF). Fields provable from this module's source: grade number (SXDGNU),
duration in minutes (SXDDUR, 2-digit numeric), record status (SXDSTS, 'A'/'I'), duration
description (SXDDTX), creation date/time/by (SXDCDT/SXDCTI/SXDCID), update date/time/by
(SXDUDT/SXDUTI/SXDUID). The complete physical layout and key definition are Unable to
determine from source code (the file source is not staged).

### Examination Grade Master (SGMGRD, renamed GRDTBL)

**Purpose:** Register of examination grades; read-only here. Resolves grade code ->
grade description/number (header) and grade number -> exam number/name (ASSVAL). The
companion SGMGRDL1 is declared in the source but not used by any operation. Complete
layout: Unable to determine from source code (the file source is not staged).

### Examination Master (SGMEXM)

**Purpose:** Register of examinations; read-only. Resolves the grade's exam number to
exam short name and name for the detail screen. Complete layout: Unable to determine
from source code (the file source is not staged).

### School User Master (SCHUSR)

**Purpose:** Supplies user names for the creation-by/update-by audit display (chain by
user number SCHNUM -> SCHNAM). Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only (staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM518CL | Controller (SGM580 gate + launch) | This module |
| SXM518 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM520 | Exam Duration Records Search (called by Cmd02) | Not found (not staged) |
| SXM508 | Examination Grade Master Search (called by Cmd03) | Not found (not staged) |
| SBMPGM | Batch print submission utility (Cmd05 -> SXM519) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | Development prompt utility (missing duration record prompt) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SXM519 | Duration listing print program (submitted via SBMPGM) | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMDUR | Read + Write + Update + Delete (UF, keyed) | Duration records; definition not staged |
| SGMGRD | Read (IF, chain) | Grade master, renamed GRDTBL; definition not staged |
| SGMGRDL1 | Declared only (IF, keyed) | No operation references it in the staged source |
| SGMEXM | Read (IF, chain) | Examination master; definition not staged |
| SCHUSR | Read (chain) | User names for audit display; staged in _SUBPROGRAMS |
| MENUCTL | Read (chain key 1) | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM518CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM518CL; requires a source change to modify |
| Internal user number | Passed to the program and used for creation/update audit stamping |
| Per-school authority | None visible in the module -- any authorised user can maintain any duration record |
| Write authority | Update, create (source branch), and DELETE (Cmd24 on the detail screen) |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements declared, 6
messages defined, 60 characters).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Examination Duration must not be blank !" | Grade code blank on header accept, or duration blank at save | Error line (SCRN1 row 19 / SCRN2 row 20, col 11, red); field highlight 21 |
| ERR,2 | "Please key in A=Active , I=Inactive only !" | Record status not 'A' or 'I' at save | Error line + indicator 23 |
| ERR,3 | "Exam Duration record status must not be blank !" | Record status blank at save | Error line + indicator 23 |
| ERR,4 | "Invalid Duration keyed in !" | Duration <= 0 or >= 60 at save | Error line + indicator 21 |
| ERR,5 | "Determine who is using Exam Duration before pressing Cmd 05" | DEV500 prompt text for a grade with no duration record | n/a (DEV500 prompt) |
| ERR,6 | "Examiniation Grade not exist !" (source spelling) | Grade code not found in the Examination Grade master | Error line + indicator 21 |
| ERR,7-15 | (declared, never defined or used) | -- | -- |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Companion programs not staged | SXM520 (duration search), SXM508 (grade search), SXM519 (listing print) are called but not in staging; their internal behaviour cannot be documented. | BR-005, BR-006, BR-007 |
| File definitions not staged | SGMDUR, SGMGRD, SGMEXM layouts are inferred from usage only. | Data Entities |
| No add function on the header | The header screen has no Cmd09/add key; duration records are updated or deleted here. The detail-screen create branch (WRIT) is reachable only when the detail screen is opened via Cmd02/Cmd03 for a grade with no duration record; the header Cmd07 path loops in the DEV500 prompt when the record is missing. | BR-004, BR-010 |
| GETREC tag active | The GETREC tag (line 149) has column 7 blank and is an ACTIVE tag (the stray leading byte is sequence-area residue, verified at byte level); the DEV500 loop's non-'1' answer re-chains and re-prompts, same as sibling modules. | BR-004 |
| Delete without confirmation | Cmd24 deletes immediately with no confirmation prompt visible in the source. | BR-011 |
| SGMGRDL1 declared but unused | The file is declared in the F-specs but no operation references it. | Data Entities |
| ERR,7-15 unused | Only 6 of the 15 declared message slots are used. | Error Messages |
| CF04 declared without a handler | Both screens declare CF04 but no code handles it; SCRN2 also declares CF02/CF03 with no handler on the detail screen. | Technical Observations (FS sec 23) |

---

## 12. Considerations for Modernisation

1. **Recover the SXM520, SXM508 and SXM519 sources** (and the SGMDUR/SGMGRD/SGMEXM file
   definitions) from the live system before migration.
3. **Decide the intended create path** for duration records: either add an add function
   on the header or remove the unreachable WRIT branch.
4. **Add a delete confirmation prompt** before DELE.
5. **Replace the DEV500 prompt loop** with a proper "record not found" message.
6. **Remove dead declarations** (SGMGRDL1, ERR,7-15, CF04, indicator 33 usage) when
   re-implementing.
7. **Replace shared utilities** (DATE10, DAT507, SBMPGM, DEV500) with native IBM i
   handling or documented services.

---

*End of SXM518 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM518_Exam_Grade_Duration_Maintenance\SXM518FM.DSPF*
*Business rules traced to local staged source: SXM518.RPG, SXM518CL.CLP, SXM518FM.DSPF, plus staged references SCHUSR.pf, MENUCTL.pf, DAT507.rpg, DATE10.rpg, DEV500.rpg, SBMPGM*
*Document standard: Business View v2 | December 2026*