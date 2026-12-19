# SXM590 -- Exam Certificates Printing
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A.5 / 12.8 |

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

The Exam Certificates Printing module (S512) lets an authorised school administration
user print examination certificates. The CLP wrapper SXM590CL performs the SGM580
school-user authority check (user type 'SCH', minimum level 1, program reference
'SXM590') and then calls SXM590. The panel validates the exam code (must exist in the
exam master) and the exam period (YYYYMM, format- and year-range-checked); unlike the
result-notice module there is no exam-category or registration restriction. It lists
the printable batches (confirmed status, matching period) with school name and the
count of passed candidates (confirmed detail rows whose application result status is
not blank, 'F' or 'Q'). On Accept, the first 'I' marked line is handed to the
individual program SXM591 (batch, period, exam code, school name, count); when no 'I'
line exists, every 'X' marked line is handed to the batch certificate submission
program SXM616CL (batch number) and the program ends. Alternate commands print by
candidate number (SXM592) or by school (SXM593). The certificate page is a
fixed-position image overlay (SXM590IP) on an AFPDS line printer (SXM590RP, 66 x 80).
The module targets OPM RPG III on IBM i (AS/400), fixed-format, command-key driven.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM590.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590.RPG |
| SXM590CL.CLP | CLP wrapper (auth + call) | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590CL.CLP |
| SXM590FM.DSPF | Display file (SCRN1/SCRN2/SCRN3) | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590FM.DSPF |
| SXM590IP.PRTF | Printer file -- certificate image overlay (companion) | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590IP.PRTF |
| SXM590RP.PRTF | Printer file -- AFPDS line printer (companion) | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590RP.PRTF |

### 1.2 Scope

**In scope:** CLP wrapper behaviour (auth), panel behaviour (validation, subfile load
with passed-candidate counting, selection, dispatch to the print programs), and the
staged certificate printer definitions.

**Out of scope (Not found or not staged):** SXM505, SXM591, SXM592, SXM593, SXM616CL
(behaviour: Unable to determine from source code); physical file definitions of all
database files (layouts inferred from usage only); the *LIBL/SXM590 page/form
definition referenced by SXM590RP's creation command.

---

## 2. Program Overview

### 2.1 SXM590CL -- CLP Wrapper (primary entry)

Declarations: &FLAG, &INCNTR, &MINLVL (1), &NAME, &INNBR (5-digit numeric, 0), &CMD,
&STRNUM, &SPELVL, &ASUSR, &PRGNM ('SXM590'), &USRLVL, &CANCOD. Flow: RTVUSRPRF
RTNUSRPRF(&ASUSR); CALL SGM580 with ('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM
&CANCOD &STRNUM &SPELVL); if &CANCOD is not 'OK' go to END; otherwise CALL SXM590
with &INNBR. Two legacy lines -- ADDLIBLE LIB(INFOPRINT) and MONMSG MSGID(CPF2103) --
are commented out.

### 2.2 SXM590.RPG -- Panel Program

OPM RPG, fixed format, ~416 lines. Entry PLIST takes one parameter (initial number,
zero from the CLP). Opens MENUCTL (chain key 1) and closes it; gets the
century-inclusive system date (DATE10 + DAT507 DMY->YMD). Loops on SCRN1: Cmd01 exits;
Cmd03 calls SXM505 then reloads; Cmd04 calls SXM592; Cmd05 calls SXM593; Cmd06 marks
all non-zero-batch lines 'X'. The exam/period validation block runs (no SXMECA
registration check, no category gate); field change (indicator 02) triggers NEWOPT;
rollup (indicator 03) loads the next page; an empty subfile returns to the screen.
Then a continuous read of the subfile validates every mark (blank/'X'/'I' only) and,
for the first 'I' line, calls SXM591 (clear mark, return to screen). With F7 pressed
and no 'I' handled, every 'X' line calls SXM616CL; after the pass the program ends.

Subroutines: NEWOPT (SETLL SXMSDHL2 at exam number, clear subfile storage, load first
page), LDSFLE (read SXMSDHL2 forward; skip non-'C' status and mismatched period;
convert exam date; resolve school short name from TBLSTR; for each confirmed SXMSDD
detail row, chain SXMEAP by application number and count the row only when its result
status is not blank/'F'/'Q'; write subfile line).

### 2.3 SXM590FM.DSPF -- Display File

SCRN2 (subfile: selection mark, batch number zero-suppressed, school short name, exam
date day-month-year, number of passed candidates zero-suppressed; hidden host fields
include the store number and schedule date), SCRN1 (SFLCTL of SCRN2: subfile size 12 /
page 11, KEEP/BLINK/OVERLAY, ROLLUP, CHANGE; header 'SXM590', centre title, Date,
"Examination Certificates Printing", Time, exam code field, exam name, exam period
field "( YYYYMM )", column labels "Sel Batch School Examination Number Of / Passed
Candidates"), SCRN3 (footer: CTLSCR, "Cmd 01 = Return", "Cmd 03 = Srch Exam", "Cmd 04
= Prt By Can#", "Cmd 05 = Prt By Sch", "Cmd 06 = Select All", "Cmd 07 = Accept",
"Select with an 'X'", "View Detail = 'I'", 60-character red error line at row 21).
DSPSIZ 24 x 80, CHGINPDFT(CS), MSGLOC(24).

