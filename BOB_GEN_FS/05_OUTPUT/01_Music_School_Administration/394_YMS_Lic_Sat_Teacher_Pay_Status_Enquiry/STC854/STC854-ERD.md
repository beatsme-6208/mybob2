# ERD — STC854 YMS/Lic/Sat Teacher Pay Status Enquiry

**Program:** STC854  
**Menu S No:** 394  
**Module Title:** YMS/Lic/Sat Teacher Pay Status Enquiry  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PayrollRunDetail_STCLPR {
        decimal WYYMM PK "Payroll Yr/Mth"
        char STCPRF "Process Flag (C=Completed)"
        char STCTYP "Payment Type"
        char STCITM "Item Type (M=Merged)"
        decimal STCNUM "Teacher Number"
        decimal SCLNUM "Class Number"
    }
    FranchisePayrollLC_SFLPRDLC {
        decimal WYYMM PK "Payroll Yr/Mth"
        decimal YFLLID "Licensee ID"
        decimal YFLSTR "Satellite School Number"
        decimal YNPAMT "Pending Amount"
        decimal YAPAMT "Approved Amount"
    }
    SchoolStore_TBLSTR {
        decimal STRNUM PK "School Number"
        char STRNAM "School Name"
    }
    FranchiseUserAccess_SFRUAL {
        decimal INNUMB PK "User Internal#"
        char SFLLID "Franchise Licensee ID"
    }
    MenuProfile_MENUPRF {
        char USERID PK "System User ID"
        decimal MENUSR "Internal User#"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }
    FranchiseCentreStore_SFCSTR {
        char SFLLID PK "Licensee ID"
        char SFCNM "Centre Name"
    }
    TableStoreName_TBLSTX {
        decimal STRNUM PK "School Number"
        char TSSNAM "Short Name"
    }

    FranchisePayrollLC_SFLPRDLC ||--|| SchoolStore_TBLSTR : "YFLSTR school"
    FranchisePayrollLC_SFLPRDLC ||--|| FranchiseCentreStore_SFCSTR : "YFLLID"
    FranchisePayrollLC_SFLPRDLC ||--|| TableStoreName_TBLSTX : "school short name"
    PayrollRunDetail_STCLPR ||--o{ FranchisePayrollLC_SFLPRDLC : "WYYMM merged check"
    MenuProfile_MENUPRF ||--|| FranchiseUserAccess_SFRUAL : "USERID"
    MenuControl_MENUCTL ||--o{ FranchisePayrollLC_SFLPRDLC : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| PayrollRunDetail_STCLPR | STCLPR | Checked on startup for already-merged status |
| FranchisePayrollLC_SFLPRDLC | SFLPRDLC | Main source: Licensee/Satellite payroll amounts per Yr/Mth |
| SchoolStore_TBLSTR | TBLSTR | School name lookup for Satellite rows |
| FranchiseCentreStore_SFCSTR | SFCSTR | Licensee centre name |
| TableStoreName_TBLSTX | TBLSTX | School short name |
| FranchiseUserAccess_SFRUAL | SFRUAL | User franchise access control |
| MenuProfile_MENUPRF | MENUPRF | Maps system user ID to internal user number |
| MenuControl_MENUCTL | MENUCTL | Screen header |

---

## Data Flow

```mermaid
flowchart LR
    STCLPR -->|Merged check| STC854
    SFLPRDLC -->|Payroll amounts| SCRN2_Subfile
    TBLSTR + SFCSTR + TBLSTX -->|Names| SCRN2_Subfile
    SCRN2_Subfile -->|I + YFLLID!=0| SFC801
    SCRN2_Subfile -->|I + YFLLID=0| STC852
    SCRN1 -->|WSTS=OK| STC687CL
```
