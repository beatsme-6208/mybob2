# SXM568 -- Examination Fee Table Listing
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

The Examination Fee Table Listing module (S514) prints a listing of the examination
fee table. The CLP wrapper SXM568CL -- which performs no program-level authority
check -- obtains a temporary member name (MBRGET), adds it to the work file WRKDPT
(ADDMBR), overrides the file to that member, and calls the panel SXM568 with status,
creation-date and cancel-code parameters. The panel lets the user choose an exam
code (single, multi via SXM566, or blank for all), a fee status (validated against
the SZSTSF table, with "?" resolving the system default), and an exam fee creation
date (blank for all; otherwise a valid, non-future DDMMYYYY date). On Accept, the
panel writes one selection record per chosen exam to the temporary member; the CLP
then reads option 8228 via MENU16 for the batch job queue, submits SXM512JQ as job
SXM512JQ (status, date, member), and displays the MSGJOBQ status message. The batch
job (SXM512) walks the exam master, keeps only exams present in the selection, and
for each grade of a kept exam prints the qualifying fee records (creation-date
match; 'A' keeps not-yet-ended fees, 'I' keeps ended fees) with exam/facility/misc
amounts, the hidden-but-charged examiner fee included in the total, the GST flag
treatment (exclusive/inclusive/none), the GST rate from GETGST, the exam period and
the start/end/updated dates. The report is a 132-column SCS printer file (SXM512RP)
with an "Exam :" break line per exam and an END OF REPORT footer. The module
targets OPM RPG III on IBM i (AS/400), fixed-format.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM568.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568.RPG |
| SXM568CL.CLP | CLP wrapper (work-file setup, call, batch submit) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568CL.CLP |
| SXM568FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568FM.DSPF |
| SXM512.RPG | Batch report program (companion) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512.RPG |
| SXM512JQ.CLP | Job-queue CLP for the batch run (companion) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512JQ.CLP |
| SXM512RP.PRTF | Printer file -- fee listing (companion) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512RP.PRTF |

### 1.2 Scope

**In scope:** CLP behaviour (work-file staging, submission, job message), panel
behaviour (selection, validation, work-file write), batch report behaviour (exam/
grade/fee traversal, filters, GST computation), and the staged printer definition.

**Out of scope (Not found or not staged):** MENU16 (job queue selection), SXM566
(multi-exam selection); the SZSTSF fee status table contents; physical file
definitions of all database files (layouts inferred from usage only).

---

## 2. Program Overview

### 2.1 SXM568CL -- CLP Wrapper (primary entry)

Declarations: &MBR1, &CANCOD, &WXESTS (1), &WXECDT (8,0) / &WXECDTC (8), plus
job-queue variables (&CTLQS 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL,
&RUNQ). Flow: CALL MBRGET (&MBR1); CALL ADDMBR ('WRKDPT' &MBR1); OVRDBF FILE(WRKDPT)
MBR(&MBR1); CALL SXM568 (&WXESTS &WXECDT &CANCOD). If &CANCOD = 'KA' (user
returned): CALL ZAPMBR ('WRKDPT ' &MBR1) and end. Otherwise: CHGVAR &CTLQS to 8228,
CALL MENU16 (job queue in &CTLQAL), CHGVAR &RUNQ and &WXECDTC, SBMJOB CALL
PGM(SXM512JQ) PARM(&WXESTS &WXECDTC &MBR1) JOB(SXM512JQ) JOBQ(&RUNQ), CALL MSGJOBQ
PARM('SXM512JQ '). End label: DLTOVR FILE(*ALL). Note: there is no SGM580/GETUSR
authority call in this CLP.

### 2.2 SXM568.RPG -- Panel Program

OPM RPG, fixed format, 236 lines. Entry PLIST: WXESTS (1), WXECDT (80), CANCOD (2).
Files: SXM568FM (workstation), MENUCTL (chain, UC), SGMEXML1 (chain), WRKDPT
(update/append, key). DSC table (2 rows): "(Blank = all)", "Multi-selected". ERR
table (5 rows) at row 14; indicators 21 (exam code), 22 (multi/write-protect), 23
(status), 24 (date) flag fields.

INIT: blanks the exam fields; sets the exam-name label to "(Blank = all)" and the
status description likewise; MEXCDE = 'N'; gets the century date (DAT508 + DAT507
-> WSYSD); defaults the creation-date field (VXECDT) to today's date.

Main loop on SCRN1: Cmd01 (KA) sets CANCOD='KA' and returns. Cmd02 (KB) calls SXM566
(return MEXCDE): 'Y' -> indicator 22 on (write-protect), label "Multi-selected";
else -> indicator 22 off, label "(Blank = all)", MEXCDE 'N'. Single-mode exam-code
validation (N22): non-blank code must chain SGMEXML1 (else error 1), on hit the exam
name is displayed. Fee-status validation: if WXESTS non-blank -- '?' resolves the
default from the SZSTSF table via TBLF03 (fallback: previously held status), then
TBLF04 verifies the value (else error 2 "Record status is not valid."), on success
the 35-char description is displayed. Creation-date validation: zero (blank) ->
internal date zeroed; else SGM525 format check (error 4), DAT506 year range (its
text), DAT507 DMY->YMD, and the date must not exceed the system date (error 5). On
F7 (KG): EXSR WRTDTA, CANCOD='KG', return.

WRTDTA: in single mode (N22) -- with a code: one WRKDPT record for the chained exam;
with a blank code: SETLL *LOVAL and a full sequential read of SGMEXML1 writing one
record per exam. Each record: exam number (ASNUM), zeroed IDEPT/ISDEPT/ICLAS/ISCLAS,
MEXCDE 'Y'; a CHAIN prevents duplicates. In multi mode no records are written here.

### 2.3 SXM568FM.DSPF -- Display File

Single format SCRN1, 24 x 80: program id 'SXM568' (row 1), centre title from
MENUCTL (row 1, reverse), Date (row 1, yellow, DD/MM/YYYY) and Time (row 2, yellow
highlight), title "Print Examination Fee Listing" (rows 2, reverse), "Exam
Code....:" with WXMSNM (8 chars, blankable, row 6; under indicator 22 it becomes
non-displayable/protected and underlined) and WXMNAM (40 chars, yellow), "Status.
......:" with WXESTS (1 char, blankable, row 8, turquoise, underline), the blue "?"
hint and WXESTT (35 chars, green), "Creation Date:" with VXECDT (8-digit date,
blankable, row 10, DD/MM/YYYY word) and the "( Blank For All )" hint. Commands:
"Cmd 01 = Return", "Cmd 02 = Multi Exam Code", "Cmd 07 = Accept Selections" (row
23, pink highlight). Red error line at row 21; CTLSCR at row 22.

### 2.4 SXM512JQ.CLP -- Job-Queue CLP (companion)

Entry parameters: &WXESTS (1), &WXECDTC (8), &MBR1 (8). Flow: OVRDBF FILE(WRKDPT)
MBR(&MBR1); OVRDBF FILE(WRKDLB) MBR(&MBR1) (leftover -- SXM512 does not open
WRKDLB); CHGVAR &WXECDT from character; CALL SXM512 (&WXESTS &WXECDT); CALL ZAPMBR
('WRKDPT ' &MBR1); end: DLTOVR FILE(*ALL).