### 2.4 SXM590IP.PRTF -- Certificate Image Overlay (companion, staged)

Image printer file ("DDS For Certificate Printing"). Formats: HEADER (SKIPB 2); DETAIL
with positioned fields -- HTXT1 (50A, position 0.75/6.30, font 300), SNAME candidate
name (40A, 6.61/1.60, 16-point bold), SXMGDS grade description (40A, 7.70/2.10,
12-point), RESULT result text (40A, 8.00/2.17, 12-point), and the result date built
from day (XD1/XDD), month (SMTH1/SMTH) and year (SYER1/SYER) sub-fields plus a comma
(XCMMA) with several alternate positions active under indicator 12; PRTOVL overlay
control format; ENDPAG (ENDPAGE). Numerous earlier field positions are commented out
(layout evolution history).

### 2.5 SXM590RP.PRTF -- AFPDS Line Printer (companion, staged)

AFPDS line printer: HEADER format with CERT# (10A), SNAME (40A), SXMGDS (40A),
RESULT (40A), XDD (2S zero-suppressed), SMTH (9A), SYER (4A) plus blank lines; FOOTER
format. Staged as comments inside the PRTF is the creation command: CRTPRTF
FILE(BIDEVPGM/SXM590RP) DEVTYPE(*AFPDSLINE) TEXT('Examination Certificate Printing')
PAGESIZE(66 080) PAGDFN(*LIBL/SXM590) FORMDF(*LIBL/SXM590) FRONTOVL(*LIBL/SXM590)
UOM(*INCH) CVTLINDTA(*YES) IPDSPASTHR(*YES) -- i.e. the certificate page composites
the SXM590 overlay onto 66 x 80 image pages.

---

## 3. Functional Specification

### 3.1 Entry and authority
The menu calls SXM590CL. SGM580 authorises the school user (min level 1 for program
'SXM590'); an unsuccessful check ends the CLP before any screen. On success SXM590 is
called with the zero initial number.

### 3.2 Exam selection and search
The user keys an 8-character exam code or presses Cmd03. Cmd03 calls the exam search
program SXM505, which returns the exam code. The code is validated: not blank, exists
in the exam master (name displayed). There is no candidate-register or category check
in this module. The exam master's exam number becomes the position key for the batch
list.

### 3.3 Batch list loading and passed-candidate counting
With exam number and period, NEWOPT positions SXMSDHL2 at the exam number and LDSFLE
reads forward: a row is listed only when its status is 'C' and the year-month of its
schedule date equals the entered period. Each line carries the batch number, exam date
(DMY), school short name (TBLSTR chain, blank on miss) and the passed-candidate count:
for each SXMSDD detail row of the batch with status 'C', the exam application (SXMEAP)
is chained by application number and the row is counted only when its result status
is not blank, not 'F' and not 'Q'.

### 3.4 Selection
Lines are marked 'X' (batch certificate print) or 'I' (view/print detail); Cmd06 marks
all non-zero-batch lines.

### 3.5 Accept processing
The subfile is continuously read: any invalid mark rejects the pass with the line
flagged ("Please key in X=SELECT and I=VIEW Detail only !"). The first 'I' line is
handed to SXM591 with batch number, period, exam code, school short name and
passed-candidate count; its mark is cleared and the screen redisplays. With F7 pressed
and no 'I' line present, every 'X' line calls SXM616CL with the batch number; when the
pass is complete the program ends. Accept with no marks simply redisplays the screen.

---

## 4. Logical Application Structure

- Presentation: SXM590FM (SCRN1 control, SCRN2 subfile, SCRN3 footer).
- Control: SXM590CL (auth) + SXM590 (validation, subfile build with counting, dispatch).
- Integration (all Not found in staging): SXM505 (search), SXM591 (individual detail),
  SXM592 (by candidate), SXM593 (by school), SXM616CL (batch certificate submit).
