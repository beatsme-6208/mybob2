# Entity-Relationship Diagram: Studio Master/Instrument Maintenance

**Module:** Studio Master/Instrument Maintenance
**Primary Program:** SRM500

---

## Diagram

```mermaid
erDiagram
    STUDIO_MASTER {
        int School_Number FK
        int Studio_Number PK
        string Description
        int Seating_Capacity
        int Studio_Type FK
        string Status
        int Updated_By FK
        date Updated_Date
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }
    STUDIO_TYPE_TABLE {
        int Studio_Type_Code PK
        string Type_Description
    }
    STUDIO_INSTRUMENT_ASSIGNMENT {
        int School_Number FK
        int Studio_Number FK
        string Instrument_Code FK
    }
    STUDIO_OCCUPANCY_SCHEDULE {
        int School_Number FK
        int Studio_Number FK
        date Booking_Date
    }
    SCHOOL_USER {
        int User_Number PK
        string User_Name
    }

    STUDIO_MASTER }o--|| SCHOOL_STORE : "belongs to"
    STUDIO_MASTER }o--|| STUDIO_TYPE_TABLE : "typed as"
    STUDIO_MASTER ||--o{ STUDIO_INSTRUMENT_ASSIGNMENT : "has instruments"
    STUDIO_MASTER ||--o{ STUDIO_OCCUPANCY_SCHEDULE : "scheduled in"
    STUDIO_MASTER }o--|| SCHOOL_USER : "last updated by"
```

---

## Notes

- **Studio Master** (physical: SGMSTI) stores studio definitions per school store.
- **Studio Instrument Assignment** (physical: SGMSTD) maps instruments to studios; maintained via Cmd 04.
- **Studio Occupancy Schedule** (physical: SGMSTC) is checked before deletion — a studio with schedule records cannot be deleted.
- **Studio Type Table** (via TBLF04 or direct table lookup) provides type code descriptions.
