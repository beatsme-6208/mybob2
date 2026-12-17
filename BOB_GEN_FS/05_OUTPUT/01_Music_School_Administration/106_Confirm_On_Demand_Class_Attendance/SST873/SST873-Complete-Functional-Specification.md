# SST873 — Confirm On Demand Class Attendance
## Complete Functional Specification

---

## 1. Executive Summary

The Confirm On Demand Class Attendance module (SST873) allows school staff to record and confirm student attendance for an On Demand class. There is no explicit authority check in the CLP; access is governed at the menu level. On confirmation, a batch job is submitted for downstream attendance processing.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S106 |
| Primary Program | SST873CL |
| Interactive Program | SST873 |
| Menu Title | Confirm On Demand Class Attendance |
| Program Type | Interactive CLP + RPG with batch backend |
| Created | 14/12/2009 |
| Created By | TAYLH |
| Auth | None in CLP (menu-level security only) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST873CL | CL controller program | 01_SOURCE_FILE\ |
| SST873 | Interactive attendance screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the On Demand Course menu.
2. Select "Confirm On Demand Class Attendance".
3. The system allocates a work file and displays the SST873 attendance screen.
4. No explicit authority check is performed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Confirm On Demand Class Attendance] --> B[MBRGET + ADDMBR Work File]
    B --> C[Display SST873 Attendance Screen]
    C --> D{Key Pressed}
    D --> |KA - Cancel| E[ZAPMBR Work File]
    E --> F[Exit No Changes]
    D --> |KG - Confirm| G[SBMJOB MENU16 Option 9325]
    G --> H[Cleanup Work File]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST873 | SST873 (RPG) | Displays On Demand class details and attendance for confirmation |

**Key Actions on SST873:**
- KA: Cancel - remove work file and exit
- KG: Confirm - submit attendance batch job

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST873CL --> MBRGET
    SST873CL --> ADDMBR
    SST873CL --> SST873
    SST873CL --> ZAPMBR
    SST873CL --> SBMJOB
    SBMJOB --> MENU16_9325[MENU16 Option 9325]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | No explicit authority check in CLP; menu-level security only | Business Rules Wiki BR-001 |
| BR-002 | Work file allocated via MBRGET and ADDMBR before screen | Business Rules Wiki BR-002 |
| BR-003 | SST873 screen for attendance confirmation | Business Rules Wiki BR-003 |
| BR-004 | KA: ZAPMBR work file + exit | Business Rules Wiki BR-004 |
| BR-005 | KG: SBMJOB to MENU16/9325 for attendance processing | Business Rules Wiki BR-005 |
| BR-006 | Batch job processes attendance confirmation downstream | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Record Student Attendance for an On Demand Class | High |
| US-002 | Confirm Attendance and Submit Backend Job | High |
| US-003 | Cancel Attendance Entry Without Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| Work File | MBRGET must succeed before screen display |
| Key Input | KA to cancel, KG to confirm |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST873 | Interactive attendance screen | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add work file member | Not confirmed in BIBASSRC |
| ZAPMBR | Delete work file member | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Attendance job submission | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 14/12/2009 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Class Attendance | Confirmed via batch job |
| Work File | Created and deleted during session |

---

## 14. Known Gaps

- No explicit authority check in CLP is a security concern requiring review.
- Exact work file name not stated in module facts.
- Downstream attendance processing details within batch job not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SST873 | SCSRC | Available |
| MBRGET | Unknown | Not confirmed in BIBASSRC |
| ADDMBR | Unknown | Not confirmed in BIBASSRC |
| ZAPMBR | Unknown | Not confirmed in BIBASSRC |
| MENU16 | CTLSRC | Available (CTLSRC) |
