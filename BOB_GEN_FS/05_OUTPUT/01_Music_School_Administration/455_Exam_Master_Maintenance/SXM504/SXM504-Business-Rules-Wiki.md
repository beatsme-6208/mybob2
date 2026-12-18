# Exam Master Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Master Maintenance module (SXM504CL/SXM504, S No S455) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a two-screen maintenance function over the Examination Master: the exam
code record (number, name, short code, base, exam board, GL interface number, audit
trail) and the exam extension record (status, GST flag with/without-GST, and the
2016-era exam-period reference flag). The header screen ("SXM504-1", "Maintain
Examination Master") takes the Examination Code (short name) as input, shows the exam
name and resolved number, browses codes with the roll keys (wrap-around), searches via
SXM505, prints via SBMPGM/SXM506, and adds via Cmd09. The detail screen ("SXM504-2")
maintains the full record with three reference searches (base SGM510, exam board SXM501,
GL interface SCH503 -- the GL number must belong to Wave 2) and the GST flag. Cmd07
saves: update for an existing code, add for a new one (number assigned as highest
existing + 1, extension record created with status 'A'). The delete function was
REMOVED on 30/07/2012 (source header note; the delete key block is commented out and
the detail screen declares no delete key).

**DDS screen references:** SCRN1 (header/browse screen), SCRN2 (detail/maintenance
screen) -- confirmed from local read of
01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504FM.DSPF.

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

The Examination Master holds one record per exam: a numeric exam number, the exam name,
the examination code (short name, the key used on screen), the base number (course
structure base, resolved to a name from SGMBSE), the exam board code (resolved to the
board description from SGMEXB -- the table maintained by the sibling module SXM500),
the GL interface number (resolved to a description from SCHGLR; must belong to Wave 2),
the GST flag (Y = with GST, N = without GST, stored on the extension record SGMEXE),
and the create/update audit trail.

What users can do:

- **Browse** exam codes one at a time with the roll keys (wrapping at both ends).
- **Search** by examination code (Cmd03) via the SXM505 popup; a code not in the master
  triggers a DEV500 prompt dialog (retry or cancel).
- **Print** the listing (Cmd05) via SBMPGM submitting SXM506.
- **Add** a new exam (Cmd09): detail screen opens in add mode (code field editable);
  Cmd07 writes the master record with the next free number (highest existing + 1, or 1
  for an empty file) plus a new extension record (status 'A', the GST flag, and the
  exam-period reference flag 'Y' added by the 16-Mar-2016 modification).
- **Maintain** an existing exam: Cmd07 updates the master record and the extension
  record's GST flag.
- **Delete**: REMOVED (30/07/2012) -- no delete key exists on the screens.

| Property | Value |
|---|---|
| Module Name | Exam Master Maintenance |
| S No | S455 |
| Primary Program | SXM504 |
| Controller | SXM504CL |
| Screen File | SXM504FM (record formats SCRN1, SCRN2) |
| Primary Database Files | SGMEXML1 (exam master, update-enabled -- write target) and SGMEXE (exam extension, update-enabled -- GST flag / status / period flag); SGMEXM (exam master, read-only -- number allocation source) |
| Related Files | SGMBSE (base master), SGMEXB (exam board table), SCHGLR (GL interface register), SCHUSR (user names), MENUCTL (system control), BLFLD (opened but never used) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | SXM504CL retrieves the current user profile and calls SGM580 with group 'SCH', program name 'SXM504', minimum level 1 |
| 3 | If the security check fails (cancel code not 'OK'), the controller ends without calling the program |
| 4 | The controller calls SXM504 with the user-number parameter (always 0 from this controller) |
| 5 | The examination master browse screen opens |

Authentication pattern: same SGM580 pattern as the other Exam modules -- group 'SCH',
PRGNM = 'SXM504', MINLVL = 1, cancel-code gate.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM504-User-Stories.md.

- **US-001:** Reach the exam master maintenance under security check
- **US-002:** Browse and search exam codes (roll keys, Cmd03 search, DEV500 prompt)
- **US-003:** Add a new exam code (Cmd09 + Cmd07, number auto-assigned)
- **US-004:** Maintain an existing exam code (base, board, GL number, GST flag)
- **US-005:** Print the exam listing (Cmd05)
- **US-006:** Exit the module (Cmd01)

---

## 4. Business Rules

### BR-001: The Controller Enforces a Security Check Before Launch

**Rule:** SXM504CL retrieves the running user profile and calls SGM580 with group
'SCH', the user id, minimum level 1, and program name 'SXM504'. If the returned cancel
code is not 'OK', the controller ends -- the maintenance program is never called. The
controller then calls SXM504 with its user-number parameter, which this controller
always passes as 0.

Source: SXM504CL.CLP lines 20-29 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR
&MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF CANCOD <> 'OK' GOTO END;
CALL PGM(SXM504) PARM(&INNBR), &INNBR VALUE(0)).

