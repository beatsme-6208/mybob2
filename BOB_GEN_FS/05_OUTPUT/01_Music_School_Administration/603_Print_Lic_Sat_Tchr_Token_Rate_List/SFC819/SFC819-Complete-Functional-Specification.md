# SFC819 -- Print Lic/Sat Tchr Token Rate List
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A and 12.3 |

---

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

The Print Lic/Sat Tchr Token Rate List module (S-No S603) is a report that runs in the
current job. The print menu calls the report program SFC819 directly: there is no CLP
wrapper and no batch submission utility, so no SBMPGM/GETQJ/MSGJOBQ involvement exists
in this entry path. A sister entry (S418, "Print Lic/Sat Tchr Token Rate List")
submits the very same report program through the shared batch submission utility
SBMPGM (background job, queue resolution via GETQJ, confirmation via MSGJOBQ); the
selection and report logic of SFC819 are identical under both entries -- only the
entry point differs.

SFC819 (created 2/09/2026 by Janice Tay; "Print Lic/SAT Teacher Token Incentive List")
reads the LIC/SAT token pay rate file (SFCTPX) from the beginning to the end and prints
one detail line per rate record -- effective date, end date, description, from-hours,
to-hours, and incentive rate % -- on a 132-column report titled "Licensee/Satellite
Teacher Token Incentive Rate List". The header carries the system name, run date/time,
page number, and submitting user profile; the footer prints "**** END OF REPORT ****".

The module is read-only: no database writes, no interactive screens, no parameters.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SFC819.RPG | Report program (~103 lines, called directly by the S603 menu) | 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819.RPG |
| SFC819RP.PRTF | Printer file (HEADER/DETAIL/FOOTER) | 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF |
| SBMPGM.CLP | Batch submission utility -- S418 entry reference only, NOT in the S603 path | 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP |

### 1.2 Scope

**In scope:** the direct menu entry (S603) and everything SFC819 does with the staged
sources: initialisation, whole-file read, line formatting, page overflow handling,
header/footer, and end. The SBMPGM batch wrapper belongs to the S418 entry and is
referenced for comparison only.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical file
definition of SFCTPX itself.

---

## 2. Program Overview

### 2.1 SBMPGM -- Batch Submission Utility (S418 entry only, interface reference)

NOT in the S603 entry path: the S603 menu calls SFC819 directly. This section is
retained because the sister entry S418 calls SBMPGM with Parameter 1 = the report
program name ('SFC819'). Behaviour of SBMPGM (staged CLP, JDA-licensed utility):

1. Reads LDA positions 501-10 (default job name) and 511-10 (job-queue override).
2. Calls GETQJ with the job name to resolve the output queue, job description, and job
   queue; applies the LDA job-queue override when present.
3. If the resolved job description equals 'INTERACT', calls the named program directly
   in the current job.
4. Otherwise builds RQSDTA = 'CALL ' + program name and submits SBMJOB (INLLIBL
   *JOBD, MSGQ *WRKSTN), then calls MSGJOBQ to post the submission message.

### 2.2 SFC819 -- LIC/SAT Token Incentive Rate List Report Program

A fixed-format OPM RPG report program (~103 lines staged). Main characteristics:

- Opens MENUCTL (input, chain key 1), SFCTPX (input, keyed -- but accessed
  sequentially), and the printer file SFC819RPO (output, overflow indicator 01).
- No parameter list, no display file.
- Reads the user's profile name from the SDS area (positions 254-263) -- for the S603
  direct entry this is the user who selected the menu option.
- INIT: chains MENUCTL; calls DATE10 for the run date with century (SCDATE).
- Main routine: SETON 01 (header pending), SETOF 10 (overflow off), EXSR PRTDTA; if
  indicator 10 is off at the end, OVRFLW writes any pending header; writes the report
  footer; ends (SETON LR).
- PRTDTA: positions SFCTPX at *LOVAL and reads it sequentially; for each record zeroes
  the work fields, converts the effective and end dates (DAT507, YMD -> DMY), moves
  from-hours, to-hours, rate %, and description, checks page overflow (EXSR OVRFLW),
  and writes the DETAIL line.
