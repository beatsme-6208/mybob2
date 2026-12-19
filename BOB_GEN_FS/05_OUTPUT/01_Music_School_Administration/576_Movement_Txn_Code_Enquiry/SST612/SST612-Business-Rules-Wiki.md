# Movement Txn Code Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Movement
Txn Code Enquiry module (SST612) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (control screen with subfile), SCRN2 (subfile of movement
txn codes), SCRN3 (footer strip) -- confirmed from local read of BIBASSRC/SCSRC/SST612FM.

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

The Movement Txn Code Enquiry module lets authorised users search and browse the library of
Movement Transaction Codes used by the student movement (withdrawal/change) business. Each
movement transaction code describes a kind of student movement and carries the movement
rules that apply to it: how many months backward and forward movement is allowed, the
maximum gap between movements, whether the movement can go to another school, and whether a
class exit reason is required.

The module is a read-only search screen. It shows a paged list of up to 14 codes at a time.
The user can start the list at a chosen code, page forward, and mark a code with an "X".
The screen title is "Search For Movement Txn Code".

The underlying program (SST612) is a shared search utility. It is called in two modes:

| Mode code | Meaning | Effect |
|---|---|---|
| I (Enquiry) | Called from this menu (SST612CL passes 'I') | Only codes flagged for display are listed |
| M (Maintenance) | Called from a movement maintenance program | All codes are listed (display flag ignored) |

In both modes, pressing Enter on a code marked "X" returns that code to the calling
program and ends the search. When called standalone from this menu, the returned code is
not displayed anywhere further -- the enquiry value is simply held in the controller
variable and the job returns to the menu.

| Property | Value |
|---|---|
| Module Name | Movement Txn Code Enquiry |
| Primary Program | SST612 |
| Controller | SST612CL |
| Screen File | SST612FM |
| DDS Record Formats | SCRN1 (control + subfile control), SCRN2 (subfile), SCRN3 (footer) |
| Primary Database File | SSTMOV -- Student Movement Txn Table (read-only) |
| Related Files | MENUCTL (screen header) |
| Business Area | Music School Administration -- Student Movement |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu under the menu name
"Movement Txn Code Enquiry". The exact menu option number is not confirmed from source
code. The staged controller (SST612CL) performs no programmatic authentication check.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Movement Txn Code Enquiry option |
| 4 | The system calls SST612 with enquiry mode ('I') and a zero start code |
| 5 | The Search For Movement Txn Code screen opens showing the first page of codes |

---

## 3. User Stories

### US-001: Browse the Movement Txn Code Library

**As a** school administration user,
**I want to** see a paged list of the movement transaction codes and their descriptions,
**so that** I can find out which movement types the system supports and the movement rules
that apply to each.

---

### US-002: Start the List at a Specific Code

**As a** school administration user,
**I want to** enter a start movement transaction code,
**so that** the list begins at (or just after) the code I am interested in instead of
paging from the beginning of the library.

---

### US-003: Select a Movement Txn Code

**As a** school administration user,
**I want to** mark a movement transaction code with an "X" and press Enter,
**so that** that code is returned to the calling function and the search ends.

---

### US-004: Secure Access

**As a** system owner,
**I want to** be sure that only users who can reach the menu option and have object
authority for the program can run this module,
**so that** the movement transaction reference data is protected from unauthorised
insight or use.

---

Full acceptance criteria for each story are in the User Stories document
(SST612-User-Stories.md).

---

## 4. Business Rules

### BR-001: No Programmatic Authentication in the Staged Entry Point

**Rule:** The staged controller SST612CL does not call any authentication program (no
SGM580, no GETUSR). It only declares its parameters and calls SST612 with enquiry mode 'I'
and a zero counter.

**Business Impact:**
- Access to this module is enforced by the calling menu and by IBM i object authority, not by an in-program user check.
- There is no access-level gate specific to this module.

Source: SST612CL lines 2-10 (DCL &INCDE, &ENQMTD='I'; CALL PGM(SST612) PARM(&INCDE &ENQMTD); no auth call).

### BR-002: Enquiry Mode Lists Only Display-Flagged Codes

**Rule:** When SST612 is called in enquiry mode ('I'), only movement transaction codes
whose display flag (SMVDSP) is 'Y' are shown in the list.

**Business Impact:**
- Codes that are flagged off are hidden from standalone enquiry users even though they exist in the movement transaction table.
- Flagged-off codes still exist and can be used by other functions; they are simply not listed here.

