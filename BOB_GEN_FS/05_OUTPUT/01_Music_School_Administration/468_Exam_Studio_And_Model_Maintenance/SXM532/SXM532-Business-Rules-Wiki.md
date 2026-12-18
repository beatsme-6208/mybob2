# Exam Studio & Model Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Exam
Studio & Model Maintenance module (S468, SXM532CL / SXM532) in plain business language.
It is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains which instrument models are available for examination in which
studio of which school/store. Each record ties a store/school, a studio, an instrument
type, and an instrument model together into one availability record with a status
(A = Active, I = Inactive). From a search screen the user can locate a record (by
typing the keys directly, by the Studio & Model search screen, by the store/studio
search, or by rolling through existing records), review it on a detail screen, change
its description and status, add a new record, or delete one. Every change is validated
(store existence, studio existence, instrument type/base existence, model entry, school
access authority, status value) and stamped with the signed-on user's number and the
system date/time.

**DDS screen references:** SCRN1 (search screen), SCRN2 (maintenance detail screen) --
confirmed from local read of
01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\SXM532FM.DSPF. Screen titles:
"Maintain Exam Studio&Model Availability" (SXM532-1 / SXM532-2).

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

The Exam Studio & Model Maintenance module maintains exam studio and instrument model
availability records. Each record identifies one instrument model available for exam
use in one studio of one store/school, and carries:

- Store/School number and description;
- Studio number and studio description;
- Instrument type (numeric) and its base classification name (from the base
  classification search);
- Instrument model (free text, part of the record key);
- Instrument description (free text, changeable);
- Record status: 'A' (Active) or 'I' (Inactive);
- Created By/Date/Time and Updated By/Date/Time audit fields.

The user can:

- on the search screen (SCRN1), type a Store/School number, Studio number, Instrument
  Type, and Instrument Model and press Cmd07 (Accept) to load the matching record for
  change -- the record must exist;
- press Cmd02 to open the Store-Studio-Model search screen (SXM533) and pick a
  combination, which returns the store, studio, type, and model keys;
- press Cmd03 to open the Studio Master search (SRM504) and pick a store/studio, which
  fills the store number (and studio number on the detail screen);
- press Cmd04 to open the Base Classification search (SGM539), which fills the
  instrument base name;
- use the Roll up / Roll down keys to step to the first / previous / next / last
  availability record in file order (wrapping at the ends) and reposition the screen
  on it;
- press Cmd09 to start a new record (Add mode: all fields cleared, identity fields
  unlocked);
- on the detail screen (SCRN2), review the record with its create/update audit trail,
  change the Instrument Description and Record Status, then press Cmd07 (Accept) to
  save;
- press Cmd24 (Delete) on the detail screen to delete the record (change mode only);
- press Cmd01 to return / exit.

Fields are protect-controlled by mode: on the detail screen the store, studio,
instrument type, and instrument model fields are enterable only in Add mode; in change
mode only the description and record status can be keyed.

| Property | Value |
|---|---|
| Module Name | Exam Studio & Model Maintenance (S468) |
| Primary Program | SXM532 |
| Controller | SXM532CL |
| Screen File | SXM532FM (SCRN1/SCRN2) |
| Primary Database File | SXMSTD -- Exam Studio & Model availability records (read, add, change, delete) |
| Related Files | TBLSTR (Store/School table), SGMSTD (Studio Master), SGMBSE (Studio Base classification), SCHUSR (School User Master), MENUCTL (System Control), SCHUAL (declared but commented out since 07/2007) |
| Business Area | Music School Administration -- Examination |

---

## 2. How to Access This Module

This module is accessed from the Examination area of the Music School Administration
menu. The exact menu option number was not confirmed from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Exam Studio & Model Maintenance |
| 3 | Select the option; the system runs SXM532CL |
| 4 | SXM532CL checks the School User registration via SGM580 (minimum level 1, program 'SXM532') and resolves the user number and authorised store number |
| 5 | If authorised, SXM532 is called with the user number and store number; the search screen opens with the authorised store pre-set |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SXM532-User-Stories.md.

- **US-001:** Secure access to Exam Studio & Model Maintenance
- **US-002:** Locate a studio-model availability record (search screens, roll keys)
- **US-003:** Add a new studio-model availability record
- **US-004:** Change a record's description and status
- **US-005:** Delete a studio-model availability record

---