- OVRFLW: when indicator 01 is on (header pending -- set at start and by printer
  overflow), writes the HEADER and turns 01 off.

### 2.3 SFC819RP -- Printer File

132-column *SCS printer file (text 'Lic/SAT Teacher Token Incentive List'):

- **HEADER:** 'SFC819'; system name CTLCTR (REFFLD from MENUCTL); 'Date:' + SCDATE
  (DD/MM/YYYY); 'Time:' + TIME; 'Page:' + PAGNBR; USERID (submitting profile); title
  'Licensee/Satellite Teacher Token Incentive Rate List'; column headings Effective
  Date / End Date / Description / From Hours / To Hours / Incentive Rate %.
- **DETAIL:** WFPSDT (col 1), WFPEDT (col 16), WFPDSC (col 33, 60 chars), WFPFRH
  (col 99), WFPTOH (col 111), WFPRAT (col 123, with % edit).
- **FOOTER:** '**** END OF REPORT ****' (col 55).

---

## 3. Functional Specification

### 3.1 Menu Entry (Direct Call)

The S603 menu option calls SFC819 directly in the current job. There is no CLP
wrapper, no batch submission, and no confirmation message. The report spools to the
current job's output queue. (The S418 entry performs the same report via SBMPGM batch
submission; the report logic is identical.)

### 3.2 SFC819 Initialisation

Chain MENUCTL (system name for the header), call DATE10 for the run date. The header
is marked pending (indicator 01) so the first page always gets one.

### 3.3 Report Data Pass

SFCTPX is positioned at its lowest value and read record by record. For each record:

1. Work fields are zeroed/cleared (safe defaults for the line).
2. Effective date and end date are converted from YYYYMMDD to DD/MM/YYYY (DAT507).
3. From-hours, to-hours, incentive rate %, and description are moved to the work
   fields.
4. Page overflow is checked; a pending header is written when needed.
5. The DETAIL line is written.

There is no filtering: every record prints, including records with an open-ended end
date (stored zero) and historical/expired rates.

### 3.4 Termination

After end of file, any still-pending header is written (the zero-record case), then the
FOOTER ('**** END OF REPORT ****') is written and the program ends.

---

## 4. Logical Application Structure

```
Print menu (S603)
 |-- SFC819          Report program (called directly -- no CLP, no batch wrapper)
      |-- INIT       MENUCTL chain + DATE10
      |-- PRTDTA     Sequential read of SFCTPX, format, WRITE DETAIL
      |-- OVRFLW     Header-on-overflow handling (indicator 01/10)
      |-- SFC819RP   Printer file (HEADER / DETAIL / FOOTER)
      |-- Utilities
           |-- DATE10  Run date with century
           |-- DAT507  Date conversion YMD -> DMY

(S418 entry, for reference: Print menu -> SBMPGM (Parameter 1 = 'SFC819') ->
GETQJ / LDA 501/511 / SBMJOB or direct CALL when jobd = INTERACT / MSGJOBQ;
SFC819 itself is unchanged.)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SFC819 directly; the report runs in the current (menu) job.
2. SFC819 initialises (system name, run date) and marks a header pending.
3. It reads SFCTPX from the lowest value; each record becomes a formatted detail line;
   overflow writes fresh headers as needed.
4. After the last record it writes any pending header, the footer, and ends.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Print menu option, S603] --> B[CALL SFC819 directly in current job]
    B --> G[SFC819 init: MENUCTL chain, DATE10 run date]
    G --> H[Position SFCTPX at lowest value]
    H --> I[Read each rate record]
    I --> J[Convert dates, move hours, rate, description]
    J --> K{Page overflow?}
    K -- yes --> L[Write report header, reset flag]
    K -- no --> M[Write detail line]
    L --> M
    M --> N{More records?}
    N -- yes --> I
    N -- no --> O[Write pending header if any, then END OF REPORT footer]
    O --> P[Job ends]
```

