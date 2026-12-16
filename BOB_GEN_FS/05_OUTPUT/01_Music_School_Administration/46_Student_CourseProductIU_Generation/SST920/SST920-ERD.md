# Entity-Relationship Diagram: Student Course Product IU Generation

**Module:** Student Course Product IU Generation
**Primary Program:** SST920

```mermaid
erDiagram
    STUDENT_IU_BATCH_HEADER {
        int Batch_Number PK
        int School_Store FK
        string Course_Unit_Code FK
        string Expense_Code FK
        int IU_Number FK
        date Created_Date
        int Student_Count
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    COURSE_UNIT_MASTER {
        string Course_Unit_Code PK
        string Description
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
        date Start_Date
        date End_Date
    }

    STUDENT_IU_BATCH_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_BATCH_HEADER }o--|| COURSE_UNIT_MASTER : "associated with"
    STUDENT_IU_BATCH_HEADER }o--|| COURSE_IU_HEADER : "based on"
```
