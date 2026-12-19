# HG Grade Exam Result Notice Letter
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **HG Grade Exam Result Notice Letter** module
(module S511, primary program SXM599, CLP wrapper SXM599CL). It is written in plain
business language for functional readers; program identifiers appear only where they are
the evidence source. Every rule is traceable to the staged source files listed in
Appendix B of the Functional Specification.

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

The HG Grade Exam Result Notice Letter module lets a school administration user print
examination result notification letters for the Yamaha Higher Grade (HG) exams, so that
candidates are notified to collect their exam results (with the exam rules enclosed).

The user searches for or keys an examination code. Only examinations whose category in
the exam candidate/application register is 'HG' may be processed. The user then keys an
exam period (YYYYMM); the screen lists, as subfile lines, every printable exam batch
(batch number, school name, exam date, and the count of confirmed candidates) belonging
to that examination and period. The user marks lines 'X' (batch print) or 'I' (individual
candidate view/print) and, for each marked line, keys a collection From/To date pair in
the line itself. On Accept, every 'X' line is handed to the batch submission program
SXM605CL with its batch number and collection dates; the first 'I' line is handed to the
individual print program SXM606 and the screen is redisplayed. Two alternate entry
commands print directly by candidate number (SXM592) or by school (SXM593).

## 2. How to Access This Module

- Menu name: **HG Grade Exam Result Notice Letter** (module S511).
- The CLP wrapper SXM599CL runs the standard school-user authority check (SGM580, user
  type 'SCH', minimum level 1, program reference 'SXM599') and exits immediately if the
  user is not authorised.
- Screen title line: "Print Examination Results Notification" (screen SXM599).
- Operator keys (footer help text): Cmd01 = Return, Cmd03 = Srch Exam, Cmd07 = Accept;
  selection marks: "Select with an 'X'", "View Detail = 'I'". Cmd04 (print by candidate
  number) and Cmd05 (print by school) are active in the program code but carry no footer
  help text on the screen.

## 3. User Stories

Short list (full text in `SXM599-User-Stories.md`):

1. US-001 -- Search for an examination code and see its name
2. US-002 -- List the printable batches for an exam and period with candidate counts
3. US-003 -- Mark batches for printing, including Select All
4. US-004 -- Key and validate per-batch collection dates
5. US-005 -- Submit batch printing for all 'X' marked batches
6. US-006 -- View/print the notice for an individual candidate
7. US-007 -- Use the alternate print entries (by candidate number, by school)

## 4. Business Rules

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
converted to a first-day-of-period date and checked by the date-format validator (SGM525)
-- failure gives "Exam Period not valid, please check !"-- then by the year-range
validator (DAT506), which returns its own error text.
Source: SXM599.RPG lines 196-234 (PERIOD IFEQ *ZERO, CALL SGM525, CALL DAT506).

### BR-006: The batch list is built from the exam schedule header file for the entered exam and period only
Positioning at the exam number in the exam schedule header file (SXMSDHL2), the program
reads forward, page by page. A row is listed only if its status is 'C' (confirmed) and
the year-month of its schedule date equals the entered exam period. Each listed line
shows the batch number, the exam date (converted to day-month-year), the school short
name resolved from the school master (TBLSTR) by the row's store number -- blank when no
school row is found -- and the candidate count (BR-007).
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
If the subfile contains no 'X' or 'I' marks, Accept simply redisplay the screen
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

## 5. Process Flow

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

## 6. Validation Rules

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

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Schedule Header (batch register) | SXMSDHL2 | Read (positioned read by exam number) -- source of the batch subfile |
| Exam Schedule Detail | SXMSDD | Read (positioned read by batch number) -- candidate counting |
| Exam Candidate / Application Register | SXMECA | Read (chain by exam number) -- category and registration check |
| Exam Master | SGMEXML1 | Read (chain by exam code) -- exam name and number |
| School Master | TBLSTR | Read (chain by store number) -- school short name |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer text |
| Notice letters / print jobs | (SXM605CL, SXM606, SXM592, SXM593 -- not staged) | Produced by the called print programs |

