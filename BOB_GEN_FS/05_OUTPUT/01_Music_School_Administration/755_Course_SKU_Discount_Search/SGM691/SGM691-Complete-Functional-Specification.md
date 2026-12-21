# SGM691 -- Course SKU Discount Search
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| fig1_process_flow.jpg | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 and embedded Business Rules Wiki section 5 |
| fig2_component_graph.jpg | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| fig4_erd.jpg | `diagrams/fig4_erd.jpg` | to be rendered separately | Sections 9A and 12.6, and standalone ERD doc |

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
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

Module S755 (menu "Course SKU Discount Search") is a single-module interactive
search of the course-SKU discount table. The menu calls the RPG program SGM691
directly: no CL controller is staged for this module, and the staged source
contains no authorisation call (build rule 10.4 analog -- access is enforced by
the calling menu and IBM i object authority). SGM691 (116 lines, the only staged
file) initialises with zeroed course and SKU search keys, fixes the page size at 12
rows, reads the shared system control record (MENUCTL, key 1, not visibly used),
fetches the system date twice through shared utilities (DATE10 with century, DATGET
6-digit -- both not visibly used), then positions the course-SKU discount table
(TBLCSD) on the (course number, SKU number) pair and loads up to 12 discount
records per screenful into an on-screen list. For each record it resolves the SKU
description from the item master (INVMST) and the course description from the
course master (SGMCCT) -- blank on a lookup miss -- converts both of the record's
6-digit year-month-day dates to 8-digit day-month-year-with-century display form via
two shared date utilities (DATCHG then DAT505, called twice per row), and carries
the discount percentage. The user can page through the results, start a new search
with a different course or SKU, and exit.

The program calls four shared utilities: DATE10 and DATGET (each once, at
initialisation) and DATCHG and DAT505 (twice per listed row). The module runs
synchronously in the calling job: no SBMJOB, no job queue, no batch engine, no
printed output.

Five source anomalies are documented in Technical Observations: (1) the exit branch
is guarded by the command-key field KA (source annotation "Cmd 01= Return"), whose
screen-level meaning is defined by the unstaged display file; (2) the start-up reads
(system control record with its not-found indicator never tested, both system date
fetches, and the captured job name and user ID) have no visible effect on output;
(3) the per-row new-entry flag (indicator 51) is set on every loaded row but never
tested anywhere in the program; (4) the page-load loop runs its full 12 iterations
even after end of file (remaining iterations are no-ops); (5) line 28 of the staged
source is indented one column left of the rest of the file, placing its comment
star in column 6 rather than column 7 (the column-7 ground truth therefore counts
19 comment lines, not 20).

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SGM691.rpg | 116 | 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\SGM691.rpg |

No CL controller is staged for this module (the menu entry path is the RPG program
itself), and no DSPF member is staged (SGM691FM is declared but not staged) -- see
Appendix A.

### 1.2 Scope

In scope: the behaviour of SGM691 as provable from its staged source; the interface
to the four shared utilities called; the database files read and the display file
written. Out of scope (not staged, behaviour not guessable): the screen layout
(display file SGM691FM not staged); the TBLCSD and INVMST key structures and record
layouts; the calling menu definition and any wrapper that may exist on the live
system; any authorisation wrapper that may exist on the live system but is not in
the staged entry point.

## 2. Program Overview

### 2.1 SGM691.rpg (RPG, OPM -- the only staged file)

- Header banners (lines 1-2, 17-18, 116) are separator lines only; the staged
  source carries no program note, author, or date-modified header line.
- F-specs (five): SGM691FM declared as an externally described work-station file
  (F-spec tokens: WORKSTN, KINFDS INFDS on the first line, RRN, KSFILE SCRN2 on the
  second -- record-number addressing for the SCRN2 list record format); MENUCTL (IF,
  E, DISK, UC -- family-standard control file declaration); TBLCSD, INVMST, SGMCCT
  (each IF, E, K, DISK -- keyed, externally described disk files). The token KSFILE
  in the SGM691FM F-spec line has no resolvable standard meaning from the staged
  source: Unable to determine from source code.
- I-specs: one information data structure (INFDS) mapping positions 378-379 to work
  field SFLLOC (subfile-location field), and one system data structure mapping
  *PROGRAM (QPROG), *PARMS (QPARMS), character positions 244-253 (QJOBN, job name)
  and 254-263 (QUSER, user ID). The job name and user ID fields are never
  referenced by any visible operation.
- C-specs: mainline with START/END tags and two subroutines -- NOP01 (new search:
  position + clear + first load) and LSF01 (page load). No D-specifications: work
  fields (S1CCRS, S2SKU, SCRNSZ, RRN, SAVRRN, SFSTRT, SFLLOC, S1SEL, SCDATE,
  QDATE, CSDKEY, OTDATE, OTCENT, INCSDT, INCEDT, DSPDES, DSPCRS, DSPPER, KA) have
  no declarations in the staged source; they must be supplied by the externally
  described files (most plausibly the record formats of the unstaged display file
  and the keyed disk files): exact field origins: Unable to determine from source
  code.

### 2.2 Members NOT staged

- CL controller -- none staged; the menu calls the RPG program directly. Whether a
  wrapper exists on the live system: Unable to determine from source code.
- Display file SGM691FM (DSPF) -- not staged at all. Screen layout, field
  positions, command key definitions, and record format layouts: Unable to
  determine from source code.
- File definitions TBLCSD and INVMST -- not staged (SGMCCT and MENUCTL definitions
  are staged in the sub-program inventory).
- No PRTF (the module has no printed output).
- Calling menu definition not staged.

## 3. Functional Specification

### 3.1 Entry and Initialisation

- Zeroes both search keys: course number (S1CCRS) and SKU number (S2SKU) -- both
  numeric fields, zeroed with a numeric add.
- Fixes the page size: SCRNSZ = 12 (a value of 12 added into a 30-digit numeric
  field).
- Opens MENUCTL, chains it on key value 1 (not-found indicator 99 never tested),
  closes it. The chained record is not visibly referenced.
