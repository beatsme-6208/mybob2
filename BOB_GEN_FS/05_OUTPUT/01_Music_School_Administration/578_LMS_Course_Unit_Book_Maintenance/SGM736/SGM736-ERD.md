# LMS Course Unit Book Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** LMS Course Unit Book Maintenance (SGM736CL / SGM736)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (reference tables)
> **Physical Files:** SLMCCB (via SLMCCBL1), SLMCCT, SCHUSR, MENUPRF, MENUCTL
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

Five database files are accessed by the SGM736 module. The central entity is the
**LMS Course Unit Book** record (SLMCCB, accessed via logical file SLMCCBL1). The other
files play supporting, reference, or control roles.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCB (via SLMCCBL1) | LMS Course Unit ID (8A) + Start Month (2,0) | Central -- created, read, updated by SGM736 on SCRN2 (locked on edit) |
| LMS Course Unit | SLMCCT | LMS Course Unit ID (8A) | Reference -- the course unit master that each book must belong to; validation + description display |
| School User | SCHUSR | User Number (5,0) | Access control (via SGM580) and audit name resolution on SCRN2 |
| Menu User Preference | MENUPRF | User Profile (10A, IBM i user ID) | Resolves the IBM i user ID to the 5-digit user number recorded in the audit trail |
| System Control | MENUCTL | (control record, chain at startup) | Screen header text shown on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

### Figure 4 -- LMS Course Unit Book Maintenance Entity Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT_BOOK {
        string LmsCourseUnitId PK FK
        numeric StartMonth PK
        string BookNumber
        string BluePrint
        char Status
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedByUserNo
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedByUserNo FK
    }
    LMS_COURSE_UNIT {
        string LmsCourseUnitId PK
        string Description
        string CourseUnitCode
        string Abbreviation
        string LmsClassType
        char Status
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
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has unit books"
    LMS_COURSE_UNIT_BOOK }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE }o--o| SCHOOL_USER : "resolves to user number"