(S418 entry variant, for reference: menu -> SBMPGM -> GETQJ resolves jobq/jobd/outq;
if jobd is 'INTERACT' then CALL SFC819 in the current job, else SBMJOB 'CALL SFC819'
with MSGJOBQ confirmation; from there the flow is identical.)

---

## 6. Decision Logic

### 6.1 Entry Point (S603 direct call vs S418 via SBMPGM)

The S603 menu calls SFC819 directly in the current job: there is no wrapper decision.
The S418 menu calls SBMPGM, which branches on the resolved job description
('INTERACT' -> direct CALL; otherwise SBMJOB). The report program itself cannot tell
which entry invoked it.

### 6.2 Header-Pending Indicator

Indicator 01 = "header must be written before the next line". Set at program start;
cleared by OVRFLW after a header write. Indicator 10 = printer overflow. The end-of-run
check (N10 -> OVRFLW) guarantees a header exists even when zero detail lines were
printed.

### 6.3 No Data Decisions

There are no filters, no conditionals on record content, and no error branches: every
record read is printed.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Header pending | A header will be written before the next output line | Program start; printer overflow | Header written (OVRFLW) |
| Printing | Detail lines being written | First record read | End of file |
| Finished | Footer written, program ended | End of file | -- |

---

## 8. Business Rules

### BR-001: The Menu Calls the Report Program Directly (No CLP, No Batch Utility)

**Rule:** The S603 menu entry calls SFC819 directly in the current job. There is no
CLP wrapper and no batch submission utility in this entry path: SBMPGM, GETQJ, and
MSGJOBQ are not involved, and no SGM580/GETUSR or other authorisation call exists in
the staged entry point. Access is enforced by the calling menu and IBM i object
authority. The sister entry S418 submits the same program through SBMPGM (background
job, queue resolution via GETQJ, confirmation via MSGJOBQ); SFC819's selection and
report logic are identical under both entries.

Source: S603 menu manifest row (Called Program = SFC819, no Parameter 1 wrapper);
SFC819.RPG (no *ENTRY PLIST, no CALL to any wrapper or authority program).

### BR-002: SFC819 Takes No Parameters and Runs Headless

**Rule:** The report program has no parameter list and no display file. It runs to
completion in one pass: initialise, print all data, print the footer, end.

Source: SFC819.RPG lines 16-31; no *ENTRY PLIST.

### BR-003: Every Rate Record Is Printed -- No Filtering

**Rule:** The program positions the rate file at its lowest value and reads it
sequentially to the end. There is no date, school, or status filter: every SFCTPX
record produces one detail line, including records whose end date is zero (open-ended
validity).

Source: SFC819.RPG lines 65-97.

### BR-004: Detail Line Content

**Rule:** Each detail line shows: effective date and end date (converted from
YYYYMMDD to DD/MM/YYYY), description (60 characters), from-hours and to-hours, and the
incentive rate % (printed with a % sign).

Source: SFC819.RPG lines 69-94; SFC819RP.PRTF DETAIL record.

### BR-005: Report Header and Footer Content

**Rule:** The header shows: program name 'SFC819', centred system name (System
Control), run date (DATE10, with century) and time, page number, submitting user's
profile name (SDS), and the title "Licensee/Satellite Teacher Token Incentive Rate
List" with column headings. The footer prints "**** END OF REPORT ****".

Source: SFC819.RPG lines 11-13, 40-46, 52-59; SFC819RP.PRTF HEADER/FOOTER records.

### BR-006: Page Overflow Handling

**Rule:** Indicator 01 is on at start and off after each header write. Before every
detail line the program checks overflow; when indicator 01 is still on (pending), a new
header is written. At end of run, a still-pending header is written before the footer
(zero-record case).

Source: SFC819.RPG lines 20-27, 52-59, 93.

### BR-007: The Module Never Writes Database Records

**Rule:** Both database files are opened for input only. The only output is the printer
file.

Source: SFC819.RPG lines 7-9.

### BR-008: No Authority Check Inside the Report Program

**Rule:** SFC819 performs no user authority check. The user identity on the report is
the job's profile (the submitting user); access is governed by the menu and IBM i
object authority.

Source: SFC819.RPG lines 11-13; no authority-program CALL.