Source: SST612 LDSFLE subroutine -- line 141 `SMVDSP IFEQ 'Y'` gates the row write.

### BR-003: Maintenance Mode Lists All Codes

**Rule:** When SST612 is called in maintenance mode ('M') by another program, the display
flag is ignored and every movement transaction code in the table is listed.

**Business Impact:**
- A movement maintenance program can offer the full code library for selection, including codes hidden from standalone enquiry.
- This module (S576) itself always runs in enquiry mode, so it never lists flagged-off codes.

Source: SST612 mainline -- lines 47-51 (OUTCD3 IFEQ 'M': SETON 60); LDSFLE line 142 `*IN60 OREQ '1'` bypasses the display flag.

### BR-004: Selecting a Code with "X" Returns It and Ends the Search

**Rule:** On the subfile, the user marks one code with "X". When Enter is pressed, the
system scans the subfile; if a code is marked "X", that code is returned to the calling
program and the program ends. Any "X" marks on rows that are not the selected row are
cleared.

**Business Impact:**
- The selection is effective in both enquiry and maintenance mode under the current source (see BR-006 for the earlier restriction).
- There is no confirmation step; the search ends as soon as Enter is pressed on a marked row.

Source: SST612 SCR1 key processing -- lines 86-100 (READCSCRN2 loop: SEL IFEQ 'X' -> Z-ADD SMVTXN OUTNM1; GOTO END; else clear SEL and UPDAT).

### BR-005: The Search Is Read-Only

**Rule:** The movement transaction table (SSTMOV) is opened for keyed reading only. This
module never creates, changes, or deletes movement transaction codes.

**Business Impact:**
- Movement transaction codes and their movement rules are maintained elsewhere in the system (Unable to determine from source code which module).
- This module cannot corrupt or modify movement rule data.

Source: SST612 F-spec `FSSTMOV IF E K DISK` (keyed, no update/write flags); only CHAIN, SETLL, READ operations in the code.

### BR-006: Selection Restriction Was Removed in a June 2012 Modification

**Rule:** Commented-out code in the source shows that before the June 2012 modification
(stamps 01082 / 12062), the "X" selection returned a code only in maintenance mode ('M').
In enquiry mode the "X" marks were cleared on Enter without returning a code. The current
source returns the selected code in both modes.

**Business Impact:**
- Standalone enquiry users can now also select a code; however the standalone controller does not display the result, so the visible effect of selecting in enquiry mode is only that the search ends.

Source: SST612 -- commented-out lines: `01082C** 12/6/12 *IN60 ANDEQ'1'` (the AND condition) and `12062C** SEL IFNE 'X'`; active code lines 89-98.

### BR-007: Start Code Positions the List at the First Code At or Above It

**Rule:** The "Start at Movement txn code" field (a 2-digit numeric code) positions the
list at the first movement transaction code that is greater than or equal to the entered
value. If the entered value does not match an existing code, the list still opens at the
next higher code. The description header line above the list shows the description only
when the entered code exactly matches an existing code.

**Business Impact:**
- Users do not need to know the exact code to find a neighbourhood of codes, but an unrecognised start code gives no description header and no error.
- The start code is also the initial value of the selection result, so pressing Enter without marking any "X" returns the start code (zero in standalone mode) to the caller.

Source: SST612 NEWOPT subroutine -- CHAIN SSTMOV (line 118, N91 loads description) followed by SETLL SSTMOV at WMVTXN (line 122); START tag line 55 `Z-ADD OUTNM1 WMVTXN`.

### BR-008: List Pages Are 14 Rows Long and Only Scroll Forward

**Rule:** Each subfile page holds up to 14 rows (screen size is initialised to 14). The
Roll-Up key loads the next page and is only enabled while more records remain to read.
There is no roll-down key and no wrap-around at the end of the file.

**Business Impact:**
- Users can only move forward through the list. To restart at an earlier code they must type a new start code and press Change.
- At the end of the file the roll key is inoperative; the list stays on the last page.

Source: SST612 mainline line 26 `Z-ADD 14 SCRNSZ`; DSPF SCRN1 `ROLLUP(03)` with N55 (indicator 55 = end of data), no ROLLDOWN; LDSFLE line 160 `CABG SCRCTR GE SCRNSZ ENDDTL`.

### BR-009: Change Key Reloads the List From the Current Start Code

**Rule:** Pressing the Change key (Cmd02) reloads the subfile from scratch using the code
currently shown in the "Start at Movement txn code" field. The subfile is cleared before
the reload.

