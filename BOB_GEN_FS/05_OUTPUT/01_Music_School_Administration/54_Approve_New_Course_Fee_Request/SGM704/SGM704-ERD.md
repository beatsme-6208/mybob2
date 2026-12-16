# Entity-Relationship Diagram: Approve New Course Fee Request

**Module:** Approve New Course Fee Request
**Primary Program:** SGM704

---

## Diagram

```mermaid
erDiagram
    NEW_COURSE_FEE_REQUEST {
        int Fee_Request_Number PK
        string Course_Unit_Code FK
        int Store_Number FK
        string Peak_Hour_Indicator
        date Fee_Start_Date
        date Fee_End_Date
        decimal Tuition_Fee
        decimal Misc_Fee
        decimal Facility_Fee
        decimal Other_Fee
        string Status
        string Pay_Indicator
        string Outstanding_Indicator
        int Approved_By FK
        date Approved_Date
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
        string Course_Code FK
    }
    COURSE_MASTER {
        string Course_Code PK
        string Course_Description
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    SYSTEM_OPTIONS {
        string Option_Key PK
        decimal GST_Rate
    }

    NEW_COURSE_FEE_REQUEST }o--|| COURSE_UNIT_MASTER : "applies to"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "effective for store"
    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "belongs to"
    SYSTEM_OPTIONS ||--o{ NEW_COURSE_FEE_REQUEST : "GST rate applied at display time"
```

---

## Notes

- **New Course Fee Request** (physical: SGMCFF) stores proposed fee structures. The Status field is updated to Approved on Cmd 08 confirmation.
- The entry filter screen (SCRN0) accepts a Course Code (from SGMCCT), not a Course Unit code — the approval list is thus filtered at the course level, covering all units within that course.
- SGM704 has no CL wrapper; access is controlled at the menu level.
