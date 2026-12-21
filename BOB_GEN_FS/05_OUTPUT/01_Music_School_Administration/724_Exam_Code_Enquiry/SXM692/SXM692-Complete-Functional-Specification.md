# SXM692 -- Exam Code Enquiry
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
| fig4_erd.jpg | `diagrams/fig4_erd.jpg` | to be rendered separately | Sections 9A and 12.4, and standalone ERD doc |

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

Module S724 (menu "Exam Code Enquiry") is a single-module interactive enquiry of
the examination master. The menu calls the CL controller SXM692CL, which is a thin
wrapper: it declares one 8-character parameter (declared default: blanks) and calls
RPG program SXM692, passing that parameter as the sole argument. SXM692 (source
header: "EXAMINATION MASTER SEARCH PROGRAM", created by Janice Tay, last modified
21/06/2021, note "Examination Master Enquiry") positions the examination master
logical file (SGMEXML1) on the incoming code, loads up to 15 examination records
per screenful into an on-screen list, converts each record's update date from
year-month-day to day-month-year form via shared utility DAT507, and presents the
list on the enquiry screen (display file SXM692FM -- not staged). The user can page
through the results, start a new search with a different code, and exit.

The program calls only two shared utilities: DATE10 (system date with century, at
initialisation) and DAT507 (per-record date conversion). Neither the controller nor
the program performs any authorisation check -- access is enforced by the calling
menu and IBM i object authority (module rule 10.4 analog; no SGM580/GETUSR call
exists in the staged source). The module runs synchronously in the calling job: no
SBMJOB, no job queue, no batch engine.

Five source anomalies are documented in Technical Observations: (1) the exit branch
is conditioned on indicator KA, which is not a numeric indicator and whose
screen-level meaning is defined by the unstaged display file (family convention:
Cmd01 exit); (2) the main loop ends with a conditional and an unconditional branch
back to the display loop head on adjacent lines -- the conditional is redundant;
(3) the load loop contains a tag that is never branched to; (4) the start-up reads
(system control record, system date) have no visible effect on output; (5) the
indicator-51 flag handling is idempotent and its only test is nullified by
anomaly 2.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SXM692.rpg | 73 | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692.rpg |
| SXM692CL.clp | 9 | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692CL.clp |

No DSPF member is staged for this module (SXM692FM is declared but not staged) --
see Appendix A.

### 1.2 Scope

In scope: the behaviour of SXM692CL and SXM692 as provable from their staged
sources; the interface to the two shared utilities called; the database files read
and the display file written. Out of scope (not staged, behaviour not guessable):
the screen layout (display file SXM692FM not staged); the SGMEXML1 key structure
and record layout; the calling menu definition; any authorisation wrapper that may
exist on the live system but is not in the staged entry point.

## 2. Program Overview

### 2.1 SXM692CL.clp (CL controller -- staged, thin wrapper)

- PGM ... ENDPGM block (9 lines).
- DCL VAR(&GRDE) TYPE(*CHAR) LEN(8) VALUE('  ') -- one 8-character parameter; the
  declared default is two blanks (padded to eight).
- CALL PGM(SXM692) PARM(&GRDE) -- the sole statement; passes the parameter as the
  sole argument.
- No authorisation call (no SGM580, no GETUSR, no RTVUSRPRF), no date overrides,
  no message handling, no batch submission. The END: label before ENDPGM is
  unreferenced (no goto in the CLP).

### 2.2 SXM692.rpg (RPG, OPM -- the main program)

- Header banner (lines 1-7): program purpose "EXAMINATION MASTER SEARCH PROGRAM",
  note "Examination Master Enquiry", created by Janice Tay, date modified
  21/06/2021.
- F-specs: SXM692FM declared as an externally described work-station file with
  record number addressing for the list record format (F-spec tokens: WORKSTN, RRN,
  KSFILE, SCRN2, KINFDS INFDS); MENUCTL (IF, E, DISK, UC -- family-standard control
  file declaration); SGMEXML1 (IF, E, K, DISK -- keyed, externally described disk
  file). The token KSFILE in the SXM692FM F-spec line has no resolvable standard
  meaning from the staged source: Unable to determine from source code.
- I-spec: one input specification mapping positions 378-379 of the information
  data structure INFDS to work field SFLLOC (subfile-location field).
- C-specs: *ENTRY PLIST (PARM INCDEX 8), mainline with START/END tags, and two
  subroutines -- NEWOPT (position + clear + first load) and LDSFLE (page load).
- No D-specs: work fields (INCDE, SCRNSZ, RRN, SAVRRN, SFSTRT, NAME, SCDATE,
  INDATE, INFORM, OTFORM, UPDDTE) have no declarations in the staged source; they
  must be supplied by the externally described files (most plausibly the record
  formats of the unstaged display file): exact field origins: Unable to determine
  from source code.

### 2.3 Members NOT staged

- Display file SXM692FM (DSPF) -- not staged at all. Screen layout, field
  positions, command key definitions, and record format layouts: Unable to
  determine from source code.
- No PRTF (the module has no printed output).
- Calling menu definition not staged.

## 3. Functional Specification

### 3.1 Entry and Initialisation

- *ENTRY PLIST receives the 8-character code passed by SXM692CL into INCDEX; moves
  it to the search field INCDE; blanks INCDEX (never referenced again); fixes the
  page size SCRNSZ = 15.
- Opens MENUCTL, chains it on key value 1 (found indicator 99 never tested),
  closes it. The chained record is not visibly referenced.
- Calls DATE10 with the system date with century into SCDATE (the field is not
  visibly referenced afterwards).
- Calls subroutine NEWOPT.

### 3.2 New-search / clear-load subroutine (NEWOPT)

- SETLL SGMEXML1 on INCDE (positions the keyed logical at the search code value;
  with the default blank value the position starts at the head of the file --
  inference from set-position semantics, the logical's key definition is not
  staged).
- Initialises the subfile position state: RRN = 0, SAVRRN = 0; sets indicator 50
  (subfile-clear trigger in the family template).
- Writes SCRN1 (the control record; with indicator 50 on, this write clears the
  on-screen list).
- Clears indicators 50, 51, 55.
- Calls subroutine LDSFLE.

