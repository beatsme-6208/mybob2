# SPM074 Complete Functional Specification
## Produce Auto-Cheque Register and Listing

**Program:** SPM074CL / SPM074  
**Domain:** Refund and Payment Management  
**Module S No:** S178  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Produce Auto-Cheque Register and Listing (SPM074) is the third step in the auto-cheque workflow. Created 14/09/2011 by TAYLH, the CL controller accepts the starting cheque number (QPWCHQ), bank account (QAPBK#), and processing date, then submits a batch job to assign sequential cheque numbers to selected cheque refund records and produce the register report.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Produce Auto-Cheque Register and Listing |
| Primary Program | SPM074 |
| Controller CLP | SPM074CL |
| S No | S178 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM074CL | CLP | Controller -- MBRGET; MBR1, QPWQDT, QPWCHQ, QAPBK#, CPWQDT, CPWCHQ; batch job submission |
| SPM074 | RPG OPM | Main register generation program |
| SPMCHQ | DDS PF | Cheque Refund Record (cheque# assigned) |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| MBR1 | 8A | Work file member (MBRGET) |
| QPWQDT | 8,0 | Processing date numeric |
| QPWCHQ | 6,0 | Starting cheque number |
| QAPBK# | 10,0 | Bank account number |
| CPWQDT | 8A | Processing date character |
| CPWCHQ | 6A | Starting cheque number character |

---

## 5. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Sequential cheque numbers assigned from QPWCHQ |
| BR-002 | QAPBK# identifies drawing bank account |
| BR-003 | QPWQDT/CPWQDT = cheque date on register and cheques |
| BR-004 | MBR1 work file provides session isolation |
| BR-005 | Register report: cheque#, payee, amount, total |
| BR-006 | Batch job submitted for register generation |
| BR-007 | Created 14/09/2011 (original auto-cheque suite) |

---

## 6. Auto-Cheque Workflow

| Step | S No | Program | Description |
|---|---|---|---|
| 1 | S176 | SPM070 | Select records |
| 2 | S177 | SPM072 | Review |
| 3 | S178 | SPM074CL | Register (this module) |
| 4 | S179 | SPM088CL | Print cheques |
| 5 | S180 | SPM105 | Update sent date |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| MBRGET | Library UNKNOWN | Not found |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
