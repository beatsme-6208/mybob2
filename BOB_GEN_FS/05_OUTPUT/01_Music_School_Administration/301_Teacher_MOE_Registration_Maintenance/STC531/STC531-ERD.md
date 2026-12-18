# Teacher MOE Registration Maint
## Entity Relationship Diagram (Business View)

> **Module:** Teacher MOE Registration Maint (STC531CL / STC531)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMOE, STCMST, SGMCCT, SGMCCTL, TBLSTR, MENUCTL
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

Six database files are accessed by the STC531 module. The central entity is the
**Teacher MOE Registration** record (STCMOE). The other files are read-only reference
masters used for validation and name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Teacher MOE Registration | STCMOE | SCSRC | 4-part key: Teacher Number, School Number, Course Number, MOE date (YMD) | Central -- browsed (roll keys), existence-checked on Cmd07; all writes delegated to STC532 |
| Teacher Master | STCMST | SCSRC | Teacher Number (STCNUM) | Validation of teacher number; source of the three name parts |
| Course Master | SGMCCT | SCSRC | Course Number (SGCNUM) | Course description/number resolution from course number |
| Course Short Name Lookup | SGMCCTL | SCSRC | Course Short Name (SGCSNM) -- logical file over SGMCCT | Validation of the Course Short Name entered by the user |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store Number (STRNUM) | Validation of the Str/School Number; school name |
| System Control | MENUCTL | CTLSRC | (accessed by position, key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: MOE Registration and Reference Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MOE_REGISTRATION {
        numeric TeacherNumber FK
        numeric SchoolNumber FK
        numeric CourseNumber FK
        numeric MOEEffectiveDate
        numeric MOEDateKey
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string MiddleLastName
        string OtherName
    }
    COURSE_MASTER {
        numeric CourseNumber PK
        string CourseShortName
        string CourseDescription
        numeric CourseBaseNumber
        string RecordStatus
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string AddressLine1
        string ShortName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MOE_REGISTRATION }o--|| TEACHER_MASTER : "registered by teacher"
    TEACHER_MOE_REGISTRATION }o--|| SCHOOL_MASTER : "registered at school"
    TEACHER_MOE_REGISTRATION }o--|| COURSE_MASTER : "registered for course"
    COURSE_MASTER ||--|| COURSE_MASTER : "short name lookup view SGMCCTL"
    SYSTEM_CONTROL ||--o{ TEACHER_MOE_REGISTRATION : "screen header for"
```

> **Rendering note:** the self-relationship line represents the SGMCCTL logical file,
> which is a short-name-keyed view over the Course Master (SGMCCT); it is not a physical
> second table.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where known, data type,
key designation, and a note. Fields marked "Unable to determine from source code" are not
provable from the staged sources.

---

### 3.1 Teacher MOE Registration (STCMOE)

**Purpose:** The central data store. Each record registers a teacher's MOE course
registration for a school and course, effective from a given date. STC531 only reads this
file (browse and existence check); STC532 performs the writes.

> **Gap:** the STCMOE physical file source is not staged. The fields below are those
> provable from STC531.RPG usage only. Full record layout: Unable to determine from
> source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | Key 1 (inferred from KLIST order) | References Teacher Master (STCMST.STCNUM) |
| School Number | STRNUM | Numeric 3,0 | Key 2 (inferred) | References School Master (TBLSTR.STRNUM) |
| Course Number | STMCRS | Numeric 6,0 | Key 3 (inferred) | References Course Master (SGMCCT.SGCNUM) |
| MOE Date (displayed) | STMSDT | Numeric 8,0 | -- | YYYYMMDD; displayed on screen as DD/MM/YYYY after DAT507 conversion |
| MOE Date (4th key) | Unable to determine from source code | Numeric 8,0 (inferred) | Key 4 (inferred) | Used in the KLIST chain together with TCHNUM, SCH#, CRSNUM |

**Key design facts:**
- The 4-part chain key (KLIST TCHMOE) is built from Teacher Number, School Number, Course
  Number, and an 8-digit YMD date.
- The file has no explicit key definition in the staged source; key order inferred from
  the KLIST.
- No delete is performed in this module.

---

### 3.2 Teacher Master (STCMST)

**Purpose:** Register of teachers. Read-only in this module. STC531 chains it to validate
the Teacher Number and reads the three name parts, which SST508 concatenates into the
40-character display name.
Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | STCNUM | Numeric 5,0 | PK | Unique identifier |
| First Name (Surname) | STFNAM | Character 12 | -- | Name part 1 for SST508 |
| Middle or Last Name | STLNAM | Character 16 | -- | Name part 2 for SST508 |
| Last or Maiden Name | STONAM | Character 16 | -- | Name part 3 for SST508 |
| Address Text 1 (Block) | STCAD1 | Character 30 | -- | Not used by STC531 |
| Address Text 2 (Unit) | STCAD2 | Character 30 | -- | Not used by STC531 |
| Address Text 3 (Street) | STCAD3 | Character 30 | -- | Not used by STC531 |
| Address Text 4 (Building) | STCAD4 | Character 30 | -- | Not used by STC531 |
| Postal Code | STPOST | Character 9 | -- | Not used by STC531 |
| Home Tel Number | STTELH | Character 20 | -- | Not used by STC531 |
| Office Tel Number | STTELF | Character 20 | -- | Not used by STC531 |
| Other Tel Number | STTELO | Character 20 | -- | Not used by STC531 |
| Pager Number | STPAGR | Character 20 | -- | Not used by STC531 |
| E-mail Address | STEMIL | Character 80 | -- | Not used by STC531 |
| Gender Code | STGENC | Character 1 | -- | Not used by STC531 |
| Marital Status Code | STMARG | Character 1 | -- | Not used by STC531 |
| Nationality Code | STNATL | Character 3 | -- | Not used by STC531 |
| Race Code | STRACE | Character 3 | -- | Not used by STC531 |
| Identity Number | STNRIC | Character 9 | -- | Not used by STC531 |
| Birth Date | STBDAT | Numeric 8,0 | -- | YYYYMMDD; not used by STC531 |
| Occupation Code | STOCCU | Character 3 | -- | Not used by STC531 |
| Highest Education Level | STHLVL | Numeric 3,0 | -- | Not used by STC531 |
| Joined Date | STJDAT | Numeric 8,0 | -- | YYYYMMDD; not used by STC531 |
| Quit Date | STQDAT | Numeric 8,0 | -- | YYYYMMDD; not used by STC531 |
| Rejoin Date | STRDAT | Numeric 8,0 | -- | YYYYMMDD; not used by STC531 |
| School Base | STCSTR | Numeric 3,0 | -- | Not used by STC531 |
| Course Base | STCBSE | Numeric 3,0 | -- | Not used by STC531 |
| Teacher Base Company | STBSCO | Numeric 3,0 | -- | Not used by STC531 |
| Master Creation Date | STMSCD | Numeric 8,0 | -- | YYYYMMDD |
| Master Creation Time | STMSCH | Numeric 6,0 | -- | HHMMSS |
| Master Creation By | STMSCM | Numeric 5,0 | -- | School User number |
| Master Updated Date | STMSUD | Numeric 8,0 | -- | YYYYMMDD |
| Master Updated Time | STMSUH | Numeric 6,0 | -- | HHMMSS |
| Master Updated By | STMSUM | Numeric 5,0 | -- | School User number |

---

### 3.3 Course Master (SGMCCT)

**Purpose:** Register of courses. Read-only in this module. STC531 chains it twice: once
by Course Short Name (through the SGMCCTL logical file) to validate the entered short
name and obtain the course number, and once by Course Number to refresh the description
and short name.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCT.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | SGCNUM | Numeric 6,0 | PK | Unique identifier |
| Course Base Number | SGBNUM | Numeric 3,0 | -- | Not used by STC531 |
| Sub-Base Number | SGBSBS | Numeric 3,0 | -- | Not used by STC531 |
| Category Number | SGBCAT | Numeric 3,0 | -- | Not used by STC531 |
| Sub-Category Number | SGBSCT | Numeric 3,0 | -- | Not used by STC531 |
| Course Description | SGCDSC | Character 40 | -- | Displayed on SCRN1 |
| Course Short Name | SGCSNM | Character 8 | -- | Entered by user; key of SGMCCTL view |
| Course Payment Type | SGCPTY | Character 1 | -- | Not used by STC531 |
| Fee Term Code | SGCFTM | Numeric 2,0 | -- | Not used by STC531 |
| Course Maximum Level | SGCMLV | Numeric 2,0 | -- | Not used by STC531 |
| Course Type | SGCTYP | Character 2 | -- | Not used by STC531 |
| Course MOE Registered Flag | SGCREG | Character 1 | -- | Not read by STC531 (staged source) |
| Royalty Vendor No | SGCROY | Numeric 6,0 | -- | Not used by STC531 |
| Record Status | SGCSTS | Character 1 | -- | A=Active, I=Inactive; not checked by STC531 |
| Course Master Created Date | SGCCDT | Numeric 8,0 | -- | YYYYMMDD |
| Course Master Created Time | SGCCTI | Numeric 6,0 | -- | HHMMSS |
| Course Master Created By | SGCCID | Numeric 5,0 | -- | |
| Course Master Last Updated Date | SGCUDT | Numeric 8,0 | -- | YYYYMMDD |
| Course Master Updated Time | SGCUTI | Numeric 6,0 | -- | HHMMSS |
| Course Master Updated By | SGCUID | Numeric 5,0 | -- | |

**Course Short Name Lookup (SGMCCTL):** logical file, UNIQUE, PFILE(SGMCCT), keyed on
SGCSNM (Character 8). Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCTL1.lf`. STC531 opens it
with the key renamed to CRSTBL and chains it to validate the Course Short Name.

---

### 3.4 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only in this module.
STC531 chains it to validate the Str/School Number and to display the school name.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged copy). Only the fields used by
STC531 are listed; the file contains many additional retail-management fields (address,
phone, tax, warehouse, etc.).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 (signed) | PK | The Str/School Number on the screen |
| Store Name | STRNAM | Character 30 | -- | Displayed as school name on SCRN1 |
| Short Name | STSHRT | Character 8 | -- | Not used by STC531 |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1.
Accessed as a single control record (chain on key 1). Read-only.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Displayed in SCRN1 header row 1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at SCRN1 row 21 |
| Fastpath Users 01-05 | CTLUS1..CTLUS5 | Character 10 | Not used by STC531 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher MOE Registration | Teacher Master | STCMOE -> STCMST | Many-to-one, read-only | Confirmed | STC531 chains the Teacher Master by Teacher Number before save and during browse. Name parts are concatenated by SST508 for display. |
| R-002 | Teacher MOE Registration | School Master | STCMOE -> TBLSTR | Many-to-one, read-only | Confirmed | STC531 chains the School Master by Store Number before save and during browse. School name shown on SCRN1. |
| R-003 | Teacher MOE Registration | Course Master | STCMOE -> SGMCCT | Many-to-one, read-only | Confirmed | The Course Number on the registration references the Course Master. STC531 resolves number/description from the Course Short Name the user enters. |
| R-004 | Course Master | Course Short Name Lookup | SGMCCT -> SGMCCTL | One-to-one (view) | Confirmed | SGMCCTL is a UNIQUE logical file over SGMCCT keyed by Course Short Name. STC531 uses it to validate the short name and return the course number. |
| R-005 | Teacher MOE Registration | System Control | STCMOE -> MENUCTL | n/a (screen header) | Confirmed | SCRN1 displays the centred system name and screen title from System Control. Read at program startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| 4-part composite lookup key | The MOE registration is addressed by Teacher Number + School Number + Course Number + MOE date (YMD). The same teacher/school/course can therefore carry several registrations distinguished only by date. |
| No writes in this module | STC531 never writes STCMOE. All insert/update work is delegated to STC532 (source not staged). The file is opened read-only (IF) in STC531. |
| Key field order inferred | The KLIST in STC531 (TCHNUM, SCH#, CRSNUM, EFDTE1) implies the chain key order, but the STCMOE file definition is not staged, so the physical key definition is not confirmed. |
| Short-name-driven course entry | Users enter the Course Short Name (max 8 characters); the system derives the Course Number. Entering a course number directly is not possible. |
| Sequential browse | Roll keys use SETOF/READ and SETOF/READP (sequential access), not keyed access -- fine for small files, O(n) per reposition for large ones. |
| Display dates converted at runtime | All stored dates are 8-digit YYYYMMDD numerics; DAT507 converts to/from the DD/MM/YYYY screen format. |
| Search entries reuse the same lookup | Cmd03 (MOE search, STC533) and Cmd04 (teacher search, STC501) are active in the source. A Cmd03 pick jumps straight to the save (STC532, update); a Cmd04 pick only fills the Teacher Number. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCMOE file definition not staged | The physical file source for the central entity is absent from staging. Full layout, all key definitions, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| Save program STC532 not staged | All writes to the central entity happen in a program whose source is unavailable. | Cannot verify write-side validation, audit fields, or uniqueness handling |
| Search program STC533 / listing STC534 not staged | The MOE search (Cmd03, STC533) and print (Cmd05, STC534) targets are both actively called but their source is unavailable. | Search layout and print layout cannot be re-implemented from staging alone |
| No database-level referential integrity | R-001 to R-003 are application-enforced. Direct database operations can create MOE registrations with invalid teacher/school/course references. | Data integrity risk |
| No status/validity field used | STC531 does not check course record status (SGCSTS) or any teacher status before registering. | Stale or inactive references may be registered |
| Shared date utilities | DATE10, DAT507, and SGM525 are external shared programs required for date display, conversion, and validation. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: MOE Registration and reference masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for STC531 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of STC531 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: STCMST.pf, SGMCCT.pf, SGMCCTL1.lf, TBLSTR.pf, MENUCTL.pf*
*STCMOE layout partially inferred from STC531.RPG (file source not staged)*
*Document standard: Business View v2 | December 2026*
