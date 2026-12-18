# Teacher Class Relief Entry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Class Relief Entry module (STC721CL/STC721) in plain business language. It is intended
for business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**Staged source references:** STC721CL.CLP, STC721.RPG, STC721FM.DSPF (single record
format SCRN1) -- confirmed from local read of
01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\.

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

The Teacher Class Relief Entry module is the starting point for entering class relief for
a teacher's leave application. The user provides (or searches for) one leave application
number; the module validates that the application exists and has not been voided, and
then hands the work over to the relief entry processing program (STC722), which performs
the actual class-by-class relief entry for that application. STC721 itself is a thin
gateway screen: it holds one field (the leave application number), enforces the
not-blank / exists / not-voided rules, and delegates.

| Property | Value |
|---|---|
| Module Name | Teacher Class Relief Entry |
| Primary Program | STC721 |
| Controller | STC721CL |
| Screen File | STC721FM |
| DDS Record Formats | SCRN1 (single screen) |
| Primary Database File | STCAPL (teacher leave application) -- read-only |
| Related Files | MENUCTL (screen header/footer) |
| Business Area | Music School Administration -- Teacher Leave / Class Relief |

---

## 2. How to Access This Module

This module is accessed from the teacher leave / class relief menu area (the exact menu
option number is Unable to determine from source code). Access requires a registered
school user with access level 1 or higher; the check runs silently before the screen
opens.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the teacher leave / class relief menu area |
| 3 | Select the Teacher Class Relief Entry option |
| 4 | The system silently checks the school user registration and access level (minimum 1) |
| 5 | If authorised, the Teacher Class Relief Entry screen opens with a single Leave Application# field |
| 6 | If not authorised, the program ends silently and the user returns to the menu |

---

## 3. User Stories

Full stories with acceptance criteria are in `STC721-User-Stories.md`.

1. US-001 -- Secure access to Teacher Class Relief Entry
2. US-002 -- Identify the leave application batch to process
3. US-003 -- Enter class relief for the application
4. US-004 -- Be protected from invalid or voided batches

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered school user account can open this module. The CL
controller calls the school-user authority check before showing any screen; on failure the
program ends silently with no message.

Source: STC721CL.CLP lines 21-23 -- CALL SGM580 with 'SCH', user profile, MINLVL=1; if the returned code is not 'OK', GOTO END.

### BR-002: Minimum Access Level 1 (Hardcoded)

**Rule:** The minimum access level required is 1, fixed in the controller source. Changing
it requires a source change and recompile.

Source: STC721CL.CLP line 6 -- &MINLVL declared with value 1.

### BR-003: Leave Application Number Must Not Be Blank

**Rule:** When the user presses Enter or Cmd07, the Leave Application# field must be
filled. A blank field is rejected with an error. (On the Cmd02 search path, cancelling the
search and leaving the field empty simply returns to the screen without an error.)

Source: STC721.RPG lines 76-80 -- on the Enter/Cmd07 path, MAPP# = 0 raises ERR,1 "Leave Application# must not be BLANK !".

### BR-004: Leave Application Must Exist

**Rule:** The entered (or selected) application number must exist in the teacher leave
application file. A number that does not exist is rejected with an error on both the
search path and the Enter/Cmd07 path.

Source: STC721.RPG lines 56-62 and 82-87 -- CHAIN STCAPL by application number; not found raises ERR,2 "Leave Application# is not exist, please check !".

### BR-005: Voided Batches Cannot Proceed

**Rule:** If the application's status is V (voided), processing is refused with the error
"Leave Application batch is VOIDED, not allowed to proceed!" on both entry paths. This is
the guard that keeps voided applications out of the relief entry process.

Source: STC721.RPG lines 63-68 and 88-93 -- when the application status equals 'V', ERR,04 is raised and control returns to the screen.

### BR-006: Cmd02 Opens the Leave Application Search

**Rule:** Pressing Cmd02 opens the leave application batch search program (STC720). If the
user selects an application there, the application number is filled in and validated
(exists, not voided) and, if valid, the relief entry process starts directly. If the user
cancels the search, the screen re-displays with the field unchanged.