### 2.5 SXM512.RPG -- Batch Report Program (companion)

OPM RPG, fixed format, 291 lines. Entry PLIST: WXESTS (1), WXECDT (80, YYYYMMDD).
Files: MENUCTL, OPTIONS (chain, UC), INVDAT (chain), SGMEXML1 (sequential),
SGMGRDL2 (positioned by exam number), SGMEXF (positioned by grade number), WRKDPT
(chain), SXM512RP (printer). Header change log (comments): created 16/01/2001
(TEECH); 27/08/2003 (TAYLH) print by exam code or creation date, layout modified;
02/01/2009 (TEECH) recompile for new SGMEXM/SXMSTS fields; 20/11/2012 (TEECH) added
GST-free examination collection (ABRSM collected for SSO); 25/02/2016 (TAYLH)
removed examiner fee display and added exam period.

INIT: open/chain/close MENUCTL; chain OPTIONS 7503 -> VCODE (GST code, blank on
miss); chain INVDAT 1 -> WQDATE/WICENT (GST date/century, zero on miss); DAT508 +
DAT507 -> WSYSD; indicator 01 (header-once flag) on. The selected creation date is
converted to DMY into VXECDT for the header (indicator 71 when non-zero).

PRTDTA: sequential READS of SGMEXML1; an exam is skipped unless CHAIN WRKDPT hits
by exam number. For each kept exam: SETLL/READS SGMGRDL2 by exam number; for each
grade SETLL/READS SGMEXF by grade number; a fee record is skipped when a creation
date was selected and the record's creation date differs, and is skipped by the
status rule: end date (or 99999999) < system date with status 'A', or >= system
date with status 'I'. On exam change an "Exam :" break line is written. The detail
line carries grade number/name/description, the exam, facility, misc and exam-paper
amounts, the GST flag, the computed total and rate (GETRAT + GST handling), the
exam period, and the start/end/updated dates converted to DMY, plus the record
status. INTDTL resets the detail fields after each write. OVRFLW writes the header
only when indicator 01 is on (first page).

GETRAT: query date = the INVDAT GST date/century when the fee record's end date is
on/after the system date, else the fee record's end date with century inferred
(year 40-99 -> 0, else 1); CALL GETGST (VCODE, century, date) -> rate and validity;
invalid -> 0; displayed rate = rate x 100.

GST handling: total = exam fee + facility fee + misc fee + examiner fee (examiner
fee display removed 25/02/2016, still added). Flag 'N'/' ': GST = total x rate / 100
(5-digit precision, rounded) added to the total. Flag 'Y': total unchanged. Flag
'A': total unchanged, displayed rate forced to zero.

### 2.6 SXM512RP.PRTF -- Fee Listing Printer (companion, staged)

SCS line printer, 132 columns (creation command staged as comments: CRTPRTF
FILE(BIDEVPGM/SXM512RP) DEVTYPE(*SCS) TEXT('Examination Fee Listing') PAGESIZE(*N
132)). HEADER: program name, centre title (REFFLD MENUCTL/CTLCTR), Date, user ID,
"Examination Fee Table", Time, "Fee Status :" with the status, Page, and under
indicator 71 "Creation Date :" with the selected date; two-row column labels:
Grade Code, Grade Description, Exam Fee Amount, Facility Amount, Misc Amount, GST
Flag, Total Amount, GST Rate, Exam Period, Start Date, End Date, Updated Date, Sts.
BRK01: "Exam :" code and name. DETAIL: grade number (6 digits), grade name (8),
grade description (30), exam fee (7,2), facility fee (6,2), misc fee (6,2), GST
flag (1), total (7,2), GST rate (3 digits + " .  %"), exam period (6,0, 4-digit
display), start/end/updated dates (DDMMYYYY, spaced), record status (1). FOOTER:
"**** END OF REPORT ****".

---

## 3. Functional Specification

### 3.1 Entry
The menu calls SXM568CL. There is no program-level authority check. The CLP stages
a temporary WRKDPT member and calls SXM568.

### 3.2 Selection
The user selects an exam code (single entry, multi via Cmd02/SXM566, or blank for
all), a fee status ('?' for the system default), and a creation date (blank for
all, defaulting to today).

### 3.3 Validation
On every pass: the single-mode exam code must exist in the exam master; a non-blank
status must resolve (via '?' default) and verify against the SZSTSF table; a
non-blank date must be a valid, in-year-range, non-future DDMMYYYY date.

### 3.4 Submission
Cmd07 writes the selection to the temporary member and returns 'KG'; the CLP picks
the job queue (MENU16 option 8228), submits SXM512JQ with status, date and member,
and shows the MSGJOBQ message. Cmd01 deletes the member and ends without submitting.

### 3.5 Batch report
SXM512 prints, per selected exam (break line per exam), each qualifying fee record
with amounts, GST flag treatment, computed total and rate, exam period, dates and
record status; the footer marks the end of the report.

---

## 4. Logical Application Structure

- Presentation: SXM568FM (SCRN1).
- Control: SXM568CL (work-file staging, submission, message) + SXM568 (selection
  and validation).
- Batch output: SXM512JQ (override + call + cleanup) -> SXM512 (report build) ->
  SXM512RP (printer).
- Integration (Not found in staging): MENU16 (option/job queue), SXM566 (multi-exam
  selection).
- Shared services: MBRGET, ADDMBR, ZAPMBR, MSGJOBQ, TBLF03, TBLF04, SGM525, DAT506,
  DAT507, DAT508, GETGST, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: CLP work-file staging -> open screen -> select exam /
