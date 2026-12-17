# SPM197 Complete Functional Specification
## GIRO Refund Request For Process (Batch Selection List)

**Program:** SPM197 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S168  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The GIRO Refund Request For Process (SPM197) provides a read-only confirmation view of GIRO refund records that have been flagged for batch processing via SPM196. It is the second step in the GIRO refund batch workflow, displaying the selected records for final review before the trial or actual run is submitted.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | GIRO Refund Request For Process |
| Primary Program | SPM197 |
| Controller CLP | None (direct call) |
| S No | S168 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM197 | RPG OPM | Confirmation view of selected GIRO refund records |
| SPM197FM | DDS DSPF | Display file |
| SPMRFH | DDS PF | GIRO Refund Header |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Displays only records flagged for batch processing by SPM196 |
| BR-002 | Confirmation view before trial (SPM188) or actual (SPM190) run |
| BR-003 | No new selection or changes; read-only |
| BR-004 | Records grouped by bank code/branch |
| BR-005 | No authentication; IBM i menu authority |

---

## 5. User Stories

| Story ID | Title |
|---|---|
| US-001 | Review Selected GIRO Refund Records Before Batch |
| US-002 | Proceed to Batch Processing |

---

## 6. GIRO Refund Batch Workflow Position

| Step | Program | Description |
|---|---|---|
| 1 | SPM196 (S167) | Select records by bank/branch |
| 2 | SPM197 (S168) | Review selected records (this module) |
| 3 | SPM188 (S169) | Trial run listing (no updates) |
| 4 | SPM190 (S170) | Actual batch run (updates records) |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMRFH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
