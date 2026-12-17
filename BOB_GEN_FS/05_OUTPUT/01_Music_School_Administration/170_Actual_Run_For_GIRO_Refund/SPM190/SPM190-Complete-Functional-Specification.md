# SPM190 Complete Functional Specification
## Actual Run For GIRO Refund Process

**Program:** SPM190CL / SPM190  
**Domain:** Refund and Payment Management  
**Module S No:** S170  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Actual Run For GIRO Refund Process (SPM190) is the execution step that completes the GIRO refund batch workflow. Created 14/09/2020 by TAYLH, the CL controller uses a KEY1='KG' gate to prevent accidental execution, assigns a batch number (BCH), uses work file member isolation (MBR1), and submits the actual batch job after user confirmation. The actual run updates SPMRFH records to 'P' (Processed), generates the GIRO transaction file for the bank, writes the SPMGRH batch header, and produces the final batch register.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Actual Run For GIRO Refund Process |
| Primary Program | SPM190 |
| Controller CLP | SPM190CL |
| S No | S170 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM190CL | CLP | Controller -- KEY1='KG' gate; BCH, QPWQDT/CPWQDT, MBR1; MBRGET; batch job submission |
| SPM190 | RPG OPM | Main batch execution program |
| SPMRFH | DDS PF | GIRO Refund Header (updated to 'P') |
| SPMRFD | DDS PF | GIRO Refund Detail (updated) |
| SPMGRH | DDS PF | GIRO Refund Batch Header (new record written) |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Authentication and Security

No SGM580. KEY1='KG' provides a secondary execution gate. Work file isolation via MBRGET (MBR1).

---

## 5. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| KEY1 | 2A | Authorization key; must be 'KG' to proceed |
| QPWQDT | 8,0 | Processing date (numeric) |
| CPWQDT | 8A | Processing date (character) |
| BCH | 8,0 | Batch number for this run |
| MBR1 | 8A | Work file member (from MBRGET) |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | KEY1='KG' gate prevents accidental actual run execution |
| BR-002 | BCH parameter assigns batch number to all processed records |
| BR-003 | MBR1 work file member provides per-session isolation |
| BR-004 | QPWQDT/CPWQDT = processing date on GIRO file and batch register |
| BR-005 | SPMRFH status updated to 'P' for each processed record |
| BR-006 | GIRO transaction file generated for bank submission |
| BR-007 | SPMGRH batch header record written with run totals |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | Execute the Actual GIRO Refund Batch |
| US-002 | Assign a Batch Number |

---

## 8. GIRO Refund Batch Workflow Position

| Step | Program | Description |
|---|---|---|
| 1 | SPM196 | Select by bank/branch |
| 2 | SPM197 | Confirm selection |
| 3 | SPM188 | Trial run (no updates) |
| 4 | SPM190 (this module) | Actual batch run |
| 5 | SPM204 | Process bank return file |

---

## 9. Modification History

| Date | Author | Description |
|---|---|---|
| 14/09/2020 | TAYLH | Initial creation |

---

## 10. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| MBRGET | Library UNKNOWN | Not found |
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFD | BIBASSRC/MMSRC | Available |
| SPMGRH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
