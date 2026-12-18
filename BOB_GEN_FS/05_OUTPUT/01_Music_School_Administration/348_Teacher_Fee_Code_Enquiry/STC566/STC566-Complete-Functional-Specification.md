# STC566 -- Teacher Fee Code Enquiry
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.6 of this document (also STC566-ERD.md) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

Teacher Fee Code Enquiry (STC566) lists the fee code (commission arrangement) records
of a single teacher: course, fee type, commission code, commission rate, special
allowance, surcharge, effective and end dates. Fee codes are filtered Active/Inactive
from their dates, with future effective dates explicitly hidden from the Active list
(2005 change). Selecting a row opens a detail panel with the course description, fee
type description, and created/updated user names and dates, plus a commission search
command key. The module is read-only and can run in menu mode (teacher selectable) or
caller mode from the teacher detail program STC565 (teacher locked).

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged path |
|---|---|---|---|
| STC566.RPG | RPG/400 (OPM) | 374 | 01_SOURCE_FILE/STC566_Teacher_Fee_Code_Enquiry/ |
| STC566CL.CLP | CL | 33 | same folder |
| STC566FM.DSPF | DDS display file | ~150 | same folder |

### 1.2 Scope

In scope: the CLP, the RPG program and its screens, all called programs and files
documented for interface and availability. Out of scope: the internal logic of STC501,
SST508, STC506 and STC565 beyond their call interfaces, and the menu definition (not
staged).

## 2. Program Overview

### 2.1 STC566CL -- CL Controller

- Declares the teacher number (5 digits, value 0) and the mode flag (1 char, value
  blank).
- Retrieves the signed-on user profile (RTVUSRPRF).
- Calls SGM580 with type 'SCH', minimum level 1, program name 'STC566'; on a non-OK
  cancel code, ends the job.
- Calls STC566 with the teacher number (0) and the blank mode flag.

### 2.2 STC566 -- Enquiry RPG

Entry parameters: teacher number (50) and mode flag (1).

Responsibilities:

- Determine the mode: flag 'I' (called by STC565) locks the teacher number; blank
  (menu) allows teacher changes (BR-003).
- Read MENUCTL record 1 at start-up.
- Obtain the current day via DAT508 (the former DATE10 call is commented out) plus
  DAT507 into an 8-digit YMD working date.
- Load the default record status from the business table (SZSTSF).
- Define the search key (teacher, course, fee type, effective date) and the business
  table key.
- Run the search loop (NEWOPT): validate the teacher and status, load the list
  (LDSFLE), route command keys, process X selection into the detail panel (SCRN4), and
  handle the commission search from the detail.

Subroutines: NEWOPT (validate teacher name, SETLL and load the list), LDSFLE (load the
list rows with status and commission enrichment), INIT (zero the row working fields),
INTDTL (zero the detail working fields).

### 2.3 STC566FM -- Display File

- SCRN2: paging subfile (13 rows / 12 per page) with the select column and the list
  fields (course, fee type, commission code, rate, special allowance, surcharge,
  effective date, end date).
- SCRN1: control panel -- teacher number, teacher name, record status, command key
  labels (Cmd 01, Cmd 02 teacher search, roll key), message line.
- SCRN3: control panel used at start-up.
- SCRN4: detail panel ("Teacher Fee Code Details Enquiry") -- course description, fee
  type description, commission code, created date/name, updated date/name, Cmd 01
  (return to list) and Cmd 02 (commission search).

## 3. Functional Specification

### 3.1 STC566CL -- User Authentication and Program Launch

The controller authenticates the school user (BR-001) and calls the module with a
zeroed teacher number and the blank mode flag.

### 3.2 STC566 -- Initialisation

1. The mode flag is evaluated: 'I' locks the teacher (caller mode); otherwise the
   teacher is editable (BR-003).
2. The entered teacher number is copied to the working teacher field; the page size is
   set to 12.
3. MENUCTL record 1 is chained and the file closed.
4. The current day is obtained via DAT508 (century inclusive) and converted to an
   8-digit YMD working date by DAT507 (the former DATE10 call is commented out).