**Business Impact:**
- The Change key is the only way to move the list to a new position without typing; it re-runs the whole search at the current start code.

Source: SST612 -- DSPF SCRN1 `CHANGE(02)`; RPG lines 69-72 (indicator 02 DO: EXSR NEWOPT; GOTO SCR1).

### BR-010: Displayed List Columns Show the Movement Rule Attributes

**Rule:** Each row of the list displays: the selection "X" marker, the movement transaction
code, its 3-character short name, its description, the number of months allowed for
backward movement, the number of months allowed for forward movement, the allowed month
gap between movements, a "move to other school" flag, and an "exit reason required" flag.

**Business Impact:**
- A user reading the list can see the movement rules of each code at a glance without opening any other screen.
- All values are read-only on this screen.

Source: SST612FM SCRN2 subfile fields (SEL, SMVTXN, SMVSNM, XMVDSC, SMVBCK, SMVFWD, SMVGAP, SMVXSH, SMVRSF); SST612 INITDT/LDSFLE load them from SSTMOV.

### BR-011: The Screen Header Shows System Name, Date, and Time

**Rule:** At startup the program reads the system control record (MENUCTL) to display the
centred system name, obtains the current date, converts it to day-month-year display
format, and shows the current time in the screen header. The footer strip shows the menu
control screen title and the key hints ("Cmd 01 = End", "Select with an 'X'", "Roll Keys
to Page").

**Business Impact:**
- Consistent with all other modules in the system: header and footer text come from the shared menu control file.

Source: SST612 mainline lines 30-44 (OPEN/CHAIN/CLOSE MENUCTL, CALL DATE10, CALL DAT507 DMY->YMD); SST612FM SCRN1/SCRN3 literals.

### BR-012: The Screen Can Be Printed (SPOOL)

**Rule:** The display file is defined with the PRINT option, so the user can issue a
standard print (spool) of the current search screen.

**Business Impact:**
- A paper copy of the visible page of movement transaction codes can be produced without any separate report program.

Source: SST612FM file-level `PRINT` keyword (line 8).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Movement Txn Code Enquiry] --> B[SST612CL controller]
    B --> C[CALL SST612 with mode I and zero start code]
    C --> D[Read system control record for screen header]
    D --> E[Get current date and convert to display format]
    E --> F[Load first page of codes: SETLL at start code, up to 14 rows, display flag Y only in enquiry mode]
    F --> G[Show Search For Movement Txn Code screen]
    G --> H{Which key was pressed}
    H -->|Cmd01 End| I[Program ends and returns to menu]
    H -->|Change key| F
    H -->|Roll Up key, more data available| J[Load next page of 14 rows]
    J --> G
    H -->|Enter with no X marked| G
    H -->|Enter with X marked| K[Return selected code to caller and end program]