- Output definitions: SXM590IP (image overlay), SXM590RP (AFPDS line printer).
- Shared services: SGM580, DATE10, DAT507, SGM525, DAT506, MENUCTL, TBLSTR.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: CLP auth -> open screen -> key/search exam -> validate exam
and period -> load batch subfile (with passed-candidate counts) -> mark lines ->
accept -> first 'I' line to SXM591 (return) or, on F7, all 'X' lines to SXM616CL ->
end.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SXM590CL: SGM580 authority check] --> B{Authorised}
    B -->|no| Z0[End, no screen]
    B -->|yes| C[Open screen SXM590]
    C --> D{User action}
    D -->|Cmd01| Z[End program]
    D -->|Cmd03| E[Exam search SXM505, show exam name]
    E --> G[Load subfile batches for exam and period with passed counts]
    D -->|Cmd04| H[Print by candidate number SXM592] --> C
    D -->|Cmd05| I[Print by school SXM593] --> C
    D -->|Cmd06| J[Select All: mark non-zero batch lines X] --> C
    D -->|keying| V{Exam code blank or unknown}
    V -->|yes| K1[Error, redisplay] --> C
    V -->|no| V2{Period blank or invalid}
    V2 -->|yes| K2[Error, redisplay] --> C
    V2 -->|no| G
    G --> C
    D -->|Cmd07| W{Subfile has rows}
    W -->|no| C
    W -->|yes| W2{Any mark other than blank, X or I}
    W2 -->|yes| W3[Error 5, line flagged] --> C
    W2 -->|no| W4{Line marked I}
    W4 -->|yes| P1[CALL SXM591 with batch, period, exam, school, count] --> C
    W4 -->|no| P2{Line marked X}
    P2 -->|yes| P3[CALL SXM616CL with batch number] --> P4[Next line] --> P2
    P2 -->|no| P4
    P4 --> Z
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| CLP auth | SGM580 cancel code = 'OK' | CALL SXM590 | End CLP |
| Exam code | Not blank | Continue | Error 1, redisplay |
| Exam exists | SGMEXML1 chain hit | Name shown | Error 2, redisplay |
| Period | Not zero | Validate format/range | Error 3, redisplay |
| Period format | SGM525 clear | Continue | Error 4, redisplay |
| Period year | DAT506 clear | Continue | Validator text, redisplay |
| Batch row status | SXSSTS = 'C' | Consider row | Skip row |
| Batch row period | YYMM of schedule date = entered period | List row | Skip row |
| School chain | TBLSTR hit | Short name shown | Name blank |
| Detail status | SXDSTS = 'C' | Chain application | Skip detail row |
| Application result | SXEORS not blank, not 'F', not 'Q' | Count candidate | Skip candidate |
| Select All | Batch number <> 0 | Mark 'X' | Leave unmarked |
| Mark | Blank or 'X' or 'I' | Continue | Error 5, flag line |
| Accept 'I' line | SEL = 'I' | CALL SXM591, return to screen | Continue |
| Accept 'X' line (F7) | SEL = 'X' | CALL SXM616CL | Continue |

---

## 7. State Transitions

The panel holds no persistent state. Subfile lines transition blank -> marked ('X' or
'I') -> submitted (SXM616CL called, program ends) or cleared ('I' processed by SXM591,
mark cleared, line remains). The subfile is cleared and reloaded on every exam/period
change (NEWOPT) or rollup page (LDSFLE). Certificate job states after submission are
managed by the not-staged print programs (Unable to determine from source code).

---

## 8. Business Rules

### BR-001: School-user authority is enforced before the screen is shown
The CLP retrieves the current user profile and calls the authority check program SGM580
with user type 'SCH', minimum level 1, and program reference 'SXM590'. If the returned
cancel code is not 'OK', the CLP ends and SXM590 is never opened. Two legacy lines
(adding library INFOPRINT and a CPF2103 message monitor) are commented out in the CLP.
Source: SXM590CL.CLP lines 20-32 (RTVUSRPRF, CALL SGM580, IF CANCOD <> 'OK' GOTO END, CALL SXM590; commented ADDLIBLE/MONMSG lines 29-30).

### BR-002: An exam code is mandatory and must exist in the exam master
A blank exam code gives the message "Exam Code must not be blanks !". A code that does
not exist in the exam master (SGMEXML1) gives "Exam Code does not exist, please check !".
The matched exam name is displayed beside the code.
Source: SXM590.RPG lines 168-185 (EXAM IFEQ *BLANKS, CHAIN SGMEXML1).

### BR-003: The exam period is mandatory and is validated by shared date utilities
A blank exam period gives "Exam Period must not be blank !". The period (YYYYMM) is
converted to a first-day-of-period date and checked by the date-format validator
(SGM525) -- failure gives "Exam Period not valid, please check !"-- then by the
year-range validator (DAT506), which returns its own error text.
Source: SXM590.RPG lines 189-227 (PERIOD IFEQ *ZERO, CALL SGM525, CALL DAT506).

### BR-004: Any exam may be processed -- no registration or category gate
Unlike the result-notice module, this module does not check an exam candidate register
and does not restrict the exam category; any examination that has printable batches is
processed.
Source: SXM590.RPG lines 166-227 (validation block contains only exam-code and period checks).

### BR-005: The batch list is built from the exam schedule header file for the entered exam and period only
Positioning at the exam number in the exam schedule header file (SXMSDHL2), the program
reads forward, page by page. A row is listed only if its status is 'C' (confirmed) and
the year-month of its schedule date equals the entered exam period. Each listed line
shows the batch number, the exam date (converted to day-month-year) and the school
short name resolved from the school master (TBLSTR) -- blank when no school row is
found -- plus the passed-candidate count (BR-006).
Source: SXM590.RPG lines 314-325 (NEWOPT, SETLL SXMSDHL2) and 329-405 (LDSFLE: SXSSTS IFNE 'C' skip, MYM IFNE PERIOD skip, CHAIN TBLSTR, DAT507).

