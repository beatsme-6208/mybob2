# SFC734 -- Prt Licencee Cert Collection List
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A.5 / 12.9 |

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

The Prt Licencee Cert Collection List module (S513) lets an authorised school
administration user produce, for a licencee (franchise) school, a collection listing
of examination candidates whose certificates may be collected. The CLP wrapper
SFC734CL performs the SGM580 school-user authority check (user type 'SCH', minimum
level 1, program reference 'SFC734') and calls the panel SFC734 with five parameters.
The panel (single screen, no subfile) validates the licencee store number (must exist
in the licencee store master), the exam period (YYYYMM; first-day-of-period date
checked by SGM525), the existence of candidate rows for that store and period in the
exam application batch file (SXMEAPL2) -- at least one row with status 'C' -- and the
examination code (must exist in the exam master). On Accept (Cmd07) the panel returns
the key 'KG'; the CLP then reads system option 8228 through MENU16 to obtain the
batch job queue, submits the batch print program SFC735 as job SFC735 with the store
number, period and exam number, and displays the MSGJOBQ status message. The batch
job prints a 132-column report (SFC735RP) with one line per qualifying candidate
(grade row matching the selected exam, status 'C', non-blank result): sequence,
candidate name (student master for type '1', candidate file otherwise), grade name,
teacher number, teacher name (Yamaha teacher file for type '0', centre teacher master
otherwise), and a signature line, ending with an END OF REPORT footer. The module
targets OPM RPG III on IBM i (AS/400), fixed-format.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SFC734.RPG | Panel program (primary) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734.RPG |
| SFC734CL.CLP | CLP wrapper (auth + call + batch submit) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734CL.CLP |
| SFC734FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734FM.DSPF |
| SFC735.RPG | Batch print program (companion) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC735.RPG |
| SFC735RP.PRTF | Printer file -- collection listing (companion) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC735RP.PRTF |

### 1.2 Scope

**In scope:** CLP behaviour (auth, batch submission, job message), panel behaviour
(store/exam search, full validation, return keys), batch print program behaviour
(report build, name/grade/teacher resolution), and the staged printer definition.

**Out of scope (Not found or not staged):** MENU16 (job queue selection), SFC599
(licencee store search), SXM505 (exam search), *XM695 (result translation; commented
out and not called); physical file definitions of all database files (layouts
inferred from usage only).

---

## 2. Program Overview

### 2.1 SFC734CL -- CLP Wrapper (primary entry)

