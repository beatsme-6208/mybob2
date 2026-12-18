# Teachers Six Months Teaching Hours
## Entity Relationship Diagram (Business View)

> **Module:** Teachers Six Months Teaching Hours (STC587 / STC587CL)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** WRKDLC, WRKDPT, TBLSTR, SGMBSE, MENUCTL, MENUPRF, SCHUAL (dormant)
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

The STC587 module does not read or write any "report" data itself. It is a **scope
capture** front end: it writes the user's school-base and course-base selections into
private members of two shared selection work files, then submits batch job TCH_SUM
(program STC588JQ -- not staged), which is the only consumer of those members. The
supporting lookups are: the School Base table (TBLSTR) for validating/expanding the
school scope and showing the base name, the Course Base table (SGMBSE) for validating/
expanding the course scope and showing the base description, the User Profile file
(MENUPRF) for the internal user number used in the SGM527 school-authority check, and
System Control (MENUCTL) for header text. The School User Access file (SCHUAL) is declared
in the program but only referenced by commented-out code (modification 01032) -- it plays
no active role.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Base Selection | WRKDLC (private member via OVRDBF) | WSTORE (+ WDEPT) | Captures the school scope: one row per selected school ('Y') or per authorised school in the blank-all expansion ('A'); written by STC587 or by SST632 (multi-select); read by batch job STC588JQ (not staged) |
| Course Base Selection | WRKDPT (private member via OVRDBF) | ASNUM (+ zeroed dept/class fields) | Captures the course scope: one row per selected base ('Y'), or one row per base in the blank-all expansion; read by batch job STC588JQ (not staged) |
| School Base | TBLSTR | STRNUM | Validate a specific entry; scan-and-authorise the blank-all expansion; display the base name |
| Course Base | SGMBSE | SGBNUM | Validate a specific entry; scan for the blank-all expansion; display the base description |
| User Profile | MENUPRF | MENPRF | Internal user number (INUSR#) passed to SGM527 |
| System Control | MENUCTL | (chained on key 1) | Screen header (system name, footer) |
| School User Access (dormant) | SCHUAL | SCHNUM + STRNUM | Declared in the F-spec; only touched by commented-out code -- no active role |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. The selection
> entities are written by this module and read by the (unstaged) batch job; all other
> relationships are read references.

### Figure 1 -- Selection Work Files and Reference Lookups

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_BASE_SELECTION {
        number StoreNumber PK
        string SelectionModeMarker "Y selected or A all-authorised"
        number BillingDept "unused by this module"
    }
    COURSE_BASE_SELECTION {
        number CourseBaseNumber PK
        number Dept "zeroed"
        number SubDept "zeroed"
        number Class "zeroed"
        number SubClass "zeroed"
        string SelectionModeMarker "Y written by this module"
    }
    SCHOOL_BASE {
        number BaseNumber PK
        string BaseName
    }
    COURSE_BASE {
        number BaseNumber PK
        string BaseDescription
    }
    TEACHING_HOURS_SUMMARY_JOB {
        number MonthAsAt "YYYYMM"
        string ReportFlagByTeacher
        string ReportFlagBySchoolCourse
        string ReportFlagByCourseSchool
        string SelectionMemberName
    }
    SCHOOL_BASE_SELECTION }o--|| SCHOOL_BASE : "selects"
    COURSE_BASE_SELECTION }o--|| COURSE_BASE : "selects"
    TEACHING_HOURS_SUMMARY_JOB ||--o{ SCHOOL_BASE_SELECTION : "reads via member"
    TEACHING_HOURS_SUMMARY_JOB ||--o{ COURSE_BASE_SELECTION : "reads via member"
    SCHOOL_BASE_SELECTION }o--|| USER_PROFILE : "authority filtered by SGM527"
```

> **Note:** USER_PROFILE (MENUPRF) and SYSTEM_CONTROL (MENUCTL) are shared reference files
> used for the authority check and header display; they are documented in Sections 3.5-3.6
> and shown only where behaviour depends on them. The School User Access entity (SCHUAL)
> is dormant (commented-out code only) and is documented in Section 3.7 but omitted from
> the diagram.

---

## 3. Entity Definitions

### 3.1 School Base Selection (WRKDLC, private member)

**Purpose:** One record per school base included in the run. The physical file's DDS text
is 'Delivery Charge Work File' -- a general-purpose work file reused for this module.
Accessed through the OVRDBF member created by STC587CL (MBRGET/ADDMBR); the member name is
passed to batch job STC588JQ. Deleted (ZAPMBR) if the user cancels.
Field names evidenced from WRKDLC.pf (staged _SUBPROGRAMS) and STC587.RPG usage.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Store Number | WSTORE | Numeric 3,0 | Key (with WDEPT) -- the school base number selected for the run |
| Selection Mode Marker | (field name MTRNUM in program code; not present in the staged WRKDLC.pf definition -- see Section 6) | Character 1 | 'Y' = individually selected; 'A' = added by the blank-all authorised-schools expansion; 'N' = not selected |
| Billing Dept | WDEPT | Numeric 3,0 | Second key field; not set by this module (defaults to zero) |
| Total Charges / Type D / Type T / Type O Charges | WCHARG, WCAMTD, WCAMTT, WCAMTO | Numeric 9,2 | Charge fields of the shared work file; not used by this module |

### 3.2 Course Base Selection (WRKDPT, private member)

**Purpose:** One record per course base included in the run. The physical file's DDS text
is 'Vendor/Dept/Sub Dept as Key'; its fields reference the INVMST layout (REF(INVMST)).
Same private-member mechanism as Section 3.1.
Field names confirmed from WRKDPT.pf (staged _SUBPROGRAMS) and STC587.RPG usage.

| Business Field Name | Physical Field | Type (per INVMST reference) | Business meaning |
|---|---|---|---|
| Course Base Number | ASNUM | Numeric (vendor number per INVMST) | Key (first of six) -- the course base number selected for the run; written from SGMBSE.SGBNUM |
| Dept | IDEPT | Numeric | Key part; zeroed by this module |
| Sub Dept | ISDEPT | Numeric | Key part; zeroed by this module |
| Class | ICLAS | Numeric | Key part; zeroed by this module |
| Sub Class | ISCLAS | Numeric | Key part; zeroed by this module |
| Item Number | INUMBR | Numeric | Key part; not set by this module (defaults to zero) |
| Selection Mode Marker | (field name MCRBSE in program code; not present in the staged WRKDPT.pf definition -- see Section 6) | Character 1 | 'Y' = set by this module when writing course-base rows |

### 3.3 School Base (TBLSTR)

**Purpose:** Register of school bases (MMS store table). Read-only. Chained to validate a
specific entry (name shown back to the user) and scanned in full for the blank-all
expansion (each store checked with SGM527 before writing).
Source: 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| School Base Number | STRNUM | Numeric 3,0 | Key -- 3-digit base number |
| School Base Name | STRNAM | Character 30 | Displayed beside the entered number |
| (other fields) | STADD1-4, STSHRT, commission fields, etc. | -- | Address/contact/status fields; not used by this module |

### 3.4 Course Base (SGMBSE)

**Purpose:** Register of course bases. Read-only. Chained to validate a specific entry
(description shown back to the user) and scanned in full for the blank-all expansion.
Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\SGMBSE.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | Key (composite: number, sub-base, category, sub-category) |
| Course Base Description | SGBBSD | Character 40 | Displayed beside the entered number |
| (other fields) | SGBSNM, SGBSTS, SGBCDT, etc. | -- | Short name and audit fields; not used by this module |

### 3.5 User Profile (MENUPRF)

**Purpose:** Maps the logged-in IBM i user profile to the internal user number (INUSR#)
passed as the first parameter of every SGM527 school-authority check. Zero if the user is
not found. Read-only.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Profile | MENPRF | Character 10 | Key -- IBM i user profile id |
| Internal User Number | MENUSR | Numeric 5,0 | First parameter of the SGM527 check |

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text. Accessed by chain on key 1.
Read-only. Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Centred name shown at the top of SCRN1 |
| Screen Title | CTLSCR | Character 78 | Footer title line (row 22) |

### 3.7 School User Access (SCHUAL) -- DORMANT

**Purpose:** Declared in the STC587 F-spec (01032 modification) but referenced only by
commented-out code: the old direct chain `KEYSTR CHAINSCHUAL` (replaced by the SGM527 call
in modification 01032C) appears as comment lines 319-320 and 398-399. No active read or
write. Included here for completeness only.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | Key part |
| Store Number | STRNUM | Numeric 3,0 | Key part |
| User Access Level | SCHALN | Numeric 1,0 | Access level |
| Default Flag | SCHDFS | Character 1 | Default-school flag |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints relevant to this module.

| ID | From (Business) | To (Business) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | School Base Selection | School Base | WRKDLC -> TBLSTR | Read-only reference | Confirmed | Each written selection row carries a school base number that exists in TBLSTR (single entry: CHAIN validation; blank-all: rows come from a full TBLSTR scan). |
| R-002 | Course Base Selection | Course Base | WRKDPT -> SGMBSE | Read-only reference | Confirmed | Each written selection row carries a course base number that exists in SGMBSE (single entry: CHAIN validation; blank-all: rows come from a full SGMBSE scan). |
| R-003 | School Base Selection | User Profile | WRKDLC <- SGM527(MENUPRF) | Read-only reference | Confirmed | Before any store row is written (blank-all expansion) or accepted (single entry), SGM527 is called with the internal user number (MENUPRF) and the school code; unauthorised stores are rejected (single) or skipped (blank-all). |
| R-004 | Teaching Hours Summary Job | School Base Selection / Course Base Selection | STC588JQ -> WRKDLC/WRKDPT member | Read (batch) | Not staged | Batch job TCH_SUM receives the month as at, the three report flags, and the private member name; it reads the selections from that member. Its processing is Unable to determine from source code (STC588JQ not staged). |
| R-005 | Teaching Hours Summary Job | Selection screen | STC588JQ <- STC587 | Application parameter | Confirmed | The job parameters (&ASYMC &REP1 &REP2 &REP3 &MBR1) are exactly the validated screen inputs plus the member name. |
| R-006 | Selection Screen | System Control | STC587 -> MENUCTL | Read-only reference | Confirmed | Header and footer text come from System Control; read once at program start. |
| R-007 | School Base Selection | School User Access (dormant) | SCHUAL | Commented-out only | Dormant | The 01032-era direct SCHUAL chain is commented out in current source; the file plays no active role. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Private member per session | STC587CL creates one member (MBRGET) and overrides both work files (OVRDBF) before calling STC587; the member name travels to the batch job as a parameter. Concurrent users never share selection data. |
| Two selection files, one purpose | WRKDLC carries the school scope, WRKDPT the course scope. Both are shared general-purpose work files reused beyond their original DDS purpose. |
| Marker semantics | School rows: 'Y' = individually selected, 'A' = added by the blank-all authorised-schools expansion. Course rows: 'Y' for every row (single or all). The marker fields themselves are not present in the staged .pf definitions (see Section 6). |
| Multi-select bypass | With F3/F4 multi-select active, SST632/SST681 write the selection members directly (SST632 clears WRKDLC first); STC587 skips its own writes (indicators 22/24) and only unlocks WRKDPT after the calls. |
| Authority model | School scope is authority-filtered via SGM527 (user + school); course scope is not authority-checked at all. |
| Cancel cleanup | On F1 the members are deleted (ZAPMBR) -- no orphan selection data survives a cancelled session. |
| Numeric dates | Month as at is a 6-digit numeric (YYYYMM); run-at date/time are 8/6-digit numerics (DDMMYYYY / HHMMSS) converted through the shared date utilities (DAT505/IDATE/DATCHG) before comparison. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STC588JQ not staged | The batch job that consumes the selection members is not in the source inventory; the end-to-end data flow cannot be documented beyond the job parameters. | High for migration of the report itself; the selection model above is complete for the interactive half. |
| SST681 not staged | The multi-select course base program is not staged; its writes to the course selection member are inferred from the F3/F4 indicator pattern and SST632's analogous behaviour. | Medium -- course multi-select behaviour cannot be fully verified. |
| Marker/result fields undefined in staged source | MTRNUM, MCRBSE, OUTCDA, INUSR#, QNUSR#, QTRNUM are used by STC587.RPG but have no D-spec section in the staged listing and are not fields of the staged WRKDLC/WRKDPT/MENUPRF definitions. Unable to determine from source code where they are defined. | Medium -- the exact work-file record layout used at runtime may differ from the staged .pf files. |
| WRKDPT field widths | WRKDPT.pf references INVMST (ASNUM as a 6-position vendor number); the screen accepts a 3-digit course base number. The zero-padded write into a 6-position key is consistent but the width mapping is inferred. | Low. |
| Reference files are shared | TBLSTR, SGMBSE, MENUCTL, MENUPRF and the two work files must exist in the target environment. | Low-risk dependencies but must be present. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Selection work files, summary job, and reference lookups |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2, business-term entity names). |

---

*End of STC587 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of STC587.RPG, STC587CL.CLP, WRKDLC.pf and WRKDPT.pf (_SUBPROGRAMS), TBLSTR.pf and MENUPRF.pf (_SUBPROGRAMS), SGMBSE.pf and MENUCTL.pf (SGM537 folder), SCHUAL.pf (_SUBPROGRAMS).*
*STC588JQ and SST681 were NOT staged -- batch consumption of the selection members is noted as Unable to determine from source code.*