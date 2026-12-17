# SRM536 — Studio Booking Extract By Period: Entity Relationship Diagram

```mermaid
erDiagram
    STUDIO_BOOKING {
        string BookingReference PK
        string StudentNumber FK
        string OrganisationCode FK
        string StoreCode FK
        string RoomCode FK
        date BookingDate
        string TimeSlot
        string BookingMode
        string Status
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
    STUDIO_ROOM {
        string RoomCode PK
        string RoomName
        string StoreCode FK
    }

    STUDENT ||--o{ STUDIO_BOOKING : "makes"
    ORGANISATION ||--o{ STUDIO_BOOKING : "makes"
    STORE ||--o{ STUDIO_BOOKING : "hosts"
    STUDIO_ROOM ||--o{ STUDIO_BOOKING : "used in"
    STORE ||--o{ STUDIO_ROOM : "contains"
```
