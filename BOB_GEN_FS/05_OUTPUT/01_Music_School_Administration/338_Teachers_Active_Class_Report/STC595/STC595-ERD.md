# Teachers' Active Class Report
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document shows the entities used by the Teachers' Active Class Report module
(STC595) in business terms, with the physical file name shown in parentheses. The module
is a report selection screen: it reads five reference tables (company, school, course,
day, teacher), validates the user's entries, and queues the selected scope into four
per-user selection work files. It does not update any master data.

All entity descriptions are traced to the staged source files (STC595CL.CLP,
STC595.RPG, STC595FM.DSPF) and the staged file definitions (TBLSTR.pf, SGMCCTL1.lf,
STCMST.pf, WRKDLC.pf, WRKDPT.pf, WRKMPY.pf). The company master (ICPCMP) and company
work file (WRKDP) are not staged; their layouts are inferred from the code.

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Company Master | ICPCMP (not staged) | Company number (3N) | Validated when a single company is entered; read in full when blank |
| School Master | TBLSTR | STRNUM (3N) | Validated when a single school is entered; read in full when blank |
| Course Control | SGMCCTL1 (logical over SGMCCT) | SGCSNM (8A) | Validated when a single course is entered; read in full when blank |
| Day Table | TBLFLD | Table entry + code | Validated when a single day is entered; active entries read when blank |
| Teacher Master | STCMST | STCNUM (5N) | Validated when a single teacher is entered; name lookup |
| Company Selection Work File | WRKDP (not staged; multi-member) | Company number (IDEPT position) | Per-user queued companies |
| School Selection Work File | WRKDLC (multi-member) | WSTORE (3N) | Per-user queued schools |
| Course Selection Work File | WRKDPT (multi-member) | Course number + level fields + user number | Per-user queued courses |
| Day Selection Work File | WRKMPY (multi-member) | Student number + type (+ invoice/terminal/payment) | Per-user queued days (student-type field holds the day character, student number zeroed) |
| System Control | MENUCTL | Control number (1) | Screen header text; read once, never updated |

---

