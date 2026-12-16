# Entity-Relationship Diagram: Process Student Course Product IU

**Module:** Process Student Course Product IU
**Primary Program:** SST923

```mermaid
erDiagram
    STUDENT_IU_BATCH_HEADER {
        int Batch_Number PK
        int IU_Number FK
        int School_Store FK
        string Course_Unit_Code FK
        string Expense_Code FK
        int Expense_Store FK
        date Created_Date
        int Created_By FK
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
        date Start_Date
        date End_Date
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    INVENTORY_STOCK {
        int SKU_Number PK
        int Stock_Quantity
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    STUDENT_IU_BATCH_HEADER }o--|| COURSE_IU_HEADER : "based on"
    STUDENT_IU_BATCH_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_BATCH_HEADER }o--|| EDUCATION_USER : "created by"
    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_DETAIL }o--|| INVENTORY_STOCK : "reduces on processing"
```