### 3.3 Page-load subroutine (LDSFLE)

- Restores the read position: RRN = SAVRRN.
- Loops up to SCRNSZ (15) times:
  - Clears indicator 55; reads the next SGMEXML1 record (indicator 55 =
    end-of-file/error).
  - On a successful read: moves the record's examination name (SXMNAM) to display
    field NAME; calls DAT507 to convert the record's update date (SXMUDT, YMD) to
    DMY form into UPDDTE (input form 'YMD', output form 'DMY'); sets indicator 51
    conditioned on 51 being off (new-subfile-entry flag; the conditioning makes the
    operation idempotent); increments RRN; writes SCRN2 (list row record).
  - On a failed read (55 on): nothing happens for that iteration -- the loop
    iteration is a no-op (the loop still runs its full 15 iterations).
  - The loop contains a tag READER that is never branched to (vestigial).
- After the loop: RRN -> SFSTRT (list start position), RRN -> SAVRRN (saved read
  position).

### 3.4 Main display loop (START/END tags)

- START: writes SCRN3 (footer/labels record -- family template), then EXFMT SCRN1
  (displays the control record and the on-screen list).
- Exit branch: conditioned on indicator KA, GOTO END. KA is not a numeric
  indicator; in this program family K-prefixed indicators are command-key
  indicators set by the display file (gold-standard SGM534 specification maps KA to
  CF01 = Exit; sibling source SGM534.rpg carries the identical line annotated
  "CMD 01 - EXIT"). SXM692's own display file is not staged, so the screen-level
  key mapping cannot be verified from this module's source.
- After the display: moves SFLLOC (information-area positions 378-379) to SFSTRT.
- Control-level 02 DO group: EXSR NEWOPT (reload with the current search field
  value), GOTO START. (Family template: indicator 02 = the user changed the search
  field; the field mapping is not staged.)
- Control-level 03 DO group: EXSR LDSFLE (load the next page from the saved
  position), GOTO START. (Family template: indicator 03 = roll key.)
- Conditional N51 GOTO START, immediately followed by an unconditional GOTO START
  -- the conditional branch is redundant; both paths return to START.
- END: SETON LR; RETRN.

## 4. Logical Application Structure

| Unit | Type | Responsibility |
|---|---|---|
| SXM692CL | CL controller | Parameter declaration; single CALL to SXM692; no auth, no batch |
| Mainline | C-spec mainline | START/END tags: display cycle, command routing, exit |
| NEWOPT | Subroutine | Position on the search code, clear the list, first (re)load |
| LDSFLE | Subroutine | Load up to 15 records per page with name move and date conversion |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SXM692CL; the controller passes the 8-character search code
   (default blanks) and calls SXM692.
2. Initialisation fixes the page size at 15, reads (but does not visibly use) the
   system control record, and fetches the system date with century via DATE10 (also
   not visibly used).
3. NEWOPT positions the examination master logical on the search code, clears the
   on-screen list, and LDSFLE loads the first page of up to 15 records; each row
   carries the examination name and the update date converted from YMD to DMY.
4. The display loop shows the screen. Depending on the command: exit ends the
   module; the reload branch (indicator 02) repositions and reloads; the roll
   branch (indicator 03) loads the next page from the saved position; otherwise the
   loop returns to the display head.
5. END sets the last-record indicator and returns.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: menu calls SXM692CL] --> B[CLP passes 8-char search code, default blank]
    B --> C[Call SXM692]
    C --> D[Initialise: page size 15, read system control record, fetch system date]
    D --> E[NEWOPT: position SGMEXML1 on search code, clear list]
    E --> F[LDSFLE: load up to 15 records, name move plus DAT507 date conversion]
    F --> G[START: write SCRN3, EXFMT SCRN1]
    G --> H{Command routing after display}
    H -->|KA exit indicator| X[END: SETON LR, return]
    H -->|02 reload branch| E
    H -->|03 roll branch| F
    H -->|N51 or fall-through| G