Source: STC721.RPG lines 52-74 -- Cmd02: CALL STC720 returning the application number; valid selection jumps straight to the relief entry call (NEXTS tag); cancelled selection returns to the screen.

### BR-007: Cmd07 Delegates Relief Entry to STC722

**Rule:** After a valid application number is in place, pressing Cmd07 (Accept) starts the
actual class relief entry by calling STC722 with the school user number and the
application number. STC721 performs no relief entry itself.

Source: STC721.RPG lines 96-104 -- Cmd07 gate (NKG); NEXTS tag: CALL STC722 with the user number and the application number.

### BR-008: This Module Writes No Data

**Rule:** STC721 opens its database files read-only. All relief entry data effects happen
inside the called program STC722.

Source: STC721.RPG F-specs -- STCAPL opened without update; no write/update/delete operations in the source.

### BR-009: Screen Shows System Date and Time

**Rule:** The screen header shows the current date (day/month/year, with century, via the
shared date utilities) and the current time.

Source: STC721.RPG lines 30-40 (DAT508 + DAT507 for the date, TIME for the time); STC721FM.DSPF row 1 col 71 (date) and row 2 col 71 (time).

### BR-010: Two Error Messages Are Defined but Never Used

**Rule:** The error table contains two messages ("Student Not exist, please check !" and
"Pls check who is accessing student before pressing Cmd 05.") that are never referenced by
any active code. They are student-module leftovers carried into this program's template.

Source: STC721.RPG O-specs lines 114-115 (ERR items 03 and 05) -- no C-spec references these items; only items 01, 02 and 04 are referenced.

### BR-011: Search Program Was Switched From STC723 to STC720

**Rule:** The Cmd02 search currently calls STC720. The earlier search program (STC723)
still appears in the source as a commented-out call (modification stamp 11094) and is not
used at runtime.

