# ERD — STC702 Teacher Payroll NonPayout By Classes

**Program:** STC702  
**Menu S No:** 395  
**Module Title:** Teacher Payroll NonPayout By Classes  
**Last Updated:** 2026-12-17

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TeacherMaster_STCMST {
        decimal ZTCNUM PK "Teacher Number"
        char STFNAM "First Name"
        char STLNAM "Last Name"
    }
    ClassJournalL2_SGMCLJL2 {
        decimal ZTCNUM PK "Teacher Number"
        decimal SCLNUM "Class Number"
    }
    ClassMaster_SGMCLS {
        decimal SCLNUM PK "Class Number"
        char SCLSTS "Status (A=Active)"
        decimal SCLASD "Actual Start Date"
        decimal SCLMAX "Max Size"
        decimal SCLCUR "Current Size"
        decimal SCLRES "Reserved"
    }
    ClassJournalL1_SGMCLJL1 {
        decimal SCLNUM PK "Class Number"
        decimal SCJTCH PK "Teacher Number"
        char SCJDAY "Day of Week"
        decimal SCJSTI "Start Time"
        decimal SCJETI "End Time"
        decimal SCJSDT "Schedule Start Date"
        decimal SCJEDT "Schedule End Date"
        decimal STDSTR "Students Started"
        decimal STDNUM "Total Students"
    }
    CourseUnit_SGMCCU {
        decimal SGUNUM PK "Course Unit Number"
        char SGUSNM "Course Name"
    }
    PayrollControlFile_STCCLP {
        decimal SFPPYM PK "Payroll Yr/Mth"
        decimal SFPCLS PK "Class Number"
        decimal SFPTCH PK "Teacher Number"
        decimal SFPSTR "School Number"
        decimal SFPSCD "Create Date"
        decimal SFPSUH "Update Time"
    }
    TransactionDate_SGMTRD {
        decimal CURYM PK "Current Yr/Mth"
        decimal SGMPRD "Processing Day"
    }
    WorkRegister_WRKREG {
        char WGUTYP "Record Type"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    TeacherMaster_STCMST ||--|{ ClassJournalL2_SGMCLJL2 : "ZTCNUM"
    ClassJournalL2_SGMCLJL2 ||--|{ ClassMaster_SGMCLS : "SCLNUM"
    ClassMaster_SGMCLS ||--|{ ClassJournalL1_SGMCLJL1 : "SCLNUM"
    ClassMaster_SGMCLS ||--|{ CourseUnit_SGMCCU : "SGUNUM"
    ClassJournalL2_SGMCLJL2 ||--o| PayrollControlFile_STCCLP : "PYYMM+SCLNUM+ZTCNUM"
    TransactionDate_SGMTRD ||--o{ PayrollControlFile_STCCLP : "PYYMM from CURYM"
    WorkRegister_WRKREG ||--o{ ClassJournalL2_SGMCLJL2 : "staging area"
    MenuControl_MENUCTL ||--o{ TeacherMaster_STCMST : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| TeacherMaster_STCMST | STCMST | Validates teacher number; provides teacher name |
| ClassJournalL2_SGMCLJL2 | SGMCLJL2 | Main data: classes by teacher number |
| ClassMaster_SGMCLS | SGMCLS | Validates class is active; provides class size and start date |
| ClassJournalL1_SGMCLJL1 | SGMCLJL1 | Provides schedule details (day, times, dates) |
| CourseUnit_SGMCCU | SGMCCU | Provides course name for display |
| PayrollControlFile_STCCLP | STCCLP | Written/updated when 'X' selected; checked to pre-mark existing |
| TransactionDate_SGMTRD | SGMTRD | Provides payroll processing day for Yr/Mth determination |
| WorkRegister_WRKREG | WRKREG | Temporary staging file managed by CL work member |
| MenuControl_MENUCTL | MENUCTL | Screen header |

---

## Data Flow

```mermaid
flowchart LR
    SGMTRD -->|PDAY| PYYMM_Determination
    SGMCLJL2 -->|Classes by teacher| WRKREG_Staging
    SGMCLS + SGMCLJL1 + SGMCCU -->|Class details| WRKREG_Staging
    WRKREG_Staging -->|Staged records| SCRN2_Subfile
    STCCLP -->|Existing entries pre-mark X| SCRN2_Subfile
    SCRN2_Subfile -->|X selection| STCCLP_Write
    SCRN2_Subfile -->|L selection| SGM601
    SCRN2_Subfile -->|S selection| SST605
```
