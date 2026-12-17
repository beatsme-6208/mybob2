# SES110 Complete Functional Specification
## School eService Payment Enquiry By School

**Program:** SES110CL / SES110  
**Domain:** Refund and Payment Management  
**Module S No:** S192  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School eService Payment Enquiry By School (SES110) provides a date-range filtered view of eService payment transactions restricted to a specific school. The CL controller is very simple: no authentication, declares STRDT (8,0 start date) and ENDDT (8,0 end date), and calls SES110 directly.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School eService Payment Enquiry By School |
| Primary Program | SES110 |
| Controller CLP | SES110CL |
| S No | S192 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SES110CL | CLP | Very simple -- declares STRDT, ENDDT; calls SES110 directly; no auth |
| SES110 | RPG OPM | Main enquiry -- school-filtered eService payments by date range |
| (eService file) | DDS PF | eService transaction file |
| MENUCTL | DDS PF | Screen Header Control |

---

## 4. Authentication

No SGM580. Called directly with date parameters. Access via IBM i menu authority.

---

## 5. CL Parameters

| Parameter | Type | Description |
|---|---|---|
| STRDT | 8,0 | Start date (YYYYMMDD) |
| ENDDT | 8,0 | End date (YYYYMMDD) |

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Date range filter: STRDT to ENDDT |
| BR-002 | Restricted to calling school's transactions |
| BR-003 | No authentication |
| BR-004 | Subset of SES109 (S191) with school-specific date-range focus |
| BR-005 | Read-only enquiry |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | View eService Payments for a School by Date Range |

---

## 8. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| eService transaction file | BIBASSRC/MMSRC | Available (name unconfirmed) |
| MENUCTL | BIBASSRC/CTLSRC | Available |
