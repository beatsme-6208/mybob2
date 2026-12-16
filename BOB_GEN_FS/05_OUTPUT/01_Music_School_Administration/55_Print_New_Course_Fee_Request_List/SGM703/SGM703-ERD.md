# Entity-Relationship Diagram: Print New Course Fee Request List

**Module:** Print New Course Fee Request List
**Primary Program:** SGM703

---

## Diagram

```mermaid
erDiagram
    NEW_COURSE_FEE_REQUEST {
        int Fee_Request_Number PK
        string Course_Unit_Code FK
        int Store_Number FK
        date Fee_Start_Date
        date Fee_End_Date
        decimal Tuition_Fee
        decimal Misc_Fee
        decimal Facility_Fee
        decimal Other_Fee
        string Status
    }
    SCHOOL_STORE {
        int Store_Number PK
        string Store_Name
    }

    NEW_COURSE_FEE_REQUEST }o--|| SCHOOL_STORE : "effective for store"
```

---

## Notes

- **New Course Fee Request** (physical: SGMCFF) is the sole data source for the report.
- The report is filtered by store number (999 = all stores) and optional fee start date.
- SGM703 has no CL wrapper; access is controlled at the menu level.
- This module is a parameter screen only — the actual report printing logic is embedded within SGM703.rpg.
