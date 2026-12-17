# SST600 — Student Registration: Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT {
        string StudentNumber PK
        string MemberNumber FK
        string StudentName
        string Status
    }
    HOUSEHOLD {
        string MemberNumber PK
        string HouseholdName
        string ContactNumber
        string EmailAddress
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
    REGISTRATION {
        string RegistrationNumber PK
        string StudentNumber FK
        string ClassCode FK
        date RegistrationDate
        string Status
        string PaymentStatus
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
    TEACHER {
        string TeacherCode PK
        string TeacherName
    }

    HOUSEHOLD ||--o{ STUDENT : "contains"
    STUDENT ||--o{ REGISTRATION : "makes"
    CLASS ||--o{ REGISTRATION : "receives"
    COURSE ||--o{ CLASS : "offered as"
    STORE ||--o{ CLASS : "hosted at"
    TEACHER ||--o{ CLASS : "teaches"
```
