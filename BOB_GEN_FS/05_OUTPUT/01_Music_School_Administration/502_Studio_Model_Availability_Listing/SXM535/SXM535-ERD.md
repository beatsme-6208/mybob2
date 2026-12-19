# Studio/Model Availability Listing
## Entity Relationship Diagram (Business View)

> **Module:** Studio/Model Availability Listing (SXM535CL / SXM535)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, SCHUAL, MENUCTL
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
7. [Diagram File Index](#7-diagram-file-index)
8. [Version History](#8-version-history)

---

## 1. Entity Overview

Three database files are referenced by the SXM535 module. The central entity is the
**School/Store Master** (TBLSTR). The other files play supporting roles.

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School/Store | TBLSTR | STRNUM | Read-only -- validates the selected school number and supplies the short description |
| User School Access | SCHUAL | SCHNUM + STRNUM | Read-only (by design) -- per-school authority reference; chain call commented out in staged source |
| System Control | MENUCTL | (none; positional) | Screen header text for SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

> **Figure 1 -- Studio/Model Availability Listing: Entity Structure and Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
        string RegionNumber
        string CountryCode
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric UserAccessLevel
        char DefaultFlag
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
    SCHOOL_STORE }o--|| SYSTEM_CONTROL : "screen header for"
```

**Figure 1:** School/Store is the central reference entity. User School Access grants
per-school access to a user (the original authority design of this module). System Control
supplies screen header text. No entity is written by this module.

---

## 3. Entity Definitions

### 3.1 School/Store (TBLSTR)

**Purpose:** Register of schools and stores. Read-only in this module; the selected
school number is chained against it and the short name is displayed on SCRN1.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (JDA MMS store table).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; unique school/store identifier; entered on SCRN1 |
| SchoolName (STRNAM) | Character 30 | Full school/store name |
| ShortName (STSHRT) | Character 8 | Short name displayed on SCRN1 row 9 |
| RegionNumber (REGNUM) | Numeric 3,0 | Region the store belongs to |
| CountryCode (STCNTR) | Character 3 | Country code |
| (other fields) | -- | MMS store attributes (address, tax, POS, etc.) not used by this module |

### 3.2 User School Access (SCHUAL)

**Purpose:** Register of the schools each user may access, with the user's access level
per school. In the original authority design (07032 and earlier) the module chained this
file on user number plus school number; in the staged source that chain is commented
out.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1; school user number |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2; school the user may access |
| UserAccessLevel (SCHALN) | Numeric 1,0 | User's access level for that school |
| DefaultFlag (SCHDFS) | Character 1 | Default school flag |

### 3.3 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on SCRN1 and
SCRN2. Accessible as a single control record; read-only. Source library: BIBASSRC/CTLSRC.

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name displayed in the screen header |
| ScreenTitle (CTLSCR) | Character 78 | Footer title line displayed at row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | User School Access | School/Store | Many-to-one | Confirmed | SCHUAL.STRNUM references TBLSTR.STRNUM; defines which schools a user may access. |
| R-002 | SXM535 (module) | School/Store | Read-only lookup | Confirmed | SXM535 chains TBLSTR on the selected school number to validate existence and display the short name. |
| R-003 | SXM535 (module) | User School Access | Read-only lookup (by design) | Inactive in staged source | The chain of SCHUAL on user number + school number (and the SGM527 call) is commented out with a 07032 stamp; the flag test on its result remains active. Whether the live member behaves as staged: Unable to determine from source code. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | SXM535 performs no writes to any file. All persistence belongs to the listing program SXM534 (not staged). |
| Single key on TBLSTR | STRNUM is the unique key; the module chains on it directly. |
| SCHUAL composite key | SCHNUM + STRNUM; the original authority chain used both parts (KEYSTR klist) -- now commented out. |
| MENUCTL positional access | No key field; chained on key 1 at program start. |
| Listing output not in ERD | The studio/model availability records that SXM534 lists are not identified in the staged source of this module (SXM534 not staged). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Listing program not staged | SXM534 is absent from staging; the physical files it reads for the actual listing cannot be identified from this module's source. | ERD is incomplete for the full module; SXM534 source must be recovered. |
| Authority chain commented out | The SCHUAL chain and SGM527 call are commented out (07032) while the flag test remains active and the flag is never assigned in the staged source. | Security-relevant behaviour cannot be verified from staging. |
| No FK constraints | Referential integrity between SCHUAL and TBLSTR is application-enforced only. | Direct database operations can bypass checks. |

---

## 7. Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Section 2 | Entity structure: School/Store central, User School Access reference, System Control header |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM535 (S502) from staged source |

---

*End of SXM535 ERD (Business View v2.0)*
*Physical field names confirmed from local reads of 01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf and SCHUAL.pf*
*Business descriptions derived from COLHDG values and SXM535FM DDS labels*
