# Prt Licencee Cert Collection List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Prt Licencee Cert Collection List**
module (module S513, panel program SFC734, CLP wrapper SFC734CL, batch print program
SFC735). It is written in plain business language for functional readers; program
identifiers appear only where they are the evidence source. Every rule is traceable
to the staged source files listed in Appendix B of the Functional Specification.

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

The Prt Licencee Cert Collection List module produces, for a licencee (franchise)
school, a printable collection listing of examination candidates for whom
certificates may be collected. The user selects a licencee store number, an exam
period (YYYYMM) and an examination code on a single screen (no subfile). The program
validates all three selections and additionally verifies that at least one confirmed
candidate batch exists for that store and period -- and that at least one of them has
been marked confirmed (results updated) -- before accepting.

On Accept (Cmd07), the CLP wrapper submits the batch print program SFC735 as a
separate batch job on a job queue selected through the system option table (option
8228 via MENU16), then displays a status message for that job (MSGJOBQ). The batch
job prints a 132-column line report titled "Examination Certificate Collection
Listing": one line per qualifying candidate with sequence number, candidate name,
grade name, teacher number, teacher name and a blank signature line, plus a report
footer.

The candidate name is resolved from the student master for Yamaha-type candidates
(type '1') or from the candidate file otherwise; the teacher name is resolved from
the Yamaha teacher file (teacher type '0') or the centre teacher master otherwise,
in each case assembled by the shared name-assembly utility (SST508).

## 2. How to Access This Module

