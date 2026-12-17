# STC572 — Active Student Listing
## Complete Functional Specification

---

## 1. Executive Summary

The Active Student Listing (STC572) is a batch reporting program that generates a printed listing of all active students at a school. Authority is validated via SGM580 and the report is output as a spool file.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S114 |
| Primary Program | STC572CL |
| Report Program | STC572 |
| Menu Title | Active Student Listing |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 (SCH, min level 1) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| STC572CL | CL controller program | 01_SOURCE_FILE\ |
| STC572 | Batch active student listing report RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue by a calling program or menu option. Not run interactively.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Read Active Student Records]
    E --> F[Generate Active Student Listing]
    F --> G[Spool to Printer]
    G --> H[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

Batch reporting program - no interactive screen.

---

## 7. Component Diagram

```mermaid
flowchart LR
    STC572CL --> SGM580
    STC572CL --> STC572
    STC572 --> SpoolFile[Spool File - Active Student Listing]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates school-level authority | Business Rules Wiki BR-001 |
| BR-002 | Report lists all students with active status | Business Rules Wiki BR-002 |
| BR-003 | Output is a printed spool file | Business Rules Wiki BR-003 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate a Listing of All Active Students | High |
| US-002 | Review the Printed Active Student List | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| STC572 | Batch active student listing report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for active student listing |

---

## 14. Known Gaps

- Active status selection criteria not confirmed from staged source.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| STC572 | SCSRC | Available |