Declarations: &FLAG, &INCNTR, &MINLVL (1), &NAME, &INNBR (0), &CMD, &STRNUM, &FID /
&FIDC (3-digit store), &EXMNUM / &EXMC (6-digit exam number), &PERIOD / &PERC
(6-digit period), &KEY1 (2), &SPELVL, &ASUSR, &PRGNM ('SFC734'), &USRLVL, &CANCOD,
plus control-queue variables (&CTLQS 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED,
&CTLQAL) and &JOBQ. Flow: RTVUSRPRF; CALL SGM580 with ('SCH' &ASUSR &MINLVL &INNBR
&USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); if &CANCOD <> 'OK' end. CALL SFC734 with
(&INNBR &FID &PERIOD &EXMNUM &KEY1) -- the panel fills store, period, exam number and
key by reference. If &KEY1 = 'KA' (user returned) end. Otherwise: set &CTLQS to 8228,
CALL MENU16 (returns the option's job queue in &CTLQAL), CHGVAR the period/store/exam
to character, SBMJOB CALL PGM(SFC735) PARM(&FIDC &PERC &EXMC) JOB(SFC735)
JOBQ(&JOBQ), then CALL MSGJOBQ PARM('SFC735') to show the job status.

### 2.2 SFC734.RPG -- Panel Program

OPM RPG, fixed format, 227 lines. Entry PLIST: INNUMB (50), STRNO, PERIOD, EXMNUM
(60), KEY1 (2). Files: SFC734FM (workstation), MENUCTL (chain), SFCMST (chain),
SXMEAPL2 (read, key STRNO+PERIOD), SGMEXML1 (chain). Error table 15 rows, 60 chars,
at row 19; indicators 21 (store), 22 (period), 23 (exam) flag fields.

Startup: chain MENUCTL key 1; CALL DAT508 (century date) then DAT507 DMY->YMD to
CURDTE; TIME to TTIME. Main loop on SCRN1: Cmd01 (KA) sets KEY1='KA' and returns;
Cmd02 (KB) calls SFC599 -- zero result redisplays unchanged, otherwise STRNO is set
and the description resolved from SFCMST (blank on miss); Cmd03 (KC) calls SXM505 --
blank result clears the exam description, otherwise SXMNUM/SXMNAM are resolved from
SGMEXML1. The validation block then runs: store non-zero (else error 1); store chain
hit (else error 2, description cleared); period non-zero (else error 4); SGM525 date
check of the first-day-of-period date (else error 6); SETLL/READE scan of SXMEAPL2
setting FOUND -- blank (no rows) -> error 5, 'Y' (rows but none status 'C') -> error
7, 'C' (a confirmed row found) -> continue; exam code non-blank (else error 8); exam
chain hit (else error 9, exam number and description cleared). With F7 (KG) pressed
and all checks passed, KEY1='KG' and the program returns.

### 2.3 SFC734FM.DSPF -- Display File

Single format SCRN1, 24 x 80: program id 'SFC734' (row 2), centre title from MENUCTL
(row 1), title "Print Licencee Exam Collection Listing" (rows 2-3), CTLSCR (row 21,
underline), Date (row 1) and Time (row 2, yellow), field labels "To Print Listing
For:", "Licencee Store....:" with STRNO (3-digit zero-suppressed, row 8) and STRDSC
(40 chars, blue), "Examination Period:" with PERIOD (6-digit zero-suppressed, row 10)
and "( YYYYMM )" hint, "Examination Code..:" with EXAM (8 chars, row 12), EXMNUM
(6-digit zero-suppressed output, row 12) and EXMDSC (40 chars, pink, row 13).
Commands: "Cmd 01 = Return", "Cmd 02 = Srch Licencee Store", "Cmd 03 = Srch Exam
Code", "Cmd 07 = Accept" (red highlight). Red 60-character ERROR line at row 19.
ROLLUP(88)/ROLLOWS(89) are defined in the file but not used by the RPG.

### 2.4 SFC735.RPG -- Batch Print Program (companion)

OPM RPG, fixed format, 228 lines. Entry PLIST: STRC (3), PERC (6), EXMC (6) -- moved
to STRNO/PERIOD/EXMNUM. Files: MENUCTL, SGMGRD, STMST, TCMST, SXMTCH, SXMCAN, SFCMST
(all chain), SXMEAPL2 (read, key STRNO+PERIOD), SFC735RP (printer). Flow: chain
SFCMST for the store description (blank on miss); INIT (open/chain/close MENUCTL,
CALL DATE10 for the report date, LINENO zero); PRTDTA: WRITE HEADER, SETLL SXMEAPL2
at store + period, READE loop -- for each row: chain SGMGRD by grade number (miss or
grade's exam number different from the selected exam -> skip); status must be 'C'
(else skip); result status must be non-blank (else skip); build the certificate
number (2-digit year of the row's exam period + 8-character application number = 10
characters); signature line = table row 1 (36 underscores); candidate name by
candidate type ('1' -> STMST, else SXMCAN) via SST508; teacher by teacher type
('0' -> SXMTCH, else TCMST) via SST508, with blanking on chain miss; sequence
increment; page-overflow check (header repeated past 18 lines); WRITE DETAIL. After
the loop: overflow check and WRITE FOOTER.

Header change log (comments): created 06/04/2011 (TEECH, "Examination Certificate
Collection Listing for Licencee Centres"); 15/11/2021 (TAYLH) changed result SXEORS
to WXRFRS via *XM695 and blanked certificate/signature when 'F'; 28/12/2023 (TAYLH)
removed 'Result' from the listing (the *XM695 call and the WXRFRS computation are
commented out, leaving WXRFRS always blank).

### 2.5 SFC735RP.PRTF -- Collection Listing Printer (companion, staged)

SCS line printer, 132 columns (creation command staged as comments: CRTPRTF
FILE(BIDEVPGM/SFC735RP) DEVTYPE(*SCS) TEXT('Licencee Exam Certificate Collection
Listing') PAGESIZE(*N 132)). HEADER: 2 blank lines, program name 'SFC735', centre
title (row 1 position 47), Date and user ID, title "Examination Certificate
Collection-Listing", Time, "For Period" with the period, "Page" with the page number,
"School / Store" with number and description, column labels "S/no Name Grade Teacher
No Name Signature". DETAIL: sequence (3 digits zero-suppressed), candidate name (28
chars), grade (8 chars), teacher number (5 digits zero-suppressed), teacher type (1
char), teacher name (28 chars), 36-character signature line at column 93. FOOTER:
"**** END OF REPORT ****".

---

## 3. Functional Specification

### 3.1 Entry and authority
The menu calls SFC734CL. SGM580 authorises the school user (min level 1 for program
'SFC734'); an unsuccessful check ends the CLP before any screen. On success SFC734 is
called with the zero initial number and by-reference store, period, exam number and
key parameters.

### 3.2 Selection
The user keys or searches the licencee store (Cmd02 via SFC599, description from
SFCMST), the exam period (YYYYMM) and the examination code (Cmd03 via SXM505, exam
number and name from SGMEXML1).

### 3.3 Validation
On every screen pass the program validates, in order: store present and in the
licencee store master; period present and forming a valid first-day-of-period date
(SGM525); candidate rows exist for the store + period in SXMEAPL2 with at least one
row of status 'C'; exam code present and in the exam master. Any failure shows its
own message and flags the field.

### 3.4 Submission
Cmd07 sets the key 'KG' and returns. The CLP reads option 8228 via MENU16 for the
batch job queue, submits SFC735 as batch job SFC735 (store, period, exam number), and
shows the MSGJOBQ status message. Cmd01 (key 'KA') returns without submitting.

### 3.5 Batch report
SFC735 writes the report header, then one detail line per SXMEAPL2 row for the store
and period that has a matching grade row (grade's exam number equals the selected
exam), status 'C' and non-blank result: sequence, candidate name, grade name, teacher
number, teacher name and signature line. The header repeats past 18 lines per page;
the footer marks the end of the report.

---

## 4. Logical Application Structure

- Presentation: SFC734FM (SCRN1).
- Control: SFC734CL (auth, batch submission, job message) + SFC734 (selection and
  validation).
- Batch output: SFC735 (report build) -> SFC735RP (printer).
- Integration (all Not found in staging): MENU16 (option/job queue), SFC599 (store
  search), SXM505 (exam search); *XM695 (result translation) is commented out and not
  called.
- Shared services: SGM580, DAT508, DAT507, SGM525 (panel); DATE10, SST508, MSGJOBQ
  (CLP/batch); MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: CLP auth -> open screen -> select store/period/exam ->
validate all selections -> Cmd07 -> CLP picks job queue (MENU16 option 8228) ->
SBMJOB SFC735 (batch) -> MSGJOBQ message -> end; batch job: header -> per qualifying
candidate row: detail line -> footer.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SFC734CL: SGM580 authority check] --> B{Authorised}
    B -->|no| Z0[End, no screen]
    B -->|yes| C[Open screen SFC734]
    C --> D{User action}
    D -->|Cmd01| K1[KEY1 = KA] --> Z[End CLP, no job]
    D -->|Cmd02| E[SFC599 store search, chain SFCMST for description] --> C
    D -->|Cmd03| F[SXM505 exam search, chain SGMEXML1 for name] --> C
    D -->|keying| V{Store blank}
    V -->|yes| E1[Error 1, redisplay] --> C
    V -->|no| V2{Store in SFCMST}
    V2 -->|no| E2[Error 2, redisplay] --> C
    V2 -->|yes| V3{Period blank}
    V3 -->|yes| E3[Error 4, redisplay] --> C
    V3 -->|no| V4{SGM525 date check}
    V4 -->|invalid| E4[Error 6, redisplay] --> C
    V4 -->|ok| V5{SXMEAPL2 has rows for store and period}
    V5 -->|no| E5[Error 5, redisplay] --> C
    V5 -->|yes| V6{Any row with status C}
    V6 -->|no| E6[Error 7, redisplay] --> C
    V6 -->|yes| W1{Exam code blank}
    W1 -->|yes| E7[Error 8, redisplay] --> C
    W1 -->|no| W2{Exam in SGMEXML1}
    W2 -->|no| E8[Error 9, redisplay] --> C
    W2 -->|yes| C
    D -->|Cmd07| P1[KEY1 = KG, return to CLP]
    P1 --> P2[CLP: MENU16 option 8228 gives job queue]
    P2 --> P3[SBMJOB SFC735 batch job with store, period, exam number]
    P3 --> P4[CALL MSGJOBQ with SFC735]
    P4 --> Z
    P3 -. batch job .-> Q1[WRITE HEADER per page]
    Q1 --> Q2{Each SXMEAPL2 row for store and period}
    Q2 --> Q3{Grade row exists with matching exam number}
    Q3 -->|no| Q2
    Q3 -->|yes| Q4{Status C and result not blank}
    Q4 -->|no| Q2
    Q4 -->|yes| Q5[Build cert number, name via SST508, teacher via SST508, signature line]
    Q5 --> Q6{Page full over 18 lines}
    Q6 -->|yes| Q1
    Q6 -->|no| Q7[WRITE DETAIL] --> Q2
    Q2 --> Q8[WRITE FOOTER, end job]
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| CLP auth | SGM580 cancel code = 'OK' | CALL SFC734 | End CLP |
| Panel return | Key = 'KA' (Cmd01) | CLP ends, no job | Continue |
| Store search result | Returned store <> 0 | Store and description set | Screen unchanged |
| Store present | STRNO <> 0 | Continue | Error 1 |
| Store exists | SFCMST chain hit | Description shown | Error 2 |
| Period present | PERIOD <> 0 | Date check | Error 4 |
| Period valid | SGM525 no error | Continue | Error 6 |
| Rows exist | SETLL/READE hit | FOUND = 'Y' | Error 5 |
| Confirmed row | Any SXESTS = 'C' | FOUND = 'C', continue | Error 7 |
| Exam present | EXAM <> blanks | Continue | Error 8 |
| Exam exists | SGMEXML1 chain hit | Number and name shown | Error 9 |
| Accept | F7 pressed and all checks passed | KEY1 = 'KG', return | Redisplay |
| CLP submit | KEY1 = 'KG' | MENU16 -> SBMJOB SFC735 -> MSGJOBQ | End (KA) |
| Batch: grade row | SGMGRD chain hit | Check exam number | Skip row |
| Batch: grade exam | Grade SXMNUM = selected EXMNUM | Grade name used | Skip row |
| Batch: status | SXESTS = 'C' | Continue | Skip row |
| Batch: result | SXEORS <> blank | Continue | Skip row |
| Batch: candidate type | SXTYPE = '1' | Name from STMST | Name from SXMCAN |
| Batch: teacher type | SXETTY = '0' | Name from SXMTCH | Name from TCMST |
| Batch: page overflow | LINENO > 18 | Repeat header, reset count | Continue |

---

## 7. State Transitions

The panel holds no persistent state; the key variable transitions blank -> 'KA'
(return, no job) or 'KG' (accept, job submitted), after which the program ends. The
batch job is stateless: a sequential scan of the positioned file with a page line
counter (reset to zero on each header write) and a running sequence number. No
database record changes state in this module.

---

## 8. Business Rules

### BR-001: School-user authority is enforced before the screen is shown
The CLP retrieves the current user profile and calls the authority check program
SGM580 with user type 'SCH', minimum level 1, and program reference 'SFC734'. If the
returned cancel code is not 'OK', the CLP ends and SFC734 is never opened.
Source: SFC734CL.CLP lines 36-39 (RTVUSRPRF, CALL SGM580, IF CANCOD NE 'OK' GOTO END).

### BR-002: Cmd01 returns without submitting
If the user returns (Cmd01), the panel sets the return key to 'KA'; the CLP detects
'KA' and ends the program without submitting any job.
Source: SFC734.RPG lines 64-67 (KA: MOVEL 'KA' KEY1, GOTO END); SFC734CL.CLP line 48 (IF KEY1 EQ 'KA' GOTO END).

### BR-003: Cmd02 searches the licencee store
Cmd02 calls the licencee store search program SFC599, which returns a store number.
A zero result (cancelled search) leaves the screen unchanged; otherwise the number
is stored and the store description is resolved from the licencee store master
(SFCMST) -- left blank when the master row is missing.
Source: SFC734.RPG lines 72-81 (KB: CALL SFC599, CABEQ *ZEROS START, CHAIN SFCMST, MOVEL SFFRDS STRDSC).

### BR-004: Cmd03 searches the exam code
Cmd03 calls the exam search sub-program SXM505, which returns an exam code. A blank
return clears the exam description and redisplays; otherwise the exam number and
name are resolved from the exam master (SGMEXML1).
Source: SFC734.RPG lines 85-102 (KC: CALL SXM505, EXAM IFEQ *BLANK, CHAIN SGMEXML1, Z-ADD SXMNUM EXMNUM, MOVEL SXMNAM EXMDSC).

### BR-005: The licencee store is mandatory and must exist
A blank (zero) store number gives "Store / School must not be blank !". A store
number with no row in the licencee store master (SFCMST) gives "Store / School not
exist, please check !" and clears the description.
Source: SFC734.RPG lines 106-123 (STRNO IFEQ *ZERO error 1; CHAIN SFCMST N99 error 2).

### BR-006: The exam period is mandatory and must be a valid first-day date
A blank (zero) period gives "Exam Period must not be blank !". Otherwise the period
(YYYYMM) is turned into a first-day-of-period date (YYYYMM01) and validated by the
date-format utility SGM525 -- failure gives "Invalid date keyed in !".
Source: SFC734.RPG lines 125-154 (PERIOD IFEQ *ZERO error 4; TEMMM/TEMDD build, DAT507 YMD to DMY, CALL SGM525, ERRFDT IFEQ 'Y' error 6).

### BR-007: Candidates must exist for the store and period
Positioning at store number plus period in the exam application batch file
(SXMEAPL2), the program scans forward. If no rows exist at all, "No candidate found
for this PERIOD !". If rows exist but none of them has status 'C' (confirmed), "Result
not being updated yet, collection list not available!". At least one 'C' row is
required to proceed.
Source: SFC734.RPG lines 156-183 (SETLL/READE SXMEAPL2, FOUND 'Y'/'C' logic, errors 5 and 7).

### BR-008: The exam code is mandatory and must exist in the exam master
A blank exam code gives "Examination Code must not be blank !". A code with no exam
master row gives "Examination Code not found, please check !" and clears the exam
number and description. On success the exam number and name are shown beside the
code.
Source: SFC734.RPG lines 187-206 (EXAM IFEQ *BLANKS error 8; CHAIN SGMEXML1 N95 error 9).

### BR-009: Accept submits one batch print job on the selected job queue and returns
Cmd07 sets the key to 'KG' and returns to the CLP. The CLP reads option 8228 through
MENU16 to obtain the job queue name, submits SFC735 as batch job SFC735 on that queue
with the store number, period and exam number, and then calls MSGJOBQ with 'SFC735'
to show a status message for the job.
Source: SFC734.RPG lines 209-211 (NKG GOTO START; MOVEL 'KG' KEY1); SFC734CL.CLP lines 52-66 (CHGVAR 8228, CALL MENU16, SBMJOB CALL SFC735 PARM FIDC/PERC/EXMC JOB SFC735 JOBQ, CALL MSGJOBQ).

### BR-010: The listing prints one line per qualifying candidate
In the batch job, the program positions the exam application batch file at store plus
period and, for every row it prints, it requires: a grade master row for the row's
grade number whose exam number matches the selected exam (otherwise the row is
skipped), application status 'C', and a non-blank result-status field. Qualifying
rows are printed in file order with a running sequence number.
Source: SFC735.RPG lines 99-121 (SETLL/READE SXMEAPL2, CHAIN SGMGRD, SXMNUM IFEQ EXMNUM, SXESTS IFNE 'C' skip, SXEORS IFEQ *BLANK skip) and line 214 (ADD 1 SEQ).

### BR-011: The certificate number is year prefix plus application number
Each candidate's certificate number is built by concatenating the first two digits of
the exam period (year) with the 8-character application number, giving a 10-character
number. The number is computed but is not shown on the current report layout.
Source: SFC735.RPG lines 140-143 (MOVEL SXEPER YRC 4, MOVE YRC YRC1 2, MOVEL SXEAP# APP# 8, CAT YRC1 APP# CERT# 10).

### BR-012: The result column was removed; the 'F' blanking logic is dead
A 15/11/2021 change replaced the raw result-status display with a translated result
field (WXRFRS via a call to *XM695) and blanked certificate number and signature line
when the translated result was 'F'. A 28/12/2023 change removed the 'Result' column
from the listing entirely and commented out the *XM695 call, so the translated field
is now always blank and the 'F' blanking branch can never fire. The only live effect
of this history is the comment trail.
Source: SFC735.RPG lines 8-10 (header change log), lines 123-151 (commented *XM695 call, dead WXRFRS IFEQ 'F' branch); SFC735RP.PRTF (no result column in HEADER or DETAIL formats).

### BR-013: Candidate names come from the student master or the candidate file
When the candidate type is '1', the candidate number is chained into the student
master (STMST) and the name assembled from first, middle and last name by the shared
name-assembly utility SST508; otherwise the number is chained into the candidate file
(SXMCAN) and the name assembled from the candidate's first, middle and other name
fields. A chain miss leaves the name blank.
Source: SFC735.RPG lines 153-178 (SXTYPE IFEQ '1': CHAIN STMST, CALL SST508; else CHAIN SXMCAN, CALL SST508; N91/N92 MOVEL *BLANKS CNAME).

### BR-014: Teacher names come from the Yamaha teacher file or the centre teacher master
When the teacher type is '0', the teacher number is chained into the Yamaha teacher
file (SXMTCH); otherwise into the centre teacher master (TCMST). In both cases the
name is assembled by SST508. A chain miss zeroes the printed teacher number, blanks
the teacher type and name.
Source: SFC735.RPG lines 179-212 (SXETTY IFEQ '0': CHAIN SXMTCH; else CHAIN TCMST; CALL SST508; N98/N97 blanking).

### BR-015: Each line carries a fixed signature line; the report ends with a footer marker
Every detail line ends with a fixed run of underscores (the signature line, stored in
error-table row 1 of SFC735, 36 underscores). After the last line the program writes
the footer format, which contains "**** END OF REPORT ****".
Source: SFC735.RPG line 144 (MOVEL ERR,1 CLINE 18) and lines 56-57 (OVRFLW, WRITE FOOTER); SFC735RP.PRTF lines 102-103 (underscore literal) and line 116 (END OF REPORT).

### BR-016: Page control -- header repeats, 18 lines per page
The header format is written before the first detail line and re-written whenever
the printed line count exceeds 18 (page overflow check); the footer write is
preceeded by the same check.
Source: SFC735.RPG lines 79 (LINENO zero), 86-89 (OVRFLW: LINENO IFGT 18 WRITE HEADER) and lines 97, 216-218.

### BR-017: The report header shows job context
Each report page header shows the program name, the centre title (MENUCTL), the date
(with century, from DATE10), the submitting user ID, the time, the exam period, the
page number and the school/store number with its description resolved from the
licencee store master (SFCMST chain, blank on miss).
Source: SFC735.RPG lines 33-45 (parameter moves, CHAIN SFCMST) and 70-76 (OPEN/CHAIN MENUCTL, CALL DATE10); SFC735RP.PRTF lines 12-51 (HEADER layout).

### BR-018: The print file is a 132-column line printer
SFC735RP is created as an SCS line printer file 132 characters wide, titled
"Licencee Exam Certificate Collection Listing" (creation command staged as comments
in the PRTF).
Source: SFC735RP.PRTF lines 121-125 (CRTPRTF FILE(BIDEVPGM/SFC735RP) DEVTYPE(*SCS) PAGESIZE(*N 132)).

---

## 9. User Stories

### US-001 | Select the licencee store, exam period and examination code

As a school administration user,
I want to key or search the licencee store, the exam period and the examination code
on one screen,
So that I can target one licencee school, one period and one examination for the
collection listing.

Acceptance Criteria:
- Cmd02 opens the licencee store search; a selected store shows its description from
  the licencee store master, a cancelled search leaves the screen unchanged, and a
  store with no master row shows no description (BR-003).
- Cmd03 opens the exam search; the resolved exam number and name are shown beside
  the code (BR-004).
- The exam period is entered as a 6-digit YYYYMM value.

### US-002 | Have selections validated against the store, candidate and exam masters

As a school administration user,
I want every selection to be validated before I can accept,
So that I never submit a listing for a store, period or exam that cannot be printed.

Acceptance Criteria:
- A blank store is rejected with "Store / School must not be blank !"; a store not in
  the master is rejected with "Store / School not exist, please check !" (BR-005).
- A blank period is rejected with "Exam Period must not be blank !"; an impossible
  period date is rejected with "Invalid date keyed in !" (BR-006).
- With no candidate rows for the store and period: "No candidate found for this
  PERIOD !"; with rows but none confirmed: "Result not being updated yet, collection
  list not available!" (BR-007).
- A blank exam code is rejected with "Examination Code must not be blank !"; an
  unknown code with "Examination Code not found, please check !" (BR-008).

### US-003 | Submit the collection listing as a batch print job

As a school administration user,
I want Accept to submit the listing as a batch print job on the configured job queue
and show me a status message,
So that the report is produced without keeping me at the screen.

Acceptance Criteria:
- On Cmd07 the CLP obtains the job queue from system option 8228 via MENU16,
  submits SFC735 as batch job SFC735 with the store number, period and exam number,
  and displays the MSGJOBQ status message for that job (BR-009).
- On Cmd01 the program simply returns without submitting (BR-002).

### US-004 | Receive the printed listing with candidate, grade, teacher and signature fields

As a certificate-collection clerk at a licencee school,
I want the report to list each qualifying candidate with name, grade, teacher and a
signature line,
So that I can collect certificates from candidates and record their signatures.

Acceptance Criteria:
- One line per candidate whose grade row matches the selected exam, whose status is
  'C' and whose result is not blank, in file order with a running sequence number
  (BR-010).
- The candidate name is assembled from the student master (type '1') or candidate
  file (other types) via the shared name utility; the teacher name from the Yamaha
  teacher file (type '0') or centre teacher master, blank when the master row is
  missing (BR-013, BR-014).
- Each line ends with a blank signature line and the report ends with
  "**** END OF REPORT ****" (BR-015).
- Each page header repeats the program context: program name, centre title, date,
  user, time, period, page, school/store number and description (BR-017), with at
  most 18 detail lines per page (BR-016).
- Each candidate's certificate number is the 2-digit year of the period plus the
  8-character application number (currently computed, not printed on the layout)
  (BR-011).

### US-005 | Be told plainly when nothing can be printed yet

As a school administration user,
I want a specific on-screen reason whenever a submission is refused,
So that I know whether the problem is the store, the period, the exam or the results
not being updated yet.

Acceptance Criteria:
- Each of the eight validation failures shows its own distinct message and re-displays
  the screen for correction (BR-005, BR-006, BR-007, BR-008, V-01..V-08).
- The "results not updated yet" case is reported separately from the "no candidates
  at all" case (BR-007).

## Known Gaps and Business Risks

- MENU16, SFC599 and SXM505 are not in the source mirror; job-queue selection and
  the two search screens are "Unable to determine from source code."
- File layouts for SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST
  are not staged; behaviour statements rest on RPG usage only.
- Error 3 ("You are not authorised to access this school.") is defined but never
  used; there is no per-school authorization in the panel.
- The certificate number is computed but not printed; the dead 'F'-result blanking
  branch remains in the batch program.

## Considerations for Modernisation

- Provide on-demand printing with preview and inline job status instead of a
  fire-and-forget batch job.
- Document candidate type and teacher type codes and the grade/exam-number match
  rule; clean up dead code (error 3, WXRFRS branch, unprinted certificate number).

---

## 9A. Embedded ERD (Business View)

> **Module:** Prt Licencee Cert Collection List (SFC734CL / SFC734 / SFC735)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST, MENUCTL; printer SFC735RP (SCS 132)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

All database files are read-only for this module. The panel (SFC734) validates the
selections against the licencee store master, the exam application batch file and the
exam master. The batch job (SFC735) re-reads the exam application batch file for the
store and period and resolves each candidate's grade, name and teacher from the
grade, student, candidate, Yamaha-teacher and centre-teacher masters.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Licencee Store Master | SFCMST | SCSRC | Store number (chain) | Store existence check and description (panel and batch) |
| Exam Application Batch | SXMEAPL2 | SCSRC | Store number + period (position key) | Central -- candidate rows: status, result, grade, candidate number/type, teacher number/type, application number, exam period |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain) | Exam number and name resolution (panel) |
| Grade Master | SGMGRD | SCSRC | Grade number (chain) | Grade name and the exam number the grade belongs to (batch) |
| Student Master | STMST | SCSRC | Candidate number (chain) | Candidate name when candidate type is '1' (batch) |
| Candidate | SXMCAN | SCSRC | Candidate number (chain) | Candidate name for other candidate types (batch) |
| Yamaha Teacher | SXMTCH | SCSRC | Teacher number (chain) | Teacher name when teacher type is '0' (batch) |
| Centre Teacher Master | TCMST | SCSRC | Teacher number (chain) | Teacher name for other teacher types (batch) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Collection Listing | SFC735RP (printer) | -- | -- | Staged companion; SCS 132-column report |

### 9A.2 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

#### 9A.2.1 Licencee Store Master (SFCMST)

Register of licencee (franchise) stores. Chained by the store number keyed or found
via the store search command; the description is shown on the screen and in the
report header. File source not staged; fields provable from SFC734.RPG / SFC735.RPG
usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNO (chain) | Numeric 3,0 (inferred) | PK (inferred) | 3-digit licencee store number keyed on the screen |
| Store Description | SFFRDS | Character 40 (inferred) | -- | Shown on screen and in the report header; blank when the chain misses |

#### 9A.2.2 Exam Application Batch (SXMEAPL2)

Candidate-level exam application rows for licencee stores, keyed by store number
plus exam period. Source of the panel's existence/status checks and of every printed
line in the batch job. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | (record key part 1) | Numeric 3,0 (inferred) | Position key | From the screen store number |
| Exam Period | (record key part 2) | Numeric 6,0 (inferred) | Position key | From the screen period (YYYYMM) |
| Application Status | SXESTS | Character 1 (inferred) | -- | 'C' = confirmed; required for panel pass and for printing |
| Result Status | SXEORS | Character (inferred) | -- | Must be non-blank for a line to print; previously displayed, column removed 28/12/2023 |
| Grade Number | SXGRDN | (inferred) | -- | Chain key into the grade master |
| Candidate Number | SXNUMB | (inferred) | -- | Chain key into student master or candidate file |
| Candidate Type | SXTYPE | Character 1 (inferred) | -- | '1' = student master; other = candidate file |
| Teacher Number | SXETCH | (inferred) | -- | Chain key into Yamaha teacher file or centre teacher master |
| Teacher Type | SXETTY | Character 1 (inferred) | -- | '0' = Yamaha teacher file; other = centre teacher master |
| Exam Period (row) | SXEPER | Character 6 (inferred) | -- | First two digits (year) prefix the certificate number |
| Application Number | SXEAP# | Character 8 (inferred) | -- | Suffix of the 10-character certificate number |

#### 9A.2.3 Exam Master (SGMEXML1)

Register of examinations. Read-only; resolves the exam number and name from the exam
code. File source not staged; fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM | Character 8 | PK (inferred) | Keyed or returned by the Cmd03 search program |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Shown on the screen; passed to the batch job; compared with the grade row's exam number in the batch job |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed beside the code |

#### 9A.2.4 Grade Master (SGMGRD)

Grade register. Chained by the candidate row's grade number in the batch job;
supplies the grade name and the exam number the grade belongs to. File source not
staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | (chain key) | (inferred) | PK (inferred) | From the candidate row |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the selected exam number or the candidate row is skipped |
| Grade Name | SXMGNM | Character 8 (inferred) | -- | Printed in the grade column |

#### 9A.2.5 Student Master (STMST)

Student register. Chained by the candidate number when the candidate type is '1';
name parts assembled by SST508. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Candidate Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Last Name | SSFNAM / SSLNAM / SSONAM | Character | Assembled by SST508 into the printed candidate name; blank when the chain misses |

#### 9A.2.6 Candidate (SXMCAN)

Candidate register for non-'1' candidate types. Chained by the candidate number;
name parts assembled by SST508. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Candidate Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Other Name | SXCFNA / SXCLNA / SXCONA | Character 40 | Assembled by SST508 into the printed candidate name; blank when the chain misses |

#### 9A.2.7 Yamaha Teacher (SXMTCH)

Yamaha (head-office) teacher register. Chained by the teacher number when the
teacher type is '0'; name parts assembled by SST508. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain field) | Numeric 5,0 (inferred) | From the candidate row; printed zero-suppressed |
| First / Middle / Other Name | SXFNAM / SXLNAM / SXONAM | Character 40 | Assembled by SST508 into the printed teacher name |

#### 9A.2.8 Centre Teacher Master (TCMST)

Centre (local) teacher register. Chained by the teacher number for other teacher
types; name parts assembled by SST508. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain field) | (inferred) | From the candidate row |
| First / Middle / Other Name | STFNAM / STLNAM / STONAM | Character 40 | Assembled by SST508 into the printed teacher name |

#### 9A.2.9 System Control (MENUCTL)

Screen/report title text. Read in the batch job for the centre title. Available
(CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Centre Title | CTLCTR | Character 40 | Report header (position 47) |

#### 9A.2.10 Collection Listing (SFC735RP)

Staged companion printer file (SCS, 132 columns). Header carries the program name,
centre title, date, user ID, time, period, page and school/store number plus
description; detail lines carry sequence number, candidate name (28 chars), grade
(8 chars), teacher number (5 digits), teacher type, teacher name (28 chars) and a
36-character signature line; footer carries "**** END OF REPORT ****".

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Application Batch | Licencee Store Master | SXMEAPL2 -> SFCMST | Many-to-one, read-only | Confirmed (usage) | Store existence check and description; chain miss clears the description. |
| R-002 | Exam Application Batch | Exam Master | SXMEAPL2 -> SGMEXML1 | Many-to-one, read-only | Inferred | Selection is made on the exam master side in the panel; no direct chain in the batch job. |
| R-003 | Exam Application Batch | Grade Master | SXMEAPL2 -> SGMGRD | Many-to-one, read-only | Confirmed (usage) | Grade name per candidate row; rows without a grade row are skipped. |
| R-004 | Grade Master | Exam Master | SGMGRD -> SGMEXML1 | Many-to-one, read-only | Inferred (comparison) | The grade row's exam number must equal the selected exam or the candidate is skipped. |
| R-005 | Exam Application Batch | Student Master / Candidate | SXMEAPL2 -> STMST / SXMCAN | One-to-one per row, read-only | Confirmed (usage) | Candidate name by candidate type; chain miss leaves the name blank. |
| R-006 | Exam Application Batch | Yamaha Teacher / Centre Teacher | SXMEAPL2 -> SXMTCH / TCMST | One-to-one per row, read-only | Confirmed (usage) | Teacher name by teacher type; chain miss zeroes the number and blanks the name. |
| R-007 | Exam Application Batch | Collection Listing | (selection) -> SFC735RP | Control flow | Confirmed | Qualifying rows (grade match, status 'C', result non-blank) print one line each. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Two-stage production | Panel validates and returns; the CLP submits the actual print as a separate batch job (SFC735) on the MENU16-selected queue. |
| Name assembly is shared | All personal names (candidate and teacher) are assembled by SST508 from first/middle/last parts; there are no stored full-name fields in the printed flow. |
| Type-driven master selection | Candidate type '1' selects the student master, other types the candidate file; teacher type '0' selects the Yamaha teacher file, other types the centre teacher master. |
| Result column history | The result was displayed, then translated (15/11/2021), then removed from the layout (28/12/2023); the non-blank result requirement remains as a filter only. |
| No writes | No database file is written by any program in this module. |

### 9A.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENCEE_STORE_MASTER {
        numeric StoreNumber PK
        string StoreDescription
    }
    EXAM_APPLICATION_BATCH {
        numeric StoreNumber FK
        numeric ExamPeriod FK
        string ApplicationStatus
        string ResultStatus
        numeric GradeNumber FK
        numeric CandidateNumber FK
        char CandidateType
        numeric TeacherNumber FK
        char TeacherType
        string ApplicationNumber
    }
    EXAM_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber FK
        string GradeName
    }
    STUDENT_MASTER {
        numeric CandidateNumber PK
        string FirstName
        string MiddleName
        string LastName
    }
    CANDIDATE {
        numeric CandidateNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    YAMAHA_TEACHER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    CENTRE_TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleName
        string OtherName
    }
    SYSTEM_CONTROL {
        string CentreTitle
    }
    COLLECTION_LISTING {
        numeric Sequence
        string CandidateName
        string GradeName
        numeric TeacherNumber
        string TeacherName
        string CertificateNumber
        string SignatureLine
    }
    EXAM_APPLICATION_BATCH }o--|| LICENCEE_STORE_MASTER : "held at store"
    EXAM_APPLICATION_BATCH }o--|| EXAM_MASTER : "applies to exam"
    EXAM_APPLICATION_BATCH }o--|| GRADE_MASTER : "examined in grade"
    GRADE_MASTER }o--|| EXAM_MASTER : "grade belongs to exam"
    EXAM_APPLICATION_BATCH }o--o| STUDENT_MASTER : "type 1 candidate name"
    EXAM_APPLICATION_BATCH }o--o| CANDIDATE : "other candidate name"
    EXAM_APPLICATION_BATCH }o--o| YAMAHA_TEACHER : "type 0 teacher name"
    EXAM_APPLICATION_BATCH }o--o| CENTRE_TEACHER_MASTER : "other teacher name"
    EXAM_APPLICATION_BATCH ||--o| COLLECTION_LISTING : "qualifying row prints one line"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-006 are application-enforced. | Data integrity risk |
