# SXM599 -- HG Grade Exam Result Notice Letter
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A.5 / 12.7 |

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

The HG Grade Exam Result Notice Letter module (S511) lets an authorised school
administration user print examination result notification letters for the Yamaha Higher
Grade (HG) exams, so candidates are notified to collect their results (exam rules
enclosed). The CLP wrapper SXM599CL performs the SGM580 school-user authority check
(user type 'SCH', minimum level 1, program reference 'SXM599') and then calls SXM599.
The panel validates the exam code (must exist in the exam master, must be registered in
the exam candidate register, must be category 'HG') and the exam period (YYYYMM,
format- and year-range-checked), lists the printable batches (confirmed status, matching
period) with school name and confirmed-candidate counts, and on Accept hands 'X' marked
lines to the batch submission program SXM605CL and the first 'I' marked line to the
individual print program SXM606. Alternate commands print by candidate number (SXM592)
or by school (SXM593). The module targets OPM RPG III on IBM i (AS/400), fixed-format,
command-key driven.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM599.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599.RPG |
| SXM599CL.CLP | CLP wrapper (auth + call) | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599CL.CLP |
| SXM599FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599FM.DSPF |

### 1.2 Scope

**In scope:** CLP wrapper behaviour (auth), panel behaviour (validation, subfile load,
selection, per-line date validation, dispatch to the print programs).

**Out of scope (Not found or not staged):** SXM505, SXM592, SXM593, SXM605CL, SXM606
(behaviour: Unable to determine from source code); physical file definitions of all
database files (layouts inferred from usage only).

---

## 2. Program Overview

### 2.1 SXM599CL -- CLP Wrapper (primary entry)

