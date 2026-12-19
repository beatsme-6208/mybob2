# Enrolment Student/Class Count
## Entity Relationship Diagram (Business View)
> **Module:** Enrolment Student/Class Count (SST643CL / SST643 / SST641JQ / SST641)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged), BIBASSRC/CTLSRC (shared utilities)
> **Physical Files:** SENENR, MENUPRF, SCHUCT, SCHCPD, SCHUAL (unused), TBLSTR, SGMBSE, MENUCTL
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
Diagram File Index
Version History

## 1. Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| Enrolment Summary | SENENR | (via query) School, Base, Course, Level, Type | Read-only; monthly student/class counts per combination, filtered to the report month, status ACTIVE, blank age group |
| Menu User Preference | MENUPRF | User ID | Read-only; maps running user ID to numeric user number |
| User Store Access | SCHUCT | User number | Read-only; user must exist, otherwise no data is printed; carries the access-level marker |
| User Base Access | SCHCPD | User number + Base | Read-only; per-user authorised base list (applies when base-level) |
| User School Access | SCHUAL | User number + School | NOT consulted in current code (lookup commented out 22/02/2012) |
| School | TBLSTR | School number | Read-only; school names for report headers |
| Course Base | SGMBSE | Base number | Read-only; base descriptions for the base reports |
| System Control | MENUCTL | Control Code (key 1) | Read-only; system name for screen/report headers |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_SUMMARY {
        numeric EnrolmentMonth "YYYYMM, the month the counts apply to"
        string Status "ACT, TRM, TFS, CMP, GRD, COV, TFT, NWI, RJN"
        string AgeGroup "blank for standard enrolments; C/T/A for age groups"
        string School "School code, part of the report grouping"
        string Base "Course base code, part of the report grouping"
        string Course "Course number, part of the report grouping"
        numeric Level "Course level 00 to 12"
        string Type "Enrolment type"
        numeric StudentCount "Active students for the combination"
        numeric ClassCount "Active classes for the combination"
        string InOut "In/out marker, I or O"
    }
    SCHOOL {
        string SchoolNumber "Key"
        string SchoolName "Shown in the report school header"
    }
    COURSE_BASE {
        string BaseNumber "Key"
        string BaseDescription "Shown in the base reports"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number used by the access files"
    }
    USER_STORE_ACCESS {
        numeric UserNumber "Key part 1"
        string SubBaseLimit "Access level marker, A means base-level"
    }
    USER_BASE_ACCESS {
        numeric UserNumber "Key part 1"
        string Base "Key part 2, an authorised base"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        string School "Key part 2, not consulted in current code"
    }
    SYSTEM_CONTROL {
        string ControlCode "Key of the control record"
        string ControlText "System name shown in headers"
    }
    ENROLMENT_SUMMARY }o--|| SCHOOL : "school of"
    ENROLMENT_SUMMARY }o--|| COURSE_BASE : "base of"
    MENU_USER_PREFERENCE ||--o| USER_STORE_ACCESS : "user number"
    USER_STORE_ACCESS ||--o{ USER_BASE_ACCESS : "authorised bases"
    USER_SCHOOL_ACCESS }o..|| USER_STORE_ACCESS : "obsolete school list, unused"
