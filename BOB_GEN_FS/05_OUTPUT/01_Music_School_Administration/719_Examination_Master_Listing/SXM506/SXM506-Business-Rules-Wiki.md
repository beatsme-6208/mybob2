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