status / date -> validate -> Cmd07: write selection records -> CLP: MENU16 option
8228 -> SBMJOB SXM512JQ -> MSGJOBQ -> end; batch job: OVRDBF -> per exam in the
master: keep if selected -> per grade, per fee record: filters -> GST computation ->
detail line -> footer -> ZAPMBR.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SXM568CL: MBRGET, ADDMBR WRKDPT, OVRDBF] --> B[Open screen SXM568]
    B --> C{User action}
    C -->|Cmd01| Z1[ZAPMBR, end, no job]
    C -->|Cmd02| M[SXM566 multi exam select, write-protect code field when Y] --> B
    C -->|keying| V{Exam code entered and not multi}
    V -->|yes| V1{Code in exam master}
    V1 -->|no| E1[Error 1, redisplay] --> B
    V1 -->|yes| B
    V -->|no| S1{Status non-blank}
    S1 -->|yes| S2{? resolves default, then table SZSTSF valid}
    S2 -->|no| E2[Error 2, redisplay] --> B
    S2 -->|yes| D1
    S1 -->|no| D1{Creation date blank}
    D1 -->|yes| B
    D1 -->|no| D2{Valid DDMMYYYY date, year range, not future}
    D2 -->|no| E3[Error 4 or 5 or validator text, redisplay] --> B
    D2 -->|yes| B
    C -->|Cmd07| P1[Record selected exams in WRKDPT member]
    P1 --> P2[MENU16 option 8228 gives job queue]
    P2 --> P3[SBMJOB SXM512JQ with status, date, member]
    P3 --> P4[MSGJOBQ message, end]
    P3 -. batch job .-> Q0[OVRDBF WRKDPT and WRKDLB member, CALL SXM512]
    Q0 --> Q1[Sequential read of exam master]
    Q1 --> Q2{Exam present in WRKDPT selection}
    Q2 -->|no| Q1
    Q2 -->|yes| Q3[Grades of exam, fee records of grade]
    Q3 --> Q4{Creation date matches when given}
    Q4 -->|no| Q3
    Q4 -->|yes| Q5{Status A keeps not-ended, I keeps ended}
    Q5 -->|no| Q3
    Q5 -->|yes| Q6[Get GST rate, compute total and GST amount]
    Q6 --> Q7[Exam change, write break line]
    Q7 --> Q8[WRITE DETAIL] --> Q3
    Q1 --> Q9[WRITE FOOTER, ZAPMBR, end job]
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| CLP cancel | CANCOD = 'KA' | ZAPMBR, end | Submit batch job |
| Multi select | SXM566 returns 'Y' | Write-protect code, "Multi-selected" label | "(Blank = all)" label |
| Exam code | Single mode, non-blank, master chain hit | Name shown | Error 1 |
| Status default | Status = '?' and TBLF03 SZSTSF non-blank | Use table default | Use previously held status |
| Status valid | TBLF04 SZSTSY returns 'Y' | Description shown | Error 2 |
| Date blank | Date = zeros | Internal date zeroed (all) | Validate and convert |
| Date format | SGM525 clear | Continue | Error 4 |
| Date year range | DAT506 clear | Continue | Validator text |
| Date not future | Converted date <= system date | Continue | Error 5 |
| Accept | F7 pressed and all checks passed | WRTDTA, CANCOD='KG' | Redisplay |
| Work-file write | Single mode (N22) | Write record(s) for exam or all exams | No write (multi mode) |
| Work-file duplicate | CHAIN WRKDPT hit | Skip write | Write record |
| Batch: exam selected | CHAIN WRKDPT by exam number hit | Process exam | Skip exam |
| Batch: creation date | No date selected, or record date equals selected | Continue | Skip record |
| Batch: status 'A' | End date (or 99999999) >= system date | Keep record | Skip record |
| Batch: status 'I' | End date < system date | Keep record | Skip record |
| Batch: GST flag | 'N' or ' ' | Add computed GST to total | 'Y' unchanged; 'A' unchanged, rate zero |
| Batch: GST date | End date on/after system date | Use INVDAT GST date | Use record end date (century inferred) |
| Batch: exam change | New exam number differs from previous (non-zero) | Write break line | Continue |

---

## 7. State Transitions

The interactive side holds a per-run selection in a temporary WRKDPT member:
created (ADDMBR) -> filled (WRTDTA on Accept) -> consumed by the batch job ->
deleted (ZAPMBR on the cancel path or after the run). The cancel code transitions
blank -> 'KA' (return, member deleted) or 'KG' (accept, job submitted). The batch
job is stateless apart from the running exam-change tracking fields and the
header-once indicator; INTDTL resets all detail fields after each printed line. No
permanent database record changes state.

---

## 8. Business Rules

### BR-001: No program-level authority check in the CLP
The CLP wrapper contains no call to SGM580 or any other authority program; it
proceeds directly to the work-file setup and the panel. (Contrast with the other
modules in this batch, which all call SGM580.)
Source: SXM568CL.CLP (entire program -- no CALL SGM580/GETUSR anywhere).

### BR-002: The selection is staged in a temporary work file member
The CLP obtains a temporary member name (MBRGET), adds that member to the work file
WRKDPT (ADDMBR), and overrides the file to that member (OVRDBF) before opening the
panel. On Cmd01 (cancel), the member is deleted (ZAPMBR) and no job is submitted.
On Accept, the member name is passed to the batch job, which re-applies the same
override before running the report and deletes the member afterwards (ZAPMBR), with
all overrides released (DLTOVR) at the end.
Source: SXM568CL.CLP lines 23-33 and 46-50; SXM512JQ.CLP lines 14-22.

