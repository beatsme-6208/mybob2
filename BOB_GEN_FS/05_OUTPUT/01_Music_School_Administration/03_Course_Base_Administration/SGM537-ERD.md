# SGM537 -- Course Base Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Course Base Maintenance (SGM537CL / SGM537)
> **Menu:** YMACA1 -- Course Administration File Maintenance, Option 1
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/MMSRC, BIBASSRC/FASRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMBSE, SCHUSR, TBLFLD, GLMAJR, MENUCTL
> **Document Standard:** Business View v2 -- field names use business descriptions
> **Version:** 1.0 | December 2026
> **DDS screen references:** SCRN1 (maintenance), SCRN2 (print prompt) -- confirmed from SGM537FM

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

Five database files are accessed by the SGM537 module family. The central entity is the
**Course Base Classification** record (SGMBSE). All other files play supporting roles --
access control, reference validation, screen header, and finance account lookup.

| Entity | File | Library | Role |
|---|---|---|---|
| Course Base Classification | SGMBSE | SCSRC | Central -- created, read, updated, deleted by SGM537 |
| School User | SCHUSR | SCSRC | Access control and audit trail name resolution |
| Reference Table | TBLFLD | MMSRC | Status code validation (partition: SGBSTS) |
| GL Major Accounts | GLMAJR | FASRC | Finance account validation and name lookup |
| System Control | MENUCTL | CTLSRC | Screen header text shown on SCRN1 and SCRN2 |

---

## 2. ERD Diagrams

> **Note:** Diagrams are saved as separate image files in the `diagrams\` folder alongside
> this document. Insert them at the positions marked below when preparing a printed or
> shared version.

---

### Figure 1 -- Course Base Classification: Entity Structure and Hierarchy

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig_erd1_main.jpg`
> Description: Course Base Classification entity showing its composite 4-part primary key,
> all data fields with business names, its self-referencing parent-child hierarchy, and its
> audit trail link to School User.

![Figure 1 -- Course Base Classification entity structure and hierarchy](diagrams/fig_erd1_main.jpg)

**Figure 1:** Course Base Classification showing:
- Composite 4-part primary key (Course Base No, Sub-Base No, Category No, Sub-Category No)
- All data fields using business names
- Self-referencing parent-child hierarchy relationship
- Audit trail link to School User (Created By / Updated By)

---

### Figure 2 -- Validation and Reference Relationships

> **INSERT DIAGRAM HERE:**
> File: `diagrams\fig_erd2_validation.jpg`
> Description: Course Base Classification validation relationships -- Status Code against
> the Reference Table (partition SGBSTS), Finance Account against GL Major Accounts, and
> screen header lookup against System Control.

![Figure 2 -- Validation and reference relationships](diagrams/fig_erd2_validation.jpg)

**Figure 2:** Course Base Classification validation relationships showing:
- Status Code validated against Reference Table (partition SGBSTS) on SCRN1
- Finance Major Account validated against GL Major Accounts on SCRN1
- Screen header lookup against System Control for both SCRN1 and SCRN2

---

## 3. Entity Definitions

Each table shows the business field name, the physical RPG field name, data type, length,
key designation, and a note. This allows both business and technical readers to use the
same document.

---

### 3.1 Course Base Classification (SGMBSE)

**Purpose:** The central data store for the four-level course classification hierarchy. Each
record represents one node -- a Base, a Sub-Base, a Category, or a Sub-Category. The file
has a UNIQUE composite key across all four level numbers. Maintained on SCRN1.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | PK1 | Top-level code; must not be zero |
| Sub-Base Number | SGBSBS | Numeric 3,0 | PK2 | Zero for Base-level records |
| Category Number | SGBCAT | Numeric 3,0 | PK3 | Zero if no category level |
| Sub-Category Number | SGBSCT | Numeric 3,0 | PK4 | Zero if no sub-category level |
| Description | SGBBSD | Character 40 | -- | Full classification name; not mandatory |
| Short Name | SGBSNM | Character 8 | -- | Auto-filled from Description if blank |
| Status Code | SGBSTS | Character 1 | -- | Validated against TBLFLD partition SGBSTS on SCRN1 |
| Finance Major Account | SGBMAJ | Numeric 4,0 | -- | Mandatory for Base-level; optional for lower levels |
| Created Date | SGBCDT | Numeric 8,0 | -- | Format YYYYMMDD; set automatically on first save |
| Created Time | SGBCTI | Numeric 6,0 | -- | Format HHMMSS; set automatically on first save |
| Created By (User Number) | SGBCID | Numeric 5,0 | FK | References SCHUSR.SCHNUM |
| Updated Date | SGBUDT | Numeric 8,0 | -- | Format YYYYMMDD; updated on every SCRN1 save |
| Updated Time | SGBUTI | Numeric 6,0 | -- | Format HHMMSS; updated on every SCRN1 save |
| Updated By (User Number) | SGBUID | Numeric 5,0 | FK | References SCHUSR.SCHNUM |