```

> **Note:** The LMS Course Unit Book link to LMS Course Unit is a validation-only
> relationship -- the book's LMS Course Unit ID must exist in the LMS Course Unit
> Master (SLMCCT) at entry time and at new-record save time; the master's description
> is displayed read-only on the detail screen. There is no cascade and no delete of
> books from this module.

---

## 3. Entity Definitions

### 3.1 LMS Course Unit Book (SLMCCB)

**Purpose:** The central data store for LMS Course Unit Books. Each record is one book
for one LMS Course Unit ID and one Start Month. Maintained on SCRN2 (DDS record format:
SCRN2). Source: physical/logical file definitions NOT staged; fields confirmed from
SGM736.RPG usage and SGM736FM.DSPF field definitions.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (SLBUSM) | Character 8 (PK part 1) | Links the book to its LMS Course Unit; entered on SCRN1; must exist in SLMCCT |
| Start Month (SLBMTH) | Numeric 2,0 (PK part 2) | Start month of the book, 1 to 10; entered on SCRN1 |
| Book # (SLBBKN) | Character 2 | Book number; mandatory |
| Blue Print (SLBBPD) | Character 40 | Book blue print layout string; mandatory; no internal spaces |
| Status (SLBSTS) | Character 1 | 'A' Active / 'I' Inactive; forced 'A' on creation; validated against reference table 'SZSTSF' on update |
| Created Date (SLBCDT) | Numeric 8,0 | YYYYMMDD; NOT set on new records (remains zero) |
| Created Time (SLBCTI) | Numeric 6,0 | HHMMSS; set on new records |
| Created By (SLBCID) | Numeric 5,0 | User number (from Menu User Preference); set on new records |
| Updated Date (SLBUDT) | Numeric 8,0 | YYYYMMDD; updated on every save; displayed on SCRN2 |
| Updated Time (SLBUTI) | Numeric 6,0 | HHMMSS; displayed on SCRN2 |
| Updated By (SLBUID) | Numeric 5,0 | User number; name resolved from School User and shown on SCRN2 |

**Key design facts:**
- Logical file SLMCCBL1 is opened UF (update), externally described, keyed (K), with
  the A flag -- record locked while SCRN2 is displayed for an existing book
- The WRITER/UPDATR operations in the staged source reference the physical file name
  SLMCCB, which has no F-spec in the staged member -- see Known Gaps
- No delete operation exists in this module
- Creation date is never assigned -- audit gap (see Known Gaps)

### 3.2 LMS Course Unit (SLMCCT)

**Purpose:** The LMS Course Unit Master, maintained in the LMS Course Unit ID
Maintenance module (S577, SGM732). Read-only in this module: SGM736 chains it by the
entered LMS Course Unit ID to (a) reject unknown course units and (b) display the
course unit description on SCRN2. Source: physical file definition NOT staged; fields
confirmed from SGM736.RPG usage (key field 8A, SLCDSC description 60A) and from the
S577 module documentation.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 (PK) | Unique identifier; the value SGM736 chains with (work field WLBUSM) |
| Description (SLCDSC) | Character 60 | Course unit description; displayed on SCRN2 row 5 |
| (other fields) | -- | Maintained and documented in S577; not used by this module |

### 3.3 School User (SCHUSR)

**Purpose:** Register of authorised school staff. Used by the authentication check (via
SGM580) before SCRN1 opens, and to resolve the "Updated By" user number into a display
name on SCRN2. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM) | Numeric 5,0 (PK) | Unique identifier for the school user |
| User Name (SCHNAM) | Character 30 | Display name shown in the audit trail on SCRN2 |
| User Password (SCHPAS) | Character 12 | Stored as plain text -- critical security risk |
| Created/Updated audit fields (SCHCDT...SCHUID) | Numeric | Standard audit trail |

### 3.4 Menu User Preference (MENUPRF)

**Purpose:** Maps each IBM i user profile to a default menu, job description, and a
5-digit school user number. SGM736 chains it by the IBM i user ID to obtain the user
number recorded in the LMS Course Unit Book audit trail. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Profile (MENPRF) | Character 10 (PK) | IBM i user ID |
| Default Menu (MENDEF) | Character 6 | Default menu |
| Default Job Desc (MENJBD) | Character 10 | Default job description |
| Override OutQ (MENPRQ) | Character 10 | Output queue override |
| Users Override JobQ (MENUJQ) | Character 10 | Job queue override |
| Default G/L Company (MENCMP) | Numeric 3,0 | Default company |
| User Number (MENUSR) | Numeric 5,0 | The 5-digit school user number used in audit trails |

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the system name and screen title text shown in the header and
footer of both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source
library: BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the
DSPF references).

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
| R-001 | LMS Course Unit Book | LMS Course Unit | SLMCCB -> SLMCCT | Many-to-one, validation | Confirmed | The book's LMS Course Unit ID (SLBUSM) must exist in SLMCCT. SGM736 chains SLMCCT on the entry-screen Enter path (ERR,10) and on the new-record save path (ERR,10), and again at SCRN2 load to display the description (SLCDSC). |
| R-002 | LMS Course Unit Book | School User | SLMCCB -> SCHUSR | Many-to-one, optional | Confirmed | Updated By (SLBUID) stores a School User number. SGM736 chains SCHUSR at SCRN2 load time to resolve the number into a display name (name shown only if found). |
| R-003 | Menu User Preference | School User | MENUPRF -> SCHUSR | Many-to-one, optional | Confirmed | MENUPRF.MENUSR stores a School User number. The number is the value written into SLBCID/SLBUID on save. |
| R-004 | LMS Course Unit Book | System Control | SLMCCB -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and screen title (CTLSCR). Chained once at program startup (result indicator set but not tested). No writes. |
| R-005 | LMS Course Unit Book | (change log) | SLMCCB -> (CHG001 log file) | Write-on-save | Partially confirmed | CHG001 is called with file 'SLMCCB  ', key = LMS Course Unit ID only, program 'SGM736', field marker '*ADD  '/'*CHG  ' (and a terminating '*END    ' record), with before/after images built from Start Month, Book #, Status, Blue Print. The physical log file name is Unable to determine from source code (CHG001 staged as placeholder only). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Composite natural key | The book key is LMS Course Unit ID (8A) + Start Month (2,0). No surrogate key exists. Re-keying requires creating a new book and retiring the old one (no delete exists). |
| Creation date gap | SLBCDT is zeroed in initialisation and never assigned. New books carry creation time and created by, but no creation date (same gap as S577). |
| Change log images | The before/after images logged by CHG001 are built from the book's own fields (Start Month, Book #, Status, Blue Print) packed into 40 characters -- unlike S577, where the images were a Course Unit master snapshot. |
| Change log key scope | The log key is the LMS Course Unit ID only; the Start Month is not included. |
| ADD image layout | For ADD entries the image is placed in the before-image slot with a blank after image (the reverse of S577). |
| No delete function | The module supports add and update only. Books are retired by setting status Inactive. |
| Record locking | SLMCCBL1 opened for update with the A flag; the DEV500 prompt (with a mismatched message text, ERR,3) handles contention; UNLCK on Cmd01. |
| Audit user number source | The audit user number comes from MENUPRF (by IBM i user ID), not from SGM580's output. Users without a MENUPRF record get user number 0. |
| Write target ambiguity | WRITER/UPDATR reference SLMCCB while only SLMCCBL1 is defined in the staged F-specs; the exact write path is Unable to determine from source code. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLMCCB / SLMCCBL1 definitions not staged | Field list derived from program usage and the DSPF. Exact key structure, uniqueness enforcement, and any additional fields are Unable to determine from source code. | Migration mapping of the primary table is partial |
| SLMCCT definition not staged in this module | Only the key field (8A) and SLCDSC are confirmed from SGM736 usage; full definition documented in S577. | Cross-module mapping dependency |
| CHG001 staged as placeholder | The change log writer's internal behaviour (log file name, retention, message handling) cannot be confirmed. | Change log migration detail missing |
| Creation date not written | SLBCDT is never set. | Incomplete audit trail in production data |
| Plain-text password in School User (SCHUSR) | SCHPAS stores plain-text passwords (12 chars). | Critical security risk (system-wide) |
| Date and reference utilities are external | DATE10, DAT507 (CTLSRC), TBLF03/TBLF04 (MMSRC) are required for display and validation. | Display/validation dependency on shared libraries |
| No FK constraints at database level | The course-unit-exists rule is application-enforced only. | Migration and integration risk |
| Write target ambiguity | WRITER/UPDATR SLMCCB with no SLMCCB F-spec in the staged source; only SLMCCBL1 (UF E K DISK A) is defined. | Migration must confirm the actual write path on the live system |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | 2 (Figure 4) | LMS Course Unit Book Maintenance entity relationship diagram (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module (Business View v2 -- entity names are UPPER_SNAKE business terms) |

---

*End of SGM736 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of:*
*01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736.RPG, SGM736FM.DSPF*
*01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf, SCHUSR.pf, MENUCTL.pf*
*Business descriptions derived from SGM736FM DDS labels (SCRN1, SCRN2)*
