# Course Income Download By Sch/Base
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Course Income Download By Sch/Base**
module (SPM165CL / SPM165 / SPM165FM, with batch companion SPM166JQ / SPM166), module
S519. It is written for business users, auditors and analysts. All statements are traceable
to the staged source files listed in section 8. The module lets a finance user with an
email address enter a From/To month range (YYYYMM) and an optional run-at date/time, then
submits (or schedules) a batch job that extracts course income for that range and delivers
a per-school, per-base CSV file (with a message file) to a configured mail server location
via FTP.

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Course Income Download By Sch/Base produces a monthly (range) course-income download as a
CSV file, summarised by school and base. The interactive program (SPM165) is a single
screen: the user enters the Year/Month From and To (YYYYMM) and an optional run-at
date/time. The user must have an email address in the employee master (SGM670 check, error
08). On accept the controller (SPM165CL) submits batch job SPM166JQ to a configurable job
queue (option 8228). That job creates per-job members for the workfiles, opens the school
audit log with an OPNQRYF date window (centre indicator = 1, transaction date from day 01
of the From month to day 31 of the To month), clears and rebuilds the school course-income
workfile via SPM167 (not staged), re-keys it, and has SPM166 write one CSV row per school
(school name, school number, school total, and one amount column per base, up to 12 bases)
to the WORKFILE member. It then composes a message file (from SGPOST1) and the CSV
attachment (from WORKFILE) as streamfiles, and uploads both with SMLFTPC1 to the targets
configured in MENU55 options 0200 (message target) and 0214 (attachment target). SPM167 is
not staged.

Source: SPM165CL.CLP full text; SPM165.RPG header; SPM166JQ.CLP lines 56-167; SPM166.RPG
header.

## 2. How to Access This Module

- From the finance/payroll menu via SPM165CL, which calls SPM165 and -- on accept --
  resolves the job queue from option 8228 (MENU16) and submits job SPM166JQ.
- Screen 1 (SPM165FM) "Course Income Download By Sch/Base" offers: Year/Mth From and To
  (YYYYMM, 6 numeric each), Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS), the system
  date, and "Cmd 01 = Return", "Cmd 07 = Accept Selections".

Source: SPM165CL.CLP lines 27-60; SPM165FM.DSPF SCRN1; SPM165.RPG TTL line 325.

## 3. User Stories

- US-001: Choose the month range for the download
- US-002: Schedule or run the download immediately
- US-003: Receive the per-school, per-base course income as a CSV file
- US-004: Be required to have an email address
- US-005: Be limited to a 24-month range

