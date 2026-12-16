# Entity-Relationship Diagram: Print Students IU Completion Listing

**Module:** Print Students IU Completion Listing
**Primary Program:** SST930

```mermaid
erDiagram
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    TEACHER_MASTER {
        int Teacher_Number PK
        string Teacher_Name
    }
    STUDENT_IU_TRANSACTION {
        int Transaction_Number PK
        int IU_Batch_Number FK
        int School_Store FK
        int Teacher_Number FK
        string Status
    }
    STUDENT_IU_BATCH {
        int Batch_Number PK
        int IU_Number FK
        string Status
    }
    COURSE_IU_HEADER {
        int IU_Number PK
        string IU_Description
    }
    SYSTEM_OPTION_TABLE {
        int Option_Number PK
        string Option_Value
    }

    STUDENT_IU_TRANSACTION }o--|| SCHOOL_STORE : "belongs to"
    STUDENT_IU_TRANSACTION }o--|| TEACHER_MASTER : "associated with"
    STUDENT_IU_TRANSACTION }o--|| STUDENT_IU_BATCH : "part of"
    STUDENT_IU_BATCH }o--|| COURSE_IU_HEADER : "based on"
    SYSTEM_OPTION_TABLE ||--o{ STUDENT_IU_TRANSACTION : "provides job queue for print"
```