### BR-006: The count shown is the number of passed candidates per batch
For each listed batch the program positions into the exam schedule detail file (SXMSDD)
at the batch number; for every detail row whose status is 'C' it chains the exam
application file (SXMEAP) by application number and counts the row only when the
application's result-status field is not blank, not 'F' and not 'Q'. The screen column
is labelled "Number Of Passed Candidates".
Source: SXM590.RPG lines 369-391 (SETLL/READE SXMSDD, CHAIN SXMEAP by SXDAP#, SXEORS blank/'F'/'Q' skip, ADD 1 CAND#) and DSPF line 67 header label.

### BR-007: Cmd06 Select All marks only lines that have a batch number
The Select All command walks the stored subfile lines and sets 'X' on every line whose
batch number is non-zero.
Source: SXM590.RPG lines 150-164 (KF loop, SXSBCH IFNE 0, MOVEL 'X' SEL, UPDAT SCRN2).

### BR-008: Selection marks must be blank, 'X' or 'I'
On any screen pass, any subfile line whose mark is anything other than blank, 'X' or
'I' causes the message "Please key in X=SELECT and I=VIEW Detail only !" and the line
is flagged; nothing is submitted.
Source: SXM590.RPG lines 256-267 (SEL IFNE 'I' ANDNE 'X' ANDNE *BLANK, error 5).

### BR-009: An 'I' line hands the batch to the individual program SXM591 and returns
During the Accept pass, the first line marked 'I' is handed to program SXM591 with the
batch number, exam period, exam code, school short name and passed-candidate count;
the 'I' mark is then cleared, the line saved and the screen redisplayed, so 'I' lines
are processed one at a time on repeated Accepts.
Source: SXM590.RPG lines 269-280 (SEL IFEQ 'I' CALL SXM591 with SXSBCH/PERIOD/EXAM/CENTRE/CAND#, GOTO START).

### BR-010: Each 'X' line submits one batch certificate job; the program ends after the pass
When Accept is pressed and no 'I' line was processed, the program walks every stored
line; for each 'X' line it calls the batch certificate submission program SXM616CL
with the batch number only. When the pass is complete the program ends (returns to the
menu). Accept with no marks at all simply redisplays the screen.
Source: SXM590.RPG lines 285-305 (NKG GOTO START; KG loop: SEL IFEQ 'X' CALL SXM616CL PARM SXSBCH) and 307-309 (END, SETON LR, RETRN).

### BR-011: Cmd03 searches the exam code and reloads the list
Cmd03 calls the exam search sub-program SXM505, which returns an exam code; the exam
name is resolved from the exam master and the subfile is reloaded for that exam.
Source: SXM590.RPG lines 109-128 (KC loop: CALL SXM505, CHAIN SGMEXML1, EXSR NEWOPT).

### BR-012: Alternate print entries by candidate number and by school
Cmd04 calls the print-by-candidate-number program SXM592 (a batch parameter call is
commented out in the source) and Cmd05 calls the print-by-school program SXM593.
Source: SXM590.RPG lines 133-145 (KD: CALL SXM592, commented PARM; KE: CALL SXM593).

### BR-013: The certificate page is a positioned image overlay
The staged printer definitions describe the certificate: SXM590IP is the image
overlay with positioned fields for the candidate name (16-point bold), the grade
description, the result text and the result date (day, month, year with comma);
SXM590RP is the AFPDS line printer (page size 66 x 80, text "Examination Certificate
Printing") that uses SXM590's page, form and front-overlay definitions. The staged
panel program itself opens no printer (its printer spec is commented out); the actual
writes are done by the not-staged print programs SXM591/SXM616.
Source: SXM590IP.PRTF lines 4-59; SXM590RP.PRTF lines 6-51 (CRTPRTF command); SXM590.RPG line 48 (commented F*XM590RP spec).

---

## 9. User Stories

### US-001 | Search for an examination code and see its name

As a school administration user,
I want to search for an exam code and have its name displayed,
So that I am certain I am working on the right examination.

Acceptance Criteria:
- Cmd03 opens the exam search and returns an exam code (BR-011).
- The exam name beside the code is resolved from the exam master; a blank or unknown
  code is rejected with the specific error and the name cleared (BR-002).
- There is no exam-category or registration restriction in this module (BR-004).

### US-002 | List the printable batches for an exam and period with passed-candidate counts

As a school administration user,
I want the screen to list, for my chosen exam and exam period, every printable batch
with its school, exam date and the number of passed candidates,
So that I know exactly which certificates will be produced.

Acceptance Criteria:
- A blank exam period is rejected with "Exam Period must not be blank !"; an invalid
  format is rejected with "Exam Period not valid, please check !"; an out-of-range
  year shows the validator's own text (BR-003).
- The list shows only confirmed ('C') batch rows whose schedule year-month equals the
  entered period (BR-005).
- Each line's count is the number of confirmed detail rows whose application result
  status is not blank, 'F' or 'Q' -- i.e. the passed candidates (BR-006).

### US-003 | Mark batches for printing, including Select All

As a school administration user,
I want to mark individual batches 'X' and 'I', or mark all at once,
So that I control which certificates are printed and how.

Acceptance Criteria:
- 'X' = batch certificate print, 'I' = view/print batch detail (screen help text).
- Cmd06 marks every line that has a batch number (BR-007).
- Any other mark value is rejected with "Please key in X=SELECT and I=VIEW Detail only
  !" and the line is flagged; nothing is submitted (BR-008).
- Accept with no marks at all simply redisplays the screen (BR-010).

### US-004 | Submit batch certificate printing for all 'X' marked batches

As a school administration user,
I want Accept to hand every 'X' marked batch to the batch certificate submission
program,
So that the full set of certificates is produced for the batch.

Acceptance Criteria:
- For each 'X' line, SXM616CL is called with the batch number, in subfile order
  (BR-010).
- After the pass, the program returns to the menu (BR-010).
- The certificate content and spool layout follow the staged printer definitions
  (candidate name, grade description, result, result date on a 66 x 80 image page),
  while the printed job itself is produced by the (not-staged) print program: Unable
  to determine from source code (BR-013).

### US-005 | View/print certificate detail for a single batch

As a school administration user,
I want to mark a batch line 'I' and, on Accept, have the individual program called
with the batch, exam period, exam code, school name and passed-candidate count,
So that I can review or print the certificate detail for one batch at a time.

Acceptance Criteria:
- The first 'I' line reached is handed to SXM591 with all five values; its 'I' mark is
  then cleared and the screen redisplayed, so 'I' lines are processed one at a time
  (BR-009).
- SXM591's own screen/print behaviour: Unable to determine from source code (program
  not staged).

### US-006 | Use the alternate print entries (by candidate number, by school)

As a school administration user,
I want direct print commands by candidate number (Cmd04) and by school (Cmd05),
So that I can produce certificates without walking the batch list.

Acceptance Criteria:
- Cmd04 calls the print-by-candidate-number program SXM592 (BR-012).
- Cmd05 calls the print-by-school program SXM593 (BR-012).
- Both programs are not staged: their behaviour is Unable to determine from source code.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Certificates Printing (SXM590CL / SXM590)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1, TBLSTR, MENUCTL; printers SXM590IP (overlay), SXM590RP (AFPDS line)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

All database files are read-only for this module. The panel builds its batch selection
subfile from the exam schedule header file, counts passed candidates from the exam
schedule detail file joined to the exam application file, and resolves exam and school
names from the exam master and school master.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Batch Header | SXMSDHL2 | SCSRC | Exam number (position key) | Central -- source of the printable batch subfile; status and schedule period filter the rows |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (position key) | Candidate-level rows; confirmed rows are counted |
| Exam Application | SXMEAP | SCSRC | Application number (chain) | Result-status filter for the passed-candidate count |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (chain) | School short name on each batch line |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Screen header/footer text |
| Certificate Image Overlay | SXM590IP (printer) | -- | -- | Staged companion; positioned certificate fields (name, grade, result, date) |
| Certificate Line Printer | SXM590RP (printer) | -- | -- | Staged companion; AFPDS line printer 66 x 80 with front overlay |

### 9A.2 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

#### 9A.2.1 Exam Schedule Batch Header (SXMSDHL2)

Register of exam batches per examination. The panel positions a read at the exam
number and lists qualifying batches into the subfile. File source not staged; fields
provable from SXM590.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXAMNO | Numeric (inferred) | Position key | SETLL/READE positioned at the exam number resolved from the exam code |
| Batch Number | SXSBCH | Numeric 6,0 (inferred) | Shown on the line | Zero-suppressed display; the value passed to SXM591/SXM616CL; zero-batch lines are not Select-All-eligible |
| Batch Status | SXSSTS | Character 1 (inferred) | -- | Only 'C' rows are listed |
| Schedule Date | SXSDTE | Date 8 (YYMMDD, inferred) | -- | Year-month part must equal the entered exam period; full date shown as the exam date |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained into the school master for the short name |

#### 9A.2.2 Exam Schedule Detail (SXMSDD)

Candidate-level detail rows under a batch; each confirmed row represents one
candidate application. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | (record key, position read) | Numeric 6,0 (inferred) | Position key | SETLL/READE at the batch number |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | Only 'C' rows enter the count loop |
| Application Number | SXDAP# | (inferred) | -- | Chain key into the exam application file |

#### 9A.2.3 Exam Application (SXMEAP)

Application register carrying each candidate's result status; drives the
passed-candidate count. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | (chain key, inferred) | (inferred) | PK (inferred) | From the schedule detail row |
| Result Status | SXEORS | Character (inferred) | -- | Rows with blank, 'F' or 'Q' are not counted as passed; meanings of 'F'/'Q': Unable to determine from source code |

#### 9A.2.4 Exam Master (SGMEXML1)

Register of examinations. Read-only; resolves the exam number and name from the exam
code keyed or found via the search command. File source not staged; fields provable
from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Used as the position key into the batch register |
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

#### 9A.2.7 Certificate Printer Definitions (SXM590IP, SXM590RP)

Staged companion printer definitions for the certificate. SXM590IP is the image
overlay: positioned fields for the candidate name (SNAME, 16-point bold), grade
description (SXMGDS, 12-point), result text (RESULT, 12-point) and the result date
(assembled from day XDD/XD1, month SMTH/SMTH1 and year SYER/SYER1 with a comma), plus
header/overlay/endpage control formats. SXM590RP is the AFPDS line printer whose
creation command (staged as comments in the PRTF) sets page size 66 x 80, text
"Examination Certificate Printing", and page/form/front-overlay definitions from
*LIBL/SXM590. The panel program opens no printer; writes are performed by the
not-staged print programs (SXM591, SXM616 chain). Actual spooled content: Unable to
determine from source code.

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Batch | Exam Master | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | Batches are read positioned at the exam number resolved from the exam code. |
| R-002 | Exam Schedule Detail | Exam Schedule Batch | SXMSDD -> SXMSDHL2 | One-to-many, read-only | Confirmed (usage) | Detail rows are read from the batch position for the candidate count. |
| R-003 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | One-to-one per row, read-only | Confirmed (usage) | Each confirmed detail row is chained to its application to read the result status. |
| R-004 | Exam Schedule Batch | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed (usage) | School short name per batch; blank when the chain misses. |
| R-005 | Exam Application | Exam Master | SXMEAP -> SGMEXML1 | Many-to-one, read-only | Inferred | Application context comes from the batch's exam; no direct chain is coded in this program. |
| R-006 | Passed candidate | Certificate Page | (selection) -> SXM590IP/SXM590RP | Control flow | Confirmed | The staged printer definitions carry the candidate name, grade, result and date for each certificate. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Passed-candidate count is a 2-level filter | Confirmed detail rows only, and only when the linked application result status is not blank/'F'/'Q'. |
| Best-effort school names | Missing school rows leave the school column blank without error. |
| No category gate | Unlike the result-notice module, any exam category is processed here. |
| Print output out of scope of the panel | SXM590 writes no files; the certificate is produced by the not-staged print programs using the staged SXM590IP/SXM590RP definitions. |
| Legacy file specs commented out | Grade master, student master, candidate, block-field file specs and the panel's own printer spec are commented out in SXM590.RPG. |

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
        string ApplicationNumber FK
    }
    EXAM_APPLICATION {
        string ApplicationNumber PK
        string ResultStatus
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreShortName
    }
    SYSTEM_CONTROL {
        string CentreTitle
        string ScreenTitle
    }
    CERTIFICATE_PAGE {
        string CandidateName
        string GradeDescription
        string ResultText
        date ResultDate
    }
    EXAM_SCHEDULE_BATCH }o--|| EXAM_MASTER : "batches per exam"
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "has candidate detail rows"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "detail row references application"
    EXAM_APPLICATION }o--|| EXAM_MASTER : "applies to exam"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_MASTER : "held at school"
    EXAM_SCHEDULE_DETAIL ||--o| CERTIFICATE_PAGE : "passed candidate earns certificate"
