# Exam Advice Comments Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Advice Comments Maintenance (SXM693) -- no CLP wrapper
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMCMM, SGMEXM (KRENAMEXGMEXML1 logical), MENUPRF, MENUCTL, SCHUSR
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

Five database files are accessed directly by the SXM693 module. There is NO change-log
file -- unlike sibling maintenance modules, this program writes no change-log rows. The
central entity is the **Exam Comment** (SXMCMM -- the maintained file, keyed by exam
number + comment number + comment group 1 + comment group 2). The **Exam Master** (SGMEXM
via logical KRENAMEXGMEXML1) resolves exam short names to exam numbers and back. The
**Menu User Profile Master** (MENUPRF) supplies the audit user number. System Control
(MENUCTL) provides screen text; the **School User Master** (SCHUSR) resolves audit user
numbers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Comment | SXMCMM | SCSRC | Exam Number + Comment Number + Group 1 + Group 2 (KCMM KLIST) | Central -- add / update / display one comment per key |
| Exam Master | SGMEXM (logical KRENAMEXGMEXML1 over RSGMEXM) | SCSRC | Short name (KRENAMEXGMEXML1 chain) / Exam Number (SGMEXM chain) | Validates the exam code; resolves exam number, name, and short name |
| Menu User Profile Master | MENUPRF | SCSRC (definition not staged) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Comments, Exam Master, Users, and Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_COMMENT {
        numeric ExamNumberKey
        numeric CommentNumberKey
        string CommentGroup1Key
        string CommentGroup2Key
        string CommentDescription
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
        numeric ValidatedDate
        numeric ValidatedTime
        numeric ValidatedBy
    }
    EXAM_MASTER {
        string ExamShortName PK
        numeric ExamNumber
        string ExamName
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_COMMENT }o--|| EXAM_MASTER : "exam number"
    EXAM_COMMENT }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_COMMENT }o--o| SCHOOL_USER : "created by"
    EXAM_COMMENT }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_COMMENT : "screen header for"