```

## 6. Decision Logic

| Decision | Test | True branch | False branch | Notes |
|---|---|---|---|---|
| Exit command | Indicator KA after EXFMT SCRN1 | GOTO END (SETON LR, return) | Continue to command routing | KA is not a numeric indicator; screen-level meaning defined by the unstaged DSPF (family convention: CF01 exit) |
| Reload | Indicator 02 on | EXSR NEWOPT, GOTO START | Next branch | Family template: search field changed |
| Roll / next page | Indicator 03 on | EXSR LDSFLE, GOTO START | Next test | Family template: roll key pressed |
| Subfile-entry flag | Indicator 51 off (N51) | GOTO START | Fall through to the next line | The following line is an unconditional GOTO START -- the conditional test is redundant |
| End of file during load | Indicator 55 after READ | Row not written, iteration is a no-op | Row written, RRN incremented | Loop still runs its full 15 iterations |

The MENUCTL chain found indicator 99 is never tested.

## 7. State Transitions

The module keeps subfile position state across screens:

- RRN -- current relative-record position for list writes (0 at new search; +1 per
  loaded row).
- SAVRRN -- saved read position after each load (resume point for the roll branch).
- SFSTRT -- list start position; re-synced from information-area SFLLOC after every
  display and rewritten at the end of each load.
- Indicators: 50 (subfile-clear trigger, set on then off in NEWOPT), 51 (new
  subfile-entry flag, set idempotently in LDSFLE), 55 (end-of-file/error on read),
  99 (control-file chain, untested), LR (set at end).

No database state changes; no record states change.

## 8. Business Rules

# Exam Code Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Exam Code Enquiry** module
(module S724, primary program SXM692). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of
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

The Exam Code Enquiry module is an interactive, read-only enquiry of the
examination master. The menu (S724) calls the CL controller SXM692CL, which
passes a single 8-character search code (declared default: blanks) to the RPG
program SXM692 (source header: "EXAMINATION MASTER SEARCH PROGRAM", created by
Janice Tay, last modified 21/06/2021, note "Examination Master Enquiry"). The
program positions the examination master logical file on the search code, loads up
to 15 examination records per screenful into an on-screen list, converts each
record's update date from year-month-day form to day-month-year form, and
displays the list on the enquiry screen. The user can page through the results,
start a new search with a different code, and exit. No database file is updated,
there is no printed output, and no batch job is submitted -- the enquiry runs
synchronously inside the job the menu starts.

## 2. How to Access This Module

- Menu name: **Exam Code Enquiry** (module S724).
- The menu calls the CL controller SXM692CL. The controller is a thin wrapper: it
  declares one 8-character parameter whose declared default is blanks and calls
  program SXM692, passing that parameter as the sole argument.
- The controller performs no authorisation check: no call to the school user
  authority program (SGM580) or any other authorisation utility exists in the
  staged controller or program. Access is enforced by the calling menu and IBM i
  object authority. The calling menu definition itself is not staged: Unable to
  determine from source code.
- The module runs interactively and synchronously in the calling job; there is no
  batch submission.
- The display file SXM692FM is not staged: the screen layout (field positions,
  column headings, command key list): Unable to determine from source code.

## 3. User Stories

Short list (full text in `SXM692-User-Stories.md`):

1. US-001 -- Search the examination master by exam code and view matching records
2. US-002 -- Page through the enquiry results, 15 records per screen
3. US-003 -- Start a new search without leaving the module
4. US-004 -- See each examination's last update date in day-month-year form
5. US-005 -- Rely on menu and object authority for access control

## 4. Business Rules

### BR-001: The enquiry is strictly read-only

SXM692 never writes a database record. Its only file operations are a file
position, sequential reads of the examination master logical, and writes of screen
records to the work-station display file.
Source: SXM692.rpg (entire program -- no database output operation exists anywhere
in the 73 lines).

### BR-002: The search code is optional; the default entry shows the head of the file

The CL controller passes an 8-character search code whose declared default is
blanks. The program copies the incoming code to its search field and positions the
examination master logical file on that value (a set-position operation). With the
default blank value the position starts at the first record of the file --
inference from set-position semantics; the key definition of the logical is not
staged.
Source: SXM692CL.clp (parameter declaration); SXM692.rpg parameter handling and
NEWOPT subroutine (set-position of SGMEXML1 on the search field).

### BR-003: The screen list holds at most 15 records per page

The program fixes the page size at 15 records and loads at most that many
examination records into the on-screen list per load.
Source: SXM692.rpg (page-size constant set to 15 at entry; LDSFLE subroutine load
loop bounded by the page size).

### BR-004: Each listed record shows the examination name and its converted update date

For every examination record loaded, the program moves the record's examination
name to a display field and calls the shared date conversion utility DAT507 to
convert the record's update date from year-month-day form to day-month-year form.
Source: SXM692.rpg LDSFLE subroutine (move of the record's name field; CALL
'DAT507' with the record's update date, input form 'YMD', output form 'DMY').

### BR-005: Paging continues from the saved position

After each load, the program saves the current file position and the list start
position. When the user requests the next page (family template: roll key), the
load subroutine resumes reading from the saved position and loads the next batch
of up to 15 records.
Source: SXM692.rpg main display loop (roll branch calls the load subroutine) and
LDSFLE subroutine (position restore at start, position save at end).

### BR-006: A new search repositions from the current search field value

When the user changes the search code and submits (family template: the search
field change sets the controlling indicator), the program re-runs the new-search
routine: it repositions the examination master logical on the current value of the
search field, clears the on-screen list, and reloads up to 15 records. The screen
field mapping that supplies a new code is not staged: Unable to determine from
source code (the family template maps the screen search field directly to the
program's search field).
Source: SXM692.rpg NEWOPT subroutine (reposition, clear, reload) and main loop
reload branch.

### BR-007: The exit command ends the module

The main display loop contains an exit branch guarded by the command-key
indicator KA. Family convention: Cmd01 = Return/Exit -- the identical line is
annotated "CMD 01 - EXIT" in sibling source SGM534.rpg and mapped to CF01 in the
gold-standard SGM534 specification. SXM692's own display file is not staged, so
the screen-level key mapping cannot be verified from this module's source.
Source: SXM692.rpg main display loop (exit branch conditioned on indicator KA,
GOTO END, SETON LR, return).

### BR-008: The system control record is read at start-up but not visibly used

Initialisation opens the shared control file MENUCTL, chains it on key value 1
(found indicator never tested), and closes it. No visible operation moves any
field of the chained record. This mirrors the initialisation pattern of sibling
enquiry and print programs; intent: Unable to determine from source code (probable
template residue).
Source: SXM692.rpg initialisation (OPEN, CHAIN on key 1 with untested indicator,
CLOSE of MENUCTL).

### BR-009: The system date with century is fetched at start-up but not visibly used

The program calls the shared date utility DATE10 to obtain the current system date
with century into a date field. No visible operation references this field
afterwards.
Source: SXM692.rpg initialisation (CALL 'DATE10' with the "With Century" comment).

### BR-010: No authorisation check exists in the module

Neither the CL controller nor the RPG program contains any call to the school user
authority program (SGM580), the user/group check (GETUSR), or any other
authorisation utility. Access is enforced solely by the calling menu (S724) and
IBM i object authority on the controller, the program, and the files read.
Source: SXM692CL.clp (entire file -- parameter declaration and one CALL) and
SXM692.rpg (entire program -- no authorisation call present).

### BR-011: No batch submission; the enquiry runs synchronously

The staged source contains no batch submission, no job queue reference, and no
print-form control. The enquiry runs inside the job the menu starts, until the
user exits.
Source: SXM692CL.clp and SXM692.rpg (no SBMJOB, no MENUPRF, no GETQJ, no job
queue logic present in either file).

### BR-012: On-screen list position state is tracked across screens

The program tracks the on-screen list with a relative-record position, a saved
read position, and a start position; after each screen display it also re-syncs
the start position from the display-file information area. This state lets paging
continue where the user left off.
Source: SXM692.rpg (position-field initialisation, position save after each load,
information-area mapping at positions 378-379 and re-sync in the main loop).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: menu calls SXM692CL] --> B[CLP passes 8-char search code, default blank]
    B --> C[Call SXM692]
    C --> D[Initialise: page size 15, read system control record, fetch system date]
    D --> E[NEWOPT: position examination master logical on search code]
    E --> F[Clear on-screen list, load up to 15 exam records]
    F --> G[Per record: move exam name to display field, convert update date YMD to DMY]
    G --> H[Display enquiry screen]
    H --> I{User command}
    I -->|exit command| J[Set last-record indicator, return, end module]
    I -->|changed search code| K[NEWOPT: reposition, clear list, reload up to 15]
    K --> H
    I -->|roll to next page| L[LDSFLE: load next batch from saved position]
    L --> H
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| -- | -- | None | The program defines no validations and sends no messages: there is no search-code format check, no "not found" message, and no empty-list notice anywhere in the staged source. A search that matches no record simply shows an empty list; end of file ends the load silently. |

Notes: the only runtime conditions handled are the end-of-file indicator on the
read and the command-key branches; the found indicator of the start-up chain of the
control file is never tested.

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Examination Master Logical | SGMEXML1 | Read (position by search code, then sequential reads) -- source of every listed record |
| System Control | MENUCTL | Read (chain key 1 at start-up) -- record not visibly used |
| Exam Code Enquiry Screen | SXM692FM (work-station display file; record formats SCRN1 control, SCRN2 list row, SCRN3 footer/labels) | Written (screen records) -- display file definition not staged |

Field-level layouts for the logical file and the display file are not staged; see
Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM692CL | SXM692 | Pass the search code parameter and invoke the enquiry program | Available (staged) |
| SXM692 | DATE10 | Obtain the system date with century at initialisation | Available (CTLSRC) |
| SXM692 | DAT507 | Convert each record's update date from YMD to DMY | Available (CTLSRC) |

No other program is called. In particular, no authorisation program (SGM580 or any
other) is called, and no batch submission occurs.

### Database Files Used

Read-only access to SGMEXML1 (position + sequential reads) and MENUCTL (chain key
1). The only output is to the work-station display file SXM692FM (not staged). No
database file is written.

## 9. Security and Authorization

The CL controller SXM692CL is a thin wrapper: it declares one 8-character parameter
(default blanks) and calls SXM692. It performs no authority check. No SGM580 or
GETUSR authorisation call exists anywhere in the staged source. Access is enforced
solely by the calling menu (S724) and IBM i object authority on SXM692CL, SXM692,
and the files read (SGMEXML1, MENUCTL, SXM692FM). Risk note: because the module
performs no authority check of its own, any user profile that can call the
controller and holds object authority can obtain the full examination master
enquiry, including paging through every record.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| -- | None | The module contains no message identifiers, no error table, and no operator messages. End of file and empty result sets are handled silently. |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Display file not staged | SXM692FM is not in staging at all. Screen layout, field positions, column headings, and the command key list: Unable to determine from source code. The screen records referenced by the program are known only by the record format names used in the source (SCRN1 control, SCRN2 list row, SCRN3 footer/labels). |
| Logical file definition not staged | SGMEXML1 is declared as a keyed, externally described disk file. Its key structure and full record layout are not staged. Sibling programs in the SXM exam family (SFC802, SFC805, SFC734, SST591, SST593, SST957, SST959) chain the same logical on the examination name, so the key likely leads with the examination name -- inference, not provable from this module's source. |
| Search parameter semantics | The controller's parameter name suggests a grade-like value, but the menu is "Exam Code Enquiry" and the program header calls it an examination master search. What exact key segment an 8-character code matches against: Unable to determine from source code (the logical's key definition is not staged). |
| Command-key mapping not verifiable | The exit, reload, and roll branches are guarded by indicators whose screen-level meaning is defined by the unstaged display file. The family convention (Cmd01 exit, search-field change, roll keys) is inferred from identical code in sibling programs and the gold-standard SGM534 specification, not from this module's staged source. |
| Redundant unconditional branch | After the conditional reload/roll branches, the main loop contains a conditional and an unconditional branch back to the display loop head on adjacent lines -- the conditional branch is redundant. No business impact; cosmetic source anomaly. |
| Unused start-up reads | The system control record and the system date with century are fetched but never referenced by any visible operation. They may feed the screen through mechanisms not provable from the staged source, or they may be dead code. |
| No authority check | Security rests entirely on menu entry and object authority; see section 9. |
| Commented-out code | SXM692.rpg contains no column-7 dashed commented-out code (0 lines, verified). The 8 column-7 star lines are banner and blank comment lines only; no removed logic is preserved in the source. |

## 12. Considerations for Modernisation

- The module is a classic position-and-scroll enquiry over a keyed logical; a
  modern replacement should offer search by code and by name, filterable paging,
  and an explicit "no records match" message.
- If retained, restore or wire the start-up reads (control record, system date) to
  the intended screen header fields, or remove them.
- Resolve the search parameter semantics against the live system before migration;
  the staged source cannot prove what the 8-character code matches.
- Add an explicit end-of-data notice; today an empty result set looks identical to
  a still-loading list.
- Add an in-program authority check if the module is ever exposed beyond the
  controlled menu.

---

*End of SXM692 Business Rules Wiki -- Business View v2.0, module S724.*
*Sources: 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\ (SXM692.rpg, 73 lines; SXM692CL.clp, 9 lines).*
## 9. User Stories

# Exam Code Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Exam Code Enquiry** module
(module S724, primary program SXM692). Stories are written in plain business
language; each is traceable to the staged source files SXM692.rpg and SXM692CL.clp.
Where the source cannot prove a behaviour, the story says so explicitly ("Unable
to determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S724 -- Exam Code Enquiry |
| Primary Program | SXM692 (RPG, OPM; header: "EXAMINATION MASTER SEARCH PROGRAM", created by Janice Tay, modified 21/06/2021, note "Examination Master Enquiry") |
| Controller | SXM692CL -- thin wrapper; declares one 8-character parameter (declared default: blanks) and calls SXM692; no authorisation |
| Menu | Exam Code Enquiry (module S724) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692.rpg (73 lines), SXM692CL.clp (9 lines); display file SXM692FM NOT staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Exam Code Enquiry | US-001, US-002, US-003, US-004 | Code-based search, paging, new search, update-date visibility |
| Epic 2: Access and Security | US-005 | Menu-level access control for a module with no built-in auth check |

## How to Access This Module

The module is reached from the menu option **Exam Code Enquiry** (module S724).
The menu calls the CL controller SXM692CL, which passes a single 8-character
search code (declared default: blanks) to program SXM692. The module presents an
interactive enquiry screen listing examination records -- up to 15 per screen --
with each record's examination name and its last update date converted to
day-month-year form. The menu definition itself is not staged in the project
sources, so the exact option number and call parameters: Unable to determine from
source code.

| Menu | Option | Called Program |
|---|---|---|
| Exam Code Enquiry (S724) | Unable to determine from source code (menu definition not staged) | SXM692CL -> SXM692 |

## Epic 1: Exam Code Enquiry

### US-001 | Search the examination master by exam code and view matching records

**As a** school administration user
**I want** to enter an examination code and see the matching examination records on
screen
**So that** I can check examination details without leaving the terminal session

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is called with a search code, when it initialises, then it
  positions the examination master logical file on that code and loads up to 15
  records into the on-screen list.
- Given the default blank code from the controller, then the enquiry starts at the
  head of the file (inference from set-position semantics; the logical's key
  definition is not staged).
- Given a code that matches no record, then the list is simply empty -- the module
  defines no "not found" message (no messages exist anywhere in the staged source).
- Given the module runs, then no database file is updated -- the module is strictly
  read-only with screen output only.

Business Rules Covered: BR-001, BR-002, BR-003

Notes for Business Owners: the screen layout itself cannot be documented from the
staged source because the display file (SXM692FM) is not staged: Unable to
determine from source code.

### US-002 | Page through the enquiry results, 15 records per screen

**As a** school administration user
**I want** to page through the enquiry results
**So that** I can review the whole examination master without overloading one screen

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user requests the next page (family template: roll key), when the roll
  branch runs, then the load subroutine resumes from the saved file position and
  loads the next batch of up to 15 records.
- Given end of file during a load, then the remaining load attempts are no-ops and
  the list simply stops growing; no message is issued.
- Given the screen key that triggers the roll branch is defined by the unstaged
  display file, then the exact key: Unable to determine from source code.

Business Rules Covered: BR-003, BR-005, BR-012

### US-003 | Start a new search without leaving the module

**As a** school administration user
**I want** to change the search code and reload the list
**So that** I can move directly from one examination enquiry to another

Priority: P1 | Confidence: Medium

Acceptance Criteria:

- Given the user changes the search code on the screen and submits, when the reload
  branch runs, then the program repositions on the current search field value,
  clears the on-screen list, and reloads up to 15 records.
- Given the family template maps the screen search field directly to the program's
  search field, then a changed code takes effect on the next reload -- the screen
  field mapping is not staged: Unable to determine from source code.
- Given the user presses the exit command (family convention: Cmd01), when the exit
  branch runs, then the program ends and returns to the menu.

Business Rules Covered: BR-006, BR-007

### US-004 | See each examination's last update date in day-month-year form

**As a** school administration user
**I want** each listed examination to show its last update date in the local
date form
**So that** I can tell how current each examination record is

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given a loaded record with an update date, when the row is built, then the date
  is converted from year-month-day form to day-month-year form by the shared
  conversion utility and carried into the row data.
- Given the record's examination name, then it is shown exactly as stored -- the
  program moves it to the display field without transformation.
- Given the display file is not staged, then the exact column presentation on
  screen: Unable to determine from source code.

Business Rules Covered: BR-004

## Epic 2: Access and Security

### US-005 | Menu-level access control for a module with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the exam code enquiry to be controlled at the menu and object
level
**So that** only authorised staff can read the examination master interactively

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S724 and holds IBM i object authority on
  SXM692CL, SXM692, and files SGMEXML1, MENUCTL, SXM692FM, when the option is
  selected, then the enquiry screen is presented.
- Given the module source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across the CL
  controller (9 lines) and the entire RPG program (73 lines).
- Given a user without object authority, then the call fails at the IBM i level and
  no screen is presented (behaviour of the platform, not of the program).
- Note: the module performs no user filtering -- every authorised caller sees the
  same enquiry scope, and no batch job is ever submitted.

Business Rules Covered: BR-010, BR-011

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Screen layout unknown | The display file SXM692FM is not staged; field positions, headings, and the command key list are undocumented. | US-001, US-002, US-003 |
| Logical key structure unknown | The key definition of SGMEXML1 is not staged; sibling programs chain it on the examination name, so the key likely leads with the name -- inference. | US-001 |
| Search parameter semantics | The controller's parameter defaults to blanks and its name suggests a grade-like value, but the menu is "Exam Code Enquiry"; what the 8-character code matches: Unable to determine from source code. | US-001 |
| Command keys not verifiable | Exit/reload/roll branch keys are defined by the unstaged display file; the family convention is inferred from sibling sources, not from this module. | US-002, US-003 |
| No in-program security | No authorisation call exists; access rests on menu and object authority only. | US-005 |
| Unused start-up reads | The system control record and system date fetch have no visible effect on output. | US-001 |

## Considerations for Modernisation

1. Replace the position-and-scroll enquiry with a query screen that supports search
   by code and by examination name (today only the staged 8-character position
   value is provable).
2. Resolve the search parameter semantics against the live system before migration;
   the staged source cannot prove what the 8-character code matches.
3. Add an explicit "no records match" message; an empty list today is
   indistinguishable from a list still loading.
4. Remove or wire the dead start-up reads (system control record, system date).
5. Consider adding an in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SXM692 User Stories -- Business View v2.0, module S724.*
*Sources: 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\ (SXM692.rpg, 73 lines; SXM692CL.clp, 9 lines).*
## 9A. Embedded ERD (Business View)

# Exam Code Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Code Enquiry (SXM692CL / SXM692)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXML1, MENUCTL; display file SXM692FM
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

The program reads one keyed database logical file and one shared control file, and
writes screen records to one work-station display file. The examination master
logical is the central entity: the program positions it on the incoming search
code, then reads it sequentially, and each record produces one row of the on-screen
list (examination name + converted update date). The system control file is read
once at start-up; its record is not visibly used. The display file definition is
not staged, so the screen entity is documented only from the record format names
and work-field usage in the source.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master Logical | SGMEXML1 | SCSRC (inferred) | Position by the 8-char search code (set-position); key definition not staged -- sibling programs chain it on the examination name | Central -- source of every listed row; supplies exam name and update date |
| System Control | MENUCTL | CTLSRC | Chain key 1 (literal) | Read once at start-up; record not visibly used -- probable template residue |
| Exam Code Enquiry Screen | SXM692FM (display file) | -- | -- | Output -- SCRN1 control record, SCRN2 list rows, SCRN3 footer/labels; display file definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Examination Master Logical, System Control, and Enquiry Screen

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER_LOGICAL {
        string ExamName
        date ExamUpdateDateYMD
        string SearchCodeKey
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_CODE_ENQUIRY_SCREEN {
        string SearchCode
        string ControlRecord
        string ListRow
        string FooterLabels
    }
    EXAM_MASTER_LOGICAL ||--o{ EXAM_CODE_ENQUIRY_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| EXAM_CODE_ENQUIRY_SCREEN : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SXM692;
> their join keys are inferred from RPG usage because the file definitions and the
> display file definition are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Examination Master Logical (SGMEXML1)

**Purpose:** Keyed logical over the examination master data. The program positions
it on the incoming 8-character search code, then reads records sequentially from
that position; each record produces one row of the on-screen list. At most 15 rows
per load (page size 15).

> **Gap:** the SGMEXML1 file source is not staged. Fields below are provable from
> SXM692.rpg usage only. Full record layout and key definition: Unable to determine
> from source code. Sibling programs in the SXM exam family chain the same logical
> on the examination name, and sibling program SXM506 reads the examination master
> physical file directly with the same update-date field name -- both suggest the
> logical sits over the examination master; inference, not provable from staged
> source.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Name | SXMNAM | Character (inferred) | -- | Moved to the display name field for each loaded row |
| Exam Update Date | SXMUDT | Numeric 8,0 (inferred, YMD) | -- | Converted to DMY by DAT507 for display |
| Search Code | (position factor) | Character 8 (inferred) | -- | The set-position factor; what key segment it matches: Unable to determine from source code |
| (other fields) | -- | -- | -- | Unable to determine from source code |

### 3.2 System Control (MENUCTL)

**Purpose:** Shared control file. Opened, chained on key value 1, and closed during
initialisation. The found indicator is never tested and no field of the record is
moved by any visible operation. Sibling interactive programs use this file for
screen header/footer text; here the read appears to be template residue.
Source: shared control file, Available (CTLSRC). Full field usage in this module:
Unable to determine from source code.

### 3.3 Exam Code Enquiry Screen (SXM692FM, display file)

**Purpose:** The interactive output. The program writes three record types: the
control record (written on clear/new-search and on every screen display cycle),
the list rows (one per loaded examination record, written with relative-record
addressing for the on-screen list), and a footer/labels record written before every
screen display. The program also maps two positions of the display-file information
area to a subfile-location work field and re-syncs the list start position from it
after each display. The display file member is not staged, so the record format
layouts, field positions, and command key definitions: Unable to determine from
source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Master Logical | Exam Code Enquiry Screen | SGMEXML1 -> SXM692FM | One-to-many control flow | Confirmed (usage) | Each examination record read produces one list row (examination name + converted update date) between the control-record writes. |
| R-002 | System Control | Exam Code Enquiry Screen | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up on key 1; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Position-and-scroll enquiry | Set-position on the search code, then sequential reads of up to 15 records per load; position state (relative-record position, saved position, start position) tracked across screens. |
| Read-only | No database file is written; the only output is screen records. |
| Date conversion | Update dates converted from YMD to DMY per record via shared utility DAT507. |
| No batch submission | The enquiry runs inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |
| No authority check | Neither controller nor program contains an auth call; access rests on menu and object authority. |
| Source anomalies | Duplicate unconditional branch back to the display loop head; unused load-loop tag; start-up reads (control record, system date) with no visible effect. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXML1 and MENUCTL layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| Display file not staged | SXM692FM member absent; screen layout and command keys undocumented. | Screen fidelity requires live comparison |
| Logical-over-physical not provable | The relationship between SGMEXML1 and the examination master physical file is inferred from family usage, not staged. | Migration mapping needs live confirmation |
| No database-level referential integrity | R-001..R-002 are application-enforced. | Data integrity risk |
| Controller staged, no auth | SXM692CL is a thin wrapper; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Examination Master Logical, System Control, Exam Code Enquiry Screen (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM692 (module S724) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM692 ERD -- Business View v2.0, module S724.*
## 10. Validation Rules

None. The program takes no validated input and defines no validations; no message
is ever sent to the operator. End of file and empty result sets are handled
silently; the control-file chain found indicator is never tested.

## 11. Business Objects

| Object | Kind | Role |
|---|---|---|
| Examination record | SGMEXML1 record | The enquired business object -- one per list row |
| Search code | Incoming 8-char parameter (INCDEX -> INCDE) | Position factor for SGMEXML1 (key segment matched: not provable) |
| List row data | NAME + UPDDTE | Examination name and converted update date per row |
| Subfile position state | RRN / SAVRRN / SFSTRT / SFLLOC | Paging state across screens |
| System date with century | DATE10 output (SCDATE) | Fetched but not visibly used |
| System control record | MENUCTL chain key 1 | Read but not visibly used |

## 12. Database Analysis

### 12.1 Examination Master Logical (SGMEXML1)

Keyed, externally described disk file (F-spec tokens IF, E, K, DISK). Read by
position (SETLL on INCDE) then sequential READ with end-of-file indicator 55.
Fields provable from usage: examination name (SXMNAM), update date (SXMUDT, YMD,
numeric 8). Key definition and full layout: Unable to determine from source code
(definition not staged). Sibling programs chain the same logical on the examination
name (SST591, SST593, SST957, SST959, SFC802, SFC805, SFC734) -- family inference
that the key leads with the name.

### 12.2 System Control (MENUCTL)

Opened, chained on key value 1 (indicator 99 untested), closed during
initialisation. No field is visibly used. Shared control file; program MENUCTL
Available (CTLSRC); file definition not staged.

### 12.3 Exam Code Enquiry Screen (SXM692FM, display file)

Declared WORKSTN with record number addressing for the list record format SCRN2;
information data structure INFDS maps positions 378-379 to SFLLOC. Record formats
referenced by the program: SCRN1 (control; written on clear and on every display
cycle via EXFMT), SCRN2 (list row; written once per loaded record), SCRN3
(footer/labels; written before every display). Record format layouts, field
positions, and command key definitions: Unable to determine from source code (DSPF
not staged).

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER_LOGICAL {
        string ExamName
        date ExamUpdateDateYMD
        string SearchCodeKey
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_CODE_ENQUIRY_SCREEN {
        string SearchCode
        string ControlRecord
        string ListRow
        string FooterLabels
    }
    EXAM_MASTER_LOGICAL ||--o{ EXAM_CODE_ENQUIRY_SCREEN : "each record read loads one screen row"
    SYSTEM_CONTROL ||--|| EXAM_CODE_ENQUIRY_SCREEN : "read at start-up, record not visibly used"
```