5. The default record status is loaded from the business table (BR-010).
6. NEWOPT loads the first list.

### 3.3 STC566 -- List Loading (NEWOPT / LDSFLE)

NEWOPT chains the teacher master for the entered teacher number (error 2 on miss) and
derives the teacher name through the name-formatting utility; then it positions the fee
code file at the teacher number and calls LDSFLE.

LDSFLE reads the fee code file sequentially for the teacher:

1. Status filter (BR-004 / BR-005):
   - Active: skip rows where (end date greater than zero and end date before today) OR
     (effective date after today). The future-effective-date exclusion is the 050914
     change; the former end-date-only test is commented out.
   - Inactive: skip rows where the end date is zero or after today.
2. Row enrichment: course name and description from the course master; commission rate,
   special allowance and surcharge from the commission table keyed by commission code
   (zeros when the code does not resolve); effective and end dates converted to
   DD/MM/YY display form (BR-006).
3. The row is written to the subfile with a blank select position.

### 3.4 STC566 -- Search Screen Command Keys

- **Cmd 01 (Return):** ends the module.
- **Cmd 02:** opens the teacher number search (STC501) seeded with the current teacher
  field. In menu mode a found teacher is written back and the list re-loaded; in caller
  mode the teacher field is not changed (BR-003).
- **Roll key:** re-invokes the list loader from the saved position.

### 3.5 STC566 -- Selection and Detail Panel

When the subfile is not empty, its records are re-read:

- A select mark other than X is cleared and the module returns to the search screen
  (BR-009).
- An X mark is cleared and the detail panel is prepared: the selected row's full key is
  re-chained to the fee code file; the course description is fetched from the course
  master; the created and updated dates are converted to display form; the fee type
  description is fetched from the fee type business table (partition SGUTYP); the
  created-by and updated-by user names are resolved from the school user file (blank on
  miss) (BR-007). The detail panel (SCRN4) is displayed.

On the detail panel:

- **Cmd 01:** returns to the list.
- **Cmd 02:** opens the commission search (STC506) seeded with the fee code's
  commission code; on return, the detail panel is redisplayed (BR-008).

After the selection loop completes, control reaches the program end (SETON LR, RETRN),
returning to the caller; the statement that would have continued the list cycle after
the loop (marked 14067) is commented out, implementing the 2017 change "Exit by enter
if call by Enq program" (see 23.4).

## 4. Logical Application Structure

- Controller (CLP): authentication and parameter hand-off only.
- Enquiry program (RPG): one search screen plus one detail panel; subroutines isolate
  list loading, row initialisation and detail initialisation.
- The module is read-only; all files are opened for read.
- Transient state: the working teacher, the search key, the subfile cursor and the
  detail working fields.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the user and launches the module with a zeroed teacher and
the blank flag (menu mode). Initialisation reads the menu control, obtains the current
day, and loads the default status. NEWOPT validates the teacher, derives the teacher
name, positions the fee code file at the teacher and loads the list. The user can change
the teacher (Cmd 02, menu mode only), re-load (change on screen), re-invoke the loader
(roll key), or mark a row. An X mark opens the detail panel with course, fee type and
audit information; from the detail the user can return (Cmd 01) or open the commission
search (Cmd 02). Any other select mark is cleared. Cmd 01 on the search screen ends the
module; after the selection loop the program also ends, returning control to the caller
in caller mode.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP or teacher detail program launches with teacher and mode flag] --> B[Initialise: system date, default status, teacher locked in caller mode]
    B --> C[Validate teacher number and status, load list of fee codes]
    C --> D[Display list: course, fee type, commission, rate, allowance, surcharge, dates]
    D --> E{User action}
    E -->|Cmd 01 Return| Z[End module]
    E -->|Cmd 02| F[Teacher search aid, locked in caller mode] --> C
    E -->|Roll key| G[Re-run list loader] --> D
    E -->|Mark row with X| H[Open detail: course description, fee type, created/updated by and date]
    H --> I{Detail action}
    I -->|Cmd 01| D
    I -->|Cmd 02| J[Commission search] --> H
    E -->|Mark row with other key| K[Clear mark, return to list] --> D