---

## 9. User Stories

### US-001 | Print the Full LIC/SAT Token Incentive Rate List on Demand

**As a** Payroll Administration user,
**I want to** print a complete listing of the Licence/Satellite teacher token incentive
pay rates,
**so that** I have an official paper record of every rate and its validity period.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**

- Given I select the print menu option, then SFC819 runs in the background and prints
  every rate record -- no filter, no prompt.
- Given the report runs, then each detail line shows effective date, end date,
  description, from-hours, to-hours, and incentive rate % (DD/MM/YYYY dates, % edit).
- Given a rate record has an open-ended validity (end date zero), then it is still
  printed.
- Given the report finishes, then the last page contains "**** END OF REPORT ****".
- Given the report exceeds one page, then a fresh header prints at each overflow.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006

### US-002 | Identify on the Report Who Ran It, When, and on Which Page

**As a** Management reviewer,
**I want to** see the run date, time, page number, and submitting user on the header,
**so that** I can trust the provenance of a printed copy.

**Priority:** P2 -- Nice to Have | **Confidence:** High

**Acceptance Criteria:**

- Given the header prints, then it shows the system name, run date/time, page number,
  submitting user profile name, program name 'SFC819', title, and column headings.
- Given the job runs in the background, then the profile name is the user who selected
  the menu option.

**Business Rules Covered:** BR-005, BR-008

### US-003 | Run the Report in the Current Job Without a Background Submission

**As a** Payroll Administration user,
**I want to** run the rate listing directly from the menu in my own job,
**so that** I can collect the spooled report as soon as it finishes, with no batch
submission step and no confirmation message to wait for.

**Priority:** P1 -- Should Have | **Confidence:** High (direct call path)

**Acceptance Criteria:**

- Given I select the menu option, then the menu calls SFC819 directly in my current
  job -- no CLP wrapper, no batch submission (no SBMPGM/SBMJOB), no confirmation
  message.
- Given the report runs, then it spools to my current job's output queue with the
  standard header and the "**** END OF REPORT ****" footer.
- Given the S418 menu entry is used instead (sister entry), then the same program is
  submitted via SBMPGM as a background job with an MSGJOBQ confirmation -- same
  selection and report logic, different entry point.
- Given a queue/printer failure, then it surfaces as a standard job/spooler message --
  the report program has no error handling: Unable to determine from source code.

**Business Rules Covered:** BR-001 (direct entry, no CLP/batch utility), BR-007

---

## 9A. Embedded ERD (Business View)

