# LMS Course Unit ID Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** LMS Course Unit ID Maintenance (SGM732CL / SGM732)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (reference tables)
> **Physical Files:** SLMCCT, SGMCCU (via SGMCCUL1), SLMCCB (via SLMCCBL1), SCHUSR, MENUPRF, MENUCTL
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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

Six database files are accessed by the SGM732 module family. The central entity is the
**LMS Course Unit** record (SLMCCT). The other files play supporting, reference, or guard
roles.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | SLCNID (8A) | Central -- created, read, updated by SGM732 on SCRN2 (auto-locked on edit) |
| Course Unit | SGMCCU (via SGMCCUL1) | SGUNUM (6,0) | Reference -- the standard course unit that each LMS Course Unit ID maps to; read-only |
| LMS Course Unit Book | SLMCCB (via SLMCCBL1) | (not staged; accessed by LMS Course Unit ID) | Guard -- an Active book for the same ID blocks setting the record Inactive |
| School User | SCHUSR | SCHNUM (5,0) | Access control (via SGM580) and audit name resolution on SCRN2 |
| Menu User Preference | MENUPRF | MENPRF (10A, IBM i user ID) | Resolves the IBM i user ID to the 5-digit user number recorded in the audit trail |
| System Control | MENUCTL | (positional, chain on 1) | Screen header text shown on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

### Figure 4 -- LMS Course Unit ID Maintenance Entity Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        string LmsCourseUnitId PK
        string Description
        string CourseUnitCode FK
        string Abbreviation
        string LmsClassType
        char Status
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedByUserNo
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedByUserNo FK
    }
    COURSE_UNIT {
        numeric CourseUnit PK
        numeric CourseNumber
        numeric LevelNumber
        char ClassType
        string Description
        string ShortName
        numeric NextCourseUnit
        char CertificateType
    }
    LMS_COURSE_UNIT_BOOK {
        string LmsCourseUnitId FK
        char BookStatus
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
        string Password
    }
    MENU_USER_PREFERENCE {
        string UserProfile PK
        numeric UserNumber FK
        string DefaultMenu
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has unit books"
    LMS_COURSE_UNIT }o--|| COURSE_UNIT : "maps to course unit"
    LMS_COURSE_UNIT }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE }o--o| SCHOOL_USER : "resolves to user number"