```

## 6. Decision Logic

### 6.1 Operating Mode

| Mode flag | Mode | Teacher number | Exit behaviour |
|---|---|---|---|
| 'I' | Caller (STC565) | Locked (Cmd 02 does not change it) | Program ends after the selection cycle, returning to the caller |
| blank | Menu (STC566CL) | Editable via Cmd 02 | Ends on Cmd 01 or after the selection cycle |

### 6.2 Record Inclusion per Status

| Status | Include when | Exclude when |
|---|---|---|
| Active | End date 0 or after today, and effective date not after today | (End date non-zero and before today) OR (effective date after today) |
| Inactive | End date non-zero and on or before today | End date 0 or after today |

### 6.3 Commission Enrichment

| Commission code lookup | List figures |
|---|---|
| Found in commission table | Rate, special allowance, surcharge from the table |
| Not found | Zero, zero, zero |

### 6.4 Selection Outcome

| Select value | Effect |
|---|---|
| X | Detail panel opens for the row |
| other mark | Mark cleared, return to search screen |
| blank | Row remains on the list |

## 7. State Transitions

- Initial state: search screen with the list loaded for the entered teacher (or empty
  when the teacher is zero).
- After Cmd 02 (menu mode) finds a teacher: new teacher, list re-loaded.
- After X selection: detail panel state; Cmd 01 returns to the list state; Cmd 02
  returns to the detail state after the commission search.
- After the selection loop completes: terminal -- program returns (menu mode or caller).
- No persisted state; nothing is written.

## 8. Business Rules

(Embedded from STC566-Business-Rules-Wiki.md, section 4.)

- **BR-001: Access requires school-user authorisation at minimum level 1.** The
  controller authenticates through SGM580 (SCH, level 1, program STC566); on failure the
  job ends before any screen.
- **BR-002: The list is scoped to one teacher.** The search always runs for a single
  teacher number, which must exist in the teacher master.
- **BR-003: Two operating modes -- menu and caller.** The menu controller passes a blank
  flag and zeroed teacher; STC565 passes flag 'I' and a teacher number. In caller mode
  the teacher is locked and the program ends when control returns from detail handling.
- **BR-004: Active fee codes exclude future effective dates.** Active rows must not be
  ended and must not be effective in the future (2005 change to prevent applying a
  not-yet-effective fee code).
- **BR-005: Inactive fee codes must be ended.** Inactive rows must have an end date on
  or before today; rows with no end date are never Inactive.
- **BR-006: The list shows the commercial terms of each fee code.** Course name, fee
  type, commission code, rate, special allowance, surcharge, effective and end dates;
  commission figures zero when the code does not resolve.
- **BR-007: The detail panel shows descriptions and audit information.** Course
  description, fee type description, commission code, created date/name, updated
  date/name; unresolved user numbers show blank names.
- **BR-008: Commission search from the detail panel.** Detail Cmd 02 opens the
  commission search seeded with the fee code's commission code; the detail panel is
  redisplayed on return.
- **BR-009: Selecting a different row replaces the detail selection.** A non-X select
  mark is cleared and the module returns to the search screen without opening a detail.
- **BR-010: Record status defaults from the system setting.** The status defaults to the
  business table value (SZSTSF).
- **BR-011: The list is fully loaded per search.** All matching fee codes of the teacher
  are loaded per search (12 rows per page, 13-row buffer); the roll key re-invokes the
  loader.

## 9. User Stories

(Embedded from STC566-User-Stories.md.)

**US-001 -- Access the enquiry as an authorised school user.** As a school
administration user I want to open the enquiry only after my user authority is checked,
so that only authorised users can see teacher commission data. Acceptance: authorised
user (school level 1+ for STC566) sees the "Teacher Fee Code Enquiry" screen;
unauthorised user's job ends before any screen; the status field defaults from the
business table.

**US-002 -- List the fee codes for a teacher.** As a school administration user I want
to enter a valid teacher number and list the teacher's fee codes, so that I can see the
commission arrangements that apply to that teacher. Acceptance: a valid teacher lists
all of that teacher's fee code rows with the teacher name; an invalid teacher shows
error 2; each row shows select, course name, fee type, commission code, rate, special
allowance, surcharge, effective date and end date (DD/MM/YYYY); unresolvable
commission codes show zero figures.

**US-003 -- Choose the teacher via the search aid or by typing.** As a school
administration user I want to open the teacher number search aid (or type the number
directly), so that I can pick a valid teacher number without typing it from memory.
Acceptance: Cmd 02 fills the teacher field and re-loads the list when a teacher is
found; a failed aid leaves the field unchanged; in caller mode Cmd 02 does not change
the teacher.

**US-004 -- Filter the list to Active or Inactive fee codes.** As a school
administration user I want to choose Active, Inactive or All in the status field, so
that I can see currently effective or ended fee codes without accidentally applying a
future fee code. Acceptance: blank/default uses the business table default; Active
excludes ended rows and future-effective rows; Inactive shows only ended rows with an
end date on or before today; an invalid status shows error 1.

**US-005 -- Page through the fee code list.** As a school administration user I want to
review the full list of a teacher's fee codes, so that I can find the specific
course/fee type arrangement I need. Acceptance: 12 rows per page (13-row buffer); the
roll key re-invokes the loader; all matching rows are loaded per search.

**US-006 -- Review a fee code in detail.** As a school administration user I want to
mark a fee code row with X and view its detail panel, so that I can see the course
description, fee type description, and who created and updated the fee code and when.
Acceptance: X + Enter opens the detail panel with course description, fee type
description, commission code, created date/name and updated date/name; unresolved user
names are blank; detail Cmd 01 returns to the list; a non-X mark is cleared without
opening the detail.

**US-007 -- Search the commission from the detail panel.** As a school administration
user I want to open the commission search from the detail panel using command key 02,
so that I can look up the commission arrangement referenced by the fee code.
Acceptance: detail Cmd 02 opens the commission search pre-filled with the commission
code; the detail panel is redisplayed on return; note STC506 is not found in staging.

## 10. Validation Rules

| Rule | Condition | Error |
|---|---|---|
| V-01 | Status non-blank (after default substitution) and not a valid SZSTSF value | ERR 1 |
| V-02 | Teacher number not found in the teacher master | ERR 2 |

Blank status uses the default; the default marker is replaced before V-01 applies. A
zero teacher number is not an error; it yields an empty list.

## 11. Business Objects

- **Fee code search criterion set** -- the in-memory teacher number plus the status
  filter that defines one list.
- **Fee code list row** -- the display form of a fee code record: course name, fee
  type, commission code, rate, special allowance, surcharge, effective date, end date,
  select position.
- **Fee code detail view** -- the enriched detail: course description, fee type
  description, commission code, created date/name, updated date/name.

## 12. Database Analysis

### 12.1 STCTFE -- Teacher Fee Code File

Opened for read; positioned by SETLL/READE on teacher number (full key: teacher,
course, fee type, effective date). Fields used: course, fee type, commission code,
effective date, end date, created/updated user and dates. No writes.

### 12.2 STCMST -- Teacher Master File

Opened for read. Chained by teacher number for validation and the name (via SST508). No
writes.

### 12.3 SGMCCT -- Course Master File

Opened for read. Chained by course number for the list course name and the detail
course description. No writes.

### 12.4 STCCOM -- Commission Table File

Opened for read. Chained by commission code for the rate, special allowance and
surcharge. Not found in staging. No writes.

### 12.5 SCHUSR -- School User File

Opened for read. Chained by user number for the created-by and updated-by names. No
writes.

### 12.6 TBLFLD / MENUCTL -- Control Files

TBLFLD (logical TBLFLDL1): SZSTSF status default and validation (TBLF03/TBLF04); SGUTYP
fee type descriptions. MENUCTL: record 1 chained once at start-up. No writes to either.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_FEE_CODE }o--|| TEACHER_MASTER : "applies to teacher"
    TEACHER_FEE_CODE }o--|| COURSE_MASTER : "for course"
    TEACHER_FEE_CODE }o--o| COMMISSION_TABLE : "carries commission"
    TEACHER_FEE_CODE }o--o| SCHOOL_USER : "created by"
    TEACHER_FEE_CODE }o--o| SCHOOL_USER : "updated by"
    BUSINESS_TABLE ||--o{ TEACHER_FEE_CODE : "describes fee type of"
    MENU_CONTROL ||--|| TEACHER_FEE_CODE : "initialises enquiry for"

    TEACHER_FEE_CODE {
        string TeacherNumber PK
        string CourseNumber PK
        string FeeType PK
        date EffectiveDate PK
        date EndDate
        string CommissionCode
        string CreatedBy
        date CreatedDate
        string UpdatedBy
        date UpdatedDate
    }
    TEACHER_MASTER {
        string TeacherNumber PK
        string TeacherName
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseShortName
        string CourseDescription
    }
    COMMISSION_TABLE {
        string CommissionCode PK
        decimal CommissionRate
        decimal SpecialAllowance
        decimal Surcharge
    }
    SCHOOL_USER {
        string UserNumber PK
        string UserName
    }
    BUSINESS_TABLE {
        string PartitionName PK
        string Value PK
        string Description
    }
    MENU_CONTROL {
        string ControlNumber PK
    }
```

