# Exam Payment By Sch/Period/Grade
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Exam Payment By Sch/Period/Grade**
module (module S515, panel program SXM683, CLP wrapper SXM683CL, batch report
program SXM684, job-queue CLP SXM684JQ). It is written in plain business language
for functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of
the Functional Specification.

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

The Exam Payment By Sch/Period/Grade module reports on examination fee payments
held in the receipt files. On one screen the user selects: one or more reports
(1. Details By Receipt Sch, Exam Grade, Candidate#; 2. Summary By Receipt Sch,
Exam Grade), a receipt school (single, multi via Cmd02, or blank for all
authorised schools), an exam code (single, multi via Cmd03, or blank for all),
a mandatory exam period in YYYY/MM, an optional receipt date range, and an
optional scheduled run date and time.

On Accept, the CLP wrapper stages the selection in two temporary work file
members (one for schools, one for exams), obtains the job queue from option 8228
(MENU16), submits SXM684JQ as a batch job -- immediately, or at the scheduled
date and time when given -- and shows a job status message (MSGJOBQ). The batch
job first expands "all" selections: every school authorised for the running user
(SGM527 per school) is added to the school member, and every exam in the exam
master is added to the exam member. It then scans the receipt header file in
terminal-plus-receipt-number order, keeping receipts whose school is selected,
that are not refund receipts, and (when both dates are given) fall inside the
receipt date range. For each kept receipt, the exam-type detail lines whose grade
exists in the grade master and whose exam is in the exam selection are staged
with computed amounts (item = amount minus refunds; GST = GST minus refund GST;
refund = refund amount plus refund GST; each multiplied by quantity).

Report 2 (summary) aggregates the staged lines per school, exam-grade number and
grade number and prints, per school block: exam grade code, grade number, grade
description, the account reference (zero when the exam is found in the exam
master, blank otherwise), item/GST/total amounts, a school sub-total and a final
grand total (printer SXM684RP, SCS 132 columns). Report 1 (details) prints each
staged line with sequence, exam grade code/number/description, payer number,
payer type (student or account holder) and payer name, receipt number, receipt
date (from the receipt log header when a log number exists, otherwise the first
day of the receipt year-month), year-month, item/GST/total and refund amounts,
plus school sub-totals and a grand total (printer SXM684R2, SCS 180 columns at
12 CPI, set by OVRPRTF). Both reports print a header with the program, centre
title, date, user, title, time, page and the current school; the header repeats
only at the first page of each school block.

## 2. How to Access This Module

- Menu name: **Exam Payment By Sch/Period/Grade** (module S515; screen title
  "Exam Fee Collection By Exam Code").
- The CLP wrapper SXM683CL performs **no program-level authority check** (no
  SGM580 or GETUSR call); access is governed by the calling menu only. School
  scope is additionally limited by the user's authorised school list. See
  Security section.
