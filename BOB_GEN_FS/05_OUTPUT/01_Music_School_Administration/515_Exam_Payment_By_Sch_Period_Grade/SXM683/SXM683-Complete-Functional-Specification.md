# SXM683 -- Exam Payment By Sch/Period/Grade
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
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A.5 / 12.17 |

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

The Exam Payment By Sch/Period/Grade module (S515) reports on examination fee
payments held in the receipt files. The CLP wrapper SXM683CL -- which performs no
program-level authority check -- obtains a temporary member name (MBRGET), adds it
to both work files WRKDLC and WRKDPT (ADDMBR), overrides both to that member, and
calls the panel SXM683 with the report flags, receipt date range, exam period,
school flag, exam flag, schedule run date/time and cancel code (all by reference).
The panel lets the user select one or both reports (1. Details By Receipt Sch,
Exam Grade, Candidate#; 2. Summary By Receipt Sch, Exam Grade), a receipt school
(single, multi via SST632, or blank for all authorised schools), an exam code
(single, multi via SXM566, or blank for all), a mandatory exam period (YYYY/MM),
an optional receipt date range, and an optional scheduled run date and time.
Schools are validated against the school table and the user's authorisation (SGM527
from the user profile); the exam code against the exam master; the period and
dates against the date utilities; and the schedule against the run-date/run-time
rules. On Accept, the panel writes the selection(s) to the two temporary members;
the CLP reads option 8228 via MENU16 for the batch job queue, submits SXM684JQ
(immediately, or at the scheduled date/time when given), and displays the MSGJOBQ
status message.

The batch job (SXM684JQ -> SXM684) first expands "all" selections: every school
authorised for the running user (SGM527 per school) is added to the school
member, and every exam in the exam master to the exam member. It then scans the
receipt header file (SPMPYHL7) in terminal-plus-receipt-number order, keeping
receipts whose school is selected, that are not refund receipts, and (when both
dates are given) fall inside the receipt date range. For each kept receipt, the
exam-type detail lines whose grade exists in the grade master and whose exam is
in the exam selection are staged (WRKSRY) with computed amounts (item = amount
minus refunds; GST = GST minus refund GST; refund = refund amount plus refund
GST; each multiplied by quantity). The summary report aggregates the staged lines
per school, exam-grade number and grade number (WRKSRS) and prints per-school
item/GST/total lines, school sub-totals and a grand total to SXM684RP (SCS 132
columns); the detail report prints each staged line with sequence, exam grade
code/number/description, payer number/type/name, receipt number, receipt date,
year-month and the extended item/GST/total/refund amounts, with school sub-totals
and a grand total, to SXM684R2 (SCS 180 columns at 12 CPI). The job CLP deletes
all four work file members and releases the overrides at the end. The module
targets OPM RPG III on IBM i (AS/400), fixed format.

### 1.1 Source Files Analyzed

| File | Role | Staged Path |
|---|---|---|
| SXM683.RPG | Panel program (primary) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683.RPG |
| SXM683CL.CLP | CLP wrapper (work-file setup, call, batch submit) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683CL.CLP |
| SXM683FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683FM.DSPF |
| SXM684.RPG | Batch report program (companion) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684.RPG |
| SXM684JQ.CLP | Job-queue CLP for the batch run (companion) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684JQ.CLP |
| SXM684RP.PRTF | Printer file -- summary listing (companion) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684RP.PRTF |
| SXM684R2.PRTF | Printer file -- detail listing (companion) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684R2.PRTF |

### 1.2 Scope

**In scope:** CLP behaviour (work-file staging, submission, scheduling, job
message), panel behaviour (selection, validation, work-file writes), batch report
behaviour (expansion, receipt/detail traversal, filters, amount computation, both
reports), and the staged printer definitions.

**Out of scope (Not found or not staged):** SXM566 (multi-exam-code selection),
MENU16 (job queue selection); physical file definitions of all database and work
files (layouts inferred from usage only).

---

## 2. Program Overview

### 2.1 SXM683CL.CLP -- CLP Wrapper (primary entry)

Created 18/02/2016 (Janice Tay); 24/06/2016 added multi exam code. Declarations:
&CANCOD (8), &REP1/&REP2 (1), &MTRNUM/&MEXMCD (1), &MBR1 (8), &EXMYM (6,0) /
&EXMYMC (6), &XRUNDT/&XRUNTM (6,0) with &XSCHDT/&XSCHTM (6 char), &REPFR/&REPTO
(8,0) with &REPFRC/&REPTOC (8 char), and the MENU16 option variables (&CTLQS
= 8228, ..., &CTLQAL) plus &RUNQ. Flow: CALL MBRGET (&MBR1); CALL ADDMBR
('WRKDLC' &MBR1); CALL ADDMBR ('WRKDPT' &MBR1); OVRDBF FILE(WRKDLC) MBR(&MBR1);
OVRDBF FILE(WRKDPT) MBR(&MBR1); CALL SXM683 (&REP1 &REP2 &REPFR &REPTO &EXMYM
&MTRNUM &MEXMCD &XRUNDT &XRUNTM &CANCOD) by reference. If &CANCOD = 'CANCEL  ':
DLTOVR FILE(*ALL), CALL ZAPMBR ('WRKDLC  ' &MBR1), CALL ZAPMBR ('WRKDPT  ' &MBR1),
end. Otherwise: CHGVAR &CTLQS to 8228, CALL MENU16 (job queue in &CTLQAL),
CHGVAR &RUNQ/&REPFRC/&REPTOC/&EXMYMC; if &XRUNDT = 0 go to SCREEN1 (immediate
submit); else set &XSCHDT/&XSCHTM and SBMJOB CMD(CALL PGM(SXM684JQ) PARM(&REP1
&REP2 &REPFRC &REPTOC &MTRNUM &MEXMCD &EXMYMC &MBR1)) JOBQ(&RUNQ)
SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); SCREEN1: SBMJOB with the same command and
parameters, JOBQ(&RUNQ) only. CALL MSGJOBQ 'SXM684JQ '. End label: ENDPGM. Note
1: there is no SGM580/GETUSR authority call. Note 2: the SBMJOB command names no
JOB(). Note 3: a DLTOVR FILE(*ALL) line sits between the SCREEN1 GOTO and the END
label and is never reached (dead code). Note 4: a GOTO INTERACT line is
commented out.

### 2.2 SXM683.RPG -- Panel Program

OPM RPG, fixed format, 622 lines. Change log: created 18/02/2016 (TAYLH);
14/03/2016 amended logic bugs; 24/06/2016 multi-select exam code; 01/12/2017
amended date/period validation. Entry PLIST (all by reference): WREP1 (report
1), WREP2 (report 2), ZFRDT (report from), ZTODT (report to), WEXMYM (exam YM),
MTRNUM (1, school selected?), MEXCDE (1, exam selected?), WRUNDT (6,0, run at
date), WRUNTM (run at time), CANCOD (8). Files: SXM683FMCF (workstation; the
staged DDS is SXM683FM.DSPF), MENUCTL (chain), MENUPRF (chain by user), TBLSTR
(chain by school), SGMEXML1 (chain by exam code), WRKDLC (update/append via
temporary member), WRKDPT (declared input-only with append attribute, yet WRITER
is used -- see section 23). TTL row 1: "Exam Fee Collection By Exam Code". DSC
table (3 rows): "(Blank = all)", "(Blank = all authorised schools)",
"Multi-selected". ERR table: 24 rows (several unreachable -- section 23).

INIT: chains MENUCTL (key 1) and MENUPRF (user ID) -- the user's authorisation
key (MENUSR, 50 chars; zero when the user row is missing) is held in INUSR#.
Main loop on SCRN1: every pass blanks the error line and clears the field flags
(indicators 21 school, 23 exam, 25/26 dates, 29 period, 27/28 reports, 41/42
schedule). Cmd01 (KA): CANCOD = 'CANCEL  ', end. Cmd02 (KB): CALL SST632
(multi-school; returns MTRNUM): 'Y' -> write-protect indicator 22, label
"Multi-selected"; else -> indicator 22 off, label "(Blank = all authorised
schools)", MTRNUM = 'N'. Cmd03 (KC): CALL SXM566 (multi-exam-code; returns
MEXCDE): 'Y' -> write-protect indicator 24, label "Multi-selected"; else ->
indicator 24 off, label "(Blank = all)", MEXCDE = 'N' (the earlier SXM505 single
lookup is commented out).