## 13. Data Flow

| Step | From | To | Data | Purpose |
|---|---|---|---|---|
| 1 | SXM692CL | INCDEX/INCDE | 8-char search code (default blanks) | Position factor for SGMEXML1 |
| 2 | MENUCTL chain | (none visible) | Control record key 1 | No observable effect |
| 3 | DATE10 | SCDATE | Current date with century | Fetched; not visibly used |
| 4 | SGMEXML1 record | NAME / UPDDTE | Exam name; update date converted YMD to DMY | List row content |
| 5 | Work fields | SCRN2 | List row record | On-screen list |
| 6 | INFDS positions 378-379 | SFLLOC then SFSTRT | Subfile location | Position re-sync after display |

## 14. User Interface Analysis

The module presents one interactive enquiry screen. The display file SXM692FM is
not staged, so the layout, field positions, headings, and command key list:
Unable to determine from source code. What is provable from the source:

| Element | Evidence | Business content |
|---|---|---|
| Search code entry | Incoming parameter copied to the search field; the reload branch repositions on its current value | The user can supply/change an 8-character examination search code |
| Examination list | SCRN2 rows, up to 15 per load; relative-record addressing | One row per examination record: examination name + update date (DMY) |
| Footer/labels record | SCRN3 written before every display | Screen footer / command labels (content not provable) |
| Position state | SFSTRT re-synced from SFLLOC after each display | The list position is tracked across screens |