- Operator keys (footer help text): Cmd01 = Return, Cmd02 = Multi School,
  Cmd03 = Multi Exam, Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SXM683-User-Stories.md`):

1. US-001 -- Select reports, school, exam code, exam period and receipt dates
2. US-002 -- Have the selections validated
3. US-003 -- Submit the reports as an immediate or scheduled batch job
4. US-004 -- Receive the summary listing with per-school subtotals
5. US-005 -- Receive the detail listing with payer and receipt information

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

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

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| School Table | TBLSTR | Read (panel chain by school number; batch sequential for "all authorised") -- school number, name, short name |
| User Profile | MENUPRF | Read (chain by user ID) -- user ID, authorisation key |
| Exam Master | SGMEXML1 | Read (panel chain by exam code; batch sequential for "all") -- exam code, number, name |
| Grade Master | SGMGRD | Read (batch chain by grade number) -- grade number, exam number, grade name, description |
| Exam | SGMEXM | Read (batch chain by exam number) -- account-reference check |
| Receipt Header | SPMPYHL7 | Read (batch sequential in terminal + receipt number order) -- header date, school, amount, status, check number, log, source |
| Receipt Detail | SPMPYD | Read (batch positioned by terminal + receipt number) -- type, year-month, grade number, quantity, amounts, refunds |
| Student Master | SSTMSX | Read (batch chain by student number) -- student name |
| Payment Master (account holder) | SPMPAY | Read (batch chain by account number) -- holder name parts |
| Receipt Log | SPMPYHL3 | Read (batch chain by log number) -- header date |
| School Selection Work File | WRKDLC | Written by the panel and the batch job (temporary member); read by the batch job |
| Exam Selection Work File | WRKDPT | Written by the panel and the batch job (temporary member); read by the batch job |
| Detail Stage Work File | WRKSRY | Written and read by the batch job (temporary member) -- staged receipt lines |
| Summary Stage Work File | WRKSRS | Written and read by the batch job (temporary member) -- per-school/grade aggregates |
| Summary Listing printer | SXM684RP | Companion printer file (SCS 132-column) |
| Detail Listing printer | SXM684R2 | Companion printer file (SCS 180-column, 12 CPI) |

Field-level layouts of the database files are not staged; fields above are
provable from RPG usage only. See Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM683CL | MBRGET | Obtain temporary member name | Available (staged _SUBPROGRAMS) |
| SXM683CL | ADDMBR | Add member to WRKDLC and WRKDPT | Available (staged _SUBPROGRAMS) |
| SXM683CL | SXM683 | Panel with report flags, dates, exam period, flags, schedule and cancel-code parameters | Available (staged, same folder) |
| SXM683CL | ZAPMBR | Delete both members on cancel | Available (staged _SUBPROGRAMS) |
| SXM683CL | MENU16 | Read system option 8228 -> batch job queue name | Not found |
| SXM683CL | SXM684JQ | Batch job (submitted via SBMJOB, optionally scheduled) | Available (staged, same folder) |
| SXM683CL | MSGJOBQ | Status message for job SXM684JQ | Available (staged _SUBPROGRAMS) |
| SXM683 | SST632 | Multi-school selection (Cmd02) | Available (staged _SUBPROGRAMS) |
| SXM683 | SXM566 | Multi-exam-code selection (Cmd03) | Not found |
| SXM683 | SGM527 | User school authorisation check | Available (staged _SUBPROGRAMS) |
| SXM683 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT507 | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM683 | DAT505 | Century resolution for the run date | Available (staged _SUBPROGRAMS) |
| SXM683 | IDATE | Calendar-date validation for the run date | Available (staged _SUBPROGRAMS) |
| SXM683 | DATCHG | Run date format conversion (SYS to YMD) | Available (staged _SUBPROGRAMS) |
| SXM683 | DATE10 | System date with century | Available (staged _SUBPROGRAMS) |
| SXM683 | DATGET | System date (screen date source) | Available (staged _SUBPROGRAMS) |
| SXM684JQ | MENU16 | Read option 9325 (result stored but never used -- see BR-025/observations) | Not found |
| SXM684JQ | ADDMBR | Add the shared member to WRKSRY and WRKSRS | Available (staged _SUBPROGRAMS) |
| SXM684JQ | SXM684 | Batch report (flags, dates, exam period) | Available (staged, same folder) |
| SXM684JQ | ZAPMBR | Delete all four members after the run | Available (staged _SUBPROGRAMS) |
| SXM684 | SGM527 | Authorised-school expansion (per school) | Available (staged _SUBPROGRAMS) |
| SXM684 | DATE10 | System date with century (header) | Available (staged _SUBPROGRAMS) |
| SXM684 | DAT507 | Report date conversions | Available (staged _SUBPROGRAMS) |

### Database Files Used

Panel: MENUCTL (read), MENUPRF (read), TBLSTR (read), SGMEXML1 (read), WRKDLC
(update via temporary member), WRKDPT (write via temporary member -- note the
F-spec declares it input-only, see Technical Observations of the FS). Batch:
MENUCTL, MENUPRF, TBLSTR, SGMEXML1, SGMGRD, SGMEXM, SPMPYHL7, SPMPYD, SSTMSX,
SPMPAY, SPMPYHL3 (read); WRKDLC, WRKDPT (read after expansion), WRKSRY, WRKSRS
(update/append, temporary members). The only writes are to the four temporary
members, all deleted after the run.

## 9. Security and Authorization

Unlike S511-S513, the CLP wrapper SXM683CL performs **no program-level
authority check**: there is no SGM580, GETUSR or similar call (same gap as
module S514). The screen and the batch job are therefore reachable by any user
who can reach the menu entry. However, the module is scoped by school
authorisation: the user's authorised schools come from the user profile
(MENUPRF/MENUSR) and are enforced both on the screen (single school, SGM527)
and in the batch job (the "all authorised schools" expansion uses SGM527 per
school). Whether the calling menu enforces authorization for this entry is
unable to determine from source code (menus are not staged).

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | School selected does not exist. | Single mode; no school table row for the keyed school |
| 2 | Examination code does not exist, please check. | Single mode; no exam master row for the code |
| 3 | Invalid Run at Date entered. | Run time given without date; or date fails IDATE |
| 4 | Run at Date cannot be before Current Date. | Run date earlier than the system date |
| 5 | Run at Time can only be 0 if the Run at Date is blank. | Run date given with a blank run time |
| 6 | Invalid Run at Time entered. | Time outside 00:00:00-23:59:59, bad minutes/seconds, or today with a past time |
| 8 | Exam period must be YYYYMM format. | SGM525 rejects the period-as-date |
| 10 | At least one report must be selected. | Both report checkboxes unselected |
| 11 | You are not authorised to access this school. | SGM527 rejects the user/school pair |
| 17 | Date from must be in DDMMYYYY format. | SGM525 rejects the receipt date from |
| 19 | Date to must be in DDMMYYYY format. | SGM525 rejects the receipt date to |
| 20 | Date from must be <= date to. | Date to earlier than date from (when either is given) |
| 22 | Date to must be <= system date. | Receipt date to later than the system date |
| 23 | Please enter either exam period or exam date range. | Exam period blank (since 24/06/2016 this fires whenever the period is blank) |
| (DAT506) | Text supplied by the year-range validator | Exam period, receipt dates or run date outside the accepted year range |
| Dead | 7, 9, 12, 13, 14, 15, 16, 18, 21, 24 | Defined in the table but never assigned in the current code -- see Technical Observations of the FS |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| No CLP authority check | SXM683CL has no SGM580/GETUSR call; authorization (if any) must come from the menu: Unable to determine from source code. School scope is still limited by the user's authorised-school list. |
| Multi-exam selection opaque | SXM566 (Cmd03) is not staged; how a multi exam selection is recorded into WRKDPT: Unable to determine from source code. |
| Job queue selection opaque | MENU16 and option 8228 are not staged; how the job queue is chosen: Unable to determine from source code. |
| Exam period does not filter lines | Since 24/06/2016 the exam period only appears in the (disabled) report header; the actual line filter is the exam selection. A reader of the screen may expect the period to limit the data: Unable to determine from source code whether that is the intended behaviour. |
| Receipt date for non-status-3 receipts | Lines whose receipt does not meet the status '3' / zero check / zero log rule carry a zero year-month and print a receipt date of 01/00/0000. |
| Job name vs status message | The SBMJOB command does not name the job; MSGJOBQ references 'SXM684JQ'. Whether the status message always finds the job: Unable to determine from source code. |
| File layouts not staged | All database .pf definitions (TBLSTR, MENUPRF, SGMEXML1, SGMGRD, SGMEXM, SPMPYHL7, SPMPYD, SSTMSX, SPMPAY, SPMPYHL3, work files) are not in staging; fields above are provable from RPG usage only. |
| WRKDPT write with input-only F-spec | The panel writes WRKDPT records although its F-spec declares the file input-only; how this compiles/runs: Unable to determine from source code. |
| Repeated ADDMBR of existing members | The job CLP re-ADDMBRs WRKDLC/WRKDPT members that the interactive job already created; the staged ADDMBR behaviour for existing members: Unable to determine from source code. |
| No line-count page header | Long school blocks continue across printed pages without a repeated header (indicator-driven only). |
| Dead error rows and code | Errors 7, 9, 12-16, 18, 21, 24 are defined but unreachable; the "From/To/For Exam Period" header lines are disabled; a DLTOVR in the CLP is never reached. |

## 12. Considerations for Modernisation

- Add a standard SGM580 authority check to the CLP for consistency with the other
  exam modules.
- Re-evaluate the exam period rule: either filter detail lines by the period as
  the screen implies, or remove/renumber the period field and its error text.
- Name the batch job on SBMJOB so MSGJOBQ can reliably report its status; remove
  the unused option 9325 lookup and the dead DLTOVR.
- Restore a repeating page header (line-count based) for long school blocks.
- Re-enable or remove the "From/To/For Exam Period" header lines.
- Fix the zero year-month receipt-date case for receipts that do not meet the
  status rule, or document it.
- Correct the WRKDPT F-spec access or move the write to the job side.
- Clean up the dead error table rows (7, 9, 12-16, 18, 21, 24).

---

*End of SXM683 Business Rules Wiki -- Business View v2.0, module S515.*
*Sources: 01_SOURCE_FILE\SXM683_Exam_Payment_By_Sch_Period_Grade\ (SXM683.RPG, SXM683CL.CLP, SXM683FM.DSPF, SXM684.RPG, SXM684JQ.CLP, SXM684RP.PRTF, SXM684R2.PRTF).*