| Job queue selection not documented | MENU16 / option 8228 not staged. | Deployment/migration unknown |
| Type codes undocumented | Meaning of candidate type and teacher type values beyond '0'/'1' is not in the staged source. | Business-rule risk in reimplementation |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Licencee Store | Must not be blank (zero) | "Store / School must not be blank !" (error 1), redisplay |
| V-02 | Licencee Store | Must exist in the licencee store master | "Store / School not exist, please check !" (error 2), description cleared, redisplay |
| V-03 | Exam Period | Must not be blank (zero) | "Exam Period must not be blank !" (error 4), redisplay |
| V-04 | Exam Period | Valid first-day-of-period calendar date (SGM525) | "Invalid date keyed in !" (error 6), redisplay |
| V-05 | Store + Period | At least one row in SXMEAPL2 | "No candidate found for this PERIOD !" (error 5), redisplay |
| V-06 | Store + Period | At least one row with status 'C' | "Result not being updated yet, collection list not available!" (error 7), redisplay |
| V-07 | Examination Code | Must not be blank | "Examination Code must not be blank !" (error 8), redisplay |
| V-08 | Examination Code | Must exist in the exam master | "Examination Code not found, please check !" (error 9), exam number/description cleared, redisplay |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Licencee store selection | Input value | Store number plus master-resolved description |
| Exam period | Input value | YYYYMM, validated as a first-day-of-period date |
| Examination selection | Input value | Exam code plus master-resolved number and name |
| Candidate existence check | Computed value | SETLL/READE scan result: none / unconfirmed / confirmed |
| Batch submission | Program call | SFC735 job with store, period, exam number on the MENU16 queue |
| Qualifying candidate line | Report line | Sequence, name, grade, teacher number/name, signature line |
| Certificate number | Computed value | 2-digit year + 8-character application number (not printed) |
| Collection listing | Output artifact | SFC735RP spooled report |

