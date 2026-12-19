# Examination Fee Table Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Examination Fee Table Listing**
module (module S514, panel program SXM568, CLP wrapper SXM568CL, batch report
program SXM512, job-queue CLP SXM512JQ). It is written in plain business language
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

The Examination Fee Table Listing module prints a listing of the examination fee
table. The user selects, on a single screen: an exam code (or all exams), a fee
status (for example active or inactive, resolved from the system's fee-status
table), and an exam fee creation date (or blank for all).

On Accept, the CLP wrapper passes the selections through a temporary work file
member (created and overridden for the run), submits the batch report program
SXM512 as job SXM512JQ on the job queue selected via system option 8228 (MENU16),
and shows a job status message (MSGJOBQ). The batch job walks every exam in the
exam master, keeps the exams present in the selection work file, and for each kept
exam walks its grades and fee records. Fee records are filtered by creation date
(when given) and by status: 'A' (active) keeps fee records whose end date has not
yet passed; 'I' (inactive) keeps those whose end date has passed. Each printed line
shows the grade, the exam/facility/misc/exam-paper amounts, the GST flag, the
total amount (with GST applied where the flag is 'N' or blank), the GST rate, the
exam period, the exam start/end/updated dates and the record status. Amounts are
computed with the GST rate looked up by the shared GST utility (GETGST) using the
GST code from the options table (option 7503) and the GST date rules from the
system date table (INVDAT).

## 2. How to Access This Module