## 13. Data Flow

1. CLP: signed-on user profile in; SGM580 results out; teacher number 0 + blank flag
   into STC566. (Caller STC565 passes the teacher number + flag 'I'.)
2. STC566 initialisation: current day via DAT508/DAT507; default status from TBLFLD.
3. List: SETLL/READE STCTFE by teacher; rows filtered by status; enriched with course
   name (SGMCCT) and commission figures (STCCOM); dates converted (DAT507).
4. Detail: full-key chain STCTFE; course description (SGMCCT); fee type description
   (TBLFLD SGUTYP); user names (SCHUSR); dates converted.
5. Commission search (detail Cmd 02): commission code out to STC506.

## 14. User Interface Analysis

### 14.1 Search Screen (SCRN1 control panel + SCRN2 subfile)

- Title: "Teacher Fee Code Enquiry".
- Fields: teacher number, teacher name (derived, display), record status.
- Command key labels: Cmd 01 (Return), Cmd 02 (teacher search), roll key.
- Subfile: 12 rows; columns for select, course, fee type, commission code, rate,
  special allowance, surcharge, effective date and end date (display format).
- Message line for ERR 1-2.

### 14.2 Detail Panel (SCRN4)

- Title: "Teacher Fee Code Details Enquiry".
- Display fields: course description, fee type description, commission code, created
  date and created-by name, updated date and updated-by name.