---

## 12. Database Analysis

### 12.1 Licencee Store Master (SFCMST)
Chained by store number in both the panel and the batch job. No writes.

### 12.2 Exam Application Batch (SXMEAPL2)
Positioned at store number + period (SETLL), forward read. Panel: existence and
status scan only. Batch: full scan for report lines. No writes.

### 12.3 Exam Master (SGMEXML1)
Chained by exam code in the panel for the number and name. No writes.

### 12.4 Grade Master (SGMGRD)
Chained by grade number in the batch job. No writes.

### 12.5 Student Master (STMST) / 12.6 Candidate (SXMCAN)
Chained by candidate number in the batch job, selected by candidate type. No writes.

### 12.7 Yamaha Teacher (SXMTCH) / 12.8 Centre Teacher Master (TCMST)
Chained by teacher number in the batch job, selected by teacher type. No writes.

### 12.9 System Control (MENUCTL) and Collection Listing (SFC735RP)
MENUCTL chained in the batch job for the centre title. SFC735RP is the only output
file (spooled report).

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See the mermaid block in section 9A.5 (same figure).

---

## 13. Data Flow

Screen store number -> SFCMST chain (description) -> screen period + exam code ->
SGM525 date check -> SXMEAPL2 SETLL/READE (existence, status 'C') -> SGMEXML1 chain
(exam number, name) -> F7 -> CLP: MENU16 option 8228 (job queue) -> SBMJOB SFC735
(store, period, exam number) -> batch: SXMEAPL2 positioned read -> SGMGRD chain
(grade name, exam-number match) -> STMST/SXMCAN + SST508 (candidate name) ->
SXMTCH/TCMST + SST508 (teacher name) -> SFC735RP report (header/detail/footer);
CLP: MSGJOBQ status message.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection screen
Program id 'SFC734' (row 2, white), centre title from MENUCTL (row 1, reverse),
title "Print Licencee Exam Collection Listing" (rows 2-3, reverse), Date (row 1,
yellow, DD/MM/YYYY) and Time (row 2, yellow), "To Print Listing For:" (underline,
row 6), "Licencee Store....:" with the 3-digit zero-suppressed store number (row 8,
turquoise) and 40-character blue description, "Examination Period:" with the
6-digit zero-suppressed period (row 10, turquoise) and "( YYYYMM )" pink hint,
"Examination Code..:" with the 8-character code (row 12, turquoise), the resolved
6-digit zero-suppressed exam number beside it and the 40-character pink exam name
(row 13), CTLSCR (row 21, underline). Red highlighted error line at row 19
(60 chars). Command help: "Cmd 01 = Return" (row 22), "Cmd 02 = Srch Licencee
Store" (row 22), "Cmd 03 = Srch Exam Code" (row 22), "Cmd 07 = Accept" (row 23, red
highlight). Field flags 21 (store), 22 (period), 23 (exam) reverse-video with
colour change on error.

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Examination Certificate Collection Listing | SFC735RP (staged) | SFC735 batch job (staged) | Per page: header (program, centre title, date, user, time, period, page, school/store). Per qualifying candidate: sequence, name, grade, teacher number, teacher name, signature line. Footer: "**** END OF REPORT ****". |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SFC734CL | SGM580 | CALL | School-user authority check ('SCH', min level 1, PRGNM SFC734) | Available (staged _SUBPROGRAMS) |
| SFC734CL | SFC734 | CALL | Panel with 5 by-reference parameters | Available (staged, same folder) |
| SFC734CL | MENU16 | CALL | Read system option 8228 -> batch job queue name | Not found |
| SFC734CL | SFC735 | SBMJOB (batch) | Print program with store, period, exam number | Available (staged, same folder) |
| SFC734CL | MSGJOBQ | CALL | Status message for job SFC735 | Available (staged _SUBPROGRAMS) |
| SFC734 | DAT508 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SFC734 | DAT507 | CALL | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SFC734 | SFC599 | CALL (Cmd02) | Licencee store search (returns store number) | Not found |
| SFC734 | SXM505 | CALL (Cmd03) | Exam code search (returns exam code) | Not found |
| SFC734 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SFC735 | DATE10 | CALL | System date with century (report header) | Available (staged _SUBPROGRAMS) |
| SFC735 | SST508 | CALL | Name assembly (candidate and teacher names) | Available (staged _SUBPROGRAMS) |
| SFC735 | *XM695 | -- | Result translation; commented out, no longer called | Not found (and not called) |

