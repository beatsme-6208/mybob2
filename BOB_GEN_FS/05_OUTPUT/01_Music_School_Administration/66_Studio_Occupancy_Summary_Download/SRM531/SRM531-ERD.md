# SRM531 — Studio Occupancy Summary Download: Entity Relationship Diagram

```mermaid
erDiagram
    STUDIO_OCCUPANCY_SCHEDULE {
        string ChargeNumber PK
        string StudentNumber FK
        string StoreCode FK
        string CourseCode FK
        string BookingMode
        string RoomCode
        string FeeStatus
        string ReportMonth
    }
    STUDENT {
        string StudentNumber PK
        string StudentName
    }
    STORE {
        string StoreCode PK
        string StoreName
        string StoreType
    }
    COURSE {
        string CourseCode PK
        string CourseName
        string DepartmentCode FK
    }
    DEPARTMENT {
        string DepartmentCode PK
        string DepartmentName
    }

    STUDENT ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "participates in"
    STORE ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "hosted at"
    COURSE ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "associated with"
    DEPARTMENT ||--o{ COURSE : "contains"
```
