# Entity-Relationship Diagram: Approve Course Product IU

**Module:** Approve Course Product IU
**Primary Program:** SGM676

```mermaid
erDiagram
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        string Expense_Code FK
        int Expense_Store FK
        date Start_Date
        date End_Date
        string Status
        date Approved_Date
        int Approved_By FK
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string Description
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
    COURSE_IU_HEADER }o--|| STATUS_TABLE : "status resolved from"
    COURSE_IU_HEADER }o--|| EDUCATION_USER : "approved by"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
```
