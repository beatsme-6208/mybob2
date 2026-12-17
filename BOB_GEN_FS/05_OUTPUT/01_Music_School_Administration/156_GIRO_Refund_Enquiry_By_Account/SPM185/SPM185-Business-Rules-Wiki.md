# SPM185 Business Rules Wiki
## GIRO Refund Enquiry By Account Number

**Program:** SPM185 (direct RPG, no CLP)  
**Domain:** Refund and Payment Management  
**Module S No:** S156  
**Source:** BIBASSRC/MMSRC  
**Created:** 01/09/2020 by TAYLH  

---

## 1. Module Overview

The GIRO Refund Enquiry By Account Number (SPM185) is a direct RPG program (no CLP) that allows users to query GIRO refund records by bank account number. The enquiry uses SPMRFQL2, a logical view on the GIRO refund data keyed by account number, to retrieve matching records.

This module is duplicated as S173 and S199 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | None (no CLP, no SGM580) |
| Access Control | IBM i menu authority |

---

## 3. Source Facts

| Item | Value |
|---|---|
| Created | 01/09/2020 by TAYLH |
| Files | SPM185FM (WORKSTN), MENUCTL, SPMRFH, SPMRFW, SPMRFQL2 |
| Key file | SPMRFQL2 (logical keyed by account number) |

---

## 4. Business Rules

### BR-001: Account Number as Primary Key
The user enters a bank account number as the search key. The program reads SPMRFQL2 (a logical view on the GIRO refund data) keyed by account number to retrieve all matching refund records.

### BR-002: Enquiry Only
SPM185 is read-only. No GIRO refund records are created, modified, or deleted.

### BR-003: No Authentication
The program is called directly without a CLP or SGM580 check. Access is controlled by IBM i menu authority.

### BR-004: Account Number Matching
SPMRFQL2 provides a keyed view of GIRO refund records ordered by bank account number. The enquiry uses SETLL / READ pattern to locate records matching the entered account number.

### BR-005: Work File Support
SPMRFW (GIRO Refund Work File) is opened as a secondary reference file, potentially used to cross-reference work-in-progress refund records against the submitted records in SPMRFH.

### BR-006: Screen Header from MENUCTL
The screen header is populated from MENUCTL (chain key=1) for school name and date.

### BR-007: Multiple Records Per Account
A bank account number may be associated with multiple GIRO refund records (e.g., multiple students using the same GIRO account). The subfile displays all matching records.

---

## 5. Data Files

| File | Role |
|---|---|
| SPM185FM | WORKSTN display file |
| MENUCTL | Screen Header Control |
| SPMRFH | GIRO Refund Header |
| SPMRFW | GIRO Refund Work File |
| SPMRFQL2 | Logical view on GIRO refund data, keyed by account# |

---

## 6. Process Flow

```
1. User invokes SPM185 directly from menu
2. SPM185 opens MENUCTL, SPMRFH, SPMRFW, SPMRFQL2
3. User enters bank account number
4. SETLL on SPMRFQL2 to position by account number
5. READ loop loads matching records into subfile
6. User reviews; rolls up/down; exits
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| Account number not found | Display message; re-enter |
| No refund records for account | Message; allow exit |
| Invalid account number format | Validation error; cursor returned to field |

---

## 8. Integration Points

| File | Purpose | Availability |
|---|---|---|
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMRFW | GIRO Refund Work File | Available (BIBASSRC/MMSRC) |
| SPMRFQL2 | Logical by account# | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| 01/09/2020 | TAYLH | Initial creation |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S155 | GIRO Refund Enquiry By Student | Student-level view |
| S157 | GIRO Refund Enquiry By CustRef# | Customer reference view |
| S173 | GIRO Refund Enquiry By Account# (dup) | Duplicate menu entry |
| S199 | GIRO Refund Enquiry By Account# (dup2) | Second duplicate menu entry |

---

## 11. Source Download Status

None. All source files already staged locally.
