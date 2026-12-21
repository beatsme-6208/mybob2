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

**Important behavioural note:** the interactive screen logic in SGM593 (search-field
entry, paging, key switching, the key picker, and the entire X-select processing) is
PRESENT AND ACTIVE in the staged source. A column-7 audit of the calculation
specification confirms it: in this OPM fixed-format source a line is commented or
disabled only when column 7 holds `*` (comment) or `-` (disabled); the sequence-number
area (columns 1-5) is ignored by the compiler for activity. The `-` and `|` characters
that appear in columns 1-5 on many of these lines are decorative nesting marks (the
developer used them to indent the DO/ENDDO and IF/ENDIF blocks in the sequence area)
-- they do NOT disable the code. Column 7 is blank on every one of these interactive
lines, so they all execute. SGM593 is therefore a fully functional subject enquiry
screen. The genuine remaining gaps (blank search-key descriptions, no controller
authorisation, un-staged file definitions) are documented in section 11.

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
hint is hidden. All of the interactive blocks (search, paging, key switch, selection)
are active in the staged source; the module is a fully functional subject enquiry
screen. The genuine remaining gaps are listed in section 11.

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
(Toggle Search) and "Roll Key To Page", and the corresponding processing is active in
the staged source: Cmd 04 opens the key-picker screen, Cmd 05 toggles the active
search key, key 02 re-runs the search on the entered value, and the Roll key (03)
loads the next page (BR-006).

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
and the "Now Searching on.." header is intended to show the active key's description
(the description text is not loaded in the staged source, so the header displays the
label only -- see section 11). The key picker screen (two rows, one per key) is the
documented alternative to toggling repeatedly. The program header documents the
mapping (the header text re-uses the course-unit field names SGUSNM/SGUNUM from an
earlier program; the actual subject fields are SGSSNM and SGSNUM).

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

### BR-006: The Interactive Blocks Are Active In The Staged Source

**Rule:** A column-7 audit of the calculation specification confirms that the
interactive blocks are active (column 7 blank = active; the `-`/`|` characters in the
sequence-number area, columns 1-5, are decorative nesting marks and do not disable
the code). The following all execute in the staged source:
- Cmd 04 (Search Key Fields): opens the key-picker screen, where the user marks one
  of the two available searches with X and presses Enter to switch to it.
- Cmd 05 (Toggle Search): switches the active search key (short name / number),
  repositions the list, and re-displays.
- Key 02 (Change): re-runs the search on the value entered in the active start-at
  field.
- Key 03 (Roll / next page): loads the next page of the list.
- The selection-scan block: reads the subfile lines, and for a line marked X in
  maintenance mode copies the selected subject's number and short name into the
  return parameters and ends; in enquiry mode the selection is not acted on.
- The range guard and the indicator loop inside the key switch (TOGGLE): the loop is
  the place that switches the active search-key indicator on (indicator 41 for short
  name, indicator 42 for number), so the active file is positioned and the page is
  loaded correctly.

Because the indicator loop runs, at least one search-key indicator is on at all
times, so the list IS positioned and page-loaded and the screen displays the subject
lines. The only command that leaves the screen without acting is Cmd 01 (Return).

Source: SGM593.RPG lines 94-117 (the four command handlers, all active), lines
126-136 (the selection block, all active including the two-line selection test on
lines 129-130), lines 208-210 (range guard, active), lines 213-220 (indicator loop,
active); line 75 and line 212 (the key indicators are initialised to off, then
TOGGLE switches one on).

---

### BR-007: The Selection Test Is A Two-Line AND (X Mark AND Maintenance Mode)

**Rule:** The test that returns a selected subject is a single two-line condition:
the first line (line 129) tests that the line's select field is 'X', and the
continuation line (line 130, carrying the 25/10/13 change tag) ANDs in the mode flag
equals 'M' (maintenance mode). Both lines are active; together they form "IF the line
is marked X AND the mode is maintenance". Only then are the selected subject's number
and short name copied into the return parameters and the program ends. In enquiry
mode (flag 'I') the condition is false, so no line is returned and the session ends
via the enquiry path (BR-002). Line 130 is therefore not an orphan; it is the second
half of an active, complete selection test.