Source: STC721.RPG lines 53-54 -- the STC723 call is commented out (column 7 '-') with stamp 11094, immediately above the active STC720 call.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start - select Teacher Class Relief Entry from menu] --> B{School user authority check SGM580, minimum level 1}
    B -->|Fail| C[Exit silently to menu]
    B -->|Pass| D[Display Teacher Class Relief Entry screen with Leave Application# field]
    D --> E{User action}
    E -->|Cmd01 Return| F[Exit to menu]
    E -->|Cmd02 Search| G[Open leave application search program STC720]
    G -->|Selection made| H{Application exists and not voided}
    G -->|Cancelled| D
    H -->|No| I[Show error and redisplay screen]
    I --> D
    H -->|Yes| J[Start relief entry program STC722 with user number and application number]
    J --> D
    E -->|Enter with blank field| I
    E -->|Enter or Cmd07| K{Application exists and not voided}
    K -->|No| I
    K -->|Yes, Cmd07 pressed| J
    K -->|Yes, Enter only| D
```

**Figure 1:** STC721 Teacher Class Relief Entry -- main process flow.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Leave Application# (Enter/Cmd07) | Must not be blank | "Leave Application# must not be BLANK !" |
| V-002 | SCRN1 | Leave Application# (Cmd02 selection or Enter/Cmd07) | Must exist in the leave application file | "Leave Application# is not exist, please check !" |
| V-003 | SCRN1 | Leave Application# (Cmd02 selection or Enter/Cmd07) | Status must not be V (voided) | "Leave Application batch is VOIDED, not allowed to proceed!" |

---

## 7. Data Entities

### Teacher Leave Application (STCAPL)

**Purpose:** The record being processed. One record per teacher leave application.
Referenced read-only: existence is checked and the application status is inspected for
the void guard.

| Business Field Name | Description | Rule |
|---|---|---|
| Application Number | Unique number of the leave application (8-digit, displayed Z-edited) | Entered on SCRN1 or filled by the Cmd02 search |
| Application Status | Life-cycle status of the application (1-character code) | V = voided; voided applications are refused |
| Teacher Number | The applying teacher | Not displayed on this screen |
| Leave Type | 2-character leave type code | Not displayed on this screen |

Other fields of this file: Unable to determine from source code (physical file source not
staged; only the fields referenced by this module are documented).

### System Control (MENUCTL)

**Purpose:** Provides the centred system name (screen header) and the footer title text.
Read-only.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (MINLVL=1) -- called by STC721CL | Available |
| STC720 | Leave application batch search popup (Cmd02; returns the application number) | Not found |
| STC722 | Class relief entry processing (called with user number + application number after validation) | Not found |
| STC723 | Former search program -- call commented out (stamp 11094); not used at runtime | Not found |
| DAT508 | Retrieve the current screen date with century | Available |
| DAT507 | Date format conversion (day-month-year to year-month-day) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| STCAPL | Read (chain) | Existence and status (void) check |
| MENUCTL | Read (chain 1) | Screen header/footer text |
| STC721FM | Read/Write (display) | Single screen format SCRN1 |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from STC721CL with 'SCH' user type and MINLVL=1; silent exit on failure |
| Access level | Hardcoded as 1 in the controller; requires source change to modify |
| Void guard | Applications with status V are refused before the relief entry program is called |
| Record locking | None -- the module opens its files read-only |
| Audit trail | No audit fields are written by this module; any audit happens inside STC722 (Unable to determine from source code -- STC722 source not available) |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each); three are used and two are unused leftovers.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Leave Application# must not be BLANK !" | Leave Application# is blank on Enter/Cmd07 | SCRN1 row 19; field highlighted |
| ERR,2 | "Leave Application# is not exist, please check !" | The application number does not exist in the leave application file | SCRN1 row 19; field highlighted |
| ERR,3 | "Student Not exist, please check !" | Defined but never referenced -- student-module leftover | -- |
| ERR,4 | "Leave Application batch is VOIDED, not allowed to proceed!" | The application status is V (voided) | SCRN1 row 19; field highlighted |
| ERR,5 | "Pls check who is accessing student before pressing Cmd 05." | Defined but never referenced -- student-module leftover (there is no Cmd05 on this screen) | -- |

> **Note:** ERR,2 contains the non-standard wording "is not exist". This is preserved
> verbatim as it appears in the source code and in the running system.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Core processing program STC722 source not available | The actual relief entry (what is created or updated, validations performed, screens shown) happens inside STC722, whose source was not found in the staged BIBASSRC sources. The business effect of a successful Cmd07 cannot be documented until STC722 is reviewed. | BR-007, BR-008 |
| Search program STC720 source not available | The Cmd02 search (fields, filters, selection behaviour) happens inside STC720, which was not found in the staged sources. | BR-006 |
| Dead error messages | Two error messages (ERR,3 and ERR,5) reference students and a Cmd05 that does not exist on this screen. Cosmetic maintenance debt; they can never be displayed. | BR-010 |
| Superseded search call left in source | The commented-out STC723 call (stamp 11094) could mislead future maintainers about which search program is authoritative. | BR-011 |
| Declared roll keys are unused | The display file declares Roll-Up/Roll-Down keys but the program has no roll logic; the keys do nothing on this screen. | -- |
| Physical file definition not staged | The STCAPL physical file source is not in the staging area; field details beyond program usage are not documented. | -- |

---

## 12. Considerations for Modernisation

1. **Recover or re-specify STC722 and STC720.** Both programs' sources are missing from
   the source library; a migration cannot be scoped without their full specifications.

2. **Clean up the error table.** Remove the two unused student-module messages and the
   commented-out STC723 call so the source reflects reality.

3. **Unify wording of existence errors.** "is not exist" should be "does not exist".

4. **Remove or implement the unused roll keys.** The display file declares roll keys that
   the program never uses.

5. **Replace shared date utilities with built-in date handling.** The screen date uses
   two utility calls; modern RPG date built-ins would remove the dependency.

6. **Consider a status dropdown instead of a raw void check.** The module only knows the
   status code V; a modern design would surface the application status (and the full
   status catalogue) to the user rather than refusing with a terse error.

---

*End of STC721 Business Rules Wiki (Business View v2.0)*
*Source files: STC721CL.CLP (31 lines), STC721.RPG (116 lines), STC721FM.DSPF (52 lines) -- 01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\*
*Document standard: Business View v2 | December 2026*
