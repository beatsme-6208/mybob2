# Examiner Master Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Master Maintenance (SXM540CL / SXM540)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMENR, STCMST, SXMTCH, SXMIVG, TBLFLD, MENUPRF, MENUCTL, SCHUSR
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

Seven database files are accessed directly by the SXM540 module. There is NO change-log
file. The central entity is the **Examiner** (SXMENR -- the maintained file, keyed by
examiner id). Each examiner links to one **Teacher Person** -- either a YMS student-teacher
(STCMST, type '1') or a non-YMS teacher (SXMTCH, type '0'). The **Examiner Invigilate
Grade** file (SXMIVG) holds the grades an examiner may invigilate; its existence blocks
deletion of the examiner, and it is initialised (via SXM545) when an examiner is added.
The **Table Field** file (TBLFLD) supplies the default teacher type. The **Menu User
Profile Master** (MENUPRF) supplies the audit user number. System Control (MENUCTL)
provides screen text; the **School User Master** (SCHUSR) resolves the updated-by user
number.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examiner | SXMENR | SCSRC | Examiner Id (SXRNUM) | Central -- add / update / delete one examiner record |
| YMS Student-Teacher Master | STCMST | SCSRC | Teacher Number (STFNAM parts, STNRIC, STQDAT) | Type '1' teacher source: name, NRIC (last 4), termination date |
| Non-YMS Teacher Master | SXMTCH | SCSRC | Teacher Number (SXFNAM parts, SXNRIC) | Type '0' teacher source: name, NRIC (last 4) |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner Id (first key part, inferred) | Read -- existence blocks examiner deletion |
| Table Field | TBLFLD | MMSRC | Table Name + value rows | Default teacher type for new records (TBLDEF='Y' row of table 'SXETTY') |
| Menu User Profile Master | MENUPRF | SCSRC (staged as MENUPRF.pf in _SUBPROGRAMS) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves the updated-by user number to a name (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Examiners, Teachers, Grades, Users, and Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
        numeric LastSeminarDate
        string Remark
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
        numeric TerminationDate
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
        string NricNumber
    }
    EXAM_INVIGILATE_GRADE {
        numeric ExaminerIdKey
        string GradeKeyParts
    }
    TABLE_FIELD_DEFAULT {
        string TableName
        string TableValue
        string TableDescription
        string DefaultFlag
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
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    EXAMINER ||--o{ EXAM_INVIGILATE_GRADE : "grades"
    EXAM_INVIGILATE_GRADE }o--|| EXAMINER : "blocks delete"
    TABLE_FIELD_DEFAULT ||--o{ EXAMINER : "default type for"
    EXAMINER }o--o| MENU_USER_PROFILE : "audit user from"
    EXAMINER }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAMINER : "screen header for"
