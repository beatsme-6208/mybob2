# Entity-Relationship Diagram: Print Course IU Approval Request

**Module:** Print Course IU Approval Request
**Primary Program:** SGM679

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
    }
    COURSE_IU_DETAIL {
        int IU_Number FK
        int SKU_Number FK
        int Quantity
    }
    WORK_SELECTION_FILE {
        string Member_Name PK
        int IU_Number FK
    }
    SYSTEM_OPTION_TABLE {
        int Option_Number PK
        string Option_Value
        string Description
    }
    INVENTORY_MASTER {
        int SKU_Number PK
        string Model_Number
        string Description
    }

    COURSE_IU_HEADER ||--o{ COURSE_IU_DETAIL : "contains"
    COURSE_IU_HEADER ||--o{ WORK_SELECTION_FILE : "selected into"
    COURSE_IU_DETAIL }o--|| INVENTORY_MASTER : "describes SKU"
    SYSTEM_OPTION_TABLE ||--o{ WORK_SELECTION_FILE : "provides job queue name"
```
