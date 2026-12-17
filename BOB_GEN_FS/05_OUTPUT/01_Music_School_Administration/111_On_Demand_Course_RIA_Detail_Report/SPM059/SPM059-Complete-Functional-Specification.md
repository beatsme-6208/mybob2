# SPM059 — On Demand Course RIA Detail Report
## Complete Functional Specification

---

## 1. Executive Summary

The On Demand Course RIA Detail Report (SPM059) is a batch reporting program that generates a Revenue Impact Analysis (RIA) detail report for On Demand course cancellations. It is submitted by a calling program or menu option and produces output to a work file member (MBR1). No interactive screen is presented.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S111 |
| Primary Program | SPM059CL |
| Report Program | SPM059 |
| Menu Title | On Demand Course RIA Detail Report |
| Program Type | Batch report (no interactive screen) |
| Parameters | CANCOD (8A), MTRNUM (1A), MBR1 (8A), XRUNDT, XRUNTM, XSCHDT, XSCHTM, ASDT |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SPM059CL | CL controller program | 01_SOURCE_FILE\ |
| SPM059 | Batch RIA detail report RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

This is a batch-only program. It is submitted via job queue by a calling program or menu option, not run interactively by end users.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Batch Job Started by Calling Program] --> B[Receive Parameters CANCOD MTRNUM MBR1 Dates]
    B --> C[Read On Demand Course Cancellation Records]
    C --> D[Calculate Revenue Impact per Cancellation]
    D --> E[Write RIA Detail Report to MBR1]
    E --> F[End Batch Job]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

Batch reporting program - no interactive screen.

---

## 7. Component Diagram

```mermaid
flowchart LR
    CallingProgram[Calling Program] --> SPM059CL
    SPM059CL --> SPM059
    SPM059 --> MBR1[Work File Member MBR1]
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | CANCOD (8A) is the cancellation code filter | Business Rules Wiki BR-001 |
| BR-002 | MTRNUM (1A) is the matter number context | Business Rules Wiki BR-002 |
| BR-003 | MBR1 (8A) is the output work file member name | Business Rules Wiki BR-003 |
| BR-004 | XRUNDT/XRUNTM are the actual run date and time | Business Rules Wiki BR-004 |
| BR-005 | XSCHDT/XSCHTM are the scheduled date and time | Business Rules Wiki BR-005 |
| BR-006 | ASDT is the assessment date cut-off | Business Rules Wiki BR-006 |
| BR-007 | Report details revenue impact of On Demand cancellations | Business Rules Wiki BR-007 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | Generate an RIA Detail Report for On Demand Courses | High |
| US-002 | Review Cancellation Impact on Course Revenue | High |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| CANCOD | 8-character cancellation code required |
| MTRNUM | 1-character matter number required |
| XRUNDT/XRUNTM | Run timestamp for report header |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SPM059 | Batch RIA detail report generator | Available (SCSRC) |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Course Cancellation | Read for RIA calculation |
| Report Output (MBR1) | Written with RIA detail rows |

---

## 14. Known Gaps

- Full parameter field widths for XRUNDT, XRUNTM, XSCHDT, XSCHTM not confirmed.
- Exact RIA calculation logic within SPM059 RPG not traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SPM059 | SCSRC | Available |
