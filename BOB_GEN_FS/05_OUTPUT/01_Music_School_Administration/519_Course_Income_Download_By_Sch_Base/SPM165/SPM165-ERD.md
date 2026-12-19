# Course Income Download By Sch/Base
## Entity Relationship Diagram (Business View)
> **Module:** Course Income Download By Sch/Base (SPM165CL / SPM165) -- S519
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, WRKDLC, WORKFILE, SGPOST1, TBLSTR, SGMBSE, MENUPRF, MENUCTL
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
| School Course Income Workfile | WRKSCH | location+base+...+item | Per-job member cleared and rebuilt by SPM167 (not staged) |
| Base List Workfile | WRKDLC | base number (WSTORE) | Per-job member holding up to 12 base numbers for the CSV columns |
| School List | TBLSTR | school # | School name/number for the CSV rows |
| Course Base | SGMBSE | base + sub-base + category + sub-category | Base names for the CSV column headings |
| CSV Output File | WORKFILE | (row, fixed 512) | Per-job member written by SPM166; source of the CSV attachment |
| Message Post File | SGPOST1 | (post row) | Per-job member source of the message file |
| User Preference | MENUPRF | user | Chained at start; email gate (SGM670) context |
| Menu Control | MENUCTL | -- | Read at start |

## 2. ERD Diagrams

### Figure 4 -- Course Income Download By Sch/Base entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o{ SCHOOL_INCOME_WORKFILE : "summarized into"
    SCHOOL_INCOME_WORKFILE }o--|| SCHOOL : "row per school"
    SCHOOL_LIST ||--|| SCHOOL : "name and number"
    BASE_LIST_WORKFILE }o--|| COURSE_BASE : "base number to name"
    COURSE_BASE ||--o{ SCHOOL_INCOME_WORKFILE : "base column"
    SCHOOL_INCOME_WORKFILE ||--o{ CSV_OUTPUT_FILE : "rows written by SPM166"
    CSV_OUTPUT_FILE ||--|| DOWNLOAD_ATTACHMENT : "copied to streamfile"
    MESSAGE_POST_FILE ||--|| DOWNLOAD_MESSAGE : "copied to streamfile"
    USER_PREFERENCE ||--o| CSV_OUTPUT_FILE : "email gate for run"
    SCHOOL {
        string SchoolNumber
        string SchoolName
    }
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
        string Amount
        string Quantity
    }
    SCHOOL_INCOME_WORKFILE {
        string Location
        string Base
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
        string TransactionType
    }
    BASE_LIST_WORKFILE {
        string BaseNumber
    }
    COURSE_BASE {
        string BaseNumber
        string BaseName
    }
    CSV_OUTPUT_FILE {
        string HeaderRow1
        string HeaderRow2
        string SchoolRow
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
| STXTYP | numeric | Transaction type (misc-income 04/24/44 flagged in the writer) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date; From-To day window applied in the query |
| STRRET / STRQTY | numeric | Amount and quantity (multiplied for the per-base amounts) |

### 3.2 School Course Income Workfile (WRKSCH)

Per-job member (cleared and rebuilt by SPM167, not staged); re-keyed on the full key:
location, base, sub-base, category, sub-category, reference, item. Build rules "Unable to
determine from source code.".

### 3.3 Base List Workfile (WRKDLC)

Per-job member (populated by SPM167, not staged). SPM166 reads it to obtain the base
numbers (WSTORE field, non-zero); each is chained to SGMBSE for the base name; up to 12
bases become the CSV column headings.

### 3.4 CSV Output File (WORKFILE)

Fixed 512-byte per-job output member. Two header rows (title row; column row with "School
Name", "School", "School Total" and up to 12 base names) followed by one row per school
(name, number, school total, per-base amounts), comma-separated and double-quoted.

### 3.5 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

## 4. Relationship Descriptions

- **School Audit Log** records in the From-To range (centre = 1) are summarized into the
  per-job **School Course Income Workfile** by SPM167 (not staged).
- The **Base List Workfile** maps each **Course Base** number to a name for the CSV column
  headings; each workfile record carries a **Course Base** value.
- **SPM166** reads the workfile and writes one row per **School** (name/number from the
  **School List**) into the **CSV Output File**, accumulating per-base amounts and the
  school total.
- **CSV Output File** and **Message Post File** are copied to streamfiles (attachment and
  message) and delivered by SMLFTPC1 to the MENU55 0214/0200 targets.
- **User Preference** supplies the user context; the email gate (SGM670) is active.

## 5. Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job; the selection condition
  (centre = 1, transaction date from day 01 of the From month to day 31 of the To month)
  is built in CL.
- WRKSCH / WRKDLC / WORKFILE / SGPOST1 are per-job members created (ADDMBR) and deleted
  (ZAPMBR) around the run; all overrides are released (DLTOVR *ALL) at the end.
- The CSV row width is fixed at 512 bytes; the detail row template varies (ADDRC6 to
  ADDRC12) with the number of base columns.

## 6. Known Gaps and Migration Notes

- SPM167 (workfile builder and base-list populator) is not staged; the CSV's school/base
  population is "Unable to determine from source code.".
- Physical definitions of SCHAUD / WRKSCH / WRKDLC / WORKFILE / SGPOST1 are not staged;
  field meanings inferred from usage.
- The download targets (MENU55 0200/0214) are configuration values, not physical files.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S519) |
