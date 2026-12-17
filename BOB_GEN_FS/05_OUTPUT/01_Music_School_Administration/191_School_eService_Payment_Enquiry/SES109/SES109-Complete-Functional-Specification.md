# SES109 Complete Functional Specification
## School eService Payment Enquiry

**Program:** SES109 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S191  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School eService Payment Enquiry (SES109) is a recently-created program (21/08/2023 by TAYLH) displaying eService (online/mobile payment gateway) transactions by school. It is called directly (no CLP, no authentication) and underwent four amendments in the 7 weeks following initial creation, reflecting active development of the eService payment capability.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School eService Payment Enquiry |
| Primary Program | SES109 |
| Controller CLP | None (direct call) |
| S No | S191 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SES109 | RPG OPM | Main enquiry -- eService payment subfile |
| SES109FM | DDS DSPF | Display file (WORKSTN) |
| (eService file) | DDS PF | eService transaction file (name not confirmed) |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |
| MENUPRF | DDS PF | Menu User Profile (CTLSRC) |

---

## 4. Authentication

No authentication. Called directly from menu.

---

## 5. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Displays eService (online payment) transactions |
| BR-002 | Default status filter: 'P' (Pending); 'S' (Settled/Skipped) excluded (11/09/2023) |
| BR-003 | Amount field is display-only (22/09/2023) |
| BR-004 | Total amount shown in screen footer (27/09/2023) |
| BR-005 | Search/filter by school code available (04/10/2023) |
| BR-006 | No authentication; IBM i menu authority |

---

## 6. User Stories

| Story ID | Title |
|---|---|
| US-001 | View Pending eService Payments |
| US-002 | Filter by School |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 21/08/2023 | TAYLH | Initial creation |
| 11/09/2023 | TAYLH | Default status='P'; skip 'S' records |
| 22/09/2023 | TAYLH | Amount field set to display-only |
| 27/09/2023 | TAYLH | Show total amount in footer |
| 04/10/2023 | TAYLH | Added search by school |

---

## 8. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| eService transaction file | BIBASSRC/MMSRC | Available (name unconfirmed) |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
