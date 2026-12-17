# SPM105 Complete Functional Specification
## Update Cheque Refund Sent Date

**Program:** SPM105 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S180  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Update Cheque Refund Sent Date (SPM105) is the final step in the auto-cheque workflow. Called directly (no CLP, no authentication), it allows staff to record the actual date cheque refunds were dispatched to students, completing the SPMCHQ audit trail.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Update Cheque Refund Sent Date |
| Primary Program | SPM105 |
| Controller CLP | None (direct call) |
| S No | S180 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Records the dispatch date in SPMCHQ sent date field |
| BR-002 | Batch or individual cheque record update |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | Sent date finalises the cheque lifecycle |
| BR-005 | Prevents overwriting an existing sent date |

---

## 4. Auto-Cheque Workflow

| Step | S No | Program | Description |
|---|---|---|---|
| 4 | S179 | SPM088CL | Print cheques |
| 5 | S180 | SPM105 | Update sent date (this module -- FINAL) |

---

## 5. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
