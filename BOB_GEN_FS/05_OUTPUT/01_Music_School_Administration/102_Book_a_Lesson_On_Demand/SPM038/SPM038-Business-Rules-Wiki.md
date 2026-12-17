# SPM038 — Book-a-Lesson (Courses On Demand)
## Business Rules Wiki

---

### System Overview

| Item | Detail |
|---|---|
| Module ID | S102 |
| Program | SPM038CL / SPM038 |
| Menu Title | Book-a-Lesson (Courses On Demand) |
| Type | Interactive |
| Auth Program | SGM580 (SCH, min level 1, PRGNM='SPM038') |

---

### How to Access

Navigate to the On Demand Course menu and select "Book-a-Lesson". The system validates user authority via SGM580 before displaying the booking screen.

---

### User Stories Summary

| ID | Role | Action |
|---|---|---|
| US-001 | School Administrator | Book an On Demand lesson slot for a student |
| US-002 | School Administrator | Cancel the booking process without changes |

---

### Business Rules

| Rule | Description |
|---|---|
| BR-001 | User must have school-level authority (SGM580, SCH, min level 1) to access the booking screen |
| BR-002 | The interactive program SPM038 displays available On Demand lesson slots for booking |
| BR-003 | A lesson slot may only be booked if it is available for the student's enrolled course unit |
| BR-004 | On confirmation, the booking is recorded and the student's schedule is updated |
| BR-005 | The user may exit the booking screen without committing a booking |

---

### Process Flow

```mermaid
flowchart TD
    A[User Selects Book-a-Lesson] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit - Insufficient Authority]
    C --> |Yes| E[Display SPM038 Booking Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Record Lesson Booking]
    H --> I[Update Student Schedule]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

### Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Lesson Slot | Must be available and applicable to the student's course unit |

---

### Security

- Authentication: SGM580 with authority group SCH, minimum level 1
- Program name passed to SGM580: 'SPM038'

---

### Data Entities

| Entity | Purpose |
|---|---|
| Student Master | Student for whom the lesson is being booked |
| On Demand Lesson Slot | Available lesson time slot being booked |
| On Demand Registration | Registration record updated with the booked lesson |

---

### Error Messages

| Condition | Behaviour |
|---|---|
| Insufficient authority | SGM580 displays error and program exits |
| Slot unavailable | SPM038 displays an error message |

---

### External Interfaces

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM038 | Interactive booking screen (RPG) | Available (SCSRC) |

---

### Known Gaps

- Full screen field details of SPM038 not confirmed from staged source.
- Specific slot-availability validation logic is within SPM038 (RPG) and not analysed here.