---

### BR-002: The Header Screen Validates and Browses by Examination Code

**Rule:** The header screen input is the Examination Code (short name). Enter
validates: blank raises "Examination Code must not be blank !"; a code with no record
raises "Examination Code is not exist, please check !" and zeroes the displayed number;
a code that exists shows the exam name and the resolved numeric exam number. Roll-Up
reads the NEXT record (wrapping to the first at end of file); Roll-Down reads the
PREVIOUS record (wrapping to the last before start of file). Cmd01 exits.

Source: SXM504.RPG lines 147-169 (SHRTNM chain: found -> EXAMNM/EXAMNO; not found ->
ERR 12; blank -> ERR 01), lines 123-145 (indicators 88/89 roll blocks with wrap
repositioning); DSPF lines 9-10 (ROLLUP(88), ROLLDOWN(89)).

---

### BR-003: Cmd03 Searches via SXM505; a Missing Record Triggers the DEV500 Prompt

**Rule:** Cmd03 opens the exam search popup SXM505 with the current code. A blank
return clears the name and number and redisplays. A returned code is chained against
the exam master: when found, the record loads and the detail screen opens; when NOT
found, the shared DEV500 dialog prompts the user with the message "Determine who is
using Exam Code before pressing Cmd 05" -- choosing the cancel/exit key returns to the
header screen, any other key retries the lookup.

Source: SXM504.RPG lines 69-86 (KC: CALL 'SXM505' PARM SHRTNM; blank -> START; else
GOTO GETREC), lines 173-193 (GETREC: CHAIN SGMEXML1; not found -> PGMNAM='SXM504',
FILNAM='SGMEXM', WRNMSG=ERR 13, CALL 'DEV500'; CMDKEY '1' -> START else loop).

Note: lines 80-85 (clear add flag, ASSVAL) sit after an unconditional GOTO and are
unreachable in the staged source -- technical observation, not behaviour.

---

### BR-004: Cmd05 Submits the Print Listing

**Rule:** Cmd05 calls SBMPGM (the shared batch-print submitter) with program name
'SXM506', which produces the exam listing; the screen then redisplays. What SXM506
prints: Unable to determine from source code (program not staged).

Source: SXM504.RPG lines 90-94 (KE: CALL 'SBMPGM' PARM 'SXM506' PGMNAM 10).

---

### BR-005: Cmd09 Opens the Detail Screen in Add Mode

**Rule:** Cmd09 switches to ADD mode: the add flag is set to 'A', indicator 33 turns on
(the detail screen's code field becomes editable), and every field is cleared (code,
name, base, board, GL number, GST flag, and all audit fields). The detail screen opens.

Source: SXM504.RPG lines 97-121 (KI: MOVEL 'A' ADDFLG, SETON 33, clear all fields,
GOTO ADDREC -> TAG02); DSPF SCRN2 lines 145-150 (SHRTNM protected unless indicator 33).

---

### BR-006: Cmd07 Saves -- Update, Add with Auto-Number, or Duplicate-Error

**Rule:** Cmd07 on the detail screen validates and saves:

- Base number (when non-zero) must exist in SGMBSE on the four-part base key (base
  number + sub-base + category + sub-category), else "Base Number is not exist, please
  check !".
- Exam board code (when non-blank) must exist in SGMEXB, else "Exam Board Code is not
  exist, please check !".