Field-level layouts of the database files are not staged; fields above are provable
from RPG usage only. See Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM599CL | SGM580 | School-user authority check ('SCH', min level 1, PRGNM SXM599) | Available (staged _SUBPROGRAMS) |
| SXM599 | DATE10 | System date with century | Available (staged _SUBPROGRAMS) |
| SXM599 | DAT507 | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM599 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM599 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM599 | SST510 | Date range validation (OPTIONS file) | Available (staged _SUBPROGRAMS) |
| SXM599 | SXM505 | Exam code search sub-program (Cmd03) | Not found |
| SXM599 | SXM592 | Print by candidate number (Cmd04) | Not found |
| SXM599 | SXM593 | Print by school (Cmd05) | Not found |
| SXM599 | SXM605CL | Batch print submission per 'X' line (batch, From, To) | Not found |
| SXM599 | SXM606 | Individual candidate print per 'I' line (batch, From, To) | Not found |

### Database Files Used

Read-only access to SXMSDHL2, SXMSDD, SXMECA, SGMEXML1, TBLSTR, MENUCTL. No file is
written by SXM599 itself; print output is produced by the called (not-staged) print
programs.

## 9. Security and Authorization

The CLP wrapper SXM599CL performs the standard school-user authority check:
RTVUSRPRF to obtain the user, then CALL SGM580 with user type 'SCH', minimum level 1,
program reference 'SXM599', and an end-of-program cancel if the returned code is not
'OK'. SXM599 itself performs no further check. The behaviour of SXM592, SXM593, SXM605CL
and SXM606 (whether they re-check authority or submit batch jobs) is unable to determine
from source code because those programs are not staged.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Exam Code must not be blanks ! | Exam code blank at validation point |
| 2 | Exam Code does not exist, please check ! | No exam master row for the code |
| 3 | Exam Period must not be blank ! | Period zero |
| 4 | Exam Period not valid, please check ! | SGM525 format check fails |
| 8 | You have not select any item to print ! | No candidate-register row for the exam |
| 9 | Please key in 'X' to SELECT ! | A subfile mark is neither blank, 'X' nor 'I' |
| 11 | Printing is only allowed for Yamaha Higher Grade Exam ! | Exam category is not 'HG' |
| 12 | Payment From Date cannot be blank ! | From date zero on a marked line |
| 13 | Payment To Date cannot be blank ! | To date zero on a marked line |
| 14 | Invalid Date keyed in ! | SGM525 fails on From or To date |
| 15 | Payment From Date must be earlier than To Date ! | From date later than To date |
| (SST510) | Text supplied by the date-range validator | From or To date outside accepted range |
| (DAT506) | Text supplied by the year-range validator | Period/From/To year outside accepted range |
| 5, 6, 7, 10 | Defined in the error table but never assigned in the current code | n/a -- see Technical Observations of the FS |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Print programs not staged | SXM605CL, SXM606, SXM592, SXM593 and SXM505 are called but their sources are not in staging; their full behaviour (job submission, spool layout, individual candidate selection) is: Unable to determine from source code. |
| File layouts not staged | SXMSDHL2, SXMSDD, SXMECA, SGMEXML1 file definitions are not in staging; fields above are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| "No records" message unreachable | Error 6 "No Records available for select, please check !" is defined but the no-rows indicator branch (N51) simply redisplays the screen without setting it. |
| Error 5, 7, 10 unreachable | "Please key in X=SELECT and I=VIEW Detail only !", "Reporting Time must not be blanks !" and "Reporting Time must not be longer than 60 minutes !" are defined but never assigned in the current code. |
| No on-screen confirmation | After SXM605CL calls, the program ends with no confirmation message; whether the batch jobs printed is not reported back to the user (print programs not staged). |
| Category list hard-coded | The printable exam category ('HG') is a hard-coded table in the program; adding a category requires a program change. |

## 12. Considerations for Modernisation

- The exam-category restriction is hard-coded (GRD table, second element already
  commented out); move it to configuration or the exam master.
- SXM505/SXM592/SXM593/SXM605CL/SXM606 are all absent from the source mirror; their
  logic should be recovered or rebuilt before any migration.
- Per-line date entry on a 12-row subfile is error-prone; a single collection-period
  prompt with per-line override would reduce validation traffic.
- Surface job-completion status to the user instead of fire-and-forget submission.

---

*End of SXM599 Business Rules Wiki -- Business View v2.0, module S511.*
*Sources: 01_SOURCE_FILE\SXM599_HG_Grade_Exam_Result_Notice_Letter\ (SXM599.RPG, SXM599CL.CLP, SXM599FM.DSPF).*
