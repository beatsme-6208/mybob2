# STC777 ERD -- Teacher Active Student Count Enquiry

> **Module:** Teacher Active Student Count Enquiry (STC777)
> **Generated:** December 2026

---

## 1. Executive Summary

| Item | Description |
|---|---|
| Number of database files | 3 (2 application + 1 system) |
| Confirmed relationships | 1 |
| Inferred relationships | 1 |
| Major domains | Teacher Master, Teacher Enrolment |

---

## 2. Schema and Table Inventory

| Entity | File Name | Description | Access |
|---|---|---|---|
| Teacher Enrolment Summary | STCENR | Monthly enrolment count records per teacher | Read |
| Teacher Master | STCMST | Teacher profile | Read |
| Menu Control | MENUCTL | System control | Read |

---

## 3. Relationship Catalogue

| Parent Entity | Key | Child Entity | Key | Type | Status |
|---|---|---|---|---|---|
| Teacher Master | Teacher Number | Teacher Enrolment Summary | Teacher Number | One teacher to many monthly enrolment records | Confirmed |
| Teacher Master | Teacher Number | Monthly Detail (STC778) | Teacher Number | One teacher to monthly student detail records | Inferred |

---

## 4. Mermaid ERD Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
    }
    TEACHER_ENROLMENT_SUMMARY {
        decimal TeacherNumber FK
        decimal TeacherType
        decimal YearMonth
        decimal PeakActiveCount
        decimal NonPeakActiveCount
        decimal SatSunActiveCount
    }
    TEACHER_MASTER ||--o{ TEACHER_ENROLMENT_SUMMARY : "has monthly counts for"
```

---

## 5. Database Design Findings

| Issue | Entity | Severity | Evidence | Recommendation |
|---|---|---|---|---|
| STCENR keyed by type+teacher+month | Teacher Enrolment Summary | Info | KLIST: teacher type + teacher number + year/month | Composite key design is appropriate for monthly aggregation |
| No explicit FK constraint | STCENR to STCMST | Warning | Relationship inferred from CHAIN pattern | Add FK constraint on teacher number |

---

*End of STC777-ERD.md*
