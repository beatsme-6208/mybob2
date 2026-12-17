# SPM199 Business Rules Wiki
## GIRO Refund Enquiry By Customer Reference Number

**Program:** SPM199 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S157  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The GIRO Refund Enquiry By Customer Reference Number (SPM199) is a direct RPG enquiry program that allows users to retrieve GIRO refund records by their customer reference number. The structure is similar to SPM185 (account number enquiry) but keys on the customer reference number field instead of bank account number.

This module is duplicated at S174 and S200 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Business Rules

### BR-001: Customer Reference as Search Key
The user enters a customer reference number. The program reads GIRO refund records keyed by this reference to retrieve all matching refunds.

### BR-002: Enquiry Only
SPM199 is read-only. No GIRO refund records are modified.

### BR-003: No Authentication
Called directly without a CLP; access via IBM i menu authority only.

### BR-004: Customer Reference Uniqueness
A customer reference number may map to one or multiple refund records depending on how the reference is assigned. All matching records are displayed.

### BR-005: Similar Structure to SPM185
SPM199 follows the same subfile enquiry pattern as SPM185 but with a different key field (customer reference vs. bank account number).

### BR-006: Screen Header from MENUCTL
Screen header populated from MENUCTL chain key=1.

---

## 4. Data Files

| File | Role |
|---|---|
| SPM199FM | WORKSTN display file |
| MENUCTL | Screen Header Control |
| SPMRFH | GIRO Refund Header |
| SPMRFW | GIRO Refund Work File |

---

## 5. Process Flow

```
1. SPM199 called directly from menu
2. Chain MENUCTL for screen header
3. User enters customer reference number
4. Read SPMRFH by customer reference key
5. Load matching records into subfile
6. User reviews; exits with F3/F12
```

---

## 6. Error Conditions

| Condition | Handling |
|---|---|
| Reference not found | Error message; re-enter |
| No refund records | Informational message; allow exit |

---

## 7. Integration Points

| File | Purpose | Availability |
|---|---|---|
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMRFW | Work File | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |

---

## 8. Modification History

| Date | Author | Change |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S155 | GIRO Refund Enquiry By Student | Student-level view |
| S156 | GIRO Refund Enquiry By Account# | Account-level view |
| S174 | GIRO Refund Enquiry By CustRef# (dup) | Duplicate menu entry |
| S200 | GIRO Refund Enquiry By CustRef# (dup2) | Second duplicate menu entry |

---

## 10. Source Download Status

None. All source files already staged locally.