Declarations: &FLAG, &INCNTR, &MINLVL (1), &NAME, &INNBR (0), &CMD, &STRNUM, &SPELVL,
&ASUSR, &PRGNM ('SXM599'), &USRLVL, &CANCOD, &BATCH (8,0, 0), &FRDTE (8,0, 0),
&TODTE (8,0, 0). Flow: RTVUSRPRF RTNUSRPRF(&ASUSR); CALL SGM580 with
('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); if &CANCOD is
not 'OK' go to END; otherwise CALL SXM599 with (&BATCH &FRDTE &TODTE) -- all three
initialised to zero.

### 2.2 SXM599.RPG -- Panel Program

OPM RPG, fixed format, ~560 lines. Entry PLIST takes batch number, From date and To
date (all zero from the CLP). Opens MENUCTL (chain key 1) and closes it; gets the
century-inclusive system date (DATE10 + DAT507 DMY->YMD). Loops on SCRN1: clears the
error line; Cmd01 exits; Cmd03 calls SXM505 then reloads; Cmd04 calls SXM592; Cmd05
calls SXM593; Cmd06 marks all non-zero-batch lines 'X'. Then the exam/period validation
block runs; field change (indicator 02) triggers NEWOPT (reposition and reload);
rollup (indicator 03) loads the next page; an empty subfile returns to the screen;
VALIDP checks the marks and per-line dates; Cmd07 (KG) walks the stored lines: 'I'
lines call SXM606 (clear mark, return to screen), 'X' lines call SXM605CL; after the
pass the program ends.

Subroutines: NEWOPT (SETLL SXMSDHL2 at exam number, clear subfile storage, load first
page), LDSFLE (read SXMSDHL2 forward; skip non-'C' status and mismatched period;
convert exam date; resolve school short name from TBLSTR; count confirmed SXMSDD rows
into the candidate count; write subfile line), VALIDP (per stored line: mark must be
blank/X/I; if X or I, validate From/To dates -- zero check, SGM525 format, SST510
range, DAT506 year range -- and From before To).

### 2.3 SXM599FM.DSPF -- Display File

SCRN2 (subfile: selection mark, batch number zero-suppressed, school short name, exam
date day-month-year, candidate count zero-suppressed, From date, To date; hidden host
fields include the store number and schedule date), SCRN1 (SFLCTL of SCRN2: subfile
size 12 / page 11, KEEP/BLINK/OVERLAY, ROLLUP, CHANGE; header 'SXM599', centre title,
Date, "Print Examination Results Notification", Time, exam code field, exam name,
exam period field "( YYYYMM )", screen date), SCRN3 (footer: CTLSCR, "Cmd 01 =
Return", "Cmd 07 = Accept", "Cmd 03 = Srch Exam", "Select with an 'X'", "View Detail =
'I'", 60-character red error line at row 21). DSPSIZ 24 x 80, CHGINPDFT(CS),
MSGLOC(24).

---

## 3. Functional Specification

### 3.1 Entry and authority
The menu calls SXM599CL. SGM580 authorises the school user (min level 1 for program
'SXM599'); an unsuccessful check ends the CLP before any screen. On success SXM599 is
called with zero batch/From/To parameters.

### 3.2 Exam selection and search
The user keys an 8-character exam code or presses Cmd03. Cmd03 calls the exam search
program SXM505, which returns the exam code. The code is validated: not blank, exists
in the exam master (name displayed), has a row in the exam candidate register, and the
category is 'HG'. The exam master's exam number becomes the position key for the batch
list.

### 3.3 Batch list loading
With exam number and period, NEWOPT positions SXMSDHL2 at the exam number and LDSFLE
reads forward: a row is listed only when its status is 'C' and the year-month of its
schedule date equals the entered period. Each line carries the batch number, exam date
(DMY), school short name (TBLSTR chain, blank on miss) and the count of confirmed
('C') detail rows from SXMSDD for that batch.

### 3.4 Selection and date entry
Lines are marked 'X' (batch print) or 'I' (individual view/print); Cmd06 marks all
non-zero-batch lines. For every marked line the user keys the line's collection From
and To dates (edit word space/space/space/space, zero-suppressed).

### 3.5 Accept processing
VALIDP walks the stored lines: any invalid mark, missing/invalid/out-of-range date, or
From-after-To rejects the pass with the line flagged. Then, per line in order: an 'I'
line calls SXM606 (batch, From, To), clears its mark, saves and returns to the screen;
an 'X' line calls SXM605CL (batch, From, To). When no line remains the program ends.

---

## 4. Logical Application Structure

- Presentation: SXM599FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM599CL (auth) + SXM599 (validation, subfile build, dispatch).
- Integration (all Not found in staging): SXM505 (search), SXM592 (by candidate),
  SXM593 (by school), SXM605CL (batch submit), SXM606 (individual).
- Shared services: SGM580, DATE10, DAT507, SGM525, DAT506, SST510, MENUCTL, TBLSTR.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: CLP auth -> open screen -> key/search exam -> validate exam
and period -> load batch subfile -> mark lines and key per-line dates -> accept -> per
line SXM605CL (X) / SXM606 (I) -> end (or return after an 'I').

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SXM599CL: SGM580 authority check] --> B{Authorised}
    B -->|no| Z0[End, no screen]
    B -->|yes| C[Open screen SXM599]
    C --> D{User action}
    D -->|Cmd01| Z[End program]
    D -->|Cmd03| E[Exam search SXM505, show exam name]
    E --> G[Load subfile batches for exam and period]
    D -->|Cmd04| H[Print by candidate number SXM592] --> C
    D -->|Cmd05| I[Print by school SXM593] --> C
    D -->|Cmd06| J[Select All: mark non-zero batch lines X] --> C
    D -->|keying| V{Exam code blank or unknown}
    V -->|yes| K1[Error, redisplay] --> C
    V -->|no| V2{Category is HG}
    V2 -->|no| K2[Error: HG only] --> C
    V2 -->|yes| V3{Period blank or invalid}
    V3 -->|yes| K3[Error, redisplay] --> C
    V3 -->|no| G
    G --> C
    D -->|Cmd07| W{Subfile has rows}
    W -->|no| C
    W -->|yes| W2{Any mark other than blank, X or I}
    W2 -->|yes| W3[Error 9, line flagged] --> C
    W2 -->|no| W4{Any X or I mark}
    W4 -->|none| C
    W4 -->|yes| W5{Per-line From/To dates valid and From before To}
    W5 -->|no| W6[Date error, redisplay] --> C
    W5 -->|yes| X{Line marked I}
    X -->|yes| P1[CALL SXM606 individual print] --> C
    X -->|no| P2{Line marked X}
    P2 -->|yes| P3[CALL SXM605CL with batch and dates] --> P4[Next line] --> P2
    P2 -->|no| P4
    P4 --> Z
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| CLP auth | SGM580 cancel code = 'OK' | CALL SXM599 | End CLP |
| Exam code | Not blank | Continue | Error 1, redisplay |
| Exam exists | SGMEXML1 chain hit | Name shown | Error 2, redisplay |
| Registered | SXMECA chain hit | Category read | Error 8, redisplay |
| Category | SXECAT = 'HG' | Continue | Error 11, redisplay |
| Period | Not zero | Validate format/range | Error 3, redisplay |
| Period format | SGM525 clear | Continue | Error 4, redisplay |
| Period year | DAT506 clear | Continue | Validator text, redisplay |
| Batch row status | SXSSTS = 'C' | Consider row | Skip row |
| Batch row period | YYMM of schedule date = entered period | List row | Skip row |
| School chain | TBLSTR hit | Short name shown | Name blank |
| Select All | Batch number <> 0 | Mark 'X' | Leave unmarked |
| Mark | Blank or 'X' or 'I' | Continue | Error 9, flag line |
| From date | Keyed, valid, in range | Continue | Errors 12/14/validator |
| To date | Keyed, valid, in range | Continue | Errors 13/14/validator |
| Date order | From <= To | Continue | Error 15 |
| Accept 'I' line | SEL = 'I' | CALL SXM606, return | Continue |
| Accept 'X' line | SEL = 'X' | CALL SXM605CL | Continue |

---

## 7. State Transitions

The panel holds no persistent state. Subfile lines transition blank -> marked ('X' or
'I') -> submitted (SXM605CL called, program ends) or cleared ('I' processed by SXM606,
mark cleared, line remains). The subfile is cleared and reloaded on every exam/period
change (NEWOPT) or rollup page (LDSFLE). Batch job states after submission are managed
by the not-staged print programs (Unable to determine from source code).

---

## 8. Business Rules

### BR-001: School-user authority is enforced before the screen is shown
The CLP retrieves the current user profile and calls the authority check program SGM580
with user type 'SCH', minimum level 1, and program reference 'SXM599'. If the returned
cancel code is not 'OK', the CLP ends and SXM599 is never opened.
Source: SXM599CL.CLP lines 23-32 (RTVUSRPRF, CALL SGM580, IF CANCOD <> 'OK' GOTO END, CALL SXM599).

### BR-002: An exam code is mandatory and must exist in the exam master
Before any other processing the program checks the exam code field. A blank code gives
the message "Exam Code must not be blanks !". A code that does not exist in the exam
master (SGMEXML1) gives "Exam Code does not exist, please check !". The matched exam
name is displayed beside the code.
Source: SXM599.RPG lines 156-173 (EXAM IFEQ *BLANKS, CHAIN SGMEXML1).

### BR-003: The exam must be registered in the exam candidate register
The exam number of the matched master row is chained into the exam candidate/application
register (SXMECA). If no row exists, the message "You have not select any item to print !"
is shown and the screen redisplayed.
Source: SXM599.RPG lines 175-180 (CHAIN SXMECA, error 8).

### BR-004: Only Yamaha Higher Grade (HG) exams may be printed
The two-character exam category from the candidate register (SXECAT) is compared with
the program's category table, whose single active element is 'HG'. Any other category
gives "Printing is only allowed for Yamaha Higher Grade Exam !". A second category
element and its AND-condition are commented out in the source, so 'HG' is the only
active category.
Source: SXM599.RPG lines 182-192 and table lines 554, 559-560 (MOVEL SXECAT; EXMCAT IFNE GRD,1; commented GRD,2 / ANDNE lines).

### BR-005: The exam period is mandatory and is validated by shared date utilities
A blank exam period gives "Exam Period must not be blank !". The period (YYYYMM) is
converted to a first-day-of-period date and checked by the date-format validator
(SGM525) -- failure gives "Exam Period not valid, please check !"-- then by the
year-range validator (DAT506), which returns its own error text.
Source: SXM599.RPG lines 196-234 (PERIOD IFEQ *ZERO, CALL SGM525, CALL DAT506).

### BR-006: The batch list is built from the exam schedule header file for the entered exam and period only
Positioning at the exam number in the exam schedule header file (SXMSDHL2), the program
reads forward, page by page. A row is listed only if its status is 'C' (confirmed) and
the year-month of its schedule date equals the entered exam period. Each listed line
shows the batch number, the exam date (converted to day-month-year), the school short
name resolved from the school master (TBLSTR) by the row's store number -- blank when
no school row is found -- and the candidate count (BR-007).
Source: SXM599.RPG lines 307-318 (NEWOPT, SETLL SXMSDHL2) and 322-386 (LDSFLE: SXSSTS IFNE 'C' skip, MYM IFNE PERIOD skip, CHAIN TBLSTR, DAT507).

### BR-007: The candidate count is the number of confirmed detail rows per batch
For each listed batch the program positions into the exam schedule detail file (SXMSDD)
at the batch number and counts every forward-read row whose detail status is 'C'.
Source: SXM599.RPG lines 362-372 (SETLL/READE SXMSDD, SXDSTS IFEQ 'C', ADD 1 CAND#).

### BR-008: Cmd06 Select All marks only lines that have a batch number
The Select All command walks the stored subfile lines and sets 'X' on every line whose
batch number is non-zero. (Lines with a zero batch number are never marked.)
Source: SXM599.RPG lines 138-152 (KF loop, SXSBCH IFNE 0, MOVEL 'X' SEL, UPDAT SCRN2).

### BR-009: Selection marks must be blank, 'X' or 'I'
On Accept, any subfile line whose mark is anything other than blank, 'X' or 'I' causes
the message "Please key in 'X' to SELECT !" and the line is flagged; nothing is
submitted.
Source: SXM599.RPG lines 392-404 (VALIDP: SEL IFNE ' ' ANDNE 'X' ANDNE 'I', error 9).

### BR-010: Collection dates are mandatory per marked line and are fully validated
For every line marked 'X' or 'I', the From date on that line must be keyed
("Payment From Date cannot be blank !") and the To date must be keyed
("Payment To Date cannot be blank !"). Each date is checked by the date-format
validator (SGM525, failure: "Invalid Date keyed in !"), by the date-range validator
SST510 (failure: the validator's own 40-character message) and by the year-range
validator (DAT506, its own error text).
Source: SXM599.RPG lines 406-512 (FRDTE/TODTE zero checks errors 12/13, CALL SGM525 error 14, CALL SST510, CALL DAT506).

### BR-011: The From date must be earlier than the To date
After conversion to year-month-day, a line whose From date is later than its To date is
rejected with "Payment From Date must be earlier than To Date !".
Source: SXM599.RPG lines 521-527 (FRDAT1 IFGT TODAT1, error 15).

### BR-012: Accept with no marks does nothing
If the subfile contains no 'X' or 'I' marks, Accept simply redisplays the screen
(no error message is produced).
Source: SXM599.RPG lines 260-262 (EXSR VALIDP, NKG GOTO START).

### BR-013: Each 'X' line submits one batch print job; the program ends after the pass
On Accept the program walks every stored line in sequence; for each 'X' line it calls
the batch submission program SXM605CL with the line's batch number, From date and To
date. When the pass is complete the program ends (returns to the menu).
Source: SXM599.RPG lines 283-298 (KG loop, SEL IFEQ 'X' CALL SXM605CL, GOTO END).

### BR-014: An 'I' line hands the line to the individual print program and returns
If the first line reached in the Accept pass is marked 'I', the program calls the
individual print program SXM606 with that line's batch number, From date and To date,
clears the 'I' mark, saves the subfile line and returns to the screen (so each 'I' is
processed one at a time on repeated Accepts).
Source: SXM599.RPG lines 272-281 (SEL IFEQ 'I' CALL SXM606, MOVEL *BLANK SEL, GOTO START).

### BR-015: Cmd03 searches the exam code and reloads the list
Cmd03 calls the exam search sub-program SXM505, which returns an exam code; the exam
name is resolved from the exam master and the subfile is reloaded for that exam.
Source: SXM599.RPG lines 98-117 (KC loop: CALL SXM505, CHAIN SGMEXML1, EXSR NEWOPT).

### BR-016: Alternate print entries by candidate number and by school
Cmd04 calls the print-by-candidate-number program SXM592 and Cmd05 calls the
print-by-school program SXM593, each as a direct sub-program call with no parameters
visible in this program.
Source: SXM599.RPG lines 122-133 (KD: CALL SXM592; KE: CALL SXM593).

---

## 9. User Stories

### US-001 | Search for an examination code and see its name

As a school administration user,
I want to search for an exam code and have its name displayed,
So that I am certain I am working on the right examination.

Acceptance Criteria:
- Cmd03 opens the exam search and returns an exam code (BR-015).
- The exam name beside the code is resolved from the exam master; a blank or unknown
  code is rejected with the specific error and the name cleared (BR-002).
- Only exams present in the exam candidate register proceed further
  ("You have not select any item to print !") (BR-003).
- Exams whose category is not 'HG' are rejected with "Printing is only allowed for
  Yamaha Higher Grade Exam !" (BR-004).

### US-002 | List the printable batches for an exam and period with candidate counts

As a school administration user,
I want the screen to list, for my chosen exam and exam period, every printable batch
with its school, exam date and the number of confirmed candidates,
So that I know exactly which result notices will be produced.

Acceptance Criteria:
- A blank exam period is rejected with "Exam Period must not be blank !" (BR-005).
- Invalid period format is rejected with "Exam Period not valid, please check !"; an
  out-of-range year shows the validator's own text (BR-005).
- The list shows only confirmed ('C') batch rows whose schedule year-month equals the
  entered period (BR-006).
- Each line shows the candidate count = number of confirmed detail rows for that batch
  (BR-007), and the school short name (blank if the school cannot be resolved) (BR-006).

### US-003 | Mark batches for printing, including Select All

As a school administration user,
I want to mark individual batches 'X' and 'I', or mark all at once,
So that I control which result notices are printed and how.

Acceptance Criteria:
- 'X' = batch print, 'I' = individual candidate view/print (screen help text).
- Cmd06 marks every line that has a batch number (lines with a zero batch number are
  not marked) (BR-008).
- Any other mark value is rejected with "Please key in 'X' to SELECT !" and the line
  is flagged; nothing is submitted (BR-009).
- Accept with no marks at all simply redisplays the screen (BR-012).

### US-004 | Key and validate per-batch collection dates

As a school administration user,
I want to key, on each marked batch line, the From and To dates of the collection
period, and be told immediately if they are wrong,
So that the notice letters carry the correct collection dates.

Acceptance Criteria:
- A marked line with a missing From date gives "Payment From Date cannot be blank !";
  a missing To date gives "Payment To Date cannot be blank !" (BR-010).
- Invalid calendar dates give "Invalid Date keyed in !"; out-of-range dates show the
  validator's own message (BR-010).
- A From date later than the To date gives "Payment From Date must be earlier than To
  Date !" (BR-011).
- Each failing line is flagged and the screen redisplayed; no printing is submitted.

### US-005 | Submit batch printing for all 'X' marked batches

As a school administration user,
I want Accept to hand every 'X' marked batch to the batch print submission program with
its batch number and collection dates,
So that the full set of result notice letters is produced in the background.

Acceptance Criteria:
- For each 'X' line, SXM605CL is called with the line's batch number, From date and To
  date, in subfile order (BR-013).
- After the pass, the program returns to the menu (BR-013).
- The printed content itself is produced by the (not-staged) print program: Unable to
  determine from source code.

### US-006 | View/print the notice for an individual candidate

As a school administration user,
I want to mark a single batch line 'I' and, on Accept, have the individual print
program called for that batch with its collection dates,
So that I can view or print the notice for an individual candidate on demand.

Acceptance Criteria:
- The first 'I' line reached is handed to SXM606 with batch number, From date and To
  date; its 'I' mark is then cleared and the screen redisplayed, so 'I' lines are
  processed one at a time (BR-014).
- SXM606's own screen/print behaviour: Unable to determine from source code (program
  not staged).

### US-007 | Use the alternate print entries (by candidate number, by school)

As a school administration user,
I want direct print commands by candidate number (Cmd04) and by school (Cmd05),
So that I can produce notices without walking the batch list.

Acceptance Criteria:
- Cmd04 calls the print-by-candidate-number program SXM592 (BR-016).
- Cmd05 calls the print-by-school program SXM593 (BR-016).
- Neither command shows footer help text on the screen, and both programs are not
  staged: their behaviour is Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** HG Grade Exam Result Notice Letter (SXM599CL / SXM599)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDHL2, SXMSDD, SXMECA, SGMEXML1, TBLSTR, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

All files are read-only for this module. The panel builds its batch selection subfile
from the exam schedule header file, counts candidates from the exam schedule detail
file, checks the exam against the exam candidate register and exam master, and
resolves school names from the school master.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Batch Header | SXMSDHL2 | SCSRC | Exam number (position key) | Central -- source of the printable batch subfile; status and schedule period filter the rows |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (position key) | Candidate counting per batch (confirmed rows only) |
| Exam Candidate Application Register | SXMECA | SCSRC | Exam number (chain) | Registration check and exam category ('HG') restriction |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (chain) | School short name on each batch line |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |

### 9A.2 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

#### 9A.2.1 Exam Schedule Batch Header (SXMSDHL2)

Register of exam batches per examination. The panel positions a read at the exam
number and lists qualifying batches into the subfile. File source not staged; fields
provable from SXM599.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXAMNO | Numeric (inferred) | Position key | SETLL/READE positioned at the exam number resolved from the exam code |
| Batch Number | SXSBCH | Numeric 6,0 (inferred) | Shown on the line | Displayed zero-suppressed; the value passed to the print programs; zero-batch lines are not Select-All-eligible |
| Batch Status | SXSSTS | Character 1 (inferred) | -- | Only 'C' rows are listed |
| Schedule Date | SXSDTE | Date 8 (YYMMDD, inferred) | -- | Year-month part must equal the entered exam period; full date shown as the exam date |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained into the school master for the short name |

#### 9A.2.2 Exam Schedule Detail (SXMSDD)

Candidate-level detail rows under a batch; used only to count confirmed candidates per
batch line. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (record key, position read) | Numeric 6,0 (inferred) | Position key | SETLL/READE at the batch number |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | Only 'C' rows are counted in the candidate count |

#### 9A.2.3 Exam Candidate Application Register (SXMECA)

Register proving that an examination has candidate entries and carrying the exam
category that gates this module. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (chain key, inferred) | Numeric 6,0 | PK (inferred) | Chained with the exam master's exam number |
| Exam Category | SXECAT | Character 2 (inferred) | -- | Must equal 'HG' (the single active element of the program's category table) |

#### 9A.2.4 Exam Master (SGMEXML1)

Register of examinations. Read-only; resolves the exam number and name from the exam
code keyed or found via the search command. File source not staged; fields provable
from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used as the position key into the batch register and the chain key into the candidate register |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed beside the code; blank when the master row is missing (error shown instead) |

#### 9A.2.5 School Master (TBLSTR)

School/store names. Chained by the batch row's school number; the short name is shown
on each subfile line. Layout Available (staged reference copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Store Number | (chain field) | Numeric | From the batch row's school number |
| Store Short Name | STSHRT | Character | Shown in the school column; blank when the chain misses |

#### 9A.2.6 System Control (MENUCTL)

Screen header/footer text. Read at program startup (chain key 1). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (SCRN1 row 1) |
| Screen Title | CTLSCR | Character 78 | Footer line (SCRN3 row 22) |

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Candidate Application | Exam Master | SXMECA -> SGMEXML1 | Many-to-one, read-only | Confirmed | The panel chains the candidate register by exam number to prove registration and read the category. |
| R-002 | Exam Schedule Batch | Exam Master | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | Batches are read positioned at the exam number resolved from the exam code. |
| R-003 | Exam Schedule Detail | Exam Schedule Batch | SXMSDD -> SXMSDHL2 | One-to-many, read-only | Confirmed (usage) | Candidate count = confirmed detail rows read from the batch position. |
| R-004 | Exam Schedule Batch | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | School short name per batch; blank when the chain misses. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Category gate is hard-coded | Only 'HG' is in the program's category table; the second table element and its AND-condition are commented out. |
| Two-level list/count | The subfile lists batches (SXMSDHL2); the candidate count is a separate positioned count over SXMSDD, so a batch with zero confirmed candidates still appears with count 0. |
| Best-effort school names | Missing school rows leave the school column blank without error. |
| Print output out of scope | This module writes no files; all notice printing is done by the not-staged programs SXM605CL, SXM606, SXM592, SXM593. |

### 9A.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    EXAM_CANDIDATE_APPLICATION {
        numeric ExamNumber FK
        string ExamCategory
    }
    EXAM_SCHEDULE_BATCH {
        numeric ExamNumber FK
        numeric BatchNumber
        string BatchStatus
        date ScheduleDate
        numeric SchoolNumber FK
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber FK
        string DetailStatus
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string CentreTitle
        string ScreenTitle
    }
    EXAM_CANDIDATE_APPLICATION }o--|| EXAM_MASTER : "belongs to exam"
    EXAM_SCHEDULE_BATCH }o--|| EXAM_MASTER : "batches per exam"
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "has candidate detail rows"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_MASTER : "held at school"
```

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMSDHL2, SXMSDD, SXMECA, SGMEXML1 layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |
| Print programs missing from mirror | SXM605CL, SXM606, SXM592, SXM593, SXM505 have no staged source. | Their ERD contribution cannot be documented |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Code | Must not be blank | "Exam Code must not be blanks !" (error 1), redisplay |
| V-02 | Exam Code | Must exist in the exam master | "Exam Code does not exist, please check !" (error 2), redisplay |
| V-03 | Exam code | Must have a row in the exam candidate register | "You have not select any item to print !" (error 8), redisplay |
| V-04 | Exam code | Category must be 'HG' | "Printing is only allowed for Yamaha Higher Grade Exam !" (error 11), redisplay |
| V-05 | Exam Period | Must not be blank | "Exam Period must not be blank !" (error 3), period flagged, redisplay |
| V-06 | Exam Period | Valid calendar first-day date (SGM525) | "Exam Period not valid, please check !" (error 4), redisplay |
| V-07 | Exam Period | Year inside accepted range (DAT506) | Validator's own error text, redisplay |
| V-08 | Selection marks | Only blank, 'X' or 'I' | "Please key in 'X' to SELECT !" (error 9), offending line flagged, redisplay |
| V-09 | Collection From Date (per marked line) | Must be keyed, valid date, in accepted range | Errors 12 / 14 / SST510 text / DAT506 text, line flagged, redisplay |
| V-10 | Collection To Date (per marked line) | Must be keyed, valid date, in accepted range | Errors 13 / 14 / SST510 text / DAT506 text, line flagged, redisplay |
| V-11 | Collection dates pair | From must be earlier than To | "Payment From Date must be earlier than To Date !" (error 15), redisplay |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam code / name | Input value | Selects the examination (master-resolved) |
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Batch selection line | Subfile line | Batch number, school, exam date, candidate count, mark, From/To dates |
| Batch print submission | Program call | SXM605CL with batch, From, To per 'X' line |
| Individual print | Program call | SXM606 with batch, From, To per 'I' line |
| Result notice letter | Output artifact | Produced by the not-staged print programs (content: Unable to determine from source code) |

---

## 12. Database Analysis

### 12.1 Exam Schedule Batch Header (SXMSDHL2)
Read positioned at the exam number, forward to page end; fields per section 9A.2.1.
No writes.

### 12.2 Exam Schedule Detail (SXMSDD)
Read positioned at each listed batch number for candidate counting; fields per section
9A.2.2. No writes.

### 12.3 Exam Candidate Application Register (SXMECA)
Chained by exam number for registration and category; fields per section 9A.2.3.
No writes.

### 12.4 Exam Master (SGMEXML1)
Chained by exam code for the number and name; fields per section 9A.2.4. No writes.

### 12.5 School Master (TBLSTR)
Chained by store number for the short name. No writes.

### 12.6 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen exam code -> SGMEXML1 chain (exam number, name) -> SXMECA chain (category
'HG' gate) -> SXMSDHL2 positioned read (batch lines, status 'C', period match) ->
TBLSTR chain (school short name) -> SXMSDD positioned count (candidate count) ->
subfile -> user marks + per-line From/To dates -> SXM605CL (per 'X': batch, From, To)
-> SXM606 (per 'I': batch, From, To) -> notice letters (not staged).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control screen
Program id 'SXM599' (row 1), centre title from MENUCTL, Date (row 1, century-inclusive
system date), title "Print Examination Results Notification" (row 2), Time (row 2,
yellow high-attribute), exam code field (row 4, 8-character alphanumeric, blankable)
with the resolved exam name (40 chars, pink) beside it, exam period field (row 5,
6-digit zero-suppressed numeric with "( YYYYMM )" hint), column labels (rows 7-8:
"Sel Batch School Examination Number <-Collection Period-->"), screen date (row 1,
right, edit word space/space/space/space). Subfile size 12, page 11, record-number
field drives the subfile start.

### 14.2 SCRN2 -- Batch selection subfile
11 rows per page. Columns: selection mark (position 9, blank/'X'/'I', red/pink
attributes when flagged), batch number (zero-suppressed numeric 6), school short name
(8 chars), exam date (day/month/year, blue), candidate count (zero-suppressed numeric
4, red), collection From date (space/space/space/space, red/pink), collection To date
(space/space/space/space, red/pink). Hidden host fields carry the store number and the
raw schedule date.

### 14.3 SCRN3 -- Footer
MENUCTL screen title (row 22), "Cmd 01 = Return", "Cmd 03 = Srch Exam", "Cmd 07 =
Accept", "Select with an 'X'", "View Detail = 'I'", and the 60-character red error
line (row 21).

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| HG Grade exam result notice letters (batch) | Not staged | SXM605CL (not staged) | Per 'X' batch with collection From/To dates. Content and spool layout: Unable to determine from source code. |
| Individual candidate notice (view/print) | Not staged | SXM606 (not staged) | Per 'I' batch with collection From/To dates. Content: Unable to determine from source code. |
| Print by candidate number | Not staged | SXM592 (not staged) | Cmd04 entry. Content: Unable to determine from source code. |
| Print by school | Not staged | SXM593 (not staged) | Cmd05 entry. Content: Unable to determine from source code. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM599CL | SGM580 | CALL | School-user authority check ('SCH', min level 1, PRGNM SXM599) | Available (staged _SUBPROGRAMS) |
| SXM599CL | SXM599 | CALL | Panel with zero batch/From/To | Available (staged, same folder) |
| SXM599 | DATE10 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SXM599 | DAT507 | CALL | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM599 | SXM505 | CALL (Cmd03) | Exam code search (returns exam code) | Not found |
| SXM599 | SXM592 | CALL (Cmd04) | Print by candidate number | Not found |
| SXM599 | SXM593 | CALL (Cmd05) | Print by school | Not found |
| SXM599 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM599 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM599 | SST510 | CALL | Date range validation (OPTIONS file) | Available (staged _SUBPROGRAMS) |
| SXM599 | SXM605CL | CALL (per 'X' line) | Batch print submission (batch, From, To) | Not found |
| SXM599 | SXM606 | CALL (per 'I' line) | Individual candidate print (batch, From, To) | Not found |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM599FM | SXM599 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages from the 15-row ERR table shown on the SCRN3
error line; indicators 21-25 flag the offending field/line (21 exam code, 22 exam
period, 23 mark, 24 From date, 25 To date). SST510 and DAT506 supply their own error
text. The CLP cancels silently on a failed SGM580 check (no message). The batch/
individual print programs are not staged; their error handling: Unable to determine
from source code.

---

## 18. Security

The CLP wrapper SXM599CL performs the standard school-user authority check: RTVUSRPRF
then CALL SGM580 with user type 'SCH', minimum level 1, program reference 'SXM599';
an unsuccessful cancel code ends the CLP before SXM599 opens. SXM599 performs no
further check. Whether SXM592/SXM593/SXM605CL/SXM606 re-check authority is Unable to
determine from source code (programs not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM599CL[SXM599CL CLP]
    SXM599CL --> SGM580[SGM580 auth check]
    SXM599CL --> SXM599[SXM599 panel]
    SXM599 --> DATE10[DATE10]
    SXM599 --> DAT507[DAT507]
    SXM599 --> SXM505[SXM505 exam search, Not found]
    SXM599 --> SXM592[SXM592 by candidate, Not found]
    SXM599 --> SXM593[SXM593 by school, Not found]
    SXM599 --> SGM525[SGM525]
    SXM599 --> DAT506[DAT506]
    SXM599 --> SST510[SST510]
    SXM599 --> SXM605CL[SXM605CL batch submit, Not found]
    SXM599 --> SXM606[SXM606 individual print, Not found]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM599CL | CLP wrapper (SGM580 auth) |
| 2 | SXM599 | Panel (primary) |
| 3 | SXM505 / SXM592 / SXM593 / SXM605CL / SXM606 | Search / print programs (Not found) |
| 3 | SGM580, DATE10, DAT507, SGM525, DAT506, SST510 | Shared utilities (Available) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM599FM display file] --> RPG[SXM599 panel]
    CLP[SXM599CL] --> RPG
    CLP --> AUTH[SGM580]
    RPG --> SDHL2[(SXMSDHL2)]
    RPG --> SDD[(SXMSDD)]
    RPG --> MECA[(SXMECA)]
    RPG --> EXML1[(SGMEXML1)]
    RPG --> TBL[(TBLSTR)]
    RPG --> MUCTL[(MENUCTL)]
    RPG --> PRINT[SXM605CL, SXM606, SXM592, SXM593, SXM505 -- Not found]
```

---

## 21. Logical Architecture

Presentation (SXM599FM) / control (SXM599CL auth + SXM599 panel) / integration
(SXM505, SXM592, SXM593, SXM605CL, SXM606 -- all not staged) / shared services (SGM580,
DATE10, DAT507, SGM525, DAT506, SST510, MENUCTL) / data (read-only files). Classic
OPM panel pattern with fire-and-forget print dispatch.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.7 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SXM599.RPG is ~560 lines; the logic is a standard subfile-selection pattern with an
unusual per-line date entry on the subfile itself and a dual mark scheme ('X' batch,
'I' individual). The CLP is ~34 lines.

### 23.2 Notable Patterns
- The exam category gate uses a small value table (GRD, 2 elements) where only element
  1 ('HG') is populated; the second element's table line and its ANDNE comparison are
  commented out.
- Per-line date validation is duplicated verbatim for From and To (zero check, SGM525,
  SST510, DAT506), then the converted dates are compared.
- The CLP passes zero initialisation for batch/From/To; the program relies on keyed
  subfile values, not the entry parameters, for printing.
- Cmd04/Cmd05 are live in the code but have no footer help text in the DSPF.

### 23.3 Missing Documentation
- SXM505, SXM592, SXM593, SXM605CL, SXM606 are absent from the source mirror; their
  behaviour is Unable to determine from source code.
- SXMSDHL2/SXMSDD/SXMECA/SGMEXML1 file definitions are not staged; keys inferred.

### 23.4 Commented-out / removed code
- SXM599.RPG line 186: `C MOVELGRD,2 GRD2 2` and line 188 `C EXMCAT ANDNEGRD2` -- the
  second exam category and its AND-condition are commented out (only 'HG' active).
- Error table lines 5, 6, 7, 10 are defined but never assigned: error 5 ("Please key in
  X=SELECT and I=VIEW Detail only !"), 6 ("No Records available for select, please
  check !"), 7 ("Reporting Time must not be blanks !"), 10 ("Reporting Time must not
  be longer than 60 minutes !"). The N51 no-rows branch simply redisplays the screen.
- Line 530: `C GOTO START` after the final UPDAT SCRN2 in VALIDP is commented out.
- Header modification history (comments): created 06/12/2004 (notify candidates to
  collect exam result, enclose exam rules); 02/08/2007 (fix: cannot select batch; allow
  individual candidate printing); 23/10/2007 (validate keyed collection date for
  individual 'I' printing).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMSDHL2 | Not found (layout); accessed by SXM599 -- staging mirror of BIBASSRC does not include its .pf |
| SXMSDD | Not found (layout); accessed by SXM599 |
| SXMECA | Not found (layout); accessed by SXM599 |
| SGMEXML1 | Not found (layout); accessed by SXM599 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM599 | Available (staged, primary) |
| SXM599CL | Available (staged, same folder) |
| SGM580 | Available (staged _SUBPROGRAMS) |
| DATE10 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SST510 | Available (staged _SUBPROGRAMS) |
| SXM505 | Not found |
| SXM592 | Not found |
| SXM593 | Not found |
| SXM605CL | Not found |
| SXM606 | Not found |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM599FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| (none opened by staged source) | Print output is produced by the Not-found programs SXM605CL / SXM606 / SXM592 / SXM593 |

### A.5 Summary

Primary program + CLP + display file staged. Five called programs (SXM505, SXM592,
SXM593, SXM605CL, SXM606) are Not found in staging; all shared date/auth utilities are
Available. All transactional/master file .pf definitions are Not found in staging
(behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM599.RPG | 560 | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599.RPG |
| SXM599CL.CLP | 34 | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599CL.CLP |
| SXM599FM.DSPF | 116 | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599FM.DSPF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S511-S515 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM599CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School-user authority check ('SCH', min level 1, PRGNM SXM599) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg -- Available |
| SXM599 | Panel program | 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\SXM599.RPG -- Available (staged, same folder) |

### SXM599.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg -- Available |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| SXM505 | Exam code search (Cmd03) | Not found |
| SXM592 | Print by candidate number (Cmd04) | Not found |
| SXM593 | Print by school (Cmd05) | Not found |
| SGM525 | Date format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SST510 | Date range validation (OPTIONS file) | 01_SOURCE_FILE\_SUBPROGRAMS\SST510.rpg -- Available |
| SXM605CL | Batch print submission (per 'X' line) | Not found |
| SXM606 | Individual candidate print (per 'I' line) | Not found |

---

*End of SXM599 Complete Functional Specification -- Business View v2.0, module S511.*