---

### 3.2 School User (SCHUSR)

**Purpose:** Register of authorised school staff. Used by the authentication check (via
SGM580) before SCRN1 opens, and to resolve user numbers into display names for the audit
trail shown on SCRN1.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK | Unique identifier for the school user |
| User Name | SCHNAM | Character 30 | -- | Display name shown in audit trail on SCRN1 |
| Password | SCHPAS | Character 12 | -- | Stored as plain text -- critical security risk |
| Created Date | SCHCDT | Numeric 8,0 | -- | Format YYYYMMDD |
| Created Time | SCHCTI | Numeric 6,0 | -- | Format HHMMSS |
| Created By | SCHCID | Numeric 5,0 | -- | User Number of the creator |
| Updated Date | SCHUDT | Numeric 8,0 | -- | Format YYYYMMDD |
| Updated Time | SCHUTI | Numeric 6,0 | -- | Format HHMMSS |
| Updated By | SCHUID | Numeric 5,0 | -- | User Number of the last updater |

---

### 3.3 Reference Table (TBLFLD)

**Purpose:** Shared multi-partition reference table. SGM537 uses partition name `SGBSTS` to
validate and display Course Base Status code descriptions. The status lookup popup (TBLF03)
and validation call (TBLF04) both read from this file. Accessed from SCRN1 (status field).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Table Name (Partition) | TBLNAM | Character 6 | PK1 | SGM537 uses partition: SGBSTS |
| Table Value (Code) | TBLVAL | Character 6 | PK2 | The status code entered by the user |
| Value Description | TBLDSC | Character 35 | -- | Description displayed alongside the code on SCRN1 |
| Is Default Value | TBLDEF | Character 1 | -- | Y if this is the default value for the partition |

---

### 3.4 GL Major Accounts (GLMAJR)

**Purpose:** Finance system reference file. SGM537 chains against this file to validate and
display the Finance Major Account entered on SCRN1 (Detail Mode). Read-only from SGM537's
perspective. Source library: BIBASSRC/FASRC.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Major Account Code | GLMAC1 | Zoned 4,0 | PK | Entered by user; validated by chain on SCRN1 |
| Account Name | GLMNAM | Character 30 | -- | Displayed alongside the code on SCRN1 |
| Department Code | GLDEPT | Zoned 3,0 | -- | Not used directly by SGM537 |
| Stock Ledger Flag | GLRSLG | Character 1 | -- | Not used directly by SGM537 |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the school system name and screen title text shown in the header of
both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source library:
BIBASSRC/CTLSRC. No key field defined -- accessed by position.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name | CTLNAM | Character 40 | Full system name |
| System Name Centred | CTLCTR | Character 40 | Centred version displayed in SCRN1 and SCRN2 header row 1 |
| Short Name | CTLSHT | Character 10 | Abbreviated system name |
| Screen Title | CTLSCR | Character 78 | Footer title line displayed at row 21 on SCRN1 and SCRN2 |

---

## 4. Relationship Descriptions

All five relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints. A direct database INSERT or batch load could bypass
all integrity checks.

