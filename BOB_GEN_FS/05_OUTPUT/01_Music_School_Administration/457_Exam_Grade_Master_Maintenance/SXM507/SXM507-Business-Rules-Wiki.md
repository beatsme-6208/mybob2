# Exam Grade Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Grade Master Maintenance module (SXM507) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains Examination Grade records -- the grade codes (e.g. Grade 1-8 style
codes) each linked to an examination and an applicant type. The user locates a grade
record on a header screen by Exam Grade Code, then maintains the detail screen: grade
description, examination code (with resolved exam number/name), and applicant type (with
description looked up from the shared table-field facility). Records can be added and
updated; the DELETE function was removed on 30/07/2012 (source header and commented-out
code). A batch print job (SXM509 via SBMPGM) and a grade search program (SXM508) are
called as companions.

**DDS screen references:** SCRN1 (header/lookup screen, 'SXM507-1') and SCRN2
(detail/maintenance screen, 'SXM507-2') -- confirmed from local read of
01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507FM.DSPF.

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

The Exam Grade Master Maintenance module ("Maintain Examination Grade Master" on screen)
lets an authorised user maintain examination grade records.

The module works on two screens:

- **Header screen (SCRN1):** the user enters an Exam Grade Code (8 characters). Cmd03
  searches grade codes (companion program SXM508), Cmd05 submits the grade listing print
  job, Cmd09 starts an add-record session. Pressing Enter (or Cmd07) with a non-blank
  code positions the grade record and opens the detail screen; a code with no record
  triggers the DEV500 "Determine who is using Exam Grade" prompt loop.
- **Detail screen (SCRN2):** shows and maintains the grade record -- grade short name
  (editable in add mode only), grade description, examination code (with resolved exam
  number and name, searchable via Cmd02), and applicant type (with description from the
  table-field facility; '?' lists valid values). Read-only creation/update audit
  information is displayed. Cmd07 saves (update or add), Cmd01 returns without saving.
  Cmd24 (Delete) was REMOVED on 30/07/2012 -- the handler is commented out and the
  display file no longer declares the key.

Each grade record links an exam grade code to an examination (exam number) and an
applicant type. On add, the numeric grade number is auto-assigned as the last record's
number plus one (1000 when the file is empty).

| Property | Value |
|---|---|
| Module Name | Exam Grade Master Maintenance |
| Primary Program | SXM507 |
| Controller | SXM507CL |
| Screen File | SXM507FM (record formats SCRN1, SCRN2) |
| Primary Database Files | SGMGRD/SGMGRDL1 (Examination Grade records), SGMEXM/SGMEXML1 (Examination Master) |
| Related Files | TBLFLD (Table Field values), SCHUSR (School User master), MENUCTL (System Control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code. The controller performs the
School User security check (SGM580, program type 'SCH', minimum access level 1, program
name 'SXM507') before launching the screen program.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Grade Master Maintenance |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, program type 'SCH', minimum level 1, program name 'SXM507') |
| 5 | If authorised, the Maintain Examination Grade Master header screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM507-User-Stories.md.

- **US-001:** Secure access to the grade maintenance
- **US-002:** Locate a grade record by grade code
- **US-003:** Search helpers for grade code and exam code
- **US-004:** Add a new grade record
- **US-005:** Update an existing grade record
- **US-006:** Pick the applicant type with list help
- **US-007:** Print the grade listing
- **US-008:** Note the removed delete function

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module. The CL
controller (SXM507CL) retrieves the IBM i user profile and calls SGM580 (program type
'SCH', minimum access level 1, program name 'SXM507') before launching SXM507. If the
check fails, the program ends silently with no message.

**Business Impact:**
- Pass: the maintenance screen opens; the controller passes the resolved internal user
  number to the program.
- Fail: the program exits silently and the user returns to the calling menu.

Source: SXM507CL.CLP lines 13-29 (DCL &PRGNM 'SXM507'; RTVUSRPRF &ASUSR; CALL SGM580
PARM 'SCH' ...; IF &CANCOD *NE 'OK' GOTO END; CALL PGM(SXM507) PARM(&INNBR)).

