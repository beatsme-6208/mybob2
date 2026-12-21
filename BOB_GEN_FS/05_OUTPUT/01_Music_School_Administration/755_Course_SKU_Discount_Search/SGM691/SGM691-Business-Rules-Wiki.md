# Course SKU Discount Search
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Course SKU Discount Search** module
(module S755, primary program SGM691). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source file listed in Appendix B of
the Functional Specification.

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

The Course SKU Discount Search module is an interactive, read-only search of the
course-SKU discount table. The menu (S755) calls the RPG program SGM691 directly:
no CL controller is staged for this module, and the staged source contains no
authorisation call (see sections 2 and 9). On entry the program starts with zeroed
course and SKU search keys, fixes the screen page size at 12 rows, reads the shared
system control record (not visibly used), and fetches the system date twice through
shared date utilities (also not visibly used). It then positions the course-SKU
discount table on the (course number, SKU number) pair and loads up to 12 discount
records per screenful into an on-screen list. For each record the program resolves
the SKU description from the item master and the course description from the course
master (blank when a lookup fails), converts the record's two dates from
year-month-day numeric form to day-month-year-with-century display form, and carries
the discount percentage. The user can page through the results, start a new search
with a different course or SKU, and exit. No database file is updated, there is no
printed output, and no batch job is submitted -- the search runs synchronously
inside the job the menu starts.

## 2. How to Access This Module

- Menu name: **Course SKU Discount Search** (module S755).
- The menu calls the RPG program SGM691 directly. No CL controller is staged for
  this module; the RPG program itself is the entry point. The calling menu
  definition is not staged: Unable to determine from source code.
- The staged source contains no authorisation check: no call to the school user
  authority program (SGM580), the user/group check (GETUSR), or any other
  authorisation utility exists anywhere in SGM691. Access is enforced by the
  calling menu and IBM i object authority (no-CLP module, build rule 10.4 analog).
- The module runs interactively and synchronously in the calling job; there is no
  batch submission.
- The display file SGM691FM is not staged: the screen layout (field positions,
  column headings, command key list): Unable to determine from source code.

## 3. User Stories

Short list (full text in `SGM691-User-Stories.md`):

1. US-001 -- Search discount records by course number and SKU number
2. US-002 -- See each discount's percent, descriptions, and date range on one row
3. US-003 -- Page through the search results, 12 records per screen
4. US-004 -- Start a new search without leaving the module
5. US-005 -- Rely on menu and object authority for access control

## 4. Business Rules

### BR-001: The search is strictly read-only

SGM691 never writes a database record. Its only file operations are a set-position
on the course-SKU discount table, sequential reads of that table, keyed lookups in
the item master and the course master, a keyed lookup in the system control file,
and writes of screen records to the work-station display file.
Source: SGM691.rpg (entire program, 116 lines -- no database update, insert, or
delete operation exists anywhere in the source).

### BR-002: The search key is a pair of numeric values: course number plus SKU number, both defaulting to zero

At start-up the program zeroes both search keys (course number and SKU number); the
two fields are numeric (zeroed with a numeric add). The discount table is then
positioned on the two-field key composed of these values, with the course number as
the first key element and the SKU number as the second. With the default zero
values the position starts at the head of the table -- inference from set-position
semantics; the table's key definition is not staged.
Source: SGM691.rpg initialisation (numeric zero added to both search keys) and
subroutine NOP01 (two-field key list, set-position on the discount table).

### BR-003: The screen list holds at most 12 records per page

The program fixes the page size at 12 records at start-up and each load attempt
reads at most that many discount records into the on-screen list.
Source: SGM691.rpg initialisation (page-size field set to 12 in a 30-digit numeric
field) and subroutine LSF01 (load loop bounded by the page-size field).

### BR-004: Each listed row shows the discount percent, the resolved SKU description, the resolved course description, and the record's date range

For every discount record loaded, the program copies the record's discount
percentage to a display field, looks up the record's SKU in the item master and
carries the item description to the row, looks up the record's course number in the
course master and carries the course description to the row, and converts both of
the record's dates from year-month-day numeric form to day-month-year-with-century
form for display.
Source: SGM691.rpg subroutine LSF01 (discount percent move; item master chain with
description move on found; course master chain with description move on found; two
date conversions built from a YMD-to-DMY conversion with century followed by a
century-append conversion into 8-digit display dates).

### BR-005: A description that cannot be resolved is displayed blank

Each description display field is pre-blanked before its lookup. The description is
carried to the display field only when the corresponding lookup succeeds; when the
item master or the course master does not contain a matching record, the row's
description stays blank and the row is still displayed.
Source: SGM691.rpg subroutine LSF01 (blank moves before the two chains; description
moves conditioned on the not-found indicators of each chain being off).

### BR-006: Paging continues from the saved position

