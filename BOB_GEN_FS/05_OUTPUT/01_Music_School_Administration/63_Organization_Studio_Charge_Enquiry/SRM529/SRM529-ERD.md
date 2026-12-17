# SRM529 — Organization Studio Charge Enquiry: Entity Relationship Diagram

```mermaid
erDiagram
    ORGANISATION {
        string OrganisationCode PK
        string OrganisationName
    }
    STUDIO_OCCUPANCY_DETAIL {
        string ChargeNumber PK
        string OrganisationCode FK
        string StoreCode FK
        string Status
        date StartDate
        date EndDate
        string BookingMode
        string RoomCode
        decimal ChargeAmount
    }
    STORE {
        string StoreCode PK
        string StoreName
    }

    ORGANISATION ||--o{ STUDIO_OCCUPANCY_DETAIL : "has"
    STORE ||--o{ STUDIO_OCCUPANCY_DETAIL : "hosted at"
```
