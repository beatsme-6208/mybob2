# SXM506 -- Examination Master Listing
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
| fig4_erd.jpg | `diagrams/fig4_erd.jpg` | to be rendered separately | Sections 9A and 12.5, and standalone ERD doc |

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

Module S719 (menu "Examination Master Listing") is a single-program, read-only print
module. The menu calls RPG program SXM506 directly -- there is no CLP wrapper, no
display file, and no batch submission. SXM506 (created 15/01/2001 by TEECH for the
Yamaha request "Examination Master Listing", per its source banner) performs one
pass: it writes a report header, reads the entire examination master file (SGMEXM)
sequentially, resolves update information per record (school user name lookup and
YMD-to-DMY update-date conversion via shared utility DAT507), writes one detail line
per record to printer file SXM506RPO, re-issues the header whenever the line counter
passes 50, and writes a single footer at end of run.

The program calls only two shared utilities: DATE10 (system date with century) and
DAT507 (date format conversion). It performs no authorisation check of its own --
access is enforced by the calling menu and IBM i object authority (module rule 10.4).

Three source anomalies are documented in Technical Observations: (1) the school-user
found/not-found branches for the update name appear inverted; (2) several lookups and
fetches (course base chain, system control record, system date, signed-on user id)
have no visible effect on the output; (3) the final overflow check can print one
redundant header before the footer in a reachable edge case.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SXM506.rpg | 72 | 01_SOURCE_FILE\SXM506_Examination_Master_Listing\SXM506.rpg |

No CLP, no DSPF, and no PRTF member is staged for this module. Companion print
artifacts (printer file SXM506RPO definition) are "Not found" -- see Appendix A.

### 1.2 Scope

In scope: the behaviour of SXM506 as provable from its staged source; the interface to
the two shared utilities it calls; the four database files it reads and the printer
file it writes. Out of scope (not staged, behaviour not guessable): the printed report
layout; the physical-file record layouts; the calling menu definition; any authorisation
wrapper that may exist on the live system but is not in the staged entry point.

## 2. Program Overview

### 2.1 SXM506.rpg (RPG, OPM -- the only staged member)

- Header (H) specs: banner comments recording program name SXM506, creation date
  15/01/2001, creator TEECH, and the Yamaha requirement "Examination Master Listing".
- File (F) specs: MENUCTL (system control, disk), SGMEXM (examination master, keyed,
  disk), SGMBSE (course base, keyed, disk), SCHUSR (school user, keyed, disk), and
  SXM506RPO declared as an externally described PRINTER file.
- Input (I) specs: SDS with the signed-on user id mapped at positions 254-263.
- Calculation (C) specs: mainline plus three subroutines -- INIT (initialisation),
  PRTDTA (print data), OVRFLW (page-overflow check). No display files, no parameter
  interface, no message handling.

### 2.2 Members NOT staged

- No CLP controller (SXM506CL does not exist in staging; the menu calls SXM506
  directly).
- No DSPF (the program is screenless by design).
- No PRTF for SXM506RPO (printer file definition; "Not found" in Appendix A).

## 3. Functional Specification

### 3.1 Initialisation (INIT subroutine)

- Reset work fields (numeric counters zeroed; overflow indicator 35 set off).
- Open the system control file, chain it on key value 1 (found indicator 99 set but
  never tested), close it. The chained record is not visibly referenced.
- Call DATE10 to obtain the system date with century into a date field (the field is
  not visibly moved anywhere; header content is not provable -- PRTF not staged).
- Reset the report line counter to zero.

### 3.2 Print pass (PRTDTA subroutine)

- Write the first report header.
- Read the first examination master record; while end-of-file is not reached, repeat:
  - Chain the school user file on the user id stored on the examination record
    (indicator 89). As coded: on a MISS the update-name field takes the school-name
    field from the (stale or blank) record area; on a HIT the update-name field is
    set to blanks. The branches appear inverted -- flagged defect candidate.
  - Call DAT507 to convert the record's update date from YMD to DMY form, then carry
    the converted value numerically into the print date field.
  - Force the sub-base, category, and sub-category parts to zero, build the four-part
    base key (base number from the examination record), and chain the course base
    file (indicator 99 never tested; result not visibly used).
  - Run the overflow check: if the line counter is above 50, write a fresh header and
    reset the counter.
  - Write the detail line; increment the line counter; read the next examination
    master record.
- End the loop at end of file.

### 3.3 Completion (mainline tail)

- Run one final overflow check (can emit a redundant header in the 51-line edge case).
- Write the report footer once.
- Set the last-record indicator and return (program end).

## 4. Logical Application Structure

Single program, three subroutines, linear control flow:

| Unit | Type | Responsibility |
|---|---|---|
| Mainline | C-spec mainline | Sequencing: INIT, PRTDTA, final OVRFLW, footer, end |
| INIT | Subroutine | Counter resets, system control read, DATE10 call |
| PRTDTA | Subroutine | Header, sequential scan of the examination master, per-record enrichment, detail writes |
| OVRFLW | Subroutine | Page-header re-issue when the line counter exceeds 50 |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SXM506 directly; the program starts with no parameters and shows no
   screen.
2. Initialisation zeroes counters, reads (but does not visibly use) the system control
   record, and fetches the system date with century via DATE10.
3. The print pass writes the report header, then scans the examination master from the
   first record. For every record it looks up the school user by the record's user id
   (update name, apparently inverted branches), converts the update date from YMD to
   DMY via DAT507, looks up the course base with zeroed sub-parts (result unused),
   checks the page-overflow condition, and writes one detail line.