```

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1 layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-005 are application-enforced. | Data integrity risk |
| Print programs missing from mirror | SXM591, SXM616CL, SXM592, SXM593, SXM505 have no staged source. | Their ERD contribution cannot be documented |
| Source form definition missing | SXM590RP references *LIBL/SXM590 page/form definitions; the form definition member is not staged. | Certificate image cannot be fully reconstructed |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Code | Must not be blank | "Exam Code must not be blanks !" (error 1), redisplay |
| V-02 | Exam Code | Must exist in the exam master | "Exam Code does not exist, please check !" (error 2), redisplay |
| V-03 | Exam Period | Must not be blank | "Exam Period must not be blank !" (error 3), period flagged, redisplay |
| V-04 | Exam Period | Valid calendar first-day date (SGM525) | "Exam Period not valid, please check !" (error 4), redisplay |
| V-05 | Exam Period | Year inside accepted range (DAT506) | Validator's own error text, redisplay |
| V-06 | Selection marks | Only blank, 'X' or 'I' | "Please key in X=SELECT and I=VIEW Detail only !" (error 5), offending line flagged, redisplay |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam code / name | Input value | Selects the examination (master-resolved) |
| Exam period | Input value | Selects the reporting period (YYYYMM) |
| Batch selection line | Subfile line | Batch number, school, exam date, passed-candidate count, mark |
| Passed-candidate count | Computed value | Confirmed detail rows with non-blank/non-'F'/non-'Q' application result status |
| Batch certificate submission | Program call | SXM616CL with batch number per 'X' line |
| Individual detail | Program call | SXM591 with batch, period, exam, school, count per 'I' line |
| Certificate page | Output artifact | Image overlay (SXM590IP) on the AFPDS line printer (SXM590RP); content written by not-staged programs |

---

## 12. Database Analysis

### 12.1 Exam Schedule Batch Header (SXMSDHL2)
Read positioned at the exam number, forward to page end; fields per section 9A.2.1.
No writes.

### 12.2 Exam Schedule Detail (SXMSDD)
Read positioned at each listed batch number; fields per section 9A.2.2. No writes.

### 12.3 Exam Application (SXMEAP)
Chained by application number from each confirmed detail row; fields per section
9A.2.3. No writes.

### 12.4 Exam Master (SGMEXML1)
Chained by exam code for the number and name; fields per section 9A.2.4. No writes.

### 12.5 School Master (TBLSTR)
Chained by store number for the short name. No writes.

### 12.6 System Control (MENUCTL)
Chained key 1 at startup. No writes.

### 12.7 Certificate Printer Definitions (SXM590IP, SXM590RP)
Companion printer files staged; opened by the not-staged print programs, not by SXM590.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen exam code -> SGMEXML1 chain (exam number, name) -> SXMSDHL2 positioned read
(batch lines, status 'C', period match) -> TBLSTR chain (school short name) ->
SXMSDD positioned read -> SXMEAP chain per confirmed detail row (result status
filter) -> passed-candidate count -> subfile -> user marks -> SXM591 (per 'I':
batch, period, exam, school, count) / SXM616CL (per 'X': batch) -> certificate pages
via SXM590IP/SXM590RP (not staged).

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control screen
Program id 'SXM590' (row 1), centre title from MENUCTL, Date (row 1, century-inclusive
system date), title "Examination Certificates Printing" (row 2), Time (row 2, yellow
high-attribute), exam code field (row 4, 8-character alphanumeric, blankable) with the
resolved exam name (40 chars, pink) beside it, exam period field (row 5, 6-digit
zero-suppressed numeric with "( YYYYMM )" hint), column labels (rows 7-8: "Sel Batch
School Examination Number Of / Passed Candidates"), screen date (row 1, right).
Subfile size 12, page 11, record-number field drives the subfile start.

### 14.2 SCRN2 -- Batch selection subfile
11 rows per page. Columns: selection mark (position 9, blank/'X'/'I', flagged red
when invalid), batch number (zero-suppressed numeric 6, pink), school short name (8
chars), exam date (day/month/year, blue), number of passed candidates (zero-suppressed
numeric 4, yellow). Hidden host fields carry the store number and the raw schedule
date.

### 14.3 SCRN3 -- Footer
MENUCTL screen title (row 22), "Cmd 01 = Return", "Cmd 03 = Srch Exam", "Cmd 04 = Prt
By Can#", "Cmd 05 = Prt By Sch", "Cmd 06 = Select All", "Cmd 07 = Accept", "Select
with an 'X'", "View Detail = 'I'", and the 60-character red error line (row 21).

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Examination certificates (batch) | SXM590RP / SXM590IP (staged definitions) | SXM616CL chain (not staged) | Certificate image per candidate: name, grade description, result, result date. Job content: Unable to determine from source code. |
| Individual batch certificate detail | Staged definitions above | SXM591 (not staged) | Per 'I' batch with period, exam, school, count. Content: Unable to determine from source code. |
| Print by candidate number | Not staged | SXM592 (not staged) | Cmd04 entry. Content: Unable to determine from source code. |
| Print by school | Not staged | SXM593 (not staged) | Cmd05 entry. Content: Unable to determine from source code. |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM590CL | SGM580 | CALL | School-user authority check ('SCH', min level 1, PRGNM SXM590) | Available (staged _SUBPROGRAMS) |
| SXM590CL | SXM590 | CALL | Panel with initial number 0 | Available (staged, same folder) |
| SXM590 | DATE10 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SXM590 | DAT507 | CALL | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM590 | SXM505 | CALL (Cmd03) | Exam code search (returns exam code) | Not found |
| SXM590 | SXM592 | CALL (Cmd04) | Print by candidate number | Not found |
| SXM590 | SXM593 | CALL (Cmd05) | Print by school | Not found |
| SXM590 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM590 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM590 | SXM591 | CALL (per 'I' line) | Individual batch detail (batch, period, exam, school, count) | Not found |
| SXM590 | SXM616CL | CALL (per 'X' line) | Batch certificate submission (batch number) | Not found |

### 16.2 Display Files

| File | Used by | Formats |
|---|---|---|
| SXM590FM | SXM590 | SCRN1, SCRN2 (subfile), SCRN3 |

---

## 17. Error Handling

All panel errors are on-screen messages from the 6-row ERR table shown on the SCRN3
error line; indicators 21-23 flag the offending field/line (21 exam code, 22 exam
period, 23 mark). DAT506 supplies its own error text. The CLP cancels silently on a
failed SGM580 check (no message). The individual/batch print programs are not staged;
their error handling: Unable to determine from source code.

---

## 18. Security

The CLP wrapper SXM590CL performs the standard school-user authority check: RTVUSRPRF
then CALL SGM580 with user type 'SCH', minimum level 1, program reference 'SXM590';
an unsuccessful cancel code ends the CLP before SXM590 opens. SXM590 performs no
further check. Whether SXM591/SXM616CL/SXM592/SXM593/SXM505 re-check authority is
Unable to determine from source code (programs not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM590CL[SXM590CL CLP]
    SXM590CL --> SGM580[SGM580 auth check]
    SXM590CL --> SXM590[SXM590 panel]
    SXM590 --> DATE10[DATE10]
    SXM590 --> DAT507[DAT507]
    SXM590 --> SXM505[SXM505 exam search, Not found]
    SXM590 --> SXM592[SXM592 by candidate, Not found]
    SXM590 --> SXM593[SXM593 by school, Not found]
    SXM590 --> SGM525[SGM525]
    SXM590 --> DAT506[DAT506]
    SXM590 --> SXM591[SXM591 individual detail, Not found]
    SXM590 --> SXM616CL[SXM616CL batch certificate submit, Not found]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM590CL | CLP wrapper (SGM580 auth) |
| 2 | SXM590 | Panel (primary) |
| 3 | SXM505 / SXM591 / SXM592 / SXM593 / SXM616CL | Search / print programs (Not found) |
| 3 | SGM580, DATE10, DAT507, SGM525, DAT506 | Shared utilities (Available) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM590FM display file] --> RPG[SXM590 panel]
    CLP[SXM590CL] --> RPG
    CLP --> AUTH[SGM580]
    RPG --> SDHL2[(SXMSDHL2)]
    RPG --> SDD[(SXMSDD)]
    RPG --> MEAP[(SXMEAP)]
    RPG --> EXML1[(SGMEXML1)]
    RPG --> TBL[(TBLSTR)]
    RPG --> MUCTL[(MENUCTL)]
    RPG --> PRINT[SXM591, SXM616CL, SXM592, SXM593, SXM505 -- Not found]
    PRINT --> PRTF1[(SXM590IP overlay)]
    PRINT --> PRTF2[(SXM590RP line printer)]
```