- Menu name: **Examination Fee Table Listing** (module S514; screen title "Print
  Examination Fee Listing").
- The CLP wrapper SXM568CL performs **no program-level authority check** (no SGM580
  or GETUSR call); access is governed by the calling menu only. See Security section.
- Operator keys (footer help text): Cmd01 = Return, Cmd02 = Multi Exam Code,
  Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SXM568-User-Stories.md`):

1. US-001 -- Select exam code (single or multi), fee status and creation date
2. US-002 -- Have the selections validated
3. US-003 -- Submit the fee table listing as a batch print job
4. US-004 -- Receive the fee listing with amounts, GST and dates
5. US-005 -- Get GST applied correctly per fee record flag

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Code (single mode) | Must exist in the exam master | "Examination code does not exist, please check." (error 1), redisplay |
| V-02 | Fee Status | Must be a valid entry of the SZSTSF table ("?" resolves the default first) | "Record status is not valid." (error 2), redisplay |
| V-03 | Creation Date | Must be a valid DDMMYYYY calendar date (SGM525) | "Exam fee creation date must be in DDMMYYYY format." (error 4), redisplay |
| V-04 | Creation Date | Year inside accepted range (DAT506) | Validator's own error text, redisplay |
| V-05 | Creation Date | Must not be later than the system date | "Exam fee creation date must be <= system date." (error 5), redisplay |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Master | SGMEXML1 | Read (panel chain; batch sequential) -- exam code, number, name; full-file loop for "all exams" |
| Selection Work File | WRKDPT | Written by the panel (one record per selected exam, via temporary member override); read by the batch job (chain by exam number) |
| Grade Register (per exam) | SGMGRDL2 | Read (position by exam number) -- grade number, name, description |
| Fee Table (per grade) | SGMEXF | Read (position by grade number) -- creation date, exam date, end date, updated date, exam/facility/misc/examiner/exam-paper amounts, GST flag, record status, exam period |
| Options | OPTIONS | Read (chain 7503) -- GST code |
| System Date Table | INVDAT | Read (chain 1) -- GST effective date and century |
| System Control | MENUCTL | Read (chain key 1) -- centre title |
| Fee Listing printer | SXM512RP | Companion printer file (SCS 132-column) |

Field-level layouts of the database files are not staged; fields above are provable
from RPG usage only. See Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM568CL | MBRGET | Obtain temporary member name | Available (staged _SUBPROGRAMS) |
| SXM568CL | ADDMBR | Add member to WRKDPT | Available (staged _SUBPROGRAMS) |
| SXM568CL | SXM568 | Panel with status, date, cancel-code parameters | Available (staged, same folder) |
| SXM568CL | ZAPMBR | Delete the temporary member on cancel | Available (staged _SUBPROGRAMS) |
| SXM568CL | MENU16 | Read system option 8228 -> batch job queue name | Not found |
| SXM568CL | SXM512JQ | Batch job (submitted via SBMJOB with status, date, member) | Available (staged, same folder) |
| SXM568CL | MSGJOBQ | Status message for job SXM512JQ | Available (staged _SUBPROGRAMS) |
| SXM568 | SXM566 | Multi-exam selection (Cmd02) | Not found |
| SXM568 | TBLF03 | Table lookup (SZSTSF default value) | Available (staged _SUBPROGRAMS) |
| SXM568 | TBLF04 | Table verification (SZSTSF value and description) | Available (staged _SUBPROGRAMS) |
| SXM568 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT507 | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM568 | DAT508 | System date with century | Available (staged _SUBPROGRAMS) |
| SXM512JQ | SXM512 | Batch report (status, creation date) | Available (staged, same folder) |
| SXM512JQ | ZAPMBR | Delete the temporary member after the run | Available (staged _SUBPROGRAMS) |
| SXM512 | DAT507 | Date format conversion (report dates) | Available (staged _SUBPROGRAMS) |
| SXM512 | DAT508 | System date with century | Available (staged _SUBPROGRAMS) |
| SXM512 | GETGST | GST rate lookup (code, century, date) | Available (staged _SUBPROGRAMS) |

### Database Files Used

Panel: MENUCTL (read), SGMEXML1 (read), WRKDPT (update/append via temporary
member). Batch: MENUCTL, OPTIONS, INVDAT, SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT
(read). The only permanent writes are to the temporary WRKDPT member, which is
deleted after the run.

## 9. Security and Authorization

Unlike the other modules in this batch, the CLP wrapper SXM568CL performs **no
program-level authority check**: there is no SGM580, GETUSR or similar call. The
screen and the batch job are therefore reachable by any user who can reach the
menu entry. SXM568 and SXM512 perform no check of their own. Whether the calling
menu enforces authorization for this entry is unable to determine from source code
(menus are not staged).

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Examination code does not exist, please check. | Single mode; no exam master row for the code |
| 2 | Record status is not valid. | Status (after "?" default resolution) not in the SZSTSF table |
| 3 | Exam fee creation date is not valid. | Defined in the table but never assigned in the current code -- see Technical Observations of the FS |
| 4 | Exam fee creation date must be in DDMMYYYY format. | SGM525 rejects the keyed date |
| 5 | Exam fee creation date must be <= system date. | Keyed date later than the system date |
| (DAT506) | Text supplied by the year-range validator | Creation date year outside accepted range |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| No CLP authority check | SXM568CL has no SGM580/GETUSR call; authorization (if any) must come from the menu: Unable to determine from source code. |
| Multi-exam selection opaque | SXM566 (Cmd02) is not staged; how the multi selection is recorded into WRKDPT: Unable to determine from source code. |
| Job queue selection opaque | MENU16 and option 8228 are not staged; how the job queue is chosen: Unable to determine from source code. |
| File layouts not staged | SGMEXML1, SGMGRDL2, SGMEXF, WRKDPT, OPTIONS, INVDAT file definitions are not in staging; fields above are provable from RPG usage only. |
| Fee status codes not enumerated in source | The valid SZSTSF statuses (beyond the 'A'/'I' handling in SXM512) come from a table not staged; the full code list and the "?" default: Unable to determine from source code. |
| Examiner fee hidden but charged | The examiner fee is no longer displayed but is still added to the printed total (display removed 25/02/2016); a reader of the report cannot see its contribution. |
| Unused work-file override | SXM512JQ overrides WRKDLB to the temporary member as well, but SXM512 does not open WRKDLB -- a leftover from an earlier design. |
| Unreachable date error | Error 3 "Exam fee creation date is not valid." is defined but never assigned. |
| No repeating page header | SXM512 writes the header only once (first page); long listings continue without a page header (see FS Technical Observations). |

## 12. Considerations for Modernisation

- Add a standard SGM580 authority check to the CLP for consistency with the other
  exam modules.
- Surface the examiner fee as a separate column or explain its inclusion in the
  total on the report.
- Repeat the report header on every page.
- Move the work-file selection mechanism to a query parameter or temp table with a
  defined lifecycle; remove the unused WRKDLB override and the dead error 3 entry.
- Enumerate the fee status codes in documentation or a lookup view.

---

*End of SXM568 Business Rules Wiki -- Business View v2.0, module S514.*
*Sources: 01_SOURCE_FILE\SXM568_Examination_Fee_Table_Listing\ (SXM568.RPG, SXM568CL.CLP, SXM568FM.DSPF, SXM512.RPG, SXM512JQ.CLP, SXM512RP.PRTF).*
