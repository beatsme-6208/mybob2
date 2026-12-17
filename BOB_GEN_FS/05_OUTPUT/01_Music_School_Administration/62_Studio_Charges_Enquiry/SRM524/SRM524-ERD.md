# ERD: Studio Charges Enquiry (SRM524)

**Module:** Studio Charges Enquiry
**Menu Option S No:** 62

---

```mermaid
erDiagram
    STUDIO_OCCUPANCY_RECORD {
        int Studio_Number FK
        int Class_Number FK
        date Start_Date PK
        date End_Date
        decimal Charge_Amount
        string Status
    }
    STUDIO_MASTER {
        int Studio_Number PK
        int School_Store FK
        string Description
    }
    CLASS_MASTER {
        int Class_Number PK
        string Course_Unit_Code FK
        int School_Store FK
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Short_Name
    }
    STUDIO_INSTRUMENT_ASSIGNMENT {
        int Studio_Number FK
        int Instrument_Code PK
        string Description
    }
    STUDENT_PAYMENT_HISTORY_HEADER {
        int Payment_Number PK
        int Student_Number FK
        int Class_Number FK
        date Payment_Date
    }
    STUDENT_PAYMENT_DETAIL {
        int Payment_Number FK
        int Detail_Key PK
        decimal Amount
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    USER_PROFILE {
        int User_Number PK
        int Default_Store FK
    }

    STUDIO_OCCUPANCY_RECORD }o--|| STUDIO_MASTER : "for studio"
    STUDIO_OCCUPANCY_RECORD }o--|| CLASS_MASTER : "for class"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "for course unit"
    STUDIO_MASTER }o--|| SCHOOL_STORE : "at store"
    STUDIO_MASTER ||--o{ STUDIO_INSTRUMENT_ASSIGNMENT : "has instruments"
    STUDENT_PAYMENT_HISTORY_HEADER ||--o{ STUDENT_PAYMENT_DETAIL : "has details"
    USER_PROFILE }o--|| SCHOOL_STORE : "default store"
```

---

## ERD Notes

| Entity | Physical File(s) | Relationship |
|---|---|---|
| Studio Occupancy Record | SGMSTCL4, SGMSTCL5, SGMSTCL6 (logical views) | Three logical views provide different sort paths over the same Studio Occupancy file |
| Studio Master | SGMSTI (inferred) | Parent studio record |
| Class Master | SGMCLS | Class associated with each occupancy record |
| Course Unit Master | SGMCCU | Course unit name for display |
| Studio Instrument Assignment | SGMSTD | Instrument assigned to the studio |
| Student Payment History Header | SPMPYH | Payment header linked to student and class |
| Student Payment Detail | SPMPYD | Detail lines under each payment |
| School Store | TBLSTR | Store names for display |
| User Profile | SCHUALL1 | User's default store |
