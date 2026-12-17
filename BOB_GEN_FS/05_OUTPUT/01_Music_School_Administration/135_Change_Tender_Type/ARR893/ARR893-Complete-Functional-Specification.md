# ARR893 — Change Tender Type
## Complete Functional Specification

---

## 1. Executive Summary

The Change Tender Type module (ARR893) is a direct-call RPG program (no CLP wrapper) that allows changes to the tender type of an existing payment transaction. When the drawer status is 'C' (Closed), additional bank deposit header and detail records are created in BNKDPH and BNKDPD. Modified 02/06/1998 by Chua Ee Shan; program structure was reorganised in 1998.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S135 |
| Primary Program | ARR893 (direct RPG - no CLP) |
| Menu Title | Change Tender Type |
| Program Type | Interactive RPG (direct call, no CLP wrapper) |
| Modified | 02/06/1998 by Chua Ee Shan |
| Note | Program structure reorganised 1998 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| ARR893 | Change tender type RPG (direct call) | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Called directly as an RPG program without a CLP wrapper. Invoked from a payment management context.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Program Called Directly] --> B[Display ARR893 Tender Type Change Screen]
    B --> C{Drawer Status}
    C --> |Open| D[Update Tender Type Record Only]
    C --> |C - Closed| E[Update Original Tender Type Record]
    E --> F[Create New BNKDPH Record]
    F --> G[Create New BNKDPD Record]
    G --> H[End]
    D --> H
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| ARR893 | ARR893 (RPG, direct call) | Tender type change screen with drawer-status-driven bank file updates |

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> ARR893
    ARR893 --> BNKDPH[Bank Deposit Header BNKDPH]
    ARR893 --> BNKDPD[Bank Deposit Detail BNKDPD]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Direct RPG program - no CLP wrapper | Business Rules Wiki BR-001 |
| BR-002 | Drawer 'C': updates original + creates new BNKDPH record | Business Rules Wiki BR-002 |
| BR-003 | Drawer 'C': also creates new BNKDPD record | Business Rules Wiki BR-003 |
| BR-004 | Original tender type record always updated | Business Rules Wiki BR-004 |
| BR-005 | Modified 02/06/1998 by Chua Ee Shan; structure reorganised | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Change the Tender Type of an Existing Payment Transaction | High |
| US-002 | Process Associated Bank Deposit Updates When Drawer is Closed | High |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Drawer Status | 'C' triggers additional bank deposit file updates |
| New Tender Type | Must be a valid tender type code |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| ARR893 | Change tender type RPG (direct call) | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 02/06/1998 | Chua Ee Shan | Modified and reorganised program structure |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Payment Transaction | Tender type updated |
| Bank Deposit Header (BNKDPH) | Created when drawer is closed |
| Bank Deposit Detail (BNKDPD) | Created when drawer is closed |

---

## 14. Known Gaps

- Drawer status logic not fully confirmed.
- Tender type validation list not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| ARR893 | SCSRC | Available |