## 4. Business Rules

### BR-001: School User Authentication and Store Context

**Rule:** Only registered School Users with access level 1 or higher can open this
module. The controller retrieves the IBM i user profile and calls SGM580 with program
name 'SXM532' and minimum level 1. If the check fails (result not 'OK'), the program
ends silently. When it passes, SXM532 is called with the resolved user number and the
authorised store number; the store number becomes the initial value on the search
screen (its short description is looked up from the Store/School table).

Source: SXM532CL.CLP lines 13, 20-29 (PRGNM='SXM532', CALL SGM580 'SCH' MINLVL=1,
IF &CANCOD *NE 'OK' GOTO END, CALL SXM532 PARM(&INNBR &STRNUM)); SXM532.RPG lines
81-84 (STRNO CHAINTBLSTR; STRDSC = store short name when found).

### BR-002: Per-School Access Check Whenever the Store Is Re-keyed or Loaded

**Rule:** Whenever a store number is resolved on the screen (by search or by roll-key
browsing), the program calls SGM527 (authorised school access check) with the signed-on
user number and the store number. If the result is not 'Y', the message "You are not
authorised to access this school." is shown and the search screen is re-displayed.
(A March 2007 change replaced a direct read of the school-user-authorisation file with
this utility call.)

Source: SXM532.RPG lines 164-175 (Cmd03 path: CALL SGM527, OUTCDA <> 'Y' -> ERR,10,
GOTO START), lines 269-281 (roll/load path: same check, marker "07032C" replacing the
commented-out CHAIN SCHUAL).

### BR-003: Adding a Record Requires School Access Authority

**Rule:** When saving in Add mode, the program re-checks the user's authority for the
target store via SGM527. If the result is not 'Y', the add is refused with "You're not
authorised to <ADD> record for this school !" and the detail screen stays open.

Source: SXM532.RPG lines 526-539 (Cmd07 save path, ADDFLG <> blank: CALL SGM527;
OUTCDA <> 'Y' -> ERR,13, SETON 21, GOTO TAG02).

### BR-004: Store-Studio-Model Search (Cmd02)

**Rule:** Cmd02 opens the Store-Studio-Model search screen (SXM533), which returns a
store number, studio number, instrument type, and instrument model. If nothing is
returned, the search screen is re-displayed blank. If a store is returned, the program
chains the availability file on all four key parts: when the record exists it is loaded
onto the detail screen for change; when it does not exist, "Instrument Model does not
exist, please check !" is shown and the search screen is re-displayed.

Source: SXM532.RPG lines 98-133 (CALL SXM533 par STRNO/STDNO/ITYPE/MODEL; STRNO=0 ->
GOTO START; RTRSTD CHAIN SXMSTD: found -> ASSVAL + TAG02; not found -> ERR,8, GOTO
START). SXM533 source is not staged; interface documented from the call only.

### BR-005: Studio Search (Cmd03)

**Rule:** Cmd03 opens the Studio Master search (SRM504), which returns a store number
and studio number. When both are non-zero they replace the screen's store/studio keys;
the school access check (SGM527) then applies -- failure shows "You are not authorised
to access this school.". On the search screen the store description is filled and the
screen re-displays; on the detail screen the store and studio descriptions are filled
and the detail screen re-displays. A store that is not in the Store/School table shows
"Store / School not exist, please check !".

Source: SXM532.RPG lines 138-178 (SCRN1: STRNO CHAINTBLSTR -> ERR,2; CALL SRM504;
CALL SGM527 -> ERR,10; GOTO START), lines 373-421 (SCRN2: same search, fills STRDSC
and SDSC from TBLSTR/SGMSTD, GOTO TAG02).

### BR-006: Base Classification Search (Cmd04)

**Rule:** Cmd04 opens the Base Classification search/selection screen (SGM539) for the
current instrument type. It returns the base code, category, sub-category, and the
selected base name; the Instrument Base field is filled with the returned name. On the
detail screen the program additionally chains the Studio Base file on type + base +
category + sub-category and displays the base name.

Source: SXM532.RPG lines 184-194 (SCRN1: CALL SGM539 par ITYPE/SBASE/CAT/SCAT/PASSIN;
STDBAS = PASSIN; GOTO START), lines 426-440 (SCRN2: same call plus RTRBSE CHAIN
SGMBSE -> STDBAS = base name; GOTO TAG02).

