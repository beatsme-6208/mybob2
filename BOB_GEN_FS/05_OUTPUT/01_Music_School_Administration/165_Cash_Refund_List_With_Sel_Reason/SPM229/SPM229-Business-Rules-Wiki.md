# SPM229 Business Rules Wiki
## Cash Refund List With Selected Reason

**Program:** SPM229CL / SPM229  
**Domain:** Refund and Payment Management  
**Module S No:** S165  
**Source:** BIBASSRC/MMSRC  
**Created:** 30/03/2022 by TAYLH  

---

## 1. Module Overview

The Cash Refund List With Selected Reason (SPM229) generates a filtered batch report of cash refund records based on a selected school and reason code. The report allows management to review cash refunds grouped by refund reason for analysis and audit purposes.

---

## 2. Authentication and Access Control

| Item | Value |
|---|---|
| Auth Program | SGM580 |
| User Group | SCH (School) |
| Minimum Access Level | 1 (standard) |

---

## 3. CL Controller Parameters

| Parameter | Type | Description |
|---|---|---|
| MBR1 | 8A | Work file member name |
| MSCH | 1A | School filter (school code) |
| MRSN | 1A | Reason filter (refund reason code) |

---

## 4. Business Rules

### BR-001: Reason-Based Filtering
The report is filtered by a specific refund reason code (MRSN). Only cash refund records with the matching reason are included.

### BR-002: School Filtering
The MSCH parameter restricts the report to a specific school. If MSCH is blank, all schools may be included (depends on implementation).

### BR-003: Work File Member
MBR1 provides the work file member name, following the standard MBRGET pattern for per-session isolation.

### BR-004: Batch Report Generation
SPM229 produces a printed or spool-file report rather than an interactive display. The report is submitted to a job queue or printed directly.

### BR-005: SGM580 Authentication
Access requires school-level authentication via SGM580 (SCH, level 1).

### BR-006: Created 30/03/2022 by TAYLH
This is a relatively recent program, added to the refund reporting suite in March 2022.

---

## 5. Data Files

| File | Role |
|---|---|
| SPMCSH | Cash Refund Record |
| MENUCTL | Screen Header Control |

---

## 6. Process Flow

```
1. SGM580 authenticates user
2. CL obtains MBR1 work file member
3. CL calls SPM229 with MSCH and MRSN filters
4. SPM229 reads SPMCSH filtered by school and reason
5. Report generated to spool file or printer
6. Return to menu
```

---

## 7. Integration Points

| Program / File | Purpose | Availability |
|---|---|---|
| SGM580 | Authentication | Available (BIBASSRC/SCSRC) |
| SPMCSH | Cash Refund Record | Available (BIBASSRC/MMSRC) |
| MENUCTL | Screen header | Available (BIBASSRC/CTLSRC) |

---

## 8. Modification History

| Date | Author | Change |
|---|---|---|
| 30/03/2022 | TAYLH | Initial creation |

---

## 9. Related Modules

| S No | Module | Relationship |
|---|---|---|
| S164 | Cash Refund Enquiry | Interactive view of same data |
| S166 | Download School Cash Refund Detail | Export version |

---

## 10. Source Download Status

None. All source files already staged locally.