4. When the line counter passes 50, the next detail is preceded by a fresh header.
5. At end of file, a final overflow check runs (possible redundant header in the
   51-line edge case), the footer is written once, and the program ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SXM506 called from menu] --> B[Read signed-on user id from job info]
    B --> C[Initialise: zero counters, reset overflow indicator]
    C --> D[Read system control record key 1]
    D --> E[Call DATE10 for system date with century]
    E --> F[Write report header]
    F --> G[Read first examination master record]
    G --> H{End of examination master reached}
    H -->|no| I[Chain school user file on exam user id]
    I --> J[Set update name per coded rule -- see BR-004]
    J --> K[Convert update date YMD to DMY via DAT507]
    K --> L[Chain course base file on zeroed sub-base key]
    L --> M{Line counter above 50}
    M -->|yes| N[Write new report header and reset counter]
    M -->|no| O[Write detail line]
    N --> O
    O --> P[Increment line counter]
    P --> Q[Read next examination master record]
    Q --> H
    H -->|yes| R{Final overflow check: counter above 50}
    R -->|yes| S[Write redundant report header -- edge case]
    R -->|no| T[Write report footer]
    S --> T
    T --> U[End program]
```

## 6. Decision Logic

| Decision | Test | True branch | False branch | Notes |
|---|---|---|---|---|
| End of examination master | End-of-file indicator 55 after READ | Exit loop, go to footer path | Continue per-record processing | Only loop-exit condition |
| School user lookup | Found indicator 89 after chain on SCHUSR | Update name set to blanks (line coded as 89 branch) | Update name takes school-name field from record area (N89 branch) | Branches appear INVERTED vs intent -- defect candidate, see 23.1 |
| Page overflow | Line counter greater than 50 | Write header, reset counter to 0 | Continue | Called before every detail and once after the loop |

There are no other branches, no error tests, and no command handling: the two chain
found-indicators (89, 99) and the SDS user id are the only indicators/fields whose
values depend on runtime data, and indicator 99 is never tested.

## 7. State Transitions

The module is a stateless one-shot batch-style print within the calling job. No
record states change; no database updates occur. The only "state" is the report line
counter (0..51) governing header re-issue, and the end-of-file condition of the
examination master that terminates the run.

## 8. Business Rules

# Examination Master Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Examination Master Listing** module
(module S719, primary program SXM506). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of the
Functional Specification.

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

The Examination Master Listing module produces a printed listing of the entire
examination master register. The program SXM506 (created 15/01/2001 by TEECH, per the
source header banner, for the Yamaha request "Examination Master Listing") takes no
user input: it runs from start to finish in one pass, writing a report header, one
detail line per examination master record, and a report footer to printer file
SXM506RPO. For each examination record it resolves an update name from the school user
file via the user id stored on the examination record, converts the record's update
date from year-month-day form to day-month-year form for printing, and looks up the
course base record for the examination's base number. There is no selection screen,
no batch submission, and no database update: the module is a read-only print program.

## 2. How to Access This Module

- Menu name: **Examination Master Listing** (module S719).
- The primary program SXM506 has **no CLP wrapper staged** in its module folder; the
  menu calls SXM506 directly, so authorisation is enforced by the calling menu and
  IBM i object authority. No SGM580 or GETUSR authorisation call exists in the staged
  entry point. The calling menu definition itself is not staged: Unable to determine
  from source code.
- The program presents no screen (no display file is staged or declared); output is
  spooled to printer file SXM506RPO. The printer file definition (PRTF member) is not
  staged: the printed layout is Unable to determine from source code.

## 3. User Stories

Short list (full text in `SXM506-User-Stories.md`):

1. US-001 -- Print the complete examination master listing on demand
2. US-002 -- See update information (name and date) on each listed examination
3. US-003 -- Keep long listings readable with repeated page headers
4. US-004 -- Rely on menu and object authority for access control

## 4. Business Rules

### BR-001: The listing always covers the whole examination master
The program accepts no parameters, prompts, or selection criteria. Every run lists all
examination master records, in the order the records are physically stored in the file.
Source: SXM506.rpg mainline (no input operations; sequential READ of SGMEXM from
record 1 to end of file).

### BR-002: One detail line is printed per examination record
The print subroutine writes the report header once, then loops: read the next
examination master record, resolve its update information, write one detail line,
increment the line counter, and repeat until end of file. No record is filtered or
skipped.
Source: SXM506.rpg PRTDTA subroutine (WRITEHEADER, READ SGMEXM with end-of-file
indicator, DOW loop, WRITEDETAIL per record).

### BR-003: Page headers are re-issued when more than 50 detail lines accumulate
A line counter is reset to zero at start-up and incremented after every detail line.
Before each detail line is written (and once more after the loop ends), an overflow
check runs: if the counter is greater than 50, a fresh report header is written and
the counter is reset to zero. Each page of the listing therefore carries its own
header.
Source: SXM506.rpg OVRFLW subroutine (line-counter test against 50, WRITEHEADER,
counter reset) and its calls in the print loop and mainline.

### BR-004: The update name is taken from the school user file via the examination's user id -- as coded, the branches appear inverted
For each examination record, the program chains the school user file on the user id
stored on the examination record. As coded: when the lookup does NOT find a match, the
update-name field receives the school-name field from the lookup record area (which,
after a failed lookup, holds undefined or stale content); when the lookup DOES find a
match, the update-name field is set to blanks. This is the inverse of the apparent
intent (show the name when the user is found, blank otherwise). Whether this inversion
is a source defect or intentional: Unable to determine from source code. The anomaly
is flagged in Known Gaps and in the Functional Specification Technical Observations.
Source: SXM506.rpg PRTDTA subroutine (chain of SCHUSR on the examination user id;
not-found branch moves the school name into the update name; found branch moves blanks
into the update name).

### BR-005: The examination update date is converted from year-month-day to day-month-year for printing
Each examination record carries an update date in year-month-day form. The program
calls the shared date conversion utility DAT507 to convert it to day-month-year form
into an output date field, then carries that value numerically into a second date
field that feeds the printed detail line.
Source: SXM506.rpg PRTDTA subroutine (CALL 'DAT507' with the record's update date,
input format 'YMD', output format 'DMY'; numeric move of the converted date).

### BR-006: The course base lookup runs for every record but its result is not visibly used
For each examination record, the program builds a four-part key from the examination's
base number with the sub-base, category, and sub-category parts forced to zero, and
chains the course base file on that key. The found/not-found indicator is never tested,
and no field of the chained base record is moved by any visible operation. The base
lookup therefore has no observable effect on the printed output within this program.
Source: SXM506.rpg PRTDTA subroutine (key list of base number + three zeroed parts,
chain of SGMBSE with an untested indicator).

### BR-007: A report footer is written once after all data
After the print loop reaches end of file, the mainline runs one final overflow check
and then writes the report footer once. Note: the final overflow check can issue a
redundant header immediately before the footer in the edge case where exactly 51
detail lines were printed since the last header (the counter test is "greater than
50").
Source: SXM506.rpg mainline (final EXSR OVRFLW followed by the footer write) and
OVRFLW subroutine.

### BR-008: The system date with century is fetched at start-up but not visibly used
During initialisation the program calls the shared date utility DATE10 to obtain the
current system date with century into a date field. No operation in the staged source
moves this field into any output record; because the printer file layout is not
staged, whether the header shows the print date: Unable to determine from source code.
Source: SXM506.rpg INIT subroutine (CALL 'DATE10' with the "With Century" comment).

### BR-009: The system control record is read at start-up but not visibly used
Initialisation opens the system control file, chains it on key value 1, and closes it.
The found/not-found indicator is never tested and no field of the chained record is
moved by any visible operation. This mirrors the pattern used by interactive sibling
programs that fetch screen header/footer text from the same file; here it appears to
be template residue. Intent: Unable to determine from source code.
Source: SXM506.rpg INIT subroutine (OPEN, chain on key 1 with untested indicator,
CLOSE of MENUCTL).

### BR-010: The signed-on user id is read from job information but not visibly used
The program declares an input specification over the job's subsystem description data
area and reads the signed-on user id (positions 254-263) into a user-id field. No
operation in the staged source references this field afterwards. Whether it was meant
for a printed "run by" line: Unable to determine from source code.
Source: SXM506.rpg I-specifications (SDS, user id at positions 254-263).

### BR-011: No authorisation check exists inside the program
SXM506 performs no user-authority check of its own: there is no CLP wrapper, and no
call to the school user authority program (SGM580) or any other authorisation utility
exists in the staged source. Access is enforced solely by the calling menu (S719) and
IBM i object authority on the program and the files it reads.
Source: SXM506.rpg (entire program -- no authorisation call present); module rule 10.4
of the S601-S765 build instructions (SXM506 is explicitly listed as a no-CLP module).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SXM506 called from menu] --> B[Read signed-on user id from job info]
    B --> C[Initialise: zero counters, reset overflow indicator]
    C --> D[Read system control record key 1]
    D --> E[Call DATE10 for system date with century]
    E --> F[Write report header]
    F --> G[Read first examination master record]
    G --> H{End of examination master reached}
    H -->|no| I[Chain school user file on exam user id]
    I --> J[Set update name per coded rule -- see BR-004]
    J --> K[Convert update date YMD to DMY via DAT507]
    K --> L[Chain course base file on zeroed sub-base key]
    L --> M{Line counter above 50}
    M -->|yes| N[Write new report header and reset counter]
    M -->|no| O[Write detail line]
    N --> O
    O --> P[Increment line counter]
    P --> Q[Read next examination master record]
    Q --> H
    H -->|yes| R{Final overflow check: counter above 50}
    R -->|yes| S[Write redundant report header -- edge case]
    R -->|no| T[Write report footer]
    S --> T
    T --> U[End program]
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| -- | -- | None | The program takes no user input and defines no validations; no message is ever sent to the operator. |

Notes: no input screen exists, so there are no field-level validations. The two file
lookups (school user, course base) use found/not-found indicators that are never
tested; a failed lookup silently continues with the consequences described in BR-004
and BR-006. End of file on the examination master simply ends the listing.

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Examination Master | SGMEXM | Read (sequential, whole file) -- source of every detail line |
| School User | SCHUSR | Read (chain by the examination's user id) -- update-name source |
| Course Base | SGMBSE | Read (chain by base number with zeroed sub-base/category/sub-category) -- result not visibly used |
| System Control | MENUCTL | Read (chain key 1 at start-up) -- record not visibly used |
| Examination Master Listing report | SXM506RPO (printer) | Written -- header, detail, footer record writes; PRTF definition not staged |

Field-level layouts for the physical files and the printer file are not staged; see
Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM506 | DATE10 | Obtain system date with century at start-up | Available (CTLSRC) |
| SXM506 | DAT507 | Convert the examination update date from YMD to DMY | Available (CTLSRC) |

No other program is called. In particular, no authorisation program (SGM580 or any
other) is called, and no batch submission (SBMJOB) occurs: the program prints
directly to printer file SXM506RPO inside the job that the menu starts.

### Database Files Used

Read-only access to SGMEXM (sequential), SCHUSR (chain), SGMBSE (chain), and MENUCTL
(chain key 1). The only output is to printer file SXM506RPO. No database file is
written by this program.

## 9. Security and Authorization

No CLP wrapper is staged for SXM506. Rule applied (module rule 10.4): "No CLP wrapper
-- called directly from the menu; authorisation enforced by the calling menu and IBM i
object authority." No SGM580/GETUSR auth call exists in the staged entry point. The
signed-on user id is read from job information at start-up but is not referenced by
any visible operation, so it is not used for any in-program security decision. Risk
note: because the program itself performs no authority check, any user profile that can
call the program and hold object authority on the files can obtain the full
examination master listing.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| -- | None | The program contains no message identifiers, no error table, and no operator messages. Failed lookups and end of file are handled silently. |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Update-name branches appear inverted | As coded, the update name is blanked when the school user lookup succeeds and takes the record-area school name when the lookup fails (stale or blank content). This is the inverse of the apparent intent. Whether defect or intentional: Unable to determine from source code. Business impact: the printed update-name column may be systematically wrong. |
| Printer file not staged | SXM506RPO is declared as an externally described printer file; the PRTF member is not in staging. The exact printed columns, header/footer text, and which program fields feed the detail line: Unable to determine from source code. |
| File definitions not staged | Physical file definitions for SGMEXM, SCHUSR, SGMBSE, MENUCTL are not in staging; fields cited here are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| Unused lookups and fields | The course base chain result, the system control record, the system date, and the signed-on user id are all fetched but not visibly referenced by any operation. They may feed the header through mechanisms not provable from the staged source, or they may be dead code. |
| Redundant header edge case | The final overflow check in the mainline can write one extra header immediately before the footer when the last partial page holds exactly 51 lines. Cosmetic print defect. |
| Entry CLP not staged | No CLP member exists in the SXM506 module folder; the calling menu definition is not staged, so the exact menu entry (option number, call parameters, menu authority level): Unable to determine from source code. |
| No authority check in program | Security rests entirely on menu entry and object authority; see section 9. |
| Commented-out code | SXM506.rpg contains no column-7 dashed commented-out code (0 lines, verified). The 13 column-7 star lines are banner/blank comment lines only; no removed logic is preserved in the source. |

## 12. Considerations for Modernisation

- The program is a candidate for replacement by a standard query/report tool: it is a
  single-pass, parameter-less listing with two reference lookups and one date
  conversion.
- If the update-name inversion (BR-004) is confirmed as a defect, the fix is a two-line
  branch swap; it should be regression-tested against a live spool comparison before
  and after.
- The dead lookups (course base chain, system control chain, system date, user id)
  should be confirmed against the live system and removed or wired to the intended
  header fields.
- The hard-coded 50-line header threshold should move to configuration if the report
  is retained.
- Add an explicit end-of-run message or spool completion notification; today the user
  gets no on-screen confirmation that the listing printed.

---

*End of SXM506 Business Rules Wiki -- Business View v2.0, module S719.*
*Sources: 01_SOURCE_FILE\SXM506_Examination_Master_Listing\ (SXM506.rpg, 72 lines).*

## 9. User Stories

# Examination Master Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document collects the user stories of the **Examination Master Listing** module
(module S719, primary program SXM506). Stories are written in plain business language;
each is traceable to the staged source SXM506.rpg. Where the source cannot prove a
behaviour, the story says so explicitly ("Unable to determine from source code.").

## Metadata

| Item | Value |
|---|---|
| Module | S719 -- Examination Master Listing |
| Primary Program | SXM506 (RPG, OPM; created 15/01/2001 by TEECH) |
| Controller | None -- no CLP wrapper staged; menu calls SXM506 directly |
| Menu | Examination Master Listing (module S719) |
| Access Level | Enforced by the calling menu and IBM i object authority; no in-program authorisation check exists |
| Source Files | 01_SOURCE_FILE\SXM506_Examination_Master_Listing\SXM506.rpg (72 lines) |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-004 | Menu-level access control for a program with no built-in auth check |
| Epic 2: Examination Master Reporting | US-001, US-002, US-003 | On-demand printing of the full examination master with update information and readable pagination |

## How to Access This Module

The module is reached from the menu option **Examination Master Listing** (module
S719). The menu calls program SXM506 directly; there is no CLP controller and no
display screen -- the program runs to completion and spools the listing to printer
file SXM506RPO. The menu definition itself is not staged in the project sources, so
the exact option number and call parameters: Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Examination Master Listing (S719) | Unable to determine from source code (menu definition not staged) | SXM506 (direct call, no CLP) |

## Epic 1: Access and Security

### US-004 | Menu-level access control for a program with no built-in auth check

**As a** school administration user responsible for system security
**I want** access to the examination master listing to be controlled at the menu and
object level
**So that** only authorised staff can obtain the full examination register printout

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a user who can reach menu option S719 and holds IBM i object authority on
  program SXM506 and on files SGMEXM, SCHUSR, SGMBSE, MENUCTL and printer file
  SXM506RPO, when the option is selected, then the listing runs to completion.
- Given the program source, then it contains no call to any authorisation utility
  (no SGM580, no GETUSR, no other auth program) -- verified across all 72 lines.
- Given a user without object authority, then the call fails at the IBM i level and no
  listing is produced (behaviour of the platform, not of the program).
- Note: the signed-on user id is read from job information at start-up but is not
  referenced by any visible operation, so no in-program user filtering exists.

Business Rules Covered: BR-011, BR-009, BR-010

Notes for Business Owners: Because the program performs no authority check of its own,
any profile that can call it can print the whole examination master. Object authority
on SXM506 and the four files is the only gate.

## Epic 2: Examination Master Reporting

### US-001 | Print the complete examination master listing on demand

**As a** school administration user
**I want** to print a listing of every examination on the examination master
**So that** I have an up-to-date hard copy of the examination register

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given the module is called, when it runs, then it writes a report header, one detail
  line per examination master record, and one report footer to printer file SXM506RPO.
- Given the program takes no parameters and shows no screen, then every run lists the
  whole examination master in physical file order; no record can be selected out.
- Given end of file on the examination master, then the loop ends, the footer is
  written, and the program ends.
- Given the program runs, then no database file is updated -- the module is strictly
  read-only with printer output.

Business Rules Covered: BR-001, BR-002, BR-007

Notes for Business Owners: The printed columns themselves cannot be documented from the
staged source because the printer file (PRTF) definition is not staged: Unable to
determine from source code.

### US-002 | See update information on each listed examination

**As a** school administration user
**I want** each listed examination to show the name and date of its last update
**So that** I can tell how current each examination record is

Priority: P2 | Confidence: Medium

Acceptance Criteria:

- Given an examination record with an update date, when the detail line is produced,
  then the date is converted from year-month-day form to day-month-year form by the
  shared conversion utility and carried into the printed detail data.
- Given the user id stored on the examination record, when the school user file is
  looked up on that id, then -- as coded -- the update-name field is set to blanks when
  the lookup succeeds, and takes the record-area school name when the lookup fails.
- Given this inverted behaviour, then whether the printed update-name column is correct
  or systematically wrong cannot be decided from the source alone: Unable to determine
  from source code. The anomaly is flagged for business review.

Business Rules Covered: BR-004, BR-005

Notes for Business Owners: This is the top defect candidate found in the source. A live
spool comparison against the expected output is recommended before any change.

### US-003 | Keep long listings readable with repeated page headers

**As a** school administration user reading a printed listing
**I want** every page of a long listing to carry the report header
**So that** each sheet is self-identifying

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given the line counter exceeds 50 detail lines since the last header, when the next
  detail line is due, then a fresh report header is written and the counter resets.
- Given a listing of 50 or fewer records, then exactly one header and one footer are
  printed.
- Given the last partial page holds exactly 51 lines, then one redundant header is
  printed immediately before the footer (edge-case defect in the final overflow check);
  this is documented, not corrected, in this specification.

Business Rules Covered: BR-003, BR-007

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Update-name inversion | The name/blank assignment on the school user lookup appears inverted; the printed update-name column may be systematically wrong. Unable to determine from source code whether defect or intentional. | US-002 |
| Printer layout unknown | The PRTF member for SXM506RPO is not staged; printed columns, header and footer text are undocumented. | US-001 |
| No in-program security | No authorisation call exists in the program; access rests on menu and object authority only. | US-004 |
| Dead lookups | The course base chain, the system control record read, the system date fetch, and the user id read have no visible effect on output. | US-001, US-004 |
| Redundant header edge case | Exactly 51 lines on the last partial page prints one extra header before the footer. | US-003 |
| File layouts unknown | Definitions of SGMEXM, SCHUSR, SGMBSE, MENUCTL are not staged; field meanings are inferred from usage only. | US-001, US-002 |

## Considerations for Modernisation

1. Replace the parameter-less single-pass print with a configurable query/report so
   users can filter by school, exam type, or update-date range (today every run prints
   everything).
2. Resolve the update-name branch inversion (US-002) against live output before any
   migration; the fix is a two-line branch swap once confirmed.
3. Wire or remove the dead reads (system date, user id, system control record, course
   base chain) so the modernised report states exactly what it shows.
4. Move the hard-coded 50-line header threshold to report configuration.
5. Add spool completion feedback; the current program gives the operator no confirmation
   that the listing printed.
6. Consider adding an optional in-program authority check if the module is ever exposed
   beyond the controlled menu.

---

*End of SXM506 User Stories -- Business View v2.0, module S719.*
*Sources: 01_SOURCE_FILE\SXM506_Examination_Master_Listing\ (SXM506.rpg, 72 lines).*

## 9A. Embedded ERD (Business View)

# Examination Master Listing
## Entity Relationship Diagram (Business View)

> **Module:** Examination Master Listing (SXM506; no CLP -- menu calls the RPG directly)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXM, SCHUSR, SGMBSE, MENUCTL; printer file SXM506RPO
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

The program reads four database files and writes one printer file. The examination
master is the central entity: it is read sequentially, record by record, and each
record produces one detail line of the listing. Two reference lookups hang off each
examination record -- the school user (for the update name, via the record's user id)
and the course base (via the record's base number with zeroed sub-parts). The system
control file is read once at start-up; its record is not visibly used.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master | SGMEXM | SCSRC | -- (sequential read; key fields not provable from usage) | Central -- source of every detail line; supplies user id, update date, base number |
| School User | SCHUSR | SCSRC | User id (inferred -- chain factor is the examination's user id) | Update-name source; lookup result used with apparently inverted branches (see BR-004) |
| Course Base | SGMBSE | SCSRC | Base number + sub-base + category + sub-category (key list, inferred) | Reference lookup; result not visibly used and miss indicator never tested |
| System Control | MENUCTL | CTLSRC | Chain key 1 (literal) | Read once at start-up; record not visibly used -- probable template residue |
| Examination Master Listing report | SXM506RPO (printer) | -- | -- | Output -- header, detail, footer record writes; PRTF definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Examination Master with School User, Course Base, and Report Output

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamUserid
        date ExamUpdateDateYMD
        numeric BaseNumber
    }
    SCHOOL_USER {
        string Userid PK
        string SchoolName
    }
    COURSE_BASE {
        numeric BaseNumber PK
        numeric SubBase PK
        numeric Category PK
        numeric SubCategory PK
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_MASTER_LISTING_REPORT {
        string HeaderLines
        string DetailLines
        string FooterLines
    }
    EXAM_MASTER }o--|| SCHOOL_USER : "user id resolves to school user"
    EXAM_MASTER }o--|| COURSE_BASE : "base number with zeroed sub-parts resolves to base"
    EXAM_MASTER ||--o{ EXAM_MASTER_LISTING_REPORT : "each record prints one detail line"
    SYSTEM_CONTROL ||--o{ EXAM_MASTER_LISTING_REPORT : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SXM506;
> their join keys are inferred from RPG chain/read usage because the file definitions
> and the printer file definition are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Examination Master (SGMEXM)

**Purpose:** Register of examinations. Read sequentially (whole file, from the first
record to end of file); every record produces one printed detail line. No record is
filtered.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from
> SXM506.rpg usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam User Id | SXMUID | Character (inferred) | -- | Chain factor to the school user file for the update-name lookup |
| Exam Update Date | SXMUDT | Numeric 8,0 (inferred, YMD) | -- | Converted to DMY by DAT507 for printing |
| Base Number | SGBNUM | Numeric (inferred) | -- | First part of the course base key list |
| (other fields) | -- | -- | -- | Unable to determine from source code -- the detail line content lives in the unstaged printer file |

### 3.2 School User (SCHUSR)

**Purpose:** Register of school users. Looked up per examination record by the user id
stored on the examination record, to supply the update name.

> **Gap:** the SCHUSR file source is not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key, inferred) | Character (inferred) | PK (inferred) | Matched against the examination record's user id |
| School Name | SCHNAM | Character (inferred) | -- | As coded: moved into the update-name field only when the lookup FAILS (stale/blank area); the lookup-hit branch blanks the update name -- apparently inverted, see BR-004 |

### 3.3 Course Base (SGMBSE)

**Purpose:** Base master. Looked up per examination record with a four-part key built
from the examination's base number and three zeroed parts. The lookup result is not
visibly used and the found indicator is never tested.

> **Gap:** the SGMBSE file source is not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | SGBNUM | Numeric (inferred) | Key part 1 | Taken from the current examination record |
| Sub Base | SUBBSE | Numeric 3,0 (provable -- zeroed by the program) | Key part 2 | Forced to zero |
| Category | CAT | Numeric 3,0 (provable -- zeroed by the program) | Key part 3 | Forced to zero |
| Sub Category | SUBCAT | Numeric 3,0 (provable -- zeroed by the program) | Key part 4 | Forced to zero |

### 3.4 System Control (MENUCTL)

**Purpose:** Shared control file. Opened, chained on key value 1, and closed during
initialisation. The found indicator is never tested and no field of the record is
moved by any visible operation. Sibling interactive programs use this file for screen
header/footer text; here the read appears to be template residue.
Source: shared control file, Available (CTLSRC). Full field usage in this module:
Unable to determine from source code.

### 3.5 Examination Master Listing Report (SXM506RPO, printer)

**Purpose:** Spooled output of the listing. The program declares the file as an
externally described printer file and writes three record types: a header (at start
and on every overflow), one detail line per examination record, and a single footer at
end of run. The PRTF member is not staged, so the record format names, column layout,
and the program fields feeding each column: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Master | School User | SGMEXM -> SCHUSR | Many-to-one, read-only | Confirmed (usage) | Chain on the examination's user id. As coded, the name is taken on a MISS (stale/blank area) and blanked on a HIT -- apparently inverted; intent: Unable to determine from source code. |
| R-002 | Examination Master | Course Base | SGMEXM -> SGMBSE | Many-to-one, read-only | Confirmed (usage) | Chain on base number + zeroed sub-base/category/sub-category. Result not visibly used; miss indicator never tested. |
| R-003 | Examination Master | Examination Master Listing Report | (sequential read) -> SXM506RPO | One-to-many control flow | Confirmed | Each examination record read produces one detail line between header and footer. |
| R-004 | System Control | Examination Master Listing Report | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Whole-file listing | No selection, no parameters, no screen: every run prints every examination record in physical order. |
| Update-name inversion | The found/not-found branches of the school user lookup appear swapped relative to the obvious intent (see R-001). Flagged as the top defect candidate. |
| Dead lookups | The course base chain, the system control read, the DATE10 system-date fetch, and the signed-on user id read have no visible effect on the output. |
| Pagination | Manual header re-issue at a line counter above 50; the final overflow check can print one redundant header before the footer when the last partial page holds exactly 51 lines. |
| Read-only | No database file is written; the only output is the spooled listing. |
| No batch submission | The program prints inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXM, SCHUSR, SGMBSE, MENUCTL layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| Printer file not staged | SXM506RPO PRTF member absent; printed layout undocumented. | Report fidelity requires live spool comparison |
| Update-name inversion unresolved | R-001 branches appear swapped; intent not provable from source. | Possible systematic data-quality defect in the printed name column |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |
| Entry CLP not staged | No CLP member in the module folder; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Examination Master, School User, Course Base, System Control, report output (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM506 (module S719) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM506 ERD -- Business View v2.0, module S719.*

## 10. Validation Rules

None. The program takes no user input and defines no validations; no message is ever
sent to the operator. Failed lookups (school user, course base) are silent: the
found-indicators are either untested (course base) or drive the inverted name
assignment (school user). End of file ends the run normally.

## 11. Business Objects

| Object | Kind | Role |
|---|---|---|
| Examination record | SGMEXM record | The listed business object -- one per detail line |
| Update name | Work field fed by SCHUSR lookup | Printed attribution (as coded, apparently inverted) |
| Update date | SXMUDT converted via DAT507 | Printed currency information (YMD to DMY) |
| Report line counter | Work field | Pagination state (threshold 50) |
| Signed-on user id | SDS positions 254-263 | Read but not visibly used |
| System date with century | DATE10 output | Fetched but not visibly used |

## 12. Database Analysis

### 12.1 Examination Master (SGMEXM)

Keyed file read sequentially in full. Fields provable from usage: user id (SXMUID),
update date (SXMUDT, YMD, numeric 8), base number (SGBNUM). All other fields:
Unable to determine from source code (file definition not staged).

### 12.2 School User (SCHUSR)

Keyed file, chained per examination record on the examination's user id. Field
provable from usage: school name (SCHNAM). Key field name: inferred (chain factor is
the user id). Full layout: Unable to determine from source code.

### 12.3 Course Base (SGMBSE)

Keyed file, chained per examination record on a four-part key list: base number (from
the examination record) + sub-base 0 + category 0 + sub-category 0 (the three zeroed
parts are provable -- the program forces them to zero). The chained record is not
visibly used. Full layout: Unable to determine from source code.

### 12.4 System Control (MENUCTL)

Opened, chained on key value 1, closed during initialisation. No field is visibly
used; the found indicator is never tested. Probable template residue from interactive
sibling programs. Shared control file, Available (CTLSRC).

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamUserid
        date ExamUpdateDateYMD
        numeric BaseNumber
    }
    SCHOOL_USER {
        string Userid PK
        string SchoolName
    }
    COURSE_BASE {
        numeric BaseNumber PK
        numeric SubBase PK
        numeric Category PK
        numeric SubCategory PK
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_MASTER_LISTING_REPORT {
        string HeaderLines
        string DetailLines
        string FooterLines
    }
    EXAM_MASTER }o--|| SCHOOL_USER : "user id resolves to school user"
    EXAM_MASTER }o--|| COURSE_BASE : "base number with zeroed sub-parts resolves to base"
    EXAM_MASTER ||--o{ EXAM_MASTER_LISTING_REPORT : "each record prints one detail line"
    SYSTEM_CONTROL ||--o{ EXAM_MASTER_LISTING_REPORT : "read at start-up, record not visibly used"
```

