# SPM621 — Update Bounced Cheque
## Complete Functional Specification

---

## 1. Executive Summary

The Update Bounced Cheque module (SPM621) allows school cashiers to record a cheque payment as bounced. The CLP defines job queue variables (RUNQ, CTLQS). The interactive SPM621 screen displays the cheque details; on confirmation a batch job is submitted to process the bounce consequences.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S131 |
| Primary Program | SPM621CL |
| Interactive Program | SPM621 |
| Menu Title | Update Bounced Cheque |
| Program Type | Interactive CLP + RPG with batch backend |
| Job Queue Variables | RUNQ, CTLQS defined in CLP |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM621CL | CL controller program | 01_SOURCE_FILE\ |
| SPM621 | Interactive bounced cheque screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the payment processing menu.
2. Select "Update Bounced Cheque".
3. The SPM621 screen displays the cheque payment details.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Update Bounced Cheque] --> B[Display SPM621 Bounced Cheque Screen]
    B --> C{User Action}
    C --> |Cancel| D[Exit No Changes]
    C --> |Confirm| E[Submit Batch Job - RUNQ/CTLQS]
    E --> F[Batch Processes Bounce Consequences]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM621 | SPM621 (RPG) | Displays cheque payment details for bounced cheque confirmation |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM621CL --> SPM621
    SPM621CL --> SBMJOB
    SBMJOB --> RUNQ_CTLQS[Job Queue RUNQ/CTLQS]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | CLP defines RUNQ and CTLQS job queue variables | Business Rules Wiki BR-001 |
| BR-002 | SPM621 screen shows bounced cheque details for confirmation | Business Rules Wiki BR-002 |
| BR-003 | Batch job submitted on confirmation | Business Rules Wiki BR-003 |
| BR-004 | Batch processes bounce consequences (reversal, balance, notifications) | Business Rules Wiki BR-004 |
| BR-005 | Cancel exits without changes | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Record a Cheque Payment as Bounced | High |
| US-002 | Confirm and Submit Bounced Cheque Processing | High |
| US-003 | Cancel Without Making Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Cheque Reference | Must match an existing cheque payment |
| Bounced Date | Must be a valid date |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM621 | Interactive bounced cheque screen | Available (SCSRC) |
| SBMJOB | Batch job submission | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Cheque Payment Record | Marked as bounced |
| Student Outstanding Balance | Updated by batch job |

---

## 14. Known Gaps

- Full RUNQ/CTLQS job queue values not confirmed.
- Bounce processing consequences within batch job not fully traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM621 | SCSRC | Available |
| SBMJOB | CTLSRC | Available (CTLSRC) |