Validation on every pass: (a) CHKSTR (when not multi-school): a keyed school must
chain TBLSTR (else error 1 "School selected does not exist.") and must be
authorised -- CALL SGM527 with the user's authorisation key and the school (else
error 11 "You are not authorised to access this school."); on success the school
name is displayed; a blank school shows the DSC-2 label. (b) CHKEXM (when not
multi-exam): a non-blank exam code must chain SGMEXML1 (else error 2
"Examination code does not exist, please check."); on success the exam name is
displayed; blank + not multi shows the DSC-1 label. (c) Exam period: a blank
period is rejected with error 23 "Please enter either exam period or exam date
range." (the pre-24/06/2016 rule -- period OR date range -- is in the
commented-out lines); a non-blank period becomes the first day of that month
(YYYYMM01), is converted to DDMMYYYY (DAT507), must pass SGM525 (else error 8
"Exam period must be YYYYMM format.") and DAT506 (its own text). (d) Receipt
date from (when non-blank): DAT507 DMY->YMD to ZFRDT, SGM525 (else error 17
"Date from must be in DDMMYYYY format."), DAT506 (its text); the older
"date from must not be blank" rule (error 16) is commented out. (e) Receipt date
to (when non-blank): same, error 19 "Date to must be in DDMMYYYY format."; then
ZTODT must not exceed the system date (else error 22 "Date to must be <= system
date."). (f) If either receipt date is given, date to must not be earlier than
date from (else error 20 "Date from must be <= date to."); the older
"both dates must be entered together" rule (error 24) is commented out. (g) At
least one report must be selected (else error 10 "At least one report must be
selected." with both report flags). (h) Schedule: if both run date and run time
are zero, skip; else the date must be present (else error 3 "Invalid Run at Date
entered."), resolved with DAT505 (century), validated with IDATE (else error 3)
and DAT506 (its text), converted with DATCHG (SYS->YMD), and must not be earlier
than the current date (else error 4 "Run at Date cannot be before Current
Date."); the time must be present (else error 5 "Run at Time can only be 0 if
the Run at Date is blank."), within 00:00:00-23:59:59 with valid minutes and
seconds (else error 6 "Invalid Run at Time entered."), and later than the current
system time when the date is today (else error 6). On F7 (KG): EXSR WRTDTA,
CANCOD = 'ACCEPT  ', end.

WRTDTA: when not multi-school -- a keyed school (WTRNUM <> 0) is written to the
WRKDLC member (chain prevents duplicates) and MTRNUM = 'Y'; a blank school sets
MTRNUM = 'N'. When not multi-exam -- a keyed exam code is chained to SGMEXML1
and written to the WRKDPT member (exam number ASNUM, zeroed IDEPT/ISDEPT/ICLAS/
ISCLAS, chain prevents duplicates) and MEXCDE = 'Y'; a blank code sets MEXCDE =
'N'.

### 2.3 SXM683FM.DSPF -- Display File

Single format SCRN1, 24 x 80, PRINT, KEEP, BLINK, CHGINPDFT(CS), MSGLOC(24),
CF01/CF02/CF03/CF07. Row 1: program id 'SXM683' (white), centre title from
MENUCTL (reverse), 'Date:' and SCDATE (8-digit, DD/MM/YYYY word, yellow), 'Time:'
and TIME (row 2). Row 2: TITLE (40 chars, reverse). Row 4: 'Receipt School:'
with WTRNUM (3-digit, blankable, flags 21; under indicator 22 non-displayable and
protected -- multi mode) and WTRNAM (40 chars, pink; underlined in multi mode).
Row 6: 'Exam Code....:' with WXMSNM (8 chars, blankable, flags 23; under
indicator 24 non-displayable and protected) and WXMNAM (40 chars, yellow). Row
8: 'Exam Period..:' with WEXMYM (6-digit, blankable, flag 29, edit word
"YYYY/MM") and the '(YYYY/MM)' hint. Row 10: 'AND/OR' (col 2), 'Receipt Date.:'
with WFRDT (8-digit, blankable, flag 25, DD/MM/YYYY word), 'To' and WTODT (8-digit,
blankable, flag 26). Rows 13-14: '1. Details By Receipt Sch,Exam Grade,Candidate#'
with WREP1 (1 char, blankable, flag 27) and '2. Summary By Receipt Sch,Exam Grade'
with WREP2 (1 char, blankable, flag 28). Row 18: 'Schedule Run Date.:' with WWRUND
(8-digit, blankable, flag 41, DD/MM/YYYY word) and '(DD/MM/YYYY)'. Row 19:
'Schedule Run Time.:' with WRUNTM (6-digit, blankable, flag 42, HH:MM:SS word)
and '(HH:MM:SS)'. Red error line (60 chars) at row 21; CTLSCR at row 22. Command
help (row 23): 'Cmd 01 = Return', 'Cmd 03 = Multi Exam', 'Cmd 07 = Accept
Selections'; (row 24): 'Cmd 02 = Multi School'.

### 2.4 SXM684JQ.CLP -- Job-Queue CLP (companion)

Created 18/02/2016; 24/06/2016 multi exam code. Entry parameters: &REP1, &REP2,
&FRDTC (8), &TODTC (8), &MTRNUM (1), &MEXMCD (1), &EXMYMC (6), &MBR (8). Flow:
CHGVAR &CTLQS to 9325, CALL MENU16 -> &RUNQ (the result is never used -- the
report runs in the current job; a leftover lookup); CALL ADDMBR ('WRKSRY' &MBR);
CALL ADDMBR ('WRKSRS' &MBR); OVRDBF FILE(WRKSRY) MBR(&MBR) SHARE(*YES); OVRDBF
FILE(WRKSRS) MBR(&MBR) SHARE(*YES); OVRDBF FILE(WRKDLC) MBR(&MBR) SHARE(*YES);
OVRDBF FILE(WRKDPT) MBR(&MBR) SHARE(*YES) (the last two re-ADDMBR/OVRDBF members
already created by the interactive job); CHGVAR the numeric date and exam-period
variables from their character forms; OVRPRTF FILE(SXM684R2) PAGESIZE(*N 180)
CPI(12); CALL SXM684 (&REP1 &REP2 &MTRNUM &MEXMCD &FRDT &TODT &EXMYM). End:
DLTOVR FILE(*ALL); CALL ZAPMBR for WRKSRY, WRKSRS, WRKDLC, WRKDPT; ENDPGM.

### 2.5 SXM684.RPG -- Batch Report Program (companion)

OPM RPG, fixed format, 562 lines. Change log: created 18/02/2016 (TAYLH);
24/06/2016 multi-exam-code selection; 29/06/2016 added item/GST/refund columns
to the detail. Entry PLIST (note the deliberate swap: the first parameter is
named REP2, the second REP1, so the screen's Details checkbox arrives as REP2 and
the Summary checkbox as REP1): REP2 (1), REP1 (1), MTRNUM (1), MEXMCD (1), FRDT
(8,0 YYYYMMDD), TODT (8,0), EXMYM (6,0). Files: MENUCTL, WRKDLC (keyed), WRKDPT
(keyed), MENUPRF (keyed), SGMGRD (chain by grade number), SGMEXM (opened with
SGMEXML1 renamed as its record), TBLSTR (chain by school), WRKSRY (update/append,
temporary member), WRKSRS (update/append, temporary member), SSTMSX (chain by
student number), SPMPAY (chain by account number), SPMPYD (positioned),
SPMPYHL7 (sequential, positioned), SPMPYHL3 (chain by log number; renamed as
record PMPYH), SXM684RP (printer 01), SXM684R2 (printer 02). TXT table (3 rows):
"From", "To", "For Exam Period" -- currently unused (indicators 11/12 always off).

*ENTRY: sets indicators 01 and 02 (page-header flags) on; copies FRDT/TODT to the
YMD work fields; EXSR INIT; EXSR RTRREC (stages all qualifying lines); if REP1 =
'X' EXSR RTRSUM + PRTSUM (summary); if REP2 = 'X' EXSR PRTDET (detail); end.

INIT: opens/chains/closes MENUCTL; DATE10 -> SCDATE (screen date with century);
DAT507 converts FRDT/TODT (YMD->DMY) to VFRDT/VTODT for the (disabled) header
lines; SETOF indicators 11/12 (the "From/To/For Exam Period" header lines are
disabled since 24/06/2016); chains MENUPRF by user ID -> INUSR# (zero on miss);
if MTRNUM = 'N': sequential read of TBLSTR, and for each school CALL SGM527
(INUSR#, STRNUM) -- on 'Y' (authorised) the school is written to the WRKDLC
member if not already chained (the "all authorised schools" expansion); if
MEXMCD = 'N': sequential read of SGMEXML1, and every exam is written to the
WRKDPT member (exam number, zeroed ranges) if not already chained (the "all
exams" expansion); LINENO = 1.

RTRREC: TYPE = 'E'; key RTR = header terminal + receipt number; SETOF indicator
18 (record found); the header file SPMPYHL7 is positioned at *HIVAL (the
date-positioned SETGT requires indicator 11, which is always off) and read
sequentially. Per header: when both FRDT and TODT are non-zero, headers after the
end date are skipped and the scan stops at the first header before the start
date; the header's school must chain the WRKDLC member (else skip); a negative
header amount (refund receipt) is skipped; the receipt year-month SPRVEN is set
to the header date divided by 10 only when the receipt status is '3' AND the
check number is zero AND the log number is zero, otherwise zero. The detail file
SPMPYD is positioned and read for that header; per detail line of type 'E': the
line's grade number must chain SGMGRD (else skip); the grade's exam number (SXMNUM)
must chain the WRKDPT member (else skip) (the earlier filter of the line
year-month against the exam period is commented out since 24/06/2016). On a kept
line: item amount IAMT = line amount - refund amount; GST IGST = line GST -
refund GST; refund IRFD = refund amount + refund GST; extended amounts SPRCAM =
quantity x IAMT, SPRTAM = quantity x IGST, SPARAM = quantity x IRFD; the line's
exam-grade number SGCNUM is the exam number (since 14/03/2016); the payer number
SGBNUM = header source; the receipt log number SCLNUM = header log; the year-month
SPAIYM = line year-month; the payer-type basis SPTRPP = line student type; a
WRKSRY record is written and indicator 18 (record found) is set.

RTRSUM: TYPE = 'E'; aggregate key = school + exam-grade number + grade number;
sequential read of WRKSRY: chain WRKSRS -- on a miss write a new aggregate row
(zero totals); on a hit add the extended item and GST amounts and update the row.

PRTSUM (summary report, printer SXM684RP): sequential read of WRKSRS. On the
first row and at each school change: the "School Sub-Total" line is written for
the previous school (resetting the school accumulators) and the page-header flag
is set; OVRFLX writes the header rows (HHDR + HHDR3) when the flag is on
(first page of a school block). Per row: the school short name is chained from
TBLSTR; the grade name/description are chained from SGMGRD by the grade number
(blank on miss); the exam is chained from SGMEXM -- on a hit the printed account
reference (SGLNUM) is set to zero, on a miss it is blank; the line accumulates
into the row item/GST/total (HDTOT = HIAMT + HGAMT), the school totals and the
grand totals; OVRFLX is checked and the detail row (HDETL1) is written. At the
end: OVRFLX, the final school sub-total, and the grand total row (HPGTOT).

PRTDET (detail report, printer SXM684R2): sequential read of WRKSRY. On the first
row and at each school change: the "School Sub-Total" line is written (resetting
accumulators), the sequence resets, and the page-header flag is set. Per row: the
school name is chained from TBLSTR; the grade name/description from SGMGRD; the
exam from SGMEXM (account reference zero on hit, blank on miss); the extended
item/GST/total/refund are accumulated into the school and grand totals; the
receipt date is the header date of the matching SPMPYHL3 row when the receipt log
number (SCLNUM) is non-zero, otherwise the first day of the receipt year-month
(SPRVEN x 10); the payer name is the student name (SSTMSX) when the line carries
a student type (PTYPE = '1'), otherwise the payment master holder's first name
plus middle initial (SPMPAY, PTYPE = '0'); the sequence increments; OVRFLD
writes the header rows (DHDR + DHDR3) when the flag is on; the detail row
(DDETL1) is written. At the end: OVRFLD, the final school sub-total, and the
grand total row (DPGTOT).

OVRFLX/OVRFLD: page-overflow checks -- they write the header rows only when the
corresponding flag (01 summary, 02 detail) is on, which happens on the first page
and at each school change; there is no line-count-based repeating header.

### 2.6 SXM684RP.PRTF -- Summary Listing Printer (companion, staged)

SCS line printer, 132 columns (creation command staged as comments: CRTPRTF
FILE(BIDEVPGM/SXM684RP) DEVTYPE(*SCS) TEXT('Examination Receipt Summary Listing')
PAGESIZE(*N 132)). Formats: HHDR (program name 'SXM684', centre title, Date, user
ID, 'School Examination Receipt Summary-Listing', Time, Page; under indicator 11
'From'/'To' with the receipt dates; under indicator 12 'For Exam Period' with the
exam period; 'School:' number and name). HHDR3 (two-row column labels: Exam
Grade, Item Number, Description, GL Reference, Item Amount, GST Amount, Total
Amount). HDETL1 (exam grade code 8, exam-grade number 6, grade description 40,
account reference 6, item amount 9.2, GST amount 9.2, total amount 9.2). HSUBTOT
('School Sub-Total.......:' with the three school totals). HPGTOT ('Grand
Total............:' with the three grand totals and a double rule).

### 2.7 SXM684R2.PRTF -- Detail Listing Printer (companion, staged)

SCS line printer, 180 columns at 12 CPI (creation command staged as comments:
CRTPRTF FILE(BIDEVPGM/SXM684R2) DEVTYPE(*SCS) TEXT('Exam Payment Details By Exam
Grade') PAGESIZE(*N 180) CPI(12); the job CLP also OVRPRTFs it to 180/12).
Formats: DHDR (program name 'SXM684R2', centre title, Date, user ID, 'School
Examination Receipt Detail -Listing', Time, Page; under indicator 11 'From'/'To';
under indicator 12 'For Exam Period'; 'School:' number and name). DHDR3 (two-row
column labels: Seq#, Exam Grade, Number, Description, Payer Number, Type, Name,
Receipt Number, Date, Yr/Mth, Item Amount, GST Amount, Total Amount, Refund/
Bounce). DDETL1 (receipt date, year-month, item amount 6.2, GST amount 6.2, total
amount 6.2, refund amount 6.2, sequence 5, exam-grade number 6, exam grade code
8, grade description 26, payer number 8, payer type 1, payer name 26, receipt
number 8). DSUBTOT ('School Sub-Total :' with the four school totals). DPGTOT
('Grand Total :' with the four grand totals and a double rule).

---

## 3. Functional Specification

### 3.1 Entry
The menu calls SXM683CL. There is no program-level authority check. The CLP
stages two temporary work-file members and calls SXM683 with all selection
parameters by reference.

### 3.2 Selection
The user selects one or both reports, a receipt school (single, multi via
Cmd02/SST632, or blank for all authorised schools), an exam code (single, multi
via Cmd03/SXM566, or blank for all), a mandatory exam period (YYYY/MM), an
optional receipt date range, and an optional scheduled run date and time.

### 3.3 Validation
On every pass: a keyed school must exist and be authorised for the user; a keyed
exam code must exist in the exam master; the exam period must be present and a
valid YYYYMM; each given receipt date must be a valid DDMMYYYY date in the
accepted year range, date to must not be later than the system date, and date to
must not precede date from; at least one report must be selected; the schedule
(date and time together) must be a valid, not-in-the-past date and a valid,
not-yet-passed time for today.

### 3.4 Submission
Cmd07 writes the school selection (or 'N' for all) to the WRKDLC member and the
exam selection (or 'N' for all) to the WRKDPT member, and returns 'ACCEPT  ';
the CLP obtains the job queue from option 8228 via MENU16, submits SXM684JQ with
the report flags, dates, exam period and member name -- immediately, or at the
scheduled date/time -- and shows the MSGJOBQ message. Cmd01 deletes both members
and ends without submitting.

### 3.5 Batch report
SXM684 expands "all" selections (authorised schools, all exams), scans the
receipt headers (date-range filtered), stages the qualifying exam detail lines
with computed item/GST/refund amounts into WRKSRY, aggregates them per school /
exam-grade number / grade number into WRKSRS, prints the summary (SXM684RP) and
the detail (SXM684R2) reports -- each with per-school sub-totals and a grand
total -- and the job CLP deletes all four work-file members.

---

## 4. Logical Application Structure

- Presentation: SXM683FM (SCRN1; referenced in the RPG as SXM683FMCF).
- Control: SXM683CL (work-file staging, submission, scheduling, message) +
  SXM683 (selection and validation).
- Batch output: SXM684JQ (overrides + expansion staging + OVRPRTF + call +
  cleanup) -> SXM684 (receipt/detail traversal, staging, both reports) ->
  SXM684RP (summary printer) and SXM684R2 (detail printer).
- Integration (Not found in staging): MENU16 (option/job queue), SXM566
  (multi-exam-code selection).
- Shared services: MBRGET, ADDMBR, ZAPMBR, MSGJOBQ, SST632, SGM527, SGM525,
  DAT505, DAT506, DAT507, DAT508-equivalent DATE10/DATGET/DATCHG/IDATE, MENUCTL.

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative
See section 3. The flow is: CLP work-file staging -> open screen -> select
reports / school / exam / period / dates / schedule -> validate -> Cmd07: write
selection members -> CLP: MENU16 option 8228 -> SBMJOB SXM684JQ (immediate or
scheduled) -> MSGJOBQ -> end; batch job: ADDMBR/OVRDBF the four members ->
expand "all" selections -> scan receipt headers -> keep selected, non-refund,
in-range receipts -> stage qualifying exam detail lines -> (summary selected)
aggregate and print SXM684RP -> (detail selected) print SXM684R2 -> ZAPMBR all
members + DLTOVR.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[SXM683CL: MBRGET, ADDMBR WRKDLC and WRKDPT, OVRDBF] --> B[Open screen SXM683]
    B --> C{User action}
    C -->|Cmd01| Z1[CANCEL, DLTOVR, ZAPMBR both members, end]
    C -->|Cmd02| M1[SST632 multi school, write-protect when Y] --> B
    C -->|Cmd03| M2[SXM566 multi exam code, write-protect when Y] --> B
    C -->|keying| V{Validate every pass}
    V --> V1{Single school exists and authorised}
    V1 -->|no| E1[Error 1 or 11, redisplay] --> B
    V1 -->|yes| V2{Single exam code in exam master}
    V2 -->|no| E2[Error 2, redisplay] --> B
    V2 -->|yes| V3{Exam period non-blank and valid YYYYMM}
    V3 -->|no| E3[Error 23 or 8 or validator text, redisplay] --> B
    V3 -->|yes| V4{Receipt date from and to rules}
    V4 -->|no| E4[Error 17, 19, 20 or 22, redisplay] --> B
    V4 -->|yes| V5{At least one report and schedule rules}
    V5 -->|no| E5[Error 3, 4, 5, 6 or 10, redisplay] --> B
    V5 -->|yes| B
    C -->|Cmd07| P1[Write school and exam selection members]
    P1 --> P2[MENU16 option 8228 gives job queue]
    P2 --> P3{Run at date given}
    P3 -->|yes| P4[SBMJOB SXM684JQ with SCDDATE and SCDTIME]
    P3 -->|no| P5[SBMJOB SXM684JQ immediate]
    P4 --> P6[MSGJOBQ message, end]
    P5 --> P6
    P4 -. batch job .-> Q0[ADDMBR and OVRDBF WRKSRY, WRKSRS, WRKDLC, WRKDPT, OVRPRTF 180]
    Q0 --> Q1{School flag N}
    Q1 -->|yes| Q2[Add all authorised schools to WRKDLC] --> Q3
    Q1 -->|no| Q3{Exam flag N}
    Q3 -->|yes| Q4[Add all exams to WRKDPT] --> Q5
    Q3 -->|no| Q5[Scan receipt headers in terminal and receipt order]
    Q5 --> Q6{School selected, not refund, date range ok}
    Q6 -->|no| Q5
    Q6 -->|yes| Q7[Receipt details: exam lines, grade in master, exam selected]
    Q7 -->|line kept| Q8[Compute item, GST, refund amounts, write WRKSRY] --> Q5
    Q7 -->|none| Q5
    Q8 --> Q9[Summary selected: aggregate into WRKSRS, print SXM684RP]
    Q9 --> Q10[Details selected: print SXM684R2]
    Q10 --> Q11[ZAPMBR all four members, DLTOVR, end]
```

---

## 6. Decision Logic

| Decision | Condition | True branch | False branch |
|---|---|---|---|
| CLP cancel | CANCOD = 'CANCEL  ' | DLTOVR + ZAPMBR both members, end | Continue to submission |
| CLP schedule | Run date non-zero | SBMJOB with SCDDATE/SCDTIME | SBMJOB immediate |
| Multi school | SST632 returns 'Y' | Write-protect school field, "Multi-selected" label | "(Blank = all authorised schools)" label, flag 'N' |
| Multi exam | SXM566 returns 'Y' | Write-protect exam field, "Multi-selected" label | "(Blank = all)" label, flag 'N' |
| School exists | Single mode, keyed school chains TBLSTR | Name shown | Error 1 |
| School authorised | SGM527(user, school) = 'Y' | Continue | Error 11 |
| Exam exists | Single mode, keyed code chains SGMEXML1 | Name shown | Error 2 |
| Exam period present | WEXMYM <> 0 | Validate the period | Error 23 |
| Exam period valid | SGM525 and DAT506 clear on YYYYMM01 | Continue | Error 8 / validator text |
| Date from valid | SGM525 and DAT506 clear | Continue | Error 17 / validator text |
| Date to valid | SGM525 and DAT506 clear | Continue | Error 19 / validator text |
| Date to not future | Converted date to <= system date | Continue | Error 22 |
| Date order | Date to >= date from (when either given) | Continue | Error 20 |
| Report selected | At least one of WREP1/WREP2 = 'X' | Continue | Error 10 |
| Schedule skip | Run date = 0 AND run time = 0 | Skip schedule validation | Validate date and time |
| Run date present | WWRUND <> 0 (when not skipped) | Validate further | Error 3 |
| Run date valid | IDATE and DAT506 clear | Continue | Error 3 / validator text |
| Run date not past | Century/date >= current | Continue | Error 4 |
| Run time present | WRUNTM <> 0 | Validate further | Error 5 |
| Run time valid | 0 < time <= 235959, minutes/seconds <= 59, today and not past | Continue | Error 6 |
| Accept | F7 pressed and all checks passed | WRTDTA, CANCOD = 'ACCEPT  ' | Redisplay |
| School write | Not multi and keyed school | WRITER WRKDLC (chain prevents duplicates) | Flag 'N' (all) |
| Exam write | Not multi and keyed exam chained | WRITER WRKDPT (chain prevents duplicates) | Flag 'N' (all) |
| Batch: expand schools | MTRNUM = 'N' | Add every SGM527-authorised school to WRKDLC | Use the panel's member |
| Batch: expand exams | MEXMCD = 'N' | Add every exam to WRKDPT | Use the panel's member |
| Batch: header date range | Both dates given, header date outside range | Skip / stop scan | Continue |
| Batch: receipt school | Header school chains WRKDLC | Continue | Skip receipt |
| Batch: refund receipt | Header amount < 0 | Skip receipt | Continue |
| Batch: line type | Detail type = 'E' | Process line | Skip line |
| Batch: line grade | Grade number chains SGMGRD | Continue | Skip line |
| Batch: line exam | Grade exam number chains WRKDPT | Stage line | Skip line |
| Batch: summary report | REP1 = 'X' | RTRSUM + PRTSUM | No summary |
| Batch: detail report | REP2 = 'X' | PRTDET | No detail |
| Batch: page header (summary) | Indicator 01 on (first page / school change) | Write HHDR + HHDR3 | No header |
| Batch: page header (detail) | Indicator 02 on (first page / school change) | Write DHDR + DHDR3 | No header |

---

## 7. State Transitions

The interactive side holds per-run selections in two temporary members
(WRKDLC, WRKDPT): created (ADDMBR) -> filled (WRTDTA on Accept, or left empty
with the 'N' flags meaning "all") -> consumed and expanded by the batch job ->
deleted by the batch job (ZAPMBR) or, on cancel, by the interactive job. The
cancel code transitions blank -> 'CANCEL  ' (return, members deleted) or
'ACCEPT  ' (accept, job submitted). The batch job creates its own staging
members (WRKSRY, WRKSRS) under the same member name, fills them (RTRREC,
RTRSUM), reads them (PRTSUM, PRTDET), and deletes them at the end. The page-header
indicators (01 summary, 02 detail) transition on -> off at each header write;
they are re-set on the first row and at each school change. No permanent
database record changes state.

## 8. Business Rules

### BR-001: No program-level authority check in the CLP
The CLP wrapper contains no call to SGM580 or any other authority program; it
proceeds directly to the work-file setup and the panel. (Same gap as module S514;
contrast with S511-S513, which all call SGM580.)
Source: SXM683CL.CLP (entire program -- no CALL SGM580/GETUSR anywhere).

### BR-002: The selection is staged in two temporary work file members
The CLP obtains a temporary member name (MBRGET), adds it to both work files
WRKDLC (schools) and WRKDPT (exams) via ADDMBR, and overrides both to that
member (OVRDBF) before opening the panel. On Cmd01 (cancel), both members are
deleted (ZAPMBR) and all overrides released (DLTOVR). On Accept, the members are
consumed by the batch job; the interactive job does NOT delete them on the accept
path -- the batch job (SXM684JQ) deletes all four members (WRKSRY, WRKSRS,
WRKDLC, WRKDPT) after the run and releases the overrides.
Source: SXM683CL.CLP lines 39-54; SXM684JQ.CLP lines 39-60.

### BR-003: The screen offers reports, school, exam code, exam period, receipt dates and a schedule
The panel shows two report checkboxes (Details and Summary), a 3-digit receipt
school field with its name (or the "(Blank = all authorised schools)" /
"Multi-selected" label), an 8-character exam code field with its name (or the
"(Blank = all)" / "Multi-selected" label), a 6-digit exam period field
(YYYY/MM, labelled "(YYYY/MM)"), two 8-digit receipt date fields ("Receipt
Date: ... To ...") with the "AND/OR" hint, a 10-character title line, a
schedule run date (DD/MM/YYYY) and a schedule run time (HH:MM:SS) line, and a
red error line.
Source: SXM683FM.DSPF lines 34-133; SXM683.RPG TTL/DSC tables (lines 592-597).

### BR-004: Cmd02 switches between single-school and multi-school selection
Cmd02 calls the multi-school selection program SST632. When it returns 'Y'
(multiple schools selected), the school field is write-protected and the label
becomes "Multi-selected". When it returns anything else, the field is
unprotected, the label is "(Blank = all authorised schools)" and the school
flag (MTRNUM) is set to 'N' (meaning "all authorised schools").
Source: SXM683.RPG lines 69-83 (KB: CALL SST632, MTRNUM 'Y' -> SETON 22); SXM683FM.DSPF lines 62-70 (ND/PR under indicator 22).

### BR-005: Cmd03 switches between single-exam and multi-exam selection
Cmd03 calls the multi-exam-code selection program SXM566 (not staged). When it
returns 'Y', the exam code field is write-protected and the label becomes
"Multi-selected". Otherwise the label is "(Blank = all)" and the exam flag
(MEXCDE) is set to 'N'. The earlier single-exam name lookup call (SXM505) is
commented out (24/06/2016).
Source: SXM683.RPG lines 86-121 (KC: CALL SXM566, MEXCDE 'Y' -> SETON 24); SXM683FM.DSPF lines 73-80 (ND/PR under indicator 24).

### BR-006: A single school code must exist in the school table
In single-school mode, a non-blank school code that has no row in the school
table (TBLSTR) gives "School selected does not exist." with the field flagged.
On a hit the school name is displayed.
Source: SXM683.RPG CHKSTR (lines 490-520): WTRNUM <> 0 -> CHAIN TBLSTR, error 1.

### BR-007: A single school must be authorised for the running user
The user's authorisation key (MENUSR) is taken from the user profile (MENUPRF,
chained by user ID at startup; zero when the user has no profile row). In
single-school mode, the user's authorisation is checked against the keyed school
by the shared authorisation utility SGM527; a failure gives "You are not
authorised to access this school." with the field flagged.
Source: SXM683.RPG lines 49-51 (MENUPRF chain); CHKSTR lines 505-514 (CALL SGM527, error 11).

### BR-008: A single exam code must exist in the exam master
In single-exam mode, a non-blank exam code that has no row in the exam master
(SGMEXML1) gives "Examination code does not exist, please check." with the field
flagged. On a hit the exam name is displayed.
Source: SXM683.RPG CHKEXM (lines 524-542): WXMSNM <> blank -> CHAIN SGMEXML1, error 2.

### BR-009: The exam period is mandatory and must be a valid YYYYMM
Since the 24/06/2016 change, a blank exam period is rejected with "Please enter
either exam period or exam date range." even when receipt dates are entered (the
earlier rule "period OR date range" is visible in the commented-out lines). A
non-blank period is converted to the first day of that month (YYYYMM01) and must
pass the calendar-date check (SGM525 -- else "Exam period must be YYYYMM
format.") and the accepted-year-range check (DAT506 -- its own text).
Source: SXM683.RPG lines 127-171 (WEXMYM IFEQ 0 -> error 23; TEMMM/TEMDD=01, DAT507, SGM525 -> error 8, DAT506); commented lines 128-129 (old AND conditions).

### BR-010: The receipt date range is optional and must be valid
When given, the receipt date from must be a valid DDMMYYYY date (else "Date from
must be in DDMMYYYY format.") inside the accepted year range (DAT506); the
receipt date to must likewise be valid (else "Date to must be in DDMMYYYY
format."), must not be later than the system date (else "Date to must be <=
system date."), and if either date is given, date to must not be earlier than
date from (else "Date from must be <= date to.").
Source: SXM683.RPG lines 174-289 (WFRDT block: DAT507, SGM525 -> error 17, DAT506; WTODT block: SGM525 -> error 19, DAT506; ZTODT IFGT SYSDAT -> error 22; ZTODT IFLT ZFRDT -> error 20). The older rules "date from/to must not be blank when no period" (errors 16, 18, 24) are commented out (01/12/2017) and unreachable.

### BR-011: At least one report must be selected
If both report checkboxes are unselected, the run is rejected with "At least one
report must be selected." with both fields flagged.
Source: SXM683.RPG lines 310-318 (WREP1/WREP2 ANDNE 'X' -> error 10).

### BR-012: A scheduled run date must be valid and not in the past
If either a run date or a run time is given, both must be given: a blank date
gives "Invalid Run at Date entered." The date is resolved to a century date
(DAT505), must be a valid calendar date (IDATE -- else "Invalid Run at Date
entered.") and within the accepted year range (DAT506 -- its own text), and must
not be earlier than the current date (else "Run at Date cannot be before Current
Date.").
Source: SXM683.RPG lines 322-387 (SKIP tag; WWRUND IFEQ 0 -> error 3; DAT505, IDATE, DAT506, SCHCEN/SCHDAT vs XCENT/XDATE -> error 4).

### BR-013: A scheduled run time must be valid and in the future (for today)
A blank time with a given date gives "Run at Time can only be 0 if the Run at
Date is blank." The time must be within 00:00:00 to 23:59:59 with valid minutes
and seconds (else "Invalid Run at Time entered."), and when the run date is
today the time must be later than the current system time (else "Invalid Run at
Time entered.").
Source: SXM683.RPG lines 391-426 (WRUNTM IFEQ 0 -> error 5; IFGT 235959 / minute and second > 59 -> error 6; WRUNTM ANDLT QTIME -> error 6).

### BR-014: Accept records the school and exam selections in the work files
On Cmd07: in single-school mode (not multi), a keyed school is written to the
school member (WRKDLC) with the school flag set to 'Y'; a blank school sets the
flag to 'N' (all authorised schools, expanded later by the batch job). In
single-exam mode (not multi), a keyed exam code is chained to the exam master
and written to the exam member (WRKDPT) with zeroed department and class range
fields (meaning "all") and the exam flag set to 'Y'; a blank code sets the flag
to 'N' (all exams, expanded later by the batch job). A CHAIN prevents duplicate
writes. The CLP then submits the batch job (BR-002/BR-015).
Source: SXM683.RPG WRTDTA (lines 444-486).

### BR-015: Accept submits the batch job on the selected job queue, optionally scheduled
The CLP reads option 8228 via MENU16 to obtain the job queue, then submits
SXM684JQ (report flags, date range, school flag, exam flag, exam period, member
name) on that queue. When a run date was given, the job is scheduled with that
date and time (SCDDATE/SCDTIME); otherwise it runs immediately. The job name is
not explicitly specified on the SBMJOB command; the status message is obtained
from MSGJOBQ referencing 'SXM684JQ'.
Source: SXM683CL.CLP lines 60-89 (MENU16 8228; SBMJOB ... JOBQ(&RUNQ) SCDDATE/SCDTIME or plain JOBQ; CALL MSGJOBQ 'SXM684JQ').

### BR-016: The batch job expands "all" selections
At the start of the batch run: when the school flag is 'N', every school in the
school table is checked against the running user's authorisation (SGM527) and
each authorised school is added to the school member. When the exam flag is 'N',
every exam in the exam master is added to the exam member with zeroed range
fields. The interactive screen therefore never sees the expanded list.
Source: SXM684.RPG INIT (lines 123-159).

### BR-017: Receipts are scanned in order and filtered by date range when given
The receipt header file (SPMPYHL7) is read sequentially in terminal-plus-receipt
number order. When both receipt dates were given, receipts whose header date is
after the end date are skipped and the scan stops once the header date falls
before the start date.
Source: SXM684.RPG RTRREC (lines 169-272): *HIVAL SETLL (the date-positioned SETGT is disabled -- indicator 11 is off, see BR-024 note), SPHDAT IFGT TODT skip, SPHDAT IFLT FRDT end.

### BR-018: Only selected, non-refund receipts are processed
A receipt is kept only when its receipt school exists in the school selection
member (chain hit). Refund receipts (header amount negative) are skipped because
their amounts are deducted from the original receipt's detail lines. A receipt
year-month is derived only for receipts with status '3', zero check number and
zero log number (from the header date); otherwise the year-month is zero.
Source: SXM684.RPG RTRREC (lines 200-217): CHAIN WRKDLC skip; SPHAMT IFLT 0 skip; SPRVEN rule.

### BR-019: Only exam detail lines of selected exams are staged
For each kept receipt, the detail file (SPMPYD) is read for that receipt. A line
is staged only when it is an exam line (detail type 'E'), its grade number
exists in the grade master (SGMGRD chain), and its exam number exists in the
exam selection member (WRKDPT chain). The earlier filter by receipt year-month
against the exam period (commented out 24/06/2016) was replaced by the exam
selection, so the exam period on the screen does not filter detail lines
directly -- it is carried into the (currently disabled) report header.
Source: SXM684.RPG RTRREC (lines 222-265): SPDTYP 'E'; CHAIN SGMGRD skip; CHAIN WRKDPT skip; commented lines 224-227 (old EXMYM filter).

### BR-020: Line amounts are computed as item, GST and refund
For each staged line: item amount = line amount minus refund amount; GST amount
= line GST minus refund GST; refund amount = refund amount plus refund GST.
Each is multiplied by the line quantity to give the extended item, GST and
refund amounts. The exam-grade number carried on the line is the exam number
(since 14/03/2016, not the detail number).
Source: SXM684.RPG RTRREC (lines 241-258): IAMT/IGST/IRFD, SPRCAM/SPRTAM/SPARAM; Z-ADDSXMNUM SGCNUM (140316).

### BR-021: The summary report aggregates per school, exam-grade number and grade
When the summary report is selected, the staged lines are aggregated by school,
exam-grade number and grade number: the item and GST extended amounts are
accumulated and the total is item plus GST. The summary prints, per school
block: exam grade code, exam-grade number, grade description (from the grade
master; blank when missing), the account reference (set to zero when the exam
is found in the exam master, blank otherwise), the item, GST and total amounts,
a "School Sub-Total" line per school, and a final "Grand Total" line.
Source: SXM684.RPG RTRSUM (lines 276-309), PRTSUM (lines 314-388); SXM684RP.PRTF HDETL1/HSUBTOT/HPGTOT.

### BR-022: The detail report prints each staged line with payer information
When the detail report is selected, each staged line prints: sequence number,
exam-grade number, exam grade code, grade description, payer number, payer type
('1' student when the receipt carries a student type, '0' account holder
otherwise), payer name (student name from the student master, or the account
holder's first and middle-initial name from the payment master), receipt number,
receipt date, receipt year-month, extended item amount, extended GST amount,
extended total and extended refund, with a "School Sub-Total" line per school
and a final "Grand Total" line.
Source: SXM684.RPG PRTDET (lines 417-557): SSTMSX/SPMPAY name resolution; SXM684R2.PRTF DDETL1/DSUBTOT/DPGTOT.

### BR-023: The receipt date comes from the receipt log when available
When the line carries a non-zero receipt log number, the printed receipt date is
the header date of the matching receipt-log row (SPMPYHL3); otherwise it is the
first day of the receipt year-month (year-month times 10). The year-month is
only non-zero for receipts meeting the BR-018 status rule, so lines from other
receipts print the first day of a zero year-month (i.e. 01/00/0000) -- see Known
Gaps.
Source: SXM684.RPG PRTDET (lines 504-525): SCLNUM CHAIN PMPYHL3 -> RECDTE = SPHDAT; else RCDATE = SPRVEN * 10; DAT507 YMD->DMY -> PDATE.

### BR-024: The print files are SCS line printers with per-school header repeats
The summary prints to SXM684RP (SCS, 132 columns, "Examination Receipt Summary
Listing"); the detail prints to SXM684R2 (SCS, 180 columns at 12 CPI per
OVRPRTF in the job CLP, "Exam Payment Details By Exam Grade"). Each page header
shows the program name, centre title, date, user, the report title, time, page
and the current school number and name. The header and column-label rows are
written on the first page and again at the start of each new school block
(indicator-driven, not line-count-driven); a very long school block therefore
continues across pages without a repeated header. The "From/To" and "For Exam
Period" header lines exist in both printers but are disabled (indicators 11/12
always off since 24/06/2016).
Source: SXM684JQ.CLP line 51 (OVRPRTF); SXM684.RPG INIT lines 104-117 (SETOF 1112), OVRFLX/OVRFLD (lines 393-413); SXM684RP.PRTF / SXM684R2.PRTF header formats.

### BR-025: The batch job cleans up all work file members
After the run, the job CLP releases all overrides (DLTOVR) and deletes the four
work file members: the two report work files created by the job (WRKSRY,
WRKSRS) and the two selection members created by the interactive job (WRKDLC,
WRKDPT).
Source: SXM684JQ.CLP lines 56-60.

---

## 9. User Stories

### US-001 | Select reports, school, exam code, exam period and receipt dates

As a finance user,
I want to choose which listing(s) to produce, for which school(s), which exam
code(s), which exam period and which receipt date range,
So that I can examine exactly the examination payments I need.

Acceptance Criteria:
- Two report checkboxes are offered: Details By Receipt Sch, Exam Grade,
  Candidate# and Summary By Receipt Sch, Exam Grade (BR-003, BR-011).
- The receipt school is blankable; a blank school means all authorised schools
  (BR-004, BR-014, BR-016).
- Cmd02 opens the multi-school selection; when multiple schools are selected the
  field is write-protected and the label reads "Multi-selected" (BR-004).
- The exam code is blankable; a blank code means all exams (BR-005, BR-014,
  BR-016).
- Cmd03 opens the multi-exam-code selection; when multiple exams are selected
  the field is write-protected and the label reads "Multi-selected" (BR-005).
- The exam period is mandatory, in YYYY/MM format (BR-009).
- The receipt date range is optional and defaults to blank (BR-003, BR-010).
- A scheduled run date and time are optional (BR-003, BR-012, BR-013).

### US-002 | Have the selections validated

As a finance user,
I want invalid selections to be rejected with a clear message,
So that the listings I submit are meaningful and within my authority.

Acceptance Criteria:
- A keyed school that does not exist in the school table is rejected with
  "School selected does not exist." (BR-006).
- A keyed school I am not authorised for is rejected with "You are not
  authorised to access this school." (BR-007).
- A keyed exam code not in the exam master is rejected with "Examination code
  does not exist, please check." (BR-008).
- A blank exam period is rejected with "Please enter either exam period or exam
  date range."; a malformed period with "Exam period must be YYYYMM format."
  (BR-009).
- A receipt date that is not a valid DDMMYYYY date is rejected (errors 17/19);
  a date to later than today is rejected with "Date to must be <= system date.";
  a date to earlier than date from with either date given is rejected with
  "Date from must be <= date to." (BR-010).
- Selecting no report at all is rejected with "At least one report must be
  selected." (BR-011).
- A schedule without a date is rejected with "Invalid Run at Date entered."; a
  past run date with "Run at Date cannot be before Current Date."; a schedule
  date without a time with "Run at Time can only be 0 if the Run at Date is
  blank."; an invalid or (for today) past run time with "Invalid Run at Time
  entered." (BR-012, BR-013).

### US-003 | Submit the listings as an immediate or scheduled batch job

As a finance user,
I want Accept to stage my selection, submit the batch job on the configured job
queue -- now, or at my scheduled date and time -- and show me a status message,
So that the listings are produced without keeping me at the screen.

Acceptance Criteria:
- The selection is written to temporary work-file members (school and exam); on
  Cmd01 both are deleted and nothing is submitted (BR-002, BR-014).
- On Cmd07 the CLP obtains the job queue from option 8228 via MENU16, submits
  SXM684JQ with the report flags, dates, exam period and member name, schedules
  it when a run date/time was given, and displays the MSGJOBQ status message
  (BR-015).
- If "all authorised schools" was chosen, the batch job expands it to my
  authorised schools only (SGM527 per school); if "all exams" was chosen, it
  expands to every exam in the exam master (BR-016).
- The temporary members are deleted after the batch run and all overrides
  released (BR-025).

### US-004 | Receive the summary listing with per-school subtotals

As a finance user,
I want the summary listing to show, per school, each exam grade's collected item,
GST and total amounts with school sub-totals and a grand total,
So that I can review exam fee collection at a glance.

Acceptance Criteria:
- Only receipts of the selected schools appear; refund receipts are excluded
  (their amounts are deducted at line level) (BR-017, BR-018).
- Only exam-type detail lines whose grade exists in the grade master and whose
  exam is in the exam selection are aggregated (BR-019).
- Each aggregate line shows the exam grade code, exam-grade number, grade
  description, the account reference (zero when the exam is found in the exam
  master, blank otherwise), the item amount, GST amount and total amount
  (BR-021).
- A "School Sub-Total" line closes each school block and a "Grand Total" line
  closes the report (BR-021).
- The header shows the program, centre title, date, user, title "School
  Examination Receipt Summary-Listing", time, page and the current school; the
  header repeats at the start of each school block (BR-024).

### US-005 | Receive the detail listing with payer and receipt information

As a finance user,
I want the detail listing to show every qualifying receipt line with its payer,
receipt number and date, and its item, GST, total and refund amounts,
So that I can trace exam fee payments down to individual receipts.

Acceptance Criteria:
- Each line shows the sequence number, exam-grade number, exam grade code, grade
  description, payer number, payer type (student or account holder) and payer
  name, receipt number, receipt date, receipt year-month, and the extended item,
  GST, total and refund amounts (BR-022).
- The payer is the student (from the student master) when the receipt carries a
  student type, otherwise the account holder (from the payment master)
  (BR-022).
- The receipt date is the receipt-log header date when a log number exists,
  otherwise the first day of the receipt year-month (BR-023).
- A "School Sub-Total" line closes each school block and a "Grand Total" line
  closes the report (BR-022).
- The listing prints to the 180-column detail printer (BR-024).

## Known Gaps and Business Risks

- The CLP has no SGM580/GETUSR authority check; whether the menu enforces access
  is "Unable to determine from source code." School scope is still limited by the
  user's authorised-school list.
- SXM566 (multi-exam-code selection) and MENU16 are not staged; their behaviour
  is "Unable to determine from source code."
- The exam period, though mandatory on the screen, does not filter the detail
  lines since 24/06/2016 (the exam selection does); whether that is intended:
  "Unable to determine from source code."
- Lines from receipts that do not meet the status rule print a zero receipt
  year-month (receipt date 01/00/0000).
- The SBMJOB command does not name the job while MSGJOBQ references 'SXM684JQ';
  the runtime result: "Unable to determine from source code."
- File layouts for all database files are not staged; behaviour statements rest
  on RPG usage only.

## Considerations for Modernisation

- Add the standard authority check to the CLP and name the batch job explicitly.
- Reconcile the exam period rule with the actual line filtering.
- Repeat the page header on a line-count basis for long school blocks.
- Clean up the dead error table rows and the disabled header date lines.

---

## 9A. Embedded ERD (Business View)

> **Module:** Exam Payment By Sch/Period/Grade (SXM683CL / SXM683 / SXM684JQ / SXM684)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SPMPYHL7, SPMPYD, TBLSTR, MENUPRF, SGMEXML1, SGMGRD, SGMEXM, SSTMSX, SPMPAY, SPMPYHL3, WRKDLC, WRKDPT, WRKSRY, WRKSRS, MENUCTL; printers SXM684RP (SCS 132), SXM684R2 (SCS 180)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

The panel validates the school against the school table and the user's
authorisation, and the exam code against the exam master, then writes the
selections to two temporary work file members. The batch job expands "all"
selections, scans the receipt header file in terminal-plus-receipt order, and
for each qualifying receipt reads its detail lines. Exam lines are checked
against the grade master and the exam selection member and staged into WRKSRY.
The summary report aggregates WRKSRY into WRKSRS and prints to SXM684RP; the
detail report prints WRKSRY to SXM684R2, resolving payer names from the student
master or the payment master and receipt dates from the receipt log. No
permanent database records are written.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Receipt Header | SPMPYHL7 | SCSRC | Terminal + receipt number (sequential) | Outer scan: date, school, amount, status |
| Receipt Detail | SPMPYD | SCSRC | Terminal + receipt number (positioned) | Exam lines: grade, amounts, refunds |
| School Table | TBLSTR | SCSRC | School number (chain) | School validation, names, "all authorised" expansion |
| User Profile | MENUPRF | CTLSRC (inferred) | User ID (chain) | Authorisation key (MENUSR) |
| Exam Master | SGMEXML1 | SCSRC | Exam code (chain); exam number (usage) | Exam validation, "all exams" expansion |
| Grade Master | SGMGRD | SCSRC | Grade number (chain) | Grade exists check, grade name/description |
| Exam | SGMEXM | SCSRC | Exam number (chain) | Account-reference check (zero on hit) |
| Student Master | SSTMSX | SCSRC | Student number (chain) | Payer name when student type |
| Payment Master | SPMPAY | SCSRC | Account number (chain) | Payer name when account holder |
| Receipt Log | SPMPYHL3 | SCSRC | Log number (chain) | Receipt date source |
| School Selection Work File | WRKDLC | SCSRC (work file) | School number (chain, usage) | Temporary per-run school selection |
| Exam Selection Work File | WRKDPT | SCSRC (work file) | Exam number (chain, usage) | Temporary per-run exam selection |
| Detail Stage Work File | WRKSRY | SCSRC (work file) | School + exam-grade number + grade number (usage) | Staged receipt lines for the run |
| Summary Stage Work File | WRKSRS | SCSRC (work file) | School + exam-grade number + grade number (chain) | Aggregated totals for the summary |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Report centre title |
| Summary Listing | SXM684RP (printer) | -- | -- | Staged companion; SCS 132-column report |
| Detail Listing | SXM684R2 (printer) | -- | -- | Staged companion; SCS 180-column report |

### 9A.2 Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the
staged sources. All database file definitions are not staged; every layout below
is inferred from RPG usage (full record layouts: Unable to determine from source
code).

#### 9A.2.1 Receipt Header (SPMPYHL7)
Scanned sequentially in terminal-plus-receipt order. Header date (SPHDAT,
YYYYMMDD) drives the date-range filter and the receipt year-month; school
(STNNUM) chains the selection member; amount (SPHAMT, negative = refund,
skipped); status (SPTSTS '3'), check number (SPHCDO) and log number (SPHLOG)
gate the year-month derivation; source (SPHSRC) becomes the payer number.

#### 9A.2.2 Receipt Detail (SPMPYD)
Read positioned at the header key. Line type SPDTYP ('E' = exam, the only type
staged); year-month SPDYMN (printed); grade number SPDNUM (chained to SGMGRD);
quantity SPDQTY (multiplier); amount/GST SPDAMT/SPDGST; refund amount/GST
SPRFAM/SPRFGS; student type STTYPE (> 0 -> student payer).

#### 9A.2.3 School Table (TBLSTR)
Chained by the panel for the keyed school; read sequentially by the batch job
for the "all authorised" expansion; chained at print time for names. School
number STRNUM (3 digits, screen WTRNUM), name STRNAM (30), short name STSHRT.

#### 9A.2.4 User Profile (MENUPRF)
Chained by user ID at panel start and in the batch job; the authorisation key
MENUSR (50 chars; zero when the user row is missing) drives SGM527 checks.

#### 9A.2.5 Exam Master (SGMEXML1)
Chained by the panel by exam code; read sequentially by the batch job for the
"all exams" expansion. Exam code (8, screen WXMSNM), exam number SXMNUM (6,0),
exam name SXMNAM (40).

#### 9A.2.6 Grade Master (SGMGRD)
Chained by the detail line's grade number: a miss skips the line; on a hit the
grade name SXMGNM (8) and description SXMGDS (40) are printed and the grade's
exam number SXMNUM (6) is tested against the exam selection.

#### 9A.2.7 Exam (SGMEXM)
Chained in the batch job by the line's exam number; on a hit the printed account
reference is set to zero, on a miss it is blank.

#### 9A.2.8 Student Master (SSTMSX) / 9A.2.9 Payment Master (SPMPAY)
Chained by the payer number: student name SSNAME when the receipt carries a
student type (payer type '1'); otherwise the holder's first name SPFRSM plus
middle initial SPMMIM (payer type '0').

#### 9A.2.10 Receipt Log (SPMPYHL3)
Chained by the line's log number (SCLNUM = the header's log number); on a hit
the printed receipt date is the log's header date; on a miss the date falls back
to the first day of the receipt year-month.

#### 9A.2.11 School Selection Work File (WRKDLC)
The panel writes the keyed school (single mode); the batch job adds every
authorised school when the flag is 'N'; the batch job chains it by school number
to keep or skip a receipt. Field: school number WSTORE (3).

#### 9A.2.12 Exam Selection Work File (WRKDPT)
The panel writes the keyed exam (single mode); the batch job adds every exam
when the flag is 'N'; the batch job chains it by exam number to keep or skip a
detail line. Fields: exam number ASNUM (6), zeroed range fields
IDEPT/ISDEPT/ICLAS/ISCLAS. Note: the panel's F-spec declares WRKDPT input-only
although it writes records (see section 23).

#### 9A.2.13 Detail Stage Work File (WRKSRY)
One record per staged line: school STRNUM, exam-grade number SGCNUM (the exam
number), grade number SGUNUM, payer number SGBNUM, payer-type basis SPTRPP,
receipt log number SCLNUM, year-month SPAIYM, extended item/GST/refund
SPRCAM/SPRTAM/SPARAM. Read for both the summary aggregation and the detail print.

#### 9A.2.14 Summary Stage Work File (WRKSRS)
Aggregates of WRKSRY keyed by school (STRNUX), exam-grade number (SGCNUX) and
grade number (SGUNUX): accumulated item (SPRCAX) and GST (SPRTAX) totals; the
printed total is item plus GST.

#### 9A.2.15 System Control (MENUCTL)
Centre title CTLCTR (40) for both report headers. Available (CTLSRC).

#### 9A.2.16 Summary Listing (SXM684RP)
Staged companion printer (SCS, 132 columns, "Examination Receipt Summary
Listing"). HHDR (program, centre title, date, user, "School Examination Receipt
Summary-Listing", time, page, school; IN11 'From'/'To' and IN12 'For Exam
Period' lines disabled); HHDR3 (column labels: Exam Grade, Item Number,
Description, GL Reference, Item Amount, GST Amount, Total Amount); HDETL1 (exam
grade code 8, exam-grade number 6, description 40, account reference 6, item
9.2, GST 9.2, total 9.2); HSUBTOT ("School Sub-Total.......:"); HPGTOT ("Grand
Total............:" + double rule).

#### 9A.2.17 Detail Listing (SXM684R2)
Staged companion printer (SCS, 180 columns at 12 CPI, "Exam Payment Details By
Exam Grade"). DHDR (program 'SXM684R2', centre title, date, user, "School
Examination Receipt Detail -Listing", time, page, school; IN11/IN12 lines
disabled); DHDR3 (column labels: Seq#, Exam Grade, Number, Description, Payer
Number, Type, Name, Receipt Number, Date, Yr/Mth, Item Amount, GST Amount, Total
Amount, Refund/Bounce); DDETL1 (receipt date, year-month, item 6.2, GST 6.2,
total 6.2, refund 6.2, sequence 5, exam-grade number 6, exam grade code 8,
description 26, payer number 8, payer type 1, payer name 26, receipt number 8);
DSUBTOT ("School Sub-Total :"); DPGTOT ("Grand Total :" + double rule).

### 9A.3 Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User Profile | School Table | MENUPRF -> TBLSTR | Many-to-many (authorisation), read-only | Confirmed (usage) | The user's authorisation key is checked per school by SGM527, on the screen and in the "all authorised" expansion. |
| R-002 | School Table | Receipt Header | TBLSTR -> SPMPYHL7 | One-to-many, read-only | Confirmed (usage) | Receipts carry the school number; the selection chain keeps or skips the receipt. |
| R-003 | Receipt Header | Receipt Detail | SPMPYHL7 -> SPMPYD | One-to-many, read-only | Confirmed (usage) | Detail lines are read positioned at the header's terminal + receipt number. |
| R-004 | Grade Master | Receipt Detail | SGMGRD <- SPMPYD | Many-to-one, read-only | Confirmed (usage) | Each exam line's grade number must exist; the grade supplies the name, description and exam number. |
| R-005 | Exam Master | Grade Master | SGMEXML1 -> SGMGRD | One-to-many, read-only | Confirmed (usage) | The grade's exam number is the link to the exam selection. |
| R-006 | Receipt Header | Receipt Log | SPMPYHL7 -> SPMPYHL3 | One-to-one (optional), read-only | Confirmed (usage) | When the log number is non-zero, the log's header date is the printed receipt date. |
| R-007 | Student / Payment Master | Receipt Detail | SSTMSX / SPMPAY <- SPMPYD | One-to-many, read-only | Confirmed (usage) | Payer name resolution: student when a student type is carried, otherwise the account holder. |
| R-008 | School / Exam Selection | Detail Stage | WRKDLC / WRKDPT -> WRKSRY | Control flow | Confirmed | Schools and exams not in the selection members are skipped before staging. |
| R-009 | Detail Stage | Summary Stage | WRKSRY -> WRKSRS | Many-to-one (aggregation) | Confirmed | Lines are accumulated per school, exam-grade number and grade number. |
| R-010 | Detail Stage / Summary Stage | Listings | WRKSRY/WRKSRS -> SXM684R2/SXM684RP | Control flow | Confirmed | Staged lines print to the detail listing; aggregates print to the summary listing. |

### 9A.4 Key Design Notes

| Note | Detail |
|---|---|
| Per-run staging via shared member name | One member name (MBRGET) is added to all four work files; the interactive job creates WRKDLC/WRKDPT, the batch job adds the same name to WRKSRY/WRKSRS, re-ADDMBRs the existing two, and deletes all four afterwards. |
| "All" expansions happen in the batch job | "All authorised schools" is expanded in the batch job against the running user's authorisation; "all exams" is expanded from the exam master. |
| Two-phase staging then two independent reports | All qualifying lines are staged once (WRKSRY); the summary aggregates them into WRKSRS; each report reads the stage independently, so both can run in one batch run. |
| Refunds handled at line level | Refund receipts (negative header amount) are skipped as receipts; their line-level refunds reduce the item/GST of the original receipt's lines and surface as the refund column. |
| No permanent data changes | The only writes are to the four temporary work file members, all removed after the run. |

### 9A.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber PK
        string SchoolName
        string SchoolShortName
    }
    USER_PROFILE {
        string UserId PK
        string AuthorisationKey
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
        string GradeDescription
    }
    RECEIPT_HEADER {
        numeric Terminal PK
        numeric ReceiptNumber PK
        date HeaderDate
        numeric SchoolNumber FK
        decimal Amount
        char Status
        numeric CheckNumber
        numeric LogNumber
    }
    RECEIPT_DETAIL {
        numeric Terminal FK
        numeric ReceiptNumber FK
        char LineType
        numeric YearMonth
        numeric GradeNumber FK
        decimal Quantity
        decimal Amount
        decimal GSTAmount
        decimal RefundAmount
        decimal RefundGST
    }
    STUDENT {
        numeric StudentNumber PK
        string StudentName
    }
    PAYER_ACCOUNT {
        numeric AccountNumber PK
        string HolderFirstName
        string HolderMiddleInitial
    }
    RECEIPT_LOG {
        numeric LogNumber PK
        date HeaderDate
    }
    SCHOOL_SELECTION {
        numeric SchoolNumber FK
    }
    EXAM_SELECTION {
        numeric ExamNumber FK
        numeric DeptRangeFrom
        numeric DeptRangeTo
        numeric ClassRangeFrom
        numeric ClassRangeTo
    }
    DETAIL_STAGE {
        numeric SchoolNumber FK
        numeric ExamGradeNumber
        numeric GradeNumber
        decimal ExtendedItem
        decimal ExtendedGST
        decimal ExtendedRefund
        numeric PayerNumber
        char PayerType
        numeric ReceiptNumber
    }
    SUMMARY_STAGE {
        numeric SchoolNumber FK
        numeric ExamGradeNumber
        numeric GradeNumber
        decimal ItemTotal
        decimal GSTTotal
    }
    SUMMARY_LISTING {
        string ExamGradeCode
        numeric ExamGradeNumber
        string GradeDescription
        decimal ItemAmount
        decimal GSTAmount
        decimal TotalAmount
    }
    DETAIL_LISTING {
        numeric Sequence
        string ExamGradeCode
        string PayerName
        date ReceiptDate
        decimal ItemAmount
        decimal GSTAmount
        decimal TotalAmount
        decimal RefundAmount
    }
    USER_PROFILE }o--o{ SCHOOL : "authorises schools"
    SCHOOL ||--o{ RECEIPT_HEADER : "has receipts"
    RECEIPT_HEADER ||--o{ RECEIPT_DETAIL : "has lines"
    EXAM_MASTER ||--o{ GRADE_MASTER : "has grades"
    GRADE_MASTER ||--o{ RECEIPT_DETAIL : "grade of exam lines"
    RECEIPT_HEADER |o--o| RECEIPT_LOG : "optional log"
    STUDENT ||--o{ RECEIPT_DETAIL : "payer when student"
    PAYER_ACCOUNT ||--o{ RECEIPT_DETAIL : "payer otherwise"
    SCHOOL ||--o| SCHOOL_SELECTION : "selected for this run"
    EXAM_MASTER ||--o| EXAM_SELECTION : "selected for this run"
    SCHOOL_SELECTION ||--o{ DETAIL_STAGE : "schools kept"
    EXAM_SELECTION ||--o{ DETAIL_STAGE : "exams kept"
    DETAIL_STAGE }o--|| SUMMARY_STAGE : "aggregated per school and grade"
    DETAIL_STAGE ||--o{ DETAIL_LISTING : "prints one line each"
    SUMMARY_STAGE ||--o{ SUMMARY_LISTING : "prints one aggregate line each"
```

> **Rendering note:** keys are inferred from the RPG SETLL/READE/CHAIN usage because
> the physical file definitions are not staged.

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | All database and work file layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| No database-level referential integrity | R-001..R-007 are application-enforced. | Data integrity risk |
| Multi-exam selection path not staged | SXM566 (Cmd03) is absent; how multi exam selections reach WRKDPT cannot be confirmed. | Business-rule risk in reimplementation |
| WRKDPT access inconsistency | The panel's F-spec declares WRKDPT input-only although it writes records. | Compilation/behaviour question in reimplementation |
| Receipt date fallback | Lines from receipts that do not meet the status rule carry a zero year-month (printed 01/00/0000). | Data-quality risk |

---

## 10. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Receipt School (single mode) | Must exist in the school table | "School selected does not exist." (error 1), redisplay |
| V-02 | Receipt School (single mode) | Must be authorised for the running user (SGM527) | "You are not authorised to access this school." (error 11), redisplay |
| V-03 | Exam Code (single mode) | Must exist in the exam master | "Examination code does not exist, please check." (error 2), redisplay |
| V-04 | Exam Period | Must be entered (blank rejected) | "Please enter either exam period or exam date range." (error 23), redisplay |
| V-05 | Exam Period | Must be a valid YYYYMM (calendar check on the first of the month; year range) | "Exam period must be YYYYMM format." (error 8) or the year-range validator text, redisplay |
| V-06 | Receipt Date From | Must be a valid DDMMYYYY date in the accepted year range | "Date from must be in DDMMYYYY format." (error 17) or validator text, redisplay |
| V-07 | Receipt Date To | Must be a valid DDMMYYYY date in the accepted year range | "Date to must be in DDMMYYYY format." (error 19) or validator text, redisplay |
| V-08 | Receipt Date To | Must not be later than the system date | "Date to must be <= system date." (error 22), redisplay |
| V-09 | Receipt Dates | If either date is given, date to must be >= date from | "Date from must be <= date to." (error 20), redisplay |
| V-10 | Reports | At least one of Details / Summary selected | "At least one report must be selected." (error 10), redisplay |
| V-11 | Schedule Run Date | Required when a run time is given | "Invalid Run at Date entered." (error 3), redisplay |
| V-12 | Schedule Run Date | Valid calendar date (IDATE) in the accepted year range | "Invalid Run at Date entered." (error 3) or validator text, redisplay |
| V-13 | Schedule Run Date | Must not be earlier than the current date | "Run at Date cannot be before Current Date." (error 4), redisplay |
| V-14 | Schedule Run Time | Required when a run date is given | "Run at Time can only be 0 if the Run at Date is blank." (error 5), redisplay |
| V-15 | Schedule Run Time | Within 00:00:00-23:59:59 with valid minutes and seconds; if the date is today, later than the current time | "Invalid Run at Time entered." (error 6), redisplay |

---

## 11. Business Objects

| Object | Kind | Purpose |
|---|---|---|
| Report selection | Input value | One or both of Details / Summary |
| School selection | Input value | Single code, multi selection, or blank = all authorised |
| Exam selection | Input value | Single code, multi selection, or blank = all |
| Exam period | Input value | Mandatory YYYYMM; validated, carried to the (disabled) header |
| Receipt date range | Input value | Optional from/to; filters the header scan |
| Schedule | Input value | Optional run date and time for a scheduled batch run |
| Selection members | Work-file records | WRKDLC (schools) and WRKDPT (exams), per run |
| Staged receipt line | Work-file record | WRKSRY: one per qualifying exam detail line |
| Aggregate row | Work-file record | WRKSRS: per school / exam-grade number / grade number |
| Batch submission | Program call | SXM684JQ job (immediate or scheduled) on the MENU16 queue |
| Summary listing / Detail listing | Output artifacts | SXM684RP / SXM684R2 spooled reports |

---

## 12. Database Analysis

### 12.1 Receipt Header (SPMPYHL7)
Sequential read positioned at *HIVAL (the date-positioned SETGT is disabled);
filtered by date range, school selection and refund sign. No writes.

### 12.2 Receipt Detail (SPMPYD)
Positioned read per kept header; exam lines filtered by grade master and exam
selection. No writes.

### 12.3 School Table (TBLSTR)
Chain by school number (panel validation, print names); sequential full-file
read (batch "all authorised" expansion). No writes.

### 12.4 User Profile (MENUPRF)
Chained once by user ID in the panel and once in the batch job. No writes.

### 12.5 Exam Master (SGMEXML1)
Chained by exam code (panel validation); sequential full-file read (batch "all
exams" expansion). No writes.

### 12.6 Grade Master (SGMGRD) / 12.7 Exam (SGMEXM)
Chained per detail line (grade existence, description, exam number; exam
account-reference check). No writes.

### 12.8 Student Master (SSTMSX) / 12.9 Payment Master (SPMPAY)
Chained per staged line for the payer name (student, or account holder). No
writes.

### 12.10 Receipt Log (SPMPYHL3)
Chained per staged line (when the log number is non-zero) for the receipt date.
No writes.

### 12.11 School Selection Work File (WRKDLC) / 12.12 Exam Selection Work File (WRKDPT)
Written by the panel (single selections) and the batch job ("all" expansions)
via temporary member overrides; chained by the batch job for the keep/skip
decisions. Members deleted after the run.

### 12.13 Detail Stage Work File (WRKSRY)
Append in RTRREC; read sequentially in RTRSUM and PRTDET. Temporary member.

### 12.14 Summary Stage Work File (WRKSRS)
Append/update in RTRSUM; read sequentially in PRTSUM. Temporary member.

### 12.15 System Control (MENUCTL)
Chained once for the centre title. No writes.

### 12.16 Summary Listing (SXM684RP) / 12.17 Detail Listing (SXM684R2)
Only output files (spooled reports). ERD diagram: see section 9A.5.

---

## 13. Data Flow

Screen reports / school / exam / period / dates / schedule -> TBLSTR chain +
SGM527 (school validation) -> SGMEXML1 chain (exam validation) -> SGM525/
DAT506/DAT507 (period and dates) -> DAT505/IDATE/DATCHG (schedule) -> F7 ->
WRKDLC + WRKDPT member writes (or the 'N' flags) -> CLP: MENU16 option 8228
(job queue) -> SBMJOB SXM684JQ (immediate or SCDDATE/SCDTIME) -> batch: OVRDBF
the four members -> (flag 'N') TBLSTR sequential + SGM527 -> WRKDLC expansion;
SGMEXML1 sequential -> WRKDPT expansion -> SPMPYHL7 sequential scan -> WRKDLC
chain (keep/skip) + refund test + date-range test -> SPMPYD positioned read ->
SGMGRD chain + WRKDPT chain (line keep/skip) -> amount computation -> WRKSRY
write -> (summary) WRKSRS aggregation + SXM684RP print (header/sub-total/detail/
grand total) -> (detail) SSTMSX/SPMPAY payer resolution + SPMPYHL3 date +
SXM684R2 print -> DLTOVR + ZAPMBR x4; CLP: MSGJOBQ status message.

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection screen
Program id 'SXM683' (row 1, white), centre title from MENUCTL (row 1, reverse),
Date (row 1, yellow, DD/MM/YYYY word, underline) and Time (row 2, yellow
highlight), TITLE (row 2, reverse, from the screen title "Exam Fee Collection
By Exam Code"), "Receipt School:" (row 4) with the 3-digit blankable school
number (flag 21; under indicator 22 non-displayable and protected -- the
multi-school state) and the 40-character pink school name/label (underlined in
multi mode), "Exam Code....:" (row 6) with the 8-character blankable exam code
(flag 23; under indicator 24 non-displayable and protected) and the 40-character
yellow exam name/label, "Exam Period..:" (row 8) with the 6-digit blankable
period (flag 29, edit word YYYY/MM) and the "(YYYY/MM)" hint, "AND/OR" (row 10
col 2), "Receipt Date.:" (row 10) with the 8-digit blankable date from (flag
25) and "To" + the 8-digit blankable date to (flag 26), the report lines (rows
13-14) "1. Details By Receipt Sch,Exam Grade,Candidate#" (WREP1, flag 27) and
"2. Summary By Receipt Sch,Exam Grade" (WREP2, flag 28), "Schedule Run Date.:"
(row 18) with the 8-digit blankable date (flag 41, DD/MM/YYYY word) and
"(DD/MM/YYYY)", "Schedule Run Time.:" (row 19) with the 6-digit blankable time
(flag 42, HH:MM:SS word) and "(HH:MM:SS)", CTLSCR (row 22). Red error line at
row 21. Command help (row 23, green): "Cmd 01 = Return", "Cmd 03 = Multi Exam",
"Cmd 07 = Accept Selections"; (row 24): "Cmd 02 = Multi School". Field flags:
21 school, 23 exam, 27/28 reports, 25/26 dates, 29 period, 41/42 schedule
(reverse video, protected on error).

---

## 15. Reports

| Report | Printer file | Produced by | Content |
|---|---|---|---|
| Examination Receipt Summary Listing | SXM684RP (staged) | SXM684 batch job (staged, via SXM684JQ) | Per page: header (program, centre title, date, user, title, time, page, school). Column labels. Per aggregate row: exam grade code, exam-grade number, grade description, account reference, item amount, GST amount, total amount. "School Sub-Total.......:" per school. Final "Grand Total............:". |
| Exam Payment Details By Exam Grade | SXM684R2 (staged) | SXM684 batch job (staged, via SXM684JQ) | Per page: header (program, centre title, date, user, title, time, page, school). Column labels. Per staged line: receipt date, year-month, item/GST/total/refund amounts, sequence, exam-grade number, exam grade code, grade description, payer number, payer type, payer name, receipt number. "School Sub-Total :" per school. Final "Grand Total :". |

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mode | Purpose | Availability |
|---|---|---|---|---|
| SXM683CL | MBRGET | CALL | Temporary member name | Available (staged _SUBPROGRAMS) |
| SXM683CL | ADDMBR | CALL x2 | Add member to WRKDLC and WRKDPT | Available (staged _SUBPROGRAMS) |
| SXM683CL | SXM683 | CALL | Panel (all selection parameters by reference) | Available (staged, same folder) |
| SXM683CL | ZAPMBR | CALL x2 (on cancel) | Delete both members | Available (staged _SUBPROGRAMS) |
| SXM683CL | MENU16 | CALL | Read option 8228 -> job queue | Not found |
| SXM683CL | SXM684JQ | SBMJOB (batch, optional schedule) | Report run (flags, dates, flags, period, member) | Available (staged, same folder) |
| SXM683CL | MSGJOBQ | CALL | Job status message | Available (staged _SUBPROGRAMS) |
| SXM683 | SST632 | CALL (Cmd02) | Multi-school selection | Available (staged _SUBPROGRAMS) |
| SXM683 | SXM566 | CALL (Cmd03) | Multi-exam-code selection | Not found |
| SXM683 | SGM527 | CALL | User school authorisation check | Available (staged _SUBPROGRAMS) |
| SXM683 | SGM525 | CALL | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT506 | CALL | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT507 | CALL | Date conversion (DMY/YMD) | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT505 | CALL | Century resolution for the run date | Available (staged _SUBPROGRAMS) |
| SXM683 | IDATE | CALL | Calendar-date validation for the run date | Available (staged _SUBPROGRAMS) |
| SXM683 | DATCHG | CALL | Run date conversion (SYS to YMD) | Available (staged _SUBPROGRAMS) |
| SXM683 | DATE10 | CALL | System date with century | Available (staged _SUBPROGRAMS) |
| SXM683 | DATGET | CALL | System date | Available (staged _SUBPROGRAMS) |
| SXM684JQ | MENU16 | CALL | Read option 9325 (result unused) | Not found |
| SXM684JQ | ADDMBR | CALL x2 | Add the shared member to WRKSRY and WRKSRS | Available (staged _SUBPROGRAMS) |
| SXM684JQ | SXM684 | CALL | Batch report (flags, dates, period) | Available (staged, same folder) |
| SXM684JQ | ZAPMBR | CALL x4 | Delete all four members | Available (staged _SUBPROGRAMS) |
| SXM684 | SGM527 | CALL (per school) | Authorised-school expansion | Available (staged _SUBPROGRAMS) |
| SXM684 | DATE10 | CALL | Screen date with century (header) | Available (staged _SUBPROGRAMS) |
| SXM684 | DAT507 | CALL | Report date conversions | Available (staged _SUBPROGRAMS) |

### 16.2 Display and Printer Files

| File | Used by | Formats / device |
|---|---|---|
| SXM683FM (referenced as SXM683FMCF) | SXM683 | SCRN1 |
| SXM684RP | SXM684 | HHDR / HHDR3 / HDETL1 / HSUBTOT / HPGTOT, SCS 132 columns |
| SXM684R2 | SXM684 | DHDR / DHDR3 / DDETL1 / DSUBTOT / DPGTOT, SCS 180 columns at 12 CPI |

---

## 17. Error Handling

Panel errors are on-screen messages from the 24-row table (several rows
unreachable -- see section 23) shown on the row-21 error line; the field
indicators (21, 23, 25, 26, 27, 28, 29, 41, 42) flag the offending field. The
year-range validator (DAT506) supplies its own error text. The CLP performs no
error messaging of its own (the MSGJOBQ call surfaces the submitted job's
status). The batch job has no error messages: missing authorisation rows simply
exclude schools, unqualifying receipts/lines are skipped silently, and a
missing user profile row zeroes the authorisation key (excluding all schools in
the "all authorised" expansion).

---

## 18. Security

**Notable:** unlike S511-S513, SXM683CL performs no program-level authority
check (no SGM580, no GETUSR) -- the same gap as module S514. SXM683 and SXM684
perform no check of their own. The batch job runs under the submitting user
profile, and the module's school scope is bounded by that user's authorised
school list (MENUPRF/MENUSR via SGM527), both for the keyed school on the screen
and for the "all authorised schools" expansion in the batch job. Whether the
calling menu enforces authorization for this entry is Unable to determine from
source code (menus are not staged).

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Menu / calling program] --> SXM683CL[SXM683CL CLP]
    SXM683CL --> MBRGET[MBRGET]
    SXM683CL --> ADDMBR[ADDMBR x2]
    SXM683CL --> SXM683[SXM683 panel]
    SXM683CL --> ZAPMBR[ZAPMBR x2, cancel path]
    SXM683CL --> MENU16[MENU16 option 8228, Not found]
    SXM683CL --> MSGJOBQ[MSGJOBQ job message]
    SXM683CL -->|SBMJOB batch, optional schedule| SXM684JQ[SXM684JQ job CLP]
    SXM683 --> SST632[SST632 multi school]
    SXM683 --> SXM566[SXM566 multi exam code, Not found]
    SXM683 --> SGM527A[SGM527 school authorisation]
    SXM683 --> D1[SGM525, DAT505, DAT506, DAT507, IDATE, DATCHG, DATE10, DATGET]
    SXM684JQ --> MENU16B[MENU16 option 9325, result unused, Not found]
    SXM684JQ --> ADDMBRB[ADDMBR x2]
    SXM684JQ --> SXM684[SXM684 batch report]
    SXM684JQ --> ZAPMBRB[ZAPMBR x4]
    SXM684 --> SGM527B[SGM527 authorised-school expansion]
    SXM684 --> D2[DATE10, DAT507]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (not staged) | Entry point |
| 1 | SXM683CL | CLP wrapper (staging, submission, scheduling, message) |
| 2 | SXM683 | Panel (primary) |
| 2 | SXM684JQ | Job CLP (submitted job) |
| 3 | SST632 | Multi-school selection (Available) |
| 3 | SXM566 | Multi-exam-code selection (Not found) |
| 3 | SXM684 | Batch report (both listings) |
| 3 | MBRGET/ADDMBR/ZAPMBR/MSGJOBQ/SGM527/SGM525/DAT505/DAT506/DAT507/IDATE/DATCHG/DATE10/DATGET | Utilities (Available) |
| 3 | MENU16 | Option/job queue (Not found) |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    DSPF[SXM683FM display file] --> RPG[SXM683 panel]
    CLP[SXM683CL] --> RPG
    CLP --> W1[MBRGET, ADDMBR x2, ZAPMBR x2]
    CLP --> OPT[MENU16 option 8228, Not found]
    CLP --> MSG[MSGJOBQ]
    CLP -->|SBMJOB| JCLP[SXM684JQ]
    RPG --> STR[(TBLSTR)]
    RPG --> UPR[(MENUPRF)]
    RPG --> EXM[(SGMEXML1)]
    RPG --> W1A[(WRKDLC temp member)]
    RPG --> W1B[(WRKDPT temp member)]
    RPG --> S632[SST632 multi school]
    RPG --> S66[SXM566, Not found]
    RPG --> AUTH[SGM527]
    JCLP --> OPT2[MENU16 option 9325, unused, Not found]
    JCLP --> W2[ADDMBR x2, ZAPMBR x4]
    JCLP --> BPRG[SXM684 batch report]
    JCLP --> W1A
    JCLP --> W1B
    BPRG --> H7[(SPMPYHL7)]
    BPRG --> HD[(SPMPYD)]
    BPRG --> GRD[(SGMGRD)]
    BPRG --> EX2[(SGMEXM)]
    BPRG --> STU[(SSTMSX)]
    BPRG --> PAY[(SPMPAY)]
    BPRG --> LOG[(SPMPYHL3)]
    BPRG --> STR
    BPRG --> EXM
    BPRG --> W3[(WRKSRY temp member)]
    BPRG --> W4[(WRKSRS temp member)]
    BPRG --> P1[(SXM684RP summary)]
    BPRG --> P2[(SXM684R2 detail)]
```

---

## 21. Logical Architecture

Presentation (SXM683FM) / control (SXM683CL staging + submission + optional
scheduling; SXM683 selection and validation) / batch output (SXM684JQ ->
SXM684 -> SXM684RP + SXM684R2) / integration (SST632 staged; SXM566 and MENU16
not staged) / shared services (MBRGET, ADDMBR, ZAPMBR, MSGJOBQ, SGM527, SGM525,
DAT505, DAT506, DAT507, IDATE, DATCHG, DATE10, DATGET, MENUCTL) / data (four
temporary work-file writes, all else read-only). Classic OPM panel with
fire-and-forget batch report on an option-selected job queue, extended with
optional scheduling (SCDDATE/SCDTIME) and two independent spooled listings fed
from per-run staging members.

---

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | 9A.5 / 12.17 |

---

## 23. Technical Observations

### 23.1 Code Complexity
SXM683.RPG is 622 lines (single-screen panel with heavy validation and two
work-file writes); SXM683CL.CLP is 92 lines; SXM684JQ.CLP is 62 lines;
SXM684.RPG is 562 lines (two-level receipt traversal, staging, aggregation and
two reports). The heaviest logic is the RTRREC traversal and the PRTDET
per-line resolution (payer, date, totals).

### 23.2 Notable Patterns
- One MBRGET member name is shared across four work files; the interactive job
  creates two members and the batch job creates the other two, re-ADDMBRs the
  first two (with SHARE(*YES) overrides) and deletes all four.
- The "all authorised schools" expansion happens in the batch job, so the batch
  job's own user profile determines the authorised set when a scheduled run
  executes later.
- The SXM684 entry PLIST deliberately swaps the first two parameters (REP2 then
  REP1) so the screen's Details checkbox drives PRTDET and the Summary checkbox
  drives PRTSUM.
- The summary and detail reports both read the WRKSRY stage independently after
  a single staging pass, so both can run in one batch run.
- Page headers are indicator-driven (first page and school change only), not
  line-count-driven.

### 23.3 Missing Documentation
- SXM566 and MENU16 are absent from the source mirror; their behaviour is
  Unable to determine from source code.
- All database and work file .pf definitions are not staged; keys inferred from
  usage.
- The display file is referenced by the RPG as SXM683FMCF while the staged DDS
  is SXM683FM.DSPF; treated here as the same file (name variant in staging).
  Confirmed identical content: Unable to determine from source code.

### 23.4 Commented-out / removed code
- SXM683.RPG: the SXM505 single-exam-name lookup is commented out (24/06/2016);
  the exam-period "or date range" conditions (old AND WFRDT/WTODT = 0) are
  commented out, making the period mandatory; the "date from/to must not be
  blank" and "both dates together" rules (errors 16, 18, 24) are commented out
  (01/12/2017).
- SXM683.RPG error table rows 7, 9, 12, 13, 14, 15, 21 are defined but never
  assigned (row 9 "Exam period must be <= system month." and the course-base
  rows 12-15 are leftovers of the original design).
- SXM683.RPG: WRKDPT is declared input-only (F-spec "IF E K") although WRTDTA
  executes WRITER WRKDPT; how this compiles and runs: Unable to determine from
  source code.
- SXM683CL.CLP: a GOTO INTERACT line is commented out (an interactive-mode
  branch removed); a DLTOVR FILE(*ALL) line sits between the SCREEN1 GOTO and
  the END label and is never reached (dead code); the SBMJOB command specifies
  no JOB() name while MSGJOBQ references 'SXM684JQ' -- the runtime job name
  (default derivation) and whether the status message always resolves: Unable
  to determine from source code.
- SXM684JQ.CLP: the MENU16 lookup of option 9325 stores a job queue in &RUNQ
  that is never used (leftover); ADDMBR is re-issued for the WRKDLC/WRKDPT
  members that already exist (the staged ADDMBR behaviour for an existing
  member: Unable to determine from source code).
- SXM684.RPG: indicators 11/12 are always off (SETOF 1112 with the setting code
  commented out), disabling the "From/To" and "For Exam Period" header lines in
  both printers and the date-positioned SETGT on SPMPYHL7 (the scan always
  starts at *HIVAL and filters row-by-row); the line-year-month-vs-exam-period
  filter is commented out (24/06/2016), so the screen's exam period does not
  filter detail lines.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mark |
|---|---|
| SPMPYHL7 | Not found (layout); accessed by SXM684 (sequential) |
| SPMPYD | Not found (layout); accessed by SXM684 (positioned) |
| SPMPYHL3 | Not found (layout); accessed by SXM684 (chain by log number) |
| TBLSTR | Not found (layout); accessed by SXM683 and SXM684 |
| MENUPRF | Not found (layout); accessed by SXM683 and SXM684 |
| SGMEXML1 | Not found (layout); accessed by SXM683 (chain) and SXM684 (sequential, as SGMEXM) |
| SGMGRD | Not found (layout); accessed by SXM684 (chain by grade number) |
| SGMEXM | Not found (layout); opened as SGMEXML1 renamed, accessed by SXM684 (chain by exam number) |
| SSTMSX | Not found (layout); accessed by SXM684 (chain by student number) |
| SPMPAY | Not found (layout); accessed by SXM684 (chain by account number) |
| WRKDLC | Not found (layout); written by SXM683 and SXM684 (temp member), read by SXM684 |
| WRKDPT | Not found (layout); written by SXM683 and SXM684 (temp member), read by SXM684 |
| WRKSRY | Not found (layout); written and read by SXM684 (temp member) |
| WRKSRS | Not found (layout); written and read by SXM684 (temp member) |
| MENUCTL | Available (CTLSRC) |

### A.2 Programs

| Program | Mark |
|---|---|
| SXM683 | Available (staged, primary) |
| SXM683CL | Available (staged, same folder) |
| SXM684 | Available (staged, same folder) |
| SXM684JQ | Available (staged, same folder) |
| MBRGET | Available (staged _SUBPROGRAMS) |
| ADDMBR | Available (staged _SUBPROGRAMS) |
| ZAPMBR | Available (staged _SUBPROGRAMS) |
| MSGJOBQ | Available (staged _SUBPROGRAMS) |
| SST632 | Available (staged _SUBPROGRAMS, with its display file) |
| SGM527 | Available (staged _SUBPROGRAMS) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT505 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (staged _SUBPROGRAMS) |
| IDATE | Available (staged _SUBPROGRAMS) |
| DATCHG | Available (staged _SUBPROGRAMS) |
| DATE10 | Available (staged _SUBPROGRAMS) |
| DATGET | Available (staged _SUBPROGRAMS) |
| MENU16 | Not found |
| SXM566 | Not found |
| SXM505 | Not found (referenced only in commented-out code) |

### A.3 Display Files

| File | Mark |
|---|---|
| SXM683FM (referenced as SXM683FMCF) | Available (staged) |

### A.4 Printer Files

| File | Mark |
|---|---|
| SXM684RP | Available (staged, same folder -- SCS 132-column summary) |
| SXM684R2 | Available (staged, same folder -- SCS 180-column detail) |

### A.5 Summary

All primary, CLP, job-CLP, batch and printer sources are staged. Two called
programs (MENU16, SXM566) are Not found in staging (SXM505 appears only in
commented-out code); all shared utilities used at runtime are Available. All
database .pf definitions are Not found in staging (behaviour documented from
RPG usage only).

---

## Appendix B: Source Code Listing

| File | Lines (approx) | Staged Path |
|---|---|---|
| SXM683.RPG | 622 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683.RPG |
| SXM683CL.CLP | 92 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683CL.CLP |
| SXM683FM.DSPF | 136 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683FM.DSPF |
| SXM684.RPG | 562 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684.RPG |
| SXM684JQ.CLP | 62 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684JQ.CLP |
| SXM684RP.PRTF | 216 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684RP.PRTF |
| SXM684R2.PRTF | 277 | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684R2.PRTF |

Full text of every member is in the staged source folder above.

---

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS from staged source (S511-S515 batch instructions) |
| 2.0 | December 2026 | Business View v2 formatting; ERD embedded in section 9A |

---

## Appendix D: Program Call Matrix

### SXM683CL.CLP

| CALL/SBMJOB target | Purpose | Where staged |
|---|---|---|
| MBRGET | Temporary member name | 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg -- Available |
| ADDMBR | Add member to WRKDLC and WRKDPT | 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp -- Available |
| SXM683 | Panel program (all parameters by reference) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM683.RPG -- Available (staged, same folder) |
| ZAPMBR | Delete both members on cancel | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp -- Available |
| MENU16 | Read option 8228 (batch job queue) | Not found |
| SXM684JQ (SBMJOB) | Batch report run, immediate or scheduled | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684JQ.CLP -- Available (staged, same folder) |
| MSGJOBQ | Job status message | 01_SOURCE_FILE\_SUBPROGRAMS\MSGJOBQ -- Available |

### SXM683.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SST632 | Multi-school selection (Cmd02) | 01_SOURCE_FILE\_SUBPROGRAMS\SST632.rpg -- Available |
| SXM566 | Multi-exam-code selection (Cmd03) | Not found |
| SGM527 | User school authorisation check | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg -- Available |
| SGM525 | Date format validation | 01_SOURCE_FILE\_SUBPROGRAMS\SGM525.rpg -- Available |
| DAT505 | Century resolution (run date) | 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg -- Available |
| DAT506 | Year-range check | 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg -- Available |
| DAT507 | Date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |
| IDATE | Calendar-date check (run date) | 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg -- Available |
| DATCHG | Run date conversion | 01_SOURCE_FILE\_SUBPROGRAMS\DATCHG.rpg -- Available |
| DATE10 | System date with century | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg -- Available |
| DATGET | System date | 01_SOURCE_FILE\_SUBPROGRAMS\DATGET.clp -- Available |

### SXM684JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | Read option 9325 (result unused) | Not found |
| ADDMBR | Add the shared member to WRKSRY and WRKSRS | 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp -- Available |
| SXM684 | Batch report (flags, dates, period) | 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\SXM684.RPG -- Available (staged, same folder) |
| ZAPMBR | Delete all four members | 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp -- Available |

### SXM684.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM527 | Authorised-school expansion (per school) | 01_SOURCE_FILE\_SUBPROGRAMS\SGM527.rpg -- Available |
| DATE10 | Screen date with century (header) | 01_SOURCE_FILE\_SUBPROGRAMS\DATE10.rpg -- Available |
| DAT507 | Report date conversions | 01_SOURCE_FILE\_SUBPROGRAMS\DAT507.rpg -- Available |

---

*End of SXM683 Complete Functional Specification -- Business View v2.0, module S515.*
