# Teacher Medical Reimbursement Enq
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Medical Reimbursement Enq (STC818; no CLP staged)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** STCMRE, STCMREL4, STCMST, TBLSTR, SGMBSE, MENUCTL, MENUPRF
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

The STC818 program is a read-only enquiry over the teacher medical reimbursement
entitlement records. The entitlement table is available through two physical files: STCMRE
(keyed by process month) and STCMREL4 (the same records keyed by teacher number and process
month); the program chooses the file based on whether a teacher number has been entered.
Supporting lookups are: the Teacher Master (STCMST) for teacher names, the School Base
table (TBLSTR) and Course Base table (SGMBSE) for base names on the detail screen, the
System Control file (MENUCTL) for header text, and the User Profile file (MENUPRF) to
resolve the internal user number used in the school-base authority check. No file is
written by this module.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Teacher Medical Reimbursement Entitlement Record | STCMRE (also STCMREL4, teacher-keyed) | Process Yr/Month (STCMRE); Teacher No + Process Yr/Month (STCMREL4) | Subject of the enquiry -- list and detail content (read only) |
| Teacher | STCMST | STCNUM (teacher number) | Resolve the teacher's name on rows and detail |
| School Base | TBLSTR | STRNUM (store/school number) | School base name on the detail screen |
| Course Base | SGMBSE | SGBNUM (course base number) | Course base description on the detail screen |
| User Profile | MENUPRF | MENPRF (user profile) | Internal user number for the authority check |
| System Control | MENUCTL | (chained on key 1) | Screen header (system name, footer) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names. This module is a
> read-only enquiry; all relationships are read references.

### Figure 1 -- Entitlement Record Enquiry References

> **Figure 1 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT {
        number ProcessYearMonth
        number TeacherNumber
        string EntitlementStatus
        decimal CappingAmount
        decimal PreviousCappingAmount
        date EntitlementFrom
        date EntitlementTo
        number AverageTeachingHours
        number TeachingHrsFromMonth
        number TeachingHrsToMonth
        number TeacherSchoolBase
        number TeacherCourseBase
        date TeacherJoinedDate
        date TeacherQuitDate
        date CreatedDate
        number CreatedTime
    }
    TEACHER {
        number TeacherNumber PK
        string FirstName
        string MiddleName
        string LastName
        date JoinedDate
        date QuitDate
        number SchoolBase
        number CourseBase
    }
    SCHOOL_BASE {
        number BaseNumber PK
        string BaseName
    }
    COURSE_BASE {
        number BaseNumber PK
        string BaseDescription
    }
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| TEACHER : "entitlement of"
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| SCHOOL_BASE : "teacher school base"
    TEACHER_MEDICAL_REIMBURSEMENT_ENTITLEMENT }o--|| COURSE_BASE : "teacher course base"
    TEACHER }o--|| SCHOOL_BASE : "based at"
    TEACHER }o--|| COURSE_BASE : "based at"