Command routing (business level): exit command (KA branch, family convention
Cmd01), reload on changed search code (02 branch), roll to next page (03 branch).
The screen-level key mapping: Unable to determine from source code.

## 15. Reports

| Attribute | Value |
|---|---|
| Report | None -- the module produces no printed output |
| Output | Screen only (work-station display file SXM692FM, not staged) |
| Batch | None -- no SBMJOB, no job queue, no batch engine; runs synchronously in the calling job |

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Call site | Parameters | Purpose | Availability |
|---|---|---|---|---|
| SXM692 | SXM692CL.clp line 7 | &GRDE (8-char, default blanks) | Invoke the enquiry program with the search code | Available (staged) |
| DATE10 | SXM692.rpg initialisation | SCDATE (8,0), "With Century" | Current system date with century | Available (CTLSRC) |
| DAT507 | SXM692.rpg LDSFLE subroutine, per record | SXMUDT in (YMD), 'YMD', 'DMY', UPDDTE out | Per-record update-date conversion | Available (CTLSRC) |

No other calls exist in the staged source. In particular: no authorisation call
(SGM580/GETUSR or otherwise), no menu utility call, no batch submission.

### 16.2 Display Files

| File | Status |
|---|---|
| SXM692FM | Declared in SXM692.rpg as an externally described work-station file with record number addressing for SCRN2; DSPF member NOT FOUND in staging -- layout: Unable to determine from source code. |

