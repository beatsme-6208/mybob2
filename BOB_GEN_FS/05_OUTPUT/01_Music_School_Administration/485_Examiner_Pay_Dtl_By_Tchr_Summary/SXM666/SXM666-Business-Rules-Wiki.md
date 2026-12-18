# Examiner Payment Details By Teacher and Summary
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Examiner Payment Details By Teacher /
Summary** module (module S485, primary program SXM666). Plain business language; every
rule is traceable to the staged source files listed in the Functional Specification.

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

The Examiner Payment Details By Teacher / Summary module lets an authorised school
administration user request examiner payment reports for one exam period (year/month),
choosing which examination family to print: YMS, Satellite, or Both. The panel
(SXM666, "Examiner Payment By Teacher#/Summary") also supports deferred printing: the
user may give a run-at date and time; when supplied, the batch job is scheduled to run
at that moment instead of immediately. On success the panel hands the request to the
batch submit controller SXM667JQ, which maps the chosen family option to a fee id
(YMS -> 0, Satellite -> 100, Both -> 999), submits job SXM667JQ (report program SXM667
-- "Examiner Payment Details By Teacher") to the run queue, and additionally calls
SXM688CL with the period and option. Results are spooled to printer files SXM667RP
and SXM667R2. This is the only module in this batch with a real CLP wrapper carrying
an authorisation check (SGM580, security group SCH, minimum level 1).

## 2. How to Access This Module

- Menu name: **Examiner Payment Details By Teacher / Summary** (module S485).
- Access is wrapped by CLP program **SXM666CL**: it reads the current user profile,
  calls the authorisation program SGM580 with program name 'SXM666', security group
  'SCH' and minimum level 1, and exits unless the returned code is 'OK'.
- Screen title: "Examiner Payment By Teacher#/Summary" (screen SXM666).
- Operator keys: Cmd01 = Return (exit code 'KA' halts the CLP), Cmd07 = Accept.
- After a successful submit the CLP also calls the job-queue notifier MSGJOBQ with
  job name 'SXM667JQ'.

## 3. User Stories

Short list (full text in `SXM666-User-Stories.md`):

1. US-001 -- Request examiner payment reports for one exam period by family
2. US-002 -- Print the YMS, Satellite, or both families in one request
3. US-003 -- Schedule the report job for a future date and time
4. US-004 -- Get immediate feedback for every invalid entry
5. US-005 -- Be authorised before the module opens

## 4. Business Rules

### BR-001: The user must hold at least SCH-group level 1 authority for program SXM666
The wrapper CLP SXM666CL reads the current user profile (RTVUSRPRF), calls SGM580 with
program name 'SXM666', user group 'SCH' and minimum level 1; unless SGM580 returns
'OK' the CLP ends and the panel never opens.
Source: SXM666CL.CLP (RTVUSRPRF + CALL SGM580 PARM 'SXM666' ... group SCH, MINLVL 1;
exit unless CANCOD='OK').

### BR-002: The exam period is mandatory and must pass the shared period checks
The user must enter an exam period (YYYYMM). A blank period gives error 06; the period
is then checked by SGM525 (format) and DAT506 (year range) -- any failure re-displays
the screen with the specific error.
Source: SXM666.RPG error table lines 280-292 (errors 06/07/08 and validator paths).

### BR-003: The family option is mandatory and must be one of 1, 2, 3
The "Print For" field accepts 1 (YMS), 2 (Satellite) or 3 (Both). A blank option gives
error 07; any other value gives error 08.
Source: SXM666.RPG error table lines 280-292.

### BR-004: A run-at date must not be earlier than the current date
When the user supplies a run-at date (dd/mm/yyyy), a date earlier than the system date
gives error 03.
Source: SXM666.RPG (date comparison against system date) and error table.

### BR-005: A run-at date requires a run-at time
When a run-at date is given but the run-at time is zero (blank), error 04 is raised.
Source: SXM666.RPG error table lines 280-292.

### BR-006: The run-at time must be a valid clock time
A supplied run-at time is validated; invalid values give error 05.
Source: SXM666.RPG error table lines 280-292.

### BR-007: Success sets the exit command key 'KG'
When all validations pass the panel sets command key 'KG' and returns to the wrapper,
which then submits the batch job.
Source: SXM666.RPG (XCMDKY='KG' on success).

