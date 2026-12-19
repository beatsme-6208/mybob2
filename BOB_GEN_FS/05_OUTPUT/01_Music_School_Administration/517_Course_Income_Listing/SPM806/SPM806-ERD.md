# Course Income Listing
## Entity Relationship Diagram (Business View)
> **Module:** Course Income Listing (SPM806CL / SPM806)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, TBLSTR, SGMBSE, SCHGLR, SGMMSH, SGMCCU, SGMCCT, SCHGLI, SGMBSEL1, MENUPRF, SCHUCT, SCHCPD, MENUCTL, WRKDP, WRKDLC, WRKSCH, WRKBSE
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

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions (read via OPNQRYF in batch) |
| School List | TBLSTR | school # | Single-school existence check; "all schools" expansion |
| Course Base | SGMBSE | base + sub-base + category + sub-category | Base hierarchy existence + scope checks |
| School GL Relationship | SCHGLR | GL number | GL mapping source (course/detail 601) |
| GL Number Master | SGMMSH | GL number | GL number to charge/base mapping |
| Course Unit | SGMCCU | item # | Course item lookup for workfile writes |
| Course Category | SGMCCT | category # | Course category lookup |
| User Preference | MENUPRF | user | User profile existence check |
| User Course Assignment | SCHUCT | user | Assignment scope (A/S) for base access |
| User Base Permission | SCHCPD | user + base | Base-specific permission |
| GL Base Selection | SGMBSEL1 | base | Resolves base from GL mapping |
| Workfile: Course Selection | WRKDP | base key | Per-user selected/authorised bases (update) |
| Workfile: School Selection | WRKDLC | school | Per-user selected/authorised schools (update) |
| Workfile: School Income | WRKSCH | location+base+...+item | Built course-income workfile (update) |
| Workfile: School Base | WRKBSE | base | GL store/base for report headings (update) |
| Menu Control | MENUCTL | -- | Read at start |

## 2. ERD Diagrams

### Figure 4 -- Course Income Listing entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o| SCHOOL : "recorded at"
    SCHOOL_AUDIT_LOG }o--|| COURSE_BASE : "belongs to base"
    SCHOOL_AUDIT_LOG }o--|| COURSE_UNIT : "for item"
    COURSE_UNIT }o--|| COURSE_CATEGORY : "classified by"
    SCHOOL_GL_RELATIONSHIP }o--|| GL_NUMBER_MASTER : "maps GL number"
    SCHOOL_GL_RELATIONSHIP }o--|| COURSE_BASE : "resolves base"
    USER_COURSE_ASSIGNMENT }o--|| USER_PREFERENCE : "assigned to user"
    USER_BASE_PERMISSION }o--|| COURSE_BASE : "grants base access"
    WORK_SCHOOL_SELECTION }o--|| SCHOOL : "selected school"
    WORK_COURSE_SELECTION }o--|| COURSE_BASE : "selected base"
    WORK_SCHOOL_INCOME }o--|| SCHOOL_AUDIT_LOG : "summarizes"
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
    }
    SCHOOL {
        string SchoolNumber
        string SchoolName
    }
    COURSE_BASE {
        string Base
        string SubBase
        string Category
        string SubCategory
        string BaseName
    }
    COURSE_UNIT {
        string ItemNumber
        string CourseNumber
    }
    COURSE_CATEGORY {
        string CategoryNumber
        string CategoryName
    }
    GL_NUMBER_MASTER {
        string GLNumber
        string Charge
        string Base
        string GLStore
    }
    USER_PREFERENCE {
        string User
    }
    USER_COURSE_ASSIGNMENT {
        string User
        string Scope
    }
    USER_BASE_PERMISSION {
        string User
        string Base
    }
    WORK_SCHOOL_INCOME {
        string Location
        string Base
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
    }
```

## 3. Entity Definitions

### 3.1 School Audit Log (SCHAUD)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC | numeric | School/location of the transaction |
| STITEM | numeric | Course item |
| STXTYP | numeric | Transaction type (CI / misc-income types) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date (MMDD day window in the query) |
| STRREF / STRRET / STRQTY | char / numeric | Reference, amount, quantity (used by report writers) |

### 3.2 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | numeric | Base number |
| SGBSBS | numeric | Sub-base |
| SGBCAT | numeric | Category |
| SGBSCT | numeric | Sub-category |
| SGBSNM | char | Base/school name (used for report column headings) |
| SGBMAJ | numeric | Major-base indicator (non-zero = reportable) |

### 3.3 GL Number Master (SGMMSH)

| Field | Type | Business meaning |
|---|---|---|
| SGLNUM | numeric | GL number |
| SMMNUM | numeric | Charge/segment number loaded into the mapping array |

### 3.4 School GL Relationship (SCHGLR)

| Field | Type | Business meaning |
|---|---|---|
| SGLCM2 / SGLDM2 | numeric | Course / detail code; 601 marks a course-income mapping |
| SGLCM1 / SGLDM1 | numeric | Major base used to resolve the base |

### 3.5 Workfile: School Income (WRKSCH)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC / SGBNUM / SGBSBS / SGBCAT / SGBSCT / STRREF / STITEM | mixed | The workfile key: location, base hierarchy, reference, item |

Built by SPM807 from SCHAUD records that pass the school/item/category/base lookups.

### 3.6 User Course Assignment (SCHUCT) / User Base Permission (SCHCPD)

| Field | Type | Business meaning |
|---|---|---|
| SUSBSL | char | Scope: 'A' = all, 'S' = specific (SCHCPD required) |
| (user + base key) | numeric | User and base-specific permission |

## 4. Relationship Descriptions

- A **School Audit Log** record is recorded at a **School** and belongs to a **Course
  Base**; its item is a **Course Unit** classified by a **Course Category**.
- **School GL Relationship** maps a **GL Number Master** entry to a **Course Base** (via
  SGMBSEL1); these mappings drive the misc-income workfile records (sub-base 2, category
  999).
- **User Course Assignment** and **User Base Permission** constrain which bases a user may
  report on; **User Preference** must exist for the user.
- The per-run workfiles (**Work School Selection**, **Work Course Selection**, **Work
  School Income**) are the transient bridge between the selection screen and the report
  writers.

## 5. Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job, not chained directly; the
  selection condition (centre = 1, transaction date within the From/To day window) is built
  in CL.
- WRKDP / WRKDLC / WRKSCH / WRKBSE are workfiles overridden per user/run; members are
  created (ADDMBR) and deleted (ZAPMBR) around the run.
- The report writers key WRKSCH differently per report format (see BR-017).

## 6. Known Gaps and Migration Notes

- Report writers SPM808/809/810/811/086/087 are not staged; their output layout is
  "Unable to determine from source code.".
- SCHGLI is in the SPM807 file table but the CHAINSCHGLI logic is commented out; its active
  use is "Unable to determine from source code.".
- Physical definitions of SCHAUD / TBLSTR / SGMBSE / SCHGLR / SGMMSH / SGMCCU / SGMCCT are
  not staged; field meanings inferred from usage.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S517) |
