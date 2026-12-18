# Exam Fee Table Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Exam Fee Table Maintenance (SXM510CL / SXM510)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SGMEXF, SGMEXE, SGMGRD (KRENAMEEXMGRD), SCHUSR, MENUCTL, OPTIONS, INVDAT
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

Seven database files are accessed by the SXM510 module. The central entity is the
**Examination Fee Table** (SGMEXF -- the maintained file, keyed by exam grade number +
fee start date). The **Exam Grade Master** (SGMGRD via logical KRENAMEEXMGRD) resolves
grade codes to grade numbers and exam numbers. The **Examination Master** (SGMEXE) carries
the exam-level flags that drive the screen (period required, GST exempt). The **School
User Master** (SCHUSR) resolves audit user numbers; System Control (MENUCTL) provides
screen text; the Options record and Invoice Date record supply the GST-rate context.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Fee Record | SGMEXF | SCSRC | Exam Grade Number + Fee Start Date (FEEKEY KLIST; the older third key part SXEEDT was commented out 18/1/2016 and replaced by WXEEDT) | Central -- add / update / delete / display one fee record per grade per start date |
| Exam Grade Master | SGMGRD (logical KRENAMEEXMGRD, record format RSGMGRD renamed KRENAMEEXMGRD) | SCSRC | Grade Code (8 chars, program field SHRTNM) | Validates the entered grade code; supplies grade number (SXMGNU), description (SXMGDS), and exam number (SXMNUM) |
| Examination Master | SGMEXE | SCSRC | Exam Number (numeric, program field SXMNUM) | Supplies SXAPRF (period required flag) and SXAGST (GST flag) that drive the exam-period and GST rules |
| School User Master | SCHUSR | SCSRC | User Number (SCHNUM, 5,0) | Resolves created-by / updated-by user numbers to names (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1 -- codebase-wide pattern) | Screen header and footer text |
| Options Record | OPTIONS | (staged copy: 01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf) | Chain key 1 | Supplies CTLQAL (2 chars) -> VCODE, the vendor/context code passed to GETGST |
| Invoice Date Record | INVDAT | SCSRC (definition not staged) | Chain key 1 | Supplies the current date (DATCUR) and century (DATCEN) used to fetch the GST rate |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Fee Records, Grade/Exam Masters, Users, and Context

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_FEE_RECORD {
        numeric GradeNumberKey
        numeric FeeStartDateKey
        numeric FeeEndDate
        numeric ExamFeeAmount
        numeric FacilityFeeAmount
        numeric MiscFeeAmount
        numeric ExaminerFeeAmountAlwaysZero
        string GstFlag
        string RecordStatus
        numeric ExamPeriod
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
        numeric ExamNumber
    }
    EXAMINATION {
        numeric ExamNumber PK
        string PeriodRequiredFlag
        string GstFlag
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    GST_CONTEXT {
        string VendorCode
        numeric CurrentDate
        numeric Century
        numeric GstRate
    }
    EXAM_FEE_RECORD }o--|| EXAM_GRADE : "priced for grade"
    EXAM_GRADE }o--|| EXAMINATION : "belongs to exam"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "created by"
    EXAM_FEE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ EXAM_FEE_RECORD : "screen header for"
    GST_CONTEXT ||--o{ EXAM_FEE_RECORD : "rates the GST"
```

> **Rendering note:** EXAM_FEE_RECORD reaches SCHOOL_USER twice (created-by and
> updated-by user numbers). GST_CONTEXT is a derived context entity, not a single file:
> the vendor code comes from the Options record, the date/century from the Invoice Date
> record, and the rate from the GETGST utility. The fee record's key field names are not
> staged; the key shown is the program-side FEEKEY KLIST evidence (grade number + fee
> start date).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Fee Record (SGMEXF)

**Purpose:** The central maintained store: one fee record per exam grade per fee start
date, keyed by grade number + fee start date. Add / update / delete / display; the only
file written by this module.

> **Gap:** the SGMEXF file source is not staged. The fields below are those provable
> from SXM510.RPG usage only (RPG field names in the buffer moves); full record layout:
> Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Grade Number (key) | SXMGNU | Numeric 6,0 | Key part 1 (inferred) | Chained/set-ll for the clash scan; from the grade master's SXMGNU |
| Fee Start Date (key) | SXEEDT | Numeric 8,0 (YMD) | Key part 2 (inferred) | Displayed DMY; the FEEKEY second part; > system date enables delete |
| Fee End Date | SXENDT | Numeric 8,0 (YMD) | -- | 0 = open-ended (treated as 99999999 in the clash scan); must be current-or-future and >= start |
| Exam Fee Amount | SXEEXM | Numeric (packed, 2dp inferred) | -- | The mandatory fee base; message 08 when zero |
| Facility Fee Amount | SXEFAC | Numeric (packed, 2dp inferred) | -- | Must be <= Exam Fee Amount |
| Misc Fee Amount | SXEMIS | Numeric (packed, 2dp inferred) | -- | Must be <= Exam Fee Amount |
| Examiner Fee Amount | SXEEXR | Numeric (packed, 2dp inferred) | -- | Removed from the screen 2016; always written as 0 |
| GST Treatment Flag | SXEGST | Character 1 | -- | 'Y' inclusive / 'N' exclusive / 'A' no-GST |
| Record Status | SXESTS | Character 1 | -- | Screen field removed 2016; new records written 'A'; existing values untouched |
| Exam Period | SXEEPR | Numeric 6,0 (YYYYMM) | -- | Written only when the exam's period-required flag (SXAPRF) = 'Y', else 0 |
| Created Date | SXECDT | Numeric 8,0 (YMD) | -- | Screen date (DATE10) at add |
| Created Time | SXECTI | Numeric 6,0 | -- | System TIME at add |
| Created By | SXECID | Numeric 5,0 | -- | INNUMB parameter (user number from SGM580) |
| Updated Date | SXEUDT | Numeric 8,0 (YMD) | -- | Screen date at update/add |
| Updated Time | SXEUTI | Numeric 6,0 | -- | System TIME at update/add |
| Updated By | SXEUID | Numeric 5,0 | -- | INNUMB parameter |
| (Initialised-only field) | SXECOM | Numeric | -- | Zeroed by INTVAL before every add/copy; purpose: Unable to determine from source code |

---

### 3.2 Exam Grade Master (SGMGRD / KRENAMEEXMGRD)

**Purpose:** Register of exam grades. Read-only. Chained by grade code (SHRTNM, 8 chars)
to validate the entered code and to resolve grade number, description, and owning exam
number. The record format RSGMGRD is renamed KRENAMEEXMGRD in the F-spec.

> **Gap:** the SGMGRD file source is not staged. Fields below are provable from SXM510.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (program field SHRTNM) | Character 8 | PK of the chain (inferred) | The search/maintenance field; DSPF 8A position 9,31 (SCRN1) / 3,29 (SCRN2) |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes the fee record key part 1 |
| Grade Description | SXMGDS | Character (inferred 40) | -- | Displayed as EXGRDS beside the code |
| Exam Number | SXMNUM | Numeric | -- | Chains the Examination Master (SGMEXE) |

---

### 3.3 Examination Master (SGMEXE)

**Purpose:** Register of examinations. Read-only. Chained by exam number (from the grade
master's SXMNUM) to fetch the two flags that drive screen behaviour.

> **Gap:** the SGMEXE file source is not staged. Fields below are provable from SXM510.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM | Numeric | PK (inferred) | Chain key |
| Period Required Flag | SXAPRF | Character 1 | -- | 'Y' -> indicator 13 on -> exam period mandatory and written to SXEEPR |
| GST Flag | SXAGST | Character 1 | -- | 'N' -> fee record GST forced to 'A' with rate 0 (GST-exempt exam) |

---

### 3.4 School User Master (SCHUSR)

**Purpose:** Register of system users. Read-only. Chained by user number (5,0) to resolve
the created-by / updated-by names on the maintenance screen (best effort -- a missing user
leaves the name blank).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\` staged reference (record format RSCHUSR, key SCHNUM
per the sibling SXM694 documentation).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| User Number | SCHNUM | Numeric 5,0 | PK; chain key (from SXECID / SXEUID) |
| User Name | SCHNAM | Character 30 | Displayed as Created By / Updated By name |

---

### 3.5 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on both
screens. Opened input-only and chained once (key 1) at startup. Read-only.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | REFFLD on both screens (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21, col 2) |

---

### 3.6 Options Record (OPTIONS) and Invoice Date Record (INVDAT)

**Purpose:** GST-rate context. OPTIONS is chained key 1; field CTLQAL (2 chars) is moved
to VCODE. INVDAT is chained key 1; DATCUR (current date, YMD) and DATCEN (century) feed
the GETGST call (VCODE, century, date -> rate, valid flag). OPTIONS.pf is staged
(`01_SOURCE_FILE\_SUBPROGRAMS\OPTIONS.pf`); INVDAT is not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Vendor/Context Code | CTLQAL (OPTIONS) | Character 2 | Moved to VCODE; input to GETGST |
| Current Date | DATCUR (INVDAT) | Numeric (YMD, 6-position) | Input to GETGST |
| Century | DATCEN (INVDAT) | Numeric (YMD-CENTRY) | Input to GETGST |
| GST Rate | (GETGST output IRATE) | Numeric 5,2 | Stored as GSTRA/GSTRAT; displayed as the rate percent |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Fee Record | Exam Grade Master | SGMEXF -> SGMGRD | Many-to-one (by grade number) | Confirmed | Every fee record is priced for one exam grade; the grade code entered on the screen resolves to the grade number used as key part 1. |
| R-002 | Exam Grade Master | Examination Master | SGMGRD -> SGMEXE | Many-to-one (by exam number) | Confirmed | Each grade belongs to one exam; the exam's flags drive the period-required and GST-exempt rules. |
| R-003 | Examination Fee Record | School User Master | SGMEXF -> SCHUSR | Many-to-one, read-only, best effort (x2) | Confirmed | Created-by / updated-by user numbers (SXECID / SXEUID) chain SCHUSR for names; missing reference leaves the name blank. |
| R-004 | Examination Fee Record | System Control | SGMEXF -> MENUCTL | n/a (screen header) | Confirmed | Screen text from System Control, read once at startup. No writes. |
| R-005 | Examination Fee Record | GST Context (OPTIONS + INVDAT + GETGST) | SGMEXF -> OPTIONS, INVDAT | Derived, read-only | Confirmed | The GST rate used for display computations and the add/copy default comes from GETGST(VCODE, century, date); the rate stored on no file -- only the flag SXEGST is stored. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-part fee key | FEEKEY = grade number + fee start date. The 18/1/2016 change replaced the old third key part SXEEDT with WXEEDT (commented line 75); the clash scan positions by grade number only (SETLL/READE). |
| Date-range uniqueness | No two records of the same grade may have overlapping fee periods; open end dates are treated as 99999999; the record being edited is excluded from its own clash scan. |
| GST is computed, not stored per amount | Only the flag (SXEGST) and the three input amounts are stored; Fee Excl. GST / GST Amount / Total Exam Amount are recomputed on every display and validation (same code in ASSVAL and the validate block). |
| Examiner fee retired | SXEEXR is always written as 0 (lines 799, 838); the EXMAMT screen field and its validation are commented out (18016C***). |
| Status retired from the screen | SXESTS is written 'A' on add and never changed thereafter by this module; the RECSTS/RECDSC fields and validation are commented out (25026C***). |
| Exam period is conditional | SXEEPR is written only when the exam's SXAPRF = 'Y' (indicator 13); otherwise 0. Period validations: mandatory, YYYYMM, year-range (DAT506), >= system month, >= fee start month. |
| Delete gate | Cmd24 is offered only when the record's start date > system date (indicator 34, set in ASSVAL); end-date editing only when the stored end date is 0 or > system date (indicator 35). |
| Audit user number | INNUMB (from SGM580 via the controller) is stored on every create/update as SXECID / SXEUID. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Fee table definition not staged | SGMEXF source is absent from staging. Field names/types inferred from RPG usage only. | Migration risk -- file must be recovered or rebuilt from the live system |
| Grade/exam master definitions not staged | SGMGRD/KRENAMEEXMGRD and SGMEXE sources are absent; layouts inferred from usage. | Migration risk |
| INVDAT definition not staged | Used only for date/century in RTRGST; layout unprovable. | Minor -- rate fetch depends on GETGST internals |
| SXM516 not staged | The Cmd03 fee search popup is not in staging; its behaviour beyond the call interface is unprovable. | Search completeness unprovable |
| No database-level referential integrity | R-001/R-002/R-003 are application-enforced. | Data integrity risk |
| Status values left untouched | Records keep historical SXESTS values ('A'/'I' from before 2016); the module can no longer change them. | Data carries retired status semantics |
| Shared utilities | DATE10, DAT507, DAT506, SGM525, GETGST, SXM508, SXM568CL are external programs required at runtime. | Deployment dependency on utility libraries |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Fee Records, Grade/Exam Masters, School Users, GST Context (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM510 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM510 ERD -- Business View v2.0*
*SGMEXF / SGMEXE / SGMGRD / INVDAT layouts partially inferred from SXM510.RPG (file sources not staged); OPTIONS.pf staged copy available*
*Document standard: Business View v2 | December 2026*