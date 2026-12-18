# ERD — STC866 Teacher Adjustment Batch Enquiry

**Program:** STC866  
**Menu S No:** 391  
**Module Title:** Teacher Adjustment Batch Enquiry  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    AdjustmentBatchHeader_STCPRH {
        decimal STPNUM PK "Batch Number"
        decimal STPMTH "Adjustment Yr/Mth"
        char STPSTS "Batch Status"
        char STPTYP "Batch Type (1-4)"
        decimal STPBAM "Batch Total Amount"
        decimal STPCID "Created By Teacher ID"
        decimal STPCDT "Create Date (YMD)"
        decimal STRNUM "School Number"
    }
    PayrollRunHeader_STCPRHL1 {
        decimal STPMTH PK "Payroll Yr/Mth"
        decimal STRNUM PK "School Number"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User Internal Number"
        decimal STRNUM "Default School Number"
    }
    SchoolStore_TBLSTR {
        decimal STRNUM PK "School Number"
        char STRNAM "School Name"
        char STSHRT "School Short Name"
    }
    MenuProfile_MENUPRF {
        char USERID PK "System User ID"
        decimal MENUSR "Internal User Number"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    AdjustmentBatchHeader_STCPRH }|--|| SchoolStore_TBLSTR : "STRNUM"
    SchoolUserLink_SCHUALL1 ||--o{ AdjustmentBatchHeader_STCPRH : "default school filter"
    PayrollRunHeader_STCPRHL1 ||--o{ AdjustmentBatchHeader_STCPRH : "STPMTH pre-fill"
    MenuProfile_MENUPRF ||--|| SchoolUserLink_SCHUALL1 : "USERID -> INUSR#"
    MenuControl_MENUCTL ||--o{ AdjustmentBatchHeader_STCPRH : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| AdjustmentBatchHeader_STCPRH | STCPRH | Main data source — read sequentially and filtered for subfile display |
| PayrollRunHeader_STCPRHL1 | STCPRHL1 | Used to pre-fill default Adj Yr/Mth at startup |
| SchoolUserLink_SCHUALL1 | SCHUALL1 | Pre-loads user's default school |
| SchoolStore_TBLSTR | TBLSTR | Validates school number; provides school name and short name |
| MenuProfile_MENUPRF | MENUPRF | Maps system user ID to internal user number |
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUPRF -->|USERID -> INUSR#| STC866
    SCHUALL1 -->|Default school| SCRN1_Filters
    STCPRHL1 -->|Latest PYYMM| SCRN1_Filters
    TBLSTR -->|School name validation| SCRN1_Filters
    STCPRH -->|Batch records| SCRN2_Subfile
    STC866 -->|Option I + STPNUM| STC739
```
