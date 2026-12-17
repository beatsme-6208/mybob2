# Teacher Teaching Course -- Business Rules Wiki

**Program:** STC516  
**Menu Option:** Teacher Teaching Course  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to record, view, amend, and delete the courses that a teacher is authorised and assigned to teach. It establishes the relationship between a teacher and the courses they deliver across the school's curriculum.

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

### 3.1 Teacher-Course Assignment

- Each record links one teacher to one course.
- A teacher may be assigned to multiple courses.
- A course may be assigned to multiple teachers.
- A teacher-course assignment record cannot exist without a valid teacher master record.
- Assignments define which courses a teacher is eligible and authorised to teach.

### 3.2 Record Maintenance

- Authorised users may add new course assignments, amend existing assignments, or remove assignments that are no longer applicable.
- All amendments are applied immediately upon confirmation by the user.

### 3.3 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Teacher-course assignments are maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Teaching Course] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Teacher Teaching Course screen displayed]
    E --> F{User action}
    F -- Add --> G[Assign course to teacher]
    F -- Amend --> H[Modify existing assignment]
    F -- Delete --> I[Remove course assignment]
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
| STC516 | Main RPG program performing all screen and file I/O |
| STC500 | Teacher Master File Maintenance (parent record required) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S297 | STC503 | Teacher Teaching School Course |
| S294 | STC508 | Teacher Qualification Maintenance |

---

*Generated from source: BIBASSRC/SCSRC/STC516CL and STC516*
