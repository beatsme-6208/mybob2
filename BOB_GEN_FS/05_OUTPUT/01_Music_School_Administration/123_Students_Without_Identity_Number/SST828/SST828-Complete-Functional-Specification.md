# SST828 — List of Students Without Identity Number
## Complete Functional Specification

---

## 1. Executive Summary

The List of Students Without Identity Number (SST828) is a batch reporting program that generates a listing of students at a specified store (STR#) who have no identity number recorded. Authority is validated via SGM580.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S123 |
| Primary Program | SST828CL |
| Report Program | SST828 |
| Menu Title | List of Students Without Identity Number |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 |
| Parameters | STR# (store number) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST828CL | CL controller program | 01_SOURCE_FILE\ |
| SST828 | Batch missing identity number report RPG | BIBASSRC/SCSRC |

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
    C --> |Yes| E[Read Student Records filtered by STR#]
    E --> F[Check Identity Number Field]
    F --> G[List Students without Identity Number]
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
    SST828CL --> SGM580
    SST828CL --> SST828
    SST828 --> SpoolFile[Spool File - Missing Identity Numbers]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | STR# filters by store | Business Rules Wiki BR-002 |
| BR-003 | Lists students where identity number is blank/missing | Business Rules Wiki BR-003 |
| BR-004 | Output is a printed spool file | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate a List of Students Without an Identity Number | High |
| US-002 | Identify and Correct Missing Identity Number Records | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| STR# | 3-digit store number filter |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST828 | Batch missing identity number report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for identity number check |

---

## 14. Known Gaps

- Identity number field name in student master not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST828 | SCSRC | Available |