### BR-007: Record Identification Validation

**Rule:** Before a record can be loaded, displayed, or saved, the identity keys are
validated in order: the store must not be zero ("Store / School must not be blank !")
and must exist in the Store/School table ("Store / School not exist, please check !");
the studio must not be zero ("Studio cannot be blank !") and must exist in the Studio
Master for that school ("Studio specified does not exist in the school !"); the
instrument type must not be zero ("Studio Type must not be blank !") and must resolve
through the base classification ("Studio Type does not exist, please check !"); the
instrument model must not be blank ("Instrument Model must not be blank !"). Each
failure highlights the offending field and re-displays the current screen.

Source: SXM532.RPG lines 250-318 (load path: ERR,1 to ERR,7), lines 457-509 (detail
save path: identical checks, ERR,1 to ERR,7).

### BR-008: Roll-Key Browsing of Availability Records

**Rule:** The Roll up / Roll down keys step through the availability file in record
order: Roll up loads the first record (and wraps to the first when already at the
start), Roll down loads the last record (wrapping to the last when at the end). Each
loaded record is filled onto the screen with store, studio, type, and model, and the
descriptions are resolved from the Store/School table and Studio Base file; the store
access check and identification validation of BR-002/BR-007 then apply.

Source: SXM532.RPG lines 208-227 (Roll up: Z-ADD0 STRNO, SETLL + READ SXMSTD), lines
229-248 (Roll down: READP with *HIVAL + SETGT), lines 250-326 (shared validation);
SXM532FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-009: Record Status Must Be 'A' or 'I'

**Rule:** On the detail screen the Record Status field accepts only 'A' (Active) or 'I'
(Inactive). Any other value is rejected with "Please key in only 'A' or 'I' !".

Source: SXM532.RPG lines 519-524 (RECSTS <> 'A' AND <> 'I' -> ERR,11, SETON 25, GOTO
TAG02); SXM532FM.DSPF line 162 ("( A=Active, I=Inactive )").

### BR-010: Save Writes or Updates With Full Audit Stamp

**Rule:** On Cmd07 (Accept) from the detail screen the program chains the
availability file on the four-part key (store + studio + type + model): when the record
exists it is UPDATED -- only the instrument description and record status change, plus
the Updated By/Date/Time stamp; when it does not exist a new record is WRITTEN with all
key fields plus Created and Updated By/Date/Time stamps. The audit user is the user
number passed from the controller (resolved by SGM580); the audit date is the current
system date converted from YYYYMMDD display form by DAT507; the audit times are the
current system time. After a successful save the add flag is cleared and the program
returns to the search screen.

Source: SXM532.RPG lines 541-599 (RTRSTD CHAIN SXMSTD indicator 10: found -> UPDATR
with SXIDSC/SXISTS + update stamp; not found -> WRITERSXMSTD with all fields + create
and update stamps; SETOF 14, ADDFLG cleared, GOTO START).

### BR-011: Delete Only in Change Mode via Cmd24

**Rule:** Cmd24 (Delete) is processed only when the add flag is blank (i.e. an existing
record is loaded, not Add mode). The program chains the availability file on the
four-part key and, when the record exists, deletes it and returns to the search screen.
The former duplicate-key existence check for add was commented out of the source in
March 2007 (see Technical Observations).

Source: SXM532.RPG lines 446-453 (ADDFLG = blank: RTRSTD CHAIN SXMSTD; found ->
DELETSXMSTD; GOTO START), lines 511-517 (commented-out duplicate check, marker
"07032C").

### BR-012: Record-Gone Warning on Display

**Rule:** After the identity checks pass, the program re-chains the availability file
for the loaded record. If the record is no longer present (for example deleted by
another user), a message box (DEV500) shows "Determine who is using the record before
pressing Cmd 05" for program SXM532 / file SXMSTD. Pressing the returned command key
'1' returns to the search screen; any other response retries the chain.

Source: SXM532.RPG lines 330-350 (GETREC: RTRSTD CHAIN SXMSTD 9998; not found -> CALL
DEV500 with WRNMSG = ERR,9; CMDKEY = '1' -> GOTO START, else GOTO GETREC).

### BR-013: Creator / Updater Name Resolution

**Rule:** The detail screen shows who created and last updated the record. The program
resolves the Created By and Updated By user numbers against the School User Master and
displays the user names; creation and update dates stored as YYYYMMDD are converted to
DD/MM/YYYY for display by DAT507.

