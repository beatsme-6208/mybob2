# SST856 — Print Student With Invalid Mobile List
## Complete Functional Specification

---

## 1. Executive Summary

The Print Student With Invalid Mobile List (SST856) is a batch reporting program that generates a list of students with invalid mobile numbers at a specified store. Authority is validated via SGM580 and the report is filtered by store number (STR#).

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S118 |
| Primary Program | SST856CL |
| Report Program | SST856 |
| Menu Title | Print Student With Invalid Mobile List |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 |
| Parameters | STR# (3,0) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST856CL | CL controller program | 01_SOURCE_FILE\ |
| SST856 | Batch invalid mobile list report RPG | BIBASSRC/SCSRC |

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
    C --> |Yes| E[Read Student Records filtered by STR#]
    E --> F[Check Mobile Number Validity]
    F --> G[List Students with Invalid Mobile]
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
    SST856CL --> SGM580
    SST856CL --> SST856
    SST856 --> SpoolFile[Spool File - Invalid Mobile List]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority | Business Rules Wiki BR-001 |
| BR-002 | STR# (3-digit) filters by store | Business Rules Wiki BR-002 |
| BR-003 | Report lists students with invalid mobile numbers | Business Rules Wiki BR-003 |
| BR-004 | Output is a printed spool file | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate a List of Students with Invalid Mobile Numbers | High |
| US-002 | Identify Students Requiring Mobile Number Data Correction | Medium |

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
| SST856 | Batch invalid mobile list report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for mobile number validation |

---

## 14. Known Gaps

- Mobile number validity check criteria not confirmed from staged source.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST856 | SCSRC | Available |
