# SPM727 — CHQ/GIRO Refund Request Maintenance
## Complete Functional Specification

---

## 1. Executive Summary

The CHQ/GIRO Refund Request Maintenance module (SPM727) allows authorised school administrators to create or maintain cheque and GIRO refund requests. SGM580 validates authority. REFTXN, RSTS ('R'), and BCH# (batch number) are the key parameters.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S150 |
| Primary Program | SPM727CL |
| Interactive Program | SPM727 |
| Menu Title | CHQ/GIRO Refund Request Maintenance |
| Program Type | Interactive CLP + RPG (maintenance) |
| Auth | SGM580 |
| Parameters | REFTXN (1A), RSTS ('R'), BCH# (8,0) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM727CL | CL controller program | 01_SOURCE_FILE\ |
| SPM727 | Interactive refund request maintenance RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the refund management menu.
2. Select "CHQ/GIRO Refund Request Maintenance".
3. SGM580 validates authority; SPM727 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects CHQ/GIRO Refund Request Maintenance] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Display SPM727 Refund Request Screen]
    E --> F{User Action}
    F --> |Cancel| G[Exit No Changes]
    F --> |Confirm| H[Write Refund Request Record]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SPM727 | SPM727 (RPG) | CHQ/GIRO refund request entry and maintenance |

---

## 7. Component Diagram

```mermaid
flowchart LR
    SPM727CL --> SGM580
    SPM727CL --> SPM727
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | REFTXN (1A) is the reference transaction type | Business Rules Wiki BR-002 |
| BR-003 | RSTS value 'R' indicates refund status | Business Rules Wiki BR-003 |
| BR-004 | BCH# (8-digit) is the refund batch number | Business Rules Wiki BR-004 |
| BR-005 | SPM727 maintains CHQ and GIRO refund request records | Business Rules Wiki BR-005 |
| BR-006 | Refund request written on confirmation | Business Rules Wiki BR-006 |
| BR-007 | Cancel exits without changes | Business Rules Wiki BR-007 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Create or Maintain a CHQ/GIRO Refund Request | High |
| US-002 | Cancel the Refund Request Entry Without Changes | Low |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| REFTXN | 1-character reference transaction type |
| RSTS | Must be 'R' for refund status |
| BCH# | 8-digit batch number |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SPM727 | Interactive refund request maintenance | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| CHQ/GIRO Refund Request | Created or updated |

---

## 14. Known Gaps

- REFTXN transaction type values not confirmed.
- Full refund request data structure not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SPM727 | SCSRC | Available |