| ID | From | To | Type | Description |
|---|---|---|---|---|
| R-001 | Course Base Classification | School User | Many-to-one, optional | Created By and Updated By store the User Number. SGM537 reads SCHUSR at runtime to resolve numbers into display names for the SCRN1 audit trail. If SCHUSR is unavailable, numbers appear instead of names. |
| R-002 | Course Base Classification | Reference Table | Many-to-one, optional | Status Code is validated against TBLFLD partition SGBSTS on SCRN1. TBLF03 (popup) and TBLF04 (validation) handle the lookup. A blank or unrecognised code gives a blank description but does not block saving. |
| R-003 | Course Base Classification | GL Major Accounts | Many-to-one, mandatory for Base-level | Finance Major Account is validated by chaining against GLMAJR on SCRN1. If not found, an error blocks saving. For Base-level records (Sub-Base, Category, Sub-Category all zero), leaving the field blank also blocks saving. |
| R-004 | Course Base Classification | Course Base Classification | Self-referencing hierarchical | The 4-part composite key encodes the parent-child structure directly in one file. SGM537 enforces that parent levels must exist before a child can be created (Business Rules BR-003 to BR-006). No cascade delete -- deleting a parent from SCRN1 can leave orphaned child records. |
| R-005 | Course Base Classification | System Control | Many-to-one, read-only | Both SCRN1 and SCRN2 display the centred system name and screen title from the single MENUCTL record. Read at program start. No writes are performed against MENUCTL. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Composite PK encodes hierarchy | The four-part key on SGMBSE means the file acts as both a flat table and a hierarchical structure. No separate parent-child link field is needed. |
| UNIQUE constraint on SGMBSE | Duplicate composite keys are rejected at the file level. The application also validates parent existence before writing on SCRN1. |
| No surrogate key | SGMBSE has no auto-generated identity or sequence number. The business codes are the only identifiers. Renaming a code is not possible without deleting and recreating the record. |
| Audit trail stored as User Number | SGBCID and SGBUID store the numeric user ID. The display name is retrieved at runtime from SCHUSR. If SCHUSR is unavailable, numbers are shown instead of names on SCRN1. |
| Dates and times stored as plain numeric | All dates are YYYYMMDD packed into an 8-digit numeric. All times are HHMMSS in a 6-digit numeric. External utilities DATE10 and DAT507 are required for display formatting on SCRN1. |
| Status field name matches partition name | The status field in SGMBSE (SGBSTS) and the TBLFLD partition are both named SGBSTS. This is intentional -- the partition name matches the field name as a naming convention throughout the system. |
| MENUCTL has no key field | The System Control file is accessed by position (single record). No key field is defined in the DDS. It is shared across all SGM modules for screen header display on SCRN1 and SCRN2. |
| Self-referencing hierarchy has no delete guard | Deleting a parent record from SCRN1 does not check for or remove child records. Orphaned Sub-Base, Category, or Sub-Category records can result. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| No cascade delete | Deleting a parent Course Base record from SCRN1 does not remove or protect its child records. Orphaned Sub-Base, Category, or Sub-Category records will remain. | Data integrity risk on migration |
| No FK constraints at database level | All referential integrity is application-enforced only. A direct database INSERT or batch load could bypass all checks. | Migration and integration risk |
| Plain-text password in SCHUSR | SCHPAS stores user passwords as plain text (12 chars). This violates modern security standards. | Critical security risk |
| Date utilities not in source library | SGBCDT, SGBCTI, SGBUDT, SGBUTI are plain numerics. Display formatting depends on DATE10 and DAT507 (BIBASSRC/CTLSRC). These are not in the main source library. | Display dependency |
| GL Major Account search popup (GL0083) | The Finance Major Account search popup (SCRN1 Cmd04) calls GL0083 which is not found in BIBASSRC. Users must type the code manually. | Usability gap |
| Batch utilities not found | Full-listing report from SCRN2 depends on SBMPGM and MSGJOBQ. Neither is in BIBASSRC. | Reporting gap |

---

## Diagram File Index

The following diagram files are referenced in Section 2. They are saved in the `diagrams\`
folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig_erd1_main.jpg` | Figure 1 | Course Base Classification entity structure, composite PK, audit trail link, self-referencing hierarchy |
| `diagrams\fig_erd2_validation.jpg` | Figure 2 | Validation and reference relationships (Status Code, Finance Account, Screen Header) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder.
> **To view inline:** Open this `.md` file in VS Code, GitHub, or any Markdown renderer.
> The `![image](path)` references above will display the diagrams automatically.

---

*End of SGM537 ERD (Business View v1.0)*
*Physical field names confirmed from live read of BIBASSRC/SCSRC/SGMBSE, SCHUSR,*
*BIBASSRC/MMSRC/TBLFLD, BIBASSRC/FASRC/GLMAJR, BIBASSRC/CTLSRC/MENUCTL*
*Business descriptions derived from COLHDG values and SGM537FM DDS labels (SCRN1, SCRN2)*
