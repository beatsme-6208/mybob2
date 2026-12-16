# Entity-Relationship Diagram: Organization Studio Booking Charge

**Module:** Organization Studio Booking Charge
**Primary Program:** SRM525

---

## Diagram

```mermaid
erDiagram
    ORGANISATION_STUDIO_BOOKING_CHARGE {
        int Organisation_ID PK
        int Charge_Number FK
    }
    STUDIO_BOOKING_CHARGE_HEADER {
        int Charge_Number PK
        string Description
        string Status
    }

    ORGANISATION_STUDIO_BOOKING_CHARGE }o--|| STUDIO_BOOKING_CHARGE_HEADER : "assigned charge"
```

---

## Notes

- **Studio Booking Charge Header** (physical: SGMSRH) is read to validate and display the charge description.
- SRM525 itself maintains the organisation-to-charge assignment record (the specific physical file is not named in the available source; the charge is retrieved from SGMSRH via chain on BOKNUM).
- SRM529 (Studio Booking Charge Search) is called by Cmd 03 for charge lookup; it is not staged in this repository.
