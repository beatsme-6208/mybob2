# SPM088 Complete Functional Specification
## Print School Auto-Cheque

**Program:** SPM088CL / SPM088  
**Domain:** Refund and Payment Management  
**Module S No:** S179  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Print School Auto-Cheque function (SPM088) is the fourth step in the auto-cheque workflow — the actual physical print step. Created 14/09/2011 by TAYLH, SPM088CL accepts the first (FCHQ#) and last (LCHQ#) cheque numbers, uses a KEY1 authorization gate, and prints the auto-cheques on pre-printed cheque stationery.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Print School Auto-Cheque |
| Primary Program | SPM088 |
| Controller CLP | SPM088CL |
| S No | S179 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM088CL | CLP | Controller -- KEY1 gate; MBR1, FCHQ#, LCHQ#; calls SPM088 |
| SPM088 | RPG OPM | Main cheque print program |
| SPM088RP | DDS PRTF | Printer file (cheque stationery format) |
| SPMCHQ | DDS PF | Cheque Refund Record (status updated post-print) |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| KEY1 | 2A | Authorization key gate |
| MBR1 | 8A | Work file member |
| FCHQ# | 6,0 | First cheque number |
| LCHQ# | 6,0 | Last cheque number |

---

## 5. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Cheques printed for FCHQ# through LCHQ# range |
| BR-002 | KEY1 gate prevents accidental printing |
| BR-003 | Pre-printed stationery; SPM088RP defines format |
| BR-004 | MBR1 work file holds cheque data to print |
| BR-005 | Sequential print order (FCHQ# to LCHQ#) |
| BR-006 | SPMCHQ status updated to Printed/Issued after run |
| BR-007 | Created 14/09/2011 (original auto-cheque suite) |

---

## 6. Auto-Cheque Workflow

| Step | S No | Program | Description |
|---|---|---|---|
| 3 | S178 | SPM074CL | Register generated; cheque numbers assigned |
| 4 | S179 | SPM088CL | Print cheques (this module) |
| 5 | S180 | SPM105 | Update sent date |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| MBRGET | Library UNKNOWN | Not found |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