### BR-008: The wrapper submits job SXM667JQ and stops on exit code 'KA'
SXM666CL calls SXM666 with the period, option, run-at date, run-at time and command
key. If the panel returns 'KA' (user chose Return) the CLP ends without submitting.
Otherwise it submits `CALL PGM(SXM667JQ) PARM(&YYMMC &OPT)` under job name SXM667JQ to
the run queue obtained from MENU16 (queue reference 8228); when both run-at date and
run-at time are non-zero the submission carries SCDDATE/SCDTIME so the job is scheduled.
Afterwards the CLP calls MSGJOBQ with job name 'SXM667JQ'.
Source: SXM666CL.CLP (SBMJOB ... SCDDATE/SCDTIME when both non-zero; CALL PGM(MSGJOBQ)).

### BR-009: The batch job maps the family option to a fee id and runs the detail report
SXM667JQ maps option 1 -> fee id 0 (YMS), option 2 -> fee id 100 (Satellite),
option 3 -> fee id 999 (Both), then calls SXM667 with the period and fee id. SXM667
("Examiner Payment Details By Teacher") reads MENUCTL, TCMST, SXMTCH, TBLSTR, SFCSTR
and SXMEPRL3 and writes printer files SXM667RP and SXM667R2. Its main routine runs the
print data routine twice (with and without the pad area), filtering fee ids so that
fee id 0 matches YMS rows (record fee id = 0) and fee id 100 matches Satellite rows
(record fee id < 100).
Source: SXM667JQ.CLP (option-to-fee-id map; CALL SXM667; CALL SXM688CL).

### BR-010: The wrapper chain also calls SXM688CL after submitting the report job
After CALL SXM667, SXM667JQ calls SXM688CL with the period and the option. The source
for SXM688CL is NOT staged and was not found in the staged libraries -- its behaviour
cannot be documented from source.
Source: SXM667JQ.CLP (CALL PGM(SXM688CL) PARM(&YYMMC &OPT)).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP SXM666CL auth check SGM580] -->|not OK| Z1[End - no panel]
    A -->|OK| B[Open screen SXM666]
    B --> C{Exam Period entered}
    C -->|blank| D[Error 06 period blank]
    D --> B
    C -->|entered| E{SGM525 format valid}
    E -->|no| F[Error: period not valid]
    F --> B
    E -->|yes| G{DAT506 year range valid}
    G -->|no| H[Show validator error]
    H --> B
    G -->|yes| I{Option 1 2 3}
    I -->|blank| J[Error 07 option blank]
    J --> B
    I -->|other| K[Error 08 invalid option]
    K --> B
    I -->|valid| L{Run-at date given}
    L -->|yes| M{Date not before today}
    M -->|no| N[Error 03 date before current]
    N --> B
    M -->|yes| O{Run-at time given}
    O -->|zero| P[Error 04 time required]
    P --> B
    O -->|given| Q{Time valid}
    Q -->|no| R[Error 05 invalid time]
    R --> B
    Q -->|yes| S[Set command key KG]
    L -->|no| S
    S --> T[CLP submits job SXM667JQ - scheduled when date and time given]
    T --> U[CALL MSGJOBQ for job SXM667JQ]
    U --> V[SXM667JQ maps option to fee id - calls SXM667 - calls SXM688CL]
    V --> Z[End]
