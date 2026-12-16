# Entity-Relationship Diagram: Student IU Transaction Enquiry

**Module:** Student IU Transaction Enquiry
**Primary Program:** SST937

---

## Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        int Student_Number PK
        string Student_Name
    }
    IU_TRANSACTION_DETAIL {
        int Transaction_Batch_Number FK
        int Student_Number FK
        int Class_Number
        string Course_Unit_Code FK
        int Teacher_Number FK
        int SKU_Number FK
        string Status
    }
    IU_TRANSACTION_BATCH_HEADER {
        int Batch_Number PK
        int School_Store FK
        int IU_Number FK
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Short_Name
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Course_Unit_Short_Name
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string SKU_Description
    }
    SCHOOL_USER_ACCESS_LEVEL {
        int User_Number PK
        int Default_School_Store FK
    }

    STUDENT_MASTER ||--o{ IU_TRANSACTION_DETAIL : "has"
    IU_TRANSACTION_DETAIL }o--|| IU_TRANSACTION_BATCH_HEADER : "belongs to"
    IU_TRANSACTION_BATCH_HEADER }o--|| SCHOOL_STORE : "processed at"
    IU_TRANSACTION_DETAIL }o--|| COURSE_UNIT_MASTER : "for course unit"
    IU_TRANSACTION_DETAIL }o--|| INVENTORY_MASTER : "issues SKU"
    SCHOOL_USER_ACCESS_LEVEL }o--|| SCHOOL_STORE : "default school"
```

---

## Notes

- **IU Transaction Detail** (physical: SSTIUDL1 logical view) contains individual SKU-level records per student IU transaction.
- **IU Transaction Batch Header** (physical: SSTIUH) groups detail records into batches per school and IU definition.
- **School User Access Level** (logical: SCHUALL1) is used to retrieve the user's default school store on initial load.
- The module is read-only — no writes occur to any entity.
