# SST834 — Student Contact Purification List
## Complete Functional Specification

---

## 1. Executive Summary

The Student Contact Purification List (SST834) is a batch reporting program that generates a data quality report identifying student contact records requiring purification (duplicates, invalid formats, missing data). Authority is validated via SGM580.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S124 |
| Primary Program | SST834CL |
| Report Program | SST834 |
| Menu Title | Student Contact Purification List |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST834CL | CL controller program | 01_SOURCE_FILE\ |
| SST834 | Batch contact purification report RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue. Not run interactively.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Student Contact Records]
    E --> F[Apply Contact Purification Checks]
    F --> G[List Records Requiring Purification]
    G --> H[Spool to Printer]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

Batch reporting program - no interactive screen.

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST834CL --> SGM580
    SST834CL --> SST834
    SST834 --> SpoolFile[Spool File - Contact Purification List]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | Report identifies contact records requiring purification | Business Rules Wiki BR-002 |
| BR-003 | Output is a printed spool file | Business Rules Wiki BR-003 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate a Contact Data Quality Report | High |
| US-002 | Review Contact Purification Findings | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST834 | Batch contact purification report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Contact | Read and evaluated for purification |

---

## 14. Known Gaps

- Contact purification criteria not confirmed from staged source.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST834 | SCSRC | Available |
