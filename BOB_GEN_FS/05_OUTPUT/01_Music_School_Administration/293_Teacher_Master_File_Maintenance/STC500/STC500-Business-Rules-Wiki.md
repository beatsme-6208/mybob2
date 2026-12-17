# Teacher Master File Maintenance -- Business Rules Wiki

**Program:** STC500  
**Menu Option:** Teacher Master File Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to create, view, amend, and delete teacher master records. A teacher master record is the central identity record for each teacher employed or engaged by the school, holding personal details, contact information, and employment classification.

---

## 2. Access Control

| Rule | Detail |
|---|---|
| Authority check | Performed before screen is displayed |
| Module | SCH (School Administration) |
| Minimum level | Level 1 |
| Outcome if unauthorised | Session ends immediately; no screen is shown |

Only users whose profile is registered within the School Administration module at Level 1 or above may access this function.

---

## 3. Business Rules

### 3.1 Teacher Identity

- Each teacher must have a unique teacher record within the system.
- The teacher record serves as the master reference for all other teacher-related functions (qualifications, commission rates, course assignments, fee codes).
- A teacher cannot be referenced by other functions unless a valid master record exists.

### 3.2 Record Maintenance

- Authorised users may add new teacher records, amend existing records, or delete records that are no longer required.
- Deletion of a teacher record is subject to referential integrity -- a teacher with active course assignments, fee code requests, or commission rate entries cannot be deleted.
- All amendments are applied immediately upon confirmation by the user.

### 3.3 School Context

- The school number context is supplied automatically from the user's session profile (STRNUM from SGM580 authorisation).
- Teachers are maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Master File Maintenance] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Teacher Master File Maintenance screen displayed]
    E --> F{User action}
    F -- Add --> G[Enter new teacher details]
    F -- Amend --> H[Select teacher and modify details]
    F -- Delete --> I{Teacher has active links}
    I -- Yes --> J[Deletion blocked]
    I -- No --> K[Teacher record deleted]
    F -- Exit --> L[Return to menu]
    G --> M[Record saved]
    H --> M
    M --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC500 | Main RPG program performing all screen and file I/O |
| STC508 | Teacher Qualification Maintenance (linked record) |
| STC505 | Teacher Commission Rate Table (linked record) |
| STC516 | Teacher Teaching Course (linked record) |
| STC503 | Teacher Teaching School Course (linked record) |
| STC756 | Teacher Fee Code Request (linked record) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S294 | STC508 | Teacher Qualification Maintenance |
| S295 | STC505 | Teacher Commission Rate Table |
| S296 | STC516 | Teacher Teaching Course |
| S297 | STC503 | Teacher Teaching School Course |
| S298 | STC756 | Teacher Fee Code Request |
| S299 | STC760 | Teacher Fee Code Confirmation |
| S300 | STC535 | Teacher Fee Code Maintenance |

---

*Generated from source: BIBASSRC/SCSRC/STC500CL and STC500*