### 16.2 Display and Printer Files

| File | Used by | Formats / device |
|---|---|---|
| SFC734FM | SFC734 | SCRN1 |
| SFC735RP | SFC735 | HEADER / DETAIL / FOOTER, SCS 132 columns |

---

## 17. Error Handling

Panel errors are on-screen messages from the 9-row table (one row unreachable, see
Technical Observations) shown on the row-19 error line; indicators 21-23 flag the
offending field. The CLP cancels silently on a failed SGM580 check. The batch job
has no error messages of its own: chain misses degrade gracefully (blank names,
zeroed teacher number, blank store description) and unqualifying rows are skipped
silently. MSGJOBQ surfaces the submitted job's status to the user.

---

## 18. Security

The CLP wrapper SFC734CL performs the standard school-user authority check:
RTVUSRPRF then CALL SGM580 with user type 'SCH', minimum level 1, program reference
'SFC734'; an unsuccessful cancel code ends the CLP before SFC734 opens. SFC734 and
SFC735 perform no further check (the defined error 3 about school authorization is
never used). The batch job runs under the submitting user profile. Whether MENU16
restricts the job queue choice is Unable to determine from source code (not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SFC734CL[SFC734CL CLP]
    SFC734CL --> SGM580[SGM580 auth check]
    SFC734CL --> SFC734[SFC734 panel]
    SFC734CL --> MENU16[MENU16 option 8228, Not found]
    SFC734CL --> MSGJOBQ[MSGJOBQ job message]
    SFC734CL -->|SBMJOB batch| SFC735[SFC735 batch print]
    SFC734 --> DAT508[DAT508]
    SFC734 --> DAT507[DAT507]
    SFC734 --> SFC599[SFC599 store search, Not found]
    SFC734 --> SXM505[SXM505 exam search, Not found]
    SFC734 --> SGM525[SGM525]
    SFC735 --> DATE10[DATE10]
    SFC735 --> SST508[SST508 name assembly]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SFC734CL | CLP wrapper (auth, submission, message) |
| 2 | SFC734 | Panel (primary) |
| 2 | SFC735 | Batch print (submitted job) |
| 3 | SFC599 / SXM505 / MENU16 | Search and option programs (Not found) |
| 3 | SGM580, DAT508, DAT507, SGM525, DATE10, SST508, MSGJOBQ | Shared utilities (Available) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SFC734FM display file] --> RPG[SFC734 panel]
    CLP[SFC734CL] --> RPG
    CLP --> AUTH[SGM580]
    CLP --> OPT[MENU16, Not found]
    CLP --> MSG[MSGJOBQ]
    CLP -->|SBMJOB| BPRG[SFC735 batch print]
    RPG --> SFCMST[(SFCMST)]
    RPG --> EAP[(SXMEAPL2)]
    RPG --> EXM[(SGMEXML1)]
    RPG --> S99[SFC599, Not found]
    RPG --> S05[SXM505, Not found]
    BPRG --> EAP
    BPRG --> SGMGRD[(SGMGRD)]
    BPRG --> STMST[(STMST)]
    BPRG --> SXMCAN[(SXMCAN)]
    BPRG --> SXMTCH[(SXMTCH)]
    BPRG --> TCMST[(TCMST)]
    BPRG --> PRTF[(SFC735RP)]