```

> **Rendering note:** EXAMINER reaches YMS_TEACHER or NON_YMS_TEACHER depending on the
> teacher type ('1' or '0') -- application-enforced, not a database constraint. The NRIC
> is reduced to its last 4 characters (XCP2 of the NRIC data structure) on the examiner
> side for the change-guard comparison. EXAM_INVIGILATE_GRADE's remaining key parts are
> not provable from this module (only the examiner-id chain is used here). No change-log
> entity exists for this module.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examiner (SXMENR)

**Purpose:** The central maintained store: one record per examiner id. Add / update /
delete; the only file written (or deleted) directly by this module.

> **Gap:** the SXMENR file source is not staged. The fields below are those provable
> from SXM540.RPG usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id (key) | SXRNUM | Numeric 8,0 | PK (inferred) | The single search/maintenance field |
| Teacher Number | SXRTNU | Numeric 5,0 | -- | Joins STCMST (type '1') or SXMTCH (type '0') |
| Teacher Type | SXETTY | Character 1 | -- | '1' = YMS student-teacher, '0' = non-YMS; translated via TBLF04 table 'SXETTY'; default from TBLFLD |
| Last Seminar Date | SXLSMR | Numeric 8,0 (YMD) | -- | Entered DDMMYYYY, validated (SGM525/DAT506), stored YMD; must be <= system date |
| Remark | SXRDSC | Character 40 | -- | Free-text remark |
| Created Date | SXRSCD | Numeric 8,0 (YMD) | -- | WSYSD at add |
| Created Time | SXRSCH | Numeric 6,0 | -- | TIME at add |
| Created By | SXRSCM | Numeric 5,0 | -- | INUSR# at add |
| Updated Date | SXRSUD | Numeric 8,0 (YMD) | -- | WSYSD at add and every change |
| Updated Time | SXRSUH | Numeric 6,0 | -- | TIME at add and every change |
| Updated By | SXRSUM | Numeric 5,0 | -- | INUSR# at add and every change; resolved to a name via SCHUSR for display |

---

### 3.2 YMS Student-Teacher Master (STCMST)

**Purpose:** Register of YMS student-teachers. Read-only (type '1'). Chained by teacher
number to resolve the name parts, NRIC, and termination date.

> **Gap:** the STCMST file source is staged only as a reference copy in the SST930 folder.
> Fields below are provable from SXM540.RPG usage only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key, program field WXRTNU/SXRTNU) | Numeric 5,0 | PK (inferred) | From the examiner record |
| First Name | STFNAM | Character -- | -- | ARR004 name assembly part 1 |
| Last Name | STLNAM | Character -- | -- | ARR004 name assembly part 2 |
| Other Name | STONAM | Character -- | -- | ARR004 name assembly part 3 |
| NRIC Number | STNRIC | Character 9 | -- | Only the last 4 chars (XCP2) are kept for the change guard |
| Termination Date | STQDAT | Numeric 8,0 | -- | Non-zero AND <= system date -> "Teacher already terminated" (message 14) |

---

### 3.3 Non-YMS Teacher Master (SXMTCH)

**Purpose:** Register of non-YMS teachers. Read-only (type '0'). Chained by teacher
number to resolve the name parts and NRIC. Per the 18 Feb 2011 change, its address fields
were extended from 30 to 40 characters (not used by this module beyond the note).

> **Gap:** the SXMTCH file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | (chain key, program field WXRTNU/SXRTNU) | Numeric 5,0 | PK (inferred) | From the examiner record |
| First Name | SXFNAM | Character -- | -- | ARR004 name assembly part 1 |
| Last Name | SXLNAM | Character -- | -- | ARR004 name assembly part 2 |
| Other Name | SXONAM | Character -- | -- | ARR004 name assembly part 3 |
| NRIC Number | SXNRIC | Character 9 | -- | Only the last 4 chars (XCP2) are kept for the change guard |

---

### 3.4 Examiner Invigilate Grade (SXMIVG)

**Purpose:** Grades an examiner may invigilate. Read-only here: the module chains SXMIVG
on the examiner id; existence blocks deletion (message 09). The file is populated by
SXM545 (called on add with grade code 0; opened via SXM545C2 from Cmd04 with grade 999999)
-- module S465.

> **Gap:** the SXMIVG file source is not staged; only the examiner-id chain is provable.
> Remaining key parts: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | (chain key, program field WXRNUM) | Numeric 8,0 | Key part 1 (inferred) | Chain-only use in this module |

---

### 3.5 Table Field (TBLFLD)

**Purpose:** Table field definitions/defaults. Read-only. For new records: SETLL + READE
on table name 'SXETTY' until TBLDEF = 'Y'; TBLVAL becomes the default teacher type,
TBLDSC the default description.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Table Name | TBLNAM (program field) | Character 6 | 'SXETTY' |
| Table Value | TBLVAL | Character 6 | Default type value |
| Table Description | TBLDSC | Character 35 | Default type description |
| Default Flag | TBLDEF | Character 1 | 'Y' marks the default row |

---

### 3.6 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Note:** the MENUPRF layout is staged as _SUBPROGRAMS\MENUPRF.pf; fields below are the
> ones provable from SXM540.RPG usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SXRSCM / SXRSUM |

---

### 3.7 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 96 resolve the updated-by name
for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXRSUM) |
| User Name | SCHNAM | Character 30 | Displayed as Last Updated By name |

---

### 3.8 System Control (MENUCTL)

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
| R-001 | Examiner | YMS Student-Teacher Master | SXMENR -> STCMST | Many-to-one, read-only, when type = '1' | Confirmed | The teacher must exist in STCMST; name + NRIC last 4 resolved; terminated teachers (STQDAT set and past) are rejected on add. |
| R-002 | Examiner | Non-YMS Teacher Master | SXMENR -> SXMTCH | Many-to-one, read-only, when type = '0' | Confirmed | The teacher must exist in SXMTCH; name + NRIC last 4 resolved. |
| R-003 | Examiner | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | Deletion blocked while any grade record exists for the examiner (message 09). |
| R-004 | Examiner | Table Field | SXMENR -> TBLFLD | n/a (default source) | Confirmed | The TBLDEF='Y' row of table 'SXETTY' supplies the default teacher type for new records. |
| R-005 | Examiner | Menu User Profile Master | SXMENR -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-006 | Examiner | School User Master | SXMENR -> SCHUSR | Many-to-one, read-only, best effort | Confirmed | The updated-by number resolves to a name for display; missing reference leaves the name blank. |
| R-007 | Examiner | System Control | SXMENR -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Type-dependent teacher join | SXETTY '1' -> STCMST; '0' -> SXMTCH. The join target is chosen by the type field; both chains are read-only. |
| NRIC last-4 guard | Changing teacher number or type requires the NRIC last 4 (XCP2 of a 9-char NRIC) to match the loaded person's (message 15) -- 23 Sep 2016 change. |
| Duplicate check removed | The KENRL1 (type + teacher#) duplicate check against SXMENRL1 was commented out 23 Sep 2016; two examiner ids may share one teacher+type (higher/lower grade rationale in the source note). Message 13 is unreachable. |
| Delete guarded by grades | Cmd24 deletes only when SXMIVG holds no record for the examiner; no delete audit. |
| Add initialises grades | After WRIT, SXM545 is called directly with the new examiner id and grade code 0; Cmd04 re-enters SXM545 (via SXM545C2) with grade number 999999. |
| Default type from TBLFLD | New records take WXETTY/WXETYT from the TBLDEF='Y' row of table 'SXETTY'; the block re-runs on every GETREC with indicator 51 on. |
| Audit user from MENUPRF | SXM540CL passes no parameter; the program resolves INUSR# itself from MENUPRF. |
| No change log | No CHG001 calls; audit limited to the record's created/updated fields. |
| Screen date via DAT508 | This module uses DAT508 (not DATE10) for the screen date. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Examiner definition not staged | SXMENR source is absent from staging. Field names/types inferred from RPG usage only. | Migration risk -- file must be recovered or rebuilt from the live system |
| Teacher master definitions | STCMST staged only as a reference copy (SST930 folder); SXMTCH absent. Layouts inferred from usage. | Migration risk |
| Grade file definition not staged | SXMIVG source absent; only the examiner-id chain provable. | Migration risk |
| Search/print programs not staged | SXM543CL (Cmd02 search) and SXM549CL (Cmd05 print) are absent; STC621 (Cmd03 search) is absent (STC501 is staged). | Search/print completeness |
| Grade number 999999 semantics | Cmd04's constant second parameter to SXM545C2; meaning unprovable. | Migration/integration dependency |
| Cmd09 coded path | Cmd09 jumps to GETREC with a zeroed id and, as coded, takes the DEV500 not-found warning branch; intended add entry unprovable (latent defect). | Functional risk |
| Message 10 wording | Names "event code" -- copy/paste artifact from another module; documented verbatim. | Documentation accuracy |
| Commented-out blocks | SXMENRL1 F-specs (lines 31-32), direct CALL SXM545 (line 181), duplicate-check block (lines 446-455) -- noted per Fixed-Format rules. | Change-history fidelity |
| No database-level referential integrity | R-001/R-002/R-003/R-005/R-006 are application-enforced. | Data integrity risk |
| No change-log audit | Unlike sibling modules, no before/after images are recorded; deletes leave no trace. | Audit completeness risk |
| Shared utilities | DAT508, DAT507, DAT506, SGM525 (staged in _SUBPROGRAMS), ARR004, STC501 (staged), TBLF03, TBLF04, DEV500 (staged), SXM545/SXM545C2 (staged, S465) required at runtime. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Examiners, Teachers, Grades, Users, Control (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM540 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM540 ERD -- Business View v2.0*
*SXMENR / SXMTCH / SXMIVG layouts partially inferred from SXM540.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*