# Movement Txn Code Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Movement Txn Code Enquiry (SST612CL / SST612)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SSTMOV, SST612FM (workstation), MENUCTL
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
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

Two database files are accessed by the SST612 module. The module is read-only; the central
entity is the **Movement Transaction Code** record (SSTMOV).

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Movement Transaction Code | SSTMOV | SMVTXN (2,0) | Read-only reference data; chained, positioned (SETLL), and read sequentially to build the search subfile |
| System Control | MENUCTL | (positional, chain on 1) | Read-only; provides screen header (centred system name) and footer (screen title) |

---

## 2. ERD Diagrams

### Figure 4 -- Movement Txn Code Enquiry Entity Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MOVEMENT_TXN_CODE {
        numeric MovementTxnCode PK
        string TxnDescription
        string ShortName
        numeric MonthsBackward
        numeric MonthsForward
        numeric MonthsGap
        char MoveToOtherSchoolFlag
        char ExitReasonRequiredFlag
        char DisplayRecordFlag
        numeric TargetClass
        numeric ProvisionForFutureRef
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    SYSTEM_CONTROL {
        string SystemName
        string SystemNameCentred
        string ShortName
        string ScreenTitle
    }
    MOVEMENT_TXN_CODE }o--o| SYSTEM_CONTROL : "search screen header and footer"
```

> **Note on the relationship:** The link between the two entities is a screen-presentation
> link, not a data link -- the search screen displays both the movement transaction code
> list and the System Control header/footer text. There is no shared key between the two
> files.

---

## 3. Entity Definitions

### 3.1 Movement Transaction Code (SSTMOV)

**Purpose:** Reference table of movement transaction types used by the student movement
business. Each record defines one kind of student movement (for example a withdrawal or a
change) together with the movement rules that apply to it. Read-only in this module.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SSTMOV.pf` (staged; also staged in the
SST611_Student_Movement_Table folder).

| Field | Type | Business meaning |
|---|---|---|
| Movement Txn Code (SMVTXN) | Numeric 2,0 (PK) | Unique identifier for the movement type; the start and selection field on the search screen |
| Txn Description (SMVDSC) | Character 40 | Full description of the movement type; shown in the header line and in each list row |
| Short Name (SMVSNM) | Character 3 | Short label shown in each list row |
| Months Backward (SMVBCK) | Numeric 2,0 | Maximum number of months allowed for backward movement |
| Months Forward (SMVFWD) | Numeric 2,0 | Maximum number of months allowed for forward movement |
| Months Gap (SMVGAP) | Numeric 2,0 | Maximum month gap allowed between movements |
| Move To Other Sch (SMVXSH) | Character 1 | Flag: the movement may go to another school |
| Exit Reason Required (SMVRSF) | Character 1 | Flag: a class exit reason code is required |
| Target Class (SMVTGT) | Character 1 | Target class indicator; not displayed by this module |
| Display Record Flag (SMVDSP) | Character 1 | Flag: whether the code is listed in enquiry-mode search screens |
| Provision For Future Ref (SGLNUM) | Numeric 6,0 | Reserved field, not used by this module |
| Created Date (SMVCDT) | Numeric 8,0 | YYYYMMDD; set when the record was created |
| Created Time (SMVCTI) | Numeric 6,0 | HHMMSS; set when the record was created |
| Created By (SMVCID) | Numeric 5,0 | User number of the creator |
| Updated Date (SMVUDT) | Numeric 8,0 | YYYYMMDD; last update date |
| Updated Time (SMVUTI) | Numeric 6,0 | HHMMSS; last update time |
| Updated By (SMVUID) | Numeric 5,0 | User number of the last updater |

**Key design facts:**
- Single-part key on Movement Txn Code (SMVTXN), UNIQUE constraint at the file level
- File text: "Student Movement Txn Table"
- A logical file SSTMOVL1 is also staged (key on the same key field); SST612 does not use it -- it chains and reads the physical file directly

### 3.2 System Control (MENUCTL)

**Purpose:** Shared control record providing the system name and screen title text shown
in the header and footer of module screens. Accessible as a single record; read-only.
Source library: BIBASSRC/CTLSRC (no physical file definition staged in this module's
folder; field usage confirmed from the DSPF REFFLD references).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Character 40 | Full system name (not displayed by this module) |
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in the SCRN1 header row 1 |
| Short Name (CTLSHT) | Character 10 | Abbreviated system name (not displayed by this module) |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed at row 23 on SCRN3 |

**Key design facts:**
- SST612 explicitly OPENs, CHAINs (key 1), and CLOSEs the file at startup
- The file is opened with the UC (update capable) flag in the F-spec although only a read is performed

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | (search screen) | Movement Transaction Code | -- -> SSTMOV | One-to-many read | Confirmed | SST612 chains SSTMOV at the start code, then reads forward with SETLL/READ to build 14-row subfile pages. Read-only; no writes. |
| R-002 | (search screen) | System Control | -- -> MENUCTL | Many-to-one read | Confirmed | SST612 chains the single System Control record at startup for header and footer text. No writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | SST612 opens SSTMOV for keyed reading only. Movement transaction codes are maintained by another function (not confirmed from staged source of this module). |
| Display flag drives enquiry visibility | The Display Record Flag (SMVDSP) decides whether a code is listed when the program runs in enquiry mode. Maintenance-mode callers list all codes regardless of the flag. |
| No personal data | The file stores reference/audit data only; the audit fields hold numeric user numbers, not names. |
| Single key | SMVTXN (2-digit numeric) is the only key. Renaming a code requires delete and recreate in the maintaining function. |
| Screen-driven header | The System Control record supplies both header and footer text, keeping branding consistent across modules. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Maintaining program not identified | The staged source of this module does not name the program that creates or updates SSTMOV records. | Migration mapping incomplete for the write path of this table |
| Display flag semantics partial | Only the enquiry-mode use of the Display Record Flag is confirmed here; its effect in other callers is not traceable from this module's source. | Behaviour in other modules must be verified separately |
| MENUCTL physical definition not staged in this folder | Field list derived from DSPF REFFLD references and the shared CTLSRC usage pattern. | Minor -- fields CTLCTR and CTLSCR are confirmed in use |
| Audit fields are numeric user numbers | Created By / Updated By store user numbers without name resolution in this module. | Migration should map the user number domain |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | 2 (Figure 4) | Movement Txn Code Enquiry entity relationship diagram (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for this module set (Business View v2 -- entity names are UPPER_SNAKE business terms) |

---

*End of SST612 ERD -- Business View v2.0*
*Physical field names confirmed from local read of 01_SOURCE_FILE\_SUBPROGRAMS\SSTMOV.pf and 01_SOURCE_FILE\SST612CL_Movement_Txn_Code_Enquiry\SST612FM.dspf*