```

## 6. Validation Rules

| # | Field / action | Rule | On failure |
|---|---|---|---|
| V-01 | User profile | SGM580 must return 'OK' for SXM666, group SCH, level 1 | Wrapper exits; panel never opens |
| V-02 | Exam Period | Must not be blank | Error 06 |
| V-03 | Exam Period | SGM525 format validation | Validator/panel error text, restart |
| V-04 | Exam Period | DAT506 year-range validation | Validator's own error text, restart |
| V-05 | Print For option | Must not be blank | Error 07 |
| V-06 | Print For option | Must be 1, 2 or 3 | Error 08 |
| V-07 | Run at Date | Not earlier than current date (when given) | Error 03 |
| V-08 | Run at Time | Required when Run at Date is given | Error 04 |
| V-09 | Run at Time | Valid hh:mm:ss clock time | Error 05 |

## 7. Data Entities

| Business entity | Physical file | Access |
|---|---|---|
| Exam Period Detail Listing 3 | SXMEPRL3 | Read by batch report SXM667 (payment detail source) |
| Teacher Master | TCMST | Read by batch report SXM667 (examiner identity) |
| Exam Teacher Assignment | SXMTCH | Read by batch report SXM667 |
| System Control | MENUCTL | Read by panel and report |
| School Master | TBLSTR | Read by batch report SXM667 |
| Store/Class String Table | SFCSTR | Read by batch report SXM667 |
| Report printer files | SXM667RP, SXM667R2 | Write by batch report SXM667 |

Note: this module's report reads SXMEPRL3 (not SXMEPRL1/SXMEPRL2 as in the sibling
report modules) -- a distinct detail-listing physical file.

## 8. External Interfaces

### Programs Called by This Module

| Caller | Callee | Purpose | Availability |
|---|---|---|---|
| SXM666CL | SGM580 | Authorisation check (group SCH, level 1) | Available (CTLSRC) |
| SXM666CL | SXM666 | Open the panel | Available (staged, same folder) |
| SXM666CL | MENU16 | Run queue for reference 8228 | Available (CTLSRC) |
| SXM666CL | SXM667JQ (SBMJOB) | Batch submit job (optionally scheduled) | Available (staged, same folder) |
| SXM666CL | MSGJOBQ | Notify job-queue message for SXM667JQ | Available (CTLSRC) |
| SXM666 | SGM525, DAT506 | Period validation | Available (staged _SUBPROGRAMS) |
| SXM666 | DATE10, DAT507 | System date | Available (CTLSRC) |
| SXM667JQ | SXM667 | Examiner payment detail report | Available (staged, same folder) |
| SXM667JQ | SXM688CL | Post-report call (period + option) | **Not found** -- source not staged |
| SXM667 | DAT508, DAT507, ARR004 | Date display/conversion, array utility | Available (staged _SUBPROGRAMS) |

## 9. Security and Authorization

The module has a real wrapper: SXM666CL performs RTVUSRPRF and SGM580
(program 'SXM666', group 'SCH', minimum level 1); the panel opens only when SGM580
returns 'OK'. The batch job itself inherits the submitting profile; SXM667JQ performs
no further authority check.

## 10. Error Messages

| Error # | Text (from the ERR table) | Trigger |
|---|---|---|
| 03 | (run-at date) before current date | Run-at date earlier than system date |
| 04 | Run at Time is required | Date given, time zero |
| 05 | Invalid Run at Time | Time fails clock validation |
| 06 | Exam Period must not be blank. | Period blank |
| 07 | Print For option must not be blank. | Option blank |
| 08 | Invalid Print For option. | Option not 1/2/3 |
| (validators) | SGM525 / DAT506 supplied text | Period format / year range |

(Exact ERR-table wording is in SXM666.RPG lines 280-292; the table above is the
business-readable form.)

## 11. Known Gaps and Business Risks

| Issue | Detail |
|---|---|
| SXM688CL Not found | Called by SXM667JQ after SXM667 with the period and option; source not staged in any library searched. Its behaviour cannot be documented. |
| File layouts not staged | SXMEPRL3, TCMST, SXMTCH, TBLSTR, SFCSTR layouts absent (TBLSTR reference copy staged); fields provable from RPG usage only. |
| Report interior | SXM667.RPG reviewed at header/file-spec/call level; line-level formatting: Unable to determine from source code. |
| Header typo | SXM666.RPG program header reads "PROGRAM NAME : SPM666" (likely typo for SXM666). |
| Deferred-run semantics | Scheduled submission relies on SCDDATE/SCDTIME; job failure at the scheduled moment would not be visible on the panel. |

## 12. Considerations for Modernisation

- Fee-id family map (0/100/999) is duplicated across modules -- centralise as a table.
- The panel's five validation errors could move to field-level procedural validation.
- SXM688CL's role should be recovered from the live system before any re-platforming.

---

*End of SXM666 Business Rules Wiki -- Business View v2.0, module S485.*
*Sources: 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\ (SXM666.RPG, SXM666CL.CLP, SXM666FM.DSPF, SXM667.RPG, SXM667JQ.CLP, SXM667RP.PRTF, SXM667R2.PRTF).*