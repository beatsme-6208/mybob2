# STC567 ERD -- Teacher Teaching Hours Enquiry

> **Module:** STC567 | **S No:** 354 | **December 2026**

---

## Mermaid ERD

```mermaid
erDiagram
    TEACHER_MASTER {
        decimal TeacherNumber PK
        varchar TeacherName
    }
    TEACHER_HOURS {
        decimal TeacherNumber FK
        decimal YearMonth
        decimal PeakHours
        decimal NonPeakHours
        decimal SatSunHours
    }
    TEACHER_LEAVE_APPLICATION {
        decimal TeacherNumber FK
        decimal YearMonth
        decimal LAHours
    }
    TEACHER_MASTER ||--o{ TEACHER_HOURS : "has teaching hours for"
    TEACHER_MASTER ||--o{ TEACHER_LEAVE_APPLICATION : "has licensee leave for"
```

---

## Table Inventory

| Entity | File Name | Access |
|---|---|---|
| Teacher Hours | STCHRS | Read -- monthly teaching hours by teacher |
| Teacher Master | STCMST | Read -- teacher profile |
| Teacher Leave Application | STCLAP | Read -- licensee leave hours |
| Licensee Hours | SFLTHR L1 | Read -- licensee teaching hour records |
| Menu Control | MENUCTL | Read -- system date |

---

## Findings

| Issue | Severity | Recommendation |
|---|---|---|
| SFLTHR L1 is a logical file | Info | Confirm physical base file for licensee hours |
| No FK constraints between STCHRS and STCMST | Warning | Add FK during modernisation |

---

*End of STC567-ERD.md*