## 13. Data Flow

| Step | From | To | Data | Purpose |
|---|---|---|---|---|
| 1 | SDS (job info) | User-id field | Signed-on user id, positions 254-263 | Read; not visibly used |
| 2 | DATE10 | System date field | Current date with century | Fetched; not visibly used |
| 3 | SGMEXM record | Work fields | User id, update date (YMD), base number | Per-record enrichment inputs |
| 4 | SCHUSR record | Update-name field | School name (on miss) / blanks (on hit) | Apparently inverted assignment |
| 5 | DAT507 | Print date field | Update date converted YMD to DMY | Printed detail data |
| 6 | SGMBSE chain | (none visible) | Base record | No observable effect |
| 7 | Work fields | SXM506RPO | Header/detail/footer records | Spooled listing |

## 14. User Interface Analysis

No user interface. No display file is staged or declared; the program has no
screen, no operator input, and no command keys. The operator experience is: select the
menu option, and the listing spools to printer file SXM506RPO. The green-screen title
remark is not applicable (no screen): Unable to determine from source code beyond the
absence of any DSPF.

## 15. Reports

| Attribute | Value |
|---|---|
| Report | Examination Master Listing (whole-file examination register) |
| Output device | Printer file SXM506RPO (externally described; PRTF not staged) |
| Structure | Header (start + every overflow above 50 lines) / one detail line per examination record / single footer |
| Selection criteria | None -- every record, physical file order |
| Sort order | Physical file order (sequential read) |
| Content | Columns not provable from staged source: Unable to determine from source code. Provable per-record data: update name (apparently inverted assignment), update date converted to DMY |
| Batch | None -- prints inside the calling job; no SBMJOB, no job queue, no batch engine |

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Call site | Parameters | Purpose | Availability |
|---|---|---|---|---|
| DATE10 | INIT subroutine | System date field (8,0), "With Century" | Current system date with century | Available (CTLSRC) |
| DAT507 | PRTDTA subroutine | Update date in (YMD), 'YMD', 'DMY', converted date out | Date format conversion | Available (CTLSRC) |

