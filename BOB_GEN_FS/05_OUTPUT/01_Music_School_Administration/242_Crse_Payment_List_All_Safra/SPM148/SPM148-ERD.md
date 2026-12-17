# Entity Relationship Diagram -- Course Payment List For All/Safra Member

**Program:** SPM148 / SPM148CL
**Module:** School Payment Management

---

## Overview

The Course Payment List report reads course payment records for a year-month range, filtered by student type (All or Safra). A temporary work file (WRKDLC) isolates sessions. The report covers one or multiple schools depending on the multi-school flag.

---

## Entity Relationship Diagram

```mermaid
erDiagram
    SCHOOL {
        int school_number PK
        string school_name
    }
    STUDENT_ACCOUNT {
        string student_number PK
        string student_name
        string membership_type
        int school_number FK
    }
    COURSE_PAYMENT {
        string payment_ref PK
        string student_number FK
        int school_number FK
        int year_month
        decimal payment_amount
        string course_code
    }
    WORK_FILE_MEMBER {
        string member_name PK
        string session_id
    }
    SYSTEM_OPTION {
        int option_code PK
        string option_value
    }
    USER_PROFILE {
        string user_id PK
        string school_code
        int access_level
    }

    SCHOOL ||--o{ STUDENT_ACCOUNT : "enrols"
    STUDENT_ACCOUNT ||--o{ COURSE_PAYMENT : "makes"
    SCHOOL ||--o{ COURSE_PAYMENT : "owns"
    WORK_FILE_MEMBER ||--|| COURSE_PAYMENT : "isolates session for"
    SYSTEM_OPTION ||--|| COURSE_PAYMENT : "controls batch queue for report"
    USER_PROFILE ||--o{ COURSE_PAYMENT : "authorised staff views"
```

---

## Entity Descriptions

| Entity | Description |
|---|---|
| SCHOOL | School entity; report can cover one or multiple schools |
| STUDENT_ACCOUNT | Student with membership type (All or Safra member) |
| COURSE_PAYMENT | Course payment record within the reporting year-month range |
| WORK_FILE_MEMBER | Temporary WRKDLC member allocated per session |
| SYSTEM_OPTION | MENU16 option 8228; provides batch queue name |
| USER_PROFILE | School user with access level 1 (minimum) required |

---

## Key Relationships

- Course payments belong to both a student and a school.
- The student type filter (All or Safra) restricts which student accounts are included.
- The year-month range (From YYYYMM to To YYYYMM) limits the payment records returned.
- A unique work file member isolates concurrent user sessions.