```

> **Note:** The LMS Course Unit Book link is a status guard, not a cascade -- an Active
> book (BookStatus 'A') for the same LMS Course Unit ID prevents the parent record from
> being set Inactive. There is no delete of books from this module.

---

## 3. Entity Definitions

### 3.1 LMS Course Unit (SLMCCT)

**Purpose:** The central data store for LMS Course Unit IDs. Each record maps one 8-character
LMS Course Unit ID to a standard Course Unit and carries the LMS-specific attributes.
Maintained on SCRN2 (DDS record format: SCRN2).
Source: physical file definition NOT staged; fields confirmed from SGM732.RPG usage and
SGM732FM.DSPF field definitions.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (SLCNID) | Character 8 (PK) | Unique identifier; entered on SCRN1; displayed/editable on SCRN2 |
| Description (SLCDSC) | Character 60 | Full description; mandatory |
| Course Unit Code (SLCUSM) | Character 8 (FK) | Maps to Course Unit (SGMCCU.SGUSNM via SGMCCUL1); mandatory, must exist |
| Abbreviation (SLCABM) | Character 8 | Short LMS course abbreviation; mandatory |
| LMS Class Type (SLCCTY) | Character 10 | Class type code; validated against reference table 'SLCCTY' |
| Status (SLMSTS) | Character 1 | 'A' Active / 'I' Inactive; validated against reference table 'SZSTSF' |
| Created Date (SLMCDT) | Numeric 8,0 | YYYYMMDD; NOT set on new records (remains zero) |
| Created Time (SLMCTI) | Numeric 6,0 | HHMMSS; set on new records |
| Created By (SLMCID) | Numeric 5,0 | User number (from Menu User Preference); set on new records |
| Updated Date (SLMUDT) | Numeric 8,0 | YYYYMMDD; updated on every save; displayed on SCRN2 |
| Updated Time (SLMUTI) | Numeric 6,0 | HHMMSS; displayed on SCRN2 |
| Updated By (SLMUID) | Numeric 5,0 | User number; name resolved from School User and shown on SCRN2 |

**Key design facts:**
- File opened with auto-lock (*A) in SGM732 F-spec -- record locked while SCRN2 is displayed
- No delete operation exists in this module
- Creation date is never assigned -- audit gap (see Known Gaps)

### 3.2 Course Unit (SGMCCU)

**Purpose:** The standard Course Unit Master. Each LMS Course Unit ID maps to one Course
Unit by the 8-character short name (SGUSNM). Read-only in this module (chained via logical
file SGMCCUL1). Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| Course Unit (SGUNUM) | Numeric 6,0 (PK) | Course unit number; displayed on SCRN2 |
| Course Number (SGCNUM) | Numeric 6,0 | Parent course number |
| Level Number (SGULVL) | Numeric 2,0 | Course level |
| Class Type (SGUTYP) | Character 1 | Standard class type |
| Description (SGUDSC) | Character 40 | Course unit description; displayed on SCRN2 |
| Short Name (SGUSNM) | Character 8 | The value stored as the LMS Course Unit's Course Unit code |
| Next Course Unit (SGUNCU) | Numeric 6,0 | Next unit in the sequence |
| Certificate Type (SGUCTY) | Character 1 | Certificate type |
| Maximum Size (SGUMAX) | Numeric 3,0 | Max class size |
| Minimum Size (SGUMIN) | Numeric 3,0 | Min class size |
| Created/Updated audit fields (SGUCDT...SGUUID) | Numeric | Standard audit trail |

**Key design facts:**
- Logical file SGMCCUL1 is keyed on SGUSNM (the short name) -- SGM732 chains it by the 8-character course unit code entered on SCRN2
- The Course Unit fields (SGUNUM, SGCNUM, SGULVL, SGUTYP, SGUSNM, SGUNCU, SGUCTY) are the content of the change-log before/after images written by SGM732

### 3.3 LMS Course Unit Book (SLMCCB)

**Purpose:** LMS course unit book records (maintained by the LMS Course Unit Book
Maintenance module, S578). Read-only in this module: SGM732 scans the books for the same
LMS Course Unit ID and blocks an Inactive save when any book has status 'A'.
Source: physical/logical definitions NOT staged; fields confirmed from SGM732.RPG usage (SLCNID key, SLBSTS status).

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (key part) | Character 8 (PK part) | Links the book to its LMS Course Unit ID; SETLL/READE key in the guard |
| Book Status (SLBSTS) | Character 1 | 'A' Active triggers the inactivation guard |
| (other fields) | -- | Unable to determine from source code (definition not staged) |

### 3.4 School User (SCHUSR)

**Purpose:** Register of authorised school staff. Used by the authentication check (via
SGM580) before SCRN1 opens, and to resolve the "Updated By" user number into a display name
on SCRN2. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM) | Numeric 5,0 (PK) | Unique identifier for the school user |
| User Name (SCHNAM) | Character 30 | Display name shown in the audit trail on SCRN2 |
| User Password (SCHPAS) | Character 12 | Stored as plain text -- critical security risk |
| Created/Updated audit fields (SCHCDT...SCHUID) | Numeric | Standard audit trail |

### 3.5 Menu User Preference (MENUPRF)

**Purpose:** Maps each IBM i user profile to a default menu, job description, and a 5-digit
school user number. SGM732 chains it by the IBM i user ID to obtain the user number
recorded in the LMS Course Unit audit trail. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Profile (MENPRF) | Character 10 (PK) | IBM i user ID |
| Default Menu (MENDEF) | Character 6 | Default menu |
| Default Job Desc (MENJBD) | Character 10 | Default job description |
| Override OutQ (MENPRQ) | Character 10 | Output queue override |
| Users Override JobQ (MENUJQ) | Character 10 | Job queue override |
| Default G/L Company (MENCMP) | Numeric 3,0 | Default company |
| User Number (MENUSR) | Numeric 5,0 | The 5-digit school user number used in audit trails |

### 3.6 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and footer
of both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source library:
BIBASSRC/CTLSRC (no physical definition staged in this module's folder; fields confirmed
from the DSPF REFFLD references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in SCRN1/SCRN2 header row 1 |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on SCRN1 row 21 and SCRN2 row 22 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS Course Unit | Course Unit | SLMCCT -> SGMCCU | Many-to-one, validation | Confirmed | SLCUSM (8A) stores the Course Unit short name (SGUSNM). SGM732 chains SGMCCUL1 by SLCUSM on load and on save; the course unit must exist (ERR,8 otherwise). |
| R-002 | LMS Course Unit | LMS Course Unit Book | SLMCCT -> SLMCCB | One-to-many, status guard | Confirmed | SGM732 does SETLL/READE on SLMCCBL1 keyed by the LMS Course Unit ID. If any book has SLBSTS='A', saving status 'I' on the parent is blocked (ERR,12). Books are maintained in the S578 module. |
| R-003 | LMS Course Unit | School User | SLMCCT -> SCHUSR | Many-to-one, optional | Confirmed | Updated By (SLMUID) stores a School User number. SGM732 chains SCHUSR at SCRN2 load time to resolve the number into a display name (name shown only if found). |
| R-004 | Menu User Preference | School User | MENUPRF -> SCHUSR | Many-to-one, optional | Confirmed | MENUPRF.MENUSR stores a School User number. The number is the value written into SLMCID/SLMUID on save. |
| R-005 | LMS Course Unit | System Control | SLMCCT -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and screen title (CTLSCR). Chained once at program startup. No writes. |
| R-006 | LMS Course Unit | (change log) | SLMCCT -> (CHG001 log file) | Write-on-save | Partially confirmed | CHG001 is called with file 'SLMCCT  ', key SLCNID, program 'SGM732', field '*ADD '/'*CHG ', before/after images, plus a '*END' record. The physical log file name is Unable to determine from source code (CHG001 staged as placeholder only). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| No surrogate key | The LMS Course Unit ID (SLCNID, 8A) is the only identifier. Renaming requires delete and recreate -- but no delete exists in this module, so an ID cannot be renamed at all. |
| Creation date gap | SLMCDT is zeroed in initialisation and never assigned. New records carry creation time and created by, but no creation date. |
| Change log images | The before/after images logged by CHG001 are built from the Course Unit master fields (SGUNUM, SGCNUM, SGULVL, SGUTYP, SGUSNM, SGUNCU, SGUCTY), not from the LMS record's own fields. |
| Guard scope is narrow | The Inactive guard checks LMS Course Unit Books only. Other possible references to the LMS Course Unit ID are not checked. |
| No delete function | The module supports add and update only. Records are retired by setting status Inactive. |
| Record locking | Auto-lock on SLMCCT; the DEV500 prompt (with a mismatched message text) handles contention. |
| Audit user number source | The audit user number comes from MENUPRF (by IBM i user ID), not from SGM580's output. Users without a MENUPRF record get user number 0. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLMCCT physical definition not staged | Field list derived from program usage and the DSPF. Exact key structure, uniqueness enforcement, and any additional fields are Unable to determine from source code. | Migration mapping of the primary table is partial |
| SLMCCB physical/logical definitions not staged | Only the key usage (LMS Course Unit ID) and the SLBSTS field are confirmed. | Guard behaviour documented from program usage only |
| CHG001 staged as placeholder | The change log writer's internal behaviour (log file name, retention, message handling) cannot be confirmed. | Change log migration detail missing |
| Creation date not written | SLMCDT is never set. | Incomplete audit trail in production data |
| Plain-text password in School User (SCHUSR) | SCHPAS stores plain-text passwords (12 chars). | Critical security risk (system-wide) |
| Date and reference utilities are external | DATE10, DAT507 (CTLSRC), TBLF03/TBLF04 (MMSRC) are required for display and validation. | Display/validation dependency on shared libraries |
| No FK constraints at database level | All referential integrity (course unit exists, no active books) is application-enforced. | Migration and integration risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | 2 (Figure 4) | LMS Course Unit ID Maintenance entity relationship diagram (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module set (Business View v2 -- entity names are UPPER_SNAKE business terms) |

---

*End of SGM732 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732.rpg, SGM732FM.dspf*
*01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf, MENUPRF.pf, SCHUSR.pf, SGMCCUL1.lf*
*Business descriptions derived from COLHDG values and SGM732FM DDS labels (SCRN1, SCRN2)*
