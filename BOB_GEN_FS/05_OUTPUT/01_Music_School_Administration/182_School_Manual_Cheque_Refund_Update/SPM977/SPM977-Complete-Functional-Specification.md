# SPM977 Complete Functional Specification
## School Manual Cheque Refund Update

**Program:** SPM977CL / SPM977  
**Domain:** Refund and Payment Management  
**Module S No:** S182  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The School Manual Cheque Refund Update (SPM977) completes the lifecycle of a manual cheque refund by allowing an authorised school user to record the actual cheque number and issue date. The CL controller authenticates via SGM580 and uses the CMD / FLAG / INCNTR pattern.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | School Manual Cheque Refund Update |
| Primary Program | SPM977 |
| Controller CLP | SPM977CL |
| S No | S182 |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM977CL | CLP | Controller -- auth via SGM580; CMD, FLAG, INCNTR |
| SPM977 | RPG OPM | Main update program |
| SPM977FM | DDS DSPF | Display file |
| SPMCHQ | DDS PF | Cheque Refund Record |
| MENUCTL | DDS PF | Screen Header Control |
| MENUPRF | DDS PF | Menu User Profile |

---

## 4. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Updates SPMCHQ records created by SPM626 with issued cheque details |
| BR-002 | SGM580 auth: SCH, level 1 |
| BR-003 | CMD: Inquiry and Update modes (no Add) |
| BR-004 | Status: 'R' (Requested) -> 'I' (Issued) on confirmation |
| BR-005 | Physical cheque number recorded in SPMCHQ |
| BR-006 | Audit trail: update user ID and date |

---

## 5. User Stories

| Story ID | Title |
|---|---|
| US-001 | Update Manual Cheque Refund with Issued Details |
| US-002 | View a Manual Cheque Refund Record |

---

## 6. Relationship to SPM626

| Module | Function |
|---|---|
| S181 SPM626CL | Creates the initial manual cheque refund request |
| S182 SPM977CL | Updates the record with actual cheque number and issued date (this module) |

---

## 7. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SGM580 | BIBASSRC/SCSRC | Available |
| SPMCHQ | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
| MENUPRF | BIBASSRC/CTLSRC | Available |
