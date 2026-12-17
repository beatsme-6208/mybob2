# SPM689C2 Complete Functional Specification
## Student AR Enquiry

**Program:** SPM689C2 (CLP pass-through)  
**Domain:** Refund and Payment Management  
**Module S No:** S194  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The Student AR Enquiry (SPM689C2) is a minimal CL pass-through program that invokes the SPM689CL Student Accounts Receivable family with pre-declared STNUM (student number) and STTYP (student type) parameters. The 'C2' suffix denotes the second calling variant. All business logic resides in SPM689CL.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | Student AR Enquiry |
| Primary Program | SPM689C2 (CLP wrapper -> SPM689CL) |
| Controller CLP | SPM689C2 |
| S No | S194 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (distinct from SPM689CL first variant) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM689C2 | CLP | Pass-through: declares STNUM, STTYP; calls SPM689CL |
| SPM689CL | CLP | Main AR controller (called by SPM689C2) |
| SPM689 | RPG OPM | Main AR enquiry program (called by SPM689CL) |
| (AR files) | DDS PF | Student AR files accessed by SPM689 |
| MENUCTL | DDS PF | Screen Header Control |
| MENUPRF | DDS PF | Menu User Profile |

---

## 4. Authentication

No authentication in SPM689C2 itself. SPM689CL may perform its own authentication.

---

## 5. CL Structure (SPM689C2)

```
DCL &STNUM *DEC LEN(8 0)
DCL &STTYP *CHAR LEN(1)
CALL SPM689CL PARM(&STNUM &STTYP)
```

---

## 6. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Student AR view: outstanding balances, invoices, payment history |
| BR-002 | C2 variant: passes only STNUM + STTYP (no additional params) |
| BR-003 | STTYP distinguishes account types (regular/corporate student) |
| BR-004 | Read-only enquiry (enquiry mode of SPM689 family) |
| BR-005 | Pass-through pattern: SPM689C2 has no business logic of its own |

---

## 7. User Stories

| Story ID | Title |
|---|---|
| US-001 | View Student Accounts Receivable |

---

## 8. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPM689CL | BIBASSRC/MMSRC | Available |
| SPM689 | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
