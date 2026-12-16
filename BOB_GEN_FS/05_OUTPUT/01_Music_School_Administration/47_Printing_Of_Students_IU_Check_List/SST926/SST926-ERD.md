# Entity-Relationship Diagram: Printing Of Students IU Check List

**Module:** Printing Of Students IU Check List
**Primary Program:** SST926

```mermaid
erDiagram
    STUDENT_IU_TRANSACTION_HEADER {
        int Transaction_Number PK
        int IU_Number FK
        int Course_Store FK
        int Expense_Store FK
        date Created_Date
        int Created_By FK
        int Student_Count
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string Course_Unit_Code FK
        string IU_Description
        date Start_Date
        date End_Date
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    EDUCATION_USER {
        int User_Number PK
        string User_Name
    }

    STUDENT_IU_TRANSACTION_HEADER }o--|| COURSE_IU_HEADER : "based on"
    STUDENT_IU_TRANSACTION_HEADER }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_TRANSACTION_HEADER }o--|| EDUCATION_USER : "created by"
```
