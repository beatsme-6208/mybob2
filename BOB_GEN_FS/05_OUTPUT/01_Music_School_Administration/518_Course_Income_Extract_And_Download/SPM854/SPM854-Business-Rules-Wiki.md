# Course Income Extract and Download
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Course Income Extract and Download**
module (SPM854CL / SPM854 / SPM854FM, with batch companion SPM855JQ), module S518. It is
written for business users, auditors and analysts. All statements are traceable to the staged
source files listed in section 8. The module lets a finance user enter an extract month
(YYYYMM) and an optional run-at date/time, then submits (or schedules) a batch job that
extracts the month's course-income data into a download file and delivers it, with a message
file, to a configured mail server location via FTP.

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

Course Income Extract and Download produces a monthly course-income extract for download to
other systems. The interactive program (SPM854) is a single-line selection screen: the user
enters the extract month (YYYYMM) and an optional run-at date/time. On accept the controller
(SPM854CL) submits batch job SPM855JQ to a configurable job queue (option 8228). That job
creates per-job members for three workfiles, opens the school audit log with an OPNQRYF
month window (centre indicator = 1, transaction day 01 to 31 of the month), clears and
rebuilds the school course-income workfile via SPM857, re-keys it, and has SPM858 write the
extract rows to the course-income extract workfile (SCGIRX). It then composes a message
file (from the post file SGPOST1) and the TXT attachment (from SCGIRX) as streamfiles, and
uploads both to the mail server with SMLFTPC1 to the targets configured in MENU55 options
0200 (message target) and 0214 (attachment target). SPM857 and SPM858 are not staged.

Source: SPM854CL.clp full text; SPM854.rpg header; SPM855JQ.clp lines 44-100.

## 2. How to Access This Module

- From the finance/payroll menu via SPM854CL, which calls SPM854 and -- on accept --
  resolves the job queue from option 8228 (MENU16) and submits job SPM855JQ.
- Screen 1 (SPM854FM) "Course Income Extract & Download" offers: Extract Month
  (YYYYMM, 6 numeric), Run at Date (DD/MM/YYYY), Run at Time (HH:MM:SS), the system date,
  and "Cmd 01 = Return", "Cmd 07 = Accept Selections".

Source: SPM854CL.clp lines 25-58; SPM854FM.dspf SCRN1; SPM854.rpg TTL line 270.

## 3. User Stories

- US-001: Choose the extract month
- US-002: Schedule or run the extract immediately
- US-003: Have the month's course income extracted and delivered as files
- US-004: Be prevented from running the extraction without a valid month

