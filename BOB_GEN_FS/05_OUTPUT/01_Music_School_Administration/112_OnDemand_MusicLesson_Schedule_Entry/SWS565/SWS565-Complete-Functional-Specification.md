# SWS565 — OnDemand Music Lesson Schedule Entry
## Complete Functional Specification

---

## 1. Executive Summary

The OnDemand Music Lesson Schedule Entry module (SWS565) allows authorised school administrators to create and maintain On Demand music lesson schedule entries. These entries define available lesson times that students can book through the Book-a-Lesson function (SPM038).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S112 |
| Primary Program | SWS565CL |
| Interactive Program | SWS565 |
| Menu Title | OnDemand Music Lesson Schedule Entry |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 (SCH, min level 1, PRGNM='SWS565') |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SWS565CL | CL controller program | 01_SOURCE_FILE\ |
| SWS565 | Interactive schedule entry screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with school-level authority (minimum level 1).
2. Navigate to the On Demand Course menu.
3. Select "OnDemand Music Lesson Schedule Entry".
4. The system verifies authority via SGM580 and displays the SWS565 screen.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects OnDemand Lesson Schedule Entry] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SWS565 Schedule Entry Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Add/Update| H[Write Schedule Entry to Database]
    H --> I[Confirm to User]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SWS565 | SWS565 (RPG) | Add or update On Demand music lesson schedule entries |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SWS565CL --> SGM580
    SWS565CL --> SWS565
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (SCH, min level 1) | Business Rules Wiki BR-001 |
| BR-002 | SWS565 screen allows creation and maintenance of schedule entries | Business Rules Wiki BR-002 |
| BR-003 | Schedule entries define available lesson times for On Demand music courses | Business Rules Wiki BR-003 |
| BR-004 | Changes written directly on confirmation within interactive RPG | Business Rules Wiki BR-004 |
| BR-005 | User may exit without committing changes | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create an On Demand Music Lesson Schedule Entry | High |
| US-002 | Update an Existing Schedule Entry | Medium |
| US-003 | Cancel and Exit Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Schedule Date/Time | Must be valid date and time |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SWS565 | Interactive schedule entry screen | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Lesson Schedule | Created or updated |

---

## 14. Known Gaps

- Full screen field details of SWS565 not confirmed from staged source.
- Schedule entry data structure not fully confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SWS565 | SCSRC | Available |
