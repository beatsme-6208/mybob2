# Entity-Relationship Diagram: Studio Booking Charge Detail Maintenance

**Module:** Studio Booking Charge Detail Maintenance
**Primary Program:** SRM520

---

## Diagram

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        int GL_Interface_Number FK
        string Status
    }
    STUDIO_BOOKING_CHARGE_DETAIL {
        int Charge_Number FK
        string Student_Type FK
        string Group_Individual FK
        string Booking_Purpose FK
        int Instrument_Dept FK
        string Model_Code FK
        decimal Min_Booking_Hours
        int Updated_By FK
        date Updated_Date
    }
    INSTRUMENT_DEPARTMENT_TABLE {
        int Dept_Code PK
        string Dept_Description
    }
    INSTRUMENT_MODEL_TABLE {
        string Model_Code PK
        string Model_Description
    }
    GL_INTERFACE_NUMBER_TABLE {
        int GL_Number PK
        string GL_Description
    }
    SCHOOL_USER {
        int User_Number PK
        string User_Name
    }

    STUDIO_BOOKING_CHARGE_DETAIL }o--|| STUDIO_BOOKING_CHARGE_HEADER : "child of"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| INSTRUMENT_DEPARTMENT_TABLE : "applies to dept"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| INSTRUMENT_MODEL_TABLE : "applies to model"
    STUDIO_BOOKING_CHARGE_HEADER }o--|| GL_INTERFACE_NUMBER_TABLE : "linked to"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| SCHOOL_USER : "last updated by"
```

---

## Notes

- **Studio Booking Charge Detail** (physical: SGMSRD) is split from the header to allow EDU users to maintain detail criteria.
- The Wave Batch Number for studio booking GL entries is fixed at 03 within the program.
- Cmd 24 (delete) is only enabled when the detail record exists (indicator 53).
- This module was created in October 2008 as part of the AFD/EDU maintenance split (SSR:AFD).