## 17. Error Handling

None. The program contains no message identifiers, no error table, and no
operator-visible feedback. End of file on the read (indicator 55) silently skips
the row; the control-file chain indicator 99 is never tested. A file or display
error at open/write/exfmt time would surface only as an IBM i job-level error --
no program-level handling exists.

## 18. Security

The CL controller SXM692CL is a thin wrapper (one parameter declaration, one CALL)
and performs no authority check. No SGM580/GETUSR auth call exists in the staged
source (verified across both files); authorisation is enforced by the calling menu
(S724) and IBM i object authority on SXM692CL, SXM692, and the files read (SGMEXML1,
MENUCTL, SXM692FM). Risk: any profile able to call the controller can enquire the
examination master interactively and page through every record.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu option S724 Exam Code Enquiry] --> CLP[SXM692CL thin wrapper CLP]
    CLP --> SXM692[SXM692 enquiry program]
    SXM692 --> DATE10[DATE10 system date utility]
    SXM692 --> DAT507[DAT507 date conversion utility]
```

| Level | Program | Kind | Note |
|---|---|---|---|
| 0 | SXM692CL | CL controller | Called by the menu; thin wrapper, no auth |
| 1 | SXM692 | RPG (OPM) | The enquiry program |
| 2 | DATE10 | Shared utility | Available (CTLSRC) |
| 2 | DAT507 | Shared utility | Available (CTLSRC) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Menu option S724] --> CLP[SXM692CL controller]
    CLP --> SXM692[SXM692 enquiry program]
    SXM692 --> U1[DATE10 utility]
    SXM692 --> U2[DAT507 utility]
    SXM692 --> F1[File SGMEXML1 examination master logical]
    SXM692 --> F2[File MENUCTL system control]
    SXM692 --> D1[Display file SXM692FM not staged]
```

