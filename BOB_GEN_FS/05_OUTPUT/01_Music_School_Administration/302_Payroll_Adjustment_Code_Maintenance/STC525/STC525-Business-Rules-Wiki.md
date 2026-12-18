# Payroll Adjustment Code Maint
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Payroll
Adjustment Code Maintenance module (STC525) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module maintains payroll adjustment codes -- a short code plus a description. Each
record lives in the Payroll Adjustment Code table (STCRSN). The screen is a single
entry/browse screen (SCRN1); the actual save is delegated to a separate maintenance
program (STC529), which also opens its own entry when adding a new code.

**DDS screen references:** SCRN1 (adjustment code and description) -- confirmed from
local read of 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525FM.DSPF.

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

The Payroll Adjustment Code Maintenance module allows authorised users to maintain the
payroll adjustment codes used by the payroll functions of the Music School
Administration System. An adjustment code is a 2-character code with a 40-character
description.

The screen lets the user:

- **Browse** all adjustment codes with the roll keys (wrap-around at both ends).
- **Enter an existing code** and see its description; pressing Enter checks the code,
  and Cmd07 (Accept) additionally hands the code to the maintenance program (STC529)
  with a non-add flag.
- **Add a new code** with Cmd09 (Add Record): the code field is cleared and the
  maintenance program (STC529) is called with an "add" flag and a blank code -- the
  actual new-code entry therefore happens inside STC529.
- **Search for a code** with Cmd02 (Adj Code Srch) using the search program STC527.
- **Print** a listing of the codes with Cmd05 (submitted to batch, program STC528).

| Property | Value |
|---|---|
| Module Name | Payroll Adjustment Code Maint |
| Primary Program | STC525 |
| Controller | STC525CL |
| Screen File | STC525FM |
| DDS Record Formats | SCRN1 (entry and browse) |
| Primary Database File | STCRSN -- Payroll Adjustment Code |
| Related Files | MENUCTL (System Control) |
| Business Area | Music School Administration -- Teacher Payroll |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu.
The exact menu option number was not confirmed from source code. Access requires a
registered School User account with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Payroll Adjustment Code Maint |
| 3 | Select the option |
| 4 | The system silently checks the School User registration and access level (SGM580, minimum level 1) |
| 5 | If authorised, the Payroll Adjustment Code screen (SCRN1) opens |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in STC525-User-Stories.md.

- **US-001:** Secure access to Payroll Adjustment Code Maintenance
- **US-002:** Browse adjustment codes with the roll keys
- **US-003:** Check and accept an existing adjustment code (Cmd07)
- **US-004:** Add a new adjustment code (Cmd09)
- **US-005:** Search for an adjustment code (Cmd02)
- **US-006:** Print the adjustment code listing (Cmd05)

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (STC525CL) retrieves the IBM i user profile and calls
SGM580 before launching STC525. If the check fails, the program ends silently with no
message.

**Business Impact:**
- Pass: SCRN1 opens.
- Fail: The program exits silently and the user returns to the calling menu.

Source: STC525CL.CLP lines 20-29 (RTVUSRPRF, CALL SGM580, IF &CANCOD *NE 'OK' GOTO END, CALL STC525).

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1, fixed in the
controller program. It cannot be changed without a source code change and recompile.

Source: STC525CL.CLP line 6 (DCL &MINLVL VALUE(1)).

---

### BR-003: Adjustment Code Cannot Be Blank on Check or Accept

**Rule:** When pressing Enter or Cmd07, the Adjustment Code must not be blank.

**Business Impact:**
- Fail: "Adjustment Code cannot be blank !" is shown on SCRN1 and the code field is
  highlighted.

Source: STC525.RPG lines 97-101 (ADJCD IFEQ *BLANK -> ERR,1, indicator 21).

---

### BR-004: Adjustment Code Must Exist in the Adjustment Code Table

**Rule:** The Adjustment Code entered must exist in the Payroll Adjustment Code table
(STCRSN). When found, the code's description is displayed on the screen; when not
found, the description is cleared and an error is shown.

**Business Impact:**
- Pass: Description shown in blue at the right of the code line.
- Fail: "Adjustment Code not exist, please check !" is shown on SCRN1 and the code
  field is highlighted.

Source: STC525.RPG lines 103-110 (CHAIN STCRSN; found loads the description field STARDS; not found blanks the description and fails with ERR,2).

---

### BR-005: Accept (Cmd07) Passes the Code to the Save Program as a Non-Add

**Rule:** After the code has been validated (BR-003, BR-004), pressing Cmd07 (Accept)
hands the code to the maintenance program STC529 together with the user identity and a
BLANK add flag -- i.e. as an update/re-save of the existing code. Plain Enter performs
the same checks but returns to the screen without calling the save program. What STC529
actually does with an update call is Unable to determine from source code (STC529 not
staged).

Source: STC525.RPG lines 112-121 (NKG guard: Enter returns to start; Cmd07 falls to ADDREC: CALL STC529 PARM ADJCD, INNUMB, ADDFLG; the add flag was blanked at the top of each loop, line 38).