> **Module:** Print Lic/Sat Tchr Token Rate List (SFC819, S-No S603, called directly from the print menu; sister entry S418 submits the same program via SBMPGM)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCTPX, MENUCTL (read); SFC819RP (printer file, output)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| LIC/SAT Token Pay Rate Record | SFCTPX | SCSRC | Keyed file; read sequentially from the lowest value (full definition not staged) | Central -- every record prints as one detail line |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Report header system name |
| Token Rate List Report | SFC819RP | (printer file, output) | n/a | HEADER / DETAIL / FOOTER spooled output, 132 columns |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric IncentiveRatePercent
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_REPORT {
        string ReportTitle
        date RunDate
        time RunTime
        numeric PageNumber
        string SubmittedByUser
        string EffectiveDatePrinted
        string EndDatePrinted
        string DescriptionPrinted
        string HoursFromPrinted
        string HoursToPrinted
        string RatePercentPrinted
    }
    TOKEN_PAY_RATE ||--o{ RATE_LIST_REPORT : "printed as one detail line"
    SYSTEM_CONTROL ||--|| RATE_LIST_REPORT : "header system name for"
```

### 9A.3 Entity Definitions

#### 9A.3.1 LIC/SAT Token Pay Rate Record (SFCTPX)

**Purpose:** The data being printed. Each record is one effective-dated pay rate for
the LIC/SAT teacher token incentive scheme. Read sequentially from the lowest value;
no keyed access, no filtering.

> **Gap:** the SFCTPX physical file source is not staged. Fields below are those used
> by SFC819, inferred from names and report labels. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Effective Date | SFPSDT | Numeric 8,0 | -- (sequential read) | Stored YYYYMMDD; printed DD/MM/YYYY via DAT507 |
| End Date | SFPEDT | Numeric 8,0 | -- | Zero = open-ended validity |
| Description | SFPDSC | Character | -- | Printed as 60 characters |
| From Hours | SFPFRH | Numeric 5,2 | -- | Working hours band start |
| To Hours | SFPTOH | Numeric 5,2 | -- | Working hours band end |
| Incentive Rate % | SFPRAT | Numeric 5,2 | -- | Printed with a % sign |

#### 9A.3.2 System Control (MENUCTL)

**Purpose:** Centred system name on the report header. Chain on key 1. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Referenced by the HEADER record (REFFLD) |

#### 9A.3.3 Token Rate List Report (SFC819RP)

**Purpose:** The spooled report (132-column *SCS printer file; text 'Lic/SAT Teacher
Token Incentive List').

| Record | Content |
|---|---|
| HEADER | 'SFC819'; system name; run date/time; page number; USERID; title 'Licensee/Satellite Teacher Token Incentive Rate List'; column headings |
| DETAIL | WFPSDT, WFPEDT, WFPDSC (60), WFPFRH, WFPTOH, WFPRAT (% edit) |
| FOOTER | '**** END OF REPORT ****' |

### 9A.4 Relationship Descriptions

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LIC/SAT Token Pay Rate Record | Token Rate List Report | SFCTPX -> SFC819RP DETAIL | One-to-one per run | Confirmed | Every record read prints exactly one detail line; no grouping, no totals. |
| R-002 | System Control | Token Rate List Report | MENUCTL -> SFC819RP HEADER | One-to-one per page | Confirmed | Header references the System Control name. |
| R-003 | Job submitter | Token Rate List Report | SDS -> SFC819RP HEADER | One-to-one per run | Confirmed | Submitting profile name printed; no check performed. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Whole-file print | SETLL *LOVAL + sequential READ to end. |
| No parameters | The S603 menu calls SFC819 directly with no data (the S418 entry submits "CALL SFC819" via SBMPGM). |
| Overflow-driven headers | Indicator 01 pends a header; written at start, on overflow, and before the footer if pending. |
| Dates converted at print time | YYYYMMDD stored; DD/MM/YYYY printed via DAT507. |
| Read-only databases | Only write target is the printer file. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SFCTPX file definition not staged | Layout, keys, record length unconfirmed. | Migration risk |
| Zero end-date print form | Depends on DAT507 run-time behaviour; not provable from this source. | Verify on live system |
| Reused template naming | Staged folder name reflects a "New Fee Req Payment" template; content is the LIC/SAT rate list. | Cosmetic |
| SBMPGM environment dependencies (S418 entry only) | GETQJ and LDA positions 501/511 must exist in the target environment for the S418 entry; the S603 direct entry has no such dependencies. | Deployment dependency |

---

## 10. Validation Rules

None. The program accepts no input and performs no validation.

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| LIC/SAT token pay rate schedule | SFCTPX records | The data printed |
| Rate list report | SFC819RP spooled output | The deliverable |
| System control record | MENUCTL | Header text |

---

## 12. Database Analysis

### 12.1 SFCTPX -- LIC/SAT Token Pay Rate Record

Keyed file opened input-only but accessed sequentially (*LOVAL SETLL + READ). Fields
used: effective date, end date, description, from-hours, to-hours, rate %. Full layout:
Unable to determine from source code (file source not staged).

### 12.2 MENUCTL -- System Control

Disk file, input-only; chain key 1 supplies CTLCTR for the report header (also
referenced directly by the printer file via REFFLD).

### 12.3 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAY_RATE {
        numeric EffectiveDate
        numeric EndDate
        string Description
        numeric HoursFrom
        numeric HoursTo
        numeric IncentiveRatePercent
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
    }
    RATE_LIST_REPORT {
        string ReportTitle
        date RunDate
        time RunTime
        numeric PageNumber
        string SubmittedByUser
        string EffectiveDatePrinted
        string EndDatePrinted
        string DescriptionPrinted
        string HoursFromPrinted
        string HoursToPrinted
        string RatePercentPrinted
    }
    TOKEN_PAY_RATE ||--o{ RATE_LIST_REPORT : "printed as one detail line"
    SYSTEM_CONTROL ||--|| RATE_LIST_REPORT : "header system name for"
```

---

## 13. Data Flow

1. Menu -> SFC819: direct call in the current job (no wrapper; no queue resolution
   and no confirmation message in the S603 path).
2. SFC819: DATE10 -> SCDATE (header date); MENUCTL -> CTLCTR (header name); SDS ->
   USERID (header user).
3. SFCTPX record -> DAT507 conversions + moves -> work fields -> SFC819RP DETAIL line.
4. No database writes anywhere.

---

## 14. User Interface Analysis

No interactive screens. The only "interface" is the report:

- Header: provenance block (system, date, time, page, user) + title + column headings.
- Detail: one line per rate record (effective date, end date, description, from/to
  hours, rate %).
- Footer: '**** END OF REPORT ****'.

---

## 15. Reports

| Report | File | Layout | Trigger |
|---|---|---|---|
| Licensee/Satellite Teacher Token Incentive Rate List | SFC819RP (132 cols, *SCS) | HEADER / DETAIL / FOOTER | Menu print option (S603 direct call; S418 entry via SBMPGM) |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called for | Availability |
|---|---|---|
| DATE10 | Run date with century | Available (CTLSRC) |
| DAT507 | Date conversion YMD -> DMY | Available (CTLSRC) |

Note: SBMPGM, GETQJ, and MSGJOBQ (all Available (CTLSRC)) are called only from the
S418 entry path and are NOT part of the S603 direct-entry path.

### 16.2 Display Files

None.

---

## 17. Error Handling

None in SFC819 (no message table, no monitoring). The S603 direct entry posts no
submission confirmation message. Queue/printer failures surface as standard IBM i job
or spooler messages -- Unable to determine from source code.

---

## 18. Security

No authority check inside the module. The S603 menu calls SFC819 directly; no
SGM580/GETUSR or other authorisation call exists in the staged entry point. Access is
governed by the calling menu and IBM i object authority. The report contains ALL
LIC/SAT token incentive rates for all periods. Database access is read-only.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Print menu, S603] --> SFC819[SFC819 report program, direct call]
    SFC819 --> DATE10[DATE10 run date]
    SFC819 --> DAT507[DAT507 date conversion]
    MENU418[Print menu, S418 entry] -.-> SBMPGM[SBMPGM batch utility]
    SBMPGM -.-> GETQJ[GETQJ queue resolution]
    SBMPGM -.-> MSGJOBQ[MSGJOBQ submission message]
    SBMPGM -.-> SFC819
