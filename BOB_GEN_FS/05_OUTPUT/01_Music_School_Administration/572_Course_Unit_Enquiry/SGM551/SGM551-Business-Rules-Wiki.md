# Course Unit Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Course
Unit Enquiry module (S572, controller SGM551CL, program SGM551) in plain business
language. It is intended for business stakeholders, system analysts, testers, and anyone
planning migration or modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SGM551_Course_Unit_Search\`: SGM551CL.clp, SGM551.rpg, SGM551FM.dspf).
Statements marked "Unable to determine from source code" indicate areas where the source
does not provide sufficient evidence to make a definitive claim.

**Important behavioural note:** large parts of the interactive screen logic in SGM551
(search-field entry, search-key switching, paging, line selection, detail view) are
present in the source but **commented out**. In the current compiled behaviour the module
displays a single initial page of course unit records and can only be left with the
Return command. These disabled features are documented below as known gaps (section 11)
rather than as working rules.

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

The Course Unit Enquiry module (menu name "Course Unit Enquiry", S No S572) lists course
unit master records. The program supports four search keys in its design -- course unit
short name, course unit number, course short name, and course number -- and was
extended over time with a detail screen (2006) and with age-range and lessons-per-month
columns (2014).

| Property | Value |
|---|---|
| Module Name | Course Unit Enquiry (S572) |
| Controller | SGM551CL (CLP, no authorisation call) |
| Primary Program | SGM551 (OPM RPG, 464 lines) |
| Screen File | SGM551FM (5 record formats: list, subfile, command line, key-picker, detail) |
| Business Area | Music School Administration -- Course Master Data |
| First written | 22/06/2000 (Janice Tay per header) |

The controller calls the program with a fixed sentinel unit number (999999) and a blank
short name, which puts the module in enquiry-only mode. In that mode the program loads
one page (10 lines) of course unit records ordered by course unit short name, and the
session ends only via the Return command. Paging, re-search, selection and the detail
screen all exist in the source but are commented out (section 11).

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is not confirmed from the staged source.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Course Unit Enquiry |
| 3 | Select the option; SGM551CL calls SGM551 with unit number 999999 and blank short name |
| 4 | The list screen is displayed with the first page of course unit records (by unit short name) |
| 5 | Pressing the Return command (Cmd 01) ends the module and returns to the menu |

Note: SGM551CL performs NO School User (SGM580) check and no other authorisation of its
own (see BR-001). The command line text advertises search-key commands and X/I marks,
but the corresponding processing is commented out of the program (see section 11).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SGM551-User-Stories.md.

- **US-001:** Launch the Course Unit Enquiry from the menu
- **US-002:** View a page of course unit records
- **US-003:** Launch the enquiry pre-focused on a course unit (program-to-program call)

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM551CL declares a unit number (fixed value 999999) and a
blank 8-character short name, and calls SGM551 passing both. It contains no SGM580
School User check, no user-profile retrieval, and no access-level logic. Access control
therefore relies entirely on the calling menu and on IBM i object authority.

Source: SGM551CL.clp lines 1-11 (two DCL statements and one CALL SGM551 PARM(&XGUNUM
&XGUSNM)).

---

### BR-002: Enquiry-Only Mode When Called From The Menu

**Rule:** The program distinguishes its caller: if the unit number parameter is the
sentinel 999999 (which is exactly what SGM551CL always passes), a "selection enabled"
internal flag is left OFF, and the module runs as a plain enquiry. If another program
calls SGM551 with a real unit number, the flag is switched ON, allowing that caller to
receive a selected unit back. Through the menu, selection is therefore never available
even in principle.

Source: SGM551.rpg lines 79-83 (if unit number parameter not 999999 set the selection
indicator); SGM551CL.clp line 3 (VALUE(999999)).

---

### BR-003: A Pre-Passed Unit Short Name Forces The Unit-Short-Name Search

**Rule:** If the caller passes a non-blank unit short name (the menu controller passes
blank, so this applies only to program-to-program calls), the search key is forced to
"course unit short name" and the typed value is pre-filled into the screen's unit short
name field. The program then blanks the passed values after using them.

Source: SGM551.rpg lines 86-94 (if short name parameter not blank: set search key 1,
copy into the screen field; then zero unit number and blank the short name parameter).

---

### BR-004: Four Search Keys Are Defined; Only The First Is Reached In Current Behaviour

**Rule:** The program's design toggles between four search keys, in this order:
(1) course unit short name, (2) course unit number, (3) course short name,
(4) course number. The key number drives which file and which key the list is
positioned on. However, the user actions that would change the key (the Toggle command,
the Search Key Fields command, and typing new search fields) are all commented out of
the current source, so in practice only key 1 (course unit short name) -- the default
after the initial toggle -- is ever used.

Source: SGM551.rpg header lines 10-15 (key mapping), NEWOPT lines 187-190 (SETLL per
key: key 1 on SGMCCUL1, key 2 on SGMCCU, key 3 on SGMCCTJ1, key 4 on SGMCCUL2),
commented-out blocks at lines 114-136 (Cmd 04, Cmd 05, Change key 02 all disabled).

---

### BR-005: The List Page Holds 10 Lines

**Rule:** Every page load writes exactly 10 records to the subfile regardless of the
active search key (the page counter is 10 for all keys); the display subfile physically
accommodates 11 lines with a page size of 10. The initial menu-driven run therefore
shows up to 10 course unit lines.

Source: SGM551.rpg line 71 (page size = 10), LDSFLE lines 202-232 (key 3 loop stops
when the line counter exceeds the page size) and lines 237-268 (keys 1/2/4 loop runs
for the page size); SGM551FM.dspf lines 26-27 (SFLSIZ 11, SFLPAG 10).

---

### BR-006: List Lines Show Course Unit Identity; Age And Lessons Columns Are Blank In Current Behaviour

**Rule:** Each list line is written with the course unit short name, description, course
short name, level, type, unit number, course number, and age-from / age-to /
lessons-per-month values. The 18/02/14 change added the age and lessons columns and
their population code, but the population statements (copying from the course unit
record and the course unit additional-info lookup) are commented out in the current
source, so those columns are written with zeroed/blank values in the current behaviour.

Source: SGM551.rpg LDSFLE lines 214-229 and 250-265 (17024-prefixed lines copy unit
identity fields; the description copy and the SGMCCA chain that would fill age/lessons
are commented out); header lines 21-22 (18/02/14 change note).

---

### BR-007: The Course Short Name Key Lists Courses, Not Units

**Rule:** When the course short name key is active (reachable only programmatically in
the current source), the page loop reads the course master logical file (course short
name order) instead of the unit files, and each line carries the course record's unit
view fields. The other three keys read the course unit file positioned on the
respective key (unit short name, unit number, or course number).

Source: SGM551.rpg LDSFLE lines 205-233 (key 3 branch reads SGMCCTJ1) vs lines
235-269 (keys 1/2/4 branch reads SGMCCUL1 / SGMCCU / SGMCCUL2).

---

### BR-008: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century, fetched
from the shared utility program DATE10 at start-up.

Source: SGM551.rpg lines 68-69 (CALL DATE10, parameter SCDATE); SGM551FM.dspf line 71
(SCDATE output field).

---

### BR-009: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains, and closes the shared menu control file
MENUCTL; the stored menu title is displayed in the top line of the screen.

Source: SGM551.rpg lines 63-65 (OPEN/CHAIN/CLOSE MENUCTL); SGM551FM.dspf line 42
(CTLCTR REFFLD from MENUCTL).

---

### BR-010: A Detail Screen And Its Lookups Exist But Are Unreachable In Current Behaviour

**Rule:** The source contains a complete detail-screen routine: it chains the course
unit file for the selected unit, translates the class type and certificate type codes
into descriptions via the TBLF04 table utility, converts the update/creation dates to
display format via DAT507, resolves the updating/creating user names from the school
user file (SCHUSR), and looks up the unit's "next course unit" record and its course
description from the course master. The only entry point to this routine (the 'I'
mark on a list line) sits inside the commented-out selection block, so the detail
screen cannot be reached in the current behaviour. Its logic is documented here for
preservation; its live status is "disabled in source".

Source: SGM551.rpg DSPDTL subroutine lines 280-369 (all lookups as listed); the only
caller is in the commented block at lines 160-164 ('I' selection).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Course Unit Enquiry] --> B[SGM551CL calls SGM551 with unit number 999999 and blank short name]
    B --> C[Enquiry-only mode - selection flag stays off]
    C --> D[Read menu control file, fetch screen date via DATE10]
    D --> E[Initial toggle sets search key 1 = course unit short name]
    E --> F[Position course unit file on unit short name, load first page of 10-11 lines]
    F --> G[Display list screen]
    G --> H{User action}
    H -->|Cmd 01| I[End - nothing returned]
    H -->|Other keys: 02/03/04/05 and X/I marks| J[Handlers are commented out - no effect in current behaviour]
    J --> G
```

