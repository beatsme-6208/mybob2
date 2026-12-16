# SPM008 -- Entity Relationship Diagram
## Special Refund Authorisation
### Yamaha Music (Asia) -- Music School Administration

**Document Version:** 1.0
**Generated:** December 2026
**Source:** SPM008_Complete_Functional_Specification.md (Sections 10, 11, 12, Appendix A)

---

## 1. Executive Summary

| Item | Value |
|---|---|
| Total database files in module domain | 11 |
| Physical files (PF) | 9 |
| Logical files (LF / views) | 2 |
| Confirmed relationships | 2 |
| Inferred relationships | 5 |
| Unresolved tables | 1 (SPMRFA -- not in BIBASSRC/SCSRC) |
| Major database domains | AP Refund, Student Master, Course / Class, School / Store, System Config |
| Key findings | SPM034 source absent; SPMRFA source absent; single-student config in OPTIONS; no PK enforcement visible in source |

---

## 2. Schema and Table Inventory

| Table | Type | Description | Primary Key | Access Programs |
|---|---|---|---|---|
| SPMRPH | PF | Student Refund Payable -- base AP ledger | STNUMB + SPRNUM (inferred) | SPM008 (via LF), SPM033 (via LF), SPM034 (update -- source absent) |
| SPMRPHL1 | LF on SPMRPH | AP ledger view keyed STNUMB + SPRSTF + SPRSTR | Inherits from SPMRPH | SPM008, SPM033 |
| SSTMSX | LF on student master PF | Student master view keyed SSNUMB | Inherits from base PF | SPM008 |
| OPTIONS | PF | System configuration key-value table | Config key (inferred) | SPM008 |
| MENUCTL | PF | Store/school master | Store number (inferred) | SPM008, SPM033 |
| SPMRFA | PF | AP authorisation text reference | Refund reference number (inferred) | SPM033 |
| TBLSTR | PF | School / store short-name table | Store number (inferred) | SPM033 |
| SGMCLS | PF | Course class master | Class number (inferred) | SPM033 |
| SGMCCU | PF | Course unit master | Course unit number (inferred) | SPM033 |

---

## 3. Table Column Details (from Source Analysis)

### SPMRPH (Student Refund Payable)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| STNUMB | Packed numeric | PK (inferred) | Student number -- join key to SSTMSX |
| SPRNUM | Packed numeric | PK (inferred) | AP refund record number |
| SPRSTF | Character 1 | -- | Status: 'A' = active |
| SPRSTR | Packed numeric | -- | Store number |
| SPRRAA | Packed numeric | -- | Gross AP amount |
| SPRRDA | Packed numeric | -- | Applied amount |
| SPRRPA | Packed numeric | -- | Reprocess flag (0 = not yet reprocessed) |
| SPMRFA key | Unknown | FK (inferred) | Links to authorisation text in SPMRFA |

### SSTMSX (Student Master View)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| SSNUMB | Packed 8,0 | PK (view key) | Student number -- primary lookup key |
| SSNAME / WTNAME equiv | Character | -- | Student name (40 chars from WTNAME in SPM008) |

### OPTIONS (System Configuration)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Config key | Packed numeric | PK (inferred) | Key 8290 = Special Refund Authorisation config |
| CTLQNV | Packed numeric | -- | Authorised student number stored here |

### MENUCTL (Store Master)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Store number | Packed numeric | PK (inferred) | Operator's store |
| Store description | Character | -- | Displayed on screen header |

### TBLSTR (School Short Name)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Store number | Packed numeric | PK (inferred) | School / store identifier |
| Short name | Character | -- | Displayed in AP subfile |

### SGMCLS (Course Class)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Class number | Packed numeric | PK (inferred) | Linked from SPMRPH AP record |
| Class name | Character | -- | Displayed in AP subfile |

### SGMCCU (Course Unit)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Course unit number | Packed numeric | PK (inferred) | Linked from SPMRPH AP record |
| Course unit name | Character | -- | Displayed in AP subfile |

### SPMRFA (AP Authorisation Text)

| Column | Data Type | Key Type | Notes |
|---|---|---|---|
| Refund reference | Unknown | PK (inferred) | Column details not available from source code -- file not in BIBASSRC/SCSRC |
| Authorisation text | Unknown | -- | Displayed in AP subfile when *IN14 set |

