# School Enrolment Download ( 3 Years )
## Entity Relationship Diagram (Business View)

> **Module:** School Enrolment Download ( 3 Years ) (SEN525CL / SEN525 / SEN525JQ / SEN527 / SEN529 / SEN528)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, MENUPRF, SYSEMP (via SGM670), WRKERP, WRKERPL1, WORKF999
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

The interactive SEN525 program is intentionally light on data: it opens the
system control (MENUCTL) for the header and the user preference (MENUPRF) to
resolve the logged-in user, and the email-check utility SGM670 consults the
employee master (SYSEMP) to confirm the user has an email address. The user
supplies a single As-At month; the program derives the 36-month (3-year)
Period From/To and validates the optional run-at schedule. No school or course
selection is made and no selection work files are written.

The background job SEN525JQ allocates its own members for the enrolment work
file (WRKERP), its logical file (WRKERPL1, linked to WRKERP) and the output
file (WORKF999). It calls SEN527 and SEN529 (both not staged) to build the
enrolment data for the period into WRKERP/WRKERPL1, then SEN528 (not staged) to
write the report rows into WORKF999. The same output member is exported as both
the message file and the CSV attachment.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |
| Employee Master | SYSEMP | (via SGM670) | Source of the user's email address for the email gate |
| Enrolment Work (work) | WRKERP | (member) | Enrolment data for the period, built by SEN527/SEN529 (source not found) |
| Enrolment Work (logical) | WRKERPL1 | (member, linked to WRKERP) | Logical view over the enrolment work file |
| Report Output (work) | WORKF999 | (member) | Final report rows (written by SEN528, source not found); source of message + CSV |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The
> enrolment build and report programs (SEN527/SEN529/SEN528) are not staged, so
> the enrolment reference files they read are shown as unresolved
> dependencies.

### Figure 1 -- Eligibility, Period and Enrolment Report

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PREFERENCE {
        string user_id PK
        int internal_user_number
    }
    EMPLOYEE_MASTER {
        string user_id FK
        string email_address
    }
    REPORT_PERIOD {
        int as_at_month
        int period_from
        int period_to
    }
    ENROLMENT_WORK {
        int school_number
        int course
        int month
        int enrolment_count
    }
    REPORT_OUTPUT {
        string report_title
        int school_number
        int month
        int enrolment_value
    }
    SYSTEM_CONTROL {
        int key PK
        string header_text
    }

    USER_PREFERENCE ||--o| EMPLOYEE_MASTER : "email gate (SGM670)"
    REPORT_PERIOD ||--o{ ENROLMENT_WORK : "3-year window drives build (SEN527/529 not staged)"
    ENROLMENT_WORK ||--o{ REPORT_OUTPUT : "report written (SEN528 not staged)"
    SYSTEM_CONTROL ||--o| USER_PREFERENCE : "session context"
```

---

## 3. Entity Definitions

- **USER_PREFERENCE** (MENUPRF): One row per user profile; resolves the
  logged-in user ID to the internal user number used by the email gate.
- **EMPLOYEE_MASTER** (SYSEMP): One row per employee; SGM670 reads the user's
  email address from here. The exact field tested is Unable to determine from
  source code (SGM670 is staged; the file is referenced through it).
- **REPORT_PERIOD**: The derived 36-month window. As At Month is user input;
  Period To = As At Month; Period From = As At Month minus 35 months (with the
  month-00 boundary fix).
- **ENROLMENT_WORK** (WRKERP): The per-run enrolment data for the period, built
  by SEN527/SEN529 (source not found). Field list is Unable to determine from
  source code; the logical file WRKERPL1 is a keyed view over it.
- **REPORT_OUTPUT** (WORKF999): The final report rows written by SEN528 (source
  not found). Exported as both the message file and the CSV attachment. The
  member is retained after the run (cleanup commented out, 271224).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

---

## 4. Relationship Descriptions

- The logged-in user profile **has** an employee master row (EMPLOYEE_MASTER)
  that the email gate (SGM670) checks for an email address; without one the
  module blocks.
- The REPORT_PERIOD (3-year window) **drives** the enrolment build: SEN527 and
  SEN529 are called with the From/To months (their rules are Unable to
  determine from source code).
- The ENROLMENT_WORK data **feeds** the report: SEN528 writes the report rows
  into REPORT_OUTPUT (WORKF999).
- The same REPORT_OUTPUT member is exported twice: as the message file (CRLF)
  and as the CSV attachment (PC-ASCII, LF).

---

## 5. Key Design Notes

- The module is a minimal selection front end: one As-At month plus an optional
  schedule, with the 3-year period derived automatically. There is no school or
  course scoping and no selection work files.
- Authorization is enforced at two levels: SGM580 program authorization in the
  controller, and the SGM670 email gate on the screen (a delivery prerequisite).
- All batch intermediates are multi-member work files created inside the
  background job (MBRGET within the job); the controller does not allocate
  members.
- The output member (WORKF999) is deliberately retained after the run because
  its cleanup line is commented out (271224, "Temporary stop remove work file
  WORKF999").

---

## 6. Known Gaps and Migration Notes

- SEN527, SEN529 and SEN528 (enrolment build and report) are not staged. Their
  reference files, keys, field lists and report layout are Unable to determine
  from source code.
- DEV567/DEV568/DEV584 (email/file path setup) and SMLFTPC1 (FTP delivery) are
  shared utilities not staged here; their internals are out of scope.
- The full field lists of WRKERP/WRKERPL1/WORKF999 are not documented here
  because they are only written/read by the unstaged programs.
- The email gate depends on SGM670 (staged) reading the employee master
  (SYSEMP); the exact email field tested is Unable to determine from source
  code.
