# Teacher Teaching School Course -- Business Rules Wiki

**Program:** STC503  
**Menu Option:** Teacher Teaching School Course  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to maintain the assignment of teachers to specific courses at specific schools. Where STC516 defines which courses a teacher can teach across the network, this function refines the assignment to a particular school location.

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

### 3.1 School-Specific Course Assignment

- Each record links one teacher to one course at one specific school.
- A teacher may be assigned to courses at multiple schools.
- A school-course combination may be assigned to multiple teachers.
- A teacher-school-course record cannot exist without a valid teacher master record.
- This assignment is more specific than the general teacher-course assignment in STC516 -- it pinpoints where the teacher delivers a particular course.

### 3.2 Record Maintenance

- Authorised users may add new school-course assignments, amend existing records, or remove assignments that are no longer applicable.
- All amendments are applied immediately upon confirmation by the user.

### 3.3 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Records are displayed and maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Teaching School Course] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Teacher Teaching School Course screen displayed]
    E --> F{User action}
    F -- Add --> G[Assign teacher to school-course]
    F -- Amend --> H[Modify existing school-course assignment]
    F -- Delete --> I[Remove school-course assignment]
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
| STC503 | Main RPG program performing all screen and file I/O |
| STC500 | Teacher Master File Maintenance (parent record required) |
| STC516 | Teacher Teaching Course (general course authorisation) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S296 | STC516 | Teacher Teaching Course |
| S294 | STC508 | Teacher Qualification Maintenance |

---

*Generated from source: BIBASSRC/SCSRC/STC503CL and STC503*