---

## 4. Relationship Catalogue

| Parent Table | Parent Key | Child Table | Child Key | Relationship Type | Status | Evidence |
|---|---|---|---|---|---|---|
| SSTMSX (student) | SSNUMB | SPMRPH | STNUMB | One student to many AP records | Confirmed | SPM008 chains SSTMSX then READEs SPMRPHL1 by STNUMB -- same student number links both |
| SPMRPH | STNUMB + SPRNUM | SPMRFA | Refund reference | One AP record to one authorisation text | Inferred | SPM033 chains SPMRFA after reading SPMRPHL1 -- key structure assumed from naming |
| MENUCTL | Store number | SPMRPH (via SPRSTR) | SPRSTR | One store to many AP records | Inferred | SPMRPHL1 key includes SPRSTR; MENUCTL provides store context |
| TBLSTR | Store number | SPMRPH (SPRSTR) | SPRSTR | One store short name to many AP records | Inferred | SPM033 chains TBLSTR using store from SPMRPHL1 record |
| SGMCLS / SGMCCU | Course reference | SPMRPH | Course key fields | One course to many AP records | Inferred | SPM033 chains SGMCLS and SGMCCU using keys from SPMRPHL1 record -- exact join fields not visible in source |
| OPTIONS | Key 8290 | Program config (AUTSTD) | CTLQNV | Config to in-memory value | N/A | Direct single-record chain; not a table-to-table FK |

---

## 5. Mermaid ERD Diagrams

### 5.1 Core Domain ERD -- Special Refund Authorisation

```mermaid
erDiagram
    SSTMSX {
        packed SSNUMB PK
        char STUDENT_NAME
    }

    SPMRPH {
        packed STNUMB PK
        packed SPRNUM PK
        char SPRSTF
        packed SPRSTR
        packed SPRRAA
        packed SPRRDA
        packed SPRRPA
    }

    SPMRPHL1 {
        packed STNUMB FK
        char SPRSTF
        packed SPRSTR
    }

    SPMRFA {
        packed REFUND_REF PK
        char AUTH_TEXT
    }

    OPTIONS {
        packed CONFIG_KEY PK
        packed CTLQNV
    }

    MENUCTL {
        packed STORE_NBR PK
        char STORE_DESC
    }

    TBLSTR {
        packed STORE_NBR PK
        char SHORT_NAME
    }

    SGMCLS {
        packed CLASS_NBR PK
        char CLASS_NAME
    }

    SGMCCU {
        packed CU_NBR PK
        char CU_NAME
    }

    SSTMSX ||--o{ SPMRPH : "student has AP records"
    SPMRPH ||--o| SPMRFA : "AP record has auth text (inferred)"
    SPMRPH }o--|| TBLSTR : "AP record belongs to store (inferred)"
    SPMRPH }o--|| SGMCLS : "AP record linked to class (inferred)"
    SPMRPH }o--|| SGMCCU : "AP record linked to course unit (inferred)"
    SPMRPH ||--|{ SPMRPHL1 : "physical file keyed as LF view"
```

### 5.2 Inferred Relationships ERD

The following diagram shows only the inferred relationships -- those identified from matching key fields and program call context, not from explicit foreign key definitions in the source.

```mermaid
erDiagram
    SPMRPH {
        packed STNUMB PK
        packed SPRNUM PK
        packed SPRSTR
        char SPRSTF
    }

    SPMRFA {
        packed REFUND_REF PK
        char AUTH_TEXT
    }

    MENUCTL {
        packed STORE_NBR PK
        char STORE_DESC
    }

    TBLSTR {
        packed STORE_NBR PK
        char SHORT_NAME
    }

    SGMCLS {
        packed CLASS_NBR PK
        char CLASS_NAME
    }

    SGMCCU {
        packed CU_NBR PK
        char CU_NAME
    }

    SPMRPH ||--o| SPMRFA : "inferred -- auth text link"
    SPMRPH }o--|| TBLSTR : "inferred -- store from SPRSTR"
    SPMRPH }o--|| SGMCLS : "inferred -- class from AP record"
    SPMRPH }o--|| SGMCCU : "inferred -- course unit from AP record"
    SPMRPH }o--|| MENUCTL : "inferred -- store context"
```

> **Note:** All relationships in this diagram are inferred. They require validation by the database owner before FK constraints are added.

