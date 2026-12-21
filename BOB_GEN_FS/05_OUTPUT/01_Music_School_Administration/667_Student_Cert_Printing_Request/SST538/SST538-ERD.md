# Student Cert. Printing Request

## Entity Relationship Diagram (Business View)

> **Module:** Student Cert. Printing Request (SST538CL / SST538)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (module), BIBASSRC/CTLSRC (shared utilities), _SUBPROGRAMS staged copies
> **Physical Files:** TBLFLD (certificate-type table 'SGUCTY'), TBLSTR, SGMCCU (read via SGMCCUL1), MENUCTL, OPTIONS (read inside DAT506); SST538FM is a display file (not an entity)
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
| USER | (resolved inside SGM580; no file read by this module) | user profile | Authorization gate at entry ('SCH', level 1, program 'SST538') |
| CERTIFICATE_TYPE | TBLFLD (rows with table name 'SGUCTY', read via TBLF03/TBLF04) | table name + value | Valid one-character certificate types and their 35-char descriptions; optional default row |
| SCHOOL_STORE | TBLSTR | store/school number (STRNUM) | Validates an entered school and supplies its name; blank = all schools |
| COURSE_UNIT | SGMCCU via logical SGMCCUL1 | course unit number (SGUSNM) | Validates an entered course unit, supplies its description, internal number and the certificate type it belongs to |
| MENU_CONTROL | MENUCTL | control record '1' | Screen header/control caption lines |
| SYSTEM_OPTION | OPTIONS (read inside DAT506, entries 9911/9912) | option number | From-year / to-year bounds for the printing month |
| CERT_PRINT_REQUEST | (no physical file -- 8-parameter call to SST539) | n/a | The accepted criteria: type, month, school no+name, unit code, unit no, unit description, caller number |

