# Exam Payment Set Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Payment Set Maintenance (SXM687CL / SXM687)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMSET, SGMGRD (KRENAMEXGMGRDL1), MENUPRF, MENUCTL, SCHUSR, CHGLOG (via CHG001)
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

Five database files are accessed directly by the SXM687 module, plus the change-log file
written indirectly through the CHG001 utility. The central entity is the **Exam Payment
Set** (SGMSET -- the maintained file, keyed by transaction code 32 + grade number + bundle
grade number). The **Exam Grade Master** (SGMGRD via logical KRENAMEXGMGRDL1) resolves
grade codes to grade numbers. The **Menu User Profile Master** (MENUPRF) supplies the audit
user number. System Control (MENUCTL) provides screen text; the **School User Master**
(SCHUSR) resolves audit user numbers.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Payment Set | SGMSET | SCSRC | Transaction code (32) + Grade Number + Bundle Grade Number (KEYDTL KLIST) | Central -- add / update / display one payment set per grade pair |
| Exam Grade Master | SGMGRD (logical KRENAMEXGMGRDL1 over RSGMGRD) | SCSRC | Grade code (8 chars) | Validates both grade codes; resolves grade numbers, descriptions, and codes for display |
| Menu User Profile Master | MENUPRF | SCSRC (definition not staged) | System user ID | Supplies MENUSR -> INUSR#, the audit user number |
| School User Master | SCHUSR | SCSRC | User number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Change Log | CHGLOG (written via CHG001) | (utility-managed) | File 'SGMSET' + key = grade number + bundle grade number | Receives '*ADD' / '*CHG' / '*END' audit rows for every write |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Payment Sets, Grade Master, Users, and Change Log

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_PAYMENT_SET {
        numeric TransactionCodeAlways32
        numeric GradeNumberKey
        numeric BundleGradeNumberKey
        string ApplicantType
        string PaymentOption
        string RecordStatus
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE {
        string GradeCode PK
        numeric GradeNumber
        string GradeDescription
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
    CHANGE_LOG_ROW {
        string OperationFlag
        string FileID
        string ProgramID
        string KeyFields
        string BeforeImage
        string AfterImage
    }
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "priced grade"
    EXAM_PAYMENT_SET }o--|| EXAM_GRADE : "bundled grade"
    EXAM_PAYMENT_SET }o--o| MENU_USER_PROFILE : "audit user from"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "created by"
    EXAM_PAYMENT_SET }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_PAYMENT_SET : "screen header for"
    EXAM_PAYMENT_SET ||--o{ CHANGE_LOG_ROW : "audited by"
```

> **Rendering note:** EXAM_PAYMENT_SET reaches EXAM_GRADE twice (the priced grade and the
> bundle grade) and SCHOOL_USER twice (created-by / updated-by). The payment set key field
> names are not staged; the key shown is the program-side KEYDTL evidence (transaction code
> constant 32 + grade number + bundle grade number). CHANGE_LOG_ROW is written indirectly
> through the CHG001 utility, not by direct file access from SXM687.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Payment Set (SGMSET)

**Purpose:** The central maintained store: one payment set per exam grade + bundle grade
pair. Add / update (value fields only) / display; the only file written directly by this
module.

> **Gap:** the SGMSET file source is not staged. The fields below are those provable
> from SXM687.RPG usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Transaction Code (key) | SGPTXN | Numeric (20-position field, value 32) | Key part 1 (inferred) | Hard-coded constant WGPTXN = 32; meaning: Unable to determine from source code |
| Grade Number (key) | SGPNUM | Numeric 6,0 | Key part 2 (inferred) | From the exam grade master's SXMGNU |
| Bundle Grade Number (key) | SGPONM | Numeric 6,0 | Key part 3 (inferred) | From the bundle grade's SXMGNU |
| Applicant Type | SGPTYP | Character 1 | -- | Translated via TBLF04 table 'SXMTYP' |
| Payment Option | SGPOPT | Character 1 | -- | Translated via TBLF04 table 'SZTYPC' |
| Record Status | SGPSTS | Character 1 | -- | Translated via TBLF04 table 'SZSTSF' |
| Created Date | SGPCDT | Numeric 8,0 (YMD) | -- | WSYSDT (system date) at add |
| Created Time | SGPCTI | Numeric 6,0 | -- | TTIME (system time) at add |
| Created By | SGPCID | Numeric 5,0 | -- | INUSR# (from MENUPRF) |
| Updated Date | SGPUDT | Numeric 8,0 (YMD) | -- | WSYSDT at add and every change |
| Updated Time | SGPUTI | Numeric 6,0 | -- | TTIME at add and every change |
| Updated By | SGPUID | Numeric 5,0 | -- | INUSR# at add and every change |

---

### 3.2 Exam Grade Master (SGMGRD / KRENAMEXGMGRDL1)

**Purpose:** Register of exam grades. Read-only. Chained by grade code to validate the
entered codes and to resolve grade numbers, codes, and descriptions (both for the priced
grade and the bundle grade).

> **Gap:** the SGMGRD file source is not staged. Fields below are provable from SXM687.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (program field WXMGNM / WOMGNM) | Character 8 | PK of the chain (inferred) | The two search/maintenance fields |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes SGPNUM / SGPONM |
| Grade Description | SXMGDS | Character 40 | -- | Displayed as WXMGDS / WOMGDS |
| Grade Name | SXMGNM | Character 8 | -- | Resolved back to the code fields on roll-key loads |

---

### 3.3 Menu User Profile Master (MENUPRF)

**Purpose:** Maps the job's system user ID to the school user number used for the audit
stamp. Read-only. Chained on USERID (SDS 254-263); MENUSR -> INUSR# (0 when missing).

> **Gap:** the MENUPRF file source is not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System User ID | (chain key from USERID) | Character 10 | PK (inferred) | Job user profile name |
| Menu User Number | MENUSR | Numeric 5,0 | -- | Becomes INUSR#, stamped SGPCID / SGPUID |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chains 97 resolve the created-by /
updated-by names for display (best effort -- blank when missing).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SGPCID / SGPUID) |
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

### 3.6 Change Log Row (CHGLOG, written via CHG001)

**Purpose:** Audit trail of every add and change. SXM687 never touches the log file
directly; it calls CHG001 with the row components.

| Business Field Name | Program Field | Type | Notes |
|---|---|---|---|
| File ID | LOGFIL | Character 10 | 'SGMSET' |
| Key Fields | LOGKEY | Character 15 | Grade number concatenated with bundle grade number |
| Program ID | LOGPGM | Character 10 | 'SXM687' |
| Operation Flag | LOGFLD | Character 6-8 | '*ADD  ', '*CHG  ', or '*END    ' (terminator row) |
| Before Image | LBF | Character 40 | Fields concatenated: grade number, bundle grade number, applicant type, payment option, status (blank for adds) |
| After Image | LAF | Character 40 | Same concatenation of the new values |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Payment Set | Exam Grade Master | SGMSET -> SGMGRD | Many-to-one, twice (by grade number) | Confirmed | A payment set joins one priced grade and one bundle grade; both codes are validated against the grade master before any write. |
| R-002 | Exam Payment Set | Menu User Profile Master | SGMSET -> MENUPRF | Many-to-one, read-only | Confirmed | The job user ID resolves to the audit user number stamped on every write. |
| R-003 | Exam Payment Set | School User Master | SGMSET -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by numbers resolve to names for display; missing reference leaves the name blank. |
| R-004 | Exam Payment Set | System Control | SGMSET -> MENUCTL | n/a (screen header) | Confirmed | Screen text read once at startup. No writes. |
| R-005 | Exam Payment Set | Change Log Row | SGMSET -> CHGLOG (via CHG001) | One-to-many, write-only | Confirmed | Every add and change produces '*ADD'/ '*CHG' plus '*END' rows keyed by the grade pair. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Three-part key with constant | KEYDTL = transaction code (always 32) + grade number + bundle grade number; every chain uses this key. |
| Add vs change split | Add mode (indicator 51) writes a full record with fixed transaction 32 and full audit; change mode updates ONLY applicant type, payment option, and status plus the updated audit. Key fields are immutable. |
| Translation-driven validation | A value field is valid only when TBLF04 finds its description in the table (SXMTYP / SZTYPC / SZSTSF); '?' keys fetch the table's first value via TBLF03. |
| Change-log discipline | Two CHG001 calls per operation (operation row + '*END' terminator); before/after images are hand-concatenated field strings. |
| Audit user from MENUPRF | Unlike sibling maintenance modules that receive the user number as a parameter, SXM687CL passes no parameter; the program resolves INUSR# itself from MENUPRF. |
| Roll keys read sequentially | Indicators 88/89 use READ/READPS over SGMSET (not chain), resetting the key window at end of file. |
| Warning popup on missing record | The Cmd07 fall-through path raises DEV500 warning 11 and loops on any key except '1'; purpose beyond the coded behaviour: Unable to determine from source code. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Payment set definition not staged | SGMSET source is absent from staging. Field names/types inferred from RPG usage only. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade master definition not staged | SGMGRD/KRENAMEXGMGRDL1 sources are absent; layout inferred from usage. | Migration risk |
| MENUPRF definition not staged | Chained by user ID for the audit number; layout unprovable. | Audit-stamp dependency |
| Print program not staged | SXM688CL (Cmd05) is absent; print behaviour unprovable. | Reporting completeness |
| Translation tables not staged | TBLF04 tables SXMTYP / SZTYPC / SZSTSF contents unavailable; code meanings unprovable. | Descriptions unprovable |
| Transaction code 32 semantics | Hard-coded constant; business meaning unprovable. | Migration must preserve the value exactly |
| No database-level referential integrity | R-001/R-002/R-003 are application-enforced. | Data integrity risk |
| Shared utilities | DATE10, DAT507 (CTLSRC), TBLF03, TBLF04 (MMSRC), DEV500, CHG001 (staged in _SUBPROGRAMS), SXM508, SXM686 are external programs required at runtime. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Payment Sets, Grade Master, Users, Change Log (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM687 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM687 ERD -- Business View v2.0*
*SGMSET / SGMGRD / MENUPRF layouts partially inferred from SXM687.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*