# ERD: Studio Occupancy Enquiry (SRM509)

**Module:** Studio Occupancy Enquiry
**Menu Option S No:** 61

---

```mermaid
erDiagram
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        string Organisation_Student_ID
        string Status
    }
    STUDIO_BOOKING_CHARGE_DETAIL {
        int Charge_Number FK
        int Detail_Key PK
        date Start_Date
        date End_Date
        string Student_Type
        string Group_Individual
        string Booking_Purpose
        int Instrument_Dept FK
        string Booking_Mode_Type
    }
    INSTRUMENT_DEPARTMENT {
        int Dept_Code PK
        string Dept_Short_Name
    }
    BOOKING_MODE_TYPE_TABLE {
        string Table_Name PK
        string Table_Value PK
        string Description
    }

    STUDIO_BOOKING_CHARGE_HEADER ||--o{ STUDIO_BOOKING_CHARGE_DETAIL : "has details"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| INSTRUMENT_DEPARTMENT : "for department"
    STUDIO_BOOKING_CHARGE_DETAIL }o--|| BOOKING_MODE_TYPE_TABLE : "mode decoded via"
```

---

## ERD Notes

| Entity | Physical File | Relationship |
|---|---|---|
| Studio Booking Charge Header | SGMSRH | Parent record; one per charge number |
| Studio Booking Charge Detail | SGMSRD | Child records; keyed by Charge Number; active date range checked |
| Instrument Department | INVDPT | Looked up per detail row for short name display |
| Booking Mode Type Table | Table STIMOD via TBLF04 | Table lookup to decode booking mode type code |

**Key Business Finding:**
- Records where SRHSTU (Organisation Student ID) is blank are excluded from this listing — these are organisation-only charges not applicable to the student charge subfile.
- End date of zero in SGMSRD is treated as 99999999 (no expiry).
- Active date filter: for status 'A', detail start date must not be in the future and end date must not have passed.
