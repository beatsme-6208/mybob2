# Exam Board Code Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Board Code Maintenance module (SXM500CL/SXM500, S No S454) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module is a two-screen maintenance function over the Examination Board Code table
(SGMEXB). The header screen ("SXM500-1", titled "Maintain Examination Board Table")
shows the board code and its description, browsable code-by-code with the roll keys
(wrapping at both ends), with a code search (Cmd03), a print listing (Cmd05), and an
Add action (Cmd09). The detail screen ("SXM500-2") maintains the full record: board
code, description, exam organizer code (with supplier-name resolution), GST registration
number, commission vendor (with supplier-name resolution), and the create/update audit
trail. Cmd07 accepts/saves; Cmd24 deletes on the detail screen.

**DDS screen references:** SCRN1 (header/browse screen), SCRN2 (detail/maintenance
screen) -- confirmed from local read of
01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500FM.DSPF.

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

The Examination Board Code table holds one record per examination board: its code,
description, the organizing body (exam organizer code, resolved to a supplier name from
the accounts-payable supplier master APSUPP), a GST registration number, and a
commission vendor (also resolved through APSUPP). Every record carries create/update
audit stamps (user id, date, time).

What users can do:

- **Browse** board codes one at a time: Roll-Up reads the next code (wrapping to the
  first at end of file), Roll-Down reads the previous code (wrapping to the last
  before start of file).
- **Search** by code (Cmd03) via the board-code search popup SXM501; the returned code
  loads its description and jumps to the detail screen.
- **Print** the listing (Cmd05) by submitting the batch print program SXM503 through
  SBMPGM.
- **Add** a new code (Cmd09): the detail screen opens in add mode (board code field
  editable), all fields cleared; Cmd07 writes the new record with full audit stamps.
- **Maintain** an existing code: Cmd07 updates the record with update stamps.
- **Delete** the displayed code (Cmd24 on the detail screen).

The organizer and commission vendor codes are validated against the supplier master
(APSUPP) at save time: a non-zero code with no supplier record raises an error. Vendor
codes can also be chosen through the AP vendor search popup (AP0002, vendor type '2' =
expense vendor) via Cmd02 (organizer) and Cmd03 (vendor) on the detail screen.

| Property | Value |
|---|---|
| Module Name | Exam Board Code Maintenance |
| S No | S454 |
| Primary Program | SXM500 |
| Controller | SXM500CL |
| Screen File | SXM500FM (record formats SCRN1, SCRN2) |
| Primary Database File | SGMEXB -- Examination Board Code table (opened UPDATE-enabled; WRITE/UPDATE/DELETE) |
| Related Files | APSUPP (supplier master, organizer/vendor names), SCHUSR (user names for audit display), MENUCTL (system control) |
| Business Area | Music School Administration -- Exam |

---

## 2. How to Access This Module

This module is accessed from the Exam area of the Music School Administration menu. The
exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | SXM500CL retrieves the current user profile and calls SGM580 with group 'SCH', program name 'SXM500', minimum level 1 |
| 3 | If the security check fails (cancel code not 'OK'), the controller ends without calling the program |
| 4 | The controller calls SXM500 with the user-number parameter (always 0 from this controller) |
| 5 | The board-code browse screen opens |

Authentication pattern: same SGM580 pattern as the other Exam modules -- group 'SCH',
PRGNM = 'SXM500', MINLVL = 1, cancel-code gate.

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM500-User-Stories.md.

- **US-001:** Reach the board-code maintenance under security check
- **US-002:** Browse board codes one at a time (roll keys, with wrap-around)
- **US-003:** Search for a board code (Cmd03)
- **US-004:** Add a new board code (Cmd09 + Cmd07)
- **US-005:** Maintain an existing board code (Cmd07)
- **US-006:** Delete a board code (Cmd24)
- **US-007:** Print the board-code listing (Cmd05)

---

## 4. Business Rules

### BR-001: The Controller Enforces a Security Check Before Launch

**Rule:** SXM500CL retrieves the running user profile and calls SGM580 with group
'SCH', the user id, minimum level 1, and program name 'SXM500'. If the returned cancel
code is not 'OK', the controller ends -- the maintenance program is never called. The
controller then calls SXM500 with its user-number parameter, which this controller
always passes as 0.

