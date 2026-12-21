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