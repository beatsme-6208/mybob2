# SPM157 — Active Student Other Member Expiry Date List
## Complete Functional Specification

---

## 1. Executive Summary

The Active Student Other Member Expiry Date List (SPM157) provides a report of active students whose Other Member membership is approaching or has passed expiry. The CLP validates authority via SGM580, allocates a work file (MBR1), calls SPM157 for interactive parameter confirmation, then submits a batch report job.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S117 |
| Primary Program | SPM157CL |
| Interactive Program | SPM157 |
| Menu Title | Active Student Other Member Expiry Date List |
| Program Type | Interactive CLP + RPG with batch backend |
| Auth | SGM580 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM157CL | CL controller program | 01_SOURCE_FILE\ |
| SPM157 | Interactive parameter screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the student reports menu.
2. Select "Active Student Other Member Expiry Date List".
3. SGM580 validates authority; SPM157 screen is displayed for parameter confirmation.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Active Student Other Member Expiry Date List] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Allocate MBR1 Work File]
    E --> F[Call SPM157 Interactive Screen]
    F --> G{User Confirms}
    G --> |Cancel| H[Cleanup and Exit]
    G --> |Confirm| I[Submit Batch Report Job]
    I --> J[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM157 | SPM157 (RPG) | Interactive parameter confirmation screen for expiry date report |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM157CL --> SGM580
    SPM157CL --> MBRGET
    SPM157CL --> SPM157
    SPM157CL --> SBMJOB
    SBMJOB --> BatchReport[Batch Expiry Date Report]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | MBR1 work file allocated before screen display | Business Rules Wiki BR-002 |
| BR-003 | SPM157 screen confirms report parameters interactively | Business Rules Wiki BR-003 |
| BR-004 | Batch report submitted on confirmation | Business Rules Wiki BR-004 |
| BR-005 | Report lists active students with Other Member expiry dates | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | List Active Students with Approaching or Expired Other Member Dates | High |
| US-002 | Review and Act on Expiring Memberships | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| MBR1 | Work file must be successfully allocated |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM157 | Interactive parameter screen | Available (SCSRC) |
| MBRGET | Work file allocation | Not confirmed in BIBASSRC |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for active student list |
| Other Member Record | Read for expiry date |

---

## 14. Known Gaps

- Exact selection criteria for expiry proximity not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM157 | SCSRC | Available |
| MBRGET | Unknown | Not confirmed in BIBASSRC |