```

> **Rendering note:** EXAM_COMMENT reaches EXAM_MASTER once (by exam number) and
> SCHOOL_USER twice (created-by / updated-by). The comment key field names are not staged;
> the key shown is the program-side KCMM evidence (exam number + comment number + group 1
> + group 2, the two group parts added by the 2022-02-22 change). No change-log entity
> exists for this module.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Comment (SXMCMM)

**Purpose:** The central maintained store: one comment per exam number + comment number +
group 1 + group 2. Add / update (description, status, and -- in add mode -- the group
codes) / display; the only file written directly by this module.

> **Gap:** the SXMCMM file source is not staged. The fields below are those provable
> from SXM693.RPG usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number (key) | SXCEX# | Numeric 6,0 | Key part 1 (inferred) | From the exam master's SXMNUM |
| Comment Number (key) | SXCMM# | Numeric 6,0 | Key part 2 (inferred) | Entered or returned by the SXM694 search |
| Comment Group 1 (key) | SXCGP1 | Character 6 | Key part 3 (inferred, added 2022-02-22) | Translated via TBLF04 table 'SXCGP1' |
| Comment Group 2 (key) | SXCGP2 | Character 6 | Key part 4 (inferred, added 2022-02-22) | Translated via TBLF04 table 'SXCGP2' |
| Comment Description | SXCDSC | Character 180 | -- | CHECK(LC) upper-case entry on screen |
| Record Status | SXCSTS | Character 1 | -- | Translated via TBLF04 table 'SZSTSF'; value 'I' triggers the validation stamp |
| Created Date | SXCCDT | Numeric 8,0 (YMD) | -- | WSYSDT (system date) at add |
| Created Time | SXCCTI | Numeric 6,0 | -- | TTIME (system time) at add |
| Created By | SXCCID | Numeric 5,0 | -- | INUSR# (from MENUPRF) |
| Updated Date | SXCUDT | Numeric 8,0 (YMD) | -- | WSYSDT at add and every change |
| Updated Time | SXCUTI | Numeric 6,0 | -- | TTIME at add and every change |
| Updated By | SXCUID | Numeric 5,0 | -- | INUSR# at add and every change |
| Validated Date | SXCVDT | Numeric 8,0 (YMD) | -- | Stamped ONLY when status = 'I' (meaning of 'I': Unable to determine from source code) |
| Validated Time | SXCVTI | Numeric 6,0 | -- | Same condition as Validated Date |
| Validated By | SXCVID | Numeric 5,0 | -- | Same condition as Validated Date |

---

### 3.2 Exam Master (SGMEXM / KRENAMEXGMEXML1)

**Purpose:** Register of exams. Read-only. Chained two ways: by short name (SGMEXML1,
renamed KRENAMEXGMEXML1) to resolve the exam number, and by exam number (SGMEXM) to
resolve the short name and name for display.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from SXM693.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Short Name | SXMSNM (program field WXMSNM) | Character 8 | PK of the KRENAMEXGMEXML1 chain (inferred) | The search/maintenance code field |
| Exam Number | SXMNUM | Numeric 6,0 | -- | Becomes SXCEX#; SGMEXM chained by it |
| Exam Name | SXMNAM | Character 40 | -- | Displayed as WXMNAM |

---

### 3.3 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Gap:** the MENUPRF file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SXCCID / SXCUID / SXCVID |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 97 resolve the created-by /
updated-by names for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXCCID / SXCUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Screen header/footer text. Opened, chained once (key 1), closed at startup.
Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed row 1 col 18 |
| Screen Title | CTLSCR | Character 78 | Footer row 21 (SCRN1) / 22 (SCRN2) |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Comment | Exam Master | SXMCMM -> SGMEXM | Many-to-one (by exam number) | Confirmed | A comment belongs to one exam; the exam code is validated against the master (by short name) before any write, and the exam number is the first key part. |
| R-002 | Exam Comment | Menu User Profile Master | SXMCMM -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-003 | Exam Comment | School User Master | SXMCMM -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by numbers resolve to names for display; missing reference leaves the name blank. |
| R-004 | Exam Comment | System Control | SXMCMM -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Four-part key | KCMM = exam number + comment number + group 1 + group 2; the two group parts were added 2022-02-22 ("Add Group1 & Group2 as part of key"). Every chain uses this key. |
| Add vs change split | Add mode (indicator 51) writes a full record with full audit; change mode updates description, status (and re-moves the protected group fields), plus the updated audit. Key fields and created audit are immutable. |
| Validation stamp on status 'I' | SXCVDT/SXCVTI/SXCVID are stamped only when the status field equals 'I'; the business meaning of 'I': Unable to determine from source code. |
| Translation-driven validation | A coded field is valid only when TBLF04 finds its description in the table (SXCGP1 / SXCGP2 / SZSTSF); '?' keys fetch the table's first value via TBLF03. |
| No change log | No CHG001 call anywhere; the record's own audit fields are the only history. |
| Audit user from MENUPRF | The program resolves INUSR# itself from MENUPRF by job user ID (no CLP to pass it). |
| Roll keys read sequentially | Indicators 88/89 use READ/READPS over SXMCMM (not chain), resetting the key window at end of file / start of file. |
| Warning popup on missing record | The GETREC not-found path raises DEV500 warning 11 and loops on any key except '1'; purpose beyond the coded behaviour: Unable to determine from source code. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Comment file definition not staged | SXMCMM source is absent from staging. Field names/types inferred from RPG usage only. | Migration risk -- file must be recovered or rebuilt from the live system |
| Exam master definition not staged | SGMEXM/KRENAMEXGMEXML1 sources are absent; layout inferred from usage. | Migration risk |
| MENUPRF definition not staged | Chained by user ID for the audit number; layout unprovable. | Audit-stamp dependency |
| Search/print programs not staged | SXM505 (Cmd02 exam search) and SXM688CL (Cmd05 print) are absent; behaviours unprovable. | Search/print completeness |
| Translation tables not staged | TBLF04 tables SXCGP1 / SXCGP2 / SZSTSF contents unavailable; code meanings (incl. status 'I') unprovable. | Descriptions unprovable |
| Group key extension | The 2022-02-22 change extended the key with two group fields; any migrated data must carry valid group values or the key chain will miss. | Migration risk |
| No database-level referential integrity | R-001/R-002/R-003 are application-enforced. | Data integrity risk |
| No change-log audit | Unlike sibling modules, no before/after images are recorded anywhere. | Audit completeness risk |
| Shared utilities | DATE10, DAT507, MENUCTL (CTLSRC), TBLF03, TBLF04 (MMSRC), DEV500 (staged in _SUBPROGRAMS), SXM694 are external programs required at runtime. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Comments, Exam Master, Users, Control (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM693 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM693 ERD -- Business View v2.0*
*SGMEXM / MENUPRF / SXMCMM layouts partially inferred from SXM693.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*