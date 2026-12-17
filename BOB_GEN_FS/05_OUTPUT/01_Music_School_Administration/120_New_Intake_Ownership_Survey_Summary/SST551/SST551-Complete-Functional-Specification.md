# SST551 — New Intake Ownership Survey Summary
## Complete Functional Specification

---

## 1. Executive Summary

The New Intake Ownership Survey Summary (SST551) is a batch reporting program that generates a summary of instrument ownership survey responses from new intake students. It is filtered by class (INNBRC) and option flags (OPT1, OPT2). Output is written to work file member (MBR).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S120 |
| Primary Program | SST551CL |
| Report Program | SST551 |
| Menu Title | New Intake Ownership Survey Summary |
| Program Type | Batch report (no interactive screen) |
| Parameters | MBR (8A), INNBRC (5A), OPT1 (1A), OPT2 (1A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST551CL | CL controller program | 01_SOURCE_FILE\ |
| SST551 | Batch ownership survey summary report RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue. Not run interactively.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Receive MBR INNBRC OPT1 OPT2 Parameters]
    B --> C[Read New Intake Survey Records filtered by INNBRC]
    C --> D[Apply OPT1 and OPT2 Filters]
    D --> E[Generate Ownership Survey Summary]
    E --> F[Write to MBR Work File]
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
    SST551CL --> SST551
    SST551 --> MBR[Work File MBR - Survey Summary]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | MBR (8A) is the output work file member | Business Rules Wiki BR-001 |
| BR-002 | INNBRC (5A) is the class/instrument filter | Business Rules Wiki BR-002 |
| BR-003 | OPT1 and OPT2 control report content | Business Rules Wiki BR-003 |
| BR-004 | Report summarises instrument ownership survey responses | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate New Intake Ownership Survey Summary | High |
| US-002 | Analyse Instrument Ownership Patterns | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| MBR | 8-character work file member |
| INNBRC | 5-character instrument/class filter |
| OPT1/OPT2 | Single character option flags |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SST551 | Batch ownership survey summary report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Survey Response | Read for ownership summary |
| Work File (MBR) | Written with survey summary rows |

---

## 14. Known Gaps

- OPT1 and OPT2 option flag meanings not confirmed.
- Survey data source files not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SST551 | SCSRC | Available |
