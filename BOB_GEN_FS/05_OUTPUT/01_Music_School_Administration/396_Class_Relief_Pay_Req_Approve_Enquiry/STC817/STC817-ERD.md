# ERD — STC817 Class Relief Pay Req Approve Enquiry

**Program:** STC817  
**Menu S No:** 396  
**Module Title:** Class Relief Pay Req Approve Enquiry  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    ClassReliefL4_STCRELL4 {
        char SCRSTS "Status (C=Completed)"
        decimal SCLADT "Leave Application Date"
        decimal SCRDTE "Relief Date"
        char SCRPAY "Pay Flag (Y/N)"
        decimal SCCSTR "School Number"
        decimal SCAPP# "Application Number"
        decimal SCASEQ "Sequence Number"
        decimal SCMTC# "Teacher On Leave Number"
        decimal SCRTC# "Relief Teacher Number"
        decimal SCRRER "Relief Rate"
        decimal SXRRER "On-Leave Rate (from STCREX)"
    }
    TeacherApproveLeave_STCAPL {
        decimal SCAPP# PK "Application Number"
        char SAPLVT "Leave Type"
    }
    TeacherMaster_STCMST {
        decimal SCMTC# PK "Teacher Number"
    }
    TeacherRelief_STCREX {
        decimal YCAPP# PK "Application Number"
        decimal YCASQ# PK "Sequence Number"
        decimal SXPADT "Approval Date"
        decimal SXPATI "Approval Time"
        decimal SXRRER "On-Leave Rate"
    }
    TeacherContract_STCCNT {
        decimal SCRTC# PK "Teacher Number"
        decimal STNSDT "Contract Start Date"
        decimal STNEDT "Contract End Date"
    }
    SystemOptions_OPTIONS {
        decimal OPTKEY PK "Option Key"
        decimal CTLQNV "Numeric Value (backward days)"
    }
    TransactionDate_SGMTRD {
        decimal CURYM PK "Current Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    MenuProfile_MENUPRF {
        char QUSER PK "System User ID"
        decimal MENUSR "Internal User#"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    ClassReliefL4_STCRELL4 ||--|| TeacherApproveLeave_STCAPL : "SCAPP#"
    ClassReliefL4_STCRELL4 ||--|| TeacherMaster_STCMST : "SCMTC#"
    ClassReliefL4_STCRELL4 ||--o| TeacherRelief_STCREX : "YCAPP#+YCASQ#"
    TeacherRelief_STCREX ||--|| TeacherContract_STCCNT : "SCRTC#"
    SystemOptions_OPTIONS ||--o{ ClassReliefL4_STCRELL4 : "key 8310 backward days"
    TransactionDate_SGMTRD ||--o{ ClassReliefL4_STCRELL4 : "SCRDTE latest date"
    MenuProfile_MENUPRF ||--|| MenuControl_MENUCTL : "user identity"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| ClassReliefL4_STCRELL4 | STCRELL4 | Main data source: completed class relief records |
| TeacherApproveLeave_STCAPL | STCAPL | Provides leave type for subfile display |
| TeacherMaster_STCMST | STCMST | Teacher name lookup (on-leave and relief teachers) |
| TeacherRelief_STCREX | STCREX | Approval timestamps and on-leave rate |
| TeacherContract_STCCNT | STCCNT | Checks if relief teacher is a contract (fixed-pay) teacher |
| SystemOptions_OPTIONS | OPTIONS | Key 8310: backward window days |
| TransactionDate_SGMTRD | SGMTRD | Payroll processing date for latest date window |
| MenuProfile_MENUPRF | MENUPRF | Maps system user to internal number |
| MenuControl_MENUCTL | MENUCTL | Screen header |

---

## Data Flow

```mermaid
flowchart LR
    OPTIONS -->|Key 8310 backward days| DateWindow
    SGMTRD -->|PDAY latest date| DateWindow
    DateWindow -->|WBYMD8 + WLYMD8| STCRELL4_Filter
    STCRELL4_Filter -->|Status=C + date range + school auth| SCRN2_Subfile
    STCAPL + STCMST + STCREX -->|Names + rates| SCRN2_Subfile
    SCRN2_Subfile -->|I + YCAPP# + YCASQ#| STC732
```
