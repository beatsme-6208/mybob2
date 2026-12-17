# SRM515 — Studio Occupancy Listing: Entity Relationship Diagram

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        string ChargeNumber PK
        string StudentNumber FK
        string OrganisationCode FK
        string BookingMode
        string RoomCode
        string StoreCode FK
        string FeeStatus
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
    DEPARTMENT {
        string DepartmentCode PK
        string DepartmentName
        string InstrumentCategory
    }
    COURSE {
        string CourseCode PK
        string CourseName
        string DepartmentCode FK
    }
    BOOKING_CHARGE_DETAIL {
        string ChargeNumber FK
        date ScheduleDate
        string TimeSlot
        string Status
    }

    STUDENT ||--o{ STUDIO_BOOKING_CHARGE_HEADER : "holds"
    ORGANISATION ||--o{ STUDIO_BOOKING_CHARGE_HEADER : "has"
    STORE ||--o{ STUDIO_BOOKING_CHARGE_HEADER : "hosted at"
    DEPARTMENT ||--o{ COURSE : "contains"
    STUDIO_BOOKING_CHARGE_HEADER ||--o{ BOOKING_CHARGE_DETAIL : "broken into"
```
