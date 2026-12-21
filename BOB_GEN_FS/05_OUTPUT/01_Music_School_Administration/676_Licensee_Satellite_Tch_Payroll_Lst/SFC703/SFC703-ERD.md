# Licensee/Satellite Tch Payroll Lst

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Tch Payroll Lst (SFC703CL / SFC703)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, STCMSX, OPTIONS (read via MENU16),
> SFRUAL, SFCMST, SFLPRD; SFC703FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | MENUPRF (profile table) | MENPRF (user profile, 10) | The signed-in job profile resolved to the internal user number (MENUSR) that drives the pre-fill and the Id authorization checks |
| LICENSEE_MASTER | SFCMST (definition not staged) | Unable to determine from source code (chained with a 3-digit Id) | Licensee/Satellite (franchise) master: existence check and 40-character description (SFFRDS) for Id From / Id To |
| LICENSEE_USER_ACCESS | SFRUAL (definition not staged) | Internal user number + Licensee/Satellite Id (per the program's key lists) | The Ids the user is authorized for: pre-fill (first/last) and endpoint authorization |
| TEACHER | STCMSX | STCNUM (teacher number, 5 0) | Teacher master extension: validates the optional Teacher# and displays the alias name |
| PAYROLL_MONTHLY_DATA | SFLPRD (definition not staged) | Month (YYYYMM) + Licensee/Satellite Id (per the program's key list) | Monthly licensee/satellite payroll-royalty records: existence check for month + Id range |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the print job queue for the payroll job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: Id From, Id To, month, Teacher#, PDF-e-mail flag, job queue |

Note: this module writes no data file. All seven physical files it reads are
inputs. The only "record" it creates is the parameter set
(REPORT_JOB_REQUEST) handed to the batch job SFC704JQ.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ LICENSEE_USER_ACCESS : "internal user number keys the authorized rows"
    LICENSEE_MASTER ||--o{ LICENSEE_USER_ACCESS : "authorized Licensee Id per user row"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    LICENSEE_MASTER ||--o{ REPORT_JOB_REQUEST : "Id From and Id To endpoints of the range"
    TEACHER ||--o{ REPORT_JOB_REQUEST : "optional single-teacher narrowing"
    REPORT_JOB_REQUEST ||--o{ PAYROLL_MONTHLY_DATA : "month and Id range scope the checked records"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"

    USER {
        string USER_PROFILE_PK "MENPRF, char 10"
        numeric INTERNAL_USER_NO "MENUSR, 5 0"
    }

    LICENSEE_MASTER {
        numeric LICENSEE_ID_PK "3 0, key field name not staged"
        string DESCRIPTION "SFFRDS, char 40"
    }

    LICENSEE_USER_ACCESS {
        numeric USER_NO "key component"
        numeric LICENSEE_ID "SFULID, 3 0"
    }

    TEACHER {
        numeric TEACHER_NO_PK "STCNUM, 5 0"
        string ALIAS_NAME "STASNM, char 44"
        string CITIZENSHIP "STCITZ, char 1"
    }

    PAYROLL_MONTHLY_DATA {
        numeric PAYROLL_MONTH "YYYYMM, first key component"
        numeric LICENSEE_ID "SFLLID, in-range component"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR, char 40"
        string CONTROL_LINE_2 "CTLSCR, char 78"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO_PK "CTLQS number, 4 0"
        string ALPHA_VALUE "CTLQAL, char 10"
    }

    REPORT_JOB_REQUEST {
        string ID_FROM "char 3"
        string ID_TO "char 3"
        string PAYROLL_MONTH "char 6 yyyymm"
        string TEACHER_NO "char 5"
        string PDF_EMAIL_FLAG "char 1, X or blank"
        string JOB_QUEUE "char 10"
    }
```

The entity definitions of SFCMST, SFRUAL and SFLPRD show only the fields and
key components the staged program references: their full layouts are not
staged (see section 6).

## 3. Entity Definitions

### 3.1 USER (MENUPRF -- user profile table)

The signed-in AS/400 job profile, resolved at screen start to the internal
user number used for the licensee access checks. The entry access check
(SGM580: user group 'SCH', minimum access level 1, program name 'SFC703')
gates the run in the controller before the screen opens; the screen itself
re-resolves the user through this table. Available (CTLSRC); file definition
staged (MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_PROFILE (MENPRF) | char 10 (key) | AS/400 user profile |
| INTERNAL_USER_NO (MENUSR) | numeric 5 0 | Internal user number (0 when the profile is absent from the table) |
| (other fields: MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP) | as staged | Default menu / job description / outq / jobq / GL company -- present in the staged definition but not referenced by this module |

### 3.2 LICENSEE_MASTER (SFCMST -- Licensee/Satellite franchise master)

One row per Licensee/Satellite (franchise) Id. Chained with the entered
3-digit Id; the 40-character description SFFRDS is displayed beside Id From
and Id To. File definition Not found (not staged); behaviour documented from
the program's references only.

| Field | Type | Business meaning |
|---|---|---|
| LICENSEE_ID | numeric 3 0 (key; name Unable to determine from source code) | Licensee/Satellite Id |
| SFFRDS | char 40 | Franchise description |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.3 LICENSEE_USER_ACCESS (SFRUAL -- licensee user access list)

Rows pairing an internal user number with one authorized Licensee/Satellite
Id (the program's key lists are user number + Id). Scanned at start to
pre-fill Id From (first row) and Id To (last row); chained to authorize each
entered endpoint. File definition Not found (not staged).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO (key component) | numeric | Internal user number (from MENUPRF) |
| SFULID | numeric 3 0 | Authorized Licensee/Satellite Id |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.4 TEACHER (STCMSX -- teacher master extension file)

Teacher master extension: validates the optional Teacher# and supplies the
alias name shown beside the field (44-character name displayed in a
40-character screen area). Definition staged (STCMSX.pf in the SST930 module
folder).

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | numeric 5 0 (key) | Teacher number |
| STASNM | char 44 | Teacher alias name |
| STCITZ | char 1 | Citizenship (not referenced by this module) |

### 3.5 PAYROLL_MONTHLY_DATA (SFLPRD -- licensee/satellite payroll data)

Monthly Licensee/Satellite payroll/royalty records. The program's key list
positions on (month, Id From) and reads on, so the key starts with the
payroll month followed by the Licensee/Satellite Id; a record's Id field
SFLLID is compared against Id To while scanning. Which program populates
this file is outside this module's source: Unable to determine from source
code. File definition Not found (not staged).

| Field | Type | Business meaning |
|---|---|---|
| PAYROLL_MONTH | numeric 6 0 (first key component) | Payroll month YYYYMM |
| SFLLID | numeric 3 0 | Licensee/Satellite Id on the payroll record |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, chain key 1, close);
the file's two same-named control lines (CTLCTR 40A, CTLSCR 78A) are merged
with the same-named display-file fields and fill the two screen control
lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

### 3.7 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder; the staged definition's parameter names
match the OPTIONS fields). Option 8228's alpha value (CTLQAL, "Alpha Value"
column heading) is stored into the controller's 10-character job-queue
variable. Available (CTLSRC); file definition staged (OPTIONS.pf in
_SUBPROGRAMS).

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SFC704JQ.
No record is written to any file; the values travel as the five character
job parameters. The user's identity is not part of the request.

| Field | Type | Business meaning |
|---|---|---|
| ID_FROM | char 3 | Licensee/Satellite Id From (numeric-to-character conversion in the controller) |
| ID_TO | char 3 | Licensee/Satellite Id To |
| PAYROLL_MONTH | char 6 | The payroll month as entered (yyyymm) |
| TEACHER_NO | char 5 | Teacher# (0 = all teachers) |
| PDF_EMAIL_FLAG | char 1 | Additional Feature: report as PDF e-mail attachment (X or blank) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- LICENSEE_USER_ACCESS | One-to-many | Every authorized Licensee/Satellite Id of the user is one row keyed by the internal user number; the start-up scan reads them all |
| LICENSEE_MASTER -- LICENSEE_USER_ACCESS | One-to-many | Each access row points at one franchise Id in the master; the same master validates both entered endpoints and supplies their descriptions |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept creates one report job request; the request carries no user identity beyond the act of submission |
| LICENSEE_MASTER -- REPORT_JOB_REQUEST | One-to-many | The accepted Id From / Id To endpoints define the franchise range the payroll job reports on |
| TEACHER -- REPORT_JOB_REQUEST | Zero-or-one to many | An accepted Teacher# narrows the request to one teacher; blank/0 means all teachers |
| REPORT_JOB_REQUEST -- PAYROLL_MONTHLY_DATA | One-to-many | Month + Id range must match at least one payroll/royalty record before the request is accepted; the same scope presumably drives the listing (batch job not staged) |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen starts; its two same-named control lines populate the screen control lines |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: all seven physical files are read-only inputs. The only "record" is
   the five-parameter set handed to the batch job (plus the job queue
   resolution). There is no scheduling: the SBMJOB has no SCDDATE/SCDTIME.
2. **Two independent identity lookups.** The controller authenticates via
   SGM580 and receives an internal user number, but never uses it; the
   screen independently re-resolves the job profile through MENUPRF. The
   batch job receives neither.
3. **Endpoint-only range authorization.** LICENSEE_USER_ACCESS rows authorize
   the two typed endpoints only; franchises between the endpoints are not
   individually checked on screen, and the job carries no user identity --
   server-side scoping, if any, would be inside the non-staged SFC704JQ.
4. **Existence gate on live payroll data.** The accept path proves month +
   range against SFLPRD before submitting, so a run is never queued for an
   empty month -- but the check ignores the Teacher# narrowing.
5. **No foreign-key enforcement anywhere.** All lookups (profile, access
   rows, franchise master, teacher master, options) are application-level
   reads; the payroll data relationship is implicit through the shared month
   and franchise Id conventions.

## 6. Known Gaps and Migration Notes

- **SFC704JQ is not staged.** The physical payroll files the listing reads,
  the layout of the report, and any further scoping of the run cannot be
  documented; the downstream half of the REPORT_JOB_REQUEST relationship is
  Unable to determine from source code.
- **SFCMST, SFRUAL and SFLPRD definitions are not staged.** Their diagrams
  show only the fields and key components the staged program references
  (SFFRDS; user number + SFULID; month + SFLLID); all other attributes are
  Unable to determine from source code.
- **STCMSX, MENUPRF, MENUCTL, OPTIONS definitions are staged** (SST930
  module folder / _SUBPROGRAMS) and match the field names the program uses.
- **SYSEMP (inside SGM670):** the e-mail check chains the employee master
  for the e-mail field; SYSEMP's definition is not staged -- this is a
  dependency of a dependency, noted for completeness.
- **Menu control key:** MENUCTL is chained under the indicator condition 1;
  the file is externally described and the key definition is not part of
  this module's staged source.
- **Migration notes:** on a modern platform this module becomes a thin
  request form (Id range from the user's authorized list, month, optional
  teacher, PDF-e-mail flag) plus an immediate job submission; the shared
  date utilities (DAT508, DAT507, SGM525, DAT506) map to native date/time
  handling, SGM670 to a user-profile e-mail query, and the option-8228
  job-queue lookup to a configuration setting.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst); Business View v2 standard |