```

| Level | Program | Notes |
|---|---|---|
| 0 | Print menu (S603) | Calls SFC819 directly |
| 1 | SFC819 | Report program (no parameters) |
| 2 | DATE10, DAT507 | Shared date utilities |
| 0 (S418 entry, reference) | Print menu (S418) -> SBMPGM | Batch submission; GETQJ/MSGJOBQ are called by SBMPGM, not by SFC819 |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    MENU[Print menu, S603] --> SFC819[SFC819 RPG]
    SFC819 --> SFC819RP[SFC819RP printer file]
    SFC819 --> SFCTPX[SFCTPX rate file]
    SFC819 --> MENUCTL[MENUCTL control file]
    SFC819 --> DATE10[DATE10 utility]
    SFC819 --> DAT507[DAT507 utility]
    MENU418[Print menu, S418 entry] -.-> SBMPGM[SBMPGM CLP, reference]
    SBMPGM -.-> GETQJ[GETQJ]
    SBMPGM -.-> MSGJOBQ[MSGJOBQ]
```

---

## 21. Logical Architecture

Presentation layer: none (no screens). Application layer: SFC819 (single RPG program,
three subroutines) launched directly by the print menu (the S418 entry launches the
same program via the shared SBMPGM wrapper). Data layer: two input-only disk files,
one printer file, two shared date utilities. No persistence, no messaging in the
S603 path.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| Figure 1 | Process flow | Section 5.2 |
| Figure 2 | Component dependency | Section 20 |
| Figure 3 | Program call hierarchy | Section 19 |
| Figure 4 | ERD | Section 9A.2 and 12.3 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Low. ~103 lines, three subroutines, one sequential pass, no conditionals on data
content.

