# Entity-Relationship Diagram: Print New Fee Request Payment/OS List

**Module:** Print New Fee Request Payment/OS List
**Primary Program:** SGM700JQ

---

## Diagram

```mermaid
erDiagram
    NEW_COURSE_FEE_REQUEST {
        int Fee_Request_Number PK
        string Course_Unit_Code FK
        int Store_Number FK
        string Status
        string Pay_Indicator
        string Outstanding_Indicator
    }
    WORK_DEBIT_FILE {
        string Member_Name PK
        int Fee_Request_Number FK
        decimal Amount
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }

    NEW_COURSE_FEE_REQUEST ||--o{ WORK_DEBIT_FILE : "staged into for printing"
    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "effective for store"
```

---

## Notes

- **Work Debit File** (physical: WRKDBT) is a temporary per-session file used as an intermediate staging area for the three print programs (SGM700, SGM702, SGM701).
- **WRKDBTL5** and **WRKDBTL7** are logical file views over WRKDBT used by the report programs.
- This module has no interactive screen. It is a batch CL invoked via SBMPGM.
- MBRGET, ADDMBR, ADDLFMBR, and ZAPMBR are runtime utilities whose source is not available in this repository.
