# Course Income Extract and Download
## Entity Relationship Diagram (Business View)
> **Module:** Course Income Extract and Download (SPM854CL / SPM854) -- S518
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, SCGIRX, SGPOST1, MENUPRF, MENUCTL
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
| Workfile: School Course Income | WRKSCH | location+base+...+item | Per-job member cleared and rebuilt by SPM857 (not staged) |
| Course Income Extract | SCGIRX | (set by SPM858, not staged) | Per-job member written by SPM858; source of the TXT attachment |
| Message Post File | SGPOST1 | (post row) | Per-job member source of the message file |
| User Preference | MENUPRF | user | Chained at start for the user's numeric identity |
| Menu Control | MENUCTL | -- | Read at start |

## 2. ERD Diagrams

### Figure 4 -- Course Income Extract and Download entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o{ SCHOOL_INCOME_WORKFILE : "summarized into"
    SCHOOL_INCOME_WORKFILE ||--o{ COURSE_INCOME_EXTRACT : "extracted by SPM858"
    COURSE_INCOME_EXTRACT ||--|| DOWNLOAD_ATTACHMENT : "copied to streamfile"
    MESSAGE_POST_FILE ||--|| DOWNLOAD_MESSAGE : "copied to streamfile"
    USER_PREFERENCE ||--o| SCHOOL_INCOME_WORKFILE : "user context for run"
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
    }
    SCHOOL_INCOME_WORKFILE {
        string Location
        string Base
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
    }
    COURSE_INCOME_EXTRACT {
        string ExtractRow
    }
    MESSAGE_POST_FILE {
        string MessageRow
    }
    DOWNLOAD_ATTACHMENT {
        string StreamfileName
        string TargetOption
    }
    DOWNLOAD_MESSAGE {
        string StreamfileName
        string TargetOption
    }
    USER_PREFERENCE {
        string User
        string NumericIdentity
    }
```

## 3. Entity Definitions

### 3.1 School Audit Log (SCHAUD)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC | numeric | School/location of the transaction |
| STITEM | numeric | Course item |
| STXTYP | numeric | Transaction type |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date; month window (day 01-31) applied in the query |

### 3.2 Workfile: School Course Income (WRKSCH)

Per-job member (cleared and rebuilt by SPM857, not staged). Re-keyed on the full key:
location, base, sub-base, category, sub-category, reference, item. Built from the month's
audit records; the build rules are "Unable to determine from source code." (SPM857 not
staged).

### 3.3 Course Income Extract (SCGIRX)

Per-job member written by SPM858 (not staged). Source of the TXT attachment (LF, PC
ASCII). Exact row layout: "Unable to determine from source code.".

### 3.4 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

### 3.5 User Preference (MENUPRF)

Chained at start to obtain the user's numeric identity. The email-address gate that used
this context (SGM670) is commented out.

## 4. Relationship Descriptions

- **School Audit Log** records for the selected month (centre = 1) are summarized into the
  per-job **School Course Income Workfile** by SPM857 (not staged).
- The workfile is re-keyed and extracted into **Course Income Extract** (SCGIRX) by SPM858
  (not staged).
- **Course Income Extract** and **Message Post File** are copied to streamfiles
  (attachment and message) and delivered by SMLFTPC1 to the targets from MENU55 options
  0214 and 0200 respectively.
- **User Preference** supplies the user context for the run (email gate disabled).

## 5. Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job, not chained directly; the
  selection condition (centre = 1, transaction date within the month day window) is built
  in CL.
- WRKSCH / SCGIRX / SGPOST1 are per-job members created (ADDMBR) and deleted (ZAPMBR)
  around the run.
- The delivery streamfile names and the email composition are built by DEV568/DEV584.

## 6. Known Gaps and Migration Notes

- SPM857 (workfile builder) and SPM858 (extract writer) are not staged; the extract scope
  and content are "Unable to determine from source code.".
- Physical definitions of SCHAUD / WRKSCH / SCGIRX / SGPOST1 are not staged; field
  meanings inferred from usage.
- The download targets (MENU55 0200/0214) are configuration values, not physical files.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S518) |
