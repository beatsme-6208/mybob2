# ERD — STC557 Teacher Payroll Listing

**Program:** STC557  
**Menu S No:** 386  
**Module Title:** Teacher Payroll Listing  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunDetail_STCLPR {
        decimal PYYMM PK "Payroll Yr/Mth"
        char STCPRF "Process Flag (C=Completed)"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User Internal Number"
        decimal STRNUM "School/Store Number"
        char SCHDFS "Default School Flag (Y/N)"
    }
    SchoolStore_TBLSTR {
        decimal STRNUM PK "School/Store Number"
        char STRNAM "School Name"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name/Centre"
    }
    SchoolUserLink_SCHUALL1 }|--|| SchoolStore_TBLSTR : "STRNUM -> school name"
    PayrollRunDetail_STCLPR ||--o{ SchoolUserLink_SCHUALL1 : "PYYMM readiness check"
    MenuControl_MENUCTL ||--o{ PayrollRunDetail_STCLPR : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| PayrollRunDetail_STCLPR | STCLPR | Checked to confirm HR merge is complete (status 'C') before allowing print |
| SchoolUserLink_SCHUALL1 | SCHUALL1 | Provides default school for the logged-in user at screen entry |
| SchoolStore_TBLSTR | TBLSTR | Validates entered school number and provides school name for display |
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    SCHUALL1 -->|Default school| SCRN1
    STCLPR -->|Merge complete flag| SCRN1
    TBLSTR -->|School name lookup| SCRN1
    SCRN1 -->|PYYMM + STR# + ADDFLG| STC541JQ_or_STC617JQ
```
