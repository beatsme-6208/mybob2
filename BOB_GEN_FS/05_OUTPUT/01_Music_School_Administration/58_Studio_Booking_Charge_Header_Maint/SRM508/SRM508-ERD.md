# Entity-Relationship Diagram: Studio Booking Charge Header Maintenance

**Module:** Studio Booking Charge Header Maintenance
**Primary Program:** SRM508

---

## Diagram

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        int GL_Interface_Number FK
        string Status
        int Created_By FK
        date Created_Date
        int Updated_By FK
        date Updated_Date
    }
    STUDIO_BOOKING_CHARGE_DETAIL {
        int Charge_Number FK
        string Student_Type
        string Group_Individual
        string Booking_Purpose
        int Instrument_Dept FK
        string Model_Code
        decimal Min_Booking_Hours
    }
    GL_INTERFACE_NUMBER_TABLE {
        int GL_Number PK
        string GL_Description
    }
    SYSTEM_OPTIONS {
        string Option_Key PK
        string Option_Value
    }
    SCHOOL_USER {
        int User_Number PK
        string User_Name
    }

    STUDIO_BOOKING_CHARGE_HEADER ||--o{ STUDIO_BOOKING_CHARGE_DETAIL : "has detail for"
    STUDIO_BOOKING_CHARGE_HEADER }o--|| GL_INTERFACE_NUMBER_TABLE : "linked to"
    STUDIO_BOOKING_CHARGE_HEADER }o--|| SCHOOL_USER : "created/updated by"
```

---

## Notes

- **Studio Booking Charge Header** (physical: SGMSRH) stores the charge type definitions.
- **Studio Booking Charge Detail** (physical: SGMSRD) stores the matching criteria; maintained via SRM520.
- Deletion of a header is blocked if detail records exist.
- Setting status to Inactive is blocked if active detail records exist.
- AFD users maintain GL Interface No. and status; EDU users maintain all other fields.
