# CI Download By Sch/Base/Course
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **CI Download By Sch/Base/Course**
module (SPM202CL / SPM202 / SPM202FM, with batch companion SPM203JQ / SPM203), module
S520. It is written for business users, auditors and analysts. All statements are traceable
to the staged source files listed in section 8. The module lets a finance user with an
email address enter a Date From/To range (DD/MM/YYYY) and an optional run-at date/time,
then submits (or schedules) a batch job that extracts course income for that range and
delivers a per-school, per-base, per-course CSV file (with a message file) to a configured
mail server location via FTP.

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

CI Download By Sch/Base/Course produces a date-ranged course-income download as a CSV file,
summarised by school, base and course. The interactive program (SPM202) is a single
screen: the user enters the Date From and To (DD/MM/YYYY) and an optional run-at
date/time. The user must have an email address in the employee master (SGM670 check, error
10). On accept the controller (SPM202CL) submits batch job SPM203JQ to a configurable job
queue (option 8228). That job creates per-job members for the workfiles, opens the school
audit log with an OPNQRYF date window (centre indicator = 1, transaction month-year from
the From date to the To date), clears and rebuilds the school course-income workfile via
SPM857 (shared with the SPM854 module; not staged), re-keys it on (school, base,
reference, item), and has SPM203 write one CSV row per school/base/course combination
(school, school name, base, base description, course, course description, course total) to
the WORKFILE member. It then composes a message file (from SGPOST1) and the CSV
attachment (from WORKFILE) as streamfiles, and uploads both with SMLFTPC1 to the targets
configured in MENU55 options 0200 (message target) and 0214 (attachment target). SPM857 is
not staged.

Source: SPM202CL.CLP full text; SPM202.RPG header; SPM203JQ.CLP lines 55-164; SPM203.RPG
header.

## 2. How to Access This Module

- From the finance/payroll menu via SPM202CL, which calls SPM202 and -- on accept --
  resolves the job queue from option 8228 (MENU16) and submits job SPM203JQ.
- Screen 1 (SPM202FM) "Course Income Download By Sch/Course" offers: Date From and To
  (DD/MM/YYYY, 8 numeric each), Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS), the
  system date, and "Cmd 01 = Return", "Cmd 07 = Accept Selections".

Source: SPM202CL.CLP lines 27-60; SPM202FM.DSPF SCRN1; SPM202.RPG TTL line 311.

## 3. User Stories

- US-001: Choose the date range for the download
- US-002: Schedule or run the download immediately
- US-003: Receive the per-school, per-base, per-course course income as a CSV file
- US-004: Be required to have an email address