See `SPM165-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: The controller performs no explicit authority check
SPM165CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM165CL.CLP full text (no CALL SGM580 / GETUSR; PGM body lines 27-63).

### BR-002: The user must have an email address (gate active)
At start the program initialises QDWNYN to blanks and CALLs SGM670 (email-address check).
If the user has no email address, error 08 ("You do not have email address in employee
master.") is shown before the screen and re-shown on every Enter, preventing submission.
Unlike the SPM854 module, this gate is fully active in SPM165.
Source: SPM165.RPG lines 41-47, 61-64; ERR line 8.

### BR-003: The From month is mandatory and must be a valid YYYYMM
A blank/zero From month raises error 01. The month is converted to the 1st of the month
and checked for valid format (error 02 via SGM525) and valid year range (via DAT506, which
supplies its own message text).
Source: SPM165.RPG lines 67-104.

### BR-004: The To month is mandatory and must be a valid YYYYMM
A blank/zero To month raises error 09; a malformed To month raises error 10; the year
range is checked via DAT506 (its own message text).
Source: SPM165.RPG lines 107-144.

### BR-005: The To month cannot be in the future
The To month (YYYYMM) must not be greater than the system month; a future month raises
error 03.
Source: SPM165.RPG lines 145-150; INIT lines 314-321.

### BR-006: The From month cannot be after the To month
If the From month is greater than the To month, error 11 ("Yr/Mth To must be >= Yr/Mth
From.") is raised.
Source: SPM165.RPG lines 151-156.

### BR-007: The range is limited to 24 months (with a year-wrap normalisation quirk)
The month difference is computed as the numeric difference of the YYYYMM values
(WDIFFM = To - From). If the difference is greater than 88 it is reduced by 88 (a
compensation for the year component of the YYYYMM subtraction), and if the result is still
24 or more, error 12 ("Mth different between Fr & To Mth must be <= 24 mths.") is raised.
Note the single-step reduction (only one 88 is subtracted); for multi-year spans the
effective behaviour is "Unable to determine from source code." beyond the literal logic.
Source: SPM165.RPG lines 157-166.

### BR-008: Run-at date/time rules
If both run-at date and time are zero the validations are skipped (immediate run). If the
date is blank but the time is not, error 04 is raised. The run-at date must be a valid date
(error 04) within the valid year range (DAT506 message) and must not be before the current
date (error 05). The run-at time, if present, must be 000000-235959 with minutes and
seconds each at most 59 (error 07), and if the run-at date is today the time must be in the
future (error 07). A time of zero is rejected when a date is entered (error 06).
Source: SPM165.RPG lines 168-277.

### BR-009: The job is submitted to a configurable job queue, optionally scheduled
On accept (Cmd 07) the cancel code is 'OK' and the CLP reads option 8228 from MENU16 for
the job queue. If the run-at date is set, job SPM166JQ is submitted with SCDDATE/SCDTIME
(scheduled); otherwise it runs immediately. MSGJOBQ is called with job name 'SPM166JQ ' to
notify.
Source: SPM165CL.CLP lines 38-60.

### BR-010: The batch job creates its own per-job workfile members
SPM166JQ generates a unique member (MBRGET) and adds and overrides members of SGPOST1
(message post file), WORKFILE (CSV output), WRKDLC (base list, shared) and WRKSCH (school
course-income workfile, shared). Members are deleted (ZAPMBR) and all overrides released
(DLTOVR *ALL) at the end.
Source: SPM166JQ.CLP lines 56-64, 162-167.

### BR-011: The From/To month range is applied to the school audit read
The From month is decomposed to day 01 and the To month to day 31. SCHAUD is opened via
OPNQRYF with the selection "centre indicator = 1 AND transaction date >= From (day 01) AND
transaction date <= To (day 31)", then the WRKSCH member is cleared.
Source: SPM166JQ.CLP lines 66-89.

### BR-012: The workfile is built by a companion program
SPM167 (not staged) builds the WRKSCH workfile from the range's audit records and populates
the WRKDLC base list; WRKSCH is then re-keyed on the full key (location, base, sub-base,
category, sub-category, reference, item). The exact build rules are "Unable to determine
from source code." (SPM167 not staged).
Source: SPM166JQ.CLP lines 90-96.

### BR-013: The CSV carries one row per school with up to 12 base columns
SPM166 reads the per-job WRKDLC member to obtain the base list: each non-zero entry is
chained to the course base file (SGMBSE) for the base name, and up to 12 bases (BSE01 to
BSE12) become the CSV column headings. It then reads WRKSCH in order; for each school it
accumulates the amount (transaction amount x quantity) per base (lookup on the 12-base
array), the school total is the sum of the base amounts, and one CSV row is written when
the school changes. School name/number come from the school list (TBLSTR).
Source: SPM166.RPG GETBDS lines 238-313; GETDTA lines 74-130; GETAMT lines 153-195.

### BR-014: The CSV rows are fixed 512-byte, comma-separated, quoted
The WORKFILE member is a fixed 512-byte output file. Two header rows are written first:
row 1 (ADDRC0) holds the "YMS Course Income" title, "From Month" and the From YM, "To" and
the To YM; row 2 (ADDRC1) holds "School Name", "School", "School Total" and the up-to-12
base names. Detail rows (ADDRC6 to ADDRC12, selected by the base count) hold the school
name, school number, school total and the per-base amounts, each field wrapped in double
quotes and fields separated by commas.
Source: SPM166.RPG F-spec WORKFILE O 512; O-specs lines 316-740.

### BR-015: A misc-transaction flag is set but unused in the staged writer
For each WRKSCH record, if the transaction type is 04, 24 or 44 (misc-income types)
indicator 31 (Misc.Txn) is set, otherwise cleared. No staged output logic consumes
indicator 31; its effect on the CSV is "Unable to determine from source code.".
Source: SPM166.RPG GETDTA lines 82-88.

### BR-016: The download files are composed as streamfiles
DEV567 builds the CSV attachment name (title + CSV type + member); DEV584 composes the
email (title, CSV type, member, user email, two message text parts); DEV568 builds the
message streamfile name (option 36, MSG type) and the attachment streamfile name (option
37, CSV type). CPYTOIMPF copies SGPOST1 to the message streamfile (CRLF, fixed) and
WORKFILE to the attachment streamfile (LF, PC ASCII).
Source: SPM166JQ.CLP lines 102-131.

### BR-017: Delivery targets come from menu options and the upload is via FTP
Option 0200 (MENU55) supplies the message target and option 0214 the attachment target on
the mail server. SMLFTPC1 uploads the message file and the CSV attachment to those
targets. A CPF2817 (file open error) is caught (MONMSG) and aborts the job before any mail
is sent.
Source: SPM166JQ.CLP lines 133-160.

### BR-018: The batch job cleans up its workfile members
On completion all file overrides are released (DLTOVR *ALL) and the generated members of
SGPOST1, WORKFILE, WRKDLC and WRKSCH are deleted (ZAPMBR).
Source: SPM166JQ.CLP lines 162-167.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM165CL] --> B[Call SPM165 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D{User has email address}
    D -- no --> E[Show error 8, re-prompt]
    E --> B
    D -- yes --> F[Validate From/To months and run-at date/time]
    F -- error --> G[Show error, re-highlight fields]
    G --> B
    F -- ok --> H{Cmd07 Accept}
    H -- no --> B
    H -- yes --> I[Resolve job queue option 8228]
    I --> J{Run-at date set}
    J -- yes --> K[Submit SPM166JQ scheduled]
    J -- no --> L[Submit SPM166JQ immediately]
    K --> M[MSGJOBQ notify SPM166JQ]
    L --> M
    M --> Z
    K --> N[Batch: create per-job members SGPOST1, WORKFILE, WRKDLC, WRKSCH]
    L --> N
    N --> O[OPNQRYF SCHAUD From-To window, centre = 1]
    O --> P[SPM167 build WRKSCH and WRKDLC base list]
    P --> Q[Re-key WRKSCH, SPM166 write CSV rows to WORKFILE]
    Q --> R[Build message and CSV streamfiles]
    R --> S[Read targets MENU55 0200 and 0214]
    S --> T[SMLFTPC1 upload message and attachment]
    T --> U[Release overrides, delete workfile members]
    U --> Z
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Email address | User must have an email address (SGM670) | 08 |
| Year/Mth From | Not blank / zero | 01 |
| Year/Mth From | Valid YYYYMM (format, year range) | 02 / DAT506 message |
| Year/Mth To | Not blank / zero | 09 |
| Year/Mth To | Valid YYYYMM (format, year range) | 10 / DAT506 message |
| Year/Mth To | <= system month (not in future) | 03 |
| Year/Mth To | >= Year/Mth From | 11 |
| From/To span | <= 24 months (difference normalised by subtracting 88 once) | 12 |
| Run at Date | Blank only if Run at Time also blank | 04 |
| Run at Date | Valid date (IDATE), valid year range (DAT506) | 04 / DAT506 message |
| Run at Date | Not before current date | 05 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 06 / 07 |
| Run at Time | Future if run-at date is today | 07 |

## 7. Data Entities

- **School Audit Log** (SCHAUD) -- the source of course-income transactions; read (via
  OPNQRYF) in the batch job.
- **School Course Income Workfile** (WRKSCH) -- per-job member cleared and rebuilt by
  SPM167 (not staged); re-keyed on the full key.
- **Base List Workfile** (WRKDLC) -- per-job member holding the base numbers (up to 12)
  that become the CSV column headings.
- **CSV Output File** (WORKFILE) -- fixed 512-byte per-job member written by SPM166;
  source of the CSV attachment.
- **Message Post File** (SGPOST1) -- per-job member source of the message file.
- **School List** (TBLSTR) -- school name/number for the CSV rows.
- **Course Base** (SGMBSE) -- base names for the CSV column headings.
- **User Preference** (MENUPRF) -- chained at start for the user's numeric identity.
- **Menu Control** (MENUCTL) -- read at start.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM165 | Selection program | Available (staged) |
| SGM670 | Email-address check (active) | Available (staged) |
| MENU16 | Option 8228 -> job queue | Available (CTLSRC) |
| MSGJOBQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 / DATE10 | Date conversion / validation | Available (CTLSRC) |
| SGM525 | YYYYMM format check | Not found |
| IDATE | Validate run-at date | Not found |
| MBRGET / ADDMBR / ZAPMBR | Workfile member name / add / delete | Not found |
| SPM167 | Build WRKSCH and WRKDLC base list (batch) | Not found |
| SPM166 | Write CSV rows to WORKFILE (batch) | Available (staged) |
| DEV567 | Build CSV attachment name | Available (CTLSRC) |
| DEV584 / DEV568 | Compose email parts / streamfile names | Available (CTLSRC) |
| MENU55 | Options 0200 / 0214 delivery targets | Not found |
| SMLFTPC1 | FTP message + attachment to mail server | Not found |

### Database Files Used

| File | Access |
|---|---|
| SCHAUD | Read (OPNQRYF, batch) |
| WRKSCH | Update (per-job member, cleared/rebuilt/re-keyed) |
| WRKDLC | Read (per-job member, base list) |
| WORKFILE | Update (per-job member, CSV output) |
| SGPOST1 | Read (per-job member, message source) |
| TBLSTR, SGMBSE | Read (key) |
| MENUPRF, MENUCTL | Read |

## 9. Security and Authorization

- No CLP-level auth call (no SGM580 / GETUSR) in SPM165CL; access is enforced by the
  calling menu and IBM i object authority.
- The email-address gate (SGM670 + error 08) is ACTIVE in this module (BR-002).
- The batch delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Yr/Mth From must not be blank. |
| 02 | Yr/Mth From must be in YYYYMM format. |
| 03 | Yr/Mth To must be <= system month. |
| 04 | Invalid Run at Date entered. |
| 05 | Run at Date cannot be before Current Date. |
| 06 | Run at Time can only be 0 if the Run at Date is blank. |
| 07 | Invalid Run at Time entered. |
| 08 | You do not have email address in employee master. |
| 09 | Yr/Mth To must not be blank. |
| 10 | Yr/Mth To must be in YYYYMM format. |
| 11 | Yr/Mth To must be >= Yr/Mth From. |
| 12 | Mth different between Fr & To Mth must be <= 24 mths. |

## 11. Known Gaps and Business Risks

- **Workfile builder not staged**: SPM167 is absent from staging; which schools/bases are
  populated into WRKSCH/WRKDLC (and therefore what appears in the CSV) is "Unable to
  determine from source code.".
- **24-month check quirk** (BR-007): the normalisation subtracts 88 only once; the
  behaviour for multi-year From/To spans is "Unable to determine from source code." beyond
  the literal logic.
- **Unused misc-transaction flag** (BR-015): indicator 31 is set for misc-income types but
  consumed nowhere in the staged writer.
- **Max 12 base columns**: if more than 12 bases are in the WRKDLC list, only the first 12
  are used as CSV columns; the handling of additional bases is "Unable to determine from
  source code.".
- **DSPF title is stale**: the display-file record text still reads "Event performance
  reporting selection screen".
- SGM525, IDATE, SMLFTPC1, MENU55 and the member utilities (MBRGET/ADDMBR/ZAPMBR) are not
  staged; their exact behaviour is documented only by their call parameters.

## 12. Considerations for Modernisation

- Stage and document SPM167 to complete the download's end-to-end content.
- Replace the 88-normalisation in the 24-month check with a proper month arithmetic.
- Update the stale DSPF record text to the current module name.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View wiki from staged sources (S519) |