### 23.2 Notable Patterns

- Standard Yamaha batch print skeleton: INIT / PRTDTA / OVRFLW with indicator 01/10
  header-pending pattern and WRITE HEADER / WRITE DETAIL / WRITE FOOTER.
- Header provenance from SDS (positions 254-263) -- the submitting user's profile.

### 23.3 Missing Documentation

- SFCTPX file definition is not staged; field semantics are inferred from usage and
  report labels.
- The zero-record case: the header is still printed before the footer (N10 branch);
  behaviour confirmed from source.

### 23.4 Commented-out / Removed Code

- No column-7 '-' commented-out source lines were found in the staged SFC819.RPG.
- Naming observation: the staged folder ("Print_New_Fee_Req_Payment_OS_List_LIC_SAT")
  reuses a template name unrelated to the actual report ("Licensee/Satellite Teacher
  Token Incentive Rate List"); the program header comment confirms the real purpose
  ("Print Lic/SAT Teacher Token Incentive List").

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SFCTPX | LIC/SAT token pay rate records | Not found (not staged; no staged copy in _SUBPROGRAMS) |
| MENUCTL | System control | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| DATE10 | Run date | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |

(SBMPGM, GETQJ, MSGJOBQ -- all Available (CTLSRC) -- belong to the S418 entry path
only and are not dependencies of the S603 direct entry.)

### A.3 Display Files

None.

### A.4 Printer Files

| File | Availability |
|---|---|
| SFC819RP | Available (staged in module folder) |

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 1 | 1 |
| Programs (S603 path) | 2 | 0 |
| Display files | 0 | 0 |
| Printer files | 1 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SFC819.RPG | ~103 | 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819.RPG |
| SFC819RP.PRTF | 123 | 01_SOURCE_FILE\SFC819_Print_New_Fee_Req_Payment_OS_List_LIC_SAT\SFC819RP.PRTF |
| SBMPGM.CLP | 52 | 01_SOURCE_FILE\_SUBPROGRAMS\SBMPGM\SBMPGM.CLP (S418 entry reference; not in the S603 path) |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document set generated from staged sources (S418 batch) |
| 2.0 | December 2026 | Copied+adapted from the S418 set for S-No S603; S-No metadata updated 418 -> 603; entry point updated to direct menu call (same selection and report logic as the S418 SBMPGM entry) |

---

## Appendix D: Program Call Matrix

### Menu (S603 -- direct call, per batch instructions section 9)

| CALL target | Purpose | Where staged |
|---|---|---|
| SFC819 | Direct call -- the menu calls the report program itself (no CLP, no SBMPGM) | Module folder (Available) |

### SBMPGM.CLP (S418 entry only -- not called from the S603 path)

| CALL target | Purpose | Where staged |
|---|---|---|
| GETQJ | Resolve jobq/jobd/outq | CTLSRC (Available (CTLSRC)) |
| MSGJOBQ | Submission message | CTLSRC (Available (CTLSRC)) |
| &NAME (SFC819) | Direct call when jobd = 'INTERACT', else SBMJOB 'CALL SFC819' | Module folder (Available) |

### SFC819.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | Run date with century | CTLSRC (Available (CTLSRC)) |
| DAT507 | Date conversion YMD -> DMY | CTLSRC (Available (CTLSRC)) |

---

*End of SFC819 Functional Specification -- Business View v2.0*
*Provenance: copied+adapted from the S418 document set for S-No S603; entry point updated to direct menu call (same selection and report logic as the S418 SBMPGM entry)*
*Traced to local staged sources: SFC819.RPG, SFC819RP.PRTF (SBMPGM.CLP applies to the S418 entry only)*
*Document standard: Business View v2 | December 2026*