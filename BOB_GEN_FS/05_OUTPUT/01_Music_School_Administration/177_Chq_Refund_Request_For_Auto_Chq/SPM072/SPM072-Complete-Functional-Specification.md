# SPM072 Complete Functional Specification
## Cheque Refund Request For Auto-Cheque

**Program:** SPM072 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S177  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

SPM072 is the second step in the auto-cheque workflow, providing a read-only confirmation view of cheque refund records selected by SPM070. The user reviews the selection before proceeding to register generation (SPM074CL) and printing (SPM088CL).

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cheque Refund Request For Auto-Cheque |
| Primary Program | SPM072 |
| S No | S177 |
| Domain | Refund and Payment Management |
| Is Duplicate | No |

---

## 3. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Displays only records flagged by SPM070 |
| BR-002 | Read-only confirmation; no changes possible |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | Shows cheque batch summary (record count, total amount) |
| BR-005 | Gateway before register generation (SPM074CL) |

---

## 4. Auto-Cheque Workflow

| Step | S No | Program | Description |
|---|---|---|---|
| 1 | S176 | SPM070 | Select records |
| 2 | S177 | SPM072 | Review (this module) |
| 3 | S178 | SPM074CL | Register and listing |
| 4 | S179 | SPM088CL | Print cheques |
| 5 | S180 | SPM105 | Update sent date |

---

## 5. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
