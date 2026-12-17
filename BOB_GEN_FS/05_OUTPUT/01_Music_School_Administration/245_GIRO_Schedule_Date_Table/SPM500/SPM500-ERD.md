# Entity Relationship Diagram -- GIRO Schedule Date Table

**Program:** SPM500 / SPM500CL
**Module:** School Payment Management

---

## Overview

The GIRO Schedule Date Table maintenance function manages the dates on which a school's GIRO deductions are submitted to the bank. Each school maintains its own set of schedule dates.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    GIRO_SCHEDULE_DATE {
        int school_number FK
        date schedule_date PK
        string description
        string status
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    SCHOOL ||--o{ GIRO_SCHEDULE_DATE : "owns"
    USER_PROFILE ||--o{ GIRO_SCHEDULE_DATE : "authorised staff maintains"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity whose GIRO schedule dates are maintained |
| GIRO_SCHEDULE_DATE | A date on which GIRO deductions for a school are submitted to the bank |
| USER_PROFILE | School user with access level 1 (minimum) required |

---

## Key Relationships

- Each school has its own set of GIRO schedule dates.
- The user's school number (from authorisation) scopes all maintenance to their school.
- Only users with a minimum access level of 1 (school module) may maintain these dates.
