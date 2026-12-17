# SST555 — Extract Students Records By Postal District
## Complete Functional Specification

---

## 1. Executive Summary

The Extract Students Records By Postal District module (SST555) is a batch program that extracts student records grouped by postal district. The CLP validates authority via SGM580 and submits SST555JQ to the job queue. An amendment on 08/08/2012 added a date month parameter for time-based filtering.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S116 |
| Primary Program | SST555CL |
| Batch Job | SST555JQ |
| Menu Title | Extract Students Records By Postal District |
| Program Type | Batch extract/report |
| Auth | SGM580 |
| Amendment | 08/08/2012 - added date month parameter for SST555JQ |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SST555CL | CL controller program | 01_SOURCE_FILE\ |
| SST555JQ | Batch postal district extraction job | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

Submitted via job queue. SGM580 validates authority. SST555JQ performs the actual extraction.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Submitted] --> B[SGM580 Authority Check]
    B --> C{Authorised}
    C --> |No| D[Exit]
    C --> |Yes| E[Submit SST555JQ with Date Month Parameter]
    E --> F[SST555JQ Extracts Students by Postal District]
    F --> G[Generate Extract Report]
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
    SST555CL --> SGM580
    SST555CL --> SBMJOB
    SBMJOB --> SST555JQ
    SST555JQ --> ExtractOutput[Extract Output by Postal District]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | SGM580 validates authority before processing | Business Rules Wiki BR-001 |
| BR-002 | SST555JQ submitted to job queue for extraction | Business Rules Wiki BR-002 |
| BR-003 | Date month parameter added 08/08/2012 | Business Rules Wiki BR-003 |
| BR-004 | Date month parameter enables time-based filtering | Business Rules Wiki BR-004 |
| BR-005 | Output groups students by postal district | Business Rules Wiki BR-005 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Extract Student Records Grouped by Postal District | High |
| US-002 | Filter Extraction by Date Month | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates authority |
| Date Month | Passed to SST555JQ for filtering |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SST555JQ | Batch postal district extraction | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| 08/08/2012 | Not recorded | Added date month parameter for SST555JQ |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| Student Master | Read for postal district extract |
| Extract Output | Written grouped by postal district |

---

## 14. Known Gaps

- Full parameter list for SST555JQ not confirmed.
- Postal district field source not confirmed.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SST555JQ | SCSRC | Available |
