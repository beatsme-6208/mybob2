# SPM188 Complete Functional Specification
## Trial Run GIRO Refund and Listing

**Program:** SPM188CL / SPM188  
**Domain:** Refund and Payment Management  
**Module S No:** S169  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Trial Run GIRO Refund and Listing (SPM188) is a dry-run capability for the GIRO refund batch process. Created 11/09/2020 by TAYLH, the CL controller uses MBRGET to obtain a work file member name, calls SPM188 for user parameter entry (processing date), then submits a batch trial job. The trial run reads all selected GIRO refund records and produces a listing report without updating any records.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Trial Run GIRO Refund and Listing |
| Primary Program | SPM188 |
| Controller CLP | SPM188CL |
| S No | S169 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM188CL | CLP | Controller -- MBRGET; QPWQDT/CPWQDT; calls SPM188; submits batch job |
| SPM188 | RPG OPM | Parameter entry and trial run driver |
| WRKLBL | DDS PF | Work label file (per-session member) |
| SPMRFH | DDS PF | GIRO Refund Header (selected records) |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Authentication and Security

No SGM580 authentication. Access via IBM i menu authority. Work file member isolation via MBRGET.

---

## 5. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| WRKLBL member | 8A | Unique work file member from MBRGET |
| QPWQDT | 8,0 | Processing date numeric (YYYYMMDD) |
| CPWQDT | 8A | Processing date character |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Trial run: reads selected records; no file updates |
| BR-002 | MBRGET provides unique WRKLBL member for session isolation |
| BR-003 | QPWQDT/CPWQDT = processing date shown on report |
| BR-004 | CL submits batch job for trial listing after user confirms |
| BR-005 | Report shows refunds that would be processed: bank/branch, amounts, totals |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | Run a Trial GIRO Refund Batch |
| US-002 | Review Trial Listing Report |

---

## 8. GIRO Refund Batch Workflow Position

| Step | Program | Description |
|---|---|---|
| 1 | SPM196 | Select by bank/branch |
| 2 | SPM197 | Review selected records |
| 3 | SPM188 (this module) | Trial run listing (no updates) |
| 4 | SPM190 | Actual batch run |

---

## 9. Modification History

| Date | Author | Description |
|---|---|---|
| 11/09/2020 | TAYLH | Initial creation |

---

## 10. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| MBRGET | Library UNKNOWN | Not found |
| WRKLBL | BIBASSRC/MMSRC | Available (assumed) |
| SPMRFH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