```

1. The user selects Movement Txn Code Enquiry from the menu. SST612CL calls SST612 with
   enquiry mode 'I' and a zero start code.
2. SST612 reads the system control record, obtains the current date and time, and loads the
   first page of movement transaction codes (up to 14, display-flagged only) starting at
   the start code.
3. The Search For Movement Txn Code screen is displayed with the subfile of codes.
4. The user can:
   - Cmd01 (End): exit the program and return to the menu.
   - Change key: reload the list from the current start code.
   - Roll-Up key (only while more records remain): load the next 14-row page.
   - Mark a row "X" and press Enter: the marked code is returned to the caller and the
     program ends.
   - Press Enter with no "X": the screen simply redisplay.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Start at Movement txn code | 2-digit numeric entry only (field type enforced by the display file) | Non-numeric input is rejected by the terminal input handling; no program error message |
| V-002 | SCRN1 | Start at Movement txn code | No existence check required | An unknown start code simply positions the list at the first higher code; the description header stays blank |

No other validation is performed in the staged source. There are no program-defined error
messages (no message array exists in SST612).

---

## 7. Data Entities

### Movement Transaction Code

**Purpose:** Reference table of movement transaction types and their movement rules.
Read-only in this module.

| Business Field Name | Description | Rule |
|---|---|---|
| Movement Txn Code | 2-digit numeric unique identifier for the movement type | Key of the table; start/selection field on the search screen |
| Txn Description | Full description of the movement type (up to 40 characters) | Shown in the description header and in each list row |
| Short Name | 3-character short label | Shown in each list row |
| Months Backward | Maximum months allowed for backward movement | Shown read-only (blue) in each list row |
| Months Forward | Maximum months allowed for forward movement | Shown read-only (pink) in each list row |
| Months Gap | Maximum month gap allowed between movements | Shown read-only (pink) in each list row |
| Move To Other Sch | Flag: movement may go to another school | Shown read-only in each list row |
| Exit Reason Required | Flag: a class exit reason code is required | Shown read-only in each list row |
| Display Record Flag | Flag: whether the code appears in enquiry mode listings | Controls row visibility in enquiry mode (BR-002) |

(Physical file: SSTMOV -- Student Movement Txn Table)

### System Control

**Purpose:** Shared control record providing the centred system name and the screen
footer title shown on all module screens. Read-only.

(Physical file: MENUCTL)

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST612 | Main search program, called by SST612CL | Available (staged) |
| DATE10 | Retrieve current date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (BIBASSRC/CTLSRC) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SSTMOV | SCSRC | Read (keyed) | Movement transaction codes; chained, positioned, and read sequentially |
| SST612FM | SCSRC | Workstation | Display file (SCRN1/SCRN2/SCRN3) |
| MENUCTL | CTLSRC | Read (chain once at start) | Screen header and footer text |

### Programs That Call This Module

| Caller | Mode | Purpose |
|---|---|---|
| SST612CL (this menu) | 'I' enquiry | Standalone movement txn code search; selection result held in controller variable only |
| Other movement maintenance programs (name not confirmed from staged source) | 'M' maintenance | Full code list with selection returned to the caller |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged entry point -- SST612CL contains no SGM580 or GETUSR call |
| Access enforcement | Calling menu option visibility and IBM i object authority (program and file access authorities) |
| Data sensitivity | Read-only reference data (movement transaction codes and rules); no personal data displayed |
| Record locking | None -- SSTMOV is opened for read only |
| Writes | None -- the module never updates, creates, or deletes any record |

---

## 10. Error Messages

No error messages are defined in the staged source. SST612 contains no message array and
the display file does not define an error field. The only user guidance is the footer text
"Select with an 'X'" and the key hints on row 24.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No in-program authentication | The staged controller performs no user check. Protection relies entirely on the calling menu and IBM i object authority. If object authority is loosely configured, any signed-on user with *USE access to the program can run the search. | BR-001 |
| Selection in enquiry mode has no visible effect | In standalone enquiry mode the selected code is returned to the controller but never displayed or used. Users may expect feedback that does not exist. | BR-004, BR-006 |
| No feedback for an unknown start code | Entering a start code that does not exist produces no error and no description header; the list simply starts at the next higher code. Users may not realise their code was invalid. | BR-007 |
| Forward-only paging | There is no roll-down key and no wrap. Returning to an earlier part of the list requires re-typing a start code. | BR-008 |
| Maintenance-mode callers not all confirmed | The 'M' mode implies that movement maintenance programs call SST612, but the staged source of this module does not name them. | BR-003 |
| Display flag hides data from enquiry users | Codes with display flag other than 'Y' are invisible in this module even though they are valid. A user who cannot see a code cannot confirm its existence here. | BR-002 |
| Date utilities are shared dependencies | DATE10 and DAT507 are CTLSRC utilities. If the target environment lacks them, the header date will not display correctly. | BR-011 |

---

## 12. Considerations for Modernisation

1. **Add an explicit access check or role.** Introduce a standard authentication call (as
   used by most other modules) or rely on documented menu-level role control, so that
   access to movement reference data is explicit and auditable.

2. **Provide feedback on selection in enquiry mode.** Either display the selected code and
   its rules in a confirmation panel, or remove the "X" selection affordance in standalone
   mode to avoid confusing users.

3. **Validate the start code.** Show a clear message when the entered start code does not
   exist, or auto-correct to the nearest code with a notice.

4. **Add backward paging or wrap-around.** Modern list UIs allow scrolling in both
   directions; a search box with free-text description search would replace code-based
   positioning entirely.

5. **Replace shared date utilities with built-in date handling.** Modern IBM i RPG handles
   date formatting natively, removing the DATE10/DAT507 dependency.

6. **Document and consolidate the dual-mode design.** The same program serves standalone
   enquiry and embedded selection. A modern implementation should expose two explicit
   entry points (or parameters) with documented contracts for each caller.

---

*End of SST612 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST612CL_Movement_Txn_Code_Enquiry\SST612FM.dspf*
*Business rules traced to local source: SST612.RPG, SST612CL.CLP, SSTMOV.pf (shared staging)*
*Document standard: Business View v2 | December 2026*
