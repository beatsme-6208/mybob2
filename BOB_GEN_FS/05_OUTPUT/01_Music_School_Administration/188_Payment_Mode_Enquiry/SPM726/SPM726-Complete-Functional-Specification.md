# SPM726 Complete Functional Specification
## Payment Mode Enquiry

**Program:** SPM726CL / SPM726  
**Domain:** Refund and Payment Management  
**Module S No:** S188  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Payment Mode Enquiry (SPM726) is a focused, parameter-driven enquiry displaying the payment mode breakdown (cash, GIRO, cheque) for a specific transaction. The CL controller is very simple: it declares three parameters (STUD#, TYPE, REF#) and calls SPM726 directly with no SGM580 authentication. This program is typically called from another program rather than directly from the main menu.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Payment Mode Enquiry |
| Primary Program | SPM726 |
| Controller CLP | SPM726CL |
| S No | S188 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM726CL | CLP | Very simple controller -- declares STUD#, TYPE, REF#; calls SPM726 |
| SPM726 | RPG OPM | Payment mode detail display |
| SPM726FM | DDS DSPF | Display file |
| SPMPYH | DDS PF | Payment Header |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Authentication

No SGM580. Called with pre-validated parameters from a calling program. Access via IBM i menu authority for direct menu calls.

---

## 5. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| STUD# | 8,0 | Student number |
| TYPE | 1A | Transaction type |
| REF# | 16A | Transaction reference number |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Parameter-driven: STUD# + TYPE + REF# identify the target transaction |
| BR-002 | Displays payment mode breakdown: cash, GIRO, cheque amounts |
| BR-003 | No SGM580 auth; designed for program-to-program calls |
| BR-004 | Single transaction view (not a subfile) |
| BR-005 | Read-only enquiry |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | View Payment Mode Breakdown for a Transaction |

---

## 8. Known Gaps and Risks

| Item | Risk | Description |
|---|---|---|
| No authentication | Low | Designed for program-to-program calling; direct menu use is unauthenticated |

---

## 9. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMPYH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
