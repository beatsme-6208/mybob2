# SST911 — Transfer On Demand Class To Other School
## Complete Functional Specification

---

## 1. Executive Summary

The Transfer On Demand Class To Other School module (SST911) allows authorised school administrators to transfer a student's On Demand class registration to a different school. The CLP accepts student, class, card, and start date parameters, allocates multiple work files, displays an interactive transfer screen, and on confirmation submits a batch job for processing.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S107 |
| Primary Program | SST911CL |
| Interactive Program | SST911 |
| Menu Title | Transfer On Demand Class To Other School |
| Program Type | Interactive CLP + RPG with batch backend |
| Auth | SGM580 (SCH, min level 1, PRGNM='SST911') |
| Parameters | STU# (8,0), CLASS# (8,0), CARD (1A), STRDT (8,0) |
| Pattern Note | Similar to SST853CL (On Demand Course Registration) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST911CL | CL controller program | 01_SOURCE_FILE\ |
| SST911 | Interactive transfer screen RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with school-level authority (minimum level 1).
2. Navigate to the On Demand Course menu.
3. Select "Transfer On Demand Class To Other School".
4. The system verifies authority via SGM580 and displays the SST911 screen.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects Transfer On Demand Class] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[MBRGET Multiple Work Files]
    E --> F[Display SST911 Transfer Screen]
    F --> G{Key Pressed}
    G --> |KA - Cancel| H[Cleanup Work Files]
    H --> I[Exit No Changes]
    G --> |KG - Confirm| J[SBMJOB MENU16 Option 9325]
    J --> K[Cleanup Work Files]
    K --> L[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SST911 | SST911 (RPG) | Displays class details and allows entry of target school for transfer |

**Key Actions on SST911:**
- KA: Cancel - clean up work files and exit
- KG: Confirm - submit transfer batch job

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST911CL --> SGM580
    SST911CL --> MBRGET
    SST911CL --> ADDMBR
    SST911CL --> SST911
    SST911CL --> ZAPMBR
    SST911CL --> SBMJOB
    SBMJOB --> MENU16_9325[MENU16 Option 9325]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 authority check required (SCH, min level 1) | Business Rules Wiki BR-001 |
| BR-002 | CLP accepts STU#, CLASS#, CARD, STRDT parameters | Business Rules Wiki BR-002 |
| BR-003 | Multiple work files allocated via MBRGET | Business Rules Wiki BR-003 |
| BR-004 | SST911 screen displays class details and target school entry | Business Rules Wiki BR-004 |
| BR-005 | KG: SBMJOB to MENU16/9325 | Business Rules Wiki BR-005 |
| BR-006 | KA: cleanup work files and exit | Business Rules Wiki BR-006 |
| BR-007 | Pattern mirrors SST853CL (On Demand Course Registration) | Business Rules Wiki BR-007 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Transfer an On Demand Class Registration to a Different School | High |
| US-002 | Confirm the Transfer and Submit for Batch Processing | High |
| US-003 | Cancel the Transfer Without Changes | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| STU# | Valid student number required |
| CLASS# | Valid class number required |
| STRDT | Start date YYYYMMDD format |
| CARD | Single character card indicator |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST911 | Interactive transfer screen | Available (SCSRC) |
| MBRGET | Work file member allocation | Not confirmed in BIBASSRC |
| ADDMBR | Add work file members | Not confirmed in BIBASSRC |
| ZAPMBR | Delete work file members | Not confirmed in BIBASSRC |
| SBMJOB / MENU16 | Transfer job submission | Available (CTLSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Class | Transferred to target school via batch job |
| Work Files | Created and deleted during session |

---

## 14. Known Gaps

- Exact work file names for multiple MBRGET calls not confirmed.
- Downstream transfer processing details within MENU16/9325 not traced.
- Role of CARD parameter in transfer logic not fully confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST911 | SCSRC | Available |
| MBRGET | Unknown | Not confirmed in BIBASSRC |
| ADDMBR | Unknown | Not confirmed in BIBASSRC |
| ZAPMBR | Unknown | Not confirmed in BIBASSRC |
| MENU16 | CTLSRC | Available (CTLSRC) |
