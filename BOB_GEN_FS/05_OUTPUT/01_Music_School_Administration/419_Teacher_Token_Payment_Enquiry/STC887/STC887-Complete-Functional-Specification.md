# STC887 -- Teacher Token Payment Enquiry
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A and 12.4 |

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

The Teacher Token Payment Enquiry module (STC887) is a read-only subfile enquiry over
teacher token payment records. There is no CLP wrapper -- the menu calls STC887
directly and there is no module-level authority check; instead, every candidate record
is checked against the user's school access authority (SGM527) and unauthorised records
are silently withheld.

At start-up the program resolves the signing-on user: internal user number from the
User Profile file (MENUPRF), default school from the School User all-list (SCHUALL1),
company number from General Control (GLCNTL), and the user's email address from the
Employee master (SYSEMP) for the later 'P' email-PDF selection. The screen defaults to
the LATEST process month in the token payment header file and to "eligible records
only".

The listing shows, per record: process month, teacher number, teacher name (assembled
by ARR004 from Teacher Master name parts), 3-month average hours, commission amount,
token %, entitled token amount, and paid amount (summed from payment detail records
with payment code 'M'). A grand total of entitled amounts (GTPETA) is displayed on the
footer. Row selections open viewer programs (STC892 / STC567 / STC895) or email a PDF
commission list via STC891CL.