This module **writes nothing**; every access is a read used for validation
or display. The persistent certificate output, if any, is produced by
SST539 (not staged).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ CERT_PRINT_REQUEST : "raises authorized requests"
    CERTIFICATE_TYPE ||--o{ COURSE_UNIT : "each unit carries one type"
    CERTIFICATE_TYPE ||--o{ CERT_PRINT_REQUEST : "exactly one type per request"
    SCHOOL_STORE |o--o{ CERT_PRINT_REQUEST : "one school or all schools"
    COURSE_UNIT |o--o{ CERT_PRINT_REQUEST : "optional unit narrowing"
    SYSTEM_OPTION ||--o| CERT_PRINT_REQUEST : "bounds the printing year"
    MENU_CONTROL ||--o| CERT_PRINT_REQUEST : "supplies panel captions"

    USER {
        string USER_PROFILE "signed-on profile passed to SGM580"
        numeric USER_LEVEL "level returned by the authority check"
    }

    CERTIFICATE_TYPE {
        string TABLE_NAME "SGUCTY"
        string TYPE_CODE "one character used on screen"
        string TYPE_DESCRIPTION "up to 35 characters shown in pink"
        string DEFAULT_FLAG "Y if this value is the table default"
    }

    SCHOOL_STORE {
        numeric SCHOOL_NO "3-digit store or school number"
        string SCHOOL_NAME "30-character name shown on screen"
    }

    COURSE_UNIT {
        string UNIT_CODE "8-character course unit number"
        string UNIT_DESCRIPTION "description shown in blue"
        string UNIT_CERT_TYPE "certificate type this unit belongs to"
        numeric UNIT_INTERNAL_NO "internal number displayed and forwarded"
    }

    CERT_PRINT_REQUEST {
        string CERT_TYPE "accepted certificate type"
        numeric PRINT_MONTH "single printing YYYYMM"
        numeric SCHOOL_NO "0 means all schools"
        string SCHOOL_TEXT "school name or ALL SCH"
        string UNIT_CODE "blank means all course units"
        numeric UNIT_NO "internal number from the unit master"
        string UNIT_TEXT "unit description or ALL CRSE"
        numeric CALLER_NUMBER "5-digit number passed in, always 0 as staged"
    }

    SYSTEM_OPTION {
        numeric FROM_YEAR "earliest allowed year"
        numeric TO_YEAR "latest allowed year"
    }

    MENU_CONTROL {
        string CENTERED_SYSTEM_NAME "banner line"
        string SCREEN_CONTROL_TEXT "control line above the keys"
    }
```

## 3. Entity Definitions

### 3.1 USER (resolved inside SGM580; no physical file in this module)

The signed-on profile (taken from the CLP with RTVUSRPRF) is passed to the
school authority program with system code 'SCH', minimum level 1 and program
name 'SST538'. The user record layout belongs to SGM580's own files and is
outside this module. A non-'OK' reply prevents the panel from opening.

### 3.2 CERTIFICATE_TYPE (TBLFLD, table 'SGUCTY', via TBLF03 / TBLF04)

A shared value table. Physical layout (staged TBLFLD.pf): unique key
(TBLNAM, TBLVAL), plus TBLDSC (35) and TBLDEF ('Y' if default). Every row
with TBLNAM = 'SGUCTY' is one certificate type code. TBLF03 browses these
rows for the '?' pick list; TBLF04 validates an entered code and returns the
description. The set of codes themselves is data -- "Unable to determine
from source code."

### 3.3 SCHOOL_STORE (TBLSTR)

The retail-era store table (DDS text "MMS Store Table") reused as the school
master. Key STRNUM (3S 0); the module reads STRNAM (30) for display. Any
existing school is acceptable -- there is no per-user restriction here.

### 3.4 COURSE_UNIT (SGMCCU via logical SGMCCUL1)

SGMCCUL1 is a UNIQUE logical over the course-unit master SGMCCU, keyed by
SGUSNM (course unit number); all master fields are available through it.
Fields demonstrably used: SGUDSC (description) and SGUCTY (the certificate
type the unit carries); the internal number SGUNUM shown on the screen and
forwarded to SST539 is inferred to be the same record's field (the RPG never
assigns it elsewhere) -- SGMCCU's physical layout is not staged, so that
detail is "Unable to determine from source code."

### 3.5 MENU_CONTROL (MENUCTL)

Record '1' (chained once at program start) supplies the centered system name
and the control-line text shown at rows 1 and 21 of the panel. The staged PF
member lists no key field although the CHAIN uses '1' -- the physical keying
is "Unable to determine from source code."

### 3.6 SYSTEM_OPTION (OPTIONS via DAT506)

The from/to year pair (entries 9911/9912) read inside the DAT506 utility;
they bound the year of the printing month. The OPTIONS layout belongs to
that shared file.

### 3.7 CERT_PRINT_REQUEST (logical)

The hand-off is a positional CALL to SST539: certificate type, printing
YYYYMM, school number, school name (or "ALL SCH"), course-unit code,
course-unit internal number, course-unit description (or "ALL CRSE"), and
the 5-digit number received from the controller (always 0 as staged). It is
never persisted by this module; SST539's treatment of it is
"Unable to determine from source code."

## 4. Relationship Descriptions

- Every CERT_PRINT_REQUEST names exactly one CERTIFICATE_TYPE (mandatory,
  table-validated).
- A request covers either all schools (school number 0, "ALL SCH") or one
  SCHOOL_STORE row; the SCHOOL_STORE cardinality is therefore 0..1 on the
  request side, "all schools" being a flag rather than a row.
- A request optionally narrows to one COURSE_UNIT (blank = "ALL CRSE"). If
  present, the unit's own certificate type must equal the request's type --
  the COURSE_UNIT-to-CERTIFICATE_TYPE link is enforced interactively
  (message 10).
- CERTIFICATE_TYPE rows (table SGUCTY) are the master data behind both the
  request field and the COURSE_UNIT type check.
- SYSTEM_OPTION bounds the request's printing year; MENU_CONTROL decorates
  the panel that produces the request.
- USER authorizes the whole session (entry gate only; no per-school
  linkage is applied in this module).

## 5. Key Design Notes

1. The request is pure state-in-memory: the entities are read, nothing is
   written, and the only "output" is the CALL parameter set. Rebuilding the
   hand-off as an explicit request record gives auditability for free.
2. Two business "scope" sentinels are string literals, not data: "ALL SCH "
   and "ALL CRSE" (school number 0 / blank unit code are the real signals).
3. The certificate type is the join concept of the whole certificate chain:
   the same SGUCTY table validates the screen entry, and the course-unit
   master carries per-unit types matched against it.
4. COURSE_UNIT validation reads the master through a dedicated logical
   (SGMCCUL1 keyed by unit number); the physical master SGMCCU is shared
   with course administration modules.

## 6. Known Gaps and Migration Notes

- SST539 (unstaged) defines what happens to a CERT_PRINT_REQUEST -- jobs,
  spooled certificate lists, per-student certificates -- "Unable to
  determine from source code."
- SGMCCU physical layout unstaged: SGUNUM/SGUDSC/SGUCTY are proven used,
  their storage proven only for the logical's key.
- The staged MENUCTL member shows no key field although the record is chained
  by '1'.
- TBLFLD holds the certificate types as *data*; the live code list must be
  extracted from the running system, not from source.
- The retail fields of TBLSTR (bank account, tax rates, ...) are irrelevant
  to this module; a modern school master can drop them.
- The single-month scope of the request may need to become a period if the
  dead "YYYYMM To" messages hint at a real requirement (business decision,
  not provable from code).

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SST538CL.CLP, SST538.RPG, SST538FM.DSPF + staged shared utilities). Source-completeness verified; truncation concern disproved before writing. |