### 5.3 ERD Diagram (Rendered)

![Figure 4 -- Entity Relationship Diagram](diagrams/fig4_erd.jpg)

---

## 6. Program-to-Table Access Matrix

| Program | Table | Read | Write | Update | Delete | Purpose |
|---|---|---|---|---|---|---|
| SPM008 | MENUCTL | Yes | No | No | No | Retrieve store description for screen header |
| SPM008 | OPTIONS | Yes | No | No | No | Retrieve AUTSTD from key 8290 |
| SPM008 | SSTMSX | Yes | No | No | No | Validate student exists; retrieve name |
| SPM008 | SPMRPHL1 | Yes | No | No | No | Check for active AP record (SPRSTF='A') |
| SPM033 | SPMRPHL1 | Yes | No | No | No | Load active, unprocessed AP records into subfile |
| SPM033 | TBLSTR | Yes | No | No | No | Retrieve school short name for subfile |
| SPM033 | SGMCLS | Yes | No | No | No | Retrieve course class name for subfile |
| SPM033 | SGMCCU | Yes | No | No | No | Retrieve course unit name for subfile |
| SPM033 | SPMRFA | Yes | No | No | No | Retrieve authorisation text for subfile |
| SPM033 | MENUCTL | Yes | No | No | No | Retrieve store description for subfile header |
| SPM034 | SPMRPH | Unknown | Unknown | Likely | Unknown | AP authorisation processing -- source not found |

---

## 7. Database Design Findings

| Issue | Table(s) | Severity | Evidence | Recommendation |
|---|---|---|---|---|
| SPMRFA source not available | SPMRFA | Warning | Not found in BIBASSRC/SCSRC; SPM033 chains it at runtime | Locate SPMRFA in production library; stage source; confirm column structure |
| SPM034 processing unknown | SPMRPH | Critical | SPM034 source not in BIBASSRC; actual update logic to SPMRPH cannot be confirmed | Locate SPM034 in production library and document its writes to SPMRPH |
| No visible PK enforcement | SPMRPH, OPTIONS, MENUCTL, TBLSTR, SGMCLS, SGMCCU | Warning | OPM RPG source does not declare FK/PK constraints; physical file DDS source not analysed | Add PK constraints to PF DDS definitions; validate with DBA |
| Single-value authorisation config | OPTIONS | Warning | Key 8290 stores one student number; changing it overwrites previous authorisation | Replace OPTIONS config entry with a proper authorisation request table |
| No audit trail | SPMRPH | Warning | No visible write to an audit/log table from SPM008 or SPM033 | Add an authorisation audit table with operator ID, timestamp, student, and AP record reference |
| Inferred foreign keys | SPMRPH -> SPMRFA, TBLSTR, SGMCLS, SGMCCU | Info | Join keys assumed from program context; not explicit in source | Validate join fields with DBA and add FK constraints where confirmed |
| LF as only access path | SPMRPHL1 | Info | SPMRPHL1 is an LF on SPMRPH; all reading is via the LF -- base PF DDS not staged | Stage SPMRPH PF DDS to confirm base key structure |

---

## 8. Recommendations

| Area | Recommendation |
|---|---|
| Referential integrity | Add FK constraints on SPMRPH.STNUMB -> student master PF once SSTMSX base PF is confirmed |
| Missing source | Locate and stage SPM034 and SPMRFA to complete the full domain picture |
| Authorisation table | Replace OPTIONS key 8290 with a dedicated SPM_AUTH_REQUEST table (student, approver, timestamp, expiry, status) |
| Audit log | Create an SPM_AUTH_LOG table to record every special refund authorisation action |
| Index design | Confirm index on SPMRPH.STNUMB + SPRSTF + SPRSTR is in place (the LF key) for efficient AP balance lookup |
| PF DDS staging | Stage SPMRPH, SSTMSX base PF, SPMRFA DDS to confirm column structures and add to this ERD |
| Schema separation | Separate high-volume AP transaction tables (SPMRPH) from low-volume reference tables (TBLSTR, SGMCLS, SGMCCU, OPTIONS) in a modernised schema |

---

*End of SPM008 ERD Document*
*Generated: December 2026 -- Session 24*
*Source: SPM008_Complete_Functional_Specification.md, Sections 10-12 and Appendix A*
