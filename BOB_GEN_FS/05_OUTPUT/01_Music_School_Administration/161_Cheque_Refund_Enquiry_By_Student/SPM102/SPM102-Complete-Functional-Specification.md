# SPM102 Complete Functional Specification
## Cheque Refund Enquiry By Student

**Program:** SPM102 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S161  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Cheque Refund Enquiry By Student (SPM102) is a read-only enquiry displaying all cheque refund records associated with a specific student number. It is called directly (no CLP, no authentication) and uses SPMCHQ as its data source. This module is duplicated at S185 and S196.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cheque Refund Enquiry By Student |
| Primary Program | SPM102 |
| Controller CLP | None (direct call) |
| S No | S161 |
| Duplicated At | S185, S196 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM102 | RPG OPM | Main enquiry |
| SPM102FM | DDS DSPF | Display file |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Student number is the search key |
| BR-002 | Read-only enquiry |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | All statuses shown |
| BR-005 | Multiple records per student displayed in subfile |
| BR-006 | Screen header from MENUCTL |

---

## 5. User Stories

| Story ID | Title |
|---|---|
| US-001 | Look Up All Cheque Refunds for a Student |
| US-002 | Exit |

---

## 6. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
