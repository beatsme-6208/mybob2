# SST543 — New Intake Prospecting Listing
## Complete Functional Specification

---

## 1. Executive Summary

The New Intake Prospecting Listing (SST543) is a batch reporting program that generates a prospecting list for new intake students filtered by intake month (YYMM) and course flag (CRSFLG). No explicit authority check was confirmed in the CLP; access is assumed to be governed at menu level.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S119 |
| Primary Program | SST543CL |
| Report Program | SST543 |
| Menu Title | New Intake Prospecting Listing |
| Program Type | Batch report (no interactive screen) |
| Auth | Not confirmed in CLP (menu-level security assumed) |
| Parameters | YYMM (6,0), CRSFLG, MBR1 (8A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST543CL | CL controller program | 01_SOURCE_FILE\ |
| SST543 | Batch new intake prospecting listing RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue. Not run interactively.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Receive YYMM CRSFLG MBR1 Parameters]
    B --> C[Read New Intake Prospecting Records]
    C --> D[Filter by YYMM and CRSFLG]
    D --> E[Generate Prospecting Listing]
    E --> F[Write to MBR1 Work File]
    F --> G[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

Batch reporting program - no interactive screen.

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST543CL --> SST543
    SST543 --> MBR1[Work File MBR1 - Prospecting Listing]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | No explicit auth check confirmed; menu-level security assumed | Business Rules Wiki BR-001 |
| BR-002 | YYMM (6-digit) is the intake month filter | Business Rules Wiki BR-002 |
| BR-003 | CRSFLG filters by course type | Business Rules Wiki BR-003 |
| BR-004 | MBR1 is the output work file member | Business Rules Wiki BR-004 |
| BR-005 | Report lists prospective new students matching criteria | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate New Intake Prospecting List | High |
| US-002 | Identify Prospective Students for Follow-Up | High |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| YYMM | 6-digit intake month in YYYYMM format |
| CRSFLG | Course flag filter |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST543 | Batch new intake prospecting listing | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| New Intake Prospect | Read for prospecting list |
| Work File (MBR1) | Written with prospecting rows |

---

## 14. Known Gaps

- No explicit authority check is a security observation.
- Prospecting data source files not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SST543 | SCSRC | Available |
