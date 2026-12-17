# SPM626 Complete Functional Specification
## School Manual Cheque Refund Entry

**Program:** SPM626CL / SPM626  
**Domain:** Refund and Payment Management  
**Module S No:** S181  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School Manual Cheque Refund Entry (SPM626) allows an authorised school user to enter manual cheque refund requests — refunds that are paid by hand-issued cheques rather than through the auto-cheque batch. The CL controller authenticates via SGM580 and uses the standard CMD / FLAG / INCNTR loop for navigation.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School Manual Cheque Refund Entry |
| Primary Program | SPM626 |
| Controller CLP | SPM626CL |
| S No | S181 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM626CL | CLP | Controller -- auth via SGM580; CMD, FLAG, INCNTR |
| SPM626 | RPG OPM | Main manual cheque refund entry |
| SPM626FM | DDS DSPF | Display file |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control |
| MENUPRF | DDS PF | Menu User Profile |

---

## 4. Authentication

| Parameter | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH |
| Minimum Level | 1 |
| Program Name | SPM626 |

---

## 5. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Manual cheque refund entry (outside auto-cheque batch) |
| BR-002 | SGM580 auth: SCH, level 1 |
| BR-003 | CMD navigation: Add, Inquiry, Update modes |
| BR-004 | New SPMCHQ record created on Add |
| BR-005 | Amount validated against student credit balance |
| BR-006 | Audit trail: user ID and date on Add/Update |

---

## 6. User Stories

| Story ID | Title |
|---|---|
| US-001 | Enter a Manual Cheque Refund |
| US-002 | Update or View an Existing Manual Cheque Refund |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
