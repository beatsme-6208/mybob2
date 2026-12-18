# ERD — STC687 Merging Of Teacher Comm and Adjustment

**Program:** STC687  
**Menu S No:** 384  
**Module Title:** Merging Of Teacher Comm and Adjustment  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunHeader_STCPRHL1 {
        decimal PYYMM PK "Payroll Yr/Mth"
        char STPSTS "Batch Status (A=Approved)"
    }
    PayrollRunDetail_STCLPR {
        decimal PYYMM PK "Payroll Yr/Mth"
        decimal SCLNUM "Class Number (0=adjustment)"
        char STCPRF "Process Flag (C=Completed)"
    }
    LicenseePayrollRecord_SFLPRD {
        decimal PYYMM PK "Payroll Yr/Mth"
    }
    TransactionDate_SGMTRD {
        decimal YYYYMM PK "Current System Yr/Mth"
        decimal SGMPRD "Processing Day of Month"
    }
    HRDUser_HRDUSR {
        char INNUMB PK "User Internal Number"
    }
    SystemOptions_OPTIONS {
        decimal OPTKEY PK "Option Key"
        decimal CTLQNV "Option Numeric Value (days)"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Control Key (1)"
        char CTLCTR "School Name/Centre"
    }
    SystemOptions_OPTIONS ||--o{ PayrollRunHeader_STCPRHL1 : "key 8439 -> approve days"
    TransactionDate_SGMTRD ||--o{ PayrollRunHeader_STCPRHL1 : "YYYYMM -> PDAY"
    HRDUser_HRDUSR ||--o{ PayrollRunDetail_STCLPR : "HRD user may merge"
    PayrollRunHeader_STCPRHL1 ||--|{ PayrollRunDetail_STCLPR : "header governs detail records"
    PayrollRunDetail_STCLPR ||--o| LicenseePayrollRecord_SFLPRD : "same PYYMM"
    MenuControl_MENUCTL ||--o{ PayrollRunDetail_STCLPR : "screen header info"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| PayrollRunHeader_STCPRHL1 | STCPRHL1 | Checked for existence and Approved status before merge |
| PayrollRunDetail_STCLPR | STCLPR | Checked for YMS records; blocked if status = Completed or adj records remain |
| LicenseePayrollRecord_SFLPRD | SFLPRD | Checked for existence to confirm licensee payroll is complete |
| TransactionDate_SGMTRD | SGMTRD | Supplies teacher payroll processing day (PDAY) for approve-window calculation |
| HRDUser_HRDUSR | HRDUSR | Gating table — user must have an entry to reach merge screen |
| SystemOptions_OPTIONS | OPTIONS | Key 8439 provides number of approval days; key 8228 (via MENU16) provides job queue name |
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN2
    HRDUSR -->|HRD check| SCRN1
    SGMTRD -->|PDAY| ApproveWindow
    OPTIONS -->|8439 days| ApproveWindow
    ApproveWindow -->|Window check| SCRN2
    STCPRHL1 -->|Approved status| SCRN2
    STCLPR -->|Completed flag / adj check| SCRN2
    SFLPRD -->|Licensee existence| SCRN2
    SCRN2 -->|Confirmed PYYMM| STC553JQ_Batch
```
