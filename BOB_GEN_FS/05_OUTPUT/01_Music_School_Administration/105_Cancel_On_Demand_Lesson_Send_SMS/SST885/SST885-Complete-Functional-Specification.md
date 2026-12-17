# SST885 — Cancel On Demand Lesson and Send SMS
## Complete Functional Specification

---

## 1. Executive Summary

The Cancel On Demand Lesson and Send SMS module (SST885) allows authorised staff to cancel a scheduled On Demand lesson and trigger SMS notifications to affected students. Authentication uses a dedicated program SST887 (not the standard SGM580). On confirmation, two batch jobs are submitted: one for cancellation processing and one for SMS delivery.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S105 |
| Primary Program | SST885CL |
| Interactive Program | SST885 |
| Menu Title | Cancel On Demand Lesson and Send SMS |
| Program Type | Interactive CLP + RPG with batch backend and SMS |
| Created | 20/01/2010 |
| Created By | TAYLH |
| Auth | SST887 (NOT SGM580) - returns WMTNUM, checks CANCOD |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST885CL | CL controller program | 01_SOURCE_FILE\ |
| SST885 | Interactive cancellation screen RPG | BIBASSRC/SCSRC |
| SST887 | Authentication/validation program | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Navigate to the On Demand Course menu.
2. Select "Cancel On Demand Lesson and Send SMS".
3. The system calls SST887 for authority validation.
4. If authorised, the SST885 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Cancel On Demand Lesson] --> B[SST887 Auth Check]
    B --> C{CANCOD Valid}
    C --> |No| D[Exit - Not Authorised]
    C --> |Yes| E[MBRGET + ADDMBR WRKSSN]
    E --> F[Display SST885 Cancellation Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[DLTOVR + ZAPMBR WRKSSN]
    H --> I[Exit No Changes]
    G --> |KG - Accept| J[SBMJOB MENU16 Option 9325]
    J --> K[SBMJOB SMS Notification]
    K --> L[Cleanup Work File]
    L --> M[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST885 | SST885 (RPG) | Displays On Demand lesson cancellation details for confirmation |

**Key Actions on SST885:**
- KA: Abort - clean up work file and exit
- KG: Confirm - submit cancellation batch job and SMS notification job

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST885CL --> SST887
    SST885CL --> MBRGET
    SST885CL --> ADDMBR
    SST885CL --> SST885
    SST885CL --> ZAPMBR
    SST885CL --> SBMJOB_Cancel[SBMJOB Cancellation]
    SST885CL --> SBMJOB_SMS[SBMJOB SMS]
    SBMJOB_Cancel --> MENU16_9325[MENU16 Option 9325]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SST887 performs authentication (not SGM580); returns WMTNUM, checks CANCOD | Business Rules Wiki BR-001 |
| BR-002 | Program exits if CANCOD check fails | Business Rules Wiki BR-002 |
| BR-003 | WRKSSN work file allocated before screen display | Business Rules Wiki BR-003 |
| BR-004 | SST885 screen displays cancellation details for review | Business Rules Wiki BR-004 |
| BR-005 | KA: DLTOVR + ZAPMBR + exit | Business Rules Wiki BR-005 |
| BR-006 | KG: SBMJOB to MENU16/9325 for cancellation | Business Rules Wiki BR-006 |
| BR-007 | Additional SBMJOB submitted for SMS notification | Business Rules Wiki BR-007 |
| BR-008 | WMTNUM from SST887 used in work session context | Business Rules Wiki BR-008 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Cancel an On Demand Lesson and Trigger SMS Notification | High |
| US-002 | Confirm the Cancellation and Submit Batch Jobs | High |
| US-003 | Abort the Cancellation Without Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| WMTNUM | Returned by SST887; must be valid |
| CANCOD | Validated by SST887; program exits on failure |
| Work File | MBRGET must succeed before screen display |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST887 | Dedicated auth program for cancellation | Available (SCSRC) |
| SST885 | Interactive cancellation screen | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add work file member | Not confirmed in BIBASSRC |
| ZAPMBR | Delete work file member | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Cancellation job submission | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 20/01/2010 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Lesson | Cancelled via batch job |
| Work Session File (WRKSSN) | Created and deleted during session |
| SMS Notification | Generated for affected students |

---

## 14. Known Gaps

- Full CANCOD validation logic within SST887 not independently reviewed.
- SMS batch program identity not confirmed from staged source.
- Downstream impact on lesson records processed by MENU16/9325 not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SST887 | SCSRC | Available |
| SST885 | SCSRC | Available |
| MBRGET | Unknown | Not confirmed in BIBASSRC |
| ADDMBR | Unknown | Not confirmed in BIBASSRC |
| ZAPMBR | Unknown | Not confirmed in BIBASSRC |
| MENU16 | CTLSRC | Available (CTLSRC) |
