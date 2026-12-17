# SST858 — Cancel On Demand Course Registered
## Complete Functional Specification

---

## 1. Executive Summary

The Cancel On Demand Course Registered module (SST858) allows authorised school administrators to cancel a student's registration for an On Demand course. The user is presented with an interactive cancellation screen. If confirmed, the backend processor SST859 is called and a batch job is submitted for downstream processing. If declined, no changes are made and the work file is cleaned up.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S101 |
| Primary Program | SST858CL |
| Interactive Program | SST858 |
| Backend Program | SST859 |
| Menu Title | Cancel On Demand Course Registered |
| Program Type | Interactive CLP + RPG with batch backend |
| Created | 12/11/2009 |
| Created By | TAYLH |
| Modified | Not recorded in staged source |
| Lines (CLP) | Approx. 40 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST858CL | CL controller program | 01_SOURCE_FILE\ |
| SST858 | Interactive cancellation RPG screen | BIBASSRC/SCSRC (staged) |
| SST859 | Backend cancellation processor RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with school-level authority (minimum level 1).
2. Navigate to the On Demand Course menu.
3. Select "Cancel On Demand Course Registered".
4. The system verifies authority via SGM580 and displays the SST858 screen.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Cancel On Demand Course] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit - Insufficient Authority]
    C --> |Yes| E[MBRGET + ADDMBR WRKSST]
    E --> F[Display SST858 Cancellation Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[DLTOVR + ZAPMBR WRKSST]
    H --> I[Exit No Changes]
    G --> |KG - Accept| J[Call SST859 Backend]
    J --> K[SBMJOB MENU16 Option 9325]
    K --> L[Cleanup Work File]
    L --> M[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST858 | SST858 (RPG) | Displays On Demand course registration details for cancellation confirmation |

**Key Actions on SST858:**
- KA: Abort cancellation - exits without making any changes
- KG: Accept cancellation - calls SST859 and submits batch job

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST858CL --> SGM580
    SST858CL --> MBRGET
    SST858CL --> ADDMBR
    SST858CL --> SST858
    SST858CL --> ZAPMBR
    SST858CL --> SST859
    SST858CL --> SBMJOB
    SBMJOB --> MENU16_9325[MENU16 Option 9325]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (SCH, min level 1) | Business Rules Wiki BR-001 |
| BR-002 | Work file WRKSST allocated via MBRGET/ADDMBR before screen display | Business Rules Wiki BR-002 |
| BR-003 | KA on screen exits without changes; KG proceeds with cancellation | Business Rules Wiki BR-003 |
| BR-004 | KA triggers DLTOVR + ZAPMBR and exits | Business Rules Wiki BR-004 |
| BR-005 | KG calls SST859 backend processor | Business Rules Wiki BR-005 |
| BR-006 | Batch job submitted to MENU16 option 9325 after SST859 | Business Rules Wiki BR-006 |
| BR-007 | Work file member cleaned up after processing | Business Rules Wiki BR-007 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Cancel a Registered On Demand Course | High |
| US-002 | Confirm Cancellation and Trigger Backend Processing | High |
| US-003 | Abort Cancellation Without Making Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| Work File | MBRGET must succeed before screen is shown |
| Key Response | Only KA and KG are valid responses |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST858 | Interactive cancellation screen | Available (SCSRC) |
| SST859 | Backend cancellation processor | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add work file member | Not confirmed in BIBASSRC |
| ZAPMBR | Delete work file member | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Job queue submission | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 12/11/2009 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Registration | Cancelled (via SST859) |
| Work Session File (WRKSST) | Created and deleted during session |
| Batch Job Log | Inserted via SBMJOB on confirmation |

---

## 14. Known Gaps

- SST859 backend logic not independently reviewed; cancellation details inferred from CLP structure.
- Exact screen fields on SST858 not confirmed from staged source.
- Downstream impact of MENU16/9325 job not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST858 | SCSRC | Available |
| SST859 | SCSRC | Available |
| MBRGET | Unknown | Not confirmed in BIBASSRC |
| ADDMBR | Unknown | Not confirmed in BIBASSRC |
| ZAPMBR | Unknown | Not confirmed in BIBASSRC |
| MENU16 | CTLSRC | Available (CTLSRC) |
| SBMPGM | CTLSRC | Available (CTLSRC) |