---

## 21. Logical Architecture

Presentation (SXM590FM) / control (SXM590CL auth + SXM590 panel) / integration
(SXM505, SXM591, SXM592, SXM593, SXM616CL -- all not staged) / output definitions
(SXM590IP, SXM590RP) / shared services (SGM580, DATE10, DAT507, SGM525, DAT506,
MENUCTL) / data (read-only files). Classic OPM panel pattern with fire-and-forget
print dispatch.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.8 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SXM590.RPG is ~416 lines; the logic is a standard subfile-selection pattern with a
2-level passed-candidate count (detail status + application result status) and a
dual mark scheme ('X' batch, 'I' individual). The CLP is ~34 lines.

### 23.2 Notable Patterns
- SXM590 and SXM599 (result notices) are near-clones: same files, same load/count
  logic, same search/alternate commands; SXM590 drops the candidate-register check,
  the HG category gate and the per-line collection dates, and adds the SXMEAP
  result-status filter to the count.
- The continuous subfile read (READC with SETOF 99) performs validation and 'I'
  processing in one pass before the F7 'X' processing loop.
- The CLP passes &INNBR (zero) as the only parameter; the panel parameter (INNUMB) is
  not otherwise visible in the logic.

### 23.3 Missing Documentation
- SXM505, SXM591, SXM592, SXM593, SXM616CL are absent from the source mirror; their
  behaviour is Unable to determine from source code.