- Command keys: Cmd 01 (return to list), Cmd 02 (commission search).

### 14.3 Start-up Panel (SCRN3)

Control panel written before each search screen display (key/control area).

## 15. Reports

This module produces no printed or spooled reports.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC566CL | School-user authority check | Available (CTLSRC) |
| DAT508 | STC566 | Current date with century (replaced DATE10) | Available |
| DAT507 | STC566 | Date format conversion | Available (CTLSRC) |
| STC501 | STC566 (Cmd 02) | Teacher number search | Available |
| SST508 | STC566 | Teacher name formatting | Available (SCSRC, staged as placeholder) |
| TBLF03 | STC566 | Business-table default lookup | Available (MMSRC) |
| TBLF04 | STC566 | Business-table value validation | Available (MMSRC) |
| STC506 | STC566 (SCRN4 Cmd 02) | Commission search | Not found |

### 16.2 Display Files

| File | Formats | Use |
|---|---|---|
| STC566FM | SCRN2 (subfile), SCRN1 (control), SCRN3, SCRN4 (detail) | Enquiry screens |

## 17. Error Handling

| Error | Text (as in source) | Handling |
|---|---|---|
| ERR 1 | Please enter valid status code. | Message line; search screen redisplayed |
| ERR 2 | Please enter valid teacher number. | Message line; search screen redisplayed |