No other calls exist in the staged source. In particular: no authorisation call
(SGM580/GETUSR or otherwise), no menu utility call, no batch submission.

### 16.2 Display Files

None. No DSPF is staged or declared.

## 17. Error Handling

None. The program contains no message identifiers, no error table, no diagnostics, and
no operator-visible feedback. The school-user and course-base chain indicators are
never used for error handling (indicator 99 untested; indicator 89 drives the inverted
name branches). End of file terminates the run normally. A printer error at open/write
time would surface only as an IBM i job-level error -- no program-level handling
exists.

## 18. Security

No CLP wrapper is staged; the menu calls SXM506 directly (module rule 10.4). No
SGM580/GETUSR auth call exists in the staged entry point; authorisation is enforced by
the calling menu and IBM i object authority on the program and the files it reads
(SGMEXM, SCHUSR, SGMBSE, MENUCTL, SXM506RPO). The signed-on user id is read from job
information but not visibly used, so no in-program user filtering or logging exists.
Risk: any profile able to call the program can print the entire examination master.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu option S719 Examination Master Listing] --> SXM506[SXM506 report program]
    SXM506 --> DATE10[DATE10 system date utility]
    SXM506 --> DAT507[DAT507 date conversion utility]
```

| Level | Program | Kind | Note |
|---|---|---|---|
| 0 | SXM506 | RPG (OPM) | Called directly by the menu; no CLP |
| 1 | DATE10 | Shared utility | Available (CTLSRC) |
| 1 | DAT507 | Shared utility | Available (CTLSRC) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Menu option S719] --> SXM506[SXM506 report program]
    SXM506 --> U1[DATE10 utility]
    SXM506 --> U2[DAT507 utility]
    SXM506 --> F1[File SGMEXM examination master]
    SXM506 --> F2[File SCHUSR school user]
    SXM506 --> F3[File SGMBSE course base]
    SXM506 --> F4[File MENUCTL system control]
    SXM506 --> P1[Printer file SXM506RPO]
```

