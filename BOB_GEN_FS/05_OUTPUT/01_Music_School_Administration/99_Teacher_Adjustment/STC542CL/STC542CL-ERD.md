# Teacher Adjustment
## Entity Relationship Diagram

**Module:** Teacher Adjustment
**Primary Program:** STC542CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    PAYROLL_BATCH_HEADER {
        string BatchNumber PK
        string BatchType
        string Status
        string PayrollMonth
        string SchoolNumber FK
        number CreatedBy FK
        date CreatedDate
        date ApprovedDate
        number ApprovedBy FK
        date ProcessedDate
    }
    PAYROLL_BATCH_DETAIL {
        string BatchNumber PK
        number Sequence PK
        number TeacherNumber FK
        number Amount
        string AdjustmentCode
    }
    SCHOOL_USER {
        string UserNumber PK
        string UserName
        string SchoolNumber FK
    }
    SCHOOL_ACCESS_LEVEL {
        string ProgramName PK
        number CreateLevel
        number SupervisorLevel
    }
    STORE_REFERENCE {
        string StoreNumber PK
        string StoreName
    }
    PAYROLL_DATE {
        string PayrollMonth PK
        number ProcessingDay
    }

    PAYROLL_BATCH_HEADER ||--o{ PAYROLL_BATCH_DETAIL : "contains"
    PAYROLL_BATCH_HEADER }o--|| STORE_REFERENCE : "for school"
    PAYROLL_BATCH_HEADER }o--|| PAYROLL_DATE : "in payroll period"
    SCHOOL_USER ||--o{ PAYROLL_BATCH_HEADER : "creates"
    SCHOOL_ACCESS_LEVEL ||--o{ PAYROLL_BATCH_HEADER : "controls access"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Payroll Batch Header | STCPRH | Read | Adjustment batch record; type, status, month, school |
| Payroll Batch Detail | STCPRD | Read | Individual adjustment entries within a batch |
| School User | SCHUSR | Read | User name resolution |
| School-User Allocation | SCHUALL1 | Read | User default school mapping |
| School Access Level | SCHPAL | Read | Program access level control for 'STC542' |
| Store Reference | TBLSTR | Read | School name resolution |
| Field Description | TBLFLD | Read | Batch status description |
| Teacher Payroll Date | SGMTRD | Read | Payroll processing day |
| Screen Control | MENUCTL | Read | Screen header |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Batch Header to Batch Detail | Each batch contains one or more adjustment entries |
| School Access Level controls approval | SCHPAL determines who can create vs approve a batch |
| Payroll Date controls processing month | SGMTRD determines if next or current month is used |

---

## Critical Findings

| Finding | Detail |
|---|---|
| 7 adjustment batch types | Types 1-7 each with different amendment/approval rules |
| EDU school 150 uses STC861 | Different detail view/amend program for head office school |
| Batch amendment restriction | Only type '2' (Adjustment) allows detail amendment |
| Access level two-tier | Create level (SCHPCL) and supervisor level (SCHPSL) in SCHPAL |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