- GL interface number must NOT be zero, else "GL Interface Number must not be blank !".
  When non-zero it must exist in SCHGLR ("GL Interface Number is not exist, please
  check !") and its Wave/batch number must equal 2, else "Interface# is not valid.Pls
  select interface# with Wave# 2.".
- GST flag must be 'Y' or 'N', else "GST flag must be 'Y=withGST or N=withNoGST' !".
- Then the code is chained on the exam master:
  - FOUND and the add flag is set -> "Exam Code is already exist, <ADD> is not
    allowed !" -- nothing is written.
  - FOUND (normal edit) -> the master record is UPDATED (name, short name, base, board,
    GL number, update stamp) and the extension record's GST flag is UPDATED when the
    extension exists.
  - NOT FOUND -> a new master record is WRITTEN: in add mode the exam number is
    assigned as highest existing number + 1 (read from the exam master file positioned
    at its high value; 1 when the file is empty); the extension record is WRITTEN with
    status 'A', the GST flag, and the exam-period reference flag 'Y'; the add flag is
    cleared.

After any save path the screen returns to the header.

Source: SXM504.RPG lines 288-365 (validity checks ERR 08/09/07/10/14/15), lines
371-443 (save: found+add -> ERR 11; found -> UPDATEXMTBL + UPDAT extension; not found
-> number allocation SETGT *HIVAL / READP / +1, WRITERSGMEXM, extension WRITERSGMEXE
with SXASTS='A', SXAGST=GSTFLG, SXAPRF='Y').

---

### BR-007: The Three Reference Searches on the Detail Screen

**Rule:** Cmd02 searches the BASE: SGM510 returns the base number plus sub-base,
category, sub-category, and base short name; the returned number fills the base field
and the base name resolves from SGMBSE. Cmd03 searches the EXAM BOARD via SXM501; the
returned code fills the board field and the description resolves from SGMEXB (blank
return leaves the field unchanged -- the clear is commented out). Cmd04 searches the GL
INTERFACE via SCH503, which returns the GL number and its Wave number; the description
resolves from SCHGLR.

Source: SXM504.RPG lines 216-232 (KB: CALL 'SGM510' with five parameters; BSECDE
chain -> BSENAM), lines 238-249 (KC: CALL 'SXM501' PARM INCDE; EXMBRD -> BRDDSC),
lines 255-263 (KD: CALL 'SCH503' PARM GLNUM, XGLBCH Wave#; GLNUM CHAIN SCHGLR ->
GLDSC).

---

### BR-008: The GST Flag Lives on the Extension Record

**Rule:** The GST flag (Y = with GST, N = without GST -- added 05/12/2012) is stored on
the exam extension record (SGMEXE, field SXAGST), not on the master record. When a
record loads, the flag is read from the extension record (blank when the extension does
not exist). On save: add writes a new extension record (status 'A', GST flag, and the
exam-period reference flag 'Y' -- the 16-Mar-2016 modification "enforce user input exam
period when crt exam fee default is 'Y'"); edit updates the extension's GST flag when
the extension exists.

Source: SXM504.RPG lines 504-506 (ASSVAL: GSTFLG blank; CHAIN SGMEXE -> SXAGST),
lines 396-400 (edit: CHAIN SGMEXE, found -> UPDAT), lines 431-435 (add: SXANUM/SXASTS
='A'/SXAGST/SXAPRF='Y', WRITERSGMEXE).

---

### BR-009: The Delete Function Was Removed

**Rule:** The delete function no longer exists: the source header records "Remove
DELETE function" (30/07/2012), the Cmd24 key block is commented out in the source, and
the detail screen declares no delete command key. Records can be added and changed but
not deleted from this module.

Source: SXM504.RPG header lines 7-10 (modification note), lines 266-272 (commented-out
KY block); DSPF SCRN2 function-key list (CF01, CF02, CF03, CF04, CF07 -- no CF24).

---

### BR-010: Audit User Ids Come from the Incoming Parameter -- Always 0 from the Menu

**Rule:** Create/update stamps use the incoming user-number parameter (INNUMB). The
menu controller always passes 0, so records created or updated through the menu carry
user id 0; the creator/updater NAMES resolve from SCHUSR (blank for id 0). The actual
user's identity is not captured in the audit trail via the menu path.

Source: SXM504.RPG lines 42-43 (PARM INNUMB 50), 393/425/428 (Z-ADD INNUMB to
SXMUID/SXMCID), 496-502 (SCHUSR chains); SXM504CL.CLP lines 8, 29 (&INNBR VALUE(0)).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu via SXM504CL] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM504: header screen SCRN1, INNUMB = 0]
    C --> D{User action on SCRN1}
    D -- Cmd01 --> H[Program ends]
    D -- Cmd03 --> E[Search popup SXM505]
    E -- blank return --> C
    E -- code returned --> F{Code in exam master?}
    F -- yes --> L[Load record, open detail SCRN2]
    F -- no --> P[DEV500 prompt dialog]
    P -- cancel key --> C
    P -- any other key --> F
    D -- Cmd05 --> PR[SBMPGM submits print program SXM506] --> C
    D -- Cmd09 --> N[Add mode: clear fields, open detail SCRN2]
    D -- Roll Up / Roll Down --> R[Next / previous code with wrap-around] --> C
    D -- Enter --> V{Code valid?}
    V -- blank --> C2[Error: code must not be blank] --> C
    V -- not found --> C3[Error: code is not exist] --> C
    V -- found --> C4[Show name and number] --> C
    D -- Cmd07 --> L
    L --> G{User action on SCRN2}
    G -- Cmd01 --> C
    G -- Cmd02 / Cmd03 / Cmd04 --> W[Reference searches: base SGM510, board SXM501, GL SCH503] --> G
    G -- Cmd07 --> S{Save checks}
    S -- base or board or GL invalid --> G
    S -- GL blank or wave not 2 or GST invalid --> G
    S -- code exists and add flag --> G2[Error: already exist, ADD not allowed] --> G
    S -- code exists, edit --> U[Update master and extension GST flag] --> C
    S -- code new, add mode --> AN[Assign number: highest plus 1, write master and extension] --> C