```

Note: the access entities are independent of the enrolment data; they restrict
which ENROLMENT_SUMMARY records the report program prints for the running user.
USER_SCHOOL_ACCESS is shown dotted because the lookup that would use it is
commented out in the current source.

## 3. Entity Definitions

### 3.1 Enrolment Summary (SENENR)

The monthly enrolment summary maintained by the enrolment count refresh
(SEN505). One record per (month, status, school, base, course, level, type,
age group) combination with student and class counts. The physical file
definition is NOT staged; the field list below is derived from the OPNQRYF
selection string, the RPG I-spec mapping and the report fields.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Enrolment Month (SFEYMN) | 6-numeric YYYYMM | The month the counts apply to |
| Enrolment Status (SFESTS) | 3-char | ACT active, TRM terminated, TFS, CMP completed, GRD graduated, COV cover, TFT, NWI new intake, RJN rejoined |
| Age Group (SFEAGC) | 8-char | Blank for standard enrolments; C children, T teenager, A adult |
| School (SFELID) | 3-numeric | School code |
| Base (SFEBSE) | 3-numeric | Course base code |
| Sub-base (SFESBS) | numeric | Sub-base within the base |
| Category (SFECAT) | char | Enrolment category |
| School Category (SFESCT) | char | School category marker |
| Course (SFECSN) | 8-char | Course number |
| Level (SFELVL) | numeric | Course level 00-12 |
| Type (SFETYP) | char | Enrolment type |
| In/Out (SFESIO) | 1-char | I in, O out |
| Student Count (SFESCN) | numeric | Students for the combination |
| Class Count (SFECCN) | numeric | Classes for the combination |
| Registration (SFEREG) | char | Registration marker |
| Destination (SFEDST) | char | Destination marker |

### 3.2 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School Number (STRNUM) | 3-numeric | Key; the school code used on enrolment records |
| School Name (STRNAM) | char | Name printed in the school header of each report section |

### 3.3 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| Base Number (SGBSE) | 3-numeric | Key; the base code used on enrolment records |
| Base Description (SGBBSD) | char | Description printed in the by-course-base reports |

### 3.4 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | 5-numeric (user ID from the job) | Key; identifies the user |
| User Number (MENUSR) | 5-numeric | Numeric user number carried into the store/base access files |

### 3.5 User Store Access (SCHUCT)

Definition not staged; fields inferred from usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | 5-numeric | Key; the numeric user number |
| Sub-Base Limit (SUSBSL) | 1-char | Access level marker; 'A' means the user is limited to an authorised base list |

### 3.6 User Base Access (SCHCPD)

Definition not staged; fields inferred from usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | 5-numeric | Key part 1 |
| Base | 3-numeric | Key part 2; one record per authorised base |

### 3.7 User School Access (SCHUAL) -- unused

Definition staged in another module folder (SST930); in this module the file
spec and the chain that would use it are commented out (22/02/2012). No fields
are read from it by the current code.

### 3.8 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text (CTLCTR) | character | System name shown in the screen/report header |

## 4. Relationship Descriptions

- ENROLMENT_SUMMARY references SCHOOL by the school code and COURSE_BASE by the
  base code (report header lookups; no physical key relationship is visible in
  the staged source).
- MENU_USER_PREFERENCE is chained once by the running user ID to obtain the
  numeric user number; that number keys USER_STORE_ACCESS and USER_BASE_ACCESS.
- USER_BASE_ACCESS holds one row per authorised base for a base-level user; the
  report program chains it per record (user + record base) when the user is
  base-level.
- USER_SCHOOL_ACCESS was historically the per-user school list; the lookup is
  commented out, so it has no runtime relationship in the current code. School
  authorisation comes from the SGM527 utility instead.
- All relationships are read-only for this module.

## 5. Key Design Notes

- The report data (ENROLMENT_SUMMARY) is fully separated from the access data:
  the job query defines WHAT months/statuses to report, and the access files
  define WHO may see WHICH records.
- The access chain is user ID -> user number -> store record -> (base list):
  a user without a store record gets a footers-only report rather than an error.
- Because the school check is a per-record utility call (SGM527) rather than a
  data lookup, the effective "authorised schools" of a user is not stored in any
  file this module can show.

## 6. Known Gaps and Migration Notes

- SENENR, SCHUCT and SCHCPD definitions are Not found in staging: field types,
  lengths and key structures are inferred from usage; anything not observable is
  "Unable to determine from source code."
- The SGM527 school-authority source data is outside the staged source (utility
  in the shared library); the table it checks is not documented here.
- In a relational modernisation: enrolment_summary(month, status, age_group,
  school, base, course, level, type, student_count, class_count, in_out) with
  foreign keys to school and course_base; user_access(user_id, user_number,
  level, authorised_bases as a child table). The per-record SGM527 call becomes a
  join to a user_school_authorisation table.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD (Figure 1) | diagrams/fig4_erd.jpg | to be rendered separately; mermaid source in section 2 of this document |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, module S538 (SST643 family, 4-file batch set) |