A failed authentication in the CLP ends the job silently. Unresolved commission codes
and user numbers are handled by defaulting the figures to zero and the names to blank
(no error). No I/O error handling beyond normal RPG indicator use is present.

## 18. Security

- Authentication: SGM580 school-user check (SCH, level 1, program STC566) in the CLP.
- No additional per-record security checks.
- The module is read-only; no data creation, update or deletion.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CLP[STC566CL]
    STC565[STC565 teacher detail, Not found] --> RPG
    CLP --> SGM580[SGM580 authority check]
    CLP --> RPG[STC566]
    RPG --> STC501[STC501 teacher search]
    RPG --> SST508[SST508 name format]
    RPG --> TBLF03[TBLF03 table default]
    RPG --> TBLF04[TBLF04 table validate]
    RPG --> DAT508[DAT508 current date]
    RPG --> DAT507[DAT507 date convert]
    RPG --> STC506[STC506 commission search, Not found]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu / STC565 (Not found) | Launch |
| 1 | STC566CL | Authenticate, launch STC566 (menu mode) |
| 2 | STC566 | Enquiry and detail logic |
| 3 | SGM580, STC501, SST508, TBLF03, TBLF04, DAT508, DAT507, STC506 | Utilities, search aids |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Module
        CLP[STC566CL]
        RPG[STC566]
        FM[STC566FM]
    end
    CLP --> RPG
    RPG --- FM
    subgraph Utilities
        SGM580[SGM580]
        DAT508[DAT508]
        DAT507[DAT507]
        TBLF03[TBLF03]
        TBLF04[TBLF04]
    end
    subgraph SearchAids
        STC501[STC501]
        SST508[SST508]
        STC506[STC506]
    end
    subgraph Files
        STCTFE[STCTFE]
        STCMST[STCMST]
        SGMCCT[SGMCCT]
        STCCOM[STCCOM]
        SCHUSR[SCHUSR]
        TBLFLD[TBLFLD]
        MENUCTL[MENUCTL]
    end
    CLP --> SGM580
    RPG --> DAT508
    RPG --> DAT507
    RPG --> TBLF03
    RPG --> TBLF04
    RPG --> STC501
    RPG --> SST508
    RPG --> STC506
    RPG --> STCTFE
    RPG --> STCMST
    RPG --> SGMCCT
    RPG --> STCCOM
    RPG --> SCHUSR
    RPG --> TBLFLD
    RPG --> MENUCTL