Source: SXM532.RPG lines 629-656 (ASSVAL: CREID/CRETIM/CREDTE and UPDID/UPDTIM/UPDDTE
from the record, DAT507 YMD->DMY conversions; SXICID and SXIUID CHAIN SCHUSR ->
CRENAM/UPDNAM = SCHNAM, blank when not found).

### BR-014: Screen Date and Time Display

**Rule:** The system date shown at the top of each screen (with century) is retrieved
at startup by DATE10; stored dates are converted for display through the shared date
utility DAT507 (YMD to DMY).

Source: SXM532.RPG lines 51-55 (CALL DATE10 par SCDATE; TIME TTIME), lines 560-567,
581-592, 632-647 (DAT507 conversions); SXM532FM.DSPF lines 36-44 (Date/Time display
fields).

### BR-015: Field Protection Reflects Add vs Change Mode

**Rule:** On the detail screen the Store/School Number, Studio Number, Exam Instrument
Type, and Instrument Model fields are enterable only in Add mode (the add function key
and these fields are governed by the same indicator, set when Cmd09 is pressed). In
change mode those fields are protected and only the Instrument Description and Record
Status can be keyed, so the identity of an existing availability record cannot be
changed through this module.

Source: SXM532.RPG line 202 (Cmd09: SETON 14); SXM532FM.DSPF lines 15-19
(CF keys), line 167 and 175-204 (STRNO/STDNO/ITYPE/MODEL under indicator-14 protection
and print-only display attributes); SXM532.RPG lines 362-367 (Cmd01 from detail
clears indicator 14 and the add flag).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Exam Studio and Model Maintenance] --> B{SGM580 School User check, minimum level 1, program SXM532}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SXM532 called with user number and store number, SCRN1 opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd02 studio and model search --> G[SXM533 pick or cancel]
    G -- record found --> H[Load record, open SCRN2 in change mode]
    G -- not found --> I[Error: model does not exist] --> E
    E -- Cmd03 studio search --> J[SRM504 pick, SGM527 school access check] --> E
    E -- Cmd04 base search --> K[SGM539 pick fills instrument base] --> E
    E -- Roll up or down --> L[Step to adjacent availability record, validate, access check] --> E
    E -- Cmd09 Add --> M[Clear all fields, open blank SCRN2 in add mode]
    E -- Cmd07 Accept with keys --> N{Identity checks and record exists?}
    N -- no --> O[Show error message, stay on SCRN1] --> E
    N -- yes --> H
    M --> P{User action on SCRN2}
    H --> P
    P -- Cmd01 --> D
    P -- Cmd24 Delete in change mode --> Q[Chain record, delete if found, return to SCRN1]
    P -- Cmd03 or Cmd04 --> R[Refill descriptions from searches] --> P
    P -- Cmd07 Accept --> S[Validate identity, status A or I, add authority]
    S -- any failure --> T[Show error message, stay on SCRN2] --> P
    S -- valid --> U[Update existing or Write new record with audit stamp]
    U --> V[Clear add flag, return to SCRN1] --> E