## 21. Logical Architecture

Presentation layer: none (screenless program). Application layer: single RPG program
with three subroutines. Data layer: four read-only database files. Output layer: one
externally described printer file. Integration layer: two shared date utilities called
by name. The module is fully self-contained; nothing else in the system depends on its
output except human readers of the spool.

## 22. Diagram Index

| Figure | Title | Location | Status |
|---|---|---|---|
| fig1 | Process Flow | Section 5.2; embedded BR Wiki section 5; embedded User Stories (reference) | source in this doc; image to be rendered separately |
| fig2 | Component Dependency | Section 20 | source in this doc; image to be rendered separately |
| fig3 | Call Hierarchy | Section 19 | source in this doc; image to be rendered separately |
| fig4 | ERD | Sections 9A and 12.5; standalone ERD doc | source in this doc; image to be rendered separately |

## 23. Technical Observations

### 23.1 Code Complexity

Low. 72 lines, three subroutines, one loop, two external calls, zero branches beyond
the loop-exit test, the apparently-inverted name assignment, and the overflow test.

### 23.2 Notable Patterns

- Manual pagination via a line counter (threshold 50) instead of the platform overflow
  indicator: overflow indicator 35 is reset off at start-up but never referenced
  again -- the OVRFLW subroutine implements pagination manually. The SETOF 35 is
  therefore vestigial.