See `SPM854-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: The controller performs no explicit authority check
SPM854CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM854CL.clp full text (no CALL SGM580 / GETUSR; PGM body lines 25-59).

### BR-002: The email-address gate is disabled
The user preference record (MENUPRF) is chained at start to obtain the user's numeric
identity, and QDWNYN is initialised to blanks. The call to SGM670 (email-address check) and
its validation block are fully commented out (14 Dec 2003 change, 03124C). The monthly
IFNE 'Y' test on QDWNYN still exists but its body (error 8 display) is commented, so the
extract can run for users without an email address. Error 8 ("You do not have email address
in employee master.") is defined but never raised.
Source: SPM854.rpg lines 36-38, 42-48, 62-65; ERR line 8.

### BR-003: The extract month is mandatory and must be a valid YYYYMM
A blank/zero extract month raises error 01. The month is converted to the 1st of the month
and checked for valid DD/MM/YYYY format (error 02 via SGM525) and valid year range (via
DAT506, which supplies its own message text).
Source: SPM854.rpg lines 68-105.

### BR-004: The extract month cannot be in the future
The extract month (YYYYMM) must not be greater than the system month shown on the screen;
a future month raises error 03.
Source: SPM854.rpg lines 106-111; INIT lines 259-266.

### BR-005: Run-at date/time rules
If both run-at date and time are zero the validations are skipped (immediate run). If the
date is blank but the time is not, error 04 is raised. The run-at date must be a valid date
(error 04) within the valid year range (DAT506 message) and must not be before the current
date (error 05). The run-at time, if present, must be 000000-235959 with minutes and
seconds each at most 59 (error 07), and if the run-at date is today the time must be in the
future (error 07). A time of zero is rejected when a date is entered (error 06).
Source: SPM854.rpg lines 116-221.

### BR-006: The job is submitted to a configurable job queue, optionally scheduled
On accept (Cmd 07) the cancel code is 'OK' and the CLP reads option 8228 from MENU16 for the
job queue. If the run-at date is set, job SPM855JQ is submitted with SCDDATE/SCDTIME
(scheduled); otherwise it runs immediately. MSGJOBQ is called with job name 'SPM855JQ ' to
notify.
Source: SPM854CL.clp lines 36-57.

### BR-007: The batch job creates its own per-job workfile members
SPM855JQ generates a unique member (MBRGET) and adds and overrides members of SGPOST1
(message post file), SCGIRX (course-income extract workfile) and WRKSCH (school course-
income workfile, shared). Members are deleted (ZAPMBR) at the end.
Source: SPM855JQ.clp lines 44-50, 97-99.

### BR-008: The month window is applied to the school audit read
The extract month (YYYYMM) is decomposed into year and month; the day window is forced to
01 to 31 of that month. SCHAUD is opened via OPNQRYF with the selection "centre indicator =
1 AND transaction date >= MMDD01 AND transaction date <= MMDD31", then the WRKSCH member is
cleared.
Source: SPM855JQ.clp lines 51-62.

### BR-009: The workfile is built and the extract is written by companion programs
After the OPNQRYF, SPM857 (not staged) builds the WRKSCH workfile from the month's audit
records; WRKSCH is then re-keyed on the full key (location, base, sub-base, category,
sub-category, reference, item) and SPM858 (not staged) writes the extract rows to SCGIRX.
The school/base scope of the extract is therefore "Unable to determine from source code."
(the builder is not staged).
Source: SPM855JQ.clp lines 63-67.

### BR-010: The download files are composed as streamfiles
The message file is copied from SGPOST1 (CRLF record delimiter, fixed format) and the TXT
attachment from SCGIRX (LF, PC ASCII) using streamfile names built by DEV568 (option 36 for
the message, option 37 for the attachment, agent 3). DEV584 composes the email title
("Course Income Download"), type TXT, member, user email and the two message text parts.
Source: SPM855JQ.clp lines 68-82.

### BR-011: Delivery targets come from menu options and the upload is via FTP
Option 0200 (MENU55) supplies the message target and option 0214 the attachment target on
the mail server. SMLFTPC1 uploads the message file and the TXT attachment to those targets.
A CPF2817 (file open error) is caught (MONMSG) and aborts the job before any mail is sent.
Source: SPM855JQ.clp lines 83-95.

### BR-012: The batch job cleans up its workfile members
On completion the generated members of SGPOST1, SCGIRX and WRKSCH are deleted (ZAPMBR).
Source: SPM855JQ.clp lines 97-99.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM854CL] --> B[Call SPM854 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D[Validate extract month and run-at date/time]
    D -- error --> E[Show error, re-highlight month or run-at fields]
    E --> B
    D -- ok --> F{Cmd07 Accept}
    F -- no --> B
    F -- yes --> G[Resolve job queue option 8228]
    G --> H{Run-at date set}
    H -- yes --> I[Submit SPM855JQ scheduled]
    H -- no --> J[Submit SPM855JQ immediately]
    I --> K[MSGJOBQ notify SPM855JQ]
    J --> K
    K --> Z
    I --> L[Batch: create per-job members SGPOST1, SCGIRX, WRKSCH]
    J --> L
    L --> M[OPNQRYF SCHAUD month window, centre = 1]
    M --> N[SPM857 build WRKSCH]
    N --> O[Re-key WRKSCH, SPM858 write SCGIRX extract]
    O --> P[Build message and attachment streamfiles]
    P --> Q[Read targets MENU55 0200 and 0214]
    Q --> R[SMLFTPC1 upload message and attachment]
    R --> S[Delete workfile members]
    S --> Z
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Extract Month | Not blank / zero | 01 |
| Extract Month | Valid YYYYMM (valid day-01 date, valid year range) | 02 / DAT506 message |
| Extract Month | <= system month (not in future) | 03 |
| Run at Date | Blank only if Run at Time also blank | 04 |
| Run at Date | Valid date (IDATE), valid year range (DAT506) | 04 / DAT506 message |
| Run at Date | Not before current date | 05 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 06 / 07 |
| Run at Time | Future if run-at date is today | 07 |
| Email address | SGM670 check exists but is **commented out -- not enforced** | 08 (never raised) |

## 7. Data Entities

- **School Audit Log** (SCHAUD) -- the source of course-income transactions; read (via
  OPNQRYF) in the batch job.
- **School Course Income Workfile** (WRKSCH) -- per-job member cleared and rebuilt by
  SPM857 (not staged).
- **Course Income Extract Workfile** (SCGIRX) -- per-job member written by SPM858 (not
  staged); source of the TXT attachment.
- **Message Post File** (SGPOST1) -- per-job member source of the message file.
- **User Preference** (MENUPRF) -- chained at start for the user's numeric identity.
- **Menu Control** (MENUCTL) -- read at start.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SPM854 | Selection program | Available (staged) |
| MENU16 | Option 8228 -> job queue | Available (CTLSRC) |
| MSGJOBQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date conversion / validation | Available (CTLSRC) |
| SGM525 | DDMMYYYY format check | Not found |
| IDATE | Validate run-at date | Not found |
| SGM670 | Email-address check -- **call commented out** | Available (staged) |
| MBRGET / ADDMBR / ZAPMBR | Workfile member name / add / delete | Not found |
| SPM857 | Build WRKSCH workfile (batch) | Not found |
| SPM858 | Write SCGIRX extract rows (batch) | Not found |
| DEV584 / DEV568 | Compose email parts / streamfile names | Available (CTLSRC) |
| MENU55 | Options 0200 / 0214 delivery targets | Not found |
| SMLFTPC1 | FTP message + attachment to mail server | Not found |

### Database Files Used

| File | Access |
|---|---|
| SCHAUD | Read (OPNQRYF, batch) |
| WRKSCH | Update (per-job member, cleared/rebuilt/re-keyed) |
| SCGIRX | Update (per-job member, extract rows) |
| SGPOST1 | Read (per-job member, message source) |
| MENUPRF, MENUCTL | Read |

## 9. Security and Authorization

- No CLP-level auth call (no SGM580 / GETUSR) in SPM854CL; access is enforced by the
  calling menu and IBM i object authority.
- The former email-address gate (SGM670 + error 8) is commented out and not enforced
  (BR-002).
- The batch delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Report month must not be blank ! |
| 02 | Report month must be in YYYYMM format. |
| 03 | Report month must be <= system month. |
| 04 | Invalid Run at Date entered. |
| 05 | Run at Date cannot be before Current Date. |
| 06 | Run at Time can only be 0 if the Run at Date is blank. |
| 07 | Invalid Run at Time entered. |
| 08 | You do not have email address in employee master. (defined; never raised -- check commented out) |

## 11. Known Gaps and Business Risks

- **Extract writer not staged**: SPM857 (workfile builder) and SPM858 (extract writer) are
  absent from staging; the school/base scope of the extract and the exact content and
  column layout of the SCGIRX rows are "Unable to determine from source code."
- **Email gate disabled** (BR-002): users without an email address can still submit the
  extract; the delivery depends only on the MENU55 0200/0214 targets.
- **DSPF title is stale**: the display-file record text still reads "Event performance
  reporting selection screen" while the program title is "Course Income Extract &
  Download".
- SGM525, IDATE, SMLFTPC1, MENU55 and the member utilities (MBRGET/ADDMBR/ZAPMBR) are not
  staged; their exact behaviour is documented only by their call parameters.

## 12. Considerations for Modernisation

- Re-enable or formally remove the SGM670 email-address gate (dead code currently spans
  the CALL, the validation block and error 8).
- Stage and document SPM857/SPM858 to complete the extract's end-to-end content.
- Update the stale DSPF record text to the current module name.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View wiki from staged sources (S518) |
