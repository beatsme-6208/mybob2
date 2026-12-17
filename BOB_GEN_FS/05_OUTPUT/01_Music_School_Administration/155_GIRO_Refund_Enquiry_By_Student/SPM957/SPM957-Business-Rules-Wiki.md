# SPM957 Business Rules Wiki
## GIRO Refund Enquiry By Student

**Program:** SPM957CL / SPM957  
**Domain:** Refund and Payment Management  
**Module S No:** S155  
**Source:** BIBASSRC/MMSRC  

---

## 1. Module Overview

The GIRO Refund Enquiry By Student function (SPM957) allows an authorised school user to query GIRO refund records for a specific student. The CL controller (SPM957CL) authenticates the user via SGM580 and passes routing parameters including REFTXN='G' (GIRO transaction type) and RSTS (refund status filter) before invoking the interactive RPG program.

This module is duplicated as S172 and S198 in the menu structure.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 |
| Program Name Passed | SPM957 |

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| BCH# | 8,0 | Batch number filter (optional) |
| REFTXN | 1A | Transaction type ('G' = GIRO) |
| RSTS | 1A | Refund status filter |
| CANCO2 | 1A | Secondary cancel code |

---

## 4. Business Rules

### BR-001: Student-Based Filtering
The enquiry filters GIRO refund records by student number. The user enters a student number on the initial screen, and the subfile displays all matching GIRO refund records for that student.

### BR-002: GIRO Transaction Type
The parameter REFTXN='G' restricts the enquiry to GIRO-type refund transactions only. Cheque and cash refunds are excluded.

### BR-003: Status Filter
The RSTS parameter applies an optional status filter. If RSTS is set, only records matching that status are displayed. If blank, all GIRO refund records for the student are shown regardless of status.

### BR-004: Batch Number Context
The BCH# parameter provides optional batch-level context. When populated, the enquiry may further limit results to records associated with the specified batch.

### BR-005: Read-Only Enquiry
SPM957 in this entry mode is an enquiry program. No GIRO refund records are created or updated.

### BR-006: SGM580 Authentication Required
The SGM580 check enforces school-level access. Only SCH users with level >= 1 can access the enquiry.

### BR-007: Secondary Cancel Code Visibility
The CANCO2 parameter allows the display to show cancel reason detail for cancelled records.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMRFH | GIRO Refund Header |
| SPMRFW | GIRO Refund Work File |
| MENUCTL | Screen Header Control |
| MENUPRF | Menu User Profile |

---

## 6. Process Flow

```
1. SGM580 authenticates user (SCH, level >= 1)
2. CL passes REFTXN='G', RSTS, BCH#, CANCO2 to SPM957
3. User enters student number on initial screen
4. SPM957 reads SPMRFH for matching GIRO refund records
5. Subfile displayed with matching records
6. User reviews; can roll up/down; exits with F3/F12
```

---

## 7. Error Conditions

| Condition | Handling |
|---|---|
| Student not found | Error message; re-enter student number |
| No GIRO refund records for student | Informational message; allow exit |
| Authentication failure | CL exits without calling SPM957 |

---

## 8. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available (BIBASSRC/SCSRC) |
| SPMRFH | GIRO Refund Header | Available (BIBASSRC/MMSRC) |
| SPMRFW | GIRO Refund Work File | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |
| MENUPRF | User profile | Available (BIBASSRC/CTLSRC) |

---

## 9. Modification History

| Date | Author | Change |
|---|---|---|
| Original | TAYLH | Initial creation |

---

## 10. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S156 | GIRO Refund Enquiry By Account# | Account-level view |
| S157 | GIRO Refund Enquiry By CustRef# | Customer reference view |
| S163 | Refund Request Enquiry (all types) | Broader entry mode of same program |
| S172 | GIRO Refund Enquiry By Student (dup) | Duplicate menu entry |
| S198 | GIRO Refund Enquiry By Student (dup2) | Second duplicate menu entry |

---

## 11. Source Download Status

None. All source files already staged locally.
