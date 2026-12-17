# Teacher Qualification Maintenance -- Business Rules Wiki

**Program:** STC508  
**Menu Option:** Teacher Qualification Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to record, view, amend, and delete qualification records associated with individual teachers. Qualifications represent formal credentials, certifications, and training achievements that a teacher holds and that may be relevant to their teaching assignments.

---

## 2. Access Control

| Rule | Detail |
|---|---|
| Authority check | Performed before screen is displayed |
| Module | SCH (School Administration) |
| Minimum level | Level 1 |
| Outcome if unauthorised | Session ends immediately; no screen is shown |

---

## 3. Business Rules

### 3.1 Qualification Records

- Each qualification record is linked to a specific teacher master record.
- A teacher may hold multiple qualifications.
- Qualifications are stored and displayed in the context of the teacher's master record.
- A qualification record cannot exist without a corresponding teacher master record.

### 3.2 Record Maintenance

- Authorised users may add new qualification records, amend existing records, or delete records that are no longer applicable.
- All amendments are applied immediately upon confirmation by the user.

### 3.3 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Teachers and their qualifications are maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Qualification Maintenance] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Teacher Qualification Maintenance screen displayed]
    E --> F{User action}
    F -- Add --> G[Enter new qualification details]
    F -- Amend --> H[Select qualification and modify]
    F -- Delete --> I[Confirm deletion]
    F -- Exit --> J[Return to menu]
    G --> K[Record saved]
    H --> K
    I --> K
    K --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC508 | Main RPG program performing all screen and file I/O |
| STC500 | Teacher Master File Maintenance (parent record required) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S295 | STC505 | Teacher Commission Rate Table |
| S296 | STC516 | Teacher Teaching Course |
| S297 | STC503 | Teacher Teaching School Course |

---

*Generated from source: BIBASSRC/SCSRC/STC508CL and STC508*
