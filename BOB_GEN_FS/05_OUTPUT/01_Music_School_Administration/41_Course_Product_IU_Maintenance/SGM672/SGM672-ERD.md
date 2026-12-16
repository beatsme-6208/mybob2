# Entity-Relationship Diagram: Course Product IU Maintenance

**Module:** Course Product IU Maintenance
**Primary Program:** SGM672

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string SKU_Option
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
        string Special_Instructions
        int Created_By FK
        date Created_Date
        int Updated_By FK
        date Updated_Date
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    EXPENSE_CODE_TABLE {
        string Expense_Code PK
        string Description
    }
    STORE_TABLE {
        int Store_Number PK
        string Store_Name
    }
    STATUS_TABLE {
        string Table_Name PK
        string Code PK
        string Description
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    COURSE_IU_HEADER }o--|| EXPENSE_CODE_TABLE : "uses"
    COURSE_IU_HEADER }o--|| STORE_TABLE : "charged to"
    COURSE_IU_HEADER }o--|| EDUCATION_USER : "created/updated by"
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
```
