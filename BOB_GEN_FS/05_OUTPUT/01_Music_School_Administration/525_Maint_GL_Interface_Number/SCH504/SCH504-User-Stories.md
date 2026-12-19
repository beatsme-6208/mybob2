# Maint G/L Interface Number
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Maint G/L Interface Number** module (SCH504 / SCH504FM), module
S525. Each story is traceable to source logic; acceptance criteria can be tested directly
against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Maint G/L Interface Number -- S525 |
| Primary Program | SCH504 (OPM RPG) |
| Controller | None staged (no-CLP module -- called directly from the menu) |
| Menu | School to G/L interface area (calling menu option not confirmed from staged source) |
| Access Level | No auth program call in the staged entry point; enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SCH504_Maint_GL_Interface_Number\ (SCH504.RPG, SCH504FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Find interface numbers | US-002 |
| Epic 3: Maintain interface numbers | US-003, US-004, US-005 |
| Epic 4: Reporting | US-006 |

## How to Access This Module

From the calling school administration menu (option number not confirmed from staged
source). Screen 1 of SCH504FM ("SCH504-1 -- G/L Interface Number Maintenance") shows the
G/L Interface No with description, the G/L Batch Wave No with wave description, the
system date/time, and the command key hints.

## Epic 1: Access

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** this maintenance function to be reachable only through authorised menu paths
**So that** the G/L interface number register cannot be changed by unauthorised users

Acceptance Criteria:
- No CLP wrapper is staged for SCH504 and the program makes no auth program call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The program resolves the signed-on user ID to a registered user number (MENUPRF) and
  records it in the created/updated audit fields of every save.
- If the user has no registered number, the audit fields are written as zero (the module
  does not refuse entry on that basis).

Source: SCH504.RPG lines 27-28, 49-52, 520-535; no CALL of an auth program in the source.

## Epic 2: Find interface numbers

### US-002 | Find the right interface number

**As a** school administration user
**I want to** locate an interface number by typing it, searching by number, searching by
wave, or rolling
**So that** I can reach the record I need to maintain

Acceptance Criteria:
- I can type a 6-digit G/L Interface No directly on screen 1 and press Enter.
- Pressing Cmd 03 opens the interface number search (SCH503); a returned number and wave
  fill the screen; backing out (zero return) simply redisplays.
- Pressing Cmd 04 opens the wave search (SCH501); a found wave fills the wave field.
- The Roll-Up / Roll-Down keys step through existing SCHGLR records in file order,
  displaying each record's number, description, wave and wave description.
- A zero interface number shows error 01 "Please enter Interface no."; a wave that does
  not exist in the wave file shows error 02 "Invalid Wave no. entered."

Source: SCH504.RPG lines 100-205; SCH504FM.DSPF SCRN1 lines 37-64.

## Epic 3: Maintain interface numbers

### US-003 | Create or update a G/L interface number

**As a** school administration user
**I want to** set the description and the G/L debit and credit accounts for an interface
number
**So that** the posting run numbers carry the correct accounts and description

Acceptance Criteria:
- Entering a number/wave combination that has no existing record opens screen 2 with
  blank detail fields (description, debit account, credit account) and the Delete key
  inactive.
- Entering an existing combination opens screen 2 with the current values and the Delete
  key active.
- On Cmd 07 the system validates: description not blank (error 09); each non-zero account
  exists in the G/L account master for the entered combination (errors 03-08).
- A passing Cmd 07 updates an existing record or creates a new one keyed by interface
  number + wave, records the saving user, date and time in the audit fields, and returns
  to screen 1.

Source: SCH504.RPG lines 207-231, 309-546.

### US-004 | Delete a G/L interface number

**As a** school administration user
**I want to** remove an interface number that is no longer needed
**So that** the register stays clean

Acceptance Criteria:
- The Delete key (Cmd 24) is available only when an existing record is loaded on screen 2.
- The first Cmd 24 press shows error 10 "Enter Cmd 24 again to accept deletion of this
  Interface no." and nothing is deleted.
- A second Cmd 24 press deletes the record and returns to screen 1.
- No check is made whether the number was already used on a posted G/L journal entry (see
  Known Gaps).

Source: SCH504.RPG lines 287-307; ERR line 562.

### US-005 | Use the G/L account search to fill in account numbers

**As a** school administration user
**I want to** pick a G/L account from a search instead of typing the major/minor/store
numbers
**So that** I do not mistype an account

Acceptance Criteria:
- On screen 2, Cmd 05 opens the G/L account search (GL0087) with the company number
  pre-set (this key was moved from Cmd 03 by the 16 Nov 2015 amendment).
- A returned account fills the debit side when the debit fields are all zero; otherwise
  it fills the credit side when the credit fields are all zero.
- Backing out of the search (zero return) leaves the fields unchanged.
- Filled values still pass the normal account existence validation on save.

Source: SCH504.RPG lines 251-285; SCH504.RPG header lines 7-8.

## Epic 4: Reporting

### US-006 | Print the interface number file

**As a** school administration user
**I want** a printed listing of the interface numbers
**So that** the register can be reviewed on paper

Acceptance Criteria:
- Cmd 05 on screen 1 submits the listing (report program SCH505) through the shared batch
  driver SBMPGM and immediately redisplays screen 1.
- The listing content and layout are produced by SCH505, which is not staged: "Unable to
  determine from source code."

Source: SCH504.RPG lines 128-134.

## Known Gaps and Business Risks

- SCH503 (interface search), SCH501 (wave search), SCH505 (listing report) and GL0087
  (account search) are not staged; their behaviour beyond call parameters is "Unable to
  determine from source code."
- Delete performs no in-use check against posted G/L journal entries -- deleting a number
  already used on a posting is possible from this module.
- SCHGLR / SCHGLI / GLMSTR physical layouts are not staged; field types are inferred from
  program usage.

## Considerations for Modernisation

- Add an in-use guard to the delete (posted journal entries).
- Replace the two-press delete convention with a confirmation dialog.
- Consolidate the six-branch account existence check per side into one lookup.
- Document the search and report companions (SCH501 / SCH503 / SCH505 / GL0087) before
  migration.

---
*End of SCH504 User Stories (Business View v2.0)*
*Version history: 2.0 (December 2026) -- copied+adapted from S522 set (SCH504 is the same program under two S Nos; see S501_S600_DOC_BUILD_INSTRUCTIONS.md section 10.1)*
*Document standard: Business View v2 | Source session: December 2026*