```

Narrative:

1. The controller runs the SGM580 security check, then calls SXM504 with user number 0.
2. The header screen browses/searches exam codes; Enter validates; Cmd07 or a search
   hit opens the detail screen; a missing record triggers the DEV500 prompt.
3. The detail screen maintains the full record; Cmd07 saves (add with auto-number, or
   update); Cmd01 returns. There is no delete.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Examination Code | Must not be blank on Enter | "Examination Code must not be blank !"; redisplay |
| ERR-12 | SCRN1 | Examination Code | Must exist on Enter | "Examination Code is not exist, please check !"; number zeroed; redisplay |
| ERR-13 | (popup) | Record not found after search | DEV500 prompt dialog | "Determine who is using Exam Code before pressing Cmd 05"; cancel key returns, other key retries |
| ERR-08 | SCRN2 | Base Number | When non-zero, must exist in SGMBSE (4-part key) at save | "Base Number is not exist, please check !"; name blanked; redisplay |
| ERR-09 | SCRN2 | Exam Board Code | When non-blank, must exist in SGMEXB at save | "Exam Board Code is not exist, please check !"; description blanked; redisplay |
| ERR-07 | SCRN2 | GL Interface Number | Must not be zero at save | "GL Interface Number must not be blank !"; redisplay |
| ERR-10 | SCRN2 | GL Interface Number | When non-zero, must exist in SCHGLR at save | "GL Interface Number is not exist, please check !"; redisplay |
| ERR-14 | SCRN2 | GL Wave/Batch | Found GL record must have Wave/batch = 2 | "Interface# is not valid.Pls select interface# with Wave# 2."; description blanked; redisplay |
| ERR-15 | SCRN2 | GST Flag | Must be 'Y' or 'N' at save | "GST flag must be 'Y=withGST or N=withNoGST' !"; redisplay |
| ERR-11 | SCRN2 | Examination Code | In ADD mode, the code must NOT already exist | "Exam Code is already exist, <ADD> is not allowed !"; redisplay |

Removed/commented-out validation: ERR-02 (examination name blank), ERR-04 (base number
zero), ERR-05 (exam board blank). Never referenced: ERR-03 (exam short name blank),
ERR-06 (exam grade code blank).

---

## 7. Data Entities

### Examination Master (SGMEXML1, written via SXM504; SGMEXM read for numbering)

**Purpose:** One record per exam. SGMEXML1 is opened UPDATE-enabled and is the write
target (record-format extension declared in the F-specs; the staged source writes via
the extended record format and updates via the renamed format). SGMEXM (input-only)
supplies the highest-number allocation source. Fields provable from this module's
source: exam number (SXMNUM), exam name (SXMNAM), short name/code (SXMSNM), base number
(SGBNUM), exam board (SXMBRD), GL number (SGLNUM), create id/date/time (SXMCID/SXMCDT/
SXMCTI), update id/date/time (SXMUID/SXMUDT/SXMUTI). Full physical layouts: Unable to
determine from source code (file sources are not staged).

### Exam Extension (SGMEXE)

**Purpose:** One extension record per exam, opened UPDATE-enabled. Fields provable from
this module's source: exam number (SXANUM), status (SXASTS -- 'A' written on add), GST
flag (SXAGST), exam-period reference flag (SXAPRF -- 'Y' written on add, per the
16-Mar-2016 modification). Full layout: Unable to determine from source code.

### Base Master (SGMBSE)

**Purpose:** Course-structure base register; keyed on the four-part base key (base
number + sub-base + category + sub-category); supplies the base name (SGBBSD).
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SGMBSE.pf.

### Exam Board Table (SGMEXB)

**Purpose:** Examination board register (maintained by sibling module SXM500); supplies
the board description (SXMDSC). Read-only. Not staged.

### GL Interface Register (SCHGLR)

**Purpose:** GL interface register; supplies the description (SGLDSC) and the
Wave/batch number (SGLBCH -- must be 2). Read-only. Not staged.

### Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names (SCHNAM) for the audit display. Read-only.
Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM504CL | Controller (SGM580 check + launch with user number 0) | This module |
| SXM504 | Main maintenance program | This module |
| SGM580 | Shared security check (called by the controller) | Available |
| SXM505 | Exam search popup (Cmd03 header) | Not found |
| SXM506 | Print listing program (submitted via SBMPGM on Cmd05) | Not found |
| SBMPGM | Shared batch-print submitter | Available (CTLSRC) |
| SGM510 | Base search popup (Cmd02 detail) | Not found |
| SXM501 | Exam board search popup (Cmd03 detail) | Not found |
| SCH503 | GL interface search popup (Cmd04 detail) | Not found |
| DEV500 | Shared prompt/dialog program (record-not-found prompt) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMEXML1 | Read + Write + Update (keyed, update-enabled) | Exam master write target; definition not staged |
| SGMEXE | Read + Write + Update (keyed, update-enabled) | Exam extension (status/GST/period flag); definition not staged |
| SGMEXM | Read (chain, SETGT *HIVAL + READP for numbering) | Number allocation source; definition not staged |
| SGMBSE | Read (chain, 4-part key) | Base name + save validity; staged in _SUBPROGRAMS |
| SGMEXB | Read (chain) | Board description + save validity; definition not staged |
| SCHGLR | Read (chain) | GL description + wave check; definition not staged |
| SCHUSR | Read (chain x2) | Audit names; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header/footer; staged in _SUBPROGRAMS |
| BLFLD | Read (opened) | Opened in the F-specs but never referenced in the staged code |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM504', minimum level 1; cancel code must be 'OK' or the program is not called |
| Access level | Controlled by the user's level against SXM504 within group 'SCH' |
| Write authority | SGMEXML1 and SGMEXE are opened update-enabled: any user passing the check can add and change exam masters |
| Delete | No delete function (removed 30/07/2012) |
| Audit | Create/update stamps are written, but the user id is the incoming parameter -- always 0 from the menu path (BR-010) |

---

## 10. Error Messages

| Code | Text | Trigger |
|---|---|---|
| 01 | Examination Code must not be blank ! | Header Enter with blank code |
| 02 | Examination Name must not be blank ! | (Commented-out check only -- not raised in live source) |
| 03 | Exam Short Name must not blank ! | Never referenced in the live source |
| 04 | Base Number must not be blank ! | (Commented-out check only -- not raised in live source) |
| 05 | Examination Board Code must not be blank ! | (Commented-out check only -- not raised in live source) |
| 06 | Exam Grade Code must not be blank ! | Never referenced in the live source |
| 07 | GL Interface Number must not be blank ! | Save with zero GL number |
| 08 | Base Number is not exist, please check ! | Save with non-zero base missing from SGMBSE |
| 09 | Exam Board Code is not exist, please check ! | Save with non-blank board missing from SGMEXB |
| 10 | GL Interface Number is not exist, please check ! | Save with GL number missing from SCHGLR |
| 11 | Exam Code is already exist, <ADD> is not allowed ! | Save in ADD mode when the code already exists |
| 12 | Examination Code is not exist, please check ! | Header Enter with a code that has no record |
| 13 | Determine who is using Exam Code before pressing Cmd 05 | DEV500 prompt when the searched code is not in the master |
| 14 | Interface# is not valid.Pls select interface# with Wave# 2. | Save with a GL record whose Wave/batch is not 2 |
| 15 | GST flag must be 'Y=withGST or N=withNoGST' ! | Save with a GST flag other than Y or N |

The messages display on the 60-character red error line (row 19 on SCRN1, row 20 on
SCRN2). Indicators 21-27 highlight the offending fields (21 code, 22 name, 23 add
duplicate, 24 base, 25 board, 26 GL, 27 GST flag).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Creator ID display bug | The detail screen's "Creation By" ID field is loaded from the creation-TIME field (SXMCTI) instead of the creation-ID field (SXMCID) -- the displayed creator number is wrong. The creator NAME is resolved correctly. | BR-006/BR-010 |
| Audit user id always 0 from the menu | Create/update stamps carry user id 0 via the menu path; the real user is not recorded. | BR-010 |
| Blank-field checks removed | Name-blank, base-zero, and board-blank checks are commented out; only the GL number and GST flag have live blank/format checks. | BR-006 |
| Add-mode save path when code not found | The not-found branch writes a new record even when the add flag is not set (number assignment only happens in add mode); header validation makes this path hard to reach, but it exists in the source. | BR-006 |
| SXM505, SXM506, SGM510, SXM501, SCH503 not staged | The search popups and print program behaviour cannot be documented. | BR-003, BR-004, BR-007 |
| Primary file definitions missing | SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR are not staged; layouts and keys cannot be confirmed. | BR-006, BR-008 |
| Unused BLFLD file | A file named BLFLD is opened but never referenced in the staged source. | Technical observation |
| Unreachable code after search | Lines after the search popup's GOTO GETREC are unreachable in the staged source. | BR-003 |
| Wrap-around browsing | Roll keys wrap at both ends of the file. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Fix the creator-ID display** (SXMCTI -> SXMCID) and **capture the real user id**
   for audit stamps.
2. **Decide the not-found save behaviour**: the write branch outside add mode should
   either be removed or guarded.
3. **Reinstate or retire the dead validations** (ERR 02/04/05 commented out; ERR 03/06
   never referenced).
4. **Recover the file definitions** (SGMEXML1, SGMEXE, SGMEXM, SGMEXB, SCHGLR) and the
   search/print programs (SXM505, SXM506, SGM510, SCH503) from the live system before
   migration.
5. **Remove the unused BLFLD file reference** or document its intended purpose.
6. **Replace shared utilities** (DATE10, DAT507, DEV500, SBMPGM) with native IBM i
   services.

---

*End of SXM504 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM504_Exam_Master_Maintenance\SXM504FM.DSPF*
*Business rules traced to local staged source: SXM504.RPG, SXM504CL.CLP, SXM504FM.DSPF, plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS (SGMBSE.pf, SCHUSR.pf, MENUCTL.pf, DEV500.rpg)*
*Document standard: Business View v2 | December 2026*