After each load the program saves the file position reached. When the user requests
the next page (source comment: "Rollup Key Pressed?"), the load subroutine resumes
from the saved position and loads the next batch of up to 12 records. After every
screen display the list start position is re-synced from the display-file
information area.
Source: SGM691.rpg subroutine LSF01 (position restore at start, position save at
end), main display loop (roll branch calls the load subroutine; information-area
value moved to the list start field after each display).

### BR-007: A new search repositions on the current course and SKU values and clears the list

When the user submits a new search (source comment: "New search option?"), the
program re-runs the new-search routine: it resets the list position state to zero,
clears the on-screen list, repositions the discount table on the current course
number and SKU number values, and reloads up to 12 records. The screen-level field
mapping that supplies the new values is not staged: Unable to determine from source
code (the display file is absent).
Source: SGM691.rpg main display loop (new-search branch calls subroutine NOP01,
which zeroes the position state, issues the list-clearing control-record write,
repositions on the two-field key, and calls the load subroutine).

### BR-008: The exit command ends the module

The main display loop contains an exit branch guarded by the command-key field KA,
annotated in the source "Cmd 01= Return". When it is set, the program sets the
last-record indicator and returns to the menu. The screen-level key mapping is
defined by the unstaged display file: Unable to determine from source code.
Source: SGM691.rpg main display loop (exit branch on KA, comment line "* Cmd 01=
Return", last-record indicator set, return).

### BR-009: The system control record is read at start-up but not visibly used

Initialisation opens the shared system control file, chains it on key value 1
(not-found indicator never tested), and closes it. No visible operation moves any
field of the chained record. This mirrors the initialisation pattern of sibling
enquiry programs; intent: Unable to determine from source code (probable template
residue).
Source: SGM691.rpg initialisation (open, chain on key 1, close of the control
file).

### BR-010: System dates are fetched at start-up but not visibly used, and the job name and user ID are captured but not visibly used

At start-up the program calls the shared date utility DATE10 to obtain the current
system date with century, and separately calls the shared date-retrieval utility
DATGET to obtain the 6-digit system date. No visible operation references either
value afterwards. The program also captures the calling job name (character
positions 244-253 of the system information area) and the user ID (positions
254-263) into named fields; neither is referenced by any visible operation.
Source: SGM691.rpg initialisation (two date utility calls; input specification of
the system information data structure mapping job name and user ID).

### BR-011: No authorisation check exists in the module

The staged source (the single RPG program; no CL controller is staged) contains no
call to any authorisation utility -- no SGM580, no GETUSR, no other auth program.
Access is enforced solely by the calling menu (S755) and IBM i object authority on
the program and the files it reads.
Source: SGM691.rpg (entire program -- no authorisation call present; verified by
full-text scan of the staged source).

### BR-012: No batch submission; the search runs synchronously

The staged source contains no batch submission, no job queue reference, and no
print-form control. The search runs inside the job the menu starts, until the user
exits.
Source: SGM691.rpg (no SBMJOB, no MENUPRF, no GETQJ, no MSGJOBQ, no batch engine
call present in the file).

### BR-013: The per-row selection flag is always cleared -- there is no row-action path

For every row loaded, the program blanks the row's selection field before writing
the row to the on-screen list. No branch anywhere in the program reacts to a
selected row, so the list is purely for viewing: consistent with the read-only
behaviour of BR-001.
Source: SGM691.rpg subroutine LSF01 (selection field set to blank inside the
found-record branch, before the row write; no selection test anywhere in the file).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: menu S755 calls SGM691 directly, no CLP] --> B[Initialise: zero course and SKU keys, page size 12, chain system control record, fetch system dates]
    B --> C[NOP01: position discount table on course plus SKU, clear list]
    C --> D[LSF01: load up to 12 discount records from the position]
    D --> E[Per record: resolve SKU description and course description, convert both dates to DDMMYYYY, carry discount percent]
    E --> F[START: write footer record, display control record and list]
    F --> G{User command}
    G -->|KA exit, Cmd 01 Return| H[END: set last-record, return to menu]
    G -->|02 new search| C
    G -->|03 roll to next page| I[LSF01: load next 12 from saved position]
    I --> F
    G -->|no command| F
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| -- | -- | None | The program defines no validations and sends no messages: there is no format check on the course or SKU key, no "not found" message when the position matches nothing, and no empty-list notice anywhere in the staged source. A search that matches no record simply shows an empty list; end of file ends the load silently. |