- Work fields (NUM, LINENO, UPDNAM, UPDDTD, UPDDTE, SCDATE, INDATE, INFORM, OTFORM)
  have no D-specifications in the source; they must be supplied by the externally
  described files (most plausibly the printer file record formats). Without the PRTF,
  the exact field origins: Unable to determine from source code.
- The NUM field is zeroed at start-up but never incremented or referenced again in
  the visible logic -- dead initialisation.

### 23.3 Missing Documentation

- Printer file SXM506RPO definition (PRTF) not staged: report layout, record format
  names, and field mapping are undocumented.
- Physical file definitions (SGMEXM, SCHUSR, SGMBSE, MENUCTL) not staged: record
  layouts inferred from usage only.
- Calling menu definition not staged: option number and call parameters unknown.
- No CLP: the entry point is the bare RPG program.

### 23.4 Commented-out / removed code

Column-7 compliance (preflight-measured, re-verified at build time): 72 lines total;
13 lines are comments (column 7 = '*'); 0 lines carry a column-7 dash (no commented-out
code). All 13 comment lines are banner/decoration or blank comment lines (the H/F/I/C
section banners and empty C-comment spacers). No removed logic is preserved anywhere in
the source. Change markers in columns 1-6 were checked: none exist on otherwise-blank
column-7 lines, so no active code was mistaken for a comment and no comment was
mistaken for active code.