---

### BR-006: Add (Cmd09) Clears the Code and Launches the Save Program in Add Mode

**Rule:** Pressing Cmd09 (Add Record) blanks the Adjustment Code field, sets the add
flag to 'A', and immediately calls STC529 with the blank code and the add flag. The
screen in this module never collects the new code or description itself -- the actual
new-code entry happens inside STC529. The behaviour of STC529 in add mode is Unable to
determine from source code (STC529 not staged).

Source: STC525.RPG lines 69-73 (KI: MOVEL 'A' ADDFLG; MOVEL *BLANK ADJCD; GOTO ADDREC) and lines 116-121 (ADDREC: CALL STC529 PARM ADJCD, INNUMB, ADDFLG).

---

### BR-007: Search (Cmd02) Fills the Code and Immediately Saves as a Non-Add

**Rule:** Pressing Cmd02 (Adj Code Srch) opens the adjustment code search program
STC527. If the user cancels the search (no code returned), the description is cleared
and the screen stays as is. If the user picks a code, the program jumps straight to
the save point and calls STC529 with the picked code and a BLANK add flag -- the picked
code is therefore re-saved as an update without any further user action.

**Business Impact:**
- This is an unusual flow: a successful search does not merely fill the screen field,
  it also triggers the save call immediately.
- The behaviour of the search program STC527 and of the save call are Unable to
  determine from source code (STC527 and STC529 not staged).

Source: STC525.RPG lines 56-65 (KB: CALL STC527 PARM ADJCD; if blank clear description and continue; else GOTO ADDREC with add flag still blank).

---

### BR-008: Roll-Up and Roll-Down Browse Wraps at Both Ends

**Rule:** The Roll-Up and Roll-Down keys page through all adjustment codes
sequentially. Forward past the last record wraps to the first; backward past the first
wraps to the last. Each browsed record shows the 2-character code and its description.

Source: STC525.RPG lines 75-95 (SETLL at lowest value / SETGT at highest value wrap logic; loads code STARSC and description STARDS).

---

### BR-009: Print (Cmd05) Submits the Listing Program to Batch

**Rule:** Pressing Cmd05 (Print) submits the adjustment code listing program STC528 to
run in the background via the shared batch submission utility (SBMPGM). The user is
not blocked while the report runs. The contents and layout of the listing are defined
in STC528: Unable to determine from source code (STC528 not staged).

Source: STC525.RPG lines 49-53 (KE: CALL SBMPGM PARM 'STC528', GOTO START).

---

### BR-010: The 2008 Status-Field Change Is Not Reflected in This Program

**Rule:** The program header notes that on 24 Sept 2008 a record-status field (STCSTS)
was added to the Payroll Adjustment Code table. This staged version of STC525 does not
read, display, or check that status field anywhere: there is no active/inactive filter
on browse, no status check on Enter/Cmd07, and no status shown on the screen. Whether
the status field is enforced by the save program (STC529) is Unable to determine from
source code (STC529 not staged).

Source: STC525.RPG lines 7-10 (header note); no reference to STCSTS anywhere in the staged program body or in the screen file.

---

### BR-011: Cmd03 Is Declared on the Screen But Has No Function

**Rule:** The screen file declares a Cmd03 (F3) key, but the program contains no
handler for it and no on-screen label. Pressing Cmd03 has no effect.

Source: STC525FM.DSPF line 15 (CF03 declared); STC525.RPG contains no KC command-key handler.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Payroll Adjustment Code Maint] --> B{SGM580 School User check, minimum level 1}
    B -- not authorised --> C[Program ends silently, return to menu]
    B -- authorised --> D[SCRN1: entry screen opens]
    D --> E{User action on SCRN1}
    E -- Cmd01 Return --> F[Exit module]
    E -- Cmd05 Print --> G[Submit STC528 listing to batch via SBMPGM] --> D
    E -- Cmd09 Add Record --> H[Blank the code, set add flag, call STC529 in add mode] --> I[Return to SCRN1]
    E -- Cmd02 Adj Code Srch --> J[Open search program STC527]
    J -- user cancels --> K[Clear description, stay on SCRN1] --> D
    J -- user picks a code --> L[Call STC529 with picked code, add flag blank, as update] --> D
    E -- Roll keys --> M[Page through adjustment codes with wrap, show code and description] --> D
    E -- Enter or Cmd07 --> N{Adjustment Code not blank?}
    N -- no --> O[Error: Adjustment Code cannot be blank] --> D
    N -- yes --> P{Code exists in Payroll Adjustment Code table?}
    P -- no --> Q[Error: Adjustment Code not exist] --> D
    P -- yes --> R[Show description] --> S{Cmd07 pressed?}
    S -- no --> D
    S -- yes --> T[Call STC529 with code, user, add flag blank, as update] --> D
