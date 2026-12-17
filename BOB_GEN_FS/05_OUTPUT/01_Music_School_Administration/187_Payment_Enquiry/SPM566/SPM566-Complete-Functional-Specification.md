# SPM566 Complete Functional Specification
## Payment Enquiry

**Program:** SPM566CL / SPM566  
**Domain:** Refund and Payment Management  
**Module S No:** S187  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Payment Enquiry (SPM566) is a general-purpose payment enquiry providing authorised school users with a consolidated view of payment transactions across all payment types. The CL controller authenticates via SGM580 and uses the CMD / FLAG / INCNTR navigation pattern.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Payment Enquiry |
| Primary Program | SPM566 |
| Controller CLP | SPM566CL |
| S No | S187 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM566CL | CLP | Controller -- auth via SGM580; CMD, FLAG, INCNTR |
| SPM566 | RPG OPM | Main enquiry program |
| SPM566FM | DDS DSPF | Display file |
| SPMPYH | DDS PF | Payment Header |
| MENUCTL | DDS PF | Screen Header Control |
| MENUPRF | DDS PF | Menu User Profile |

---

## 4. Authentication

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM566 |

---

## 5. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | General payment enquiry: all payment types (cash, GIRO, cheque, card) |
| BR-002 | SGM580 auth: SCH, level 1 |
| BR-003 | CMD navigation in FLAG/INCNTR loop |
| BR-004 | Filter by student number and/or transaction reference |
| BR-005 | Read-only enquiry |
| BR-006 | Multiple payment sources consolidated via SPMPYH |

---

## 6. User Stories

| Story ID | Title |
|---|---|
| US-001 | Enquire on Payment Transactions |
| US-002 | Navigate Multiple Records |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMPYH | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
