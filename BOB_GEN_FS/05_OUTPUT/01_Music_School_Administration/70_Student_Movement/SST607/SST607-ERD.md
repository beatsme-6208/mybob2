# SST607 — Student Movement: Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT {
        string StudentNumber PK
        string MemberNumber FK
        string StudentName
        string Status
    }
    REGISTRATION {
        string RegistrationNumber PK
        string StudentNumber FK
        string ClassCode FK
        string Status
        date EffectiveDate
    }
    CLASS {
        string ClassCode PK
        string ClassName
        string CourseCode FK
        string StoreCode FK
        string TeacherCode FK
        string Term
        string Day
        string TimeSlot
        string Status
        int VacancyCount
    }
    COURSE {
        string CourseCode PK
        string CourseName
        string DepartmentCode FK
    }
    STORE {
        string StoreCode PK
        string StoreName
    }
    PAYMENT {
        string PaymentNumber PK
        string RegistrationNumber FK
        string StudentNumber FK
        decimal Amount
        string PaymentType
        date PaymentDate
    }
    COURSE_EXIT_FEE {
        string FeeCode PK
        string CourseCode FK
        decimal FeeAmount
        string FeeType
    }
    MOVEMENT_TRANSACTION {
        string TransactionId PK
        string StudentNumber FK
        string FromClass FK
        string ToClass FK
        string MovementType
        date MovementDate
        string ProcessedBy
    }

    STUDENT ||--o{ REGISTRATION : "holds"
    CLASS ||--o{ REGISTRATION : "receives"
    COURSE ||--o{ CLASS : "offered as"
    STORE ||--o{ CLASS : "hosted at"
    REGISTRATION ||--o{ PAYMENT : "generates"
    COURSE ||--o{ COURSE_EXIT_FEE : "has"
    STUDENT ||--o{ MOVEMENT_TRANSACTION : "subject of"
    CLASS ||--o{ MOVEMENT_TRANSACTION : "source of"
    CLASS ||--o{ MOVEMENT_TRANSACTION : "target of"
```
