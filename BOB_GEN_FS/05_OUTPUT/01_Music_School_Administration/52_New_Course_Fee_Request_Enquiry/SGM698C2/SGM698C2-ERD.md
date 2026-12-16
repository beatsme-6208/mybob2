# Entity-Relationship Diagram: New Course Fee Request Enquiry

**Module:** New Course Fee Request Enquiry
**Primary Program:** SGM698 (CL: SGM698C2)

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
        decimal Royalty_Percentage
        string Status
        int Created_By FK
        int Updated_By FK
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        int Unit_Number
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
    SCHOOL_USER {
        int User_Number PK
        string User_Name
    }

    NEW_COURSE_FEE_REQUEST }o--|| COURSE_UNIT_MASTER : "applies to"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "effective for store"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_USER : "created/updated by"
    COURSE_UNIT_MASTER }o--|| COURSE_MASTER : "belongs to"
    SYSTEM_OPTIONS ||--o{ NEW_COURSE_FEE_REQUEST : "GST rate applied at display time"
```

---

## Notes

- **New Course Fee Request** (physical: SGMCFF) stores the proposed fee structure for a course unit per store.
- **System Options** (physical: OPTIONS) provides the GST rate; it is applied at display time and not stored in the fee record.
- This module is read-only (enquiry mode — flag 'I'). No writes occur to any entity.
