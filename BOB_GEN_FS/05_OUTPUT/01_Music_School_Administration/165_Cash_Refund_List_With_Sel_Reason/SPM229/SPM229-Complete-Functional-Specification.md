# SPM229 Complete Functional Specification
## Cash Refund List With Selected Reason

**Program:** SPM229CL / SPM229  
**Domain:** Refund and Payment Management  
**Module S No:** S165  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Cash Refund List With Selected Reason (SPM229) generates a filtered batch report of cash refund records based on selected school (MSCH) and reason code (MRSN) parameters. Created 30/03/2022 by TAYLH, this program is a reporting tool for analysing cash refunds by reason code.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cash Refund List With Selected Reason |
| Primary Program | SPM229 |
| Controller CLP | SPM229CL |
| S No | S165 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM229CL | CLP | Controller -- auth via SGM580; params MBR1, MSCH, MRSN |
| SPM229 | RPG OPM | Main report program |
| SPM229RP | DDS PRTF | Printer file (assumed) |
| SPMCSH | DDS PF | Cash Refund Record |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Authentication and Security

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |

---

## 5. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| MBR1 | 8A | Work file member name |
| MSCH | 1A | School filter |
| MRSN | 1A | Refund reason filter |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Report filtered by MRSN (refund reason code) |
| BR-002 | Report optionally filtered by MSCH (school code) |
| BR-003 | Work file member MBR1 provides session isolation |
| BR-004 | Output is a batch print report (spool file) |
| BR-005 | SGM580 authentication: SCH, level 1 |
| BR-006 | Created 30/03/2022 by TAYLH (recent addition to refund suite) |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | Generate a Cash Refund Report Filtered by Reason |
| US-002 | Filter by School |
| US-003 | Exit Without Generating |

---

## 8. Modification History

| Date | Author | Description |
|---|---|---|
| 30/03/2022 | TAYLH | Initial creation |

---

## 9. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMCSH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