## 2. ERD Diagrams

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COMPANY_MASTER ||--o{ COMPANY_SELECTION : "company is queued for the report"
    SCHOOL_MASTER ||--o{ SCHOOL_SELECTION : "school is queued for the report"
    COURSE_CONTROL ||--o{ COURSE_SELECTION : "course is queued for the report"
    DAY_TABLE ||--o{ DAY_SELECTION : "active day is queued for the report"
    TEACHER_MASTER ||--|| USER_SESSION : "single teacher scope for the report"
    SYSTEM_CONTROL ||--|| USER_SESSION : "provides screen header"

    COMPANY_MASTER {
        n company_number PK
        a company_name
    }
    SCHOOL_MASTER {
        n school_number PK
        a school_name
    }
    COURSE_CONTROL {
        a course_short_name PK
        n course_number
        a course_description
    }
    DAY_TABLE {
        a table_entry PK
        a day_code PK
        a day_value
        a day_description
    }
    TEACHER_MASTER {
        n teacher_number PK
        a first_name
        a middle_last_name
        a other_name
    }
    COMPANY_SELECTION {
        a scope_flag
        n queued_company
    }
    SCHOOL_SELECTION {
        a scope_flag
        n queued_school
    }
    COURSE_SELECTION {
        a scope_flag
        n queued_course
    }
    DAY_SELECTION {
        a day_character
        n zeroed_student_number
    }
    SYSTEM_CONTROL {
        n control_number PK
        a centre_title
        a screen_footer
    }
    USER_SESSION {
        a user_id
        a member_name
        n teacher_number
    }
```

---

## 3. Entity Definitions

### 3.1 Company Master (ICPCMP)

**Purpose:** Reference list of companies. Read-only. NOT staged; layout inferred from
the queueing code (company number chained into the WRKDP IDEPT position, company name
ICONAM echoed on screen).

| Field | Type | Business meaning |
|---|---|---|
| ICOCO# | 3N (inferred) | Company number (key) |
| ICONAM | A (inferred) | Company name (displayed beside the entered number) |

---

### 3.2 School Master (TBLSTR)

**Purpose:** Reference list of all schools/stores. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3N | School number (key) |
| STRNAM | A | School name (displayed beside the entered number) |

---

### 3.3 Course Control (SGMCCTL1)

**Purpose:** Reference list of course codes keyed by 8-character short name. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| SGCSNM | 8A | Course code (key) |
| SGCNUM | 3N | Internal course number (queued) |
| SGCDSC | A | Course description (displayed beside the entered code) |

---

### 3.4 Day Table (TBLFLD)

**Purpose:** Generic lookup table. This module uses the table entry 'SZDAYC' (set name
WBLNAM = 'SZDAYC') holding one row per day letter, each with a value and description.
Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Table entry + code | 6A + 6A (KLIST) | Key: 'SZDAYC' prefix + 1-char day code |
| TBLVAL | 1A (inferred) | Day value; blank entries are skipped in the all-days queue |
| TBLDSC | A (inferred) | Day description (displayed beside the entered code) |

---

### 3.5 Teacher Master (STCMST)

**Purpose:** Teacher master file. Read-only in this module. A single entered teacher is
chained by number; the three name fields are concatenated by SST508 for display.

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5N | Teacher number (key) |
| STFNAM | 12A | First name (surname) |
| STLNAM | 16A | Middle or last name |
| STONAM | 16A | Last or maiden name |
| (address/phone/status fields) | A/N | Not used by this module |

---

### 3.6 Company Selection Work File (WRKDP)

**Purpose:** Per-user temporary store of selected companies. One member per session.
NOT staged; layout inferred: rows keyed by the company number written into the IDEPT
position; flag field 'Y' written by this module and by STC586.

---

### 3.7 School Selection Work File (WRKDLC)

**Purpose:** Per-user temporary store of selected schools. One member per session.

| Field | Type | Business meaning |
|---|---|---|
| (selection flag) | 1A | 'Y' list (this module uses 'Y' for both single and all) |
| WSTORE | 3N | Queued school number (key) |

The staged definition (WRKDLC.pf) carries charge-related fields inherited from the
file's original delivery-charge use; this module writes only the key field.

---

### 3.8 Course Selection Work File (WRKDPT)

**Purpose:** Per-user temporary store of selected courses. One member per session.

| Field | Type | Business meaning |
|---|---|---|
| (selection flag) | 1A | 'Y' list |
| ASNUM | 3N | Queued course number (from SGCNUM) |
| IDEPT, ISDEPT, ICLAS, ISCLAS | 3N each | Level fields; written zero by this module |

---

### 3.9 Day Selection Work File (WRKMPY)

**Purpose:** Per-user temporary store of selected days. One member per session. The
staged definition (WRKMPY.pf) is a student-movement work file (keyed by student number,
student type, invoice batch, terminal, payment batch); this module writes the day
character in the student-type field (SSWTYP) with the student number zeroed (SSWNMB = 0)
and the other key fields at their key defaults.

| Field | Type | Business meaning in this module |
|---|---|---|
| SSWNMB | 8N | Zeroed (not a student row) |
| SSWTYP | 1A | Day character queued |

---

### 3.10 System Control (MENUCTL)

**Purpose:** System-wide screen header data. Chained once at program start with control
number 1; never updated.

| Field | Type | Business meaning |
|---|---|---|
| (control number) | 1N | Row key (1 = active header) |
| CTLCTR | 40A | Centre title displayed on screen row 1 |
| CTLSCR | 78A | Screen footer / instruction row |

---

## 4. Relationship Descriptions

| From | To | Relationship | How it is used |
|---|---|---|---|
| Company Master | Company Selection Work File | One company may be queued | A single entered company, or every company when blank, is written to the per-user member |
| School Master | School Selection Work File | One school may be queued | Same pattern |
| Course Control | Course Selection Work File | One course may be queued | Same pattern (course number with zero level fields) |
| Day Table | Day Selection Work File | One active day may be queued | Single day, or every active (non-blank value) entry when blank |
| Teacher Master | User Session | One teacher may be scoped | The selected teacher number (zero = all) is passed to the batch job; no teacher rows are written to work files |
| System Control | User Session (screen) | One header row drives the screen | Chained at start |

The batch report program (STC518JQ) later reads the four queued members plus the teacher
number and option flag -- it is not staged, so its exact use of the data is "Unable to
determine from source code."

---

## 5. Key Design Notes

1. **No master data is updated.** This module only reads reference tables and writes
   temporary selection rows.
2. **Multi-member isolation.** One MBRGET name is added to all four work files; the
   batch job reads exactly that member.
3. **Blank = all semantics.** Every blank scope field causes its reference table to be
   copied into the work file at accept time (days: only active entries).
4. **Flag conventions differ from siblings.** This module writes flag 'Y' for both
   single and all-schools (STC591/STC626 use 'A' for all); the batch program is
   presumably written to that convention.
5. **Work file layout reuse.** The day scope reuses a student-movement work file with a
   zeroed student number; per-member isolation prevents cross-contamination with real
   student-movement usage.
6. **Teacher is not queued to a work file.** Unlike the other four dimensions, the
   teacher scope travels as a job parameter, not as work file rows.

---

## 6. Known Gaps and Migration Notes

| Area | Note |
|---|---|
| ICPCMP not staged | Company master definition unavailable; field names inferred from DSPF REFFLD (ICONAM) and code. |
| WRKDP not staged | Company work file definition unavailable; layout inferred from the queueing code. |
| TBLFLD layout partially inferred | The day table is a generic table file; only the 'SZDAYC' entry is relevant here; TBLVAL/TBLDSC widths inferred from usage. |
| WRKMPY layout reuse | Day rows share the student-movement key; other consumers of WRKMPY must rely on per-member isolation. |
| STC518JQ not staged | The consumer of the queued selections is not in the staged source (nor its predecessor STC596). |
| STC586 / SST846 not staged | Company and day multi-selection programs are not staged; the rows they write are inferred. |
| SST508 staged as stub | The name-concatenation utility's staged file is a placeholder; its description comes from the _SUBPROGRAMS README. |
| Migration | A modern design would replace the four per-member work files with a per-session table or parameters, and use a purpose-built day-scope store. |

---

## Diagram File Index

| Figure | File | Source | Status |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | mermaid block in section 2 (this document) | To be rendered separately |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD built from staged source (STC595 batch S338) |

---

*End of STC595 ERD (Business View v2.0)*
*Entities traced to local source: STC595.RPG F-specs and staged file definitions TBLSTR.pf, SGMCCTL1.lf, STCMST.pf, WRKDLC.pf, WRKDPT.pf, WRKMPY.pf*
*Document standard: Business View v2 | December 2026*
