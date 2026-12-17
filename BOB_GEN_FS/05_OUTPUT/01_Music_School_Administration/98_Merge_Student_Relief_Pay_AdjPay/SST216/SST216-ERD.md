# Merge Student Relief Pay To AdjPay
## Entity Relationship Diagram

**Module:** Merge Student Relief Pay To AdjPay
**Primary Program:** SST216
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    STUDENT_LEAVE_DETAIL {
        string ApplicationNumber PK
        string StudentNumber FK
        string SchoolNumber FK
        string Status
        number PayrollBatchNumber FK
        date ProcessedDate
    }
    PAYROLL_BATCH_HEADER {
        string BatchNumber PK
        string BatchType
        string Status
        string PayrollMonth
        number CreatedBy
        date CreatedDate
    }
    PAYROLL_DATE {
        string PayrollMonth PK
        number ProcessingDay
    }
    SCHOOL_USER_ALLOCATION {
        string UserNumber PK
        string SchoolNumber
    }
    USER_PROFILE {
        string UserID PK
        string UserNumber
    }

    STUDENT_LEAVE_DETAIL }o--|| PAYROLL_BATCH_HEADER : "merged into"
    PAYROLL_BATCH_HEADER }o--|| PAYROLL_DATE : "for payroll month"
    USER_PROFILE ||--o| SCHOOL_USER_ALLOCATION : "determines school"
    SCHOOL_USER_ALLOCATION ||--o{ STUDENT_LEAVE_DETAIL : "school filter"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Leave Detail L2 | SSTLVDL2 | Read | Records with status 'S' (SH Authorised) eligible for merge |
| Payroll Batch Header | STCPRH | Read | Target batch for merge -- validated type '6', status 'N' |
| Payroll Batch Header L1 | STCPRHL1 | Read | Pre-selects existing batch by PYYMM and user |
| Payroll Date | SGMTRD | Read | Payroll processing day for current month |
| School-User Allocation | SCHUAL / SCHUALL1 | Read | Maps user to school |
| User Profile | MENUPRF | Read | User ID |
| Screen Control | MENUCTL | Read | Screen header |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Leave Detail to Payroll Batch | Authorised leave records are merged into a type '6' adjustment batch |
| Payroll Date controls processing month | SGMTRD determines if current month or next month is the target |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Amendment 07/04/2026 | KPRH key changed: CURYM replaced by PYYMM as lookup field in STCPRHL1 |
| Year rollover logic | If PYYMM month > 12, add 88 (OPM RPG year arithmetic for month increment) |
| Merge via SST217 | SST216 itself does not update SSTLVD or STCPRH records; delegates to SST217 |
| Batch type '6' required | Only Student Leave Relief batches (type '6') can be used |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