### BR-003: The screen offers exam code, fee status and creation date
The panel shows an exam code field (8 characters, blankable), a status field
(1 character, with a "?" hint meaning "use the system default"), and a creation
date field (DDMMYYYY, blankable, defaulting to today's date). The exam name or the
label "(Blank = all)" / "Multi-selected" is displayed beside the exam code; the
status description (35 chars) is displayed beside the status.
Source: SXM568FM.DSPF lines 22-76; SXM568.RPG INIT (lines 165-183, VXECDT = SCDATE default, DSC text).

### BR-004: Cmd02 switches between single-exam and multi-exam selection
Cmd02 calls the multi-exam selection program SXM566. When it returns 'Y' (multiple
exams selected), the exam code field is write-protected, the label becomes
"Multi-selected", and SXM568 itself writes no selection records (the multi
selection is recorded by SXM566 -- program not staged). When it returns anything
else, the field is unprotected, the label is "(Blank = all)" and a blank exam code
means all exams.
Source: SXM568.RPG lines 47-58 (KB: CALL SXM566, MEXCDE 'Y' -> SETON 22); SXM568FM.DSPF lines 47-51 (ND/PR/UL under indicator 22).

### BR-005: A single exam code must exist in the exam master
In single-exam mode, a non-blank exam code that has no row in the exam master
(SGMEXML1) gives "Examination code does not exist, please check." with the field
flagged. On success the exam name is displayed.
Source: SXM568.RPG lines 61-73 (N22 block, CHAIN SGMEXML1, error 1).

### BR-006: The fee status must be a valid table entry
The status passed from the CLP (initially blank) is, when non-blank: if it is '?',
it is replaced by the system default value retrieved from the fee status table
'SZSTSF' via TBLF03 (falling back to the previously held status value if the
retrieval is blank). The resulting status is then verified against the same table
via TBLF04; an invalid status gives "Record status is not valid." with the field
flagged. A valid status shows its 35-character description.
Source: SXM568.RPG lines 76-109 (WXESTS IFEQ '?', CALL TBLF03/TBLF04 'SZSTSF', error 2).

### BR-007: The creation date is optional and must be a valid past date
A blank creation date means "all" (the internal date is zeroed). Otherwise the date
must be a valid calendar date in DDMMYYYY format (SGM525 -- else "Exam fee creation
date must be in DDMMYYYY format.") and inside the accepted year range (DAT506 --
its own text), and must not be later than the system date (else "Exam fee creation
date must be <= system date."). It is converted to YYYYMMDD for the report.
Source: SXM568.RPG lines 112-150 (VXECDT IFEQ *ZEROS, SGM525, DAT506, DAT507 DMY->YMD, WXECDT IFGT WSYSD).

### BR-008: Accept records the exam selection in the work file
On Cmd07, in single-exam mode: with an exam code, one work-file record is written
for that exam; with a blank exam code, one record is written for every exam in the
exam master. Each record carries the exam number, zeroed department and class
range fields (meaning "all") and flag 'Y'. In multi-exam mode no records are
written by SXM568 itself. The CLP then submits the batch job (BR-002/BR-009).
Source: SXM568.RPG lines 153-157 (KG: EXSR WRTDTA) and 188-226 (WRTDTA: CHAIN/WRITER WRKDPT per exam, *LOVAL full-file loop for blank).

### BR-009: Accept submits the batch report job on the selected job queue
The CLP reads option 8228 via MENU16 to obtain the job queue, submits SXM512JQ as
batch job SXM512JQ with the status, creation date and work-file member name, and
calls MSGJOBQ with 'SXM512JQ' to show the job status message.
Source: SXM568CL.CLP lines 39-48.

### BR-010: The report lists only the selected exams
In the batch job, the program sequentially reads the exam master; an exam is
processed only when a matching record exists in the selection work file (chain hit
by exam number) -- otherwise it is skipped.
Source: SXM512.RPG lines 124-128 (*LOVAL READS SGMEXML1, CHAIN WRKDPT, 96 GOTO NXTEXM).

### BR-011: Fee records are filtered by creation date when one was given
For each fee record (per grade of a kept exam), if a creation date was selected,
the record is included only when its own creation date equals the selected date.
Source: SXM512.RPG lines 135-138 (WXECDT IFNE 0 ANDNE SXECDT -> NXTEXF).

### BR-012: Fee records are filtered by status against the system date
The fee record's end date (treated as open-ended when zero) is compared with the
system date according to the selected status: status 'A' (active) keeps records
whose end date has not yet passed (skips records already ended); status 'I'
(inactive) keeps records whose end date has passed (skips records still active).
Other/blank status applies no end-date filter.
Source: SXM512.RPG lines 139-151 (WXENDT = SXENDT or 99999999; WXESTS 'A' ANDLT WSYSD skip; 'I' ANDGE WSYSD skip).

### BR-013: The total amount includes exam, facility, misc and examiner fees
The line total is the sum of the exam fee, facility fee, miscellaneous fee and
examiner fee. The examiner fee is no longer displayed as its own column (removed
25/02/2016) but is still added to the total.
Source: SXM512.RPG lines 188-194 (Z-ADD TOTAMT, ADD SXEFAC/SXEMIS/SXEEXR; commented 250216 examiner-fee column line 186); header note line 22.

### BR-014: GST is applied according to the fee record's GST flag
With GST flag 'N' or blank (amounts exclusive of GST), the GST amount is the total
multiplied by the GST rate and divided by 100 (rounded), and is added to the total.
With flag 'Y' (amounts inclusive of GST), the total is unchanged. With flag 'A'
(amounts collected without GST, e.g. ABRSM exams collected on behalf of SSO), the
total is unchanged and the displayed GST rate is forced to zero.
Source: SXM512.RPG lines 197-214 (SXEGST 'N'/' ' -> WXXGST calc and add; 'Y' -> no change; 'A' -> WRATE zero); header note lines 16-19.

### BR-015: The GST rate is looked up by date
The GST rate is retrieved by the shared GST utility (GETGST) using the GST code
from the options table (option 7503, blank when absent), a century value, and a
query date: the GST date from the system date table (INVDAT row 1) when the fee
record's end date is on/after the system date, otherwise the fee record's end date
(century inferred: year 40-99 means 20xx, otherwise 19xx). An invalid lookup
yields a zero rate. The displayed rate is the looked-up rate times 100 (a
percentage).
Source: SXM512.RPG GETRAT (lines 250-290), OPTIONS chain 7503 and INVDAT chain 1 in INIT (lines 82-91).

### BR-016: The report is organised per exam with a break line
A break line ("Exam :" code and name) is written whenever the exam changes during
the listing; the report header is written before the first line; the footer
"**** END OF REPORT ****" closes the report. No repeating page header is coded in
the program (see Technical Observations).
Source: SXM512.RPG lines 153-160 (exam change -> WRITEBRK01), 59-65 (INTDTL/PRTDTA/FOOTER), OVRFLW lines 108-117 (header on first page only); SXM512RP.PRTF BRK01/FOOTER formats.

### BR-017: The report header shows the selections
Each report header shows the program name, the centre title, the date, the user ID,
the title "Examination Fee Table", the time, the selected fee status, the page
number and -- only when a creation date was selected -- that creation date.
Source: SXM512.RPG lines 45-54 (VXECDT set under indicator 71); SXM512RP.PRTF HEADER (lines 11-51, IN71 creation-date line).

### BR-018: The print file is a 132-column line printer
SXM512RP is created as an SCS line printer file 132 characters wide, titled
"Examination Fee Listing" (creation command staged as comments in the PRTF).
Source: SXM512RP.PRTF lines 182-186 (CRTPRTF FILE(BIDEVPGM/SXM512RP) DEVTYPE(*SCS) PAGESIZE(*N 132)).

---

## 9. User Stories

### US-001 | Select exam code (single or multi), fee status and creation date

As a fee-administration user,
I want to select one exam, multiple exams, or all exams, together with a fee status
and an exam fee creation date,
So that I can list exactly the fee records I need.

Acceptance Criteria:
- The exam code field is blankable; a blank code in single mode means all exams
  (BR-003, BR-008).
- Cmd02 opens the multi-exam selection; when multiple exams are selected the code
  field is write-protected and the label reads "Multi-selected" (BR-004).
- The status field accepts a single character; "?" resolves the system default
  from the fee status table (BR-006).
- The creation date defaults to today and may be blanked to mean "all" (BR-003,
  BR-007).

### US-002 | Have the selections validated

As a fee-administration user,
I want invalid selections to be rejected with a clear message,
So that the report I submit is meaningful.

Acceptance Criteria:
- A non-blank exam code not in the exam master is rejected with "Examination code
  does not exist, please check." (BR-005).
- A status not in the fee status table is rejected with "Record status is not
  valid." (BR-006).
- A creation date that is not a valid DDMMYYYY date is rejected with "Exam fee
  creation date must be in DDMMYYYY format."; one outside the accepted year range
  shows the validator's text; one later than today is rejected with "Exam fee
  creation date must be <= system date." (BR-007).

### US-003 | Submit the fee table listing as a batch print job

As a fee-administration user,
I want Accept to stage my selection, submit the report as a batch job on the
configured job queue, and show me a status message,
So that the listing is produced without keeping me at the screen.

Acceptance Criteria:
- The selection is written to a temporary work-file member; on Cmd01 the member is
  deleted and nothing is submitted (BR-002, BR-008).
- On Cmd07 the CLP obtains the job queue from option 8228 via MENU16, submits
  SXM512JQ with the status, creation date and member, and displays the MSGJOBQ
  status message (BR-009).
- The temporary member is deleted after the batch run and all overrides released
  (BR-002).

### US-004 | Receive the fee listing with amounts, GST and dates

As a fee-administration user,
I want the report to list, per exam and per grade, each fee record with its
amounts, GST treatment, period and dates,
So that I can verify the current fee table.

Acceptance Criteria:
- Only the selected exams appear, each introduced by an "Exam :" break line (BR-010,
  BR-016).
- A fee record appears only when its creation date matches the selected date (when
  one was given) and when the status filter is satisfied: 'A' keeps records not yet
  ended, 'I' keeps records already ended (BR-011, BR-012).
- Each line shows grade code, grade description, exam fee, facility fee, misc fee,
  GST flag, total amount, GST rate, exam period, start date, end date, updated
  date and record status (BR-013, BR-018).
- The total includes the (no longer displayed) examiner fee (BR-013).
- The header shows the program, centre title, date, user, title, time, fee status,
  page, and the creation date only when one was selected (BR-017); the report ends
  with "**** END OF REPORT ****" (BR-016).

### US-005 | Get GST applied correctly per fee record flag

As a fee-administration user,
I want the GST amount and rate on each line to follow the record's GST flag and the
effective GST rate,
So that the printed totals match the billing rules.

Acceptance Criteria:
- Flag 'N' or blank: the GST amount (total x rate / 100, rounded) is added to the
  total (BR-014).
- Flag 'Y': the total is printed as stored (GST inclusive) (BR-014).
- Flag 'A': the total is printed as stored and the rate shows zero (no GST, e.g.
  ABRSM collected for SSO) (BR-014).
- The rate is looked up by GETGST with the GST code (options 7503), using the
  system GST date for still-active records and the record's end date for ended
  records (BR-015).

## Known Gaps and Business Risks

- The CLP has no SGM580/GETUSR authority check; whether the menu enforces access
  is "Unable to determine from source code."
- SXM566 (multi-exam selection) and MENU16 are not staged; their behaviour is
  "Unable to determine from source code."
- The full list of valid fee status values (SZSTSF table) is not staged.
- File layouts for SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT are not
  staged; behaviour statements rest on RPG usage only.
- The examiner fee is added to the total but not shown on the report.

## Considerations for Modernisation

- Add the standard authority check to the CLP.
- Display the examiner fee separately or annotate the total.
- Repeat the report header on each page and clean up dead code (error 3, WRKDLB
  override).

---

## 9A. Embedded ERD (Business View)

> **Module:** Examination Fee Table Listing (SXM568CL / SXM568 / SXM512JQ / SXM512)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT, MENUCTL; printer SXM512RP (SCS 132)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

The panel (SXM568) reads the exam master for validation and (when "all exams" is
selected) to build the selection list, and writes that selection to the temporary
work file WRKDPT. The batch job (SXM512) reads the exam master sequentially and
keeps the exams present in WRKDPT, then walks the per-exam grade register
(SGMGRDL2) and the per-grade fee table (SGMEXF). Supporting lookups are the options
table (GST code), the system date table (GST effective date) and the system control
file (title). The only output is the SXM512RP spooled report.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain); exam number (usage key) | Central -- exams to validate, select and list |
| Selection Work File | WRKDPT | SCSRC (work file) | Exam number (chain, usage) | Temporary per-run selection staging (one record per selected exam) |
| Grade Register | SGMGRDL2 | SCSRC | Exam number (position); grade number (usage key) | Grades of each kept exam |
| Fee Table | SGMEXF | SCSRC | Grade number (position) | Fee records: amounts, GST flag, dates, status, exam period |
| Options | OPTIONS | CTLSRC | Option number 7503 (chain) | GST code |
| System Date Table | INVDAT | SCSRC | Chain key 1 | GST effective date and century |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Fee Listing | SXM512RP (printer) | -- | -- | Staged companion; SCS 132-column report |

### 9A.2 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

#### 9A.2.1 Exam Master (SGMEXML1)

Register of examinations. The panel chains it by exam code for validation and, when
the exam code is blank, sequentially reads it to write an "all exams" selection.
The batch job sequentially reads it as the outer loop of the report. File source
not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | WXMSNM / EXAM (usage) | Character 8 | PK (inferred) | Keyed on the screen or returned by the multi selection |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Chain key into WRKDPT, SGMGRDL2 and the work-file record |
| Exam Name | SXMNAM | Character 40 (inferred) | -- | Displayed on the screen and in the report break line |

#### 9A.2.2 Selection Work File (WRKDPT)

Temporary per-run staging of the selected exams. The CLP creates a member and
overrides the file to it; the panel writes one record per selected exam (exam
number, zeroed department and class ranges, flag 'Y'); the batch job chains it by
exam number to decide which exams to list. The member is deleted after the run.
File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | ASNUM | Numeric 6,0 (inferred) | Chain key (inferred) | From the exam master |
| Dept Range From / To | IDEPT / ISDEPT | Numeric (inferred) | -- | Zeroed by the panel = "all" |
| Class Range From / To | ICLAS / ISCLAS | Numeric (inferred) | -- | Zeroed by the panel = "all" |
| Selected Flag | MEXCDE | Character 1 (inferred) | -- | 'Y' for every written record |

#### 9A.2.3 Grade Register (SGMGRDL2)

Grades per exam. Positioned at the exam number in the batch job; each grade row
drives the fee-table read. File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | Position key | From the exam master row |
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | -- | Position key into the fee table; printed |
| Grade Name | SXMGNM | Character 8 (inferred) | -- | Printed in the grade column |
| Grade Description | SXMGDS | Character 30 (inferred) | -- | Printed in the description column |

#### 9A.2.4 Fee Table (SGMEXF)

Fee records per grade -- the heart of the listing. Positioned at the grade number;
each row is filtered by creation date and status, then printed with computed GST.
File source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXMGNU | Numeric 6,0 (inferred) | Position key | From the grade register |
| Creation Date | SXECDT | Date 8 (YYYYMMDD, inferred) | -- | Must equal the selected creation date when one is given |
| Exam Date (start) | SXEEDT | Date 8 (inferred) | -- | Printed as "Start Date" (converted to DDMMYYYY) |
| End Date | SXENDT | Date 8 (inferred) | -- | Zero = open-ended (treated as 99999999); drives the 'A'/'I' status filter |
| Updated Date | SXEUDT | Date 8 (inferred) | -- | Printed as "Updated Date" |
| Exam Fee | SXEEXM | Numeric (inferred) | -- | Printed |
| Facility Fee | SXEFAC | Numeric (inferred) | -- | Printed; added to the total |
| Miscellaneous Fee | SXEMIS | Numeric (inferred) | -- | Printed; added to the total |
| Examiner Fee | SXEEXR | Numeric (inferred) | -- | Added to the total only (display removed 25/02/2016) |
| Exam Paper Fee | SXEEPR | Numeric 6,0 (inferred) | -- | Printed as "Exam Period" column (4-digit numeric display) |
| GST Flag | SXEGST | Character 1 (inferred) | -- | 'N'/' ' exclusive, 'Y' inclusive, 'A' no GST |
| Record Status | SXESTS | Character 1 (inferred) | -- | Printed at the end of the line |

#### 9A.2.5 Options (OPTIONS)

System options table. Chained at option number 7503 in the batch job for the GST
code (blank when the option row is missing). Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Option Number | 7503 (chain) | Numeric | Fixed in the program |
| GST Code | CTLQAL (usage) | Character | Passed to GETGST |

#### 9A.2.6 System Date Table (INVDAT)

System date/century table. Chained at key 1 in the batch job for the GST effective
date (WQDATE) and century (WICENT) used when the fee record is still active. File
source not staged. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Row Key | 1 (chain) | Numeric | Fixed in the program |
| GST Effective Date | DATCUR (usage) | Date 6 (YYMMDD) | Query date for active fee records |
| Century | DATCEN (usage) | Character 10 | Century for the above date |

#### 9A.2.7 System Control (MENUCTL)

Centre title for the report header. Available (CTLSRC).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Centre Title | CTLCTR | Character 40 | Report header (position 47) |

#### 9A.2.8 Fee Listing (SXM512RP)

Staged companion printer file (SCS, 132 columns). HEADER: program name, centre
title, date, user ID, "Examination Fee Table", time, fee status, page, and the
creation date (only when selected, under indicator 71); two-row column labels
(Grade Code, Grade Description, Exam/Facility/Misc Amount, GST Flag, Total Amount,
GST Rate, Exam Period, Start/End/Updated Date, Sts). BRK01: "Exam :" code and name.
DETAIL: grade number, grade name, grade description, exam fee, facility fee, misc
fee, GST flag, total, GST rate (percentage), exam period, start/end/updated dates,
record status. FOOTER: "**** END OF REPORT ****".

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Master | Grade Register | SGMEXML1 -> SGMGRDL2 | One-to-many, read-only | Confirmed (usage) | Grades are read positioned at each kept exam number. |
| R-002 | Grade Register | Fee Table | SGMGRDL2 -> SGMEXF | One-to-many, read-only | Confirmed (usage) | Fee records are read positioned at each grade number. |
| R-003 | Exam Master | Selection Work File | SGMEXML1 -> WRKDPT | One-to-one per exam, read/write | Confirmed (usage) | The panel writes one selection record per selected exam; the batch job chains it to keep or skip the exam. |
| R-004 | Fee Record | Fee Listing | (selection) -> SXM512RP | Control flow | Confirmed | Qualifying fee records (creation-date and status filters) print one line each with computed GST. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Per-run staging via member override | The selection travels from the interactive job to the batch job through a named member of the work file WRKDPT plus OVRDBF; created by ADDMBR, deleted by ZAPMBR on both the cancel and post-run paths. |
| "All exams" materialised explicitly | A blank exam code expands to one WRKDPT record per exam at accept time, not at report time. |
| GST computed at report time | Amounts are stored GST-net or GST-inclusive per the record's flag; the printed total and rate are computed in the batch job using the GST code and effective-date rules. |
| End date drives both the status filter and the GST date | A zero end date is treated as 99999999 (still active); the 'A'/'I' status selection and the GST query date both key off this comparison with the system date. |
| No permanent data changes | The only writes are to the temporary WRKDPT member, which is removed after the run. |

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
    SELECTION_WORKFILE {
        numeric ExamNumber FK
        string SelectedFlag
        numeric DeptRangeFrom
        numeric DeptRangeTo
        numeric ClassRangeFrom
        numeric ClassRangeTo
    }
    GRADE_REGISTER {
        numeric ExamNumber FK
        numeric GradeNumber
        string GradeName
        string GradeDescription
    }
    FEE_RECORD {
        numeric GradeNumber FK
        date CreationDate
        date ExamDate
        date EndDate
        date UpdatedDate
        numeric ExamFee
        numeric FacilityFee
        numeric MiscFee
        numeric ExaminerFee
        numeric ExamPaperFee
        char GSTFlag
        char RecordStatus
        numeric ExamPeriod
    }
    OPTIONS {
        numeric OptionNumber PK
        string GSTCode
    }
    SYSTEM_DATE_TABLE {
        numeric RowKey PK
        date GSTEffectiveDate
        numeric Century
    }
    SYSTEM_CONTROL {
        string CentreTitle
    }
    FEE_LISTING {
        string ExamCode
        string ExamName
        numeric GradeNumber
        string GradeDescription
        numeric TotalAmount
        numeric GSTRate
        date StartDate
        date EndDate
    }
    EXAM_MASTER ||--o{ GRADE_REGISTER : "has grades"
    GRADE_REGISTER ||--o{ FEE_RECORD : "has fee records"
    EXAM_MASTER }o--o| SELECTION_WORKFILE : "selected for this run"
    FEE_RECORD ||--o| FEE_LISTING : "qualifying record prints one line"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-003 are application-enforced. | Data integrity risk |
| Multi selection path not staged | SXM566 (Cmd02) is absent; how multi selections reach WRKDPT cannot be confirmed. | Business-rule risk in reimplementation |
| Fee status table not staged | The SZSTSF value set and the "?" default are not in the mirror. | Validation rules only partially provable |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Code (single mode) | Must exist in the exam master | "Examination code does not exist, please check." (error 1), redisplay |
| V-02 | Fee Status | Must be a valid entry of the SZSTSF table ("?" resolves the default first) | "Record status is not valid." (error 2), redisplay |
| V-03 | Creation Date | Must be a valid DDMMYYYY calendar date (SGM525) | "Exam fee creation date must be in DDMMYYYY format." (error 4), redisplay |
| V-04 | Creation Date | Year inside accepted range (DAT506) | Validator's own error text, redisplay |
| V-05 | Creation Date | Must not be later than the system date | "Exam fee creation date must be <= system date." (error 5), redisplay |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Exam selection | Input value | Single code, multi selection, or blank = all |
| Fee status | Input value | Table-validated; '?' resolves the system default |
| Creation date | Input value | Blank = all; else a valid, non-future date |
| Selection record | Work-file record | Exam number + zeroed ranges + flag, per selected exam |
| Batch submission | Program call | SXM512JQ job with status, date, member on the MENU16 queue |
| Qualifying fee line | Report line | Amounts, GST flag, total, rate, period, dates, status |
| GST computation | Computed value | Rate by GETGST; amount per flag; total adjusted |
| Fee listing | Output artifact | SXM512RP spooled report |

---

## 12. Database Analysis

### 12.1 Exam Master (SGMEXML1)
Chained by exam code (panel validation); sequential full-file read in both the
panel ("all exams" write) and the batch job (outer loop). No writes.

### 12.2 Selection Work File (WRKDPT)
Append/update via temporary member override (panel); chain by exam number (batch
job). The only writes in the module; the member is deleted afterwards.

### 12.3 Grade Register (SGMGRDL2)
Positioned at each kept exam number, forward read. No writes.

### 12.4 Fee Table (SGMEXF)
Positioned at each grade number, forward read. No writes.

### 12.5 Options / 12.6 System Date Table / 12.7 System Control
Chained once in the batch job (7503, key 1, key 1). No writes.

### 12.8 Fee Listing (SXM512RP)
Only output file (spooled report). ERD diagram: see section 9A.5.

---

## 13. Data Flow

Screen exam code / multi flag / status / date -> SGMEXML1 chain (validation) ->
TBLF03/TBLF04 SZSTSF (status default and verification) -> SGM525/DAT506 (date) ->
F7 -> WRKDPT member write (per selected exam, all exams when blank) -> CLP:
MENU16 option 8228 (job queue) -> SBMJOB SXM512JQ -> batch: OVRDBF -> SGMEXML1
sequential read -> WRKDPT chain (keep/skip exam) -> SGMGRDL2 positioned read ->
SGMEXF positioned read -> creation-date and status filters -> OPTIONS 7503 +
INVDAT 1 + GETGST (rate) -> total/GST computation -> SXM512RP report
(header/break/detail/footer) -> ZAPMBR + DLTOVR; CLP: MSGJOBQ status message.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection screen
Program id 'SXM568' (row 1, white), centre title from MENUCTL (row 1, reverse),
Date (row 1, yellow, DD/MM/YYYY, underline) and Time (row 2, yellow highlight),
title "Print Examination Fee Listing" (row 2, reverse), "Exam Code....:" (row 6)
with the 8-character blankable code (under indicator 22: non-displayable, protected
and underlined -- the multi-select state) and the 40-character yellow label
(exam name or "(Blank = all)" / "Multi-selected"), "Status.......:" (row 8) with
the 1-character blankable code (turquoise, underline), the blue "?" hint and the
35-character green description, "Creation Date:" (row 10) with the 8-digit blankable
date (DD/MM/YYYY word) and the "( Blank For All )" hint, CTLSCR (row 22). Red
error line at row 21. Command help: "Cmd 01 = Return", "Cmd 02 = Multi Exam Code",
"Cmd 07 = Accept Selections" (row 23, pink highlight). Field flags: 21 exam code,
23 status, 24 date (reverse video, protected on error).

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Examination Fee Table listing | SXM512RP (staged) | SXM512 batch job (staged, via SXM512JQ) | Per page: header (program, centre title, date, user, title, time, fee status, page, creation date when selected). "Exam :" break line per exam. Per qualifying fee record: grade code/name/description, exam/facility/misc amounts, GST flag, total, GST rate, exam period, start/end/updated dates, record status. Footer: "**** END OF REPORT ****". |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM568CL | MBRGET | CALL | Temporary member name | Available (staged _SUBPROGRAMS) |
| SXM568CL | ADDMBR | CALL | Add member to WRKDPT | Available (staged _SUBPROGRAMS) |
| SXM568CL | SXM568 | CALL | Panel with status, date, cancel-code parameters | Available (staged, same folder) |
| SXM568CL | ZAPMBR | CALL (on cancel) | Delete the temporary member | Available (staged _SUBPROGRAMS) |
| SXM568CL | MENU16 | CALL | Read option 8228 -> job queue | Not found |
| SXM568CL | SXM512JQ | SBMJOB (batch) | Report run (status, date, member) | Available (staged, same folder) |
| SXM568CL | MSGJOBQ | CALL | Job status message | Available (staged _SUBPROGRAMS) |
| SXM568 | SXM566 | CALL (Cmd02) | Multi-exam selection | Not found |
| SXM568 | TBLF03 | CALL | SZSTSF default value lookup | Available (staged _SUBPROGRAMS) |
| SXM568 | TBLF04 | CALL | SZSTSF value verification and description | Available (staged _SUBPROGRAMS) |
| SXM568 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT507 | CALL | Date conversion (DMY/YMD) | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT508 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SXM512JQ | SXM512 | CALL | Batch report (status, date) | Available (staged, same folder) |
| SXM512JQ | ZAPMBR | CALL | Delete the temporary member | Available (staged _SUBPROGRAMS) |
| SXM512 | DAT507 | CALL | Report date conversions | Available (staged _SUBPROGRAMS) |
| SXM512 | DAT508 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SXM512 | GETGST | CALL | GST rate lookup | Available (staged _SUBPROGRAMS) |

### 16.2 Display and Printer Files

| File | Used by | Formats / device |
|---|---|---|
| SXM568FM | SXM568 | SCRN1 |
| SXM512RP | SXM512 | HEADER / BRK01 / DETAIL / FOOTER, SCS 132 columns |

---

## 17. Error Handling

Panel errors are on-screen messages from the 5-row table (one row unreachable, see
Technical Observations) shown on the row-21 error line; indicators 21-24 flag the
offending field. DAT506 supplies its own error text. The CLP performs no error
messaging of its own (the MSGJOBQ call surfaces the submitted job's status). The
batch job has no error messages: missing options/INVDAT rows degrade to blank GST
code / zero GST date, and unqualifying rows are skipped silently.

---

## 18. Security

**Notable:** unlike the other modules in this batch, SXM568CL performs no
program-level authority check (no SGM580, no GETUSR). SXM568 and SXM512 perform no
check of their own. The batch job runs under the submitting user profile. Whether
the calling menu enforces authorization for this entry is Unable to determine from
source code (menus are not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM568CL[SXM568CL CLP]
    SXM568CL --> MBRGET[MBRGET]
    SXM568CL --> ADDMBR[ADDMBR]
    SXM568CL --> SXM568[SXM568 panel]
    SXM568CL --> ZAPMBR[ZAPMBR]
    SXM568CL --> MENU16[MENU16 option 8228, Not found]
    SXM568CL --> MSGJOBQ[MSGJOBQ job message]
    SXM568CL -->|SBMJOB batch| SXM512JQ[SXM512JQ job CLP]
    SXM568 --> SXM566[SXM566 multi exam select, Not found]
    SXM568 --> TBLF03[TBLF03]
    SXM568 --> TBLF04[TBLF04]
    SXM568 --> SGM525[SGM525]
    SXM568 --> DAT506[DAT506]
    SXM568 --> DAT507[DAT507]
    SXM568 --> DAT508[DAT508]
    SXM512JQ --> SXM512[SXM512 batch report]
    SXM512JQ --> ZAPMBR2[ZAPMBR]
    SXM512 --> GETGST[GETGST]
    SXM512 --> DAT507B[DAT507]
    SXM512 --> DAT508B[DAT508]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM568CL | CLP wrapper (staging, submission, message) |
| 2 | SXM568 | Panel (primary) |
| 2 | SXM512JQ | Job CLP (submitted job) |
| 3 | SXM566 | Multi-exam selection (Not found) |
| 3 | SXM512 | Batch report |
| 3 | MBRGET/ADDMBR/ZAPMBR/MENU16/MSGJOBQ/TBLF03/TBLF04/SGM525/DAT506/DAT507/DAT508/GETGST | Utilities (Available except MENU16 Not found) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM568FM display file] --> RPG[SXM568 panel]
    CLP[SXM568CL] --> RPG
    CLP --> W1[MBRGET, ADDMBR, ZAPMBR]
    CLP --> OPT[MENU16, Not found]
    CLP --> MSG[MSGJOBQ]
    CLP -->|SBMJOB| JCLP[SXM512JQ]
    RPG --> EXM[(SGMEXML1)]
    RPG --> WRK[(WRKDPT temp member)]
    RPG --> TBL[TBLF03, TBLF04]
    RPG --> S66[SXM566, Not found]
    JCLP --> BPRG[SXM512 batch report]
    JCLP --> WRK
    BPRG --> EXM
    BPRG --> GRD[(SGMGRDL2)]
    BPRG --> FEE[(SGMEXF)]
    BPRG --> OPTS[(OPTIONS)]
    BPRG --> INV[(INVDAT)]
    BPRG --> GST[GETGST]
    BPRG --> PRTF[(SXM512RP)]
```

---

## 21. Logical Architecture

Presentation (SXM568FM) / control (SXM568CL staging + submission; SXM568 selection
and validation) / batch output (SXM512JQ -> SXM512 -> SXM512RP) / integration
(SXM566, MENU16 -- both not staged) / shared services (MBRGET, ADDMBR, ZAPMBR,
MSGJOBQ, TBLF03, TBLF04, SGM525, DAT506, DAT507, DAT508, GETGST, MENUCTL) / data
(one temporary work-file write, all else read-only). Classic OPM panel with
fire-and-forget batch report on an option-selected job queue; selection travels
through a per-run work-file member.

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
SXM568.RPG is 236 lines (single-screen panel with a work-file write); SXM568CL.CLP
is 51 lines; SXM512JQ.CLP is 23 lines; SXM512.RPG is 291 lines (3-level nested
traversal with GST computation). The heaviest logic is the GETRAT date/century
handling.

### 23.2 Notable Patterns
- The per-run selection travels via a named WRKDPT member plus OVRDBF -- created by
  ADDMBR, consumed by the batch job, deleted by ZAPMBR on both the cancel path and
  the post-run path.
- "Blank = all" is materialised at accept time as one work-file record per exam,
  not evaluated at report time.
- The end date (zero = open-ended, treated as 99999999) drives two independent
  rules: the 'A'/'I' status filter and the GST query date selection.
- The CLP passes status, date and cancel code by reference so the panel fills them
  and the CLP reuses them for the batch submission.
- SXM512JQ overrides WRKDLB to the same member although SXM512 never opens WRKDLB
  (leftover).

### 23.3 Missing Documentation
- SXM566 and MENU16 are absent from the source mirror; their behaviour is Unable to
  determine from source code.
- SGMEXML1/SGMGRDL2/SGMEXF/WRKDPT/OPTIONS/INVDAT file definitions are not staged;
  keys inferred from usage.
- The SZSTSF fee status table contents (full value set, the "?" default) are not in
  the mirror.

### 23.4 Commented-out / removed code
- SXM512.RPG line 186: `Z-ADD SXEEXR WXEEXR` commented out (25/02/2016) -- examiner
  fee display removed; the file field SXEEXR is still added to the total at line
  194.
- SXM512.RPG line 239: `Z-ADD 0 WXEEXR` commented out (INTDTL no longer resets the
  working field, consistent with the display removal).
- SXM568.RPG: error table row 3 "Exam fee creation date is not valid." is defined
  but never assigned.
- SXM512 OVRFLW acts only on indicator 01 (first page); there is no LINENO-based
  repeating page header, unlike the SFC735 report. Long reports continue without a
  page header.
- SXM568CL.CLP line 35: `GOTO INTERACT` commented out (an interactive-mode branch
  removed).
- SXM512JQ.CLP: OVRDBF of WRKDLB is a leftover -- SXM512 does not open that file.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SGMEXML1 | Not found (layout); accessed by SXM568 and SXM512 |
| SGMGRDL2 | Not found (layout); accessed by SXM512 |
| SGMEXF | Not found (layout); accessed by SXM512 |
| WRKDPT | Not found (layout); written by SXM568 (temp member), read by SXM512 |
| WRKDLB | Not found (layout); overridden by SXM512JQ but not opened (leftover) |
| OPTIONS | Not found (layout); accessed by SXM512 (chain 7503) |
| INVDAT | Not found (layout); accessed by SXM512 (chain 1) |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM568 | Available (staged, primary) |
| SXM568CL | Available (staged, same folder) |
| SXM512 | Available (staged, same folder) |
| SXM512JQ | Available (staged, same folder) |
| MBRGET | Available (staged _SUBPROGRAMS) |
| ADDMBR | Available (staged _SUBPROGRAMS) |
| ZAPMBR | Available (staged _SUBPROGRAMS) |
| MSGJOBQ | Available (staged _SUBPROGRAMS) |
| TBLF03 | Available (staged _SUBPROGRAMS) |
| TBLF04 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (staged _SUBPROGRAMS) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| GETGST | Available (staged _SUBPROGRAMS) |
| MENU16 | Not found |
| SXM566 | Not found |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM568FM | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM512RP | Available (staged, same folder -- SCS 132-column listing) |

### A.5 Summary

All primary, CLP, job-CLP, batch and printer sources are staged. Two called
programs (MENU16, SXM566) are Not found in staging; all shared utilities are
Available. All database .pf definitions are Not found in staging (behaviour
documented from RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM568.RPG | 236 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568.RPG |
| SXM568CL.CLP | 51 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568CL.CLP |
| SXM568FM.DSPF | 76 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568FM.DSPF |
| SXM512.RPG | 291 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512.RPG |
| SXM512JQ.CLP | 23 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512JQ.CLP |
| SXM512RP.PRTF | 191 | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512RP.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S511-S515 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM568CL.CLP

| CALL/SBMJOB target | Purpose | Where staged |
|---|---|---|
| MBRGET | Temporary member name | 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg -- Available |
| ADDMBR | Add member to WRKDPT | 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp -- Available |
| SXM568 | Panel program (status, date, cancel by reference) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM568.RPG -- Available (staged, same folder) |
| ZAPMBR | Delete member on cancel | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp -- Available |
| MENU16 | Read option 8228 (batch job queue) | Not found |
| SXM512JQ (SBMJOB) | Batch report run (status, date, member) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512JQ.CLP -- Available (staged, same folder) |
| MSGJOBQ | Job status message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ -- Available |

### SXM568.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM566 | Multi-exam selection (Cmd02) | Not found |
| TBLF03 | SZSTSF default value | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF03.rpg -- Available |
| TBLF04 | SZSTSF verification and description | 01_SOURCE_FILE\_SUBPROGRAMS\TBLF04.rpg -- Available |
| SGM525 | Date format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| DAT508 | System date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg -- Available |

### SXM512JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM512 | Batch report (status, date) | 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\SXM512.RPG -- Available (staged, same folder) |
| ZAPMBR | Delete the member after the run | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp -- Available |

### SXM512.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT507 | Report date conversions | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| DAT508 | System date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DAT508.rpg -- Available |
| GETGST | GST rate lookup (code, century, date) | 01_SOURCE_FILE\_SUBPROGRAMS\GETGST.rpg -- Available |

---

*End of SXM568 Complete Functional Specification -- Business View v2.0, module S514.*