## 21. Logical Architecture

Presentation layer: one interactive enquiry screen (display file SXM692FM -- not
staged). Application layer: CL controller (thin wrapper) plus a single RPG program
with two subroutines. Data layer: one keyed logical read-only (SGMEXML1) plus the
shared control file (MENUCTL, read once, no visible use). Output layer: screen
records only -- no printer file, no database writes. Integration layer: two shared
date utilities called by name. The module is fully self-contained; nothing else in
the system depends on its output.

## 22. Diagram Index

| Figure | Title | Location | Status |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2; embedded BR Wiki section 5 | source in this doc; image to be rendered separately |
| fig2 | Component Dependency | Section 20 | source in this doc; image to be rendered separately |
| fig3 | Call Hierarchy | Section 19 | source in this doc; image to be rendered separately |
| fig4 | ERD | Sections 9A and 12.4; standalone ERD doc | source in this doc; image to be rendered separately |

## 23. Technical Observations

### 23.1 Code Complexity

Low. 73 lines, two subroutines, one display loop with three command branches, two
external calls, one information-area mapping. The logic is the family-standard
position-and-scroll subfile enquiry template (identical NEWOPT/LDSFLE structure in
sibling enquiries SGM578, SGM583, ARR092, DEL546 and others).

### 23.2 Notable Patterns

