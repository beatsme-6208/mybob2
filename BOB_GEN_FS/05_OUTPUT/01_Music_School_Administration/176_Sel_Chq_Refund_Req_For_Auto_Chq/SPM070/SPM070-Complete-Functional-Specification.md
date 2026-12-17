# SPM070 Complete Functional Specification
## Select Cheque Refund Request For Auto-Cheque

**Program:** SPM070 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S176  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Select Cheque Refund Request For Auto-Cheque (SPM070) is the first step in the auto-cheque generation workflow. Users select eligible cheque refund records from SPMCHQ for inclusion in the next auto-cheque batch. Called directly (no CLP, no authentication).

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Select Cheque Refund Request For Auto-Cheque |
| Primary Program | SPM070 |
| Controller CLP | None (direct call) |
| S No | S176 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM070 | RPG OPM | Main selection screen |
| SPM070FM | DDS DSPF | Display file |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Eligible SPMCHQ records presented for selection; already-processed excluded |
| BR-002 | No authentication; IBM i menu authority |
| BR-003 | User marks records; selection flag updated on confirmation |
| BR-004 | Selected records consumed by SPM072 -> SPM074CL -> SPM088CL |
| BR-005 | Only records in eligible-for-auto-cheque status displayed |

---

## 5. Auto-Cheque Workflow

| Step | S No | Program | Description |
|---|---|---|---|
| 1 | S176 | SPM070 | Select cheque refund records (this module) |
| 2 | S177 | SPM072 | Review selected records |
| 3 | S178 | SPM074CL | Produce register and listing |
| 4 | S179 | SPM088CL | Print actual auto-cheques |
| 5 | S180 | SPM105 | Update sent date |

---

## 6. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
