# SRM537 — Studio Occupancy Download By Month: Entity Relationship Diagram

```mermaid
erDiagram
    STUDIO_OCCUPANCY_SCHEDULE {
        string ChargeNumber PK
        string StudentNumber FK
        string OrganisationCode FK
        string StoreCode FK
        string CourseCode FK
        string BookingMode
        string RoomCode
        string FeeStatus
        date ScheduleDate
        string Period
    }
    STUDENT {
        string StudentNumber PK
        string StudentName
    }
    ORGANISATION {
        string OrganisationCode PK
        string OrganisationName
    }
    STORE {
        string StoreCode PK
        string StoreName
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
    ORGANISATION ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "participates in"
    STORE ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "hosted at"
    COURSE ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "associated with"
    DEPARTMENT ||--o{ COURSE : "contains"
```