```

---

## 21. Logical Architecture

Presentation (SFC734FM) / control (SFC734CL auth + submission; SFC734 selection and
validation) / batch output (SFC735 -> SFC735RP) / integration (SFC599, SXM505,
MENU16 -- all not staged) / shared services (SGM580, DAT508, DAT507, SGM525, DATE10,
SST508, MSGJOBQ, MENUCTL) / data (read-only files). Classic OPM panel with
fire-and-forget batch print dispatch on an option-selected job queue.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.10 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SFC734.RPG is 227 lines (single-screen validation panel); SFC734CL.CLP is 69 lines
(auth + SBMJOB pattern); SFC735.RPG is 228 lines (straight-line report build). No
loops of concern; the only scan is the SXMEAPL2 READE.

### 23.2 Notable Patterns
- The CLP passes store, period, exam number and key BY REFERENCE so the panel fills
  them and the CLP reuses them for the batch submission without a second call.
- MENU16 option 8228 is the standard system mechanism for choosing the batch job
  queue (same pattern in other SGM/SGM-family CLPs).
- The panel re-validates everything on every screen pass (including the SXMEAPL2
  scan) -- there is no "already validated" shortcut.
- SFC735 reuses the ERR table trick: table row 1 holds the signature underscores,
  not an error message.
- The DSPF defines ROLLUP(88)/ROLLOWS(89) but the RPG never tests indicators 88/89;
  the keys are inert in this program.

### 23.3 Missing Documentation
- MENU16, SFC599 and SXM505 are absent from the source mirror; their behaviour is
  Unable to determine from source code.
- SFCMST/SXMEAPL2/SGMEXML1/SGMGRD/STMST/SXMCAN/SXMTCH/TCMST file definitions are not
  staged; keys inferred from usage.
- The meaning of candidate type and teacher type values beyond '0'/'1' is not in the
  staged source.

### 23.4 Commented-out / removed code
- SFC735.RPG lines 123-138: the *XM695 call block (result translation into WXRFRS
  with date arithmetic) is fully commented out after the 28/12/2023 change; WXRFRS
  is MOVEL'd to blank instead.
- SFC735.RPG lines 146-151: the WXRFRS IFEQ 'F' branch (blanking CERT# and CLINE)
  remains but is dead because WXRFRS is always blank.
- SFC734.RPG: error table row 3 "You are not authorised to access this school." is
  defined but never assigned -- there is no per-school authorization check in the
  current code.
- SFC734.RPG line 167: a duplicated commented READE line after the AGAIN tag.
- SFC734FM.DSPF: ROLLUP(88)/ROLLOWS(89) defined but unused by the RPG.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SFCMST | Not found (layout); accessed by SFC734 and SFC735 |
| SXMEAPL2 | Not found (layout); accessed by SFC734 and SFC735 |
| SGMEXML1 | Not found (layout); accessed by SFC734 |
| SGMGRD | Not found (layout); accessed by SFC735 |
| STMST | Not found (layout); accessed by SFC735 |
| SXMCAN | Not found (layout); accessed by SFC735 |
| SXMTCH | Not found (layout); accessed by SFC735 |
| TCMST | Not found (layout); accessed by SFC735 |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs

| Program | Mark |
|---|---|
| SFC734 | Available (staged, primary) |
| SFC734CL | Available (staged, same folder) |
| SFC735 | Available (staged, same folder) |
| SGM580 | Available (staged _SUBPROGRAMS) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DATE10 | Available (staged _SUBPROGRAMS) |
| SST508 | Available (staged _SUBPROGRAMS) |
| MSGJOBQ | Available (staged _SUBPROGRAMS) |
| MENU16 | Not found |
| SFC599 | Not found |
| SXM505 | Not found |
| *XM695 | Not found (and commented out in SFC735) |

### A.3 Display Files

| File | Mark |
|---|---|
| SFC734FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SFC735RP | Available (staged, same folder -- SCS 132-column listing) |

### A.5 Summary

All primary, CLP, batch and printer sources are staged. Three called programs
(MENU16, SFC599, SXM505) are Not found in staging; all shared date/name/auth
utilities are Available. All database .pf definitions are Not found in staging
(behaviour documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SFC734.RPG | 227 | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734.RPG |
| SFC734CL.CLP | 69 | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734CL.CLP |
| SFC734FM.DSPF | 78 | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734FM.DSPF |
| SFC735.RPG | 228 | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC735.RPG |
| SFC735RP.PRTF | 130 | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC735RP.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S511-S515 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SFC734CL.CLP

| CALL/SBMJOB target | Purpose | Where staged |
|---|---|---|
| SGM580 | School-user authority check ('SCH', min level 1, PRGNM SFC734) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM580.rpg -- Available |
| SFC734 | Panel program (by-reference parameters) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC734.RPG -- Available (staged, same folder) |
| MENU16 | Read option 8228 (batch job queue) | Not found |
| SFC735 (SBMJOB) | Batch print program (store, period, exam number) | 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\SFC735.RPG -- Available (staged, same folder) |
| MSGJOBQ | Job status message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ -- Available |

### SFC734.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg -- Available |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| SFC599 | Licencee store search (Cmd02) | Not found |
| SXM505 | Exam code search (Cmd03) | Not found |
| SGM525 | Date format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |

### SFC735.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg -- Available |
| SST508 | Name assembly (candidate, teacher) | 01_SOURCE_FILE\_SUBPROGRAMS\SST508.rpg -- Available |
| *XM695 | Result translation (commented out, not called) | Not found |

---

*End of SFC734 Complete Functional Specification -- Business View v2.0, module S513.*
