# ERD — STC574 Teacher Payroll Enquiry

**Program:** STC574  
**Menu S No:** 392  
**Module Title:** Teacher Payroll Enquiry  
**Last Updated:** 2026-12-17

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
        decimal TNUM PK "Teacher Number"
        decimal STCPYM PK "Payroll Yr/Mth"
        decimal STRNUM "School Number"
        decimal STCAPA "Amount"
        char STCTYP "Type"
    }
    MenuControl_MENUCTL {
        decimal CTLKEY PK "Key=1"
        char CTLCTR "School Name"
    }

    TeacherMaster_STCMST ||--|{ PayrollRunDetailL3_STCLPRL3 : "TNUM"
    MenuControl_MENUCTL ||--o{ PayrollRunDetailL3_STCLPRL3 : "screen header"
```

---

## Entity Descriptions

| Entity | Table | Role in Module |
|--------|-------|---------------|
| TeacherMaster_STCMST | STCMST | Validates teacher number; provides name fields |
| PayrollRunDetailL3_STCLPRL3 | STCLPRL3 | Scanned to verify payroll records exist and user has school authority |
| MenuControl_MENUCTL | MENUCTL | Provides school centre name for screen header |

---

## Data Flow

```mermaid
flowchart LR
    MENUCTL -->|School name| SCRN1
    STCMST -->|Teacher validation + name| SCRN1
    STCLPRL3 -->|Existence + authority check| SCRN1
    SCRN1 -->|TNUM + FRYM + TOYM| STC575
```
