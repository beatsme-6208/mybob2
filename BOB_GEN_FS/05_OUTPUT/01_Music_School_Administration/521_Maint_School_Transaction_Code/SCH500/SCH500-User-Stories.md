# Maint School Transaction Code
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Maint School Transaction Code** module (SCH500 / SCH500FM), module
S521. Each story is traceable to source logic; acceptance criteria can be tested directly
against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Maint School Transaction Code -- S521 |
| Primary Program | SCH500 (OPM RPG) |
| Controller | None staged (no-CLP module -- called directly from the menu / from S523 Cmd 03) |
| Menu | School to G/L interface area (calling menu option not confirmed from staged source) |
| Access Level | No auth program call in the staged entry point; enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SCH500_Maint_School_Transaction_Code\ (SCH500.RPG, SCH500FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Find transaction types | US-002 |
| Epic 3: Maintain transaction code definitions | US-003, US-004, US-005 |
| Epic 4: Reporting | US-006 |

## How to Access This Module

From the calling school administration menu (option number not confirmed from staged
source), or from Post SCH Transactions to G/L (S523) via Cmd 03 "Maintain Txn Waves".
Screen 1 of SCH500FM ("SCH500-1 -- School to G/L Interface Maintenance") shows the
Transaction Type field with description, the system date/time, and the command key hints.

## Epic 1: Access

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** this maintenance function to be reachable only through authorised menu paths
**So that** the school-to-G/L transaction mapping cannot be changed by unauthorised users

Acceptance Criteria:
- No CLP wrapper is staged for SCH500 and the program makes no auth program call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The program resolves the signed-on user ID to a registered user number (MENUPRF) and
  records it in the created/updated audit fields of every save.
- If the user has no registered number, the audit fields are written as zero (the module
  does not refuse entry on that basis).

Source: SCH500.RPG lines 21-22, 43-46, 526-541; no CALL of an auth program in the source.

## Epic 2: Find transaction types

### US-002 | Find the right transaction type

**As a** school administration user
**I want to** locate a transaction type by typing it, searching, prompting, or rolling
**So that** I can reach the definition I need to maintain

Acceptance Criteria:
- I can type a 2-character transaction type directly on screen 1 and press Enter.
- Pressing Cmd 03 opens the transaction type search (SCH501); if I back out (zero return),
  screen 1 simply redisplays.
- Typing '?' opens the STXTYP table prompt; the chosen value and its description fill the
  field.
- A blank or unrecognised type shows error 01 "Invalid Transaction Type entered." and the
  description is cleared.
- The Roll-Up / Roll-Down keys step through existing SCHGLI records in file order,
  displaying each record's transaction type and description.

Source: SCH500.RPG lines 77-151, 155-169; SCH500FM.DSPF SCRN1 lines 10-11, 40-54.

## Epic 3: Maintain transaction code definitions

### US-003 | Create or update a school transaction code definition

**As a** school administration user
**I want to** set the G/L batch wave, debit/credit orientation, both G/L accounts, the
wave description and the report flag for a transaction type
**So that** school transactions of that type post to the correct G/L accounts

Acceptance Criteria:
- Entering a type that has no existing definition opens screen 2 with blank detail fields
  (wave, D/C, debit account, credit account, description, report flag) and the Delete key
  inactive.
- Entering an existing type opens screen 2 with the current values and the Delete key
  active.
- On Cmd 07 the system validates: wave non-zero (error 02); D/C is D or C (error 10);
  each non-zero account exists in the G/L account master for the entered combination
  (errors 03-08); description not blank (error 09); report flag Y or N (error 10).
- A passing Cmd 07 updates an existing record or creates a new one (new records default
  summary group to 0 and VAT/retail flags to blank) and records the saving user, date and
  time in the audit fields; the screen returns to screen 1.

Source: SCH500.RPG lines 171-207, 281-549.

### US-004 | Delete a school transaction code definition

**As a** school administration user
**I want to** remove a transaction code definition that is no longer used
**So that** the mapping library stays clean

Acceptance Criteria:
- The Delete key (Cmd 24) is available only when an existing definition is loaded on
  screen 2.
- The first Cmd 24 press shows error 11 "Enter Cmd 24 again to accept deletion of SCH to
  G/L details." and nothing is deleted.
- A second Cmd 24 press deletes the record and returns to screen 1.
- No check is made whether the type is referenced by G/L interface numbers or posted
  transactions (see Known Gaps).

Source: SCH500.RPG lines 263-279; ERR line 585.

### US-005 | Use the G/L account search to fill in account numbers

**As a** school administration user
**I want to** pick a G/L account from a search instead of typing the major/minor/store
numbers
**So that** I do not mistype an account

Acceptance Criteria:
- On screen 2, Cmd 03 opens the G/L account search (GL0087) with the company number
  pre-set.
- A returned account fills the debit side when the debit fields are all zero; otherwise it
  fills the credit side when the credit fields are all zero.
- Backing out of the search (zero return) leaves the fields unchanged.
- Filled values still pass the normal account existence validation on save.

Source: SCH500.RPG lines 227-261.

## Epic 4: Reporting

### US-006 | Print the transaction code file

**As a** school administration user
**I want** a printed listing of the transaction code definitions
**So that** the mapping can be reviewed on paper

Acceptance Criteria:
- Cmd 05 on screen 1 submits the listing (report program SCH502) through the shared batch
  driver SBMPGM and immediately redisplays screen 1.
- The listing content and layout are produced by SCH502, which is not staged: "Unable to
  determine from source code."

Source: SCH500.RPG lines 99-105.

## Known Gaps and Business Risks

- SCH501 (type search), SCH502 (listing report) and GL0087 (account search) are not
  staged; their behaviour beyond call parameters is "Unable to determine from source
  code."
- Delete performs no in-use check against G/L interface numbers (SCH504) or posted
  transactions (SCH523) -- deleting an active type is possible from this module.
- SCHGLI / GLMSTR physical layouts are not staged; field types are inferred from program
  usage.

## Considerations for Modernisation

- Add an in-use guard to the delete (interface numbers + posted transactions).
- Replace the two-press delete convention with a confirmation dialog.
- Consolidate the six-branch account existence check per side into one lookup.
- Document the search and report companions (SCH501 / SCH502 / GL0087) before migration.

---
*End of SCH500 User Stories (Business View v2.0)*
*Document standard: Business View v2 | Source session: December 2026*