### 23.5 Defect candidates (for business review)

1. Update-name branch inversion (BR-004 / R-001): the school-user lookup sets the
   update name to blanks on a HIT and takes the record-area school name on a MISS --
   the inverse of the apparent intent. Unable to determine from source code whether
   defect or intentional.
2. Redundant header edge case (BR-007): when the last partial page holds exactly 51
   lines, the final overflow check writes one extra header immediately before the
   footer.
3. Dead reads: course base chain result, system control record, DATE10 system date,
   and signed-on user id have no visible effect on output (BR-006, BR-008, BR-009,
   BR-010).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SGMEXM | Examination master -- sequential read, whole file | Definition not staged in project; fields inferred from usage |
| SCHUSR | School user -- chain by examination user id | Definition not staged; fields inferred from usage |
| SGMBSE | Course base -- chain by base number + zeroed sub-parts | Definition not staged; fields inferred from usage |
| MENUCTL | System control -- chain key 1 at start-up | Shared control file; program MENUCTL Available (CTLSRC); file definition not staged |

### A.2 Programs

| Program | Kind | Availability |
|---|---|---|
| SXM506 | RPG report program (this module) | Available (staged in 01_SOURCE_FILE) |
| DATE10 | Shared date utility | Available (CTLSRC) |
| DAT507 | Shared date conversion utility | Available (CTLSRC) |
| SXM506CL (hypothetical CLP wrapper) | -- | Not found -- no CLP staged; menu calls SXM506 directly (rule 10.4) |
| SGM580 / GETUSR (auth) | -- | Not called by this module; no auth call exists in the staged entry point |

