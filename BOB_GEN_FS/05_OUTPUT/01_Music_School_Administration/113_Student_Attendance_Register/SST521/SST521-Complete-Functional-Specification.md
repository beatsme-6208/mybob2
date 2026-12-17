# SST521 — Student Attendance Register
## Complete Functional Specification

---

## 1. Executive Summary

The Student Attendance Register (SST521) is a batch reporting program that generates a printed attendance register for a specific class or instrument group. Authority is validated via SGM580, then attendance records are read and printed as a spool file. INNBRC filters the report by class/instrument.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S113 |
| Primary Program | SST521CL |
| Report Program | SST521 |
| Menu Title | Student Attendance Register |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 (SCH, min level 1) |
| Parameters | INNBRC (5A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST521CL | CL controller program | 01_SOURCE_FILE\ |
| SST521 | Batch attendance register report RPG | BIBASSRC/SCSRC |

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
    C --> |Yes| E[Read Student Attendance Records filtered by INNBRC]
    E --> F[Generate Attendance Register Report]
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
    SST521CL --> SGM580
    SST521CL --> SST521
    SST521 --> SpoolFile[Spool File - Attendance Register]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates school-level authority | Business Rules Wiki BR-001 |
| BR-002 | INNBRC (5A) is the class/instrument number filter | Business Rules Wiki BR-002 |
| BR-003 | Report lists students and attendance status for the specified class | Business Rules Wiki BR-003 |
| BR-004 | Output is a printed spool file | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate Student Attendance Register | High |
| US-002 | Review Printed Attendance Records | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| INNBRC | 5-character class/instrument number filter |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST521 | Batch attendance register report | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Attendance Record | Read for report |
| Student Master | Read for student details |

---

## 14. Known Gaps

- Exact attendance data source files not confirmed.
- Attendance status values not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST521 | SCSRC | Available |
