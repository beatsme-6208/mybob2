# SPM103 Complete Functional Specification
## Cheque Refund Enquiry By Cheque Number

**Program:** SPM103 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S160  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Cheque Refund Enquiry By Cheque Number (SPM103) is a read-only enquiry allowing users to look up a cheque refund record using the physical cheque number. Called directly (no CLP, no authentication), it displays the full details of the matching cheque refund regardless of status. This module is duplicated at S184 and S197.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Cheque Refund Enquiry By Cheque Number |
| Primary Program | SPM103 |
| Controller CLP | None (direct call) |
| S No | S160 |
| Duplicated At | S184, S197 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM103 | RPG OPM | Main enquiry -- reads SPMCHQ by cheque# |
| SPM103FM | DDS DSPF | Display file (WORKSTN) |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |

---

## 4. Authentication and Security

No authentication. Called directly from menu.

---

## 5. User Interface

User enters cheque number; program displays:
- Student number
- Amount
- Issued date
- Current status

| Key | Action |
|---|---|
| Enter | Submit |
| F3/F12 | Exit |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Cheque number is the search key |
| BR-002 | Read-only enquiry |
| BR-003 | No authentication; IBM i menu authority |
| BR-004 | One record per cheque number |
| BR-005 | All statuses visible |
| BR-006 | Screen header from MENUCTL |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
