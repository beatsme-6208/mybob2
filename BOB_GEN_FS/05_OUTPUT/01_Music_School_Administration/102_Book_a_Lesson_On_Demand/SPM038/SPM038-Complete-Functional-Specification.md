# SPM038 — Book-a-Lesson (Courses On Demand)
## Complete Functional Specification

---

## 1. Executive Summary

The Book-a-Lesson module (SPM038) allows authorised school administrators to book an On Demand lesson slot for a student. The user is authenticated, the booking screen is displayed, and on confirmation the lesson slot is recorded against the student's On Demand registration.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S102 |
| Primary Program | SPM038CL |
| Interactive Program | SPM038 |
| Menu Title | Book-a-Lesson (Courses On Demand) |
| Program Type | Interactive CLP + RPG |
| Created | Not recorded in staged source |
| Auth | SGM580 (SCH, min level 1, PRGNM='SPM038') |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM038CL | CL controller program | 01_SOURCE_FILE\ |
| SPM038 | Interactive booking screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with school-level authority (minimum level 1).
2. Navigate to the On Demand Course menu.
3. Select "Book-a-Lesson (Courses On Demand)".
4. The system verifies authority via SGM580 and displays the SPM038 booking screen.

---

## 5. Process Flow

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

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM038 | SPM038 (RPG) | Displays available On Demand lesson slots for student booking |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM038CL --> SGM580
    SPM038CL --> SPM038
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (SCH, min level 1) | Business Rules Wiki BR-001 |
| BR-002 | SPM038 screen displays available On Demand lesson slots | Business Rules Wiki BR-002 |
| BR-003 | Booking only allowed if slot is available for the student's course unit | Business Rules Wiki BR-003 |
| BR-004 | On confirmation, booking is recorded and student schedule updated | Business Rules Wiki BR-004 |
| BR-005 | User may exit without committing a booking | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Book an On Demand Lesson Slot for a Student | High |
| US-002 | Cancel the Booking Process Without Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Lesson Slot | Must be available and applicable to the student's enrolled course unit |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM038 | Interactive booking screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Registration | Updated with booked lesson slot |
| On Demand Lesson Slot | Status changed to booked |

---

## 14. Known Gaps

- Full screen field details of SPM038 not confirmed from staged source.
- Slot availability validation logic internal to SPM038 RPG not analysed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM038 | SCSRC | Available |
