# ERD -- GIRO Deduction Dates Enquiry

**Program:** SPM791 (Controller: SPM791CL)  
**Menu Entry:** S No 203 -- GIRO Deduction Dates Enquiry

---

## Entity Relationship Diagram

```mermaid
erDiagram
    GIRO_SCHEDULE_DATE {
        decimal SCHOOL_NUMBER FK
        decimal DEDUCTION_YEAR_MONTH
        decimal DEDUCTION_DATE
        char STATUS
    }
    SCHOOL_USER_MASTER {
        char USER_ID PK
        decimal SCHOOL_NUMBER FK
        char USER_NAME
    }
    GIRO_SCHEDULE_DATE }o--|| SCHOOL_USER_MASTER : "filtered by school"
```

---

## Entities

| Entity | Business Name | Access Mode |
|---|---|---|
| GIRO Schedule Date | Scheduled GIRO deduction dates | Read-only |
| School User Master | User-to-school mapping (via SGM580) | Chain (by SGM580) |

---

## Notes

- INNBR from SGM580 is used to restrict GIRO schedule records to the user's school.
- Exact physical file names are inferred from program purpose; confirmed by SPM500 family context.
- Read-only enquiry: no insert, update, or delete operations.