Notes: the only runtime conditions handled are the not-found indicator of the
sequential read of the discount table (row skipped), the not-found indicators of
the two description lookups (row shows a blank description), and the command-key
branches. The not-found indicator of the start-up chain of the system control file
is never tested.

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Course-SKU Discount Table | TBLCSD | Read (set-position on course number plus SKU number, then sequential reads) -- source of every listed row; file definition not staged |
| Item Master | INVMST | Read (keyed lookup per row on the record's SKU, for the item description); file definition not staged |
| Course Master | SGMCCT | Read (keyed lookup per row on the record's course number, for the course description); definition staged (unique on course number) |
| System Control | MENUCTL | Read (chain key 1 at start-up) -- record not visibly used; definition staged |
| Course SKU Discount Search Screen | SGM691FM (work-station display file; record formats SCRN1 control, SCRN2 list row, SCRN3 footer/labels) | Written (screen records) -- display file definition not staged |

Field-level layouts for the discount table, the item master, and the display file
are not staged; see Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| (menu S755) | SGM691 | Direct call of the search program -- no CL controller on the entry path | Available (staged) |
| SGM691 | DATE10 | Obtain the system date with century at initialisation (not visibly used afterwards) | Available (CTLSRC) |
| SGM691 | DATGET | Obtain the 6-digit system date at initialisation (not visibly used afterwards) | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| SGM691 | DATCHG | Convert each record's dates from year-month-day to day-month-year form with century (called twice per row) | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| SGM691 | DAT505 | Append the century to the converted 6-digit date to form the 8-digit display date (called twice per row) | Available (CTLSRC) |

No other program is called. In particular, no authorisation program (SGM580 or any
other) is called, and no batch submission occurs.

### Database Files Used

Read-only access to TBLCSD (set-position plus sequential reads), INVMST (keyed
lookup per row), SGMCCT (keyed lookup per row), and MENUCTL (chain key 1 at
start-up). The only output is to the work-station display file SGM691FM (not
staged). No database file is written.

## 9. Security and Authorization

The menu (S755) calls the RPG program SGM691 directly; no CL controller is staged
for this module. No SGM580, GETUSR, or any other authorisation call exists anywhere
in the staged source (verified by full-text scan). Access is enforced solely by the
calling menu and IBM i object authority on SGM691 and the files it reads (TBLCSD,
INVMST, SGMCCT, MENUCTL, SGM691FM). Risk note: because the module performs no
authority check of its own, any user profile that can invoke the program and holds
object authority can run the full course-SKU discount search, including paging
through every discount record.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| -- | None | The module contains no message identifiers, no error table, and no operator messages. End of file, unmatched positions, and failed description lookups are handled silently. |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Display file not staged | SGM691FM is not in staging at all. Screen layout, field positions, column headings, and the command key list: Unable to determine from source code. The screen records referenced by the program are known only by the record format names used in the source (SCRN1 control, SCRN2 list row, SCRN3 footer/labels). |
| No CL controller staged | The menu entry path is the RPG program itself; whether a wrapper exists on the live system: Unable to determine from source code. |
| Discount table definition not staged | TBLCSD is declared as a keyed, externally described disk file. Its key structure and full record layout are not staged; the two-element key order (course number first, SKU number second) is provable from the staged set-position key list, and the fields in use (course number, SKU number, discount percent, and two dates) from the row-build logic. |
| Item master definition not staged | INVMST is declared as a keyed, externally described disk file. Its key structure is not staged: which key element the record's SKU number matches: Unable to determine from source code. |
| Command-key mapping not verifiable | The exit (KA), new-search (02), and roll (03) branches are guarded by indicators and a command-key field whose screen-level meaning is defined by the unstaged display file. The source annotations ("Cmd 01= Return", "New search option?", "Rollup Key Pressed?") are the only evidence of their business meaning. |
| Unused start-up reads | The system control record, both system date fetches, and the captured job name and user ID have no visible effect on output. They may feed the screen through mechanisms not provable from the staged source, or they may be dead code. |
| No authority check | Security rests entirely on menu entry and object authority; see section 9. |
| Date utility placeholders | The staged copies of DATGET and DATCHG in the sub-program inventory are 3-line placeholders; their interfaces are documented from the call sites in this program and in DATE10's staged source, not from their own staged text. |
| Commented-out code | SGM691.rpg contains no column-7 dashed commented-out code (0 lines, verified). The 19 column-7 star lines are banner, separator, and annotation comment lines only; no removed logic is preserved in the source. One annotation line (line 28) is indented one column left of the rest of the file, placing its star in column 6 rather than column 7 -- a staging/source artefact noted in the Functional Specification, Technical Observations. |

## 12. Considerations for Modernisation

- The module is a classic position-and-scroll enquiry over a keyed table; a modern
  replacement should offer search by course and by SKU with wildcard support,
  filterable paging, and an explicit "no records match" message.
- If retained, restore or wire the start-up reads (control record, both date
  fetches, job name, user ID) to the intended screen header fields, or remove them.
- Add an explicit end-of-data notice; today an empty result set looks identical to
  a still-loading list.
- Add an in-program authority check if the module is ever exposed beyond the
  controlled menu.
- Recover the unstaged definitions (SGM691FM, TBLCSD, INVMST) from the live system
  before migration; the screen layout and the two lookups' key structures cannot be
  verified from the staged source.

---

*End of SGM691 Business Rules Wiki -- Business View v2.0, module S755.*
*Sources: 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\ (SGM691.rpg, 116 lines; only staged file -- no CLP, no DSPF).*