---

## 6. Validation Rules

No validation logic is active in the current source. The design included a search-field
change handler and per-key protected-field clearing (SETSRC blanks the non-active
search fields), but the change handler is commented out, so no user-editable search
field is accepted. Numeric fields on the screen (unit number, course number) carry
format editing (EDTCDE Z) in the display definition.

---

## 7. Data Entities

Business names with the physical file name in parentheses.

### Course Unit Master (SGMCCU)

Course unit records. Fields used: unit short name, unit number, unit description, level,
type, course short name, course number, class size minimum/maximum, certificate type,
next-unit number, update/creation date-time-id, and the age/lessons fields that live on
the additional-info companion. Keyed three ways through its logical files. File
definition not staged.

### Course Unit Views (SGMCCUL1, SGMCCUL2, SGMCCTJ1)

Logical views used to position the list on each search key: SGMCCUL1 (unit short name
key), SGMCCU itself (unit number key), SGMCCTJ1 (course short name key, carrying unit
view fields), SGMCCUL2 (course number key). Definitions not staged; key composition is
inferred from the program's SETLL/READ usage.

### Course Unit Additional Information (SGMCCA)

Companion record per course unit holding age from, age to, and lessons per month.
Chained on the unit number in the design (commented out in current source). Definition
not staged.