### A.3 Display Files

| File | Availability |
|---|---|
| (none) | No DSPF staged or declared |

### A.4 Printer Files

| File | Availability |
|---|---|
| SXM506RPO | Declared in SXM506.rpg as an externally described printer file; PRTF member NOT FOUND in staging -- layout: Unable to determine from source code. |

### A.5 Summary

2 external program calls (both date utilities, both Available (CTLSRC)); 4 database
files read; 1 printer file written; 0 display files; 0 batch submissions; 0 auth
calls. Not found: SXM506RPO PRTF definition; SXM506CL (does not exist by design --
no-CLP module).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM506.rpg | 72 | 01_SOURCE_FILE\SXM506_Examination_Master_Listing\SXM506.rpg |

Full text in staged source folder. Column-7 ground truth: 72 lines, 13 comment lines
(column 7 = '*'), 0 dashed lines.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 standard; md-only build per S601-S765 instructions (rule 10.4 no-CLP auth documentation, rule 10.5 missing-source handling); FS embeds BR (section 8), US (section 9), full ERD (section 9A) |

## Appendix D: Program Call Matrix

### SXM506.rpg (only staged source file)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century at initialisation | Available (CTLSRC) -- shared utility |
| DAT507 | Convert examination update date YMD to DMY | Available (CTLSRC) -- shared utility |

No CLP calls, no batch submissions, no other program calls exist in the staged source.

---

*End of SXM506 Complete Functional Specification -- Business View v2.0, module S719.*