```

Narrative:

1. SXM532CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently. On success it passes the user number and authorised store
   number to SXM532.
2. SCRN1 is the search screen: type store, studio, instrument type, and model and press
   Cmd07 (Accept) to change an existing record, or use Cmd02/Cmd03/Cmd04/roll keys to
   find one, or Cmd09 to add a new one.
3. SCRN2 shows the full record with audit trail; Cmd07 validates and saves (update or
   add), Cmd24 deletes in change mode, Cmd01 returns to SCRN1.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | Controller | School User registration | SGM580 with MINLVL=1 for program 'SXM532' | Program ends silently, no screen shown |
| V-002 | SCRN1/SCRN2 | Store / School number | Not zero; must exist in Store/School table | "Store / School must not be blank !" / "Store / School not exist, please check !" |
| V-003 | SCRN1/SCRN2 | School access authority | SGM527 returns 'Y' for the user + store | "You are not authorised to access this school." |
| V-004 | SCRN1/SCRN2 | Studio number | Not zero; must exist in Studio Master for the school | "Studio cannot be blank !" / "Studio specified does not exist in the school !" |
| V-005 | SCRN1/SCRN2 | Instrument type | Not zero; must resolve via base classification | "Studio Type must not be blank !" / "Studio Type does not exist, please check !" |
| V-006 | SCRN1/SCRN2 | Instrument model | Not blank | "Instrument Model must not be blank !" |
| V-007 | SCRN1 Cmd02 | Picked combination | Must exist in the availability file | "Instrument Model does not exist, please check !" |
| V-008 | SCRN2 | Record status | Must be 'A' or 'I' | "Please key in only 'A' or 'I' !" |
| V-009 | SCRN2 (Add mode save) | School access authority for add | SGM527 returns 'Y' | "You're not authorised to <ADD> record for this school !" |
| V-010 | SCRN1 display | Loaded record still present | Re-chain of the four-part key | DEV500 message box "Determine who is using the record before pressing Cmd 05" |

---

## 7. Data Entities

### Exam Studio & Model Availability (SXMSTD)

**Purpose:** The central data store. Each record ties a store/school, studio,
instrument type, and instrument model together into one availability record with a
description, a status ('A'/'I'), and full create/update audit fields. Read, added,
changed, and deleted by this module. Fields confirmed from usage: Store Number, Studio
Number, Instrument Type, Instrument Model (all four form the key), Description,
Record Status, Created By/Date/Time, Updated By/Date/Time. Complete layout: Unable to
determine from source code (SXMSTD file source is not staged).

### Store/School Table (TBLSTR)

**Purpose:** Register of stores/schools. Read-only; chained by the store number to
validate the store and to fill the store short description. Not staged; the physical
key layout of TBLSTR is Unable to determine from source code.

### Studio Master (SGMSTD)

**Purpose:** Register of studios per school. Read-only; chained by store + studio to
validate the studio and to fill the studio description. Not staged.

### Studio Base Classification (SGMBSE)

**Purpose:** Base classification for instrument types. Read-only; chained by
instrument type + base + category + sub-category to fill the instrument base name.
Not staged.

### School User Master (SCHUSR)

**Purpose:** Resolves Created By / Updated By user numbers to user names on the detail
screen. Read-only; staged in _SUBPROGRAMS.

### System Control (MENUCTL)

**Purpose:** Screen header and footer text. Read-only; staged in _SUBPROGRAMS.

### School User Access (SCHUAL)

**Purpose:** Declared in earlier versions for the school access check; the file
declaration and its read were commented out by the March 2007 change and replaced by
the SGM527 utility call. Not used by the current staged body.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SXM533 | Store-Studio-Model search screen (Cmd02) | Not found (not staged) |
| SRM504 | Studio Master search (Cmd03) | Available (staged in _SUBPROGRAMS) |
| SGM527 | Authorised school access check | Available (staged in _SUBPROGRAMS) |
| SGM539 | Base Classification search/selection (Cmd04) | Available (staged: SGM537_Course_Base_Administration) |
| SGM580 | School User authentication gate (MINLVL=1), called by SXM532CL | Available (SCSRC, staged: SGM534_Opening_Hours_Administration) |
| DEV500 | Message-box display for the record-gone warning | Available (CTLSRC) |
| DATE10 | Current screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SXMSTD | Read, add, change, delete (keyed on Store + Studio + Type + Model) | Primary entity; not staged |
| TBLSTR | Read (chained by store number) | Store description; not staged |
| SGMSTD | Read (chained by store + studio) | Studio description; not staged |
| SGMBSE | Read (chained by type + base + category + sub-category) | Base name; not staged |
| SCHUSR | Read (chained by user number) | User-name resolution; staged in _SUBPROGRAMS |
| MENUCTL | Read | Screen header; staged in _SUBPROGRAMS |
| SCHUAL | Declared but commented out (07/2007) | Not used by the staged body |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 and PRGNM='SXM532' from SXM532CL |
| Access level | Hardcoded as 1 in SXM532CL; requires a source change to modify |
| Store scoping | The controller passes the authorised store number; the program passes the store to SGM527 before allowing work on it |
| Per-store authority | SGM527 checked whenever the store is re-keyed/loaded (BR-002) and again before an Add save (BR-003) |
| Write authority | SXMSTD opened for update: add, change, and delete permitted after the gates |
| Audit trail | Every save stamps Created By / Updated By with the user number from the controller, plus system date and time |
| Delete safeguard | Cmd24 processed only in change mode (add flag blank) |

---

## 10. Error Messages

Error messages are stored in a compile-time array (ERR, 20 elements, 60 characters
each); 13 are assigned in the staged source.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Store / School must not be blank !" | Store number zero on Enter | SCRN1/SCRN2 (indicator 21) |
| ERR,2 | "Store / School not exist, please check !" | Store number not in Store/School table | SCRN1/SCRN2 (indicator 21) |
| ERR,3 | "Studio cannot be blank !" | Studio number zero on Enter | SCRN1/SCRN2 (indicator 22) |
| ERR,4 | "Studio specified does not exist in the school !" | Studio not in Studio Master | SCRN1/SCRN2 (indicators 21,22) |
| ERR,5 | "Studio Type must not be blank !" | Instrument type zero on Enter | SCRN1/SCRN2 (indicator 23) |
| ERR,6 | "Studio Type does not exist, please check !" | Type does not resolve via base classification | SCRN1/SCRN2 (indicator 23) |
| ERR,7 | "Instrument Model must not be blank !" | Model blank on Enter | SCRN1/SCRN2 (indicator 24) |
| ERR,8 | "Instrument Model does not exist, please check !" | Cmd02 pick not found in availability file | SCRN1 (indicator 21) / SCRN2 (indicator 24) |
| ERR,9 | "Determine who is using the record before pressing Cmd 05" | Loaded record no longer present at display time | DEV500 message box |
| ERR,10 | "You are not authorised to access this school." | SGM527 school access check failed | SCRN1/SCRN2 (indicator 21) |
| ERR,11 | "Please key in only 'A' or 'I' !" | Record status not 'A' or 'I' on save | SCRN2 (indicator 25) |
| ERR,12 | "Instrument Model already exist in the studio,<ADD> not allow" | Not triggered -- duplicate check commented out in 07/2007 | (unused) |
| ERR,13 | "You're not authorised to <ADD> record for this school !" | SGM527 add check failed on Add-mode save | SCRN2 (indicator 21) |

> **Note:** ERR,14 through ERR,20 are declared in the array but never assigned in the
> staged source. ERR,9 is shown through the DEV500 message box, not the screen error
> line.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Primary file definition missing | SXMSTD, TBLSTR, SGMSTD, and SGMBSE sources are not staged; full layouts and keys cannot be confirmed. | BR-007, BR-010 |
| SXM533 search program not staged | The Cmd02 search screen's internal behaviour cannot be documented; only its call interface is known. | BR-004 |
| Duplicate-add check removed | The 07/2007 change commented out the "model already exists" check; a duplicate add is now prevented only by the chain-then-write logic on save (an existing key is updated, not duplicated). | BR-010, BR-011 |
| Change mode cannot alter identity | Only description and status can be changed; correcting a mistyped key requires delete + re-add. | BR-015 |
| Record-gone warning text references Cmd05 | The warning mentions Cmd05, which is not defined on either screen record -- legacy text. | BR-012 |
| Unlock on exit with no visible lock | Cmd01 from the detail screen performs UNLCKSXMSTD, but no lock operation is visible in the staged body -- likely a leftover from an earlier locking scheme. | -- |
| Minimum access level hardcoded | MINLVL=1 is fixed in SXM532CL; changing it requires a source change and recompile. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Recover the missing file definitions** (SXMSTD, TBLSTR, SGMSTD, SGMBSE) before
   migration; the central data model cannot be rebuilt from staging alone.
2. **Recover or replace SXM533** (Store-Studio-Model search) -- the search entry point
   into this module has no staged source.
3. **Make identity edits explicit.** Today a mistyped key means delete + re-add; a
   modern design should either allow a controlled key change or prevent bad keys at
   entry.
4. **Reinstate duplicate protection as a constraint.** With the 2007 check removed,
   uniqueness of the four-part key relies entirely on the save-time chain logic.
5. **Clean the legacy artifacts:** the unused ERR,12 text, the Cmd05 reference in the
   record-gone warning, the UNLCK operation without a visible lock, and indicator 33
   (set but never used in the staged body).
6. **Make the access level configurable** instead of hardcoding MINLVL=1 in the
   controller.
7. **Replace shared date utilities** (DATE10, DAT507) with native IBM i date handling.

---

*End of SXM532 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\SXM532FM.DSPF*
*Business rules traced to local staged source: SXM532.RPG, SXM532CL.CLP*
*Document standard: Business View v2 | December 2026*