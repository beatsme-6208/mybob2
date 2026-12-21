# School Registration Listing
## Entity Relationship Diagram (Business View)
> **Module:** School Registration Listing (SPM016CL / SPM016)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, TBLSTX, MENUPRF, MENUCTL, SCHUAL, MKTSLP, WRKDLC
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
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|-----------------|---------------|-----|---------------------|
| School | TBLSTR | Store Number | Confirms a selected school exists; provides the school name |
| School Store Extended | TBLSTX | Store Number | Extended school attributes used by the access-authority check |
| User Menu Preference | MENUPRF | Login user | Maps the signed-on login to an internal user number and per-user defaults |
| Menu Control | MENUCTL | (system/menu key) | System/menu control record opened at start |
| School Access Authority | SCHUAL | User number + Store number | The user-to-school access authorisations (user access level control) |
| Sales Team / Staff | MKTSLP | User number | Sales team / staff records used to derive the schools a user may access |
| Session Work File | WRKDLC | Store number + Department | Scratch multi-member file carrying the selected school(s) to the report job |

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_ACCESS_AUTHORITY }o--|| SCHOOL : "restricts access to"
    USER_MENU_PREFERENCE ||--o{ SCHOOL_ACCESS_AUTHORITY : "provides user number"
    SALES_STAFF ||--o{ SCHOOL_ACCESS_AUTHORITY : "derives authority for"
    SCHOOL ||--o{ SCHOOL_STORE_EXTENDED : "extends"
    SCHOOL ||--o{ SESSION_WORK_FILE : "selected in"

    SCHOOL {
        int StoreNumber PK
        string SchoolName
        string ShortName
        int RegionNumber
    }
    SCHOOL_ACCESS_AUTHORITY {
        int UserNumber PK
        int StoreNumber PK
        int AccessLevel
        string DefaultFlag
    }
    USER_MENU_PREFERENCE {
        string LoginUser PK
        int UserNumber
        string DefaultMenu
        string OverrideJobQueue
    }
    SCHOOL_STORE_EXTENDED {
        int StoreNumber PK
        string ExtendedFlag
    }
    SALES_STAFF {
        int UserNumber
        string TeamType
    }
    SESSION_WORK_FILE {
        int StoreNumber PK
        int Department PK
        decimal TotalCharges
    }
    MENU_CONTROL {
        string SystemName
        string ScreenName
    }
```

---

## 3. Entity Definitions

### 3.1 School (TBLSTR)
The school master. SPM016 chains this file by the entered school number to confirm the
school exists and to display its name.

| Field | Type | Business meaning |
|-------|------|------------------|
| STRNUM | 3S 0 (numeric) | Store / school number (key) |
| STRNAM | 30A | School / store name |
| STSHRT | 8A | Short name |
| REGNUM | 3 0 | Region number |
| (others) | - | Many further store attributes (address, phone, tax, POS, etc.); not used by this module |

### 3.2 School Store Extended (TBLSTX)
Extended school/store attributes referenced by the access-authority check (SGM527) and the
multi-select helper (SST632).

| Field | Type | Business meaning |
|-------|------|------------------|
| (store key) | - | Keyed on the school/store number |
| STBSCI | 1A | An extended school indicator referenced by SGM527 when testing chain authority |

Note: the full TBLSTX definition is not staged in this module folder; fields beyond those
referenced by the access check are: Unable to determine from source code.

### 3.3 User Menu Preference (MENUPRF)
Maps a signed-on login to per-user menu preferences and an internal user number. SPM016 chains
this file by the login user to obtain the internal user number used for the access check.

| Field | Type | Business meaning |
|-------|------|------------------|
| MENPRF | 10A | Login user (key) |
| MENUSR | 5 0 | Internal user number |
| MENDEF | 6A | Default menu |
| MENJBD | 10A | Default job description |
| MENPRQ | 10A | Override output queue |
| MENUJQ | 10A | User's override job queue |
| MENCMP | 3S 0 | Default G/L company |

### 3.4 Menu Control (MENUCTL)
System/menu control record. Opened and chained at start; supplies system/menu naming.

| Field | Type | Business meaning |
|-------|------|------------------|
| CTLNAM | 40A | System name |
| CTLCTR | 40A | System name (centered) |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name |
| CTLUS1..CTLUS5 | 10A each | Fast-path user entries |

### 3.5 School Access Authority (SCHUAL)
The user access level control: which internal user may access which school, at what level.
This is the primary source for the school access check.

| Field | Type | Business meaning |
|-------|------|------------------|
| SCHNUM | 5 0 | User number (internal) (key, part 1) |
| STRNUM | 3 0 | Store / school number (key, part 2) |
| SCHALN | 1 0 | User access level |
| SCHDFS | 1A | Default flag |

### 3.6 Sales Team / Staff (MKTSLP)
Sales team / staff records used by the access-authority check to derive, from the user's team
membership, the schools the user may access.

| Field | Type | Business meaning |
|-------|------|------------------|
| (user key) | - | Keyed on the internal user number |
| MKSTYP | 1A | Team / authority type (e.g. Chain) referenced by SGM527 |

Note: the full MKTSLP definition is not staged in this module folder; fields beyond those
referenced by SGM527 are: Unable to determine from source code.

### 3.7 Session Work File (WRKDLC)
A scratch, multi-member work file that carries the selected school(s) to the report job.
SPM016 (single school) and SST632 (multi-school) write the chosen school number(s); the
controller creates a session member for it and the report job reads it.

| Field | Type | Business meaning |
|-------|------|------------------|
| WSTORE | 3 0 | Store / school number (key, part 1) |
| WDEPT | 3 0 | Department number (key, part 2) |
| WCHARG | 9 2 | Total charges |
| WCAMTD | 9 2 | Type D charges |
| WCAMTT | 9 2 | Type T charges |
| WCAMTO | 9 2 | Type O charges |

---

## 4. Relationship Descriptions

- **School Access Authority -> School (many-to-one):** each access-authority record names a
  school (store number). It restricts which school a given user may access.
- **User Menu Preference -> School Access Authority (one-to-many):** a login maps to one
  internal user number, which may have many school access-authority rows. The internal user
  number looked up from the user menu preference is the key used in the access check.
- **Sales Team / Staff -> School Access Authority (one-to-many, derived):** the access check
  also derives a user's permitted schools from the user's sales team / staff membership. This
  relationship is expressed by the SGM527 logic rather than a direct key reference.
- **School -> School Store Extended (one-to-many):** a school has extended attributes.
- **School -> Session Work File (one-to-many):** the session work file records the school(s)
  selected for a report run; each selected school is stored by its store number.

---

## 5. Key Design Notes

- The module is data-read-only with respect to the master files: it reads TBLSTR, MENUPRF,
  MENUCTL, and (via SGM527/SST632) SCHUAL, MKTSLP and TBLSTX, and writes only the scratch
  WRKDLC session member. No master file is updated by this module.
- The chain of trust for data access is: login user -> internal user number (MENUPRF) ->
  school access (SCHUAL and/or sales team MKTSLP via SGM527). A specific school is only
  accepted if this chain authorises it.
- The session work file is a multi-member file; a fresh member is created per session so
  concurrent selections do not overwrite each other.
- The report job (SPM017JQ) is the consumer of the work file plus the selection parameters;
  it is not part of this ERD because it is not staged.

---

## 6. Known Gaps and Migration Notes

- **SPM017JQ** (the report job) is not staged, so the report output entity/tables it reads or
  writes are: Unable to determine from source code.
- **TBLSTX** and **MKTSLP** full definitions are not staged in this module folder; only the
  fields referenced by the access check are described above. The remainder is: Unable to
  determine from source code.
- On migration, the per-school access-authority model (SCHUAL + sales-team derivation) should
  be preserved as a single authoritative check applied in both single-school and multi-school
  paths.

---

## Diagram File Index

| Figure | File name | Status |
|--------|-----------|--------|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2 above) |

---

## Version History

| Version | Date | Note |
|---------|------|------|
| 2.0 | December 2026 | Business View v2 ERD for S654 School Registration Listing, built from staged source (SPM016CL/SPM016/SPM016FM + staged helper files) |