- Menu name: **Prt Licencee Cert Collection List** (module S513; screen title "Print
  Licencee Exam Collection Listing").
- The CLP wrapper SFC734CL runs the standard school-user authority check (SGM580,
  user type 'SCH', minimum level 1, program reference 'SFC734') and exits immediately
  if the user is not authorised.
- Operator keys (footer/help text): Cmd01 = Return, Cmd02 = Srch Licencee Store,
  Cmd03 = Srch Exam Code, Cmd07 = Accept.

## 3. User Stories

Short list (full text in `SFC734-User-Stories.md`):

1. US-001 -- Select the licencee store, exam period and examination code
2. US-002 -- Have selections validated against the store, candidate and exam masters
3. US-003 -- Submit the collection listing as a batch print job
4. US-004 -- Receive the printed listing with candidate, grade, teacher and signature fields
5. US-005 -- Be told plainly when nothing can be printed yet

## 4. Business Rules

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
(YYYYMM) is turned into a first-day-of-period date and validated by the date-format
utility SGM525 -- failure gives "Invalid date keyed in !".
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

## 5. Process Flow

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

## 6. Validation Rules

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

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Licencee Store Master | SFCMST | Read (chain by store number) -- store description and existence check |
| Exam Application Batch | SXMEAPL2 | Read (position by store + period) -- candidate rows, status, result, grade, period, application number, candidate number and type, teacher number and type |
| Exam Master | SGMEXML1 | Read (chain by exam code) -- exam number and name |
| Grade Master | SGMGRD | Read (chain by grade number) -- grade name and its exam number (SFC735 only) |
| Student Master | STMST | Read (chain by candidate number, type '1') -- name fields (SFC735 only) |
| Candidate | SXMCAN | Read (chain by candidate number, other types) -- name fields (SFC735 only) |
| Yamaha Teacher | SXMTCH | Read (chain by teacher number, type '0') -- name fields (SFC735 only) |
| Centre Teacher Master | TCMST | Read (chain by teacher number, other types) -- name fields (SFC735 only) |
| System Control | MENUCTL | Read (chain key 1) -- report centre title |
| Collection Listing printer | SFC735RP | Companion printer file (SCS 132-column) |

Field-level layouts of the database files are not staged; fields above are provable
from RPG usage only. See Known Gaps.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SFC734CL | SGM580 | School-user authority check ('SCH', min level 1, PRGNM SFC734) | Available (staged _SUBPROGRAMS) |
| SFC734CL | SFC734 | Panel with 5 parameters (initial number, store, period, exam number, key) | Available (staged, same folder) |
| SFC734CL | MENU16 | Read system option 8228 to obtain the batch job queue name | Not found |
| SFC734CL | SFC735 | Batch print program (submitted via SBMJOB with store, period, exam number) | Available (staged, same folder) |
| SFC734CL | MSGJOBQ | Show status message for the submitted job | Available (staged _SUBPROGRAMS) |
| SFC734 | DAT508 | System date with century | Available (staged _SUBPROGRAMS) |
| SFC734 | DAT507 | Date format conversion (YMD/DMY) | Available (staged _SUBPROGRAMS) |
| SFC734 | SFC599 | Licencee store search (Cmd02, returns store number) | Not found |
| SFC734 | SXM505 | Exam code search (Cmd03, returns exam code) | Not found |
| SFC734 | SGM525 | Date format validation | Available (staged _SUBPROGRAMS) |
| SFC735 | DATE10 | System date with century (report header) | Available (staged _SUBPROGRAMS) |
| SFC735 | SST508 | Name assembly from first/middle/last parts (candidate and teacher names) | Available (staged _SUBPROGRAMS) |
| SFC735 | *XM695 | Result translation -- commented out, no longer called (15/11/2021 change) | Not found (and not called) |

### Database Files Used

Read-only access to SFCMST, SXMEAPL2, SGMEXML1 (panel) and SFCMST, SXMEAPL2,
SGMGRD, STMST, SXMCAN, SXMTCH, TCMST (batch job). MENUCTL is read by both. No file
is written; the only output is the SFC735RP spooled report from the batch job.

## 9. Security and Authorization

The CLP wrapper SFC734CL performs the standard school-user authority check:
RTVUSRPRF to obtain the user, then CALL SGM580 with user type 'SCH', minimum level
1, program reference 'SFC734', and an end-of-program cancel if the returned code is
not 'OK'. SFC734 and SFC735 perform no further check; the batch job SFC735 runs under
the submitting user (job name SFC735). Whether MENU16 (job queue selection)
restricts queue choice is unable to determine from source code because MENU16 is not
staged.

## 10. Error Messages

| Error # | Text | Trigger |
|---|---|---|
| 1 | Store / School must not be blank ! | Store number zero at validation |
| 2 | Store / School not exist, please check ! | No licencee store master row for the number |
| 3 | You are not authorised to access this school. | Defined in the table but never assigned in the current code -- see Technical Observations of the FS |
| 4 | Exam Period must not be blank ! | Period zero |
| 5 | No candidate found for this PERIOD ! | No SXMEAPL2 rows at store + period |
| 6 | Invalid date keyed in ! | SGM525 rejects the first-day-of-period date |
| 7 | Result not being updated yet, collection list not available! | Rows exist but none with status 'C' |
| 8 | Examination Code must not be blank ! | Exam code blank at validation |
| 9 | Examination Code not found, please check ! | No exam master row for the code |
| (SFC735 row 1) | 36 underscores | Not an error -- stored in the SFC735 table row 1 as the signature line |

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| Job queue selection opaque | MENU16 and option 8228 are not staged; how the batch job queue is chosen: Unable to determine from source code. |
| Store/exam search programs not staged | SFC599 (Cmd02) and SXM505 (Cmd03) are called but not in staging; their screen behaviour: Unable to determine from source code. |
| File layouts not staged | SFCMST, SXMEAPL2, SGMEXML1, SGMGRD, STMST, SXMCAN, SXMTCH, TCMST file definitions are not in staging; fields above are provable from RPG usage only. |
| Unreachable authorization message | Error 3 "You are not authorised to access this school." is defined but never assigned; there is no per-school authorization check in SFC734 beyond the SGM580 user-type/level check. |
| Certificate number computed but unprinted | The 10-character certificate number (year + application) is built per candidate but the current PRTF layout prints no certificate number column. |
| Dead 'F' result blanking | The WXRFRS = 'F' branch that would blank certificate number and signature line can never execute because the *XM695 call is commented out and WXRFRS is always blank. |
| Grade-match rule not explained in comments | SFC735 skips candidates whose grade row's exam number differs from the selected exam; the business reason is not commented: Unable to determine from source code. |

## 12. Considerations for Modernisation

- Move the collection listing to on-demand printing with a preview instead of a
  fire-and-forget batch job, and surface job status inline.
- Document the meaning of the candidate type and teacher type codes ('0'/'1') and the
  grade/exam-number match rule.
- Remove the dead error 3 entry, the dead WXRFRS branch and the computed-but-unprinted
  certificate number, or restore them deliberately.
- Replace SST508-style name assembly with stored full-name fields where possible.

---

*End of SFC734 Business Rules Wiki -- Business View v2.0, module S513.*
*Sources: 01_SOURCE_FILE\SFC734_Prt_Licencee_Cert_Collection_List\ (SFC734.RPG, SFC734CL.CLP, SFC734FM.DSPF, SFC735.RPG, SFC735RP.PRTF).*