Source: SXM500CL.CLP lines 20-29 (RTVUSRPRF; CALL PGM(SGM580) PARM('SCH' &ASUSR
&MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF CANCOD <> 'OK' GOTO END;
CALL PGM(SXM500) PARM(&INNBR), &INNBR VALUE(0)).

---

### BR-002: The Header Screen Browses Codes One at a Time with Wrap-Around

**Rule:** On the header screen the record shown is the board code typed/selected plus
its description. Roll-Up reads the NEXT board code from the file (wrapping to the first
code when the end of file is passed); Roll-Down reads the PREVIOUS code (wrapping to
the last code when the start of file is passed). Pressing Enter validates the code:
blank raises "Examination Board Code must not be blank !"; a code with no record raises
"Examination Board Code is not exist, please check !"; a code that exists shows its
description. Cmd01 exits.

Source: SXM500.RPG lines 92-101 (indicator 88: READ SGMEXB; at end: EXMCDE blank,
SETLL, READ -- wrap), lines 103-112 (indicator 89: READP; before start: EXMCDE =
*HIVAL, SETGT, READP -- wrap), lines 114-130 (Enter validation ERR 01/ERR 04); DSPF
lines 9-10 (ROLLUP(88), ROLLDOWN(89)).

---

### BR-003: Cmd03 Searches by Code and Jumps to the Detail Screen

**Rule:** On the header screen, Cmd03 opens the board-code search popup SXM501 with the
current code. If the popup returns a code, the header code is replaced, the record is
loaded (description and all detail fields via ASSVAL), and the detail screen opens
directly. If the popup returns blank, the screen redisplays. (On the DETAIL screen the
same Cmd03 key searches the commission vendor through AP0002 instead -- see BR-007.)

Source: SXM500.RPG lines 47-59 (KC: CALL 'SXM501' PARM INCDE; blank -> START; else
EXMCDE = INCDE, EXSR ASSVAL, GOTO TAG02); DSPF SCRN1 CF03 and hint "Cmd 03 = Srch Exam
Brd Code".

---

### BR-004: Cmd05 Submits the Print Listing

**Rule:** On the header screen, Cmd05 calls SBMPGM (the shared batch-print submitter)
with program name 'SXM503', which produces the board-code listing; the screen then
redisplays. What SXM503 prints: Unable to determine from source code (program not
staged).

Source: SXM500.RPG lines 63-67 (KE: CALL 'SBMPGM' PARM 'SXM503' PGMNAM 10); DSPF SCRN1
CF05 and hint "Cmd 05 = Print".

---

### BR-005: Cmd09 Opens the Detail Screen in Add Mode

**Rule:** On the header screen, Cmd09 switches the module to ADD mode: the add flag is
set to 'A', indicator 28 turns on (the detail screen's board-code field becomes
editable), and every field is cleared (code, description, organizer, GST registration,
vendor, and all audit fields). The detail screen opens. The header screen's Enter
validation is bypassed while in add mode flow.

Source: SXM500.RPG lines 71-90 (KI: MOVEL 'A' ADDFLG, SETON 28, clear all fields, GOTO
TAG02); DSPF SCRN2 lines 146-151 (EXMCDE protected when N28, unprotected in add mode).

---

### BR-006: Cmd07 Saves -- Update, Add, or Duplicate-Error

**Rule:** Cmd07 on the detail screen saves the record:

- The organizer code (when non-zero) must exist in the supplier master (APSUPP), else
  "Organiser code is not exist, please check !" (indicator 23 field highlight).
- The commission vendor (when non-zero) must exist in the supplier master, else
  "Commission Vendor is not exist, please check !" (indicator 24). When the vendor is
  zero its name is cleared.
- The board code is then chained on SGMEXB:
  - FOUND and the add flag is set -> error "Exam Board Code is already exist, <ADD> is
    not allowed !" -- nothing is written.
  - FOUND (normal edit) -> the record is UPDATED with the new description, organizer,
    GST number, and vendor, plus the update stamp (update user id = the incoming user
    number, update date/time = today's date and current time).
  - NOT FOUND -> a new record is WRITTEN with the create stamp (create user id = the
    incoming user number, create date/time = today's date and current time) and the
    update stamp; the add flag is cleared and add mode ends.

After any save path the screen returns to the header.

Source: SXM500.RPG lines 209-233 (organizer/vendor validity ERR 05/ERR 06), lines
240-290 (Cmd07: CHAIN 10; N10 = found: ADDFLG 'A' -> ERR 07, else UPDAT RSGMEXB with
update stamp; 10 = not found: create stamp + WRITERSGMEXB, clear ADDFLG, SETOF 28).

Note (OPM chain convention used throughout this codebase): the chain result indicator
turns ON when the record is NOT found; the N10 branch is therefore the FOUND branch.

---

### BR-007: Cmd02/Cmd03 on the Detail Screen Search Vendors via AP0002

**Rule:** On the detail screen, Cmd02 searches the EXAM ORGANIZER code and Cmd03
searches the COMMISSION VENDOR code, both through the AP vendor-search popup AP0002
with vendor type '2' (expense vendor). The popup returns a vendor number; a returned
zero clears the description, otherwise the supplier name is resolved from APSUPP (blank
when no supplier record). The user may also type the codes directly.

Source: SXM500.RPG lines 147-160 (KB: VTYPE='2', CALL 'AP0002' PARM VTYPE ORGNUM,
APSUPP chain -> ORGDSC), lines 166-179 (KC: same for COMVDR/VDRDSC); DSPF SCRN2 hints
"Cmd 02 = Srch Organizer" / "Cmd 03 = Srch Vendor".

---

### BR-008: Cmd24 Deletes the Displayed Board Code

**Rule:** On the detail screen, Cmd24 chains SGMEXB on the current board code; when the
record exists it is DELETED and the screen returns to the header. When no record exists
nothing happens. There is NO confirmation prompt in the staged source -- the delete is
immediate.

Source: SXM500.RPG lines 183-187 (KY: EXMCDE CHAIN SGMEXB 99; N99 DELET SGMEXB; GOTO
START).

---

### BR-009: The Detail Screen Shows the Full Record with Resolved Names and Audit Trail

**Rule:** Whenever a code is loaded (search result, roll to a code, or add mode), the
ASSVAL subroutine fills the screen: board code, description, organizer code + supplier
name (APSUPP, blank when missing), GST registration number, commission vendor + supplier
name, and the audit trail: creator id + name (SCHUSR, blank when missing), creation
date (YMD -> DMY via DAT507) + time, updater id + name, update date + time. The audit
names are display-only lookups; a missing user id leaves the name blank.

Source: SXM658-style ASSVAL at SXM500.RPG lines 299-345; DSPF SCRN2 field positions.

---

### BR-010: Audit User Ids Come from the Incoming Parameter -- Always 0 from the Menu

**Rule:** Create/update stamps use the incoming user-number parameter (INNUMB). The
menu controller always passes 0 for this parameter, so records created or updated
through the menu carry user id 0 in the audit fields; the corresponding creator/updater
names resolve blank (no SCHUSR record for id 0). The actual creating user's identity is
therefore NOT captured in the audit trail via the menu path.

Source: SXM500.RPG lines 22-23 (PARM INNUMB 50), 261/281/284 (Z-ADD INNUMB to
SXBUID/SXBCID), 338-344 (SCHUSR chains); SXM500CL.CLP line 8 (&INNBR VALUE(0)) and
line 29 (PARM(&INNBR)).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu via SXM500CL] --> B[SGM580 security check group SCH]
    B -- cancel code not OK --> Z[Controller ends, program not called]
    B -- OK --> C[SXM500: header screen SCRN1, INNUMB = 0]
    C --> D{User action on SCRN1}
    D -- Cmd01 --> H[Program ends]
    D -- Cmd03 --> E[Search popup SXM501]
    E -- code returned --> F[Load record, open detail SCRN2]
    E -- blank --> C
    D -- Cmd05 --> P[SBMPGM submits print program SXM503] --> C
    D -- Cmd09 --> N[Add mode: clear fields, open detail SCRN2]
    D -- Roll Up / Roll Down --> R[Next / previous code with wrap-around] --> C
    D -- Enter --> V{Code valid?}
    V -- blank --> C2[Error: code must not be blank] --> C
    V -- not found --> C3[Error: code is not exist] --> C
    V -- found --> C4[Show description] --> C
    D -- Cmd07 --> F
    F --> G{User action on SCRN2}
    G -- Cmd01 --> C
    G -- Cmd02 / Cmd03 --> W[AP0002 vendor search, resolve names] --> G
    G -- Cmd24 --> X[Delete record, return to header] --> C
    G -- Cmd07 --> S{Save checks}
    S -- organizer or vendor missing --> G
    S -- code exists and add flag --> G2[Error: already exist, ADD not allowed] --> G
    S -- code exists, edit --> U[Update record with update stamp] --> C
    S -- code new --> Wt[Write record with create and update stamps] --> C
```

Narrative:

1. The controller runs the SGM580 security check, then calls SXM500 with user number 0.
2. The header screen browses codes (typed, searched, or rolled). Enter validates the
   code; Cmd07 (or a search hit) opens the detail screen.
3. The detail screen maintains the full record: organizer/vendor searches, GST number,
   audit display. Cmd07 saves (add or update), Cmd24 deletes, Cmd01 returns.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| ERR-01 | SCRN1 | Exam Board Code | Must not be blank on Enter | "Examination Board Code must not be blank !"; redisplay |
| ERR-04 | SCRN1 | Exam Board Code | Must exist in SGMEXB on Enter | "Examination Board Code is not exist, please check !"; redisplay |
| ERR-05 | SCRN2 | Exam Organizer Code | When non-zero, must exist in APSUPP at save | "Organiser code is not exist, please check !"; name blanked; redisplay |
| ERR-06 | SCRN2 | Commission Vendor | When non-zero, must exist in APSUPP at save | "Commission Vendor is not exist, please check !"; redisplay |
| ERR-07 | SCRN2 | Exam Board Code | In ADD mode, the code must NOT already exist | "Exam Board Code is already exist, <ADD> is not allowed !"; redisplay |

Removed/commented-out validation (source columns show the block commented out):
blank checks for the board code (ERR-01 text reused), description (ERR-02 "Description
must not be blank !"), and organizer code (ERR-03 "Exam Organizer must not be blank !")
on the detail screen. ERR-08 ("Miscellaneous Header must be updated first !") and
ERR-09 ("Code Keyed in is not valid !") are defined in the message table but never
referenced in the live source.

---

## 7. Data Entities

### Examination Board Code Table (SGMEXB)

**Purpose:** The central data store: one record per examination board. OPENED FOR
UPDATE in this module (WRITE/UPDATE/DELETE -- the only write-capable file in this
batch). Fields provable from this module's source: board code (SXMBRD), description
(SXMDSC), organizer code (SXORGC), GST registration number (SXMGST), commission vendor
(SXMVDR), create id/date/time (SXBCID/SXBCDT/SXBCTI), update id/date/time (SXBUID/
SXBUDT/SXBUTI). Full physical layout: Unable to determine from source code (file source
is not staged).

### AP Supplier Master (APSUPP)

**Purpose:** Accounts-payable supplier register; resolves organizer and vendor codes to
names (ASNAME). Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\APSUPP.pf.

### Staff/User File (SCHUSR)

**Purpose:** Resolves user ids to names (SCHNAM) for the audit-trail display.
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf.

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (CTLCTR) and screen footer title (CTLSCR).
Read-only. Staged at 01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM500CL | Controller (SGM580 check + launch with user number 0) | This module |
| SXM500 | Main maintenance program | This module |
| SGM580 | Shared security check (called by the controller) | Available |
| SXM501 | Board-code search popup (Cmd03 on header) | Not found |
| SXM503 | Print listing program (submitted via SBMPGM on Cmd05) | Not found |
| SBMPGM | Shared batch-print submitter | Available (CTLSRC) |
| AP0002 | AP vendor search popup (Cmd02/Cmd03 on detail, type '2') | Not found (README: possibly MMSRC/CTLSRC -- check at runtime) |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD <-> DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMEXB | READ + WRITE + UPDATE + DELETE (keyed, update-enabled) | Central entity; definition not staged |
| APSUPP | Read (chain by supplier code) | Organizer/vendor names; staged in _SUBPROGRAMS |
| SCHUSR | Read (chain by user id) | Audit names; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header/footer; staged in _SUBPROGRAMS |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 in the controller: group 'SCH', program 'SXM500', minimum level 1; cancel code must be 'OK' or the program is not called |
| Access level | Controlled by the user's level against SXM500 within group 'SCH' |
| Write authority | SGMEXB is opened update-enabled: any user who passes the security check can add, change, and delete board codes |
| Delete | Cmd24 deletes immediately with NO confirmation prompt (documented risk) |
| Audit | Create/update stamps are written, but the user id is the incoming parameter -- always 0 from the menu path (BR-010) |

---

## 10. Error Messages

| Code | Text | Trigger |
|---|---|---|
| 01 | Examination Board Code must not be blank ! | Header Enter with blank code |
| 02 | Description must not be blank ! | (Commented-out check only -- not raised in live source) |
| 03 | Exam Organizer must not be blank ! | (Commented-out check only -- not raised in live source) |
| 04 | Examination Board Code is not exist, please check ! | Header Enter with a code that has no record |
| 05 | Organiser code is not exist, please check ! | Save with non-zero organizer code missing from APSUPP |
| 06 | Commission Vendor is not exist, please check ! | Save with non-zero vendor code missing from APSUPP |
| 07 | Exam Board Code is already exist, <ADD> is not allowed ! | Save in ADD mode when the code already exists |
| 08 | Miscellaneous Header must be updated first ! | Never referenced in the live source |
| 09 | Code Keyed in is not valid ! | Never referenced in the live source |

The messages display on the 60-character red error line (row 19 on SCRN1, row 20 on
SCRN2). Indicators 21-24 highlight the offending fields (21 code, 22 description, 23
organizer, 24 vendor).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Delete has no confirmation | Cmd24 deletes the displayed board code immediately; a slip of the key destroys the record. | BR-008 |
| Audit user id always 0 from the menu | The controller passes user number 0, so the create/update audit trail cannot identify the real user via the menu path. | BR-010 |
| Blank-field checks removed | Description and organizer blank-checks are commented out in the staged source; records with blank description or zero organizer can be saved. | BR-006 |
| SXM501, SXM503, AP0002 not staged | The search popup, print program, and vendor search behaviour cannot be documented. | BR-003, BR-004, BR-007 |
| Primary file definition missing | SGMEXB is not staged; complete layout and keys cannot be confirmed. | BR-006 |
| Unused error texts | ERR 08/09 are defined but never raised; the MISNUM field on the detail screen is displayed but never populated -- residue of a removed miscellaneous-header check. | Validation |
| Wrap-around browsing | Roll keys wrap at both ends of the file; users may not expect the first code to follow the last. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Add a delete confirmation** and consider soft-delete or audit-logged deletes.
2. **Capture the real user id** for audit stamps (resolve from MENUPRF/QUSER inside the
   program, or have the controller pass it).
3. **Reinstate the blank-field checks** (description, organizer) if business rules
   still require them, or remove the dead ERR 02/03/08/09 texts.
4. **Recover SXM501, SXM503, AP0002 and the SGMEXB definition** from the live system
   before migration.
5. **Clarify the MISNUM field** (displayed, never populated, ND-protected) -- remove or
   reinstate its source.
6. **Replace shared date utilities** (DATE10, DAT507) with native IBM i RPG IV date
   handling.

---

*End of SXM500 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM500_Exam_Board_Code_Maintenance\SXM500FM.DSPF*
*Business rules traced to local staged source: SXM500.RPG, SXM500CL.CLP, SXM500FM.DSPF, plus staged reference files in 01_SOURCE_FILE\_SUBPROGRAMS (APSUPP.pf, SCHUSR.pf, MENUCTL.pf)*
*Document standard: Business View v2 | December 2026*