### Course Master (SGMCCT)

Course records. Chained in the detail routine for the course description. Definition not
staged.

### School User Master (SCHUSR)

User records. Chained in the detail routine to resolve the updating and creating user
names. Definition not staged.

### Menu Control (MENUCTL)

Shared menu/session control record; only the menu title is used.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM551 | The enquiry program itself (called by SGM551CL) | Available (staged, this module) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| TBLF04 | Translate class type / certificate type codes to descriptions (detail screen, currently unreachable) | Available (MMSRC) |
| DAT507 | Convert YMD dates to display format (detail screen, currently unreachable) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMCCU | SETLL (key 2) + READ; CHAIN in detail routine | Course unit master |
| SGMCCUL1 | SETLL + READ (key 1) | Unit short name view |
| SGMCCUL2 | SETLL + READ (key 4) | Course number view |
| SGMCCTJ1 | SETLL + READ (key 3) | Course short name view |
| SGMCCA | CHAIN by unit number (design; commented out) | Age/lessons companion |
| SGMCCT | CHAIN in detail routine | Course description |
| SCHUSR | CHAIN in detail routine | User name resolution |
| MENUCTL | Open / Chain / Close | Menu title only |
| SGM551FM | Workstation display file | The list/detail screens |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE. No SGM580 call, no RTVUSRPRF in SGM551CL; SGM551 performs no user check either |
| Access level | Not applicable -- no check is made |
| Residual control | The calling menu and IBM i object authority only |
| Write authority | None -- the module is read-only (no file updates anywhere in the staged source) |

---

## 10. Error Messages

No user-defined messages exist in the staged source. SETLL/CHAIN misses are handled by
branching to the end-of-page or by blanking the looked-up value (for example a missing
SCHUSR chain blanks the user name, a missing next-unit chain blanks the next-unit
description). IBM i system messages surface directly to the user.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Interactive logic disabled in source | The search-field change handler (key 02), the roll-up page loader (key 03), the Search Key Fields command (Cmd 04), the Toggle Search command (Cmd 05), and the entire X-select / I-details processing block are commented out. The command line still advertises these commands, so the screen text and the actual behaviour do not match. Live selection/detail behaviour is therefore: none; any statement about them is "Unable to determine from source code" for the running system beyond what is in the (disabled) source. | BR-004, BR-005, BR-010 |
| Age/lessons columns populated by disabled code | The 18/02/14 columns (age from/to, lessons per month) are displayed but their population code is commented out; the columns show blank/zero in current behaviour. | BR-006 |
| No authorisation gate | Neither the controller nor the program checks the user. | BR-001 |
| File definitions not staged | SGMCCU, SGMCCUL1, SGMCCUL2, SGMCCTJ1, SGMCCA, SGMCCT, SCHUSR, MENUCTL DDS are not in staging; field meanings beyond program usage are Unable to determine from source code. | All file-dependent rules |
| Stale screen help text | SCRN3 still shows "Cmd 04 = Search Key Fields", "Cmd 05 = Toggle Search", "X = Select", "I = Details" although the handlers are disabled. | BR-004, BR-010 |

---

## 12. Considerations for Modernisation

1. **Decide the module's target behaviour.** Either restore the commented-out
   interactive block (search fields, key toggle, paging, X-select, I-details) or
   simplify the screen help text to match a browse-only function. Re-implementing from
   the disabled source is feasible -- all logic is present in the staged file.
2. **Re-enable or remove the age/lessons population** so the 2014 columns show real
   values (the SGMCCA chain and copies exist, disabled).
3. **Add a standard authorisation gate** (SGM580-style) in the controller.
4. **Recover the file definitions** (SGMCCU family, SGMCCTJ1, SGMCCA, SCHUSR) into the
   migration baseline.
5. **Modernise the GOTO/toggle-key structure** into a parameterised lookup service with
   a key list, preserving the four search keys as documented in BR-004.

---

*End of SGM551 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM551CL.clp, SGM551.rpg, SGM551FM.dspf (01_SOURCE_FILE\SGM551_Course_Unit_Search\).*
*Document standard: Business View v2 | December 2026*