---

### BR-002: The Internal User Number Is Used for Audit Stamping

**Rule:** The internal user number passed by the controller (parameter INNUMB) is stamped
into the record's creation-by (new records) and update-by (update and new records)
fields; the program resolves the users' names from the School User master (SCHUSR) for
the audit display on the detail screen.

Source: SXM507.RPG lines 31-32 (PARM INNUMB 50), 333/358/361 (Z-ADD INNUMB ->
SXGUID/SXGCID), 419-425 (CHAIN SCHUSR on SXGCID/SXGUID -> SCHNAM for CRENAM/UPDNAM).

---

### BR-003: Two-Screen Pattern -- Header Lookup Then Detail Maintenance

**Rule:** The header screen (SCRN1) locates the grade record by Exam Grade Code; the
detail screen (SCRN2) maintains it. In the staged source the header's grade-code
validation block that would reject a non-existent code (with "Exam Grade Code is not
exist, please check !") is bypassed by an unconditional jump to the record-accept
position: pressing Enter with a non-blank code chains the grade file, and when the record
exists the detail screen opens directly; when it does not exist the DEV500 prompt loop
(BR-004) runs instead. Cmd01 on the detail screen returns to the header WITHOUT saving.

Source: SXM507.RPG lines 133-141 (blank check -> ERR,1; unconditional GOTO GETREC),
143-156 (bypassed chain/ERR,7/NKG block -- dead code), 158-178 (GETREC: CHAIN SGMGRDL1
9998; found -> ASSVAL + TAG02; not found -> DEV500), 189-193 (KA: UNLCK, GOTO START).

---

### BR-004: Non-Existent Grade Code Triggers the DEV500 Prompt Loop

**Rule:** When the entered grade code has no record, the module calls DEV500 with the
program name 'SXM507', file name 'SGMGRD', and the warning text "Determine who is using
Exam Grade before pressing Cmd 05 10" (ERR,10). If the operator answers '1' the module
returns to the header screen; any other answer re-chains and re-prompts (loop).

Source: SXM507.RPG lines 158-178 (GETREC: CHAIN SGMGRDL1 9998; 98 DO: CALL 'DEV500'
PARM CMDKEY PGMNAM('SXM507') FILNAM('SGMGRD') CMD01('Y') WRNMSG(ERR,10); CMDKEY='1' ->
START; ELSE -> GOTO GETREC).

---

### BR-005: Cmd03 -- Search Exam Grade Code (Companion Program SXM508)

**Rule:** Cmd03 calls companion program SXM508 (Examination Grade Master Search), which
returns a grade code. A blank return clears the grade description and returns to the
header. A returned code clears any add flag and runs the record load (ASSVAL): the grade
number, description, exam number, applicant type, and audit information are loaded and
the detail screen opens. If the returned code has no record, ASSVAL loads nothing and the
detail screen still opens with the current field values. SXM508's source is NOT staged --
its internal behaviour is Unable to determine from source code.

Source: SXM507.RPG lines 57-72 (KC: CALL 'SXM508' PARM SHRTNM; blank -> reset + START;
ELSE clear ADDFLG/33, EXSR ASSVAL, GOTO TAG02); ASSVAL lines 378-438.

---

### BR-006: Cmd05 -- Print the Grade Listing via Batch Print Utility

**Rule:** Cmd05 (header screen) calls the shared batch-print utility SBMPGM with program
name 'SXM509', submitting the examination grade listing as a batch print job. The print
program SXM509 is NOT staged -- its behaviour is Unable to determine from source code.

Source: SXM507.RPG lines 78-82 (KE: CALL 'SBMPGM' PARM 'SXM509' PGMNAM 10); DSPF label
'Cmd 05 = Print' at row 23, col 2.

---

### BR-007: Cmd09 -- Add a New Grade Record

**Rule:** Cmd09 (header screen) clears ALL fields (grade code, grade number, description,
exam code/number/name, applicant type, and all audit fields), sets add mode (indicator
33), and opens the detail screen. In add mode the grade short name becomes editable;
outside add mode it is protected.

Source: SXM507.RPG lines 87-107 (KI: MOVEL 'A' ADDFLG; SETON 33; clear all fields; GOTO
TAG02); DSPF indicator-33 keywords on the grade short name field (N33 DSPATR(PR)).

---

### BR-008: Detail Screen Required Fields

**Rule:** Before saving, the detail screen validates:
- In add mode the Grade Short Name must not be blank ("Exam Short Name must not blank
  !", ERR,3, indicator 23).
- The Grade Description must not be blank ("Exam Grade Description must not be blank !",
  ERR,2, indicator 22).
- The Examination Code must not be blank ("Examination Code must not be blank !", ERR,4,
  indicator 24) and must exist in the Examination Master ("Examination Code is not
  exist, please check !", ERR,5, indicator 24); when found, the exam number and name are
  resolved and displayed.
- The Applicant Type must not be blank ("Applicant Type must not be blank !", ERR,8,
  indicator 25).

Source: SXM507.RPG lines 228-280 (validation chain).

---

### BR-009: Applicant Type Uses the Shared Table-Field Facility

**Rule:** The applicant type description is looked up from the Table Field file (TBLFLD)
with table name 'SXMTYP' and the entered type value. Typing '?' (or leaving the field
blank when a previous valid value exists) calls TBLF03, which returns a valid value for
'SXMTYP'; the module fills the field with that value (or keeps the previously seen valid
value XXMTYP). TBLF04 then returns the description for the current value. The internal
behaviour of TBLF03/TBLF04 beyond this call contract is not analysed here.

Source: SXM507.RPG lines 266-307 (TBLF03/TBLF04 PLISTs; KEYFDS CHAIN TBLFLD -> APPDES =
TBLDSC; EXMTYP '?' or blank -> CALL TBLF03; TBLF04 description lookup).

---

### BR-010: Add Mode -- Duplicate Grade Code Rejected

**Rule:** When saving in add mode, if a grade record already exists for the entered
grade code, the save is rejected with "Exam Grade Number is already exist, <ADD> is not
allowed !" (ERR,6) and indicator 21.

Source: SXM507.RPG lines 313-319 (N10: ADDFLG = 'A' -> ERR,6, SETON 21, GOTO TAG02).

---

### BR-011: Grade Number Is Auto-Assigned on Add

**Rule:** When writing a new record, the numeric grade number (SXMGNU) is auto-assigned:
the program positions after the LAST record of the grade file (SETGT *HIVAL + READP) and
uses last-number + 1; when the file is empty (no previous record) the number 1000 is
used.

Source: SXM507.RPG lines 338-344 (10: ADDFLG='A': SETGT SGMGRD *HIVAL; READP 95; N95:
SXMGNU ADD 1; 95: Z-ADD 1000 SXMGNU).

---

### BR-012: Cmd07 Saves -- Update Existing or Write New, with Full Audit Stamp

**Rule:** On Cmd07 (Accept) from the detail screen, after validation passes:
- If the record EXISTS: it is UPDATED with the entered values; the update audit fields
  carry the current screen date (converted YMD), the current time, and the current user
  number.
- If the record does NOT exist (add mode): a new record is WRITTEN with both creation and
  update audit stamps and the auto-assigned grade number.
After a successful add the add mode is cleared and the module returns to the header
screen.

Source: SXM507.RPG lines 313-369 (N10: UPDAT EXMGRD with SXGUDT/SXGUTI/SXGUID; 10: WRIT
EXMGRD with SXGCDT/SXGCTI/SXGCID + SXGUDT/SXGUTI/SXGUID; then clear ADDFLG/EXGRNO/
EXGRDS, SETOF 33, GOTO START).

---

### BR-013: The Delete Function Was Removed (30/07/2012)

**Rule:** The module has NO delete function. The source header records "Modified Date:
30/07/2012 ... Remove DELETE function"; the Cmd24 handler (CHAIN + DELE SGMGRDL1) is
commented out in the staged source, and the display file (modified 2012-07-30) no longer
declares CF24 on either screen.

Source: SXM507.RPG lines 7-10 (modification header), 219-226 (commented-out KY delete
block); SXM507FM.DSPF lines 1, 68 (20120730 change timestamps; SCRN2 key list CF02/
CF07/CF01/CF03/CF04 -- no CF24).

---

### BR-014: Roll Keys Step Through Grade Records

**Rule:** The display file's Roll-Up (indicator 88) and Roll-Down (indicator 89) keys
step one grade record at a time: Roll-Up reads the NEXT record after the current position
and Roll-Down the PREVIOUS record, refreshing the header fields (grade number,
description, grade code) from the record reached.

Source: SXM507.RPG lines 109-131 (88: READ/SETLL SHRTNM/READ SGMGRDL1; 89: READP/SETGT/
READP); DSPF ROLLUP(88) ROLLDOWN(89).

---

### BR-015: Each Grade Links to an Examination and an Applicant Type

**Rule:** Every grade record carries the exam number (SXMNUM) resolved from the
examination short name, and an applicant type (SXMTYP). The detail screen resolves the
exam short name and name back from the exam master (chain on the exam number) and shows
the applicant type description from the table-field facility.

Source: SXM507.RPG lines 250-264 (exam master validity on save), 348 (Z-ADDEXAMNO ->
SXMNUM on write), 412-416 (CHAIN SGMEXM by EXAMNO -> EXMSHT/EXAMNM in ASSVAL).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Grade Master Maintenance] --> B{SGM580 School User check, type SCH, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM507: header screen SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 --> F[Program ends]
    E -- Cmd03 --> G[Call SXM508 grade search, load record, open SCRN2]
    E -- Cmd05 --> H[Submit SXM509 listing via SBMPGM batch print]
    E -- Cmd09 --> I[Clear fields, add mode, open detail SCRN2]
    E -- Enter or Cmd07 --> J{Grade code blank?}
    J -- yes --> K[ERR,1 grade code blank, highlight, redisplay] --> D
    J -- no --> L{Grade record exists?}
    L -- yes --> M[Load detail fields with audit info, open SCRN2]
    L -- no --> N[DEV500 prompt: Determine who is using Exam Grade]
    N -- answer 1 --> D
    N -- other answer --> L
    M --> O{User action on SCRN2}
    O -- Cmd01 --> P[Return without saving] --> D
    O -- Cmd02 --> Q[Call SXM505 exam search, resolve exam code]
    O -- Cmd07 --> R{Validate description, exam code exists, applicant type}
    R -- invalid --> S[Error, field highlighted, redisplay SCRN2] --> O
    R -- valid --> T{Record exists?}
    T -- yes --> U[Update record with update audit stamp] --> D
    T -- no --> V{Add mode?}
    V -- yes --> W[Auto-assign grade number, write record with audit stamps] --> D
    V -- no --> D
    E -- Roll keys --> X[Step to next or previous grade record, refresh header] --> D
```

Narrative:

1. The user selects the module from the menu. SXM507CL performs the SGM580 School User
   check (type 'SCH', minimum level 1). On failure the program ends silently.
2. The header screen opens. The user keys a grade code, or uses Cmd03 (grade search),
   Cmd09 (add), or Cmd05 (print).
3. Enter (or Cmd07) with an existing grade code opens the detail screen with the record
   and its audit information; a non-existent code triggers the DEV500 prompt loop.
4. On the detail screen Cmd07 validates and saves (update or add with auto grade
   number); Cmd01 returns without saving. Delete is not available (removed 2012).
5. Roll keys step through grade records on the header screen.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User account | SGM580, type 'SCH', minimum level 1 | Program ends silently, no screen |
| V-002 | SCRN1 | Exam Grade Code | Must not be blank | ERR,1 "Exam Grade Code must not be blank !", field highlighted (21) |
| V-003 | SCRN1 | Grade record | Record existence at accept | DEV500 prompt with ERR,10 text; answer 1 returns to header |
| V-004 | SCRN2 (add mode) | Grade Short Name | Must not be blank | ERR,3 "Exam Short Name must not blank !", indicator 23 |
| V-005 | SCRN2 | Grade Description | Must not be blank | ERR,2 "Exam Grade Description must not be blank !", indicator 22 |
| V-006 | SCRN2 | Examination Code | Must not be blank; must exist in Examination Master | ERR,4 / ERR,5 "Examination Code is not exist, please check !", indicator 24 |
| V-007 | SCRN2 | Applicant Type | Must not be blank | ERR,8 "Applicant Type must not be blank !", indicator 25 |
| V-008 | SCRN2 (add mode) | Duplicate check | No existing record for the same grade code | ERR,6 "Exam Grade Number is already exist, <ADD> is not allowed !", indicator 21 |

---

## 7. Data Entities

### Examination Grade Records (SGMGRD / SGMGRDL1)

**Purpose:** The central data store: examination grade records. SGMGRD is the physical
file (opened update-capable for write); SGMGRDL1 is the keyed logical/physical companion
used for chained reads and roll navigation. Fields provable from this module's source:
grade code (SXMGNM, 8 chars), grade number (SXMGNU, numeric, auto-assigned on add),
grade description (SXMGDS), exam number (SXMNUM), applicant type (SXMTYP), creation
date/time/by (SXGCDT/SXGCTI/SXGCID), update date/time/by (SXGUDT/SXGUTI/SXGUID). The
complete physical layout is Unable to determine from source code (the file source is not
staged).

### Examination Master (SGMEXM / SGMEXML1)

**Purpose:** Register of examinations; resolves the exam short name (SXMSNM) to the exam
number (SXMNUM) and exam name (SXMNAM) and back. Read-only here. Complete layout:
Unable to determine from source code (the file source is not staged).

### Table Field Values (TBLFLD)

**Purpose:** Shared table of valid field values and descriptions; keyed by table name +
value (KEYFDS = TBLNAM + TBLVAL). Used for the applicant type (table name 'SXMTYP')
description. Available (MMSRC) per the sub-program README.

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
| SXM507CL | Controller (SGM580 gate + launch) | This module |
| SXM507 | Main screen program | This module |
| SGM580 | School User authentication gate (type 'SCH', MINLVL=1) | Available (SCSRC) |
| SXM508 | Examination Grade Master Search (called by Cmd03) | Not found (not staged) |
| SXM505 | Examination Short Name Search (called by SCRN2 Cmd02) | Not found (not staged) |
| SBMPGM | Batch print submission utility (Cmd05 -> SXM509) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DEV500 | Development prompt utility (non-existent grade code prompt) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY<->YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Screen date with century | Available (CTLSRC; staged in _SUBPROGRAMS) |
| TBLF03 | Table-field valid-value retrieval ('SXMTYP') | Available (MMSRC) |
| TBLF04 | Table-field description retrieval | Available (MMSRC) |
| SXM509 | Grade listing print program (submitted via SBMPGM) | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMGRD | Read + Write + Update (keyed) | Grade records physical file; definition not staged |
| SGMGRDL1 | Read + Update + Unlock (keyed) | Grade records keyed companion; definition not staged |
| SGMEXML1 | Read (chain) | Exam master logical; definition not staged |
| SGMEXM | Read (chain) | Examination master; definition not staged |
| TBLFLD | Read (chain) | Table field values; Available (MMSRC) |
| SCHUSR | Read (chain) | User names for audit display; staged in _SUBPROGRAMS |
| MENUCTL | Read (chain key 1) | Screen header/footer |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SXM507CL with program type 'SCH' and minimum level 1 |
| Access level | Hardcoded as 1 in SXM507CL; requires a source change to modify |
| Internal user number | Passed to the program and used for creation/update audit stamping |
| Per-school authority | None visible in the module -- any authorised user can maintain any grade record |
| Write authority | Add / update only; DELETE removed 30/07/2012 |
| Failure behaviour | Unauthorised entry ends the program silently (no message) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements declared, 10
messages defined, 60 characters).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Exam Grade Code must not be blank !" | Grade code blank on header screen | Error line (SCRN1 row 19 / SCRN2 row 20, col 11, red) |
| ERR,2 | "Exam Grade Description must not be blank !" | Grade description blank on detail screen | Error line + indicator 22 |
| ERR,3 | "Exam Short Name must not blank !" | Add mode with blank grade short name | Error line + indicator 23 |
| ERR,4 | "Examination Code must not be blank !" | Examination code blank on detail screen | Error line + indicator 24 |
| ERR,5 | "Examination Code is not exist, please check !" | Examination code not in Examination Master | Error line + indicator 24 |
| ERR,6 | "Exam Grade Number is already exist, <ADD> is not allowed !" | Add-mode duplicate grade code | Error line + indicator 21 |
| ERR,7 | "Exam Grade Code is not exist, please check !" | Declared; the block that would show it is bypassed by an unconditional jump (dead code) | -- |
| ERR,8 | "Applicant Type must not be blank !" | Applicant type blank on detail screen | Error line + indicator 25 |
| ERR,9 | "Applicant Type not exist, please check !" | Declared but never used in the staged source | -- |
| ERR,10 | "Determine who is using Exam Grade before pressing Cmd 05 10" | DEV500 prompt text for a non-existent grade code | n/a (DEV500 prompt) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Companion programs not staged | SXM508 (grade search), SXM505 (exam code search), SXM509 (listing print) are called but not in staging; their internal behaviour cannot be documented. | BR-005, BR-006 |
| File definitions not staged | SGMGRD, SGMGRDL1, SGMEXM, SGMEXML1 layouts are inferred from usage only. | Data Entities |
| Dead validation block | The header-screen block that would reject a non-existent grade code with ERR,7 is bypassed by an unconditional GOTO; a non-existent code instead triggers the DEV500 prompt loop. The staged source is internally inconsistent on this path. | BR-003, BR-004 |
| ERR,7 and ERR,9 unused | ERR,7's block is dead code; ERR,9 is never referenced. | Error Messages |
| CF04 declared without a handler | SCRN2 declares CF04 but no code handles it. | Technical Observations (FS sec 23.4) |
| Auto-assign grade number | The add path assigns the grade number as last + 1 (1000 on an empty file); concurrent adds could collide -- no file-locking logic beyond the record lock. | BR-011 |
| DEV500 prompt text | The prompt text ("...before pressing Cmd 05 10") does not clearly describe the situation (a grade code with no record). | BR-004 |

---

## 12. Considerations for Modernisation

1. **Repair or remove the dead validation block** (lines 143-156) so the intended
   ERR,7 behaviour is either restored or deliberately dropped.
2. **Recover the SXM508, SXM505 and SXM509 sources** (and the SGMGRD/SGMEXM file
   definitions) from the live system before migration.
3. **Replace the DEV500 prompt loop** with a proper "record not found" message.
4. **Use a sequence object or key-generation service** for the auto-assigned grade
   number instead of last-record + 1.
5. **Remove dead declarations** (ERR,9, CF04, the commented-out delete block) when
   re-implementing.
6. **Replace shared utilities** (DATE10, DAT507, SBMPGM, DEV500, TBLF03/TBLF04) with
   native IBM i handling or documented services.

---

*End of SXM507 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM507_Exam_Grade_Master_Maintenance\SXM507FM.DSPF*
*Business rules traced to local staged source: SXM507.RPG, SXM507CL.CLP, SXM507FM.DSPF, plus staged references SCHUSR.pf, MENUCTL.pf, DAT507.rpg, DATE10.rpg, DEV500.rpg, SBMPGM*
*Document standard: Business View v2 | December 2026*