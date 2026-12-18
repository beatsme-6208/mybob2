# ERD — STC828 Teacher Payroll Details By Teacher

**Program:** STC828  
**Menu S No:** 387  
**Module Title:** Teacher Payroll Details By Teacher  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal MTCHR# PK "Teacher Number"
        char STFNAM "First Name"
        char STLNAM "Last Name"
        decimal STCSTR "Teacher Base School"
    }
    PayrollRunDetailL3_STCLPRL3 {
        decimal MTCHR# PK "Teacher Number"
        decimal PYYMM PK "Payroll Yr/Mth"
        decimal SCLNUM "Class Number"
        char STCTYP "Payment Type (C=Commission)"
        decimal STCAPA "Amount"
        decimal STCCOA "Course Amount"
        char STCPRF "Process Flag"
        decimal STRNUM "School Number"
    }
    FranchisePayrollL7_SFLPRDL7 {
        decimal MTCHR# PK "Teacher Number"
        decimal PYYMM PK "Payroll Yr/Mth"
        char SFLLID "Franchise Licensee ID"
        decimal SFLPTT "Total Amount"
        decimal SFLPCM "Commission Amount"
        char SFLPRF "Process Flag"
        char SFLSTS "Status (P=Processed)"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User Internal Number"
        char SFLLID PK "Franchise Licensee ID"
    }
    TransactionDate_SGMTRD {
        decimal PYYMM PK "Payroll Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "MTCHR#"
    TeacherMaster_STCMST ||--|{ FranchisePayrollL7_SFLPRDL7 : "MTCHR#"
    FranchisePayrollL7_SFLPRDL7 }|--|| FranchiseUserAccess_SFRUAL : "SFLLID access check"
    TransactionDate_SGMTRD ||--o{ PayrollRunDetailL3_STCLPRL3 : "PYYMM processing date"
    MenuControl_MENUCTL ||--o{ PayrollRunDetailL3_STCLPRL3 : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| TeacherMaster_STCMST | STCMST | Validates Teacher# existence; provides teacher name fields and base school |
| PayrollRunDetailL3_STCLPRL3 | STCLPRL3 | Main YMS payroll data scanned by teacher+PYYMM to accumulate commission/adjustment amounts |
| FranchisePayrollL7_SFLPRDL7 | SFLPRDL7 | Franchise payroll data scanned by teacher+PYYMM |
| FranchiseUserAccess_SFRUAL | SFRUAL | Controls which Franchise Licensee IDs the user may access |
| TransactionDate_SGMTRD | SGMTRD | Provides payroll processing date for the entered Yr/Mth |
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    STCMST -->|Teacher validation + name| SCRN1
    SGMTRD -->|PDAY check| SCRN1
    STCLPRL3 -->|COMAMT / ADJAMT| Dispatcher
    SFLPRDL7 -->|FRCAMT| Dispatcher
    SFRUAL -->|Access gate| Dispatcher
    Dispatcher -->|COMAMT>0| STC679JQ_STC680JQ
    Dispatcher -->|ADJAMT>0| STC821_TypePrograms
    Dispatcher -->|FRCAMT>0| SFC704CL
```