```

## 21. Logical Architecture

Standard OPM screen application: a CL controller for authentication, an RPG program
bound to a DDS display file (list plus detail panel), and shared utilities for tables,
dates and search aids. The dual-mode entry (menu vs caller-locked) follows the same
pattern as STC556/STC571 in this batch. All data access is direct chained/keyed reads;
the module writes nothing.

## 22. Diagram Index

| Figure | Title | Sections | File |
|---|---|---|---|
| 1 | Process Flow | 5.2 (also BR wiki section 5) | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 12.7 (also STC566-ERD.md) | diagrams/fig4_erd.jpg |

All figures are supplied as mermaid blocks in this document; the .jpg renderings are to
be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- Low to moderate: single-teacher scoping keeps the search simple; the detail panel
  adds five chained lookups per selection.
- The list loader performs up to two chained lookups per row (course, commission).

### 23.2 Notable Patterns

- Change history in the header: 050914 hides fee codes effective in the future date
  (prevent wrong fee code use); 140617 exit by enter when called by the enquiry
  program.
- Dual-mode entry with a one-char flag (locked vs editable teacher).
- The commission enrichment silently defaults to zero on a miss; the audit names
  silently default to blank on a miss.
- The former end-date-only Active test remains in the source commented out, alongside
  the new future-date test.

### 23.3 Missing Documentation

- STC506 (commission search) and STC565 (teacher detail caller) are Not found in
  staging; their behaviour is documented from the call interface only.
- The commission physical file STCCOM is Not found in staging; its layout is inferred
  from the RPG usage.
- The menu definition that launches the module is not staged.
- The TBLFLDL1 logical DDS is not staged; key composition inferred from the RPG.

### 23.4 Commented-out / removed code

- The DATE10 call is commented out and replaced by DAT508 (05094 date-stamped line);
  DAT508 is staged.
- The former Active-test condition (end date greater than zero) is commented out and
  replaced by the end-date-plus-future-effective-date test (050914 change).
- The trailing GOTO START after the selection loop (14067 date-stamped) is commented
  out; as a result the program falls through to the end (SETON LR, RETRN) after the
  selection cycle, implementing the 140617 change "Exit by enter if call by Enq
  program". The exact user-visible exit sequence in caller mode is Unable to determine
  from source code beyond this evidence.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCTFE | Teacher fee code (searched) | Available |
| STCMST | Teacher master | Available |
| SGMCCT | Course master | Available |
| STCCOM | Commission table | Not found |
| SCHUSR | School user | Available |
| TBLFLD | Business table | Available |
| TBLFLDL1 | Business table logical | Not found (logical DDS) |
| MENUCTL | Menu control | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check | Available (CTLSRC) |
| DAT508 | Current date with century | Available |
| DATE10 | Former date call (commented out) | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| STC501 | Teacher number search | Available |
| SST508 | Name formatting | Available (SCSRC, staged as placeholder) |
| TBLF03 | Table default lookup | Available (MMSRC) |
| TBLF04 | Table value validation | Available (MMSRC) |
| STC506 | Commission search | Not found |
| STC565 | Teacher detail (caller) | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| STC566FM | Available (staged with this module) |

### A.4 Printer Files

None.

### A.5 Summary

Missing from staging: STC506, STC565 (programs) and STCCOM (file). All other
dependencies are available. The missing items do not block the menu-mode flow except
the detail-panel commission search (STC506) and the commission figures (STCCOM).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| STC566.RPG | 374 | 01_SOURCE_FILE/STC566_Teacher_Fee_Code_Enquiry/STC566.RPG |
| STC566CL.CLP | 33 | 01_SOURCE_FILE/STC566_Teacher_Fee_Code_Enquiry/STC566CL.CLP |
| STC566FM.DSPF | ~150 | 01_SOURCE_FILE/STC566_Teacher_Fee_Code_Enquiry/STC566FM.DSPF |

Full text is in the staged source folder; no source text is reproduced in this document.

## Appendix C: Prompt Version History

| Version | Date | Prompt standard |
|---|---|---|
| 1.0 | Earlier batch | Business View v1 |
| 2.0 | December 2026 | Business View v2 -- menu-name titles, UPPER_SNAKE business-term ERD entities, ASCII only |

## Appendix D: Program Call Matrix

### D.1 STC566CL (2 called programs)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | Authority check (SCH, level 1, STC566) | 01_SOURCE_FILE/_SUBPROGRAMS/ (CTLSRC) |
| STC566 | Launch the enquiry | this module folder |

### D.2 STC566 (8 external calls)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS (SST930 folder) |
| DAT507 | YMD/DMY conversions | _SUBPROGRAMS (CTLSRC) |
| STC501 | Teacher search aid (Cmd 02) | _SUBPROGRAMS |
| SST508 | Teacher name formatting | _SUBPROGRAMS (SCSRC, placeholder) |
| TBLF03 | Status default lookup | _SUBPROGRAMS (MMSRC) |
| TBLF04 | Status value validation | _SUBPROGRAMS (MMSRC) |
| STC506 | Commission search (detail Cmd 02) | Not found |
| (internal) STCTFE/STCMST/SGMCCT/STCCOM/SCHUSR/TBLFLD/MENUCTL | Chained reads | _SUBPROGRAMS (PFs); STCCOM Not found |

### D.3 Summary Statistics

- Total external program calls from the CLP: 2.
- Total external program calls from the RPG: 7 active + 1 (STC506) whose target is Not
  found in staging; 1 commented out (DATE10, replaced by DAT508).
- Files opened: 7 (STC566FM display, MENUCTL, STCTFE, STCMST, SGMCCT, STCCOM, SCHUSR,
  TBLFLD logical -- 8 with the display file).
- Writes to any file: 0.
