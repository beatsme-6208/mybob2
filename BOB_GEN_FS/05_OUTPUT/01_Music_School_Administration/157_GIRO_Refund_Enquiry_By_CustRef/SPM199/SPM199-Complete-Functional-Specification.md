# SPM199 Complete Functional Specification
## GIRO Refund Enquiry By Customer Reference Number

**Program:** SPM199 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S157  
**Source Library:** BIBASSRC/MMSRC  
**Document Version:** 1.0  
**Standard:** Business View v2  

---

## 1. Executive Summary

The GIRO Refund Enquiry By Customer Reference Number (SPM199) is a direct RPG enquiry program allowing users to retrieve GIRO refund records by customer reference number. The program is called without a CLP or authentication check and uses a subfile display pattern similar to SPM185. This module is duplicated at S174 and S200.

---

## 2. Module Identity

| Attribute | Value |
|---|---|
| Menu Entry Name | GIRO Refund Enquiry By Customer Reference Number |
| Primary Program | SPM199 |
| Controller CLP | None (direct call) |
| S No | S157 |
| Duplicated At | S174 (first dup), S200 (second dup) |
| Domain | Refund and Payment Management |
| Source Library | BIBASSRC/MMSRC |
| Is Duplicate | No (this is the primary) |

---

## 3. Source Files Inventory

| File | Type | Description |
|---|---|---|
| SPM199 | RPG OPM | Main enquiry -- reads SPMRFH by customer reference# |
| SPM199FM | DDS DSPF | Display file (WORKSTN) |
| SPMRFH | DDS PF | GIRO Refund Header |
| SPMRFW | DDS PF | GIRO Refund Work File |
| MENUCTL | DDS PF | Screen Header Control (CTLSRC) |

---

## 4. Authentication and Security

No authentication. Called directly from menu. Access via IBM i object authority.

---

## 5. User Interface

User enters a customer reference number; the subfile displays all matching GIRO refund records with student number, amount, date, and status.

### Available Commands

| Key | Action |
|---|---|
| Enter | Submit search |
| Roll Up/Down | Scroll results |
| F3/F12 | Exit |

---

## 6. Process Flow

```
Entry: User selects "GIRO Refund Enquiry By Customer Reference Number"
  |
  v
SPM199 called directly
Chain MENUCTL key=1
User enters customer reference number
  |
  v
Read SPMRFH by customer reference key
  |-- No match --> Message; re-enter or exit
  |-- Found --> Display subfile
  |
  v
User reviews; exits with F3/F12
```

---

## 7. Business Rules

| Rule ID | Description |
|---|---|
| BR-001 | Customer reference number is the search key |
| BR-002 | Read-only enquiry |
| BR-003 | No authentication; controlled by IBM i menu authority |
| BR-004 | Multiple refund records may share one customer reference |
| BR-005 | Same subfile pattern as SPM185 (account# enquiry) |
| BR-006 | Screen header from MENUCTL (chain key=1) |

---

## 8. Business Rules / User Stories Matrix

| Story ID | Title |
|---|---|
| US-001 | Search GIRO Refunds by Customer Reference |
| US-002 | Navigate Results |
| US-003 | Exit |

---

## 9. Error Handling

| Condition | Response |
|---|---|
| Reference not found | Message; re-enter |
| No refund records | Message; allow exit |

---

## 10. Appendix A: Dependency Matrix

| Program / File | Location | Status |
|---|---|---|
| SPMRFH | BIBASSRC/MMSRC | Available |
| SPMRFW | BIBASSRC/MMSRC | Available |
| MENUCTL | BIBASSRC/CTLSRC | Available |