- SXMSDHL2/SXMSDD/SXMEAP/SGMEXML1 file definitions are not staged; keys inferred.
- The *LIBL/SXM590 source form definition used by SXM590RP is not staged.

### 23.4 Commented-out / removed code
- SXM590.RPG lines 43-48: file specs for grade master (GMGRD), student master (STMST),
  candidate file (XMCAN), block-field file (BLFLD) and the panel's own printer file
  (XM590RP) are commented out (legacy/removed).
- SXM590.RPG line 136: `C PARM SXSBCH` after CALL SXM592 is commented out (parameter
  removed from the by-candidate call).
- SXM590.RPG line 399: a stray commented `C ENDDO` after the WRITES CRN2 in LDSFLE.
- SXM590CL.CLP lines 29-30: ADDLIBLE LIB(INFOPRINT) and MONMSG MSGID(CPF2103) are
  commented out (legacy print-library handling).
- Error 6 "No Records available for select, please check !" is defined but never
  assigned; the N51 no-rows branch simply redisplays the screen.
- SXM590IP.PRTF: many earlier POSITION() lines for SNAME, SXMGDS, RESULT, day/month/
  year date fields are commented out (layout tuning history 051005/190908/250905/
  290905).
- Header modification history (comments): created 10/12/2003 (print examination
  certificate); 26/09/2005 (skip printing for SXEORS = blank, 'F', 'Q'); 23/03/2007
  (skip records count if SXEORS = 'Q'); 09/04/2007 (recompile for new SXMCAN fields);
  26/06/2009 (fix F1 abort/hang); 14/02/2011 (standardised 40-char address fields in
  SXMCAN, recompile).

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SXMSDHL2 | Not found (layout); accessed by SXM590 -- staging mirror of BIBASSRC does not include its .pf |
| SXMSDD | Not found (layout); accessed by SXM590 |
| SXMEAP | Not found (layout); accessed by SXM590 |
| SGMEXML1 | Not found (layout); accessed by SXM590 |
| TBLSTR | Available (staged reference copy _SUBPROGRAMS\TBLSTR.pf) |
| MENUCTL | Available (CTLSRC) |
| SXMCAN | Commented out in SXM590.RPG file specs -- not used by this program (referenced only in header notes) |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM590 | Available (staged, primary) |
| SXM590CL | Available (staged, same folder) |
| SGM580 | Available (staged _SUBPROGRAMS) |
| DATE10 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| SXM505 | Not found |
| SXM591 | Not found |
| SXM592 | Not found |
| SXM593 | Not found |
| SXM616CL | Not found |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM590FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM590IP | Available (staged, same folder -- certificate image overlay) |
| SXM590RP | Available (staged, same folder -- AFPDS line printer) |

