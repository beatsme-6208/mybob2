# ERD — STC676 View/Print Individual Teacher Payroll

**Program:** STC676  
**Menu S No:** 420  
**Module Title:** View/Print Individual Teacher Payroll  
**Last Updated:** 2026-12-18 (copied+adapted from S393 set per rule 10.1; spot-checked against staged STC676CL.CLP and STC676.RPG)

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal TNUM PK "Teacher Number"
        char STFNAM "First Name"
        char STLNAM "Last Name"
    }
    PayrollRunDetailL3_STCLPRL3 {
        decimal TNUM PK "Teacher#"
        decimal STCPYM PK "Payroll Yr/Mth"
        decimal STRNUM "School Number"
        decimal STCAPA "Amount"
    }
    FranchisePayrollL7_SFLPRDL7 {
        decimal TNUM PK "Teacher#"
        decimal SFLTPY PK "Payroll Yr/Mth"
        char SFLLID "Franchise Licensee ID"
        char SFLSTS "Status (P=Processed)"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User Internal#"
        char SFLLID PK "Franchise Licensee ID"
    }
    SchoolProgramAccess_SCHPAL {
        char SCHPGM PK "Program Name"
        decimal SCHPSL "Required Access Level"
    }
    MarketingSlip_MKTSLP {
        decimal INNUMB PK "User Internal#"
        char MKSTYP "Type (C=Full Access)"
    }
    SchoolUserLink_SCHUALL1 {
        decimal INNUMB PK "User Internal#"
        char XSCDFS "Default Flag"
        decimal SCHALN "School Access Level"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "TNUM"
    TeacherMaster_STCMST ||--|{ FranchisePayrollL7_SFLPRDL7 : "TNUM"
    FranchisePayrollL7_SFLPRDL7 }|--|| FranchiseUserAccess_SFRUAL : "SFLLID"
    SchoolProgramAccess_SCHPAL ||--o{ SchoolUserLink_SCHUALL1 : "SCHPGM STC677"
    MarketingSlip_MKTSLP ||--o{ FranchisePayrollL7_SFLPRDL7 : "type C auth"
    MenuControl_MENUCTL ||--o{ PayrollRunDetailL3_STCLPRL3 : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| TeacherMaster_STCMST | STCMST | Validates teacher number; provides name |
| PayrollRunDetailL3_STCLPRL3 | STCLPRL3 | YMS payroll records — scanned for existence and authority |
| FranchisePayrollL7_SFLPRDL7 | SFLPRDL7 | Licensee/Satellite payroll — fallback if no YMS records |
| FranchiseUserAccess_SFRUAL | SFRUAL | Controls which Licensee IDs the user may access |
| SchoolProgramAccess_SCHPAL | SCHPAL | Determines if user's school level meets STC677 requirement |
| MarketingSlip_MKTSLP | MKTSLP | Broad franchise access check (type C = full access) |
| SchoolUserLink_SCHUALL1 | SCHUALL1 | Provides user's school access level |
| MenuControl_MENUCTL | MENUCTL | Screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    STCMST -->|Teacher validation + name| SCRN1
    SCHUALL1 + SCHPAL + MKTSLP -->|Authority flags| STC676
    STCLPRL3 -->|YMS existence + authority| Validation
    SFLPRDL7 + SFRUAL -->|Licensee authority| Validation
    Validation -->|TNUM + FRYM + TOYM| STC677
```