The module targets the OPM compilation environment on IBM i (AS/400), classic
fixed-format RPG, command-key driven subfile loop.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| STC887.RPG | Main RPG program (425 lines) | 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887.RPG |
| STC887FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887FM.DSPF |
| STCPRD.pf | Payment record layout (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\STCPRD.pf |
| MENUPRF.pf / SCHUALL1.lf / GLCNTL.pf | Start-up context layouts (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ |
| ARR004.rpg | Name-assembly utility (reference) | 01_SOURCE_FILE\_SUBPROGRAMS\ARR004.rpg |

No CLP member is staged for this module (and none is referenced): the no-CLP-wrapper
rule applies.

### 1.2 Scope

**In scope:** everything STC887 does with the staged sources: start-up user resolution,
defaults, validation, both search modes, eligibility filtering, per-record school
authority, name assembly, paid-amount summation, grand total, and the Sel-column
actions.

**Out of scope (source not staged, marked Not found in Appendix A):** the physical
definitions of STCTPH, STCTPHL1, STCTPDL1 and SYSEMP; the viewer programs STC892,
STC895 and STC891CL.

---

## 2. Program Overview

### 2.1 STC887 -- Teacher Token Payment Enquiry RPG

A fixed-format OPM RPG program (425 lines staged; created 05/08/2024 by TAYLH; header
note "Teacher Token Payment Enquiry"; modification log "021024 TAYLH Add grand total
for entitled token incentive"). Main characteristics:

- Opens STC887FM (WORKSTN with INFDS), MENUCTL, MENUPRF, GLCNTL, SYSEMP, SCHUALL1,
  STCMST, STCTPH (renamed record TCTPHL1 for the view STCTPHL1), STCTPDL1, STCPRD --
  all database files input only.
- Reads the job's user profile name from SDS positions 254-263 (USERID).
- No parameter list (*PARMS area referenced but no *ENTRY PLIST processing).
- Start-up: chains MENUCTL (screen text); chains MENUPRF by profile name for the
  internal user number (0 if not found); chains SCHUALL1 by user number for the default
  school; reads GLCNTL for the company number; chains SYSEMP (company + staff) for the
  email address; DAT508/DAT507 for the screen date; positions STCTPH at *HIVAL and
  READPs backwards to default the process month to the latest; defaults the eligibility
  flag to 'Y'; runs NEWOPT and enters the main loop.
- Main loop: WRITE SCRN3; EXFMT SCRN1. Cmd01 (KA) ends. Cmd02 (KB) runs the teacher
  search (STC501); a changed teacher resets the eligibility flag to blank and reloads.
  Validation gates (both-keys-blank, month calendar/year-range via SGM525/DAT506,
  eligibility flag values) then change detection drives NEWOPT. If the subfile is empty
  (N51), redisplay; otherwise the Sel column of loaded rows is processed (READC loop):
  'I' -> STC892; 'H' -> STC567 (flag 'I'); 'C' -> STC895; 'P' -> email check then
  STC891CL; any other non-blank -> silently cleared.
- Subroutines: NEWOPT (position via STCTPHL1 keyed SETLL when a teacher is present,
  else base-file SETLL with indicator 71; zero GTPETA; clear subfile; call LDSFLE),
  LDSFLE (read records with eligibility filter, teacher-master chain, school-authority
  check via SGM527, ARR004 name assembly, row formatting, paid-amount summation from
  STCTPDL1 + STCPRD code 'M', GTPETA accumulation, WRITESCRN2), INTDAT (zero/blank a
  row).
- Compile-time error table ERR; four messages, all assigned (lines 421-425).

### 2.2 STC887FM -- Display File

Three record formats, 24x80, MSGLOC(24), PRINT:

- **SCRN1** (SFLCTL over SCRN2): 'STC887-1' (row 1, col 3); CTLCTR centred (row 1,
  col 20); 'Date:' + SCDATE (row 1, cols 65/71); title 'Teacher Token Payment
  Enquiry-' (row 2, col 20); 'Time:' + TIME (row 2); labels Teacher# (row 4, col 3)
  and Process Yr/Mth (row 4, col 37) with entry fields WTCNUM (row 4, col 26, 5-digit,
  turquoise, underlined) and WTPPYM (row 4, col 54, MM/YYYY EDTWRD); 'Sel Eligible
  records.' label (row 5, col 3) with entry WTPETS (row 5, col 26) and hint
  '(Y-Yes, N-No, Blank for all)' (row 5, col 30); 'OR' (row 4, col 33); column
  headings rows 6-7; SFLSIZ 13, SFLPAG 12, SFLRCDNBR SFSTRT; CF01 + CF02; CHANGE(02);
  KEEP; BLINK; OVERLAY; display indicators N50+N51 (SFLDSP), N50 (SFLDSPCTL), 50
  (SFLCLR); indicator 21 reverse-image + protect (row 4).
- **SCRN2** (subfile detail, row 8): SEL (col 2, 1 char, underlined, CHECK(ER));
  YTPPYM Month (col 8, MM/YYYY); YTPTCH Teacher# (col 12, yellow); YTCNAM Name (col
  18, 17 chars); YTPAHR 3-Mths Avg Hrs (col 36, pink); YTPACA Comm. Amt (col 43, $,
  blue); YTPTRA Token% (col 54, yellow, % edit); YTPETA Entitled Amt (col 62, $);
  YTPPAD Paid Amt (col 72, $, pink). Hidden: YTQDAT, YTJDAT, YTPNAM (40), YTPSYM,
  YTPEYM, YTPTHR, YTPPCA, YTPCDT, YTPCTI carry the row's keys for the viewers.
- **SCRN3** (footer): CTLSCR (row 22, col 2); ERROR message field (row 21, col 11,
  red, 60 chars); GTPETA grand total (row 20, col 60, $ edit, reverse video);
  'Cmd 01 = Return' (row 23, col 2); 'Cmd 02 = Search Teacher' (row 24, col 2);
  selection hints 'Sel: I - View Details  H - View Teaching Hrs' (row 23, col 27) and
  'C - View Token Comm  P - Print Token Comm List' (row 24, col 33).

---

## 3. Functional Specification

### 3.1 Start-Up (Initialisation)

1. Chain MENUCTL (key 1) for screen header/footer text.
2. Chain MENUPRF by the job's profile name (SDS 254-263): internal user number
   INUSR# = MENUSR when found, else 0.
3. Chain SCHUALL1 by INUSR#: default school DEFSCH = STRNUM when found, else 0.
4. CMP# = 0; read GLCNTL: on success CMP# = GLCMP#.
5. Chain SYSEMP (company + staff): on success SMAIL = EMPMAL (email), else blank.
6. DAT508 -> SCDATE; DAT507 DMY->YMD -> WSYSDT (internal system date).
7. Default process month: SETGT STCTPH at *HIVAL, READP backwards; on success
   WTPPYM/XTPPYM = STPPYM (latest month). WTPETS/XTPETS = 'Y'. WTCNUM = 0.
8. EXSR NEWOPT; enter the main loop.

### 3.2 Main Loop and Command Routing

| Key / Input | Function | Behaviour |
|---|---|---|
| Cmd01 (Return, CF01/KA) | Exit | SETON LR; RETRN. |
| Cmd02 (Search Teacher, CF02/KB) | Teacher search | Snapshot XTCNUM; CALL STC501; if WTCNUM changed: WTPETS = blank, SETON 02, NEWOPT, redisplay. If unchanged: nothing. |
| Enter after change (02) | New search | NEWOPT reload. |
| Enter (validation) | Validate | See 3.3. |
| Enter (no change, subfile empty) | Redisplay | N51 -> START. |
| Enter (no change, rows loaded) | Sel actions | Read loaded rows (READC); process Sel per row (3.5). |

### 3.3 Validation Gates (each pass, in order)

1. WTCNUM = 0 AND WTPPYM = 0 -> ERR,3 "Process Yr/Mth must be input if teacher # is
   blank.", indicator 21, redisplay.
2. WTPPYM nonzero: build first-of-month date (YYYYMM01 -> DMY via DAT507); SGM525
   calendar check -- 'Y' (invalid) -> ERR,1 "Process Yr/Mth must be in YYYYMM
   format.", indicator 21, redisplay. Then DAT506 year-range check -- failure writes
   DAT506's own message into ERROR, indicator 21, redisplay.
3. If WTPPYM changed since last load: NEWOPT, redisplay.
4. Eligibility flag not blank/Y/N -> ERR,2 "Pls enter Y (YES) or N (No) or Blank for
   all.", redisplay (no field highlight).
5. If WTPETS changed: NEWOPT, redisplay.

### 3.4 NEWOPT / LDSFLE -- List Load

NEWOPT: when a teacher is present, SETLL STCTPHL1 on (teacher, month); otherwise SETLL
STCTPH at the month and SETON 71 (sequential mode). Zero GTPETA, clear the subfile
(indicator 50), reset RRN/SAVRRN, call LDSFLE.

LDSFLE reads records (READE STCTPHL1 in teacher mode; READE STCTPH in month mode)
until end of file (indicator 55). For each record:

1. Eligibility filter: flag 'Y' + entitled amount zero -> skip; flag 'N' + entitled
   amount nonzero -> skip.
2. Move teacher number; blank the name fields; chain STCMST. On chain SUCCESS (found):
   school-authority check -- if the record school is 150 and the user default school is
   also 150, allow; otherwise CALL SGM527 (user#, school# -> status flag); status not
   'Y' -> skip the record entirely (no row, no total). Then assemble the 40-char name
   via ARR004 (first/last/other name parts). On chain FAILURE: the whole found-block
   (authority check + name assembly) is skipped and the row lists with a blank name
   (as written).
3. Move all display and hidden row fields from the header record; zero the paid amount;
   ADD entitled amount to the grand total GTPETA.
4. Paid amount: SETLL/READE STCTPDL1 at (teacher, month); for each detail, chain
   STCPRD (batch + sequence); when the payment record is found and its payment code is
   'M', add its amount to the paid amount.
5. Write the SCRN2 row (clear Sel; SETON 51 on the first row; increment row counters).
   NOTE: no test against the page size exists in the loop (see Section 23.4).

### 3.5 Sel-Column Processing

For each loaded row with a non-blank Sel:

| Sel | Action |
|---|---|
| 'I' | CALL STC892 (teacher#, month, start month, end month); clear marker; update row. |
| 'H' | CALL STC567 (teacher#, flag 'I', start month, end month); clear; update. |
| 'C' | CALL STC895 (teacher#, month, start month, end month); clear; update. |
| 'P' | If SMAIL blank: ERR,4 "Your email not found, not able to print PDF file.", clear marker, redisplay. Else build parameter area (batch '00000000', teacher, month, start month, end month, email) and CALL STC891CL. |
| Other non-blank | Silently cleared; row updated. |
| Blank | Nothing. |

---

## 4. Logical Application Structure

```
Menu
 |-- STC887            Main program (no CLP wrapper, no entry authority check)
 |    |-- SCRN1/2/3    Control + subfile (12/page) + footer (error, grand total)
 |    |-- Start-up context
 |    |    |-- MENUPRF  Profile name -> internal user number
 |    |    |-- SCHUALL1 Default school
 |    |    |-- GLCNTL   Company number
 |    |    |-- SYSEMP   Email address
 |    |-- Search
 |    |    |-- STC501   Teacher search (Cmd02)
 |    |-- Validation
 |    |    |-- SGM525   Calendar date check
 |    |    |-- DAT506   Year-range check
 |    |-- Record processing
 |    |    |-- SGM527   School access authority (per record)
 |    |    |-- ARR004   Name assembly
 |    |-- Sel actions
 |    |    |-- STC892   Detail viewer (I)
 |    |    |-- STC567   Teaching hours enquiry (H)
 |    |    |-- STC895   Token commission viewer (C)
 |    |    |-- STC891CL Email PDF of commission list (P)
 |    |-- Utilities
 |    |    |-- DAT508   System date with century
 |    |    |-- DAT507   Date format conversion
 |    |-- Files (read-only)
 |         |-- MENUCTL  Screen text
 |         |-- STCTPH / STCTPHL1  Token payment header (+ teacher-keyed view)
 |         |-- STCTPDL1 Detail-keyed logical
 |         |-- STCPRD   Payment records (code + amount)
 |         |-- STCMST   Teacher master
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls STC887 directly (no CLP, no entry authority check).
2. Start-up resolves the user context and defaults the month to the latest and the
   eligibility flag to 'Y'; the first list loads.
3. Enter runs the validation gates, then reloads on change; Cmd02 opens the teacher
   search and resets the eligibility flag when a new teacher is picked.
4. Each candidate record passes the eligibility filter, then the school-authority
   check (silent skip on failure); survivors are formatted (name via ARR004, paid
   amount summed from code-'M' details) and contribute to the grand total.
5. Sel letters open the viewer programs or email a PDF; Cmd01 exits. Nothing is ever
   written.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu calls STC887 directly, no CLP] --> B[Resolve user context: MENUPRF, SCHUALL1, GLCNTL, SYSEMP]
    B --> C[Default month = latest in STCTPH, Eligible flag = Y]
    C --> D[SCRN1 opens]
    D --> E{User action}
    E -- Cmd01 Return --> F[Program ends]
    E -- Cmd02 Search Teacher --> G[STC501 teacher search]
    G --> H{New teacher picked?}
    H -- yes --> I[Reset eligible flag to blank, reload] --> D
    H -- no --> D
    E -- Enter --> J{Teacher blank and month zero?}
    J -- yes --> K[Error ERR3, redisplay] --> D
    J -- no --> L{Month calendar check SGM525, year range DAT506}
    L -- fail --> M[Error messages, redisplay] --> D
    L -- ok --> N{Eligible flag blank, Y or N?}
    N -- no --> O[Error ERR2, redisplay] --> D
    N -- yes --> P{Criteria changed?}
    P -- yes --> Q[NEWOPT reload list] --> D
    P -- no --> R{Subfile empty?}
    R -- yes --> D
    R -- no --> S{Per row: eligibility filter, then SGM527 school authority}
    S -- skipped --> T[Record not shown, not counted]
    S -- shown --> U[ARR004 name, paid amount from code M details, grand total]
    E -- Sel I H C --> V[Call STC892 / STC567 / STC895 viewers] --> D
    E -- Sel P --> W{Email on file?}
    W -- no --> X[Error ERR4, redisplay] --> D
    W -- yes --> Y[Call STC891CL with row keys and email] --> D
```

---

## 6. Decision Logic

### 6.1 Search-Mode Decision (indicator 71)

Teacher# present -> keyed mode: SETLL STCTPHL1 on (teacher, month), READE the
teacher-keyed view. Teacher# blank -> sequential mode: SETLL STCTPH at the month,
indicator 71 on, READE the base file forward.

### 6.2 Eligibility Filter Decision

Flag 'Y': entitled amount (STPETA) = 0 -> skip. Flag 'N': STPETA > 0 -> skip. Blank:
no filter.

### 6.3 Authority Decision (per record, found-teacher branch only)

Record school = 150 AND user default school = 150 -> allow. Otherwise SGM527(user#,
school#) -> status; status <> 'Y' -> skip. On teacher-master chain FAILURE the whole
branch (authority + name) is bypassed and the row lists with a blank name.

### 6.4 Paid-Amount Decision

Detail records for (teacher, month) are read; each chains STCPRD; only payment code
'M' amounts are added.

---

## 7. State Transitions

| State | Meaning | Entered by | Exited by |
|---|---|---|---|
| Defaulted list | Latest month, eligible-only | Initialisation NEWOPT | Criteria entry / validation |
| Searched list | Loaded from entered criteria | NEWOPT after validation/change | New criteria / Sel action |
| All-records list | Eligibility flag reset to blank after teacher search | Cmd02 handler | New criteria / Sel action |
| Viewer context | A viewer program runs for a row | Sel I/H/C/P | Viewer returns; marker cleared |
| Exited | Program ended | Cmd01 | -- |

---

## 8. Business Rules

### BR-001: No CLP Wrapper and No Module-Level Authority Check

**Rule:** The module has no CL controller and performs no SGM580 check. Access is
governed by the calling menu and IBM i object authority; record-level school access IS
enforced during listing (BR-007).

Source: staged folder contains only STC887.RPG and STC887FM.DSPF; no authority-program
call at start-up.

### BR-002: The Signing-On User Is Resolved at Start-Up

**Rule:** At start-up: profile name (SDS 254-263) -> MENUPRF for the internal user
number (0 if not found); -> SCHUALL1 for the default school; GLCNTL first record for
the company number; SYSEMP (company + staff) for the email address (used only by the
'P' selection).

Source: STC887.RPG lines 43-65.

### BR-003: Defaults -- Latest Process Month and Eligible-Only

**Rule:** The Process Yr/Mth defaults to the latest (highest) month in STCTPH (SETGT
*HIVAL + READP); the eligibility flag defaults to 'Y'.

Source: STC887.RPG lines 81-90.

### BR-004: Search Input Validation

**Rule:** (1) Both keys blank -> ERR,3. (2) Non-zero month is converted to a
first-of-month date and checked by SGM525 (ERR,1) then DAT506 (its own message).
(3) Eligibility flag must be blank/Y/N (ERR,2).

Source: STC887.RPG lines 116-178; message table lines 421-425.

### BR-005: Two Search Modes

**Rule:** Teacher# present -> keyed read via STCTPHL1 at (teacher, month). Teacher#
blank -> sequential read of STCTPH from the entered month (indicator 71).

Source: STC887.RPG lines 274-291 (NEWOPT), 312-313 (READE selection).

### BR-006: Eligibility Filter -- Y / N / Blank

**Rule:** 'Y' lists only records with a non-zero entitled amount; 'N' only records with
a zero entitled amount; blank lists all.

Source: STC887.RPG lines 316-324.

### BR-007: Per-Record School Access Authority

**Rule:** School 150 + default school 150 -> allow. Otherwise SGM527(user#, school#);
status not 'Y' -> the record is silently skipped (no row, no total contribution).

Source: STC887.RPG lines 333-346.

### BR-008: Teacher Name Assembly and the Chain-Failure Bypass

**Rule:** On a successful STCMST chain, the 40-char name is assembled by ARR004 from
the three name parts. On chain failure the found-block -- including the authority
check -- is skipped: the row lists with a blank name and IS counted in the grand total.
Documented as-written.

Source: STC887.RPG lines 326-355 (N90 DO block; ENDDO at 355; authority check inside).

### BR-009: Row Content and the Paid Amount Calculation

**Rule:** Each row shows month, teacher#, name, 3-month average hours, commission
amount, token %, entitled amount, and paid amount. The paid amount sums the amounts of
detail records (STCTPDL1 for teacher + month) whose chained payment record (STCPRD)
has payment code 'M'.

Source: STC887.RPG lines 357-382.

### BR-010: Grand Total of Entitled Token Amounts

**Rule:** GTPETA accumulates the entitled amount of every record that passes the
eligibility filter AND the authority check; records skipped for authority are NOT
counted, but records listed due to a failed teacher-master chain ARE counted (BR-008).
Reset to zero on every reload. Displayed on the footer in currency format.

Source: STC887.RPG lines 343-344 (skip before accumulation), 371 (ADD STPETA GTPETA),
287 (zeroing); modification log line 10.

### BR-011: Sel Column Actions -- I, H, C, P

**Rule:** 'I' -> STC892; 'H' -> STC567 (flag 'I'); 'C' -> STC895; 'P' -> email check
then STC891CL (batch '00000000', teacher, month, start month, end month, email); a
blank email blocks 'P' with ERR,4. Any other character is silently cleared.

Source: STC887.RPG lines 202-258.

### BR-012: Teacher Search (Cmd02) Resets the Eligibility Filter

**Rule:** Cmd02 opens STC501. A changed teacher number resets the eligibility flag to
blank and reloads; an unchanged/cancelled search does nothing.

Source: STC887.RPG lines 103-114.

### BR-013: The Module Is Strictly Read-Only

**Rule:** All database files are opened for input only. The only external effect of a
selection is the call to another program.

Source: STC887.RPG lines 12-24; no WRITE/UPDATE/DELT operations.

---

## 9. User Stories

### US-001 | Browse Token Payment Positions by Teacher and/or Process Month

**As a** Payroll Administration user,
**I want to** list teacher token payment positions for a teacher and/or a process
year/month,
**so that** I can check each teacher's token incentive position for that month.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**

- Given the module opens, then Process Yr/Mth defaults to the latest process month and
  the eligibility flag defaults to 'Y'; the list loads automatically (12 rows/page).
- Given I enter criteria and press Enter, then the list clears and reloads.
- Given a listed record, then the row shows month, teacher#, name, 3-month average
  hours, commission amount, token %, entitled amount, and paid amount (sum of
  code-'M' detail amounts).
- Given both keys blank, then the search is rejected with ERR,3.
- Given a teacher is entered, then the teacher-keyed view is used; month-only searches
  read sequentially from that month.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-009

### US-002 | Filter by Eligibility

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**

- Given flag 'Y', only non-zero entitled amounts are listed; 'N', only zeros; blank,
  all.
- Given an invalid flag value, then ERR,2 is shown and the list is not reloaded.

**Business Rules Covered:** BR-004, BR-006

### US-003 | See the Grand Total of Entitled Token Amounts

**Priority:** P2 -- Nice to Have | **Confidence:** High

**Acceptance Criteria:**

- Given the list loads, then the footer shows the accumulated entitled amount of every
  record that passed the eligibility and authority filters, in currency format.
- Given a reload, then the total resets and recomputes.
- Given a failed teacher-master chain, then the record lists with a blank name and IS
  counted (as written).

**Business Rules Covered:** BR-008, BR-010

### US-004 | Open the Detail, Teaching-Hours, or Token-Commission Viewer

**Priority:** P1 -- Should Have | **Confidence:** Medium (viewers not staged)

**Acceptance Criteria:**

- Given Sel 'I'/'H'/'C', then STC892 / STC567 (flag 'I') / STC895 opens with the row's
  teacher, month, start month, and end month; the marker is cleared afterwards. Viewer
  behaviour: Unable to determine from source code.

**Business Rules Covered:** BR-011

### US-005 | Email the Token Commission List as a PDF

**Priority:** P1 -- Should Have | **Confidence:** Medium (STC891CL not staged)

**Acceptance Criteria:**

- Given Sel 'P' with an email on file, then the row keys (batch '00000000') and email
  are passed to STC891CL.
- Given no email on file, then ERR,4 "Your email not found, not able to print PDF
  file." is shown and no call is made.

**Business Rules Covered:** BR-002, BR-011

### US-006 | Records I Am Not Authorised For Are Withheld

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**

- Given a record fails the SGM527 school check, then it is silently skipped (no row, no
  total contribution); school-150/default-150 pairs are always allowed.
- Given a failed teacher-master chain, then the authority check is bypassed and the row
  lists with a blank name (as written).

**Business Rules Covered:** BR-007, BR-008

### US-007 | Search a Teacher and Exit at Any Time

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**

- Given Cmd02, then STC501 opens; a changed teacher resets the flag to blank and
  reloads; cancelling does nothing.
- Given Cmd01, then the program ends.
- Given the module is read-only, then leaving it never changes any data.

**Business Rules Covered:** BR-012, BR-013, BR-001

---

## 9A. Embedded ERD (Business View)

> **Module:** Teacher Token Payment Enquiry (STC887)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCTPH (+ views STCTPHL1, STCTPDL1), STCPRD, STCMST, MENUPRF, SCHUALL1, GLCNTL, SYSEMP, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Token Payment Header | STCTPH (view STCTPHL1) | SCSRC | Teacher# + Process Yr/Mth (via views); base definition not staged | Central -- the listed records |
| Payment Detail | STCTPDL1 (logical; base not staged) | SCSRC | Teacher# + Process Yr/Mth | Detail records per teacher/month |
| Payment Record | STCPRD | SCSRC | Batch# + Sequence# | Payment code + amount for the paid-amount sum |
| Teacher Master | STCMST | SCSRC | Teacher# | Name parts, school number |
| User Profile | MENUPRF | SCSRC | Profile name | Internal user number |
| School User All-List | SCHUALL1 | SCSRC | User# | Default school |
| General Control | GLCNTL | SCSRC | (first record) | Company number |
| Employee Master | SYSEMP | SCSRC | Company# + Staff# | Email address |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAYMENT_HEADER {
        numeric TeacherNumber
        numeric ProcessYearMonth
        numeric EntitledTokenAmount
        numeric TokenPercent
        numeric AvgHours3Months
        numeric CommissionAmount
        numeric StartMonth
        numeric EndMonth
    }
    PAYMENT_DETAIL {
        numeric TeacherNumber
        numeric ProcessYearMonth
        string DetailKeyBatch
        numeric DetailKeySequence
    }
    PAYMENT_RECORD {
        string BatchNumber
        numeric SequenceNumber
        string PaymentCode
        numeric PaymentAmount
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string SchoolNumber
        string FirstName
        string LastName
        string OtherNames
    }
    SCHOOL_USER {
        numeric UserNumber PK
        numeric DefaultSchool
    }
    EMPLOYEE_MASTER {
        numeric CompanyNumber
        numeric StaffNumber
        string EmailAddress
    }
    TOKEN_PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "has detail records"
    PAYMENT_DETAIL }o--|| PAYMENT_RECORD : "chains by batch and sequence"
    TOKEN_PAYMENT_HEADER }o--|| TEACHER_MASTER : "teacher"
    TOKEN_PAYMENT_HEADER }o--|| SCHOOL_USER : "school authority check"
    EMPLOYEE_MASTER ||--|| TOKEN_PAYMENT_HEADER : "owner context at start-up"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Token Payment Header (STCTPH / STCTPHL1)

**Purpose:** One record per teacher per process month. Access: SETGT *HIVAL + READP at
start-up; keyed position + READE via STCTPHL1 (teacher + month) or sequential READE on
the base file from the entered month.

> **Gap:** STCTPH / STCTPHL1 definitions not staged. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STPTCH | Numeric 5,0 | Key (via view) | Listed; chained against Teacher Master |
| Process Year/Month | STPPYM | Numeric 6,0 | Key (via view) | MM/YYYY on screen |
| Entitled Token Amount | STPETA | Numeric 7,2 | -- | Eligibility filter; grand-total source |
| Token Percent | STPTRA | Numeric 4,2 | -- | % edit |
| 3-Month Avg Hours | STPAHR | Numeric 5,2 | -- | Displayed |
| Commission Amount | STPACA | Numeric 7,2 | -- | $ edit |
| Start/End Month | STPSYM / STPEYM | Numeric 6,0 | -- | Hidden; viewer keys |
| Join/Quarter Dates | STJDAT / STQDAT | Numeric 8,0 | -- | Hidden row keys |
| Payment Code Date/Time | STPCDT / STPCTI | Numeric | -- | Hidden row keys |
| Threshold Hours | STPTHR | Numeric 5,2 | -- | Hidden |
| Commission % | STPPCA | Numeric 7,2 | -- | Hidden |
| School Number | STCSTR | Numeric 3,0 | -- | Authority-check input (150 special case) |

#### 9A.3.2 Payment Detail (STCTPDL1) and Payment Record (STCPRD)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher # / Process Month | (view keys) | Numeric | Key of STCTPDL1 | Definition not staged |
| Batch # / Sequence | STDBTH / STDBSQ | Char 8 / Numeric | Key of STCPRD (KPRD) | Chain into payment record |
| Payment Code | STPPCF | Char 1 | -- | 'M' contributes |
| Payment Amount | STPAMT | Numeric | -- | Added when code = 'M' |

STCPRD staged copy: `_SUBPROGRAMS\STCPRD.pf`.

#### 9A.3.3 Teacher Master (STCMST)

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (match) | Numeric 5,0 | PK | Chain target |
| School Number | STCSTR (record) | Numeric 3,0 | -- | SGM527 input |
| First/Last/Other Name | STFNAM / STLNAM / STONAM | Char 12/16/16 | -- | ARR004 inputs |

#### 9A.3.4 Start-Up Context Files

| Entity | File | Key fields used |
|---|---|---|
| User Profile | MENUPRF | Profile name -> MENUSR (user number; 0 if not found) |
| School User All-List | SCHUALL1 | User# -> STRNUM (default school) |
| General Control | GLCNTL | First record -> GLCMP# (company) |
| Employee Master | SYSEMP | Company# + Staff# -> EMPMAL (email) |

#### 9A.3.5 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Char 40 | SCRN1 row 1 (REFFLD) |
| Screen Title | CTLSCR | Char 78 | SCRN3 row 22 (REFFLD) |

### 9A.4 Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Token Payment Header | Payment Detail | STCTPH -> STCTPDL1 | One-to-many | Confirmed | Detail read at (teacher, month) per listed row. |
| R-002 | Payment Detail | Payment Record | STCTPDL1 -> STCPRD | Many-to-one | Confirmed | Code 'M' amounts sum to the paid amount. |
| R-003 | Token Payment Header | Teacher Master | STCTPH -> STCMST | Many-to-one | Confirmed (with bypass quirk) | Name + school; chain failure bypasses authority check and blanks the name. |
| R-004 | Token Payment Header | School authority | STCTPH -> SGM527 | Record-level gate | Confirmed | Per-record check; 150/150 special case. |
| R-005 | Employee Master | Run context | SYSEMP | One-to-one at start-up | Confirmed | Email for the 'P' selection. |
| R-006 | System Control | Screen text | MENUCTL | n/a | Confirmed | Header/footer. No writes. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Two search modes | Teacher-keyed view vs sequential from month (indicator 71). |
| Default to latest | *HIVAL SETGT + READP for the latest process month. |
| Paid amount | Sum of code-'M' detail amounts per row. |
| Grand total | GTPETA accumulates after the authority check; reset per reload. |
| Authority gate | SGM527 per record; silent skip; 150/150 special case. |
| Read-only module | All files IF; no writes. |
| Chain-failure bypass | STCMST failure skips authority check and name assembly (as written). |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Core file definitions not staged | STCTPH, STCTPHL1, STCTPDL1, SYSEMP. | Migration risk |
| Viewer programs not staged | STC892, STC895, STC891CL. | Completeness risk |
| Chain-failure bypass | Authority check skipped when the teacher-master chain fails. | Confidentiality risk |
| No page-limit test | LDSFLE lacks a visible page-full test. | Verify paging behaviour |
| Shared utilities | DAT506/507/508, SGM525, SGM527, ARR004, STC501. | Deployment dependency |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher# blank AND Process Yr/Mth zero | At least one search key | ERR,3 at row 21; indicator 21 highlight; redisplay |
| V-002 | SCRN1 | Process Yr/Mth (non-zero) | Valid first-of-month calendar date (SGM525) | ERR,1; indicator 21; redisplay |
| V-003 | SCRN1 | Process Yr/Mth (non-zero) | Year range (DAT506) | DAT506's own message; indicator 21; redisplay |
| V-004 | SCRN1 | Eligibility flag | Blank, Y, or N | ERR,2; redisplay (no highlight) |
| V-005 | Row level | Sel 'P' | Email address exists (SYSEMP) | ERR,4; marker cleared; redisplay |
| V-006 | Record level | School access (SGM527) | User authorised for the record's school | Record silently skipped |

---

## 11. Business Objects

| Object | Type | Role |
|---|---|---|
| Token payment position | STCTPH record | The data being enquired |
| Payment detail / record | STCTPDL1 + STCPRD | Paid-amount computation |
| Teacher register | STCMST | Name + school authority |
| User context | MENUPRF / SCHUALL1 / GLCNTL / SYSEMP | Start-up identity, school, company, email |
| System control record | MENUCTL | Screen text |

---

## 12. Database Analysis

### 12.1 STCTPH / STCTPHL1 -- Token Payment Header

Keyed file (input-only). Access patterns: (1) SETGT *HIVAL + READP backwards at
start-up for the latest month; (2) SETLL + READE via the teacher-keyed view at
(teacher, month); (3) SETLL + sequential READE on the base file from the entered month.
Fields used: see 9A.3.1. Full layout: Unable to determine from source code.

### 12.2 STCTPDL1 / STCPRD -- Payment Detail and Record

STCTPDL1 (logical, keyed by teacher + month): SETLL + READE forward per listed row.
STCPRD (keyed, staged copy in _SUBPROGRAMS): CHAIN per detail on batch + sequence;
code 'M' amounts sum into the paid amount.

### 12.3 Supporting Files

STCMST (chain by teacher#), MENUPRF (chain by profile name), SCHUALL1 (chain by user#),
GLCNTL (first record), SYSEMP (chain company + staff), MENUCTL (chain key 1). All
input-only.

### 12.4 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TOKEN_PAYMENT_HEADER {
        numeric TeacherNumber
        numeric ProcessYearMonth
        numeric EntitledTokenAmount
        numeric TokenPercent
        numeric AvgHours3Months
        numeric CommissionAmount
        numeric StartMonth
        numeric EndMonth
    }
    PAYMENT_DETAIL {
        numeric TeacherNumber
        numeric ProcessYearMonth
        string DetailKeyBatch
        numeric DetailKeySequence
    }
    PAYMENT_RECORD {
        string BatchNumber
        numeric SequenceNumber
        string PaymentCode
        numeric PaymentAmount
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string SchoolNumber
        string FirstName
        string LastName
        string OtherNames
    }
    SCHOOL_USER {
        numeric UserNumber PK
        numeric DefaultSchool
    }
    EMPLOYEE_MASTER {
        numeric CompanyNumber
        numeric StaffNumber
        string EmailAddress
    }
    TOKEN_PAYMENT_HEADER ||--o{ PAYMENT_DETAIL : "has detail records"
    PAYMENT_DETAIL }o--|| PAYMENT_RECORD : "chains by batch and sequence"
    TOKEN_PAYMENT_HEADER }o--|| TEACHER_MASTER : "teacher"
    TOKEN_PAYMENT_HEADER }o--|| SCHOOL_USER : "school authority check"
    EMPLOYEE_MASTER ||--|| TOKEN_PAYMENT_HEADER : "owner context at start-up"
```

---

## 13. Data Flow

1. SDS (profile name) -> MENUPRF -> INUSR#; SCHUALL1 -> DEFSCH; GLCNTL -> CMP#;
   SYSEMP -> SMAIL.
2. STCTPH (*HIVAL/READP) -> default month; STCTPHL1 or STCTPH reads -> candidate rows.
3. Per row: STPETA filter; STCSTR + INUSR# -> SGM527 -> status; STPTCH -> STCMST ->
   name parts -> ARR004 -> TNAME1 (40); header fields -> row fields; STCTPDL1 +
   STCPRD ('M') -> paid amount; STPETA -> GTPETA.
4. Row keys (hidden) -> viewer programs (STC892 / STC567 / STC895) or STC891CL (with
   SMAIL) on Sel.
5. No data flows back from the viewers; no files are written.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control Record

- Entry fields: Teacher# (row 4, col 26, 5-digit, turquoise, underlined); Process
  Yr/Mth (row 4, col 54, MM/YYYY); Sel Eligible records (row 5, col 26). 'OR' between
  the two search keys (row 4, col 33).
- Display: 'STC887-1', system name, date/time, title, eligibility hint, column headings
  (rows 6-7: Sel / Month / Teacher#/Name / 3-Mths Avg Hrs / Comm. Amt / Token% /
  Entitled Amt / Paid Amt).
- Indicator 21: reverse-image + protect across the entry row (validation highlight).
- Subfile control: size 13, page 12, SFLRCDNBR SFSTRT; display N50+N51; clear 50.

### 14.2 SCRN2 -- Detail Row (row 8)

| Column | Field | Format | Business meaning |
|---|---|---|---|
| 2 | Sel | 1 char, underlined | I / H / C / P selection |
| 8 | Month | MM/YYYY | Process month |
| 12 | Teacher# | 5-digit, yellow | Teacher |
| 18 | Name | 17 chars | Teacher name (ARR004, first 17 chars) |
| 36 | Avg Hrs | 5.2, pink | 3-month average hours |
| 43 | Comm. Amt | 7.2 $, blue | Commission amount |
| 54 | Token% | 4.2 %, yellow | Token percentage |
| 62 | Entitled Amt | 7.2 $ | Entitled token amount |
| 72 | Paid Amt | 7.2 $, pink | Paid amount (code-'M' sum) |

Hidden fields carry the row keys for the viewers: YTPTCH, YTPPYM, YTPSYM, YTPEYM,
YTPNAM, YTJDAT, YTQDAT, YTPTHR, YTPPCA, YTPCDT, YTPCTI.

### 14.3 SCRN3 -- Footer

System title (row 22); ERROR (row 21, col 11, red, 60 chars); GTPETA (row 20, col 60,
$, reverse video); 'Cmd 01 = Return' (row 23); 'Cmd 02 = Search Teacher' (row 24);
selection hints (rows 23-24, blue).

---

## 15. Reports

None. The module has no print of its own; the 'P' selection delegates PDF delivery to
STC891CL (not staged -- Unable to determine from source code).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called for | Availability |
|---|---|---|
| STC501 | Teacher search (Cmd02) | Available (SCSRC; staged copy in _SUBPROGRAMS) |
| SGM527 | School access authority (per record) | Available (staged in _SUBPROGRAMS) |
| ARR004 | Name assembly | Available (staged in _SUBPROGRAMS\ARR004.rpg) |
| STC892 | Detail viewer (Sel 'I') | Not found |
| STC567 | Teaching hours enquiry (Sel 'H') | Available (staged module folder STC567_Teacher_Teaching_Hours_Enquiry) |
| STC895 | Token commission viewer (Sel 'C') | Not found |
| STC891CL | Email PDF (Sel 'P') | Not found |
| DAT508 | System date with century | Available (staged in _SUBPROGRAMS\DAT508.rpg) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| SGM525 | Calendar date check | Available (staged in _SUBPROGRAMS\SGM525.rpg) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS\DAT506.rpg) |

### 16.2 Display Files

| File | Record formats | Notes |
|---|---|---|
| STC887FM | SCRN1 (SFLCTL), SCRN2 (subfile), SCRN3 (footer) | 24x80, CF01+CF02, CHANGE(02), KEEP, MSGLOC(24) |

---

## 17. Error Handling

Four compile-time messages, all assigned, shown in red at SCRN3 row 21:

| ID | Text | Trigger |
|---|---|---|
| ERR,1 | "Process Yr/Mth must be in YYYYMM format." | SGM525 invalid |
| ERR,2 | "Pls enter Y (YES) or N (No) or Blank for all." | Bad eligibility flag |
| ERR,3 | "Process Yr/Mth must be input if teacher # is blank." | Both keys blank |
| ERR,4 | "Your email not found, not able to print PDF file." | Sel 'P' without email |

DAT506 writes its own year-range message into the same field. There is no file/authority
error handling; standard IBM i job messages would surface -- Unable to determine from
source code.

---

## 18. Security

No entry authority check (no CLP, no SGM580). Protection is record-level: SGM527 school
authority per record, with silent skipping and a 150/150 special case. Known weakness:
a failed teacher-master chain bypasses the check (BR-008). All database access is
read-only. The 'P' selection exposes the user's registered email to STC891CL.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu] --> STC887[STC887 main program]
    STC887 --> STC501[STC501 teacher search]
    STC887 --> SGM527[SGM527 authority check, per record]
    STC887 --> ARR004[ARR004 name assembly, per record]
    STC887 --> STC892[STC892 detail viewer, Sel I]
    STC887 --> STC567[STC567 teaching hours, Sel H]
    STC887 --> STC895[STC895 commission viewer, Sel C]
    STC887 --> STC891CL[STC891CL email PDF, Sel P]
    STC887 --> DAT508[DAT508 system date]
    STC887 --> DAT507[DAT507 date conversion]
    STC887 --> SGM525[SGM525 calendar check]
    STC887 --> DAT506[DAT506 year range check]
```

| Level | Program | Notes |
|---|---|---|
| 0 | Menu | Calls STC887 directly (no CLP) |
| 1 | STC887 | Main program |
| 2 | STC501, SGM527, ARR004, STC892, STC567, STC895, STC891CL | Called per action/record |
| 3 | DAT508, DAT507, SGM525, DAT506 | Shared utilities |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    STC887[STC887 RPG] --> STC887FM[STC887FM display file]
    STC887 --> STCTPH[STCTPH + STCTPHL1 header]
    STC887 --> STCTPDL1[STCTPDL1 detail logical]
    STC887 --> STCPRD[STCPRD payment record]
    STC887 --> STCMST[STCMST teacher master]
    STC887 --> MENUPRF[MENUPRF user profile]
    STC887 --> SCHUALL1[SCHUALL1 school all-list]
    STC887 --> GLCNTL[GLCNTL general control]
    STC887 --> SYSEMP[SYSEMP employee master]
    STC887 --> MENUCTL[MENUCTL control file]
    STC887 --> STC501[STC501]
    STC887 --> SGM527[SGM527]
    STC887 --> ARR004[ARR004]
    STC887 --> UTIL[DAT508 DAT507 SGM525 DAT506]
```

---

## 21. Logical Architecture

Presentation layer: STC887FM (subfile + footer). Application layer: STC887 (single RPG
program; subroutines NEWOPT / LDSFLE / INTDAT) called directly by the menu. Data layer:
nine input-only disk files. Integration layer: seven called programs (search, authority,
name assembly, three viewers, one email PDF) plus four shared date utilities. No
persistence, no batch, no messaging.

---

## 22. Diagram Index

| Figure | Description | Location |
|---|---|---|
| Figure 1 | Process flow | Section 5.2 |
| Figure 2 | Component dependency | Section 20 |
| Figure 3 | Program call hierarchy | Section 19 |
| Figure 4 | ERD | Section 9A.2 and 12.4 |

---

## 23. Technical Observations

### 23.1 Code Complexity

Moderate-high. 425 lines; three subroutines; two access modes over the header; per-row
detail summation; six external program calls; four error messages.

### 23.2 Notable Patterns

- Same subfile skeleton as sibling enquiries, extended with a Sel column driving viewer
  calls.
- Start-up user-context resolution (profile -> user# -> default school -> company ->
  email) is a recurring pattern in this family.
- Grand-total feature added 02/10/2024 (modification log line 10).

### 23.3 Missing Documentation

- STCTPH, STCTPHL1, STCTPDL1, SYSEMP definitions not staged; field semantics inferred
  from usage and screen labels.
- STC892, STC895, STC891CL not staged; their behaviour is undocumented.

### 23.4 Commented-out / Removed Code and Quirks

- Line 36 header marker ("DATE - YYYYMMDD") and line 333-334 comment ("Move from check
  before read teacher master to after read / If user does not have sch access
  authority, not allow to view") document a deliberate move of the authority check
  inside the found-block -- which is also what creates the chain-failure bypass
  (BR-008). No column-7 '-' commented-out source lines were found.
- Quirk: LDSFLE increments SCRCTR (line 386) but never tests it against the page size;
  the read loop runs to end of file. Exact paging behaviour with more than 12 matching
  rows: Unable to determine from source code.
- Quirk: ERR,2 (bad eligibility flag) does NOT set indicator 21, so the field is not
  highlighted for that message.
- The 'P' handler clears then rebuilds a parameter area with batch number '00000000'
  (lines 236-245) -- the row has no batch number; the zero-filled value is what is
  passed to STC891CL.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| STCTPH | Token payment header (base) | Not found (not staged) |
| STCTPHL1 | Teacher-keyed logical view | Not found (not staged) |
| STCTPDL1 | Detail-keyed logical | Not found (not staged) |
| STCPRD | Payment records | Available (staged in _SUBPROGRAMS\STCPRD.pf) |
| STCMST | Teacher master | Not found (not staged) |
| MENUPRF | User profile | Available (staged in _SUBPROGRAMS\MENUPRF.pf) |
| SCHUALL1 | School user all-list | Available (staged in _SUBPROGRAMS\SCHUALL1.lf) |
| GLCNTL | General control | Available (staged in _SUBPROGRAMS\GLCNTL.pf) |
| SYSEMP | Employee master | Not found (not staged) |
| MENUCTL | System control | Available (CTLSRC) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| STC501 | Teacher search | Available (SCSRC; staged copy) |
| SGM527 | School authority check | Available (staged in _SUBPROGRAMS) |
| ARR004 | Name assembly | Available (staged in _SUBPROGRAMS\ARR004.rpg) |
| STC892 | Detail viewer | Not found |
| STC567 | Teaching hours enquiry | Available (staged module folder) |
| STC895 | Commission viewer | Not found |
| STC891CL | Email PDF | Not found |
| DAT508 / DAT507 / SGM525 / DAT506 | Date utilities | Available (staged or CTLSRC) |

### A.3 Display Files

| File | Availability |
|---|---|
| STC887FM | Available (staged in module folder) |

### A.4 Printer Files

None.

### A.5 Summary

| Category | Available | Not found |
|---|---|---|
| Database files | 6 | 4 |
| Programs | 7 | 3 |
| Display files | 1 | 0 |
| Printer files | 0 | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC887.RPG | 425 | 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887.RPG |
| STC887FM.DSPF | 120 | 01_SOURCE_FILE\STC887_Teacher_Token_Payment_Enquiry\STC887FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 document set generated from staged sources (S419 batch) |

---

## Appendix D: Program Call Matrix

### Menu (row only -- no CLP wrapper)

| CALL target | Purpose | Where staged |
|---|---|---|
| STC887 | Main program, called directly | Module folder (Available) |

### STC887.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | _SUBPROGRAMS\DAT508.rpg (Available) |
| DAT507 | Date format conversion | CTLSRC (Available (CTLSRC)) |
| SGM525 | Calendar date check | _SUBPROGRAMS\SGM525.rpg (Available) |
| DAT506 | Year-range check | _SUBPROGRAMS\DAT506.rpg (Available) |
| STC501 | Teacher search (Cmd02) | _SUBPROGRAMS (Available) |
| SGM527 | School authority (per record) | _SUBPROGRAMS (Available) |
| ARR004 | Name assembly (per record) | _SUBPROGRAMS\ARR004.rpg (Available) |
| STC892 | Detail viewer (Sel 'I') | Not found |
| STC567 | Teaching hours (Sel 'H') | STC567_Teacher_Teaching_Hours_Enquiry (Available) |
| STC895 | Commission viewer (Sel 'C') | Not found |
| STC891CL | Email PDF (Sel 'P') | Not found |

---

*End of STC887 Functional Specification -- Business View v2.0*
*Traced to local staged sources: STC887.RPG, STC887FM.DSPF*
*Document standard: Business View v2 | December 2026*