```

> **Note:** The User Profile and System Control entities are shared reference files used
> for the authority check and header display; they are documented in Section 3.5-3.6 and
> omitted from the diagram for readability.

---

## 3. Entity Definitions

### 3.1 Teacher Medical Reimbursement Entitlement Record (STCMRE / STCMREL4)

**Purpose:** One record per teacher per process month, holding the entitlement outcome of
the medical reimbursement run. STCMRE is keyed by process month; STCMREL4 carries the same
records keyed by teacher number and process month (record name remapped as TCMREL4 in the
F-spec). Read-only for this module.
Field names evidenced from STC818.RPG / STC818FM.DSPF usage; the formal .pf definitions
for STCMRE/STCMREL4 are not staged in this batch.

| Business Field Name | Physical Field | Type (as evidenced) | Business meaning |
|---|---|---|---|
| Process Year/Month | SMEPYM | Numeric 6,0 | Key (STCMRE) -- process month of the entitlement (YYYYMM) |
| Teacher Number | SMETCH | Numeric 5,0 | Key (STCMREL4, with SMEPYM) -- the teacher |
| Entitlement Status | SMEETS | Character 1 | Status code (e.g. "Y"); filtered on screen |
| Capping Amount | SMEAMT | Numeric 5,2 | Capping amount for the period |
| Previous Capping Amount | SMEPAM | Numeric 5,2 | Capping amount from the previous period |
| Entitlement From Date | SMESDT | Numeric 8,0 | Start date (stored YYYYMMDD, displayed DD/MM/YYYY) |
| Entitlement To Date | SMEEDT | Numeric 8,0 | End date (stored YYYYMMDD, displayed DD/MM/YYYY) |
| Average Teaching Hours | SMEHRS | Numeric 2,0 | Average hours over the measured period |
| Teaching Hrs From Month | SMEHSM | Numeric 6,0 | Start month of the hours period (YYYYMM) |
| Teaching Hrs To Month | SMEHEM | Numeric 6,0 | End month of the hours period (YYYYMM) |
| Teacher School Base | STCSTR | Numeric 3,0 | Teacher's current school base (from teacher master; used for the authority check and detail) |
| Teacher Course Base | TCBSE | Numeric 3,0 | Teacher's current course base (091219 change; earlier code used SMECBS, now commented out) |
| Teacher Joined Date | SMEJDT | Numeric 8,0 | Teacher's joined date (stored YYYYMMDD) |
| Teacher Quit Date | SMEQDT | Numeric 8,0 | Teacher's quit date (stored YYYYMMDD) |
| Created Date | SMECDT | Numeric 8,0 | Record creation date (stored YYYYMMDD) |
| Created Time | SMECTI | Numeric 6,0 | Record creation time |

### 3.2 Teacher (STCMST)

**Purpose:** Register of teacher records. Chained by the teacher number to resolve the
display name (built from the three name fields via ARR004). Read-only.
Source: 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Key -- 5-digit teacher number |
| First Name (Surname) | STFNAM | Character 12 | Part of the displayed name |
| Middle or Last Name | STLNAM | Character 16 | Part of the displayed name |
| Last or Maiden Name | STONAM | Character 16 | Part of the displayed name |
| Joined Date | STJDAT | Numeric 8,0 | Teacher's joined date |
| Quit Date | STQDAT | Numeric 8,0 | Teacher's quit date |
| School Base | STCSTR | Numeric 3,0 | Teacher's current school base |
| Course Base | STCBSE | Numeric 3,0 | Teacher's current course base |
| (other fields) | STEMIL, STCAD1-4, etc. | -- | Address/contact/demographic fields; not used by this module |

### 3.3 School Base (TBLSTR)

**Purpose:** Register of school bases (MMS store table). Chained by the school base number
to display the base name on the detail screen; blank if no match. Read-only.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| School Base Number | STRNUM | Numeric 3,0 | Key -- 3-digit base number |
| School Base Name | STRNAM | Character 30 | The base name (shown on the detail screen) |
| (other fields) | STADD1-4, STSHRT, etc. | -- | Address/contact/status fields; not used by this module |

### 3.4 Course Base (SGMBSE)

**Purpose:** Register of course bases. Chained by the course base number to display the
base description on the detail screen; blank if no match. Read-only.
Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\SGMBSE.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | Key (composite key: number, sub-base, category, sub-category) |
| Course Base Description | SGBBSD | Character 40 | The base description (shown on the detail screen) |
| Course Base Short Name | SGBSNM | Character 8 | (not used by this module) |
| (other fields) | SGBSTS, SGBCDT, etc. | -- | Status and audit fields; not used by this module |

### 3.5 User Profile (MENUPRF)

**Purpose:** Maps the logged-in IBM i user profile to the internal user number used as the
first parameter of the SGM527 school-base authority check. Read-only.
Source: 01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User Profile | MENPRF | Character 10 | Key -- IBM i user profile id |
| Internal User Number | MENUSR | Numeric 5,0 | Used in the per-record authority check; zero if the user is not found |

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and footer.
Accessed by chain on key 1. Read-only.
Source: 01_SOURCE_FILE\SGM537_Course_Base_Administration\MENUCTL.pf (shared control file).

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Centred name shown at the top of SCRN1/SCRN4 |
| Screen Title | CTLSCR | Character 78 | Footer title line (rows 21-22) |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints relevant to this module.

| ID | From (Business) | To (Business) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Entitlement Record | Teacher | STCMRE/STCMREL4 -> STCMST | Read-only reference | Confirmed | The row chains Teacher (STCMST) on SMETCH = STCNUM to build the teacher name; blank name if not found. |
| R-002 | Entitlement Record | School Base | STCMRE -> TBLSTR | Read-only reference | Confirmed | The detail screen chains School Base (TBLSTR) on the record's school base (STCSTR) to display the name; blank if not found. |
| R-003 | Entitlement Record | Course Base | STCMRE -> SGMBSE | Read-only reference | Confirmed | The detail screen chains Course Base (SGMBSE) on the record's course base (TCBSE) to display the description; blank if not found. |
| R-004 | Teacher | School Base / Course Base | STCMST -> TBLSTR / SGMBSE | Reference (context) | Confirmed (definition) | The teacher master carries the teacher's current school/course base; after the 091219 change the entitlement record's bases are taken from the teacher master, so these stay consistent with the teacher. |
| R-005 | Authority Check | User Profile | STC818 -> MENUPRF + SGM527 | Read-only reference | Confirmed | The internal user number (MENUPRF) and the record's school base (STCSTR) are passed to SGM527; unauthorised rows are skipped. |
| R-006 | Enquiry Screen | System Control | STC818 -> MENUCTL | Read-only reference | Confirmed | Header and footer text come from System Control (MENUCTL). Read once at program start. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Dual-keyed entitlement table | The same entitlement data is accessed through STCMRE (month key) or STCMREL4 (teacher + month key). The program switches files in NEWOPT based on whether a teacher number is set. |
| Read-only module | Every file is opened in inquiry mode; the only UPDATE statements act on the in-memory subfile (select markers). |
| Record-level security | Row visibility depends on the SGM527 school-base authority check (internal user number + record school base). Rows are silently omitted, not flagged. |
| Numeric dates | Date values are 8-digit numerics (YYYYMMDD) and month values 6-digit numerics (YYYYMM); display conversion uses the shared DAT507 utility. |
| Two source tables for names | School base names come from TBLSTR (MMS store table) and course base descriptions from SGMBSE -- the same number ranges are used for both base concepts in this module. |
| School base from teacher master | Since the 091219 modification the record's school/course base shown (and checked) is the teacher's current base (STCSTR/TCBSE), not the base frozen at run time (the earlier SMECBS path is commented out). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMRE / STCMREL4 definitions not staged | The formal file definitions (field order, exact lengths, key definitions) were not confirmed from staged .pf files; fields are evidenced from program/screen usage. | Data migration for these tables needs the .pf files before it is final. |
| No CLP staged | The entry path (menu option, any wrapper logic) is Unknown. | Low impact on the data model; affects access documentation. |
| Reference files are shared | STCMST, TBLSTR, SGMBSE, MENUCTL and MENUPRF are shared files and must exist in the target environment. | Low-risk dependencies but must be present. |
| Authority check is silent | Omitted rows leave no audit or user-visible trace. | Behavioural risk for users; see the Business Rules Wiki. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 1 | Entitlement record enquiry references (Entitlement Record, Teacher, School Base, Course Base) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2, business-term entity names). |

---

*End of STC818 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of STC818.RPG, STC818FM.DSPF, STCMST.pf (SST930 folder), TBLSTR.pf and MENUPRF.pf (_SUBPROGRAMS), SGMBSE.pf and MENUCTL.pf (SGM537 folder).*
*STCMRE.pf / STCMREL4.pf were NOT staged -- entitlement field evidence is from program usage; Unable to determine from source code where noted.*
