# Exam Certificates Printing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Exam Certificates Printing** module
(module S512, primary program SXM590, CLP wrapper SXM590CL). It is written in plain
business language for functional readers; program identifiers appear only where they
are the evidence source. Every rule is traceable to the staged source files listed in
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

The Exam Certificates Printing module lets a school administration user print
examination certificates. The user searches for or keys an examination code and an exam
period (YYYYMM); the screen lists, as subfile lines, every printable exam batch for
that exam and period (batch number, school name, exam date, and the count of passed
candidates). Unlike the result-notice module (S511), there is no exam-category
restriction: any examination that has printable batches is processed.

The user marks lines 'X' (print certificates for the whole batch) or 'I' (view/print
detail for the batch). On Accept, the first 'I' line is handed to the individual
program SXM591 with the batch number, exam period, exam code, school name and passed
candidate count; when no 'I' line is present, every 'X' line is handed to the batch
certificate submission program SXM616CL (batch number only), and the program ends.
Alternate commands print directly by candidate number (SXM592) or by school (SXM593).
The certificate page itself is an image overlay: the staged printer definitions
(SXM590IP overlay, SXM590RP AFPDS line printer) define a positioned layout carrying
the candidate name, grade description, result text and the result date.

## 2. How to Access This Module

- Menu name: **Exam Certificates Printing** (module S512).
- The CLP wrapper SXM590CL runs the standard school-user authority check (SGM580, user
  type 'SCH', minimum level 1, program reference 'SXM590') and exits immediately if the
  user is not authorised.
- Screen title line: "Examination Certificates Printing" (screen SXM590).
- Operator keys (footer help text): Cmd01 = Return, Cmd03 = Srch Exam, Cmd04 = Prt By
  Can#, Cmd05 = Prt By Sch, Cmd06 = Select All, Cmd07 = Accept; selection marks:
  "Select with an 'X'", "View Detail = 'I'".

## 3. User Stories

Short list (full text in `SXM590-User-Stories.md`):

1. US-001 -- Search for an examination code and see its name
2. US-002 -- List the printable batches for an exam and period with passed-candidate counts
3. US-003 -- Mark batches for printing, including Select All
4. US-004 -- Submit batch certificate printing for all 'X' marked batches
5. US-005 -- View/print certificate detail for a single batch
6. US-006 -- Use the alternate print entries (by candidate number, by school)

## 4. Business Rules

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
and does not restrict the exam category; any exam with master data and printable
batches proceeds.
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
menu). Accept with no marks at all simply redisplay the screen.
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

## 5. Process Flow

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
    E --> G[Load subfile batches for exam and period]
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

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | Exam Code | Must not be blank | "Exam Code must not be blanks !" (error 1), redisplay |
| V-02 | Exam Code | Must exist in the exam master | "Exam Code does not exist, please check !" (error 2), redisplay |
| V-03 | Exam Period | Must not be blank | "Exam Period must not be blank !" (error 3), period flagged, redisplay |
| V-04 | Exam Period | Valid calendar first-day date (SGM525) | "Exam Period not valid, please check !" (error 4), redisplay |
| V-05 | Exam Period | Year inside accepted range (DAT506) | Validator's own error text, redisplay |
| V-06 | Selection marks | Only blank, 'X' or 'I' | "Please key in X=SELECT and I=VIEW Detail only !" (error 5), offending line flagged, redisplay |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Schedule Header (batch register) | SXMSDHL2 | Read (positioned read by exam number) -- source of the batch subfile |
| Exam Schedule Detail | SXMSDD | Read (positioned read by batch number) -- candidate-level rows |
| Exam Application | SXMEAP | Read (chain by application number) -- result-status filter for the passed-candidate count |
| Exam Master | SGMEXML1 | Read (chain by exam code) -- exam name and number |
| School Master | TBLSTR | Read (chain by store number) -- school short name |
| System Control | MENUCTL | Read (chain key 1) -- screen header/footer text |
| Certificate printer definitions | SXM590IP (overlay), SXM590RP (AFPDS line) | Companion printer files staged; written by the not-staged print programs |

