# SXM532 -- Exam Studio & Model Maintenance
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (and BR wiki section 5) |
| Figure 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 and 12.1 |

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
Appendix A: [Dependency Inventory](#appendix-a-dependency-inventory)
Appendix B: [Source Code Listing](#appendix-b-source-code-listing)
Appendix C: [Prompt Version History](#appendix-c-prompt-version-history)
Appendix D: [Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Exam Studio & Model Maintenance module (S468, SXM532CL / SXM532) lets authorised
School Users maintain the list of instrument models available for examination in each
studio of each store/school. Records are keyed on store + studio + instrument type +
instrument model and carry a description, a status (Active/Inactive), and full
create/update audit stamps. The module supports search (typed keys, Store-Studio-Model
search, Studio search, Base Classification search, roll-key browsing), add, change
(description and status only), and delete.

### 1.1 Source Files Analyzed

| File | Staged Path | Role |
|---|---|---|
| SXM532CL.CLP | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ | Controller: SGM580 auth gate, then CALL SXM532 |
| SXM532.RPG | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ | Main program: screens, validation, file maintenance |
| SXM532FM.DSPF | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ | Display file: SCRN1 (search), SCRN2 (detail) |

### 1.2 Scope

In scope: everything provable from the three staged files plus the staged callee
sources used for interface description (SRM504, SGM527, SGM539, DEV500, DATE10,
DAT507, SGM580). Out of scope (not staged): SXM533 (Store-Studio-Model search), and the
physical files SXMSTD, TBLSTR, SGMSTD, SGMBSE, SCHUAL -- their full layouts are marked
"Unable to determine from source code."

---

## 2. Program Overview

### 2.1 SXM532CL (Controller, CLP)

Retrieves the job's user profile (RTVUSRPRF), declares variables (minimum level 1,
program name 'SXM532'), and calls SGM580 with parameters: 'SCH', user profile, minimum
level 1, user number (INNBR), user level, program name, cancel code (CANCOD), store
number (STRNUM), special level. If CANCOD is not 'OK' the program ends. Otherwise it
calls SXM532 with the user number and store number.

### 2.2 SXM532 (RPG)

OPM RPG III program. Entry parameters: user number (INNUMB) and store number (STRNO).
Opens SXM532FM (workstation), MENUCTL, SGMBSE, SGMSTD, SXMSTD (update), TBLSTR, SCHUSR
as keyed disk files; the SCHUAL declaration was commented out by the 07/2007 change.
Main loop: EXFMT SCRN1 -> handle command key (Cmd01/02/03/04/09/07, roll 88/89) ->
validate -> TAG02: EXFMT SCRN2 -> handle command key (Cmd01/03/04/24/07, roll) ->
validate -> save (update or write) or delete -> back to SCRN1. Subroutines: ASSVAL
(load record + descriptions + audit display), INITA (clear all fields for Add).

### 2.3 SXM532FM (Display File)

Two records. SCRN1 ("SXM532-1", title "Maintain Exam Studio&Model Availability"):
store/studio/type/model keys, output descriptions, error line, command prompts Cmd01/
02/03/04/07/09. SCRN2 ("SXM532-2"): the same keys (protect-controlled by the add
indicator), instrument description input, record status input (A/I), output audit block
(creation by/date/time, updated by/date/time), error line, command prompts Cmd01/03/04/
07/24. Both records support Roll up (88) / Roll down (89).

---

## 3. Functional Specification

### 3.1 Authentication Gate

SGM580 is called by the controller with MINLVL=1 for program 'SXM532'. On failure the
module ends silently. On success the user number and the authorised store number are
passed to SXM532; the store number pre-seeds the search screen and its short
description is looked up from the Store/School table.

### 3.2 Startup

Chain MENUCTL for screen header text; call DATE10 for the century-inclusive system date;
read the system time. Initialise record fields; set the initial store from the parameter.

### 3.3 Search Screen (SCRN1)

Fields: School/Store (description, output), Store/School Number (input), Studio Number
(description, output), Instrument Type (input), Instrument Base (description, output),
Instrument Model (input). Commands:

- Cmd01: end the program.
- Cmd02: call SXM533 (Store-Studio-Model search) with the current keys; a returned
  store causes a chain of SXMSTD on all four parts -- found: load the record and open
  SCRN2; not found: "Instrument Model does not exist, please check !"; no return: clear
  and redisplay.
- Cmd03: validate the current store; call SRM504 (Studio Master search); when it returns
  a store and studio, adopt them and run the SGM527 school access check; redisplay
  SCRN1.
- Cmd04: call SGM539 (Base Classification search) with the current instrument type;
  fill the base code/category/sub-category and the Instrument Base name; redisplay.
- Roll up / Roll down: step SXMSTD to the first / last / adjacent record (wrapping),
  fill the keys, then run the shared validation and access check.
- Cmd09 (Add): clear every field (INITA), set the add flag and the add indicator, open
  SCRN2 in Add mode.
- Cmd07 (Accept): run the shared validation; if the record exists, load it (ASSVAL) and
  open SCRN2 in change mode; if it was deleted meanwhile, show the DEV500 record-gone
  warning.

Shared validation (both Enter and roll paths): store not zero and in TBLSTR; SGM527
school access 'Y'; studio not zero and in SGMSTD; instrument type not zero and resolvable
via SGMBSE; model not blank; then a re-chain of SXMSTD for the record-gone check.

### 3.4 Maintenance Detail Screen (SCRN2)

Fields: store/studio/type/model (enterable only in Add mode), Instrument Description
(input), Record Status (input, A/I), creation and update audit block (output), error
line. Commands:

- Cmd01: unlock SXMSTD, clear the add flag and add indicator, return to SCRN1.
- Cmd03 / Cmd04: same searches as SCRN1; descriptions are refilled and SCRN2 redisplays.
- Cmd24 (Delete): processed only when the add flag is blank; chain SXMSTD on the
  four-part key; if found, delete and return to SCRN1.
- Cmd07 (Accept): validation sequence -- store (ERR,1/2), studio (ERR,3/4), type
  (ERR,5/6), model (ERR,7); status must be 'A' or 'I' (ERR,11); in Add mode the SGM527
  add-authority check runs (ERR,13). The former duplicate-key check is commented out.
  Then chain SXMSTD: found -> UPDATE description and status with update audit stamp;
  not found -> WRITE the full record with create and update audit stamps. Clear the add
  flag, return to SCRN1.

### 3.5 Record Loading Subroutine (ASSVAL)

Chains SXMSTD on the four-part key; when found, fills the screen keys from the record,
the store short name from TBLSTR, the base name from SGMBSE, the description and status
from the record, and the audit display: creation/update user numbers resolved to names
via SCHUSR, dates converted YMD->DMY via DAT507.

### 3.6 Field Clearing Subroutine (INITA)

Zeros/clears every screen and audit field for Add mode.

---

## 4. Logical Application Structure

```
SXM532CL (CLP)
  +-- SGM580                (auth gate, MINLVL=1)
  +-- SXM532 (RPG)
        +-- DATE10          (screen date)
        +-- DAT507          (date conversion)
        +-- DEV500          (record-gone message box)
        +-- SXM533          (store-studio-model search, NOT STAGED)
        +-- SRM504          (studio master search)
        +-- SGM527          (school access check)
        +-- SGM539          (base classification search)
        Files: SXMSTD (upd), TBLSTR, SGMSTD, SGMBSE, SCHUSR, MENUCTL
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. SXM532CL performs the SGM580 School User check (minimum level 1); on failure the
   program ends silently. On success it passes the user number and authorised store
   number to SXM532.
2. SCRN1 is the search screen: type store, studio, instrument type, and model and press
   Cmd07 to change an existing record, or use Cmd02/Cmd03/Cmd04/roll keys to find one,
   or Cmd09 to add a new one.
3. SCRN2 shows the full record with the audit trail; Cmd07 validates and saves (update
   or add), Cmd24 deletes in change mode, Cmd01 returns to SCRN1.

### 5.2 Process Flow Diagram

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

---

## 6. Decision Logic

| Decision Point | Condition | Outcome |
|---|---|---|
| Entry | SGM580 CANCOD = 'OK' | Continue; else silent end |
| Store on screen | store in TBLSTR | Show short name; else ERR,1/2 |
| School access | SGM527 returns 'Y' | Continue; else ERR,10 |
| Cmd02 result | store returned = 0 | Redisplay SCRN1 blank |
| Cmd02 chain | SXMSTD record found | Load record, open SCRN2; else ERR,8 |
| Studio | studio in SGMSTD for the store | Show description; else ERR,4 |
| Instrument type | resolves via SGMBSE | Show base name; else ERR,6 |
| Model | not blank | Continue; else ERR,7 |
| Record-gone re-chain | record still present | Continue; else DEV500 warning (ERR,9); key '1' -> SCRN1, else retry |
| Cmd24 | add flag blank | Process delete; else ignore |
| Status on save | 'A' or 'I' | Continue; else ERR,11 |
| Add-mode save | SGM527 returns 'Y' | Continue; else ERR,13 |
| Save chain | SXMSTD record found | UPDATE description + status; else WRITE full record |

---

## 7. State Transitions

| State | Event | Next State |
|---|---|---|
| SCRN1 displayed | Cmd09 | SCRN2 (Add mode: fields cleared, identity enterable) |
| SCRN1 displayed | Cmd07 with valid existing keys | SCRN2 (change mode) |
| SCRN2 (Add) | Cmd07 valid | SCRN1 (record written, add flag cleared) |
| SCRN2 (change) | Cmd07 valid | SCRN1 (record updated) |
| SCRN2 (change) | Cmd24 | SCRN1 (record deleted) |
| SCRN2 | Cmd01 | SCRN1 (unlock, add flag cleared) |
| Any | Cmd01 on SCRN1 | Program end |

The record status field ('A'/'I') is data, not a program state: this module does not
transition a record between active and inactive by itself -- the user keys the value.

---

## 8. Business Rules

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

Source: SXM532.RPG line 202 (Cmd09: SETON 14); SXM532FM.DSPF lines 15-19 (CF keys),
lines 167-204 (STRNO/STDNO/ITYPE/MODEL under indicator-14 protection and print-only
display attributes); SXM532.RPG lines 362-367 (Cmd01 from detail clears indicator 14
and the add flag).

---

## 9. User Stories

### US-001 | Secure Access to Exam Studio & Model Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified and my store scope applied
before the maintenance screen opens,
**so that** only authorised users can change studio instrument availability data for
their school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM532CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM532' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM532 is called with my user number
  and my authorised store number, and the search screen (SCRN1) opens with that store
  pre-set (its short description shown).
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given I later key or load a different store number, then the school access check
  (SGM527) must return 'Y' before the screen accepts the store; otherwise the message
  "You are not authorised to access this school." is shown.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001, BR-002

### US-002 | Locate a Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** find the availability record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Store/School number, Studio number, Instrument Type, and Instrument
  Model on the search screen and press Cmd07 (Accept): the program validates the
  identity keys (store exists, studio exists in the school, type resolves, model not
  blank) and requires the record to exist; on success the detail screen opens in change
  mode.
- Given I press Cmd02: the Store-Studio-Model search screen (SXM533) opens; picking a
  combination returns the store, studio, type, and model keys -- the record is loaded
  onto the detail screen; a combination that does not exist in the availability file
  shows "Instrument Model does not exist, please check !"; cancelling returns me to the
  search screen.
- Given I press Cmd03: the Studio Master search (SRM504) opens; picking a store/studio
  fills the store (and studio, on the detail screen) after the school access check.
- Given I press Cmd04: the Base Classification search (SGM539) opens for the current
  instrument type; picking a base fills the Instrument Base field with the base name.
- Given I press the Roll up or Roll down key: the search screen steps to the first /
  previous / next / last availability record in file order, wrapping at the ends, and
  shows that record's keys with store, studio, and base descriptions resolved.
- Given the record I loaded has been deleted by someone else while I held the screen:
  a message box warns "Determine who is using the record before pressing Cmd 05";
  command '1' returns me to the search screen.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-007, BR-008, BR-012

### US-003 | Add a New Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** register a new instrument model as available in a studio,
**so that** exam scheduling can use it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the search screen: all fields (keys, description, status,
  audit) are cleared and the detail screen opens in Add mode with the identity fields
  (store, studio, type, model) enterable.
- Given I complete the fields and press Cmd07 (Accept): the program validates store
  existence, studio existence in the school, instrument type via base classification,
  and model entry (messages 1-7), and the record status must be 'A' or 'I' (message
  11).
- Given Add mode: the school access check (SGM527) runs again for the target store; if
  it does not return 'Y', the add is refused with "You're not authorised to <ADD>
  record for this school !".
- Given the save succeeds and no record exists for the four-part key: a new record is
  written with all key fields plus Created By/Date/Time and Updated By/Date/Time
  stamps; the add flag is cleared and the program returns to the search screen.

**Business Rules Covered:** BR-002, BR-003, BR-007, BR-009, BR-010, BR-015

### US-004 | Change a Record's Description and Status

**As a** Examination Administration user,
**I want to** update the description or activate/deactivate an availability record,
**so that** the studio instrument list stays current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded in change mode: the Store/School, Studio, Instrument Type,
  and Instrument Model fields are protected (identity cannot be changed); only the
  Instrument Description and Record Status are enterable.
- Given I change values and press Cmd07 (Accept): the program re-validates the identity
  keys and the status value, then UPDATES the record -- description and status only --
  stamping Updated By with my user number, Updated Date with the current system date,
  and Updated Time with the current system time.
- Given the status I keyed is neither 'A' nor 'I': the message "Please key in only 'A'
  or 'I' !" is shown and nothing is saved.
- Given any validation fails: an error message is shown and the record is not saved.

**Business Rules Covered:** BR-007, BR-009, BR-010, BR-013, BR-015

### US-005 | Delete a Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** remove an availability record that is no longer valid,
**so that** it no longer appears as bookable for exams.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given an existing record is loaded (change mode): the detail screen offers Cmd24
  (Delete).
- Given I press Cmd24: the program chains the availability file on the four-part key and
  deletes the record when found, then returns to the search screen.
- Given Add mode (no record loaded): the delete key is not processed and nothing is
  deleted.
- Given another user deletes the record while I hold the screen: my next Cmd07 shows the
  record-gone warning message box (BR-012).

**Business Rules Covered:** BR-011, BR-012

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Studio & Model Maintenance (SXM532CL / SXM532)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSTD, TBLSTR, SGMSTD, SGMBSE, SCHUSR, MENUCTL, SCHUAL (commented out)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

Six database files are accessed by the SXM532 module. The central entity is the
**Exam Studio & Model Availability** record (SXMSTD), which is read, added, changed, and
deleted. The other files are reference masters used for store, studio, and base
classification lookup, user-name resolution, and screen headers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Studio & Model Availability | SXMSTD | Unable to determine from source code (not staged) | 4-part: Store Number + Studio Number + Instrument Type + Instrument Model | Central -- loaded, added, changed, deleted on the full key; roll keys read adjacent records |
| Store/School Table | TBLSTR | Not staged | Store Number (inferred from chained usage) | Store validation; supplies the store short description |
| Studio Master | SGMSTD | Not staged | Store Number + Studio Number (inferred) | Studio validation; supplies the studio description |
| Studio Base Classification | SGMBSE | Not staged | Instrument Type + Base + Category + Sub-Category (inferred) | Base classification lookup; supplies the instrument base name |
| School User Master | SCHUSR | Staged in _SUBPROGRAMS | School User Number | Create/Update By name resolution on the detail screen |
| System Control | MENUCTL | CTLSRC (staged in _SUBPROGRAMS) | Key 1 | Screen header and footer text |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_STUDIO_MODEL {
        numeric StoreNumber FK
        numeric StudioNumber FK
        numeric InstrumentType FK
        string InstrumentModel PK
        string Description
        string RecordStatus
        numeric CreateBy
        numeric CreateDate
        numeric CreateTime
        numeric UpdateBy
        numeric UpdateDate
        numeric UpdateTime
    }
    STORE_SCHOOL {
        numeric StoreNumber PK
        string StoreShortName
    }
    STUDIO_MASTER {
        numeric StoreNumber PK
        numeric StudioNumber PK
        string StudioDescription
    }
    STUDIO_BASE {
        numeric InstrumentType PK
        numeric BaseCode PK
        numeric Category PK
        numeric SubCategory PK
        string BaseName
    }
    SCHOOL_USER_MASTER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_STUDIO_MODEL }o--|| STORE_SCHOOL : "held by store"
    EXAM_STUDIO_MODEL }o--|| STUDIO_MASTER : "located in studio"
    EXAM_STUDIO_MODEL }o--|| STUDIO_BASE : "classified by instrument base"
    EXAM_STUDIO_MODEL }o--o| SCHOOL_USER_MASTER : "created and updated by"
    SYSTEM_CONTROL ||--o{ EXAM_STUDIO_MODEL : "screen header for"
```

### 9A.3 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources. Only fields actually used by SXM532 are listed.

### 9A.3.1 Exam Studio & Model Availability (SXMSTD)

**Purpose:** The central data store. Each record ties a store/school, studio, instrument
type, and instrument model together into one availability record with a description, a
record status ('A' = Active, 'I' = Inactive), and full create/update audit fields. Read,
added, changed, and deleted by this module.

> **Gap:** the SXMSTD physical file source is not staged. The fields below are those
> provable from SXM532.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | SXSTR# | Numeric 3,0 (inferred) | Key 1 | Store/School; validated against TBLSTR |
| Studio Number | SXSNUM | Numeric 3,0 (inferred) | Key 2 | Studio within the school; validated against SGMSTD |
| Instrument Type | SXITYP | Numeric 3,0 (inferred) | Key 3 | Resolved via base classification (SGMBSE) |
| Instrument Model | SXIMDL | Character 15 | Key 4 | Free text; part of the record key |
| Description | SXIDSC | Character 40 (inferred) | -- | Instrument description; changeable in change mode |
| Record Status | SXISTS | Character 1 | -- | 'A' = Active, 'I' = Inactive; only these two values accepted |
| Created By | SXICID | Numeric 5,0 (inferred) | -- | User number from the controller; resolved to a name |
| Created Date | SXICDT | Numeric 8,0 (inferred) | -- | System date at add time (YYYYMMDD) |
| Created Time | SXICTI | Numeric 6,0 (inferred) | -- | System time at add time |
| Updated By | SXIUID | Numeric 5,0 (inferred) | -- | User number from the controller; resolved to a name |
| Updated Date | SXIUDT | Numeric 8,0 (inferred) | -- | System date at save time |
| Updated Time | SXIUTI | Numeric 6,0 (inferred) | -- | System time at save time |

**Key design facts:**
- The record is addressed by Store + Studio + Instrument Type + Instrument Model; one
  studio can hold many model records under many instrument types.
- Add path: WRITE when the key is not found; change path: UPDATR when found (only
  description and status change).
- Delete path: Cmd24 in change mode only.
- Roll up/down: sequential SETLL+READ / READP+SETGT over SXMSTD wrapping at file
  boundaries.

### 9A.3.2 Store/School Table (TBLSTR)

**Purpose:** Register of stores/schools. Read-only. Chained by the store number to
validate the store and fill the store short description.

> **Gap:** the TBLSTR file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | Unable to determine from source code | Numeric 3,0 (inferred) | PK (inferred) | Chain key from the screen store number |
| Store Short Name | STSHRT | Character 8 (inferred) | -- | Shown as "School / Store" description |

### 9A.3.3 Studio Master (SGMSTD)

**Purpose:** Register of studios per school. Read-only. Chained by store + studio to
validate the studio and fill the studio description.

> **Gap:** the SGMSTD file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | Unable to determine from source code | Numeric 3,0 (inferred) | Key part (inferred) | Chain key part 1 |
| Studio Number | Unable to determine from source code | Numeric 3,0 (inferred) | Key part (inferred) | Chain key part 2 |
| Studio Description | STDDSC | Character 40 (inferred) | -- | Shown as "Studio Number" description on both screens |

### 9A.3.4 Studio Base Classification (SGMBSE)

**Purpose:** Base classification for instrument types. Read-only. Chained by instrument
type + base + category + sub-category (the values returned by the SGM539 base
classification search) to fill the instrument base name.

> **Gap:** the SGMBSE file source is not staged. Fields provable from usage:

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Instrument Type | Unable to determine from source code | Numeric 3,0 (inferred) | Key part 1 (inferred) | Chain key part 1 |
| Base Code | Unable to determine from source code | Numeric (inferred) | Key part 2 (inferred) | From SGM539 search |
| Category | Unable to determine from source code | Numeric (inferred) | Key part 3 (inferred) | From SGM539 search |
| Sub-Category | Unable to determine from source code | Numeric (inferred) | Key part 4 (inferred) | From SGM539 search |
| Base Name | SGBSNM | Character 8 (inferred) | -- | Shown as the Instrument Base field |

### 9A.3.5 School User Master (SCHUSR)

**Purpose:** Resolves Created By and Updated By user numbers to user names on the
detail screen. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School User Number | Unable to determine from source code | Numeric 5,0 (inferred) | PK (inferred) | Chain key from audit fields |
| School User Name | SCHNAM | Character 40 (inferred) | -- | Displayed as Creation By / Updated By |

### 9A.3.6 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title. Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header |
| Screen Title | CTLSCR | Character 78 | Screen footer line |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**. No database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Studio & Model Availability | Store/School Table | SXMSTD -> TBLSTR | Many-to-one, read-only | Confirmed | Every availability record belongs to a store; the master validates the store and supplies its short name. |
| R-002 | Exam Studio & Model Availability | Studio Master | SXMSTD -> SGMSTD | Many-to-one, read-only | Confirmed | Each record is located in a studio of the store; the master validates the studio and supplies its description. |
| R-003 | Exam Studio & Model Availability | Studio Base Classification | SXMSTD -> SGMBSE | Many-to-one, read-only | Confirmed | The instrument type + base classification chain supplies the base name shown on screen. |
| R-004 | Exam Studio & Model Availability | School User Master | SXMSTD -> SCHUSR | Many-to-one (conditional), read-only | Confirmed | Created By and Updated By are resolved to user names on the detail screen. |
| R-005 | Exam Studio & Model Availability | System Control | SXMSTD -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read at program startup. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| 4-part composite key | An availability record is addressed by Store + Studio + Instrument Type + Instrument Model. |
| Add vs change on one flow | Cmd07 on SCRN1 requires an existing record (change); Cmd09 opens a blank Add form; save chains the key to decide UPDATE vs WRITE. |
| Change mode cannot alter identity | Only description and record status are enterable outside Add mode. |
| School access checked twice | SGM527 gates store use (BR-002) and re-runs before an Add-mode save (BR-003). |
| Status values | 'A' = Active, 'I' = Inactive; any other value is rejected on save. |
| Display dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DD/MM/YYYY for display; DATE10 supplies the screen system date. |
| Audit stamping | Created and Updated By = user number from the controller; dates = system date; times = system time. |

---

## 10. Validation Rules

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

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam Studio & Model Availability record | Data | One instrument model available in one studio of one store |
| Add mode flag | Control | Distinguishes add from change on the detail screen; gates delete and field protection |
| Error message array (ERR) | Control | 20 compile-time 60-char messages; 13 assigned in source |
| Four-part key list (RTRSTD) | Control | Store + Studio + Type + Model chain key |
| Base key list (RTRBSE) | Control | Type + Base + Category + Sub-Category chain key |
| Studio key list (STUDIO) | Control | Store + Studio chain key |

---

## 12. Database Analysis

### 12.1 SXMSTD -- Exam Studio & Model Availability (primary)

Keyed access file (keyed by store + studio + type + model). Operations used: SETLL +
READ (roll up), READP + SETGT (roll down), CHAIN (load/save/delete), UPDATE (change:
description + status + update stamp), WRITE (add: full record + audit stamps), DELETE
(Cmd24). UNLCK on exit from the detail screen. Full layout: Unable to determine from
source code (file source not staged).

> **Figure 4 -- ERD** (full diagram in section 9A.2)
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

### 12.2 TBLSTR -- Store/School Table (read-only)

Chained by store number; supplies the store short name (STSHRT). Not staged.

### 12.3 SGMSTD -- Studio Master (read-only)

Chained by store + studio; supplies the studio description (STDDSC). Not staged.

### 12.4 SGMBSE -- Studio Base Classification (read-only)

Chained by instrument type + base + category + sub-category; supplies the base name
(SGBSNM). Not staged.

### 12.5 SCHUSR -- School User Master (read-only)

Chained by user number; supplies the user name (SCHNAM) for the audit display. Staged
in _SUBPROGRAMS.

### 12.6 MENUCTL -- System Control (read-only)

Screen header/footer text. CTLSRC; staged in _SUBPROGRAMS.

---

## 13. Data Flow

1. Menu -> SXM532CL: user profile -> SGM580 -> user number + store number.
2. SXM532 -> SXM533/SRM504/SGM539: key parameters out; picked keys in.
3. SXM532 <-> SXM527: user number + store number in; 'Y'/not-'Y' out.
4. SXM532 <-> SXMSTD: four-part key in; record fields out (load); record fields + audit
   stamp in (save); record in (delete).
5. SXM532 <-> TBLSTR/SGMSTD/SGMBSE/SCHUSR: key in; description/name out.
6. SXM532 -> DATE10/DAT507/DEV500: date requests and message-box request.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Search Screen ("SXM532-1", "Maintain Exam Studio&Model Availability")

| Field | Business Name | Input/Output | Notes |
|---|---|---|---|
| STRDSC | School / Store (description) | Output | From Store/School table |
| STRNO | Store/School Number | Input | Numeric 3; error indicator 21 |
| SDSC | Studio Number (description) | Output | From Studio Master |
| ITYPE | Instrument Type | Input | Numeric 3; error indicator 23 |
| STDBAS | Instrument Base (name) | Output | From base classification search |
| MODEL | Instrument Model | Input | Character 15; error indicator 24 |
| ERROR | Error line | Output | 60 chars, red |
| SCDATE / TIME | System date / time | Output | DATE10 + system time |

Command prompts: Cmd01 Return, Cmd02 Srch Std&Model, Cmd03 Srch Store/Studio,
Cmd04 Srch Instmt Typ, Cmd07 Accept, Cmd09 Add Rec. Roll up (88) / Roll down (89).

### 14.2 SCRN2 -- Maintenance Detail ("SXM532-2")

| Field | Business Name | Input/Output | Notes |
|---|---|---|---|
| STRNO / STRDSC | Store/School Number + description | Input (add only) / Output | Protected outside Add mode |
| STDNO / SDSC | Studio Number + description | Input (add only) / Output | Protected outside Add mode |
| ITYPE / STDBAS | Exam Instrument Type + base | Input (add only) / Output | Protected outside Add mode |
| MODEL | Instrument Model | Input (add only) | Protected outside Add mode |
| ITRDSC | Instrument Description | Input | Character 40 |
| RECSTS | Record Status | Input | 'A' = Active, 'I' = Inactive; error indicator 25 |
| CREID / CRENAM / CREDTE / CRETIM | Creation By / Date / Time | Output | Resolved via SCHUSR, DAT507 |
| UPDID / UPDNAM / UPDDTE / UPDTIM | Updated By / Date / Time | Output | Resolved via SCHUSR, DAT507 |
| ERROR | Error line | Output | 60 chars, red |

Command prompts: Cmd01 Return, Cmd03 Srch Store/Studio, Cmd04 Srch Instrmt Type,
Cmd07 Accept, Cmd24 Delete. Roll up (88) / Roll down (89).

---

## 15. Reports

No reports are produced by this module. (No print files are declared in the staged
source.)

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SXM532CL | SGM580 | 'SCH', user profile, MINLVL=1, user number, user level, 'SXM532', cancel code, store number, special level | School User authentication gate | Available (SCSRC) |
| SXM532CL | SXM532 | user number, store number | Launch main program | Available (staged) |
| SXM532 | SXM533 | store, studio, type, model | Store-Studio-Model search screen | Not found (not staged) |
| SXM532 | SRM504 | user number, name, store number, studio number | Studio Master search | Available (_SUBPROGRAMS) |
| SXM532 | SGM527 | user number, store number, result flag | Authorised school access check | Available (_SUBPROGRAMS) |
| SXM532 | SGM539 | type, base, category, sub-category, pass-in name | Base Classification search/selection | Available (SGM537_Course_Base_Administration) |
| SXM532 | DEV500 | command key, program name, file name, response flag, message | Record-gone message box | Available (CTLSRC) |
| SXM532 | DATE10 | date field | Current screen date with century | Available (CTLSRC) |
| SXM532 | DAT507 | date in, format, format out, date out | YMD<->DMY conversion | Available (CTLSRC) |

### 16.2 Display Files

| File | Records | Used By |
|---|---|---|
| SXM532FM | SCRN1, SCRN2 | SXM532 (workstation file SXM532FMCF) |

---

## 17. Error Handling

Errors are shown on the screen error line (60-char red field, positioned by indicators
21-25) from the compile-time ERR array (20 slots; 13 assigned). The record-gone
condition uses a DEV500 message box instead. No job log or spill-file handling is
visible in the staged source. On any validation failure the program redisplays the
current screen with the offending field highlighted; no partial file updates can occur
because validation completes before any UPDATE/WRITE/DELETE.

| ERR | Message | Indicator |
|---|---|---|
| 1 | Store / School must not be blank ! | 21 |
| 2 | Store / School not exist, please check ! | 21 |
| 3 | Studio cannot be blank ! | 22 |
| 4 | Studio specified does not exist in the school ! | 21,22 |
| 5 | Studio Type must not be blank ! | 23 |
| 6 | Studio Type does not exist, please check ! | 23 |
| 7 | Instrument Model must not be blank ! | 24 |
| 8 | Instrument Model does not exist, please check ! | 21 / 24 |
| 9 | Determine who is using the record before pressing Cmd 05 | DEV500 box |
| 10 | You are not authorised to access this school. | 21 |
| 11 | Please key in only 'A' or 'I' ! | 25 |
| 12 | Instrument Model already exist in the studio,<ADD> not allow | unused (check commented out) |
| 13 | You're not authorised to <ADD> record for this school ! | 21 |

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580, MINLVL=1, PRGNM='SXM532' (silent end on failure) |
| Store scoping | Controller passes the authorised store; screen pre-seeds it |
| Per-store check | SGM527 on every store resolution/load (ERR,10) |
| Add check | SGM527 re-run on Add-mode save (ERR,13) |
| File authority | SXMSTD opened for update; add/change/delete all after the gates |
| Audit | User number from controller, system date, system time on create and update |
| Delete safeguard | Cmd24 only in change mode |

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination Menu] --> SXM532CL[SXM532CL controller]
    SXM532CL --> SGM580[SGM580 auth gate]
    SXM532CL --> SXM532[SXM532 main program]
    SXM532 --> SXM533[SXM533 studio and model search - NOT STAGED]
    SXM532 --> SRM504[SRM504 studio master search]
    SXM532 --> SGM527[SGM527 school access check]
    SXM532 --> SGM539[SGM539 base classification search]
    SXM532 --> DEV500[DEV500 message box]
    SXM532 --> DATE10[DATE10 screen date]
    SXM532 --> DAT507[DAT507 date conversion]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM532CL | Controller: auth + parameters |
| 1 | SXM532 | Main program |
| 2 | SXM533, SRM504, SGM527, SGM539, DEV500, DATE10, DAT507 | Search dialogs, checks, utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SXM532CL.CLP] --> RPG[SXM532.RPG]
    RPG --> DSPF[SXM532FM.DSPF]
    RPG --> F1[(SXMSTD)]
    RPG --> F2[(TBLSTR)]
    RPG --> F3[(SGMSTD)]
    RPG --> F4[(SGMBSE)]
    RPG --> F5[(SCHUSR)]
    RPG --> F6[(MENUCTL)]
    RPG --> P1[SGM527]
    RPG --> P2[SRM504]
    RPG --> P3[SGM539]
    RPG --> P4[SXM533]
    RPG --> P5[DEV500]
    RPG --> P6[DATE10 / DAT507]
    CLP --> P7[SGM580]
```

---

## 21. Logical Architecture

- **Presentation:** SXM532FM two-record green-screen (search + detail).
- **Control:** SXM532CL (auth) + SXM532 command-key loop with screen-driven state
  (SCRN1 search / SCRN2 add-change / delete).
- **Domain logic:** validation chains (TBLSTR, SGMSTD, SGMBSE), authority checks
  (SGM580 entry, SGM527 store/add), save decision (chain -> UPDATE vs WRITE).
- **Data:** SXMSTD central file; reference masters read-only; no transactions spanning
  files (single-file operations only).

---

## 22. Diagram Index

| Figure | Title | Location | File |
|---|---|---|---|
| 1 | Process Flow | Section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | Section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | Section 9A.2, 12.1 | diagrams/fig4_erd.jpg |

---

## 23. Technical Observations

### 23.1 Code Complexity

- Single 700-line RPG III program with two screen loops, six command keys on SCRN1,
  five on SCRN2, and duplicated validation logic between the search and detail paths.
- Indicator-driven screen control (21-25 error positions, 14 add mode, 10/91/94-99
  chain results).

### 23.2 Notable Patterns

- Chain-to-decide-save pattern: the same four-part chain decides UPDATE vs WRITE.
- Authority utility pattern: SGM527 replaces direct file reads (07/2007 change).
- Compile-time ERR array with MOVELERR,n indexing for message display.
- Roll-key wrap-around browsing (SETLL/READ and SETGT/READP with *HIVAL/*ZERO sentinels).

### 23.3 Missing Documentation

- SXMSTD, TBLSTR, SGMSTD, SGMBSE file layouts (not staged) -- marked "Unable to
  determine from source code."
- SXM533 search program source (not staged).
- Menu option number (not in source).

### 23.4 Commented-out / removed code

- SCHUAL file declaration and both CHAIN SCHUAL operations were commented out by the
  07/2007 change (markers "07032F"/"07032C"), replaced by SGM527 calls (lines 17,
  270-282, 527-539).
- The duplicate-key existence check for add (ERR,12 "Instrument Model already exist in
  the studio,<ADD> not allow") was commented out by the same change (lines 511-517);
  ERR,12 is therefore never triggered.
- Indicator 33 is set off (SETOF 33) at startup and after Cmd01 from SCRN2 but no
  operation or DSPF field references it -- likely a leftover.
- UNLCKSXMSTD is executed on Cmd01 from SCRN2 although no lock operation is visible in
  the staged body -- likely a leftover from an earlier locking scheme.
- Error message 9 references "Cmd 05", which is not defined on either screen record --
  legacy text.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SXMSTD | Exam Studio & Model availability (primary, update) | Not found (not staged) |
| TBLSTR | Store/School table (read) | Not found (not staged) |
| SGMSTD | Studio Master (read) | Not found (not staged) |
| SGMBSE | Studio Base classification (read) | Not found (not staged) |
| SCHUSR | School User Master (read) | Available (staged in _SUBPROGRAMS) |
| MENUCTL | System Control (read) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| SCHUAL | School User Access (declared, commented out) | Not used by staged body |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SXM532CL | Controller | Available (staged) |
| SXM532 | Main program | Available (staged) |
| SGM580 | Auth gate | Available (SCSRC) |
| SXM533 | Store-Studio-Model search | Not found |
| SRM504 | Studio Master search | Available (_SUBPROGRAMS) |
| SGM527 | School access check | Available (_SUBPROGRAMS) |
| SGM539 | Base classification search | Available (SGM537_Course_Base_Administration) |
| DEV500 | Message box | Available (CTLSRC) |
| DATE10 | Screen date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

### A.3 Display Files

| File | Records | Availability |
|---|---|---|
| SXM532FM | SCRN1, SCRN2 | Available (staged) |

### A.4 Printer Files

None declared by this module.

### A.5 Summary

7 database files referenced (6 active + 1 commented out), 10 programs (2 staged primary,
8 callees of which 7 available and 1 not found), 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SXM532CL.CLP | 31 | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ |
| SXM532.RPG | 700 | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ |
| SXM532FM.DSPF | 204 | 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ |

Full text of each source file is in the staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial documentation set for S468 (SXM532) from staged source |

---

## Appendix D: Program Call Matrix

### SXM532CL.CLP

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School User auth gate (MINLVL=1, 'SXM532') | SGM534_Opening_Hours_Administration\SGM580.rpg |
| SXM532 | Main program (user number, store number) | SXM532_Exam_Studio_And_Model_Maintenance\SXM532.RPG |

### SXM532.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SXM533 | Store-Studio-Model search (Cmd02) | Not found |
| SRM504 | Studio Master search (Cmd03) | _SUBPROGRAMS\SRM504.rpg |
| SGM527 | School access check | _SUBPROGRAMS\SGM527.rpg |
| SGM539 | Base classification search (Cmd04) | SGM537_Course_Base_Administration\SGM539.rpg |
| DEV500 | Record-gone message box | _SUBPROGRAMS\DEV500.rpg |
| DATE10 | Screen date with century | _SUBPROGRAMS\DATE10.rpg |
| DAT507 | Date conversion | _SUBPROGRAMS\DAT507.rpg |

---

*End of SXM532 Complete Functional Specification (Business View v2.0)*
*Traced to local staged source: SXM532CL.CLP, SXM532.RPG, SXM532FM.DSPF*
*Document standard: Business View v2 | December 2026*