- Calls DATE10 with the system date with century into SCDATE (source comment: "Get
  the screen system date with the century inclusive"); the field is not visibly
  referenced afterwards.
- Calls DATGET with the 6-digit system date into QDATE; the field is not visibly
  referenced afterwards.
- Calls subroutine NOP01 (first search and load).

### 3.2 New-search subroutine (NOP01)

- Resets the subfile position state: RRN = 0 (high-value indicator 50 off),
  SAVRRN = 0 (indicator 50 off).
- Sets indicator 50 on (subfile-clear trigger in the family template) and writes
  SCRN1 -- the control-record write with indicator 50 on clears the on-screen list.
- Clears indicators 50, 51, 55.
- Builds the two-field key list CSDKEY: element 1 = course number (S1CCRS),
  element 2 = SKU number (S2SKU).
- SETLL TBLCSD on CSDKEY (positions the keyed discount table on the pair; with the
  default zero values the position starts at the head of the table -- inference
  from set-position semantics; the table's key definition is not staged).
- Calls subroutine LSF01.

### 3.3 Page-load subroutine (LSF01)

- Restores the read position: RRN = SAVRRN.
- Loops up to SCRNSZ (12) times:
  - Clears indicator 55; reads the next TBLCSD record (indicator 55 =
    end-of-file/not-found).
  - On a successful read (55 off): sets indicator 51 on (new-row flag; never
    tested anywhere in this program); increments RRN; blanks the row's selection
    field S1SEL; converts the record's first date (CSDSDT, 6-digit YMD) to DMY form
    plus century via DATCHG, then to the 8-digit display date INCSDT via DAT505
    (century appended, third parameter 0); performs the same two-step conversion of
    the record's second date (CSDEDT) into INCEDT; pre-blanks the SKU description
    display field, chains INVMST on the record's SKU number (indicator 94 =
    not-found), and on a hit moves the item description (IDESCR) into the display
    field; pre-blanks the course description display field, chains SGMCCT on the
    record's course number (indicator 95 = not-found), and on a hit moves the
    course description (SGCSDC) into the display field; copies the record's
    discount percentage (CSDPER) unchanged to the display field DSPPER; writes
    SCRN2 (list row record).
  - On a failed read (55 on): nothing happens for that iteration -- the loop
    iteration is a no-op (the loop still runs its full 12 iterations; reads after
    end of file return not-found immediately).
- After the loop: RRN -> SFSTRT (list start position), RRN -> SAVRRN (saved read
  position for the roll branch).

### 3.4 Main display loop (START/END tags)

- START: writes SCRN3 (footer/labels record -- family template), then EXFMT SCRN1
  (displays the control record and the on-screen list).
- Exit branch: guarded by the command-key field KA, GOTO END. The source annotation
  reads "* Cmd 01= Return". KA is a command-key field of the unstaged display
  file; the screen-level key mapping cannot be verified from this module's source.
- After the display: moves SFLLOC (information-area positions 378-379) to SFSTRT
  (re-syncs the list start position from the display file).
- Control-level 02 DO group (source comment: "New search option?"): EXSR NOP01
  (reposition on the current course/SKU values, clear, reload), GOTO START.
- Control-level 03 test (source comment: "Rollup Key Pressed?"), indicator 03
  equal to 1: EXSR LSF01 (load the next page from the saved position), GOTO START.
- Unconditional GOTO START (no further branches).
- END: SETON LR; RETRN.

## 4. Logical Application Structure

| Unit | Type | Responsibility |
|---|---|---|
| SGM691 mainline | C-spec mainline | START/END tags: display cycle, command routing, exit |
| NOP01 | Subroutine | Zero position state, clear the list, reposition on the (course, SKU) key, first (re)load |
| LSF01 | Subroutine | Load up to 12 records per page with per-row description resolution and date conversion |

There is no CL controller: the menu (S755) invokes SGM691 directly.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu (S755) calls SGM691 directly (no CL controller on the entry path).
2. Initialisation zeroes the course and SKU search keys, fixes the page size at 12,
   reads (but does not visibly use) the system control record, fetches the system
   date with century via DATE10 and the 6-digit system date via DATGET (both also
   not visibly used), and captures the job name and user ID (also not visibly
   used).
3. NOP01 positions the course-SKU discount table on the (course, SKU) pair, clears
   the on-screen list, and LSF01 loads the first page of up to 12 records; each row
   carries the discount percent, the resolved SKU description (blank on miss), the
   resolved course description (blank on miss), and the record's two dates
   converted to day-month-year-with-century form.
4. The display loop shows the screen. Depending on the command: exit (KA, "Cmd 01=
   Return") ends the module; the new-search branch (02, "New search option?")
   repositions and reloads; the roll branch (03, "Rollup Key Pressed?") loads the
   next page from the saved position; otherwise the loop returns to the display
   head.
5. END sets the last-record indicator and returns to the menu.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: menu S755 calls SGM691 directly, no CLP] --> B[Initialise: zero course and SKU keys, page size 12, chain system control record, fetch system dates]
    B --> C[NOP01: position discount table on course plus SKU, clear list]
    C --> D[LSF01: load up to 12 discount records from the position]
    D --> E[Per record: resolve SKU description and course description, convert both dates to DDMMYYYY, carry discount percent]
    E --> F[START: write SCRN3, EXFMT SCRN1]
    F --> G{Command routing after display}
    G -->|KA exit, Cmd 01 Return| H[END: SETON LR, return to menu]
    G -->|02 new search| C
    G -->|03 roll next page| I[LSF01: load next 12 from saved position]
    I --> F
    G -->|no command| F
```

## 6. Decision Logic

| Decision | Test | True branch | False branch | Notes |
|---|---|---|---|---|
| Exit command | Command-key field KA after EXFMT SCRN1 | GOTO END (SETON LR, return) | Continue to command routing | Source annotation "Cmd 01= Return"; screen-level key defined by the unstaged DSPF |
| New search | Indicator 02 on | EXSR NOP01, GOTO START | Next branch | Source comment "New search option?" |
| Roll / next page | Indicator 03 equal to 1 | EXSR LSF01, GOTO START | Unconditional GOTO START | Source comment "Rollup Key Pressed?" |
| End of file during load | Indicator 55 after READ TBLCSD | Row not written, iteration is a no-op | Row written, position incremented | Loop still runs its full 12 iterations |
| SKU description lookup | Indicator 94 after CHAIN INVMST | Item description moved to the row | Row's SKU description stays blank | Description field pre-blanked |
| Course description lookup | Indicator 95 after CHAIN SGMCCT | Course description moved to the row | Row's course description stays blank | Description field pre-blanked |

The MENUCTL chain not-found indicator 99 is never tested. Indicator 51 (set on
every loaded row) is never tested anywhere in the program.

## 7. State Transitions

The module keeps subfile position state across screens:

- RRN -- current relative-record position for list writes (0 at new search; +1 per
  loaded row).
- SAVRRN -- saved read position after each load (resume point for the roll branch).
- SFSTRT -- list start position; re-synced from information-area SFLLOC after every
  display and rewritten at the end of each load.
- Indicators: 50 (subfile-clear trigger, set on then cleared in NOP01), 51 (new-row
  flag, set per loaded row, never tested), 55 (not-found on the discount-table
  read), 94 (not-found on the item-master chain), 95 (not-found on the course-master
  chain), 99 (control-file chain, untested), 02 (new search, set by the unstaged
  display file), 03 (roll, set by the unstaged display file), LR (set at end).
- Command-key field KA (set by the unstaged display file; exit branch).

No database state changes; no record states change.

## 8. Business Rules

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

## 9. User Stories

# Course SKU Discount Search
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Course SKU Discount Search**
module (module S755, primary program SGM691). Stories are written in plain business
language; each is traceable to the staged source file SGM691.rpg (116 lines -- the
only staged file for this module; no CL controller and no display file are staged).
Where the source cannot prove a behaviour, the story says so explicitly ("Unable to
determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S755 -- Course SKU Discount Search |
| Primary Program | SGM691 (RPG, OPM; 116 lines, 5,070 bytes; source header banners are separator lines only -- no program note or author line in the staged source) |
| Controller | None -- the menu calls the RPG program directly; no CLP staged (build rule 10.4 analog; access enforced by the calling menu and IBM i object authority) |
| Menu | Course SKU Discount Search (module S755) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\SGM691.rpg (116 lines); display file SGM691FM NOT staged; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Course SKU Discount Search | US-001, US-002, US-003, US-004 | Two-key search, row detail resolution, paging, new search |
| Epic 2: Access and Security | US-005 | Menu-level access control for a module with no built-in auth check |

## How to Access This Module

The module is reached from the menu option **Course SKU Discount Search** (module
S755). The menu calls the RPG program SGM691 directly -- no CL controller is
staged for this module. The module presents an interactive search screen listing
discount records -- up to 12 per screen -- with each row carrying the discount
percentage, the resolved SKU description, the resolved course description, and the
record's date range in day-month-year-with-century form. The menu definition itself
is not staged in the project sources, so the exact option number and call
parameters: Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Course SKU Discount Search (S755) | Unable to determine from source code (menu definition not staged) | SGM691 (direct RPG call, no CLP) |

## Epic 1: Course SKU Discount Search

### US-001 | Search discount records by course number and SKU number

**As a** school administration user
**I want** to enter a course number and a SKU number and see the matching discount
records on screen
**So that** I can check the discount terms for a course and product combination
without leaving the terminal session

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is opened with its default keys, when it initialises, then both
  search keys (course number and SKU number, both numeric) are zeroed and the
  discount table is positioned at the head of the file (inference from
  set-position semantics; the table's key definition is not staged).
- Given the user enters a course number and SKU number and submits the new-search
  option, when the search runs, then the discount table is positioned on the
  two-field key with the course number as the first element and the SKU number as
  the second, and up to 12 matching records are loaded into the on-screen list.
- Given a key pair that matches no record, then the list is simply empty -- the
  module defines no "not found" message (no messages exist anywhere in the staged
  source).
- Given the module runs, then no database file is updated -- the module is strictly
  read-only with screen output only.

Business Rules Covered: BR-001, BR-002, BR-003, BR-007

Notes for Business Owners: the screen layout itself cannot be documented from the
staged source because the display file (SGM691FM) is not staged: Unable to
determine from source code.

### US-002 | See each discount's percent, descriptions, and date range on one row

**As a** school administration user
**I want** each listed discount to show its percentage, the SKU's description, the
course's description, and the record's date range in day-month-year form
**So that** I can read the discount terms in one line without looking up the SKU or
course separately

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a loaded discount record, when the row is built, then the record's
  discount percentage is carried unchanged into the row.
- Given the record's SKU number, when the item master contains a matching record,
  then the item's description is shown on the row; when it does not, then the
  description field is blank and the row is still displayed.
- Given the record's course number, when the course master contains a matching
  record, then the course's description is shown on the row; when it does not,
  then the description field is blank and the row is still displayed.
- Given the record's two dates (stored as 6-digit year-month-day values), when the
  row is built, then each is converted to day-month-year form and extended to
  day-month-year-with-century (8 digits) for display.
- Given the display file is not staged, then the exact column presentation on
  screen: Unable to determine from source code.

Business Rules Covered: BR-004, BR-005

### US-003 | Page through the search results, 12 records per screen

**As a** school administration user
**I want** to page through the search results
**So that** I can review all matching discount records without overloading one
screen

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user requests the next page (source comment: "Rollup Key Pressed?"),
  when the roll branch runs, then the load routine resumes from the saved file
  position and loads the next batch of up to 12 records.
- Given end of file during a load, then the remaining load attempts are no-ops and
  the list simply stops growing; no message is issued.
- Given the screen key that triggers the roll branch is defined by the unstaged
  display file, then the exact key: Unable to determine from source code.
- Given any row is displayed, then its per-row selection flag is blank -- the
  module provides no row-action path (read-only list).

Business Rules Covered: BR-003, BR-006, BR-013

### US-004 | Start a new search without leaving the module

**As a** school administration user
**I want** to change the course or SKU and reload the list
**So that** I can move directly from one discount enquiry to another

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user changes the search keys on the screen and submits the new-search
  option (source comment: "New search option?"), when the reload branch runs, then
  the program resets the list position state, clears the on-screen list,
  repositions the discount table on the current key values, and reloads up to 12
  records.
- Given the screen field mapping that supplies the new key values is defined by the
  unstaged display file, then the exact mapping: Unable to determine from source
  code.
- Given the user presses the exit command (source annotation: "Cmd 01= Return"),
  when the exit branch runs, then the program ends and returns to the menu.

Business Rules Covered: BR-007, BR-008

## Epic 2: Access and Security

### US-005 | Menu-level access control for a module with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the course SKU discount search to be controlled at the menu
and object level
**So that** only authorised staff can read the discount table interactively

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S755 and holds IBM i object authority on
  SGM691 and files TBLCSD, INVMST, SGMCCT, MENUCTL, SGM691FM, when the option is
  selected, then the search screen is presented.
- Given the module source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across the entire RPG
  program (116 lines); no CL controller exists in the staged entry path.
- Given a user without object authority, then the call fails at the IBM i level and
  no screen is presented (behaviour of the platform, not of the program).
- Note: the module performs no user filtering -- every authorised caller sees the
  same search scope, and no batch job is ever submitted.

Business Rules Covered: BR-011, BR-012

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Screen layout unknown | The display file SGM691FM is not staged; field positions, headings, and the command key list are undocumented. | US-001, US-002, US-003, US-004 |
| No CL controller staged | The menu calls the RPG program directly; whether a wrapper exists on the live system: Unable to determine from source code. | US-001, US-005 |
| Discount table key structure | TBLCSD's definition is not staged; the key order (course first, SKU second) is provable from the set-position key list, but the key's full structure and the table's other fields are not. | US-001 |
| Item master key structure | INVMST's definition is not staged; which key element the SKU matches: Unable to determine from source code. | US-002 |
| Command keys not verifiable | Exit/new-search/roll branch keys are defined by the unstaged display file; the source annotations are the only evidence of their business meaning. | US-003, US-004 |
| No in-program security | No authorisation call exists; access rests on menu and object authority only. | US-005 |
| Unused start-up reads | The system control record, both system date fetches, and the captured job name and user ID have no visible effect on output. | US-001 |
| Date utility placeholders | DATGET and DATCHG staged copies are placeholders; their behaviour is documented from call sites, not their own staged text. | US-002 |

## Considerations for Modernisation

1. Replace the position-and-scroll enquiry with a query screen that supports search
   by course number, SKU number, or description, with wildcard support (today only
   the staged two-key numeric position is provable).
2. Add an explicit "no records match" message; an empty list today is
   indistinguishable from a list still loading.
3. Surface the start/end nature of the two discount dates with clear column labels
   (the staged source proves the values are converted and displayed, but not the
   on-screen labels -- display file not staged).
4. Remove or wire the dead start-up reads (system control record, both date
   fetches, job name and user ID capture).
5. Consider adding an in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SGM691 User Stories -- Business View v2.0, module S755.*
*Sources: 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\ (SGM691.rpg, 116 lines; no CLP staged; no DSPF staged).*

## 9A. Embedded ERD (Business View)

# Course SKU Discount Search
## Entity Relationship Diagram (Business View)

> **Module:** Course SKU Discount Search (SGM691)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC (SCSRC inferred for SGM691; sub-program staging for shared definitions)
> **Physical Files:** TBLCSD, INVMST, SGMCCT, MENUCTL; display file SGM691FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

The program reads one keyed discount table and three other files, and writes screen
records to one work-station display file. The course-SKU discount table (TBLCSD) is
the central entity: the program positions it on the (course number, SKU number)
pair, then reads it sequentially, and each record produces one row of the on-screen
list (discount percent, resolved SKU description, resolved course description, and
the record's date range converted to day-month-year-with-century form). The item
master (INVMST) and the course master (SGMCCT) are looked up per row to resolve the
two descriptions. The system control file (MENUCTL) is read once at start-up; its
record is not visibly used. The definitions of the item master, the discount table,
and the display file are not staged, so those entities are documented from the
program's usage only; the course master and system control definitions are staged.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Course-SKU Discount Table | TBLCSD | Not staged (SCSRC inferred) | Two-element set-position key: course number (first), SKU number (second) -- provable from the staged key list; full key definition: Unable to determine from source code | Central -- source of every listed row; supplies discount percent, SKU, course, and two dates |
| Item Master | INVMST | Not staged | Keyed; which element the SKU number matches: Unable to determine from source code | Per-row lookup -- supplies the item description for the row |
| Course Master | SGMCCT | Staged definition (sub-program inventory) | Unique on course number (6-digit) | Per-row lookup -- supplies the course description for the row |
| System Control | MENUCTL | Staged definition (sub-program inventory) | Chained on key value 1 (literal); no key clause in the staged definition | Read once at start-up; record not visibly used -- probable template residue |
| Course SKU Discount Search Screen | SGM691FM (display file) | -- | -- | Output -- SCRN1 control record, SCRN2 list rows (record-number addressed), SCRN3 footer/labels; display file definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Discount Table, Item Master, Course Master, System Control, and Search Screen

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_SKU_DISCOUNT {
        numeric CourseNumber
        numeric SkuNumber
        numeric DiscountPercent
        numeric StartDateYMD
        numeric EndDateYMD
    }
    ITEM_MASTER {
        numeric SkuNumber
        string ItemDescription
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseDescription
        string CourseShortName
    }
    SYSTEM_CONTROL {
        string SystemName
        string ScreenName
    }
    DISCOUNT_SEARCH_SCREEN {
        numeric CourseKeyEntry
        numeric SkuKeyEntry
        string CourseDescriptionDisplay
        string SkuDescriptionDisplay
        numeric DiscountPercentDisplay
        string StartDateDisplay
        string EndDateDisplay
    }
    ITEM_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount SKU resolves to one item description"
    COURSE_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount course resolves to one course description"
    COURSE_SKU_DISCOUNT ||--o{ DISCOUNT_SEARCH_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| DISCOUNT_SEARCH_SCREEN : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SGM691;
> the item-master and course-master join keys are inferred from RPG usage because
> the item master and discount table definitions are not staged (the course master
> key is provable from its staged definition).

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Course-SKU Discount Table (TBLCSD)

**Purpose:** Keyed table of course-SKU discount records. The program positions it
on the (course number, SKU number) pair -- course first, SKU second, per the staged
two-field set-position key list -- then reads records sequentially from that
position; each record produces one row of the on-screen list. At most 12 rows per
load (page size 12).

> **Gap:** the TBLCSD file source is not staged. Fields below are provable from
> SGM691.rpg usage only. Full record layout and key definition: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | CSDCRS | Numeric 6,0 (inferred from the course master's 6-digit unique key) | Element 2 of the position key | Used to look up the course description in the course master per row |
| SKU Number | CSDSKU | Numeric (inferred) | Element 2 of the position key | Used to look up the item description in the item master per row |
| Discount Percent | CSDPER | Numeric (inferred) | -- | Copied unchanged to the row's discount display field |
| Start (Sale) Date | CSDSDT | Numeric 6,0 (YMD) | -- | The record's first date; converted to DDMMYYYY for display. The business label (start vs sale): Unable to determine from source code |
| End Date | CSDEDT | Numeric 6,0 (YMD) | -- | The record's second date; converted to DDMMYYYY for display |
| (other fields) | -- | -- | -- | Unable to determine from source code |

### 3.2 Item Master (INVMST)

**Purpose:** Item (product/SKU) master. Looked up once per listed row on the
record's SKU number; the item description is carried to the row when the lookup
succeeds, otherwise the row's description is blank.

> **Gap:** the INVMST file source is not staged. Fields below are provable from
> SGM691.rpg usage only. Full record layout and key definition: Unable to determine
> from source code (which key element the SKU number matches is not provable).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Item Description | IDESCR | Character (inferred) | -- | Moved to the row's SKU description display field on a successful lookup |
| (other fields, incl. the SKU key element) | -- | -- | -- | Unable to determine from source code |

### 3.3 Course Master (SGMCCT)

**Purpose:** Course master file (staged definition text: "Course Master File").
Looked up once per listed row on the record's course number; the course description
is carried to the row when the lookup succeeds, otherwise the row's description is
blank.

> **Staged definition (complete):** unique file, record RSGMCCT, key on course
> number (SGCNUM, numeric 6,0).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Numeric 6,0 | Yes (unique) | Matched by the discount record's course number |
| Course Base Number | SGBNUM | Numeric 3,0 | -- | Not used by this module |
| Sub-Base Number | SGBSBS | Numeric 3,0 | -- | Not used by this module |
| Category Number | SGBCAT | Numeric 3,0 | -- | Not used by this module |
| Sub-Category Number | SGBSCT | Numeric 3,0 | -- | Not used by this module |
| Course Description | SGCSDC | Character 40 | -- | Moved to the row's course description display field on a successful lookup |
| Course Short Name | SGCSNM | Character 8 | -- | Not used by this module |
| Course Payment Type | SGCPTY | Character 1 | -- | Not used by this module |
| Fee Term Code | SGCFTM | Numeric 2,0 | -- | Not used by this module |
| Course Maximum Level | SGCMLV | Numeric 2,0 | -- | Not used by this module |
| Course Type | SGCTYP | Character 2 | -- | Not used by this module |
| Crs MOE Registered Flag | SGCREG | Character 1 | -- | Not used by this module |
| Royalty Vendor Number | SGCROY | Numeric 6,0 | -- | Not used by this module |
| Record Status | SGCSTS | Character 1 | -- | Staged text comment: A=Active, I=Inactive; not used by this module |
| Course Master Create Date | SGCCDT | Numeric 8,0 | -- | Not used by this module |
| Course Master Create Time | SGCCTI | Numeric 6,0 | -- | Not used by this module |
| Course Master Created By | SGCCID | Numeric 5,0 | -- | Not used by this module |
| Course Master Last Update Date | SGCUDT | Numeric 8,0 | -- | Not used by this module |
| Course Master Update Time | SGCUTI | Numeric 6,0 | -- | Not used by this module |
| Course Master Updated By | SGCUID | Numeric 5,0 | -- | Not used by this module |

### 3.4 System Control (MENUCTL)

**Purpose:** Shared system control file. Opened, chained on key value 1, and closed
during initialisation. The not-found indicator is never tested and no field of the
record is moved by any visible operation. Sibling interactive programs use this
file for screen header/footer text; here the read appears to be template residue.

> **Staged definition (complete):** record RMENUCTL with fields system name
> (CTLNAM, 4,0), centered system name (CTLCTR, 4,0), short name (CTLSHT, 1,0),
> screen name (CTLSCR, 7,8), and five fastpath user fields (CTLUS1-CTLUS5, each
> 1,0). The staged definition carries no key clause: the chained key's structure:
> Unable to determine from source code.

### 3.5 Course SKU Discount Search Screen (SGM691FM, display file)

**Purpose:** The interactive output. The program writes three record types: the
control record (written on clear/new-search), the list rows (one per loaded
discount record, written with relative-record-number addressing for the on-screen
list), and a footer/labels record written before every screen display. The program
also maps two positions of the display-file information area to a subfile-location
work field and re-syncs the list start position from it after each display. The
display file member is not staged, so the record format layouts, field positions,
and command key definitions: Unable to determine from source code. Provable work
content per row: selection flag (always blank), course description, SKU
description, discount percent, start date (DDMMYYYY), end date (DDMMYYYY).

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course-SKU Discount Table | Search Screen | TBLCSD -> SGM691FM | One-to-many control flow | Confirmed (usage) | Each discount record read produces one list row (discount percent, resolved descriptions, converted date range) between control-record writes. |
| R-002 | Item Master | Course-SKU Discount Table | INVMST <- TBLCSD | One-to-many application join | Confirmed (usage); join key element not provable | Each listed row's SKU number is looked up in the item master; a found record supplies the item description, a miss leaves the row's description blank. |
| R-003 | Course Master | Course-SKU Discount Table | SGMCCT <- TBLCSD | One-to-many application join | Confirmed (usage); key provable (unique on course number) | Each listed row's course number is looked up in the course master; a found record supplies the course description, a miss leaves the row's description blank. |
| R-004 | System Control | Search Screen | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up on key 1; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Position-and-scroll search | Set-position on the two-field (course, SKU) key, then sequential reads of up to 12 records per load; position state (record position, saved position, start position) tracked across screens. |
| Read-only | No database file is written; the only output is screen records. |
| Per-row description resolution | Two keyed lookups per row (item master on SKU, course master on course number) with blank-on-miss display. |
| Date conversion | Each row's two 6-digit YMD dates are converted to 8-digit DDMMYYYY display form via two shared utilities (YMD-to-DMY conversion with century, then century append). |
| No batch submission | The search runs inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |
| No authority check | No auth call exists in the staged source (no CLP on the entry path); access rests on menu and object authority. |
| Source anomalies | Start-up reads (control record, both date fetches, job name and user ID capture) with no visible effect; one description-list flag set per row but never tested; the control-file chain not-found indicator never tested. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Discount table definition not staged | TBLCSD layout and full key structure are absent; the two-element key order is provable from the staged key list. | Migration risk -- recover or rebuild from the live system |
| Item master definition not staged | INVMST layout and key structure are absent; the join key element matched by the SKU is not provable. | Migration mapping needs live confirmation |
| Display file not staged | SGM691FM member absent; screen layout and command keys undocumented. | Screen fidelity requires live comparison |
| System control key clause | MENUCTL's staged definition carries no key clause; the chained key's structure is not provable. | Low -- record is not visibly used |
| No database-level referential integrity | R-002 and R-003 are application-enforced. | Data integrity risk |
| No CL controller staged | The menu calls the RPG program directly; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Course-SKU Discount Table, Item Master, Course Master, System Control, Search Screen (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SGM691 (module S755) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SGM691 ERD -- Business View v2.0, module S755.*

## 10. Validation Rules

None. The program defines no validations and sends no messages; there is no format
check on the course or SKU key, no "not found" message for an unmatched position,
and no empty-list notice. End of file and empty result sets are handled silently;
the control-file chain not-found indicator is never tested.

## 11. Business Objects

| Object | Kind | Role |
|---|---|---|
| Discount record | TBLCSD record | The enquired business object -- one per list row |
| Search key pair | Course number (S1CCRS) + SKU number (S2SKU) | Two-field set-position key for TBLCSD; both numeric, default zero |
| Row display data | Discount percent (DSPPER), SKU description (DSPDES), course description (DSPCRS), start date (INCSDT), end date (INCEDT) | Per-row content after resolution and conversion |
| Subfile position state | RRN / SAVRRN / SFSTRT / SFLLOC | Paging state across screens |
| System date with century | DATE10 output (SCDATE) | Fetched but not visibly used |
| 6-digit system date | DATGET output (QDATE) | Fetched but not visibly used |
| Job name / user ID | System data structure (QJOBN, QUSER) | Captured but not visibly used |
| System control record | MENUCTL chain key 1 | Read but not visibly used |

## 12. Database Analysis

### 12.1 Course-SKU Discount Table (TBLCSD)

Keyed, externally described disk file (F-spec tokens IF, E, K, DISK). Read by
set-position (SETLL on the two-field key list: course number first, SKU number
second) then sequential READ with not-found indicator 55. Fields provable from
usage: course number (CSDCRS), SKU number (CSDSKU), discount percent (CSDPER), and
two 6-digit YMD dates (CSDSDT, CSDEDT). Key definition beyond the two-element order
and full layout: Unable to determine from source code (definition not staged).

### 12.2 Item Master (INVMST)

Keyed, externally described disk file (F-spec tokens IF, E, K, DISK). Chained once
per listed row on the record's SKU number (CSDSKU) with not-found indicator 94; the
item description (IDESCR) is the only field provable from usage. Key structure and
full layout: Unable to determine from source code (definition not staged).

### 12.3 Course Master (SGMCCT)

Keyed, externally described disk file (F-spec tokens IF, E, K, DISK). Definition
staged in the sub-program inventory: record RSGMCCT, text "Course Master File",
unique, key on course number (SGCNUM, numeric 6,0). Chained once per listed row on
the record's course number (CSDCRS) with not-found indicator 95; the course
description (SGCSDC, character 40) is the only field used by this module. Full
field list in section 9A (Entity Definitions).

### 12.4 System Control (MENUCTL)

Opened, chained on key value 1 (indicator 99 untested), closed during
initialisation. No field is visibly used. Definition staged in the sub-program
inventory: record RMENUCTL (system name, centered system name, short name, screen
name, five fastpath user fields); the staged definition carries no key clause.
Shared control file, Available (CTLSRC).

### 12.5 Course SKU Discount Search Screen (SGM691FM, display file)

Declared WORKSTN with record-number addressing for the list record format SCRN2 and
keying tied to the information data structure INFDS (F-spec tokens KINFDS INFDS,
KSFILE SCRN2 -- the latter has no resolvable standard meaning from the staged
source). Information data structure INFDS maps positions 378-379 to SFLLOC. Record
formats referenced by the program: SCRN1 (control; written on clear/new-search),
SCRN2 (list row; written once per loaded record), SCRN3 (footer/labels; written
before every display). Record format layouts, field positions, and command key
definitions: Unable to determine from source code (DSPF not staged).

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_SKU_DISCOUNT {
        numeric CourseNumber
        numeric SkuNumber
        numeric DiscountPercent
        numeric StartDateYMD
        numeric EndDateYMD
    }
    ITEM_MASTER {
        numeric SkuNumber
        string ItemDescription
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseDescription
        string CourseShortName
    }
    SYSTEM_CONTROL {
        string SystemName
        string ScreenName
    }
    DISCOUNT_SEARCH_SCREEN {
        numeric CourseKeyEntry
        numeric SkuKeyEntry
        string CourseDescriptionDisplay
        string SkuDescriptionDisplay
        numeric DiscountPercentDisplay
        string StartDateDisplay
        string EndDateDisplay
    }
    ITEM_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount SKU resolves to one item description"
    COURSE_MASTER ||--o{ COURSE_SKU_DISCOUNT : "each discount course resolves to one course description"
    COURSE_SKU_DISCOUNT ||--o{ DISCOUNT_SEARCH_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| DISCOUNT_SEARCH_SCREEN : "read at start-up, record not visibly used"
```

## 13. Data Flow

| Step | From | To | Data | Purpose |
|---|---|---|---|---|
| 1 | Screen (unstaged) | S1CCRS / S2SKU | Course number, SKU number | Two-field position key (new-search branch) |
| 2 | MENUCTL chain | (none visible) | Control record key 1 | No observable effect |
| 3 | DATE10 | SCDATE | Current date with century | Fetched; not visibly used |
| 4 | DATGET | QDATE | 6-digit system date | Fetched; not visibly used |
| 5 | System data structure | QJOBN / QUSER | Job name, user ID | Captured; not visibly used |
| 6 | TBLCSD record | DSPPER / INCSDT / INCEDT / S1SEL | Discount percent; two dates converted YMD to DDMMYYYY; selection blanked | List row content |
| 7 | INVMST chain | DSPDES | Item description on hit; blank on miss | Row SKU description |
| 8 | SGMCCT chain | DSPCRS | Course description on hit; blank on miss | Row course description |
| 9 | Work fields | SCRN2 | List row record | On-screen list |
| 10 | INFDS positions 378-379 | SFLLOC then SFSTRT | Subfile location | Position re-sync after display |

## 14. User Interface Analysis

The module presents one interactive search screen. The display file SGM691FM is not
staged, so the layout, field positions, headings, and command key list: Unable to
determine from source code. What is provable from the source:

| Element | Evidence | Business content |
|---|---|---|
| Course / SKU key entry | Search keys zeroed at start; the new-search branch repositions on their current values | The user can supply/change a course number and a SKU number (both numeric) |
| Discount list | SCRN2 rows, up to 12 per load; record-number addressing | One row per discount record: discount percent, SKU description, course description, start date (DDMMYYYY), end date (DDMMYYYY) |
| Row selection flag | S1SEL blanked per row; no selection test exists | Read-only list -- no row action path |
| Footer/labels record | SCRN3 written before every display | Screen footer / command labels (content not provable) |
| Position state | SFSTRT re-synced from SFLLOC after each display | The list position is tracked across screens |

Command routing (business level): exit command (KA branch, source annotation "Cmd
01= Return"), new search on key change (02 branch, "New search option?"), roll to
next page (03 branch, "Rollup Key Pressed?"). The screen-level key mapping:
Unable to determine from source code.

## 15. Reports

| Attribute | Value |
|---|---|
| Report | None -- the module produces no printed output |
| Output | Screen only (work-station display file SGM691FM, not staged) |
| Batch | None -- no SBMJOB, no job queue, no batch engine; runs synchronously in the calling job |

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Call site | Parameters | Purpose | Availability |
|---|---|---|---|---|
| DATE10 | SGM691.rpg initialisation | SCDATE (8,0), "With Century" | Current system date with century (not visibly used afterwards) | Available (CTLSRC) |
| DATGET | SGM691.rpg initialisation | QDATE (6,0) | Current 6-digit system date (not visibly used afterwards) | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| DATCHG | SGM691.rpg subroutine LSF01, per record (twice) | In: record date (6,0) + form 'YMD'; out: converted date (6,0) form 'DMY' + century (1,0) | YMD-to-DMY date conversion with century | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| DAT505 | SGM691.rpg subroutine LSF01, per record (twice) | In: century (1,0) + converted date (6,0); out: 8-digit display date (INCSDT / INCEDT, third parameter 0) | Append century to form the 8-digit DDMMYYYY display date | Available (CTLSRC) |

No other calls exist in the staged source. In particular: no authorisation call
(SGM580/GETUSR or otherwise), no menu utility call, no batch submission.

### 16.2 Display Files

| File | Status |
|---|---|
| SGM691FM | Declared in SGM691.rpg as an externally described work-station file with record-number addressing for SCRN2; DSPF member NOT FOUND in staging -- layout: Unable to determine from source code. |

## 17. Error Handling

None. The program contains no message identifiers, no error table, and no
operator-visible feedback. End of file on the discount-table read (indicator 55)
silently skips the row; the control-file chain indicator 99 is never tested; failed
description lookups (indicators 94/95) leave the row's description blank. A file or
display error at open/write/exfmt time would surface only as an IBM i job-level
error -- no program-level handling exists.

## 18. Security

No CL controller is staged for this module: the menu (S755) calls the RPG program
SGM691 directly, and the program performs no authority check. No SGM580/GETUSR auth
call exists in the staged source (verified by full-text scan of the 116-line
program); authorisation is enforced by the calling menu and IBM i object authority
on SGM691 and the files it reads (TBLCSD, INVMST, SGMCCT, MENUCTL, SGM691FM). Risk:
any profile able to invoke the program and holding object authority can run the
full course-SKU discount search and page through every discount record.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu option S755 Course SKU Discount Search] --> SGM691[SGM691 search program, direct RPG call, no CLP]
    SGM691 --> DATE10[DATE10 system date with century]
    SGM691 --> DATGET[DATGET 6-digit system date]
    SGM691 --> DATCHG[DATCHG YMD to DMY conversion]
    SGM691 --> DAT505[DAT505 century append]
```

| Level | Program | Kind | Note |
|---|---|---|---|
| 0 | (menu S755) | Menu | Calls SGM691 directly; menu definition not staged |
| 1 | SGM691 | RPG (OPM) | The search program; no CL controller |
| 2 | DATE10 | Shared utility | Available (CTLSRC) |
| 2 | DATGET | Shared utility | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| 2 | DATCHG | Shared utility | Available (CTLSRC per sub-program inventory; staged copy is a placeholder) |
| 2 | DAT505 | Shared utility | Available (CTLSRC) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Menu option S755] --> SGM691[SGM691 search program, no CLP]
    SGM691 --> U1[DATE10 utility]
    SGM691 --> U2[DATGET utility]
    SGM691 --> U3[DATCHG utility]
    SGM691 --> U4[DAT505 utility]
    SGM691 --> F1[File TBLCSD discount table, def not staged]
    SGM691 --> F2[File INVMST item master, def not staged]
    SGM691 --> F3[File SGMCCT course master, def staged]
    SGM691 --> F4[File MENUCTL system control, def staged]
    SGM691 --> D1[Display file SGM691FM not staged]
```

## 21. Logical Architecture

Presentation layer: one interactive search screen (display file SGM691FM -- not
staged). Application layer: a single RPG program with two subroutines; no CL
controller on the entry path. Data layer: one keyed discount table read by
position (TBLCSD) plus two keyed master lookups per row (INVMST, SGMCCT) and the
shared control file (MENUCTL, read once, no visible use). Output layer: screen
records only -- no printer file, no database writes. Integration layer: four shared
date utilities called by name. The module is fully self-contained; nothing else in
the system depends on its output.

## 22. Diagram Index

| Figure | Title | Location | Status |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2; embedded BR Wiki section 5 | source in this doc; image to be rendered separately |
| fig2 | Component Dependency | Section 20 | source in this doc; image to be rendered separately |
| fig3 | Call Hierarchy | Section 19 | source in this doc; image to be rendered separately |
| fig4 | ERD | Sections 9A and 12.6; standalone ERD doc | source in this doc; image to be rendered separately |

## 23. Technical Observations

### 23.1 Code Complexity

Low. 116 lines, two subroutines, one display loop with three command branches, four
external utility call sites (two of them per-row, each called twice per row), two
keyed per-row lookups, and one information-area mapping. The logic is the
family-standard position-and-scroll subfile search template (same structure as
sibling enquiry programs such as SXM692, with the two-field key and the per-row
description lookups added).

### 23.2 Notable Patterns

- The staged copy uses a uniform 5-column indent (specification character in
  column 6); column-7 comment markers are therefore the first content character.
  The column-7 comment counts in this document follow the project preflight ground
  truth (116 lines, 19 star comments, 0 dashes).
- Family template: NOP01 = position + clear + first load; LSF01 = page load;
  indicators 50 (clear trigger), 51 (entry flag), 55 (end of file) follow the
  family convention documented for the gold-standard SGM534 and sibling SXM692
  specifications.
- Work fields (S1CCRS, S2SKU, SCRNSZ, RRN, SAVRRN, SFSTRT, SFLLOC, S1SEL, SCDATE,
  QDATE, CSDKEY, OTDATE, OTCENT, INCSDT, INCEDT, DSPDES, DSPCRS, DSPPER, KA) have
  no D-specifications in the staged source; SFLLOC is the only work field with a
  visible declaration (the INFDS mapping at positions 378-379), and QPROG/QPARMS/
  QJOBN/QUSER are declared by the system data structure. The undeclared fields must
  be supplied by the externally described files (most plausibly the record formats
  of the unstaged display file and the keyed disk files): exact field origins:
  Unable to determine from source code.
- SCRNSZ receives the value 12 into a 30-digit numeric field (Z-ADD with length 30
  in the result-length area); the page size is 12, not 30.
- The roll branch uses the "indicator equals literal" test form (indicator 03 equal
  to 1) rather than the direct indicator test used by the sibling SXM692; the new-
  search branch uses the indicator-DO group form.

### 23.3 Missing Documentation

- Display file SGM691FM (DSPF) not staged: screen layout, field positions, command
  keys, and record format layouts are undocumented.
- No CL controller staged: the menu entry path and any live-system wrapper: Unable
  to determine from source code.
- TBLCSD file definition not staged: key structure beyond the two-element order and
  record layout inferred from usage only.
- INVMST file definition not staged: key structure and record layout inferred from
  usage only.
- MENUCTL and SGMCCT definitions are staged (sub-program inventory); MENUCTL's
  staged definition carries no key clause, so the chained key's structure: Unable
  to determine from source code.
- DATGET and DATCHG staged copies are 3-line placeholders: their behaviour is
  documented from the call sites in this program and in DATE10's staged source, not
  from their own staged text.
- Calling menu definition not staged: option number and call parameters unknown.

### 23.4 Commented-out / removed code

Column-7 compliance (preflight-measured, re-verified at build time): 116 lines
total; 19 lines are comments (column 7 = '*'); 0 lines carry a column-7 dash (no
commented-out code). The 19 comment lines are banner/separator lines (lines 17-18,
116 and the line-8, line-21, line-23 rule separators), I-spec/C-spec annotation
lines, and the three branch annotations ("* Cmd 01= Return", "* New search
option?", "* Rollup Key Pressed?") plus short "C*" spacer comments; no removed
logic is preserved anywhere in the source.

Anomaly: line 28 ("C* Get the screen system date with the century inclusive") is
indented one column left of every other line in the file (its 'C' sits in column 5
and its star in column 6, with column 7 blank). Under the strict column-7 rule this
line is therefore NOT counted as a comment line -- which is why the ground truth
counts 19 column-7 star lines rather than 20. Functionally it is an annotation of
the DATE10 call that follows it; no code on the line is active and none is hidden.

### 23.5 Defect candidates (for business review)

1. Exit branch guard KA (line 43): KA is a command-key field, not a numeric
   indicator; the branch's screen-level trigger is defined by the unstaged display
   file. The source annotation "Cmd 01= Return" (line 41) is the only evidence of
   its business meaning. For this module specifically: Unable to determine from
   source code.
2. Dead start-up reads: the MENUCTL chain result (indicator 99 untested), the DATE10
   system date (SCDATE), the DATGET 6-digit date (QDATE), and the captured job name
   and user ID (QJOBN/QUSER) have no visible effect on output.
3. Untested per-row flag: indicator 51 is set on every loaded row (and cleared by
   SETOF in the new-search routine) but is never tested anywhere in this program --
   a vestige of the family template (sibling SXM692 tests it in a branch that is
   itself nullified by a redundant unconditional branch; SGM691 has no such test at
   all).
4. Fixed-iteration load loop: LSF01 runs its full 12 iterations even after end of
   file; the remaining READs return not-found immediately, so the effect is a no-op
   (no business impact; consistent with the family template).
5. Line-28 column shift: the annotation line is indented one column left of the
   rest of the file (star in column 6, not column 7); staging/source artefact, no
   active code affected.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| TBLCSD | Course-SKU discount table -- set-position on (course, SKU), sequential reads | Not found in staging; fields and key order inferred from usage |
| INVMST | Item master -- per-row keyed lookup on the record's SKU, for the item description | Not found in staging; only the description field provable from usage |
| SGMCCT | Course master -- per-row keyed lookup on the record's course number, for the course description | Available (staged .pf in 01_SOURCE_FILE\_SUBPROGRAMS; unique on course number; record text "Course Master File") |
| MENUCTL | System control -- chain key 1 at start-up, record not visibly used | Available (CTLSRC; staged .pf in 01_SOURCE_FILE\_SUBPROGRAMS, record RMENUCTL, no key clause in the staged definition) |

### A.2 Programs

| Program | Kind | Availability |
|---|---|---|
| SGM691 | RPG search program (this module) | Available (staged in 01_SOURCE_FILE) |
| DATE10 | Shared date utility (system date with century) | Available (CTLSRC; full source staged in _SUBPROGRAMS) |
| DATGET | Shared date utility (6-digit system date) | Available (CTLSRC per _SUBPROGRAMS inventory); staged copy in _SUBPROGRAMS is a 3-line placeholder -- interface documented from call sites |
| DATCHG | Shared date conversion utility (MDY/YMD/DMY/SYS) | Available (CTLSRC per _SUBPROGRAMS inventory); staged copy in _SUBPROGRAMS is a 3-line placeholder -- interface documented from call sites |
| DAT505 | Shared date utility (YYMMDD to DDMMYYYY) | Available (CTLSRC; full source staged in _SUBPROGRAMS) |
| SGM580 / GETUSR (auth) | -- | Not called by this module; no CLP on the entry path and no auth call exists in the staged RPG source |

### A.3 Display Files

| File | Availability |
|---|---|
| SGM691FM | Declared in SGM691.rpg (WORKSTN, KINFDS INFDS, RRN, KSFILE SCRN2); DSPF member NOT FOUND in staging -- screen layout: Unable to determine from source code. |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none) | The module has no printed output. |

### A.5 Summary

4 external program calls (DATE10, DATGET, DATCHG, DAT505 -- all available shared
utilities; two of them placeholder-staged); 4 database files read (TBLCSD and
INVMST definitions not staged; SGMCCT and MENUCTL definitions staged); 0 printer
files; 1 display file declared but NOT staged; 0 batch submissions; 0 auth calls;
no CL controller on the entry path (rule 10.4 analog). Not found: SGM691FM DSPF
member; TBLCSD file definition; INVMST file definition; calling menu definition;
any CL wrapper.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM691.rpg | 116 | 01_SOURCE_FILE\SGM691_Course_SKU_Discount_Search\SGM691.rpg |

Full text in staged source folder. Column-7 ground truth: 116 lines, 19 comment
lines (column 7 = '*'), 0 dashed lines. Line 28 is indented one column left of the
rest of the file (its star is in column 6, column 7 blank) and is therefore not
counted among the 19 column-7 comments -- see section 23.4.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard; md-only build per S601-S765 instructions (rule 10.4-analog auth documentation for the no-CLP direct-RPG entry, rule 10.5 missing-source handling); FS embeds BR (section 8), US (section 9), full ERD (section 9A). Module S755. |

## Appendix D: Program Call Matrix

### SGM691.rpg (main program -- only staged file; no CLP)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century at initialisation (not visibly used afterwards) | Available (CTLSRC) -- shared utility, full source in _SUBPROGRAMS |
| DATGET | 6-digit system date at initialisation (not visibly used afterwards) | Available (CTLSRC per _SUBPROGRAMS inventory) -- staged copy is a placeholder |
| DATCHG | Convert each record's two dates from YMD to DMY form with century (twice per row) | Available (CTLSRC per _SUBPROGRAMS inventory) -- staged copy is a placeholder |
| DAT505 | Append the century to the converted dates to form the 8-digit display dates (twice per row) | Available (CTLSRC) -- shared utility, full source in _SUBPROGRAMS |

No batch submissions, no authorisation calls, and no other program calls exist in
the staged source.

---

*End of SGM691 Complete Functional Specification -- Business View v2.0, module S755.*