Source: SGM593.RPG lines 129-130 (line 129: SEL IFEQ 'X'; line 130: INFLAG ANDEQ 'M',
the AND continuation), lines 131-133 (the copies and the end), line 134 (ENDIF).

---

### BR-008: The Session Ends With Cmd 01 Or A Selection; Return Parameters Set In Maintenance Mode

**Rule:** Cmd 01 (the Return command) ends the program at any time. The end sequence
conditionally closes the subject file and its short-name view (each close is guarded
by the corresponding search-key indicator -- the one that is currently on, set by
TOGGLE -- so the explicit close of the active file runs; the other file closes at
program exit regardless), then returns. The two return parameters (subject number,
subject short name) are set by the active selection block (lines 131-132): in
maintenance mode, marking a line X copies that subject's number and short name into
the return parameters before the program ends, so a maintenance-program caller
receives the selected subject. In enquiry mode the selection test is false (BR-007),
so the return parameters hold their initial values (zero and blank) and the session
ends via the enquiry path.

Source: SGM593.RPG line 89 (Cmd 01 to end), lines 142-146 (end tag: guarded closes,
return); lines 131-132 (the parameter copies, active).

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
    D --> E[Key switch runs once at start-up, switches the active key indicator on, and blanks the inactive start-at field]
    E --> F[Position the subject file on the start-at value, load a page of 10 subject lines]
    F --> G[Display the subject screen with the loaded lines]
    G --> H{User action}
    H -->|Cmd 01| I[End - return to caller with the return parameters as set]
    H -->|Enter, enquiry mode, list loaded| J[Session ends, return to the caller]
    H -->|Cmd 04| K[Key-picker screen - choose the active search key]
    H -->|Cmd 05| L[Toggle the active search key, reposition and re-display]
    H -->|Key 02| M[Re-run the search on the entered value]
    H -->|Key 03| N[Load the next page of the list]
    H -->|X mark in maintenance mode| O[Copy the selected subject number and short name to the return parameters]
    K --> G
    L --> G
    M --> G
    N --> G
    O --> I
```

Note: step E (the key switch) switches the active search-key indicator on at
start-up, so step F positions the file and loads a page of lines and the subfile
area is shown. The diagram shows the behaviour of the staged source, which is fully
active (BR-006); there is no "designed but disabled" distinction to reconcile.

---

## 6. Validation Rules

The field-level validation in the display file is active: only the active search
key's start-at field is editable (the other is protected and blanked by SETSRC), and
the select column accepts X only (any other mark raises a field error via the display
file's CHECK(ER)). The two start-at fields and the subfile number/duration fields
carry zero-filled or 3-format editing in the display definition. There is no
additional program-side validation of the search value in the calculation
specification (the entered value is used directly to position the file).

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
| SGMSUB | SETLL + READ (active; gated by key indicator 42, set by TOGGLE) | Subject master |
| SGMSUBL1 | SETLL + READ (active; gated by key indicator 41, set by TOGGLE) | Short-name view |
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
| Search-key descriptions never loaded | The 30-character key description fields (used for "Now Searching on.." and for the key picker rows) are never assigned values anywhere in the staged source, so those screen areas display blank even where they are reachable. | BR-003 |
| No authorisation gate | Neither the controller nor the program checks the user. | BR-001 |
| File definitions not staged | SGMSUB, SGMSUBL1, MENUCTL DDS are not in staging; field meanings beyond program usage are Unable to determine from source code. | All file-dependent rules |
| Header field-name mismatch | The program header documents the keys with the course-unit field names (SGUSNM/SGUNUM) rather than the subject fields actually used (SGSSNM/SGSNUM) -- a copy from an earlier program. | BR-003 |

---

## 12. Considerations for Modernisation

1. **Load the key descriptions** (the two 30-character key texts) so "Now Searching
   on.." and the key picker show real text.
2. **Add a standard authorisation gate** (SGM580-style) in the controller if the
   subject master is to remain user-accessible.
3. **Recover the file definitions** (SGMSUB, SGMSUBL1, MENUCTL) into the migration
   baseline.
4. **Fix the header documentation** to reference the actual subject field names.

---

*End of SGM593 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local staged source: SGM593CL.CLP, SGM593.RPG, SGM593FM.DSPF (01_SOURCE_FILE\SGM593CL_Subject_Master_Enquiry\).*
*Document standard: Business View v2 | December 2026*