- The staged copy uses a uniform 5-column indent (specification character in
  column 6); column-7 comment markers are therefore the first content character.
  The column-7 comment counts in this document follow the project preflight ground
  truth.
- Family template: NEWOPT = position + clear + first load; LDSFLE = page load;
  indicators 50 (clear trigger), 51 (entry flag), 55 (end of file) follow the
  family convention documented for the gold-standard SGM534/SGM578 specifications.
- Work fields (INCDE, SCRNSZ, RRN, SAVRRN, SFSTRT, NAME, SCDATE, INDATE, INFORM,
  OTFORM, UPDDTE) have no D-specifications in the staged source; SFLLOC is the only
  work field with a visible declaration (the INFDS mapping at positions 378-379).
  The undeclared fields must be supplied by the externally described files (most
  plausibly the record formats of the unstaged display file): exact field origins:
  Unable to determine from source code.
- The READER tag inside LDSFLE is never branched to (vestigial).
- INCDEX is blanked immediately after the move to INCDE and never referenced again;
  the reload branch positions on INCDE. In the family template the screen search
  field maps directly to INCDE, so a changed code takes effect on the next reload
  -- the field mapping is not staged for this module: Unable to determine from
  source code.

### 23.3 Missing Documentation

- Display file SXM692FM (DSPF) not staged: screen layout, field positions, command
  keys, and record format layouts are undocumented.
- SGMEXML1 file definition not staged: key structure and record layout inferred
  from usage only; the underlying physical file is not provable from staged source.
- MENUCTL file definition not staged (program Available (CTLSRC)).
- Calling menu definition not staged: option number and call parameters unknown.

### 23.4 Commented-out / removed code

Column-7 compliance (preflight-measured, re-verified at build time): 73 lines
total; 8 lines are comments (column 7 = '*'); 0 lines carry a column-7 dash (no
commented-out code). All 8 comment lines are banner lines (lines 1-7) or the blank
comment spacer (line 12); no removed logic is preserved anywhere in the source.
Because the staged copy is uniformly indented by 5 columns (specification character
in column 6), the sequence-number areas (columns 1-6) contain no change markers on
otherwise-blank column-7 lines, so no active code was mistaken for a comment and no
comment was mistaken for active code.

### 23.5 Defect candidates (for business review)

1. Exit branch indicator KA (line 29): KA is not a valid numeric indicator
   designation; the branch's screen-level trigger is defined by the unstaged
   display file. Family convention (gold-standard SGM534 specification maps KA to
   CF01; SGM534.rpg annotates the identical line "CMD 01 - EXIT") indicates Cmd01
   exit. For this module specifically: Unable to determine from source code.
2. Redundant unconditional branch (line 40): immediately after the conditional N51
   GOTO START (line 39), an unconditional GOTO START follows -- the conditional
   test is redundant (no business impact; both paths return to START).
3. Vestigial READER tag (line 56): the load loop contains a tag that is never
   branched to.
4. Dead start-up reads: the MENUCTL chain result (indicator 99 untested) and the
   DATE10 system date have no visible effect on output.
5. Idempotent indicator-51 handling: LDSFLE sets 51 conditioned on 51 being off,
   and the only test of 51 (line 39) is nullified by the redundant unconditional
   branch that follows it.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGMEXML1 | Examination master logical -- position by search code, sequential reads | Definition NOT FOUND in staging; fields inferred from usage; sibling family usage (chain on exam name) noted as family inference |
| MENUCTL | System control -- chain key 1 at start-up | Shared control file; program MENUCTL Available (CTLSRC); file definition not staged |

### A.2 Programs

| Program | Kind | Availability |
|---|---|---|
| SXM692CL | CL controller (this module) | Available (staged in 01_SOURCE_FILE) |
| SXM692 | RPG enquiry program (this module) | Available (staged in 01_SOURCE_FILE) |
| DATE10 | Shared date utility | Available (CTLSRC) |
| DAT507 | Shared date conversion utility | Available (CTLSRC) |
| SGM580 / GETUSR (auth) | -- | Not called by this module; no auth call exists in the staged entry point |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM692FM | Declared in SXM692.rpg (WORKSTN, RRN, SCRN2, KINFDS INFDS); DSPF member NOT FOUND in staging -- screen layout: Unable to determine from source code. |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none) | The module has no printed output. |

### A.5 Summary

2 external program calls (both date utilities, both Available (CTLSRC)); 2 database
files read (1 keyed logical with definition not staged, 1 shared control file); 0
printer files; 1 display file declared but NOT staged; 0 batch submissions; 0 auth
calls. Not found: SXM692FM DSPF member; SGMEXML1 file definition; MENUCTL file
definition; calling menu definition.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM692.rpg | 73 | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692.rpg |
| SXM692CL.clp | 9 | 01_SOURCE_FILE\SXM692_Exam_Code_Enquiry\SXM692CL.clp |

Full text in staged source folder. Column-7 ground truth: 73 lines, 8 comment lines
(column 7 = '*'), 0 dashed lines.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard; md-only build per S601-S765 instructions (rule 10.4-analog auth documentation for the thin CLP wrapper, rule 10.5 missing-source handling); FS embeds BR (section 8), US (section 9), full ERD (section 9A) |

## Appendix D: Program Call Matrix

### SXM692CL.clp (CL controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM692 | Invoke the enquiry program with the 8-char search code parameter | Available (staged in 01_SOURCE_FILE) |

### SXM692.rpg (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century at initialisation | Available (CTLSRC) -- shared utility |
| DAT507 | Convert examination update date YMD to DMY per record | Available (CTLSRC) -- shared utility |

No batch submissions, no authorisation calls, and no other program calls exist in
the staged source.

---

*End of SXM692 Complete Functional Specification -- Business View v2.0, module S724.*