```

Narrative:

1. The user selects the module from the menu. STC525CL performs the SGM580 School User
   check (minimum level 1). On failure the program ends silently.
2. SCRN1 opens. The user can: Cmd01 exit; Cmd05 print (batch); Cmd09 add; Cmd02
   search; Enter or Cmd07 check/accept; Roll keys to browse.
3. On Enter/Cmd07 the system validates that the code is present and exists, showing
   the description when it does. Cmd07 additionally calls STC529 to re-save the code.
4. Cmd09 clears the code and hands control to STC529 in add mode (the new-code entry
   happens there). Cmd02 opens STC527; a picked code is passed to STC529 as an update
   immediately.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Adjustment Code (Enter or Cmd07) | Must not be blank | "Adjustment Code cannot be blank !" |
| V-002 | SCRN1 | Adjustment Code (Enter or Cmd07) | Must exist in Payroll Adjustment Code table (STCRSN) | "Adjustment Code not exist, please check !" |

Note: neither the add path (Cmd09) nor the search path (Cmd02) runs these checks in
this module -- the code passed to STC529 on those paths is a blank code (add) or a
search-selected code (search).

---

## 7. Data Entities

### Payroll Adjustment Code (STCRSN)

**Purpose:** The central data store: one record per adjustment code. Each record holds
a 2-character code (unique key) and a 40-character description. A record-status field
(STCSTS) was added to the table in Sept 2008 but is not used by this staged program
version. Not written directly by this module -- all saves go through STC529. The
complete physical layout is Unable to determine from source code (STCRSN file source is
not staged).

| Business Field Name | Description | Rule |
|---|---|---|
| Adjustment Code | 2-character code, unique key | Referenced by the payroll functions |
| Adjustment Description | 40-character text explaining the code | Displayed on SCRN1 |
| Record Status | Added 24 Sept 2008 (field STCSTS) | Not used by this module: Unable to determine from source code where it is enforced |

### System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1), called by STC525CL | Available (SCSRC) |
| STC529 | Adjustment code save processor (Cmd09 add, Cmd07 accept, Cmd02 search-pick) | Not found |
| STC527 | Adjustment code search popup (Cmd02) | Not found |
| STC528 | Adjustment code listing (Cmd05, submitted via SBMPGM) | Not found |
| DATE10 | Retrieve current date with century | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCRSN | Read (browse, check, and search-fill only) | Primary entity; writes delegated to STC529 |
| MENUCTL | Read | Screen header text |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 from STC525CL |
| Access level | Hardcoded as 1 in STC525CL; requires a source change to modify |
| Write authority | No direct writes in this module; STC529 performs all file updates |
| Delete | No delete function in this module |
| Search function | Cmd02 delegates to STC527 (not staged); a picked code is re-saved via STC529 immediately |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Adjustment Code cannot be blank !" | Adjustment Code blank on Enter/Cmd07 | SCRN1 row 19 |
| ERR,2 | "Adjustment Code not exist, please check !" | Code not found in STCRSN on Enter/Cmd07 | SCRN1 row 19 |

> **Note:** messages ERR,3 through ERR,15 are declared in the array but never assigned
> in the staged source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| All save/search/listing programs missing from staging | STC527 (search), STC528 (listing), and STC529 (save) have no staged source. What a save actually changes, what the search screen looks like, and what the listing contains cannot be documented. | BR-005, BR-006, BR-007, BR-009 |
| Add entry happens in another program | Cmd09 does not collect the new code on this screen; it launches STC529 in add mode with a blank code. The user is handed to an unseen screen/flow for the actual entry. | BR-006 |
| Search immediately saves | A successful Cmd02 search triggers the save call with the picked code as an update, with no confirmation step in this module. | BR-007 |
| Status field not enforced here | The 2008 addition of a record-status field to the adjustment code table has no effect in this staged program: invalid or inactive codes are not filtered or flagged on browse or check. Enforcement, if any, would be in STC529. | BR-010 |
| Primary file definition missing | The STCRSN physical file source is not staged; the complete record layout (including the 2008 status field) cannot be confirmed. | BR-010 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in STC525CL. Changing the security threshold requires a programmer to edit and recompile. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Consolidate the save logic into this module (or document STC529's flow).** Today
   the add path hands a blank code to an un-staged program and the search path
   re-saves a code without confirmation. A single, visible save flow with validation
   would be easier to operate and test.

2. **Use the record-status field.** The table carries a status field added in 2008;
   the screen neither shows nor checks it. A modernised module should show the status
   and block operations on inactive codes (subject to confirming the intended status
   semantics with the business).

3. **Make the access level configurable.** MINLVL=1 is hardcoded in the controller. A
   modern system should keep per-menu authority in a configuration table.

4. **Remove or explain the dead Cmd03 key declaration.** The screen file declares a
   key that does nothing.

5. **Recover or rebuild the missing programs.** STC527, STC528, and STC529 must be
   located or rewritten before any migration can guarantee identical behaviour.

---

*End of STC525 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC525_Payroll_Adjustment_Code_Maintenance\STC525FM.DSPF*
*Business rules traced to local staged source: STC525.RPG, STC525CL.CLP, STC525FM.DSPF*
*Document standard: Business View v2 | December 2026*
