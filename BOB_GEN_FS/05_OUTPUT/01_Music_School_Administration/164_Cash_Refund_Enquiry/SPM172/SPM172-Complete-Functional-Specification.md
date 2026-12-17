# SPM172 Complete Functional Specification
## Cash Refund Enquiry

**Program:** SPM172 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S164  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Cash Refund Enquiry (SPM172) is a read-only enquiry displaying cash refund records for a specified student. It is called directly (no CLP, no authentication) and reads from SPMCSH (Cash Refund Record). This module is duplicated at S195.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cash Refund Enquiry |
| Primary Program | SPM172 |
| Controller CLP | None (direct call) |
| S No | S164 |
| Duplicated At | S195 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM172 | RPG OPM | Main enquiry |
| SPM172FM | DDS DSPF | Display file |
| SPMCSH | DDS PF | Cash Refund Record |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | SPMCSH (Cash Refund Record) is the data source |
| BR-002 | Read-only enquiry |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | Student number filter applied |
| BR-005 | All statuses shown |
| BR-006 | Screen header from MENUCTL |

---

## 5. User Stories

| Story ID | Title |
|---|---|
| US-001 | Look Up Cash Refunds for a Student |
| US-002 | Exit |

---

## 6. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCSH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