See `SPM202-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: The controller performs no explicit authority check
SPM202CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM202CL.CLP full text (no CALL SGM580 / GETUSR; PGM body lines 27-63).

### BR-002: The user must have an email address (gate active)
At start the program initialises QDWNYN to blanks and CALLs SGM670 (email-address check).
If the user has no email address, error 10 ("You do not have email address in employee
master.") is shown before the screen and re-shown on every Enter, preventing submission.
The gate is active in this module (as in SPM165; it is commented out in SPM854).
Source: SPM202.RPG lines 41-47, 61-64; ERR line 10.

### BR-003: The Date From is mandatory and must be a valid DD/MM/YYYY
A blank/zero From date raises error 01. The date is checked for valid DD/MM/YYYY format
(error 02 via SGM525) and valid year range (via DAT506, which supplies its own message
text).
Source: SPM202.RPG lines 66-100.

### BR-004: The Date To is mandatory and must be a valid DD/MM/YYYY
A blank/zero To date raises error 03; a malformed To date raises error 04; the year range
is checked via DAT506 (its own message text).
Source: SPM202.RPG lines 102-136.

### BR-005: The Date From cannot be after the Date To
If the From date is greater than the To date, error 05 ("Date from must be <= date to.")
is raised.
Source: SPM202.RPG lines 137-142.

### BR-006: The 24-month range limit is commented out
The check that the From/To month span is at most 24 months (error 11, with the 88
normalisation) is fully commented out; error 11 is defined but never raised. No span limit
and no "To <= current date" check is enforced on the download range.
Source: SPM202.RPG lines 143-152 (comment block); ERR line 11.

### BR-007: Run-at date/time rules
If both run-at date and time are zero the validations are skipped (immediate run). If the
date is blank but the time is not, error 06 is raised. The run-at date must be a valid date
(error 06) within the valid year range (DAT506 message) and must not be before the current
date (error 07). The run-at time, if present, must be 000000-235959 with minutes and
seconds each at most 59 (error 09), and if the run-at date is today the time must be in the
future (error 09). A time of zero is rejected when a date is entered (error 08).
Source: SPM202.RPG lines 154-263.

### BR-008: The job is submitted to a configurable job queue, optionally scheduled
On accept (Cmd 07) the cancel code is 'OK' and the CLP reads option 8228 from MENU16 for
the job queue. If the run-at date is set, job SPM203JQ is submitted with SCDDATE/SCDTIME
(scheduled); otherwise it runs immediately. MSGJOBQ is called with job name 'SPM203JQ ' to
notify.
Source: SPM202CL.CLP lines 38-60.

### BR-009: The batch job creates its own per-job workfile members
SPM203JQ generates a unique member (MBRGET) and adds and overrides members of SGPOST1
(message post file), WORKFILE (CSV output), WRKDLC (shared) and WRKSCH (school
course-income workfile, shared). Members are deleted (ZAPMBR) and all overrides released
(DLTOVR *ALL) at the end. Note: the WRKDLC member is created by the driver but the staged
writer (SPM203) does not open it; its role in this module is "Unable to determine from
source code.".
Source: SPM203JQ.CLP lines 55-63, 159-164; SPM203.RPG F-specs (no WRKDLC).

### BR-010: The From/To date range is applied to the school audit read
The 8-digit DDMMYYYY dates are reduced to 6-digit month-year values (the day is dropped)
for the query window. SCHAUD is opened via OPNQRYF with the selection "centre indicator =
1 AND transaction date >= From month-year AND transaction date <= To month-year", then the
WRKSCH member is cleared.
Source: SPM203JQ.CLP lines 65-86.

### BR-011: The workfile is built by a shared companion program
SPM857 (not staged; shared with the SPM854 module) builds the WRKSCH workfile from the
range's audit records; WRKSCH is then re-keyed on (location, base, reference, item). The
exact build rules are "Unable to determine from source code." (SPM857 not staged).
Source: SPM203JQ.CLP lines 87-93.

### BR-012: The CSV carries one row per school/base/course combination
SPM203 reads WRKSCH in order and accumulates the amount (transaction amount x quantity)
per (school, base, course-name) group; a row is written when the group changes (and the
final group at end of file). School name comes from the school list (TBLSTR, blank if not
found); the base description comes from the course base file (SGMBSE, chained on the base
number only).
Source: SPM203.RPG lines 51-128.

### BR-013: Course transactions show the course; misc transactions show MISC
For each record, if the transaction type is 04, 24 or 44 (misc-income types) the row's
course name is set to "MISC" and the course description is blank. Otherwise (course
transactions) the item is chained to the course unit file (SGMCCU) for the course number,
which is chained to the course category file (SGMCCT) for the course name (8 chars) and
description (40 chars); lookup misses yield blank/zero course fields.
Source: SPM203.RPG lines 51-57, 66-80.

### BR-014: The CSV rows are fixed 512-byte, comma-separated, quoted
The WORKFILE member is a fixed 512-byte output file. Two header rows are written first:
row 1 (ADDRC0) holds the "YMS Course Income" title, "From" and the From date, "To" and the
To date; row 2 (ADDRC1) holds the column headings "School", "School Name", "Base", "Base
Description", "Course", "Course Description", "Course Total". Detail rows (ADDRC2) hold
school number, school name, base number, base description, course name, course description
and the course total -- each field wrapped in double quotes and separated by commas.
Source: SPM203.RPG F-spec WORKFILE O 512; O-specs lines 166-248.

### BR-015: The download files are composed as streamfiles
DEV567 builds the CSV attachment name (title + CSV type + member); DEV584 composes the
email (title, CSV type, member, user email, two message text parts); DEV568 builds the
message streamfile name (option 36, MSG type) and the attachment streamfile name (option
37, CSV type). CPYTOIMPF copies SGPOST1 to the message streamfile (CRLF, fixed) and
WORKFILE to the attachment streamfile (LF, PC ASCII).
Source: SPM203JQ.CLP lines 99-128.

### BR-016: Delivery targets come from menu options and the upload is via FTP
Option 0200 (MENU55) supplies the message target and option 0214 the attachment target on
the mail server. SMLFTPC1 uploads the message file and the CSV attachment to those
targets. A CPF2817 (file open error) is caught (MONMSG) and aborts the job before any mail
is sent.
Source: SPM203JQ.CLP lines 130-157.

### BR-017: The batch job cleans up its workfile members
On completion all file overrides are released (DLTOVR *ALL) and the generated members of
SGPOST1, WORKFILE, WRKDLC and WRKSCH are deleted (ZAPMBR).
Source: SPM203JQ.CLP lines 159-164.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM202CL] --> B[Call SPM202 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D{User has email address}
    D -- no --> E[Show error 10, re-prompt]
    E --> B
    D -- yes --> F[Validate Date From/To and run-at date/time]
    F -- error --> G[Show error, re-highlight fields]
    G --> B
    F -- ok --> H{Cmd07 Accept}
    H -- no --> B
    H -- yes --> I[Resolve job queue option 8228]
    I --> J{Run-at date set}
    J -- yes --> K[Submit SPM203JQ scheduled]
    J -- no --> L[Submit SPM203JQ immediately]
    K --> M[MSGJOBQ notify SPM203JQ]
    L --> M
    M --> Z
    K --> N[Batch: create per-job members SGPOST1, WORKFILE, WRKDLC, WRKSCH]
    L --> N
    N --> O[OPNQRYF SCHAUD From-To window, centre = 1]
    O --> P[SPM857 build WRKSCH]
    P --> Q[Re-key WRKSCH, SPM203 write CSV rows to WORKFILE]
    Q --> R[Build message and CSV streamfiles]
    R --> S[Read targets MENU55 0200 and 0214]
    S --> T[SMLFTPC1 upload message and attachment]
    T --> U[Release overrides, delete workfile members]
    U --> Z
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Email address | User must have an email address (SGM670) | 10 |
| Date From | Not blank / zero | 01 |
| Date From | Valid DD/MM/YYYY (format, year range) | 02 / DAT506 message |
| Date To | Not blank / zero | 03 |
| Date To | Valid DD/MM/YYYY (format, year range) | 04 / DAT506 message |
| Date From | <= Date To | 05 |
| From/To span | 24-month limit -- **commented out, not enforced** | 11 (never raised) |
| Run at Date | Blank only if Run at Time also blank | 06 |
| Run at Date | Valid date (IDATE), valid year range (DAT506) | 06 / DAT506 message |
| Run at Date | Not before current date | 07 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 08 / 09 |
| Run at Time | Future if run-at date is today | 09 |

## 7. Data Entities

- **School Audit Log** (SCHAUD) -- the source of course-income transactions; read (via
  OPNQRYF) in the batch job.
- **School Course Income Workfile** (WRKSCH) -- per-job member cleared and rebuilt by
  SPM857 (not staged); re-keyed on (school, base, reference, item).
- **CSV Output File** (WORKFILE) -- fixed 512-byte per-job member written by SPM203;
  source of the CSV attachment.
- **Message Post File** (SGPOST1) -- per-job member source of the message file.
- **School List** (TBLSTR) -- school name for the CSV rows.
- **Course Base** (SGMBSE) -- base description for the CSV rows.
- **Course Unit** (SGMCCU) -- item to course number for course transactions.
- **Course Category** (SGMCCT) -- course name and description for the CSV rows.
- **User Preference** (MENUPRF) -- chained at start for the user's numeric identity.
- **Menu Control** (MENUCTL) -- read at start.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM202 | Selection program | Available (staged) |
| SGM670 | Email-address check (active) | Available (staged) |
| MENU16 | Option 8228 -> job queue | Available (CTLSRC) |
| MSGJOBQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date conversion / validation | Available (CTLSRC) |
| SGM525 | DDMMYYYY format check | Not found |
| IDATE | Validate run-at date | Not found |
| MBRGET / ADDMBR / ZAPMBR | Workfile member name / add / delete | Not found |
| SPM857 | Build WRKSCH workfile (batch, shared with SPM854) | Not found |
| SPM203 | Write CSV rows to WORKFILE (batch) | Available (staged) |
| DEV567 | Build CSV attachment name | Available (CTLSRC) |
| DEV584 / DEV568 | Compose email parts / streamfile names | Available (CTLSRC) |
| MENU55 | Options 0200 / 0214 delivery targets | Not found |
| SMLFTPC1 | FTP message + attachment to mail server | Not found |

### Database Files Used

| File | Access |
|---|---|
| SCHAUD | Read (OPNQRYF, batch) |
| WRKSCH | Update (per-job member, cleared/rebuilt/re-keyed) |
| WORKFILE | Update (per-job member, CSV output) |
| SGPOST1 | Read (per-job member, message source) |
| WRKDLC | Member created by the driver; not opened by the staged writer |
| TBLSTR, SGMBSE, SGMCCU, SGMCCT | Read (key) |
| MENUPRF, MENUCTL | Read |

## 9. Security and Authorization

- No CLP-level auth call (no SGM580 / GETUSR) in SPM202CL; access is enforced by the
  calling menu and IBM i object authority.
- The email-address gate (SGM670 + error 10) is ACTIVE in this module (BR-002).
- The batch delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Date from must not be blank. |
| 02 | Date from must be in DDMMYYYY format. |
| 03 | Date to must not be blank. |
| 04 | Date to must be in DDMMYYYY format. |
| 05 | Date from must be <= date to. |
| 06 | Invalid Run at Date entered. |
| 07 | Run at Date cannot be before Current Date. |
| 08 | Run at Time can only be 0 if the Run at Date is blank. |
| 09 | Invalid Run at Time entered. |
| 10 | You do not have email address in employee master. |
| 11 | Mth diff between Fr & To date months must be <= 24 mths. (defined; never raised -- check commented out) |

## 11. Known Gaps and Business Risks

- **Workfile builder not staged**: SPM857 (shared with the SPM854 module) is absent from
  staging; which schools/bases/courses are populated into WRKSCH (and therefore what
  appears in the CSV) is "Unable to determine from source code.".
- **Range limits disabled** (BR-006): with the 24-month check commented out and no
  "To <= current date" check, an arbitrarily large or future range is not caught before
  the job is submitted. This is a data-quality / performance risk.
- **WRKDLC member unused by the writer**: the driver creates a WRKDLC member but SPM203
  does not open it; its role is "Unable to determine from source code.".
- **Base lookup is base-level only**: SGMBSE is chained on the base number (sub-base,
  category and sub-category forced to 0); the base description shown is the base-level
  description.
- **DSPF title is stale**: the display-file record text still reads "Event performance
  reporting selection screen".
- SGM525, IDATE, SMLFTPC1, MENU55 and the member utilities (MBRGET/ADDMBR/ZAPMBR) are not
  staged; their exact behaviour is documented only by their call parameters.

## 12. Considerations for Modernisation

- Stage and document SPM857 to complete the download's end-to-end content.
- Re-enable or formally remove the 24-month span check (error 11 is dead).
- Add a "To date <= current date" guard for the download range.
- Update the stale DSPF record text to the current module name.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View wiki from staged sources (S520) |