### A.5 Summary

Primary program + CLP + display file + two companion printer definitions staged. Five
called programs (SXM505, SXM591, SXM592, SXM593, SXM616CL) are Not found in staging;
all shared date/auth utilities are Available. All transactional/master file .pf
definitions are Not found in staging (behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM590.RPG | 416 | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590.RPG |
| SXM590CL.CLP | 34 | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590CL.CLP |
| SXM590FM.DSPF | 113 | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590FM.DSPF |
| SXM590IP.PRTF | 60 | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590IP.PRTF |
| SXM590RP.PRTF | 52 | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590RP.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S511-S515 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM590CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School-user authority check ('SCH', min level 1, PRGNM SXM590) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg -- Available |
| SXM590 | Panel program | 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\SXM590.RPG -- Available (staged, same folder) |

### SXM590.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg -- Available |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| SXM505 | Exam code search (Cmd03) | Not found |
| SXM592 | Print by candidate number (Cmd04) | Not found |
| SXM593 | Print by school (Cmd05) | Not found |
| SGM525 | Date format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| SXM591 | Individual batch detail (per 'I' line) | Not found |
| SXM616CL | Batch certificate submission (per 'X' line) | Not found |

---

*End of SXM590 Complete Functional Specification -- Business View v2.0, module S512.*
