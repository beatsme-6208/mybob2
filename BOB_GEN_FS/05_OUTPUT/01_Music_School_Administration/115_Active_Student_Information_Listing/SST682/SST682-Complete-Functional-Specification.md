# SST682 — Active Student Information Listing
## Complete Functional Specification

---

## 1. Executive Summary

The Active Student Information Listing (SST682) is a batch reporting program that generates a detailed listing of active students filtered by class or instrument (INNBRC). It includes student contact and enrolment details. Authority is validated via SGM580 and output is a spool file.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S115 |
| Primary Program | SST682CL |
| Report Program | SST682 |
| Menu Title | Active Student Information Listing |
| Program Type | Batch report (no interactive screen) |
| Auth | SGM580 (SCH, min level 1) |
| Parameters | INNBRC (5A) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST682CL | CL controller program | 01_SOURCE_FILE\ |
| SST682 | Batch active student information listing RPG | BIBASSRC/SCSRC |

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
    C --> |Yes| E[Read Active Student Records filtered by INNBRC]
    E --> F[Generate Student Information Listing]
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
    SST682CL --> SGM580
    SST682CL --> SST682
    SST682 --> SpoolFile[Spool File - Active Student Information]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates school-level authority | Business Rules Wiki BR-001 |
| BR-002 | INNBRC (5A) is the class/instrument filter | Business Rules Wiki BR-002 |
| BR-003 | Report includes student contact and enrolment details | Business Rules Wiki BR-003 |
| BR-004 | Output is a printed spool file | Business Rules Wiki BR-004 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate Detailed Active Student Information Report | High |
| US-002 | Review Student Contact and Enrolment Details | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| INNBRC | 5-character class/instrument filter |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST682 | Batch active student information listing | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for active student details |
| Student Contact | Read for contact information |
| Student Enrolment | Read for enrolment details |

---

## 14. Known Gaps

- Exact information fields in report not confirmed from staged source.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST682 | SCSRC | Available |
