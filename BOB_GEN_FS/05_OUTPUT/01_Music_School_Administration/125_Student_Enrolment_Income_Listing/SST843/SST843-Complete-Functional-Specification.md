# SST843 — Student Enrolment and Income Listing
## Complete Functional Specification

---

## 1. Executive Summary

The Student Enrolment and Income Listing (SST843) is a batch reporting program that generates a combined summary of student enrolment counts and income figures by period. Created 02/12/2008 by TAYLH. Output is a printed spool file.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S125 |
| Primary Program | SST843CL |
| Report Program | SST843 |
| Menu Title | Student Enrolment and Income Listing |
| Program Type | Batch report (no interactive screen) |
| Created | 02/12/2008 by TAYLH |
| Auth | SGM580 (implied from pattern) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST843CL | CL controller program | 01_SOURCE_FILE\ |
| SST843 | Batch enrolment and income listing RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue. Not run interactively.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[Read Student Enrolment Records]
    B --> C[Calculate Income by Period]
    C --> D[Generate Enrolment and Income Listing]
    D --> E[Spool to Printer]
    E --> F[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

Batch reporting program - no interactive screen.

---

## 7. Component Diagram

```mermaid
flowchart LR
    SST843CL --> SST843
    SST843 --> SpoolFile[Spool File - Enrolment and Income]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | Report summarises student enrolment counts alongside income | Business Rules Wiki BR-001 |
| BR-002 | Created 02/12/2008 by TAYLH | Business Rules Wiki BR-002 |
| BR-003 | Output is a printed spool file | Business Rules Wiki BR-003 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate a Combined Enrolment and Income Summary Report | High |
| US-002 | Review Income by Enrolment Period | High |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority (implied) |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST843 | Batch enrolment and income listing | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 02/12/2008 | TAYLH | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Enrolment | Read for enrolment count |
| Income Record | Read for income summary |

---

## 14. Known Gaps

- Report date range selection not confirmed.
- Income calculation logic not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST843 | SCSRC | Available |