Field-level layouts of the database files are not staged; fields above are provable
from RPG usage only. See Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM590CL | SGM580 | School-user authority check ('SCH', min level 1, PRGNM SXM590) | Available (staged _SUBPROGRAMS) |
| SXM590 | DATE10 | System date with century | Available (staged _SUBPROGRAMS) |
| SXM590 | DAT507 | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SXM590 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SXM590 | DAT506 | Year-range validation | Available (staged _SUBPROGRAMS) |
| SXM590 | SXM505 | Exam code search sub-program (Cmd03) | Not found |
| SXM590 | SXM592 | Print by candidate number (Cmd04) | Not found |
| SXM590 | SXM593 | Print by school (Cmd05) | Not found |
| SXM590 | SXM591 | Individual batch detail (batch, period, exam, school, count) | Not found |
| SXM590 | SXM616CL | Batch certificate submission (batch number) | Not found |

### Database Files Used

Read-only access to SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1, TBLSTR, MENUCTL. No file is
written by SXM590 itself; certificate printing is produced by the called (not-staged)
print programs using the staged SXM590IP/SXM590RP definitions.

## 9. Security and Authorization

The CLP wrapper SXM590CL performs the standard school-user authority check:
RTVUSRPRF to obtain the user, then CALL SGM580 with user type 'SCH', minimum level 1,
program reference 'SXM590', and an end-of-program cancel if the returned code is not
'OK'. SXM590 itself performs no further check. The behaviour of SXM591, SXM616CL,
SXM592, SXM593 and SXM505 (whether they re-check authority or submit batch jobs) is
unable to determine from source code because those programs are not staged.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Exam Code must not be blanks ! | Exam code blank at validation point |
| 2 | Exam Code does not exist, please check ! | No exam master row for the code |
| 3 | Exam Period must not be blank ! | Period zero |
| 4 | Exam Period not valid, please check ! | SGM525 format check fails |
| 5 | Please key in X=SELECT and I=VIEW Detail only ! | A subfile mark is neither blank, 'X' nor 'I' |
| (DAT506) | Text supplied by the year-range validator | Period year outside accepted range |
| 6 | No Records available for select, please check ! | Defined in the table but never assigned in the current code -- see Technical Observations of the FS |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Print programs not staged | SXM591, SXM616CL, SXM592, SXM593 and SXM505 are called but their sources are not in staging; their full behaviour (individual detail screen, batch certificate job, spool content) is: Unable to determine from source code. |
| File layouts not staged | SXMSDHL2, SXMSDD, SXMEAP, SGMEXML1 file definitions are not in staging; fields above are provable from RPG usage only. Full layouts: Unable to determine from source code. |
| "No records" message unreachable | Error 6 is defined but the no-rows indicator branch (N51) simply redisplays the screen without setting it. |
| Result-status codes opaque | The passed-candidate filter skips result statuses blank, 'F' and 'Q'; the meaning of 'F' and 'Q' is not documented in the staged source: Unable to determine from source code. |
| Page/form definition not staged | SXM590RP's CRTPRTF command references page and form definitions *LIBL/SXM590; the source form definition member is not staged. |
| No on-screen confirmation | After the SXM616CL calls the program ends with no confirmation message; whether the certificates printed is not reported back (print programs not staged). |

## 12. Considerations for Modernisation

- The 'F'/'Q' result-status filter is hard-coded; a documented enumeration or lookup
  would make the passed-candidate rule auditable.
- SXM505/SXM591/SXM592/SXM593/SXM616CL are all absent from the source mirror; their
  logic should be recovered or rebuilt before any migration.
- Replace the fixed-position image certificate layout with a data-driven template.
- Surface job-completion status to the user instead of fire-and-forget submission.

---

*End of SXM590 Business Rules Wiki -- Business View v2.0, module S512.*
*Sources: 01_SOURCE_FILE\SXM590_Exam_Certificates_Printing\ (SXM590.RPG, SXM590CL.CLP, SXM590FM.DSPF, SXM590IP.PRTF, SXM590RP.PRTF).*
