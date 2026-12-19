# Subject Master Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Subject Master Enquiry module (S574, controller SGM593CL, program SGM593) in plain
business language. It is intended for business stakeholders, system analysts, testers,
and anyone planning migration or modernisation work.

All rules are traced directly to the staged source code
(`01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\`: SGM593CL.CLP, SGM593.RPG,
SGM593FM.DSPF). Statements marked "Unable to determine from source code" indicate
areas where the source does not provide sufficient evidence to make a definitive claim.

**Important behavioural note:** large parts of the interactive screen logic in SGM593
(search-field entry, paging, key switching, the key picker, and the entire X-select
processing) are present in the source but carry the disabled-code marker (a `-` or `|`
character in the sequence-number area of the line, the convention used in this source
family for commented-out code). The most significant disabled block is the loop inside
the TOGGLE subroutine that switches on the search-key indicators: with it disabled,
neither search-key indicator is ever switched on, so under a strict reading of the
staged source the list is never positioned and no lines are loaded. These disabled
features are documented below as known gaps (section 11) rather than as working rules;
where the live compiled behaviour cannot be confirmed, this is stated explicitly.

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

The Subject Master Enquiry module (menu name "Subject Master Enquiry", S No S574)
lists subject master records. Each subject carries a number, a short name, a
description, a total duration (hours) and a per-subject-session duration. The program
was designed with two search keys (subject short name, subject number), a key picker
screen, and a select-and-return contract for maintenance-program callers; a 2013
change (25/10/13, "to allow user do enquiry only") added a mode flag so that the menu
path runs as a plain enquiry.

| Property | Value |
|---|---|
| Module Name | Subject Master Enquiry (S574) |
| Controller | SGM593CL (CLP, no authorisation call) |
| Primary Program | SGM593 (OPM RPG, 273 lines) |
| Screen File | SGM593FM (4 record formats: list controller, subfile, command line, key picker) |
| Business Area | Music School Administration -- Subject Master Data |
| Program created | 15/12/2000 (Janice Tay); controller 25/10/2013 (Janice Tay) |
| Last documented change | 25/10/13 TAYLH -- allow user to do enquiry only |

The controller calls the program with subject number 0, a blank short name, and flag
'I' (enquiry). In enquiry mode the select column is protected and the "X = Select"
hint is hidden. In the staged source the interactive blocks (search, paging, key
switch, selection) are disabled; see section 11.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu
option number is not confirmed from the staged source.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Subject Master Enquiry |
| 3 | Select the option; SGM593CL calls SGM593 with subject number 0, blank short name, flag 'I' |
| 4 | The subject screen is displayed (header with menu title, date, "Now Searching on..", the two start-at fields, and the subfile area) |
| 5 | Pressing the Return command (Cmd 01) ends the module and returns to the menu |

Note: SGM593CL performs NO School User (SGM580) check and no other authorisation of
its own (see BR-001). The command line advertises Cmd 04 (Search Key Fields), Cmd 05
(Toggle Search) and "Roll Key To Page", but the corresponding processing is disabled
in the staged source (see section 11).

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SGM593-User-Stories.md.

- **US-001:** Launch the Subject Master Enquiry from the menu
- **US-002:** Browse subject master records
- **US-003:** Be launched by a maintenance program to select a subject (design contract)

---

## 4. Business Rules

### BR-001: No Controller-Level Authorisation Check

**Rule:** The controller SGM593CL declares a mode flag (value 'I'), an 8-character
short name (blank), and a 6-position subject number (zero), and calls SGM593 passing
all three. It contains no SGM580 School User check, no user-profile retrieval
(RTVUSRPRF), and no access-level logic. Access control therefore relies entirely on
the calling menu and on IBM i object authority.

Source: SGM593CL.CLP lines 9-17 (DCL &XFLAG 'I', &XGSSNM, &XGSNUM; CALL PGM(SGM593)
PARM(&XGSNUM &XGSSNM &XFLAG)).

---

### BR-002: Two Call Modes Selected By A One-Character Flag

**Rule:** The third parameter selects the mode. Flag 'I' (the menu path, per the 25/10/13
change "to allow user do enquiry only") puts the module in enquiry mode: the select
column on every list line is protected (not editable), the "X = Select" hint on the
command line is hidden, and -- with a loaded list -- pressing Enter ends the session
and returns to the caller. Any other flag value (the maintenance-program caller mode)
runs interactively: the select column is editable, the hint is shown, and the session
keeps redisplaying after each Enter so that selections are processed in a loop.

Source: SGM593.RPG lines 70-73 (indicator 81 off by default, set on when the flag is
'I'), line 139 (in maintenance mode the session loops back; in enquiry mode
processing falls through to the end); SGM593FM.DSPF lines 12-15 (select field
protected in enquiry mode) and line 100 (hint shown only when indicator 81 is off).

---

### BR-003: Two Search Keys Are Defined (Short Name, Number)

**Rule:** The design toggles between two search keys: (1) subject short name, which
positions the list on the short-name view of the subject file; (2) subject number,
which positions the list on the subject file itself. The active key drives the
"Start at" field that is editable (the other start-at field is protected and blanked),
and the "Now Searching on.." header shows the active key's description. The key
picker screen (two rows, one per key) is the documented alternative to toggling
repeatedly. The program header documents the mapping (the header text re-uses the
course-unit field names SGUSNM/SGUNUM from an earlier program; the actual subject
fields are SGSSNM and SGSNUM).

Source: SGM593.RPG header lines 10-14; TOGGLE subroutine lines 202-227; SETSRC
subroutine lines 233-242 (description copy and inactive-field blanking); NEWOPT lines
161-162 (SETLL per key); SGM593FM.DSPF lines 74-87 (the two start-at fields and their
protection colours) and SCRN4 (the key picker).

---

### BR-004: A Passed-In Subject Number Forces The Number Key

**Rule:** If the caller passes a non-zero subject number, the value is copied into
the "Subject Number" start-at field and the key counter is preset so that, after the
initial key switch at start-up, the subject number key is the active key. The menu
controller passes zero, so the short-name key remains the default.

Source: SGM593.RPG lines 65-68 (if the subject number parameter is not zero: copy it
into the start-at field and preset the key counter) and line 76 (the initial key
switch runs once at start-up).

---

### BR-005: The List Page Holds 10 Subject Lines

**Rule:** Each page load writes up to 10 subject records to the subfile; the display
subfile physically accommodates 11 lines with a page size of 10. Each line shows the
subject number (zero-filled), the short name, the description, the total duration
(hours, 2 decimal places) and the duration per subject session (2 decimal places).

Source: SGM593.RPG line 55 (page size = 10), LDSFLE subroutine lines 171-196 (loop
stops after the page size, copies the description, writes the line);
SGM593FM.DSPF lines 16-23 (the five line fields) and lines 27-28 (SFLSIZ 11,
SFLPAG 10).

---

### BR-006: The Interactive Blocks Are Disabled In The Staged Source

**Rule:** The following blocks carry the disabled-code marker in the staged source and
are therefore not part of the current staged behaviour: the Cmd 04 (key picker)
handler, the Cmd 05 (toggle key) handler, the 02 (Change / new search field) handler,
the 03 (Roll / next page) handler, the entire selection-scan block (the loop that
reads the subfile lines, the X test, the copy of the selected subject's number and
short name into the return parameters, the end-of-program branch, and the line
re-read), the range guard inside the key switch, and the loop inside the key switch
that turns the active key's indicator on. Because that last loop is the only place
that ever switches a search-key indicator on -- and both indicators are explicitly
initialised to off -- a strict reading of the staged source means the list is never
positioned, the page-load loop never runs, and the screen displays the header only
(the subfile area itself is suppressed when no page has been loaded); the session
then ends only via Cmd 01. Whether the live compiled program excludes the marked
lines (or executes them) is Unable to determine from source code.

Source: SGM593.RPG lines 94-117 (the four command handlers, each block marked),
lines 126-136 (the selection block, marked except one orphan line), lines 208-210
(range guard, marked), lines 213-220 (indicator loop, marked); line 75 and line 212
(initialise the key indicators to off -- active); SGM593FM.DSPF line 37 (the subfile
area is displayed only when a page has been loaded).

---

### BR-007: An Orphan Active Line Remains Inside The Disabled Selection Block

**Rule:** One line inside the otherwise disabled selection block is active in the
staged source: a test that combines the mode flag with the value 'M' (maintenance
mode), carrying the 25/10/13 change tag. It is the continuation condition of the
disabled X-selection test. With the surrounding logic disabled it has no observable
effect in the staged behaviour; it is flagged here so that migration does not lose it
when the block is restored or deleted.

Source: SGM593.RPG line 130 (active line with change tag, positioned between marked
lines of the selection block).

---

### BR-008: The Session Ends With Cmd 01; Return Parameters Are Not Set In The Staged Source

**Rule:** Cmd 01 (the Return command) ends the program at any time. The end sequence
conditionally closes the subject file and its short-name view (each close is guarded
by the corresponding search-key indicator -- which are off in the staged source, so
the explicit closes do not run under a strict reading; the files close at program
exit regardless), then returns. The two return parameters (subject number, subject
short name) are copied only by the disabled selection lines, so in the staged
behaviour they always hold their initial values (zero and blank).

Source: SGM593.RPG line 89 (Cmd 01 to end), lines 142-146 (end tag: guarded closes,
return); lines 131-132 (the parameter copies, marked/disabled).

---

### BR-009: Screen Date Comes From The Shared DATE10 Utility

**Rule:** The date shown in the screen header is the system date with century,
fetched from the shared utility program DATE10 at start-up.

Source: SGM593.RPG lines 52-53 (CALL DATE10, parameter SCDATE); SGM593FM.DSPF line
72 (SCDATE output field).

---

### BR-010: The Menu Title Is Read From The Menu Control File

**Rule:** At start-up the program opens, chains (error 99 not acted on), and closes
the shared menu control file MENUCTL; the stored menu title is displayed in the top
line of the screen, and the shared screen control line is shown at the bottom.

Source: SGM593.RPG lines 47-49; SGM593FM.DSPF lines 43 and 92 (CTLCTR / CTLSCR
REFFLD from MENUCTL).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Subject Master Enquiry] --> B[SGM593CL calls SGM593 with subject number 0, blank short name, flag I]
    B --> C[Enquiry mode - select column protected, X hint hidden]
    C --> D[Read menu control file, fetch screen date via DATE10]
    D --> E[Key switch runs once at start-up, sets the key description and blanks the inactive start-at field]
    E --> F[Position the subject file on the start-at value, load a page of 10 subject lines]
    F --> G[Display the subject screen]
    G --> H{User action}
    H -->|Cmd 01| I[End - return parameters not set]
    H -->|Enter, enquiry mode, list loaded| J[Session ends, return to the caller]
    H -->|Keys 02/03/04/05 and X marks| K[Handlers disabled in the staged source - no effect under a strict reading]
    K --> G
```

Note on the staged source: under a strict reading of the staged source, step E never
switches a key indicator on, so step F loads no lines and the subfile area is not
shown; the screen then cycles on every Enter and ends only via Cmd 01 (BR-006). The
diagram shows the designed flow; the live compiled behaviour is Unable to determine
from source code.

---

## 6. Validation Rules

No validation logic is active in the staged source. The design gives each start-at
field protection and field-error handling tied to the active key (only the active
key's field is editable; the other is protected and blanked), and the select column
accepts X only (any other mark raises a field error via the display file). Numeric
start-at and line fields carry zero-filled or 3-format editing in the display
definition.

---

## 7. Data Entities

Business names with the physical file name in parentheses.

### Subject Master (SGMSUB)

Subject records. Fields used: subject number, subject short name, description, total
duration, duration per subject session. Positioned on the subject number in the design
and listed sequentially. File definition not staged.

### Subject Short-Name View (SGMSUBL1)

Logical view of the subject file keyed by subject short name. The program declares a
renamed copy of the subject record over this view (KRENAME) so one record variable
serves both access paths. Positioned on the subject short name in the design.
Definition not staged; key composition inferred from the program usage.

### Menu Control (MENUCTL)

Shared menu/session control record; the menu title and the screen control line are
used. Definition not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM593 | The enquiry program itself (called by SGM593CL) | Available (staged, this module) |
| DATE10 | Screen date with century | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| SGMSUB | SETLL + READ (design; gated by disabled key indicators) | Subject master |
| SGMSUBL1 | SETLL + READ (design; gated by disabled key indicators) | Short-name view |
| MENUCTL | Open / Chain / Close | Menu title and control line |
| SGM593FM | Workstation display file | The screens |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | NONE. No SGM580 call, no RTVUSRPRF in SGM593CL; SGM593 performs no user check either |
| Access level | Not applicable -- no check is made |
| Residual control | The calling menu and IBM i object authority only |
| Write authority | None -- the module is read-only (no file updates anywhere in the staged source) |

---

## 10. Error Messages

No user-defined messages exist in the staged source. The MENUCTL chain error 99 is
not acted on (the title may be blank). SETLL misses reposition to the end of the file
(silent; no error indicator is specified). IBM i system messages surface directly to
the user.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Interactive logic disabled in source | The change (02), roll (03), key-picker (Cmd 04), toggle (Cmd 05), and the whole X-select processing are marked disabled, and the key-indicator loop inside the key switch is marked disabled. Under a strict reading the screen shows the header only, with no subject lines, and can only be left via Cmd 01. The command line still advertises the disabled commands, so the screen text and the actual behaviour do not match. Whether the live compiled program includes or excludes the marked lines is Unable to determine from source code. | BR-003, BR-006 |
| Selection contract unusable in staged source | A maintenance-program caller that expects to receive a selected subject number and short name back cannot do so under a strict reading of the staged source (the copies into the return parameters are in the disabled block). | BR-006, BR-008 |
| Orphan active line | One active line (the 'M' flag test) floats inside the disabled selection block; harmless today, but it must be preserved or deliberately deleted at migration. | BR-007 |
| Search-key descriptions never loaded | The 30-character key description fields (used for "Now Searching on.." and for the key picker rows) are never assigned values anywhere in the staged source, so those screen areas display blank even where they are reachable. | BR-003 |
| No authorisation gate | Neither the controller nor the program checks the user. | BR-001 |
| File definitions not staged | SGMSUB, SGMSUBL1, MENUCTL DDS are not in staging; field meanings beyond program usage are Unable to determine from source code. | All file-dependent rules |
| Header field-name mismatch | The program header documents the keys with the course-unit field names (SGUSNM/SGUNUM) rather than the subject fields actually used (SGSSNM/SGSNUM) -- a copy from an earlier program. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Decide the module's target behaviour.** Either restore the disabled blocks
   (the logic is present in the staged source, including the key-indicator loop) or
   simplify the screen and its help text to match a documented behaviour. Verify the
   live compiled behaviour before migration, since the staged source alone does not
   settle it.
2. **Load the key descriptions** (the two 30-character key texts) so "Now Searching
   on.." and the key picker show real text.
3. **Add a standard authorisation gate** (SGM580-style) in the controller if the
   subject master is to remain user-accessible.
4. **Recover the file definitions** (SGMSUB, SGMSUBL1, MENUCTL) into the migration
   baseline.
5. **Remove or restore the orphan 'M' flag line** together with the selection block
   so the restored/deleted region is internally consistent.
6. **Fix the header documentation** to reference the actual subject field names.

---

*End of SGM593 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF (01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\).*
*Document standard: Business View v2 | December 2026*
