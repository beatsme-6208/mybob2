# Process Student Referral Payment
## Entity Relationship Diagram

**Module:** Process Student Referral Payment
**Primary Program:** SST517CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    TEACHER_PAYROLL_DATE {
        decimal CURYM PK "Year Month YYYYMM (6,0)"
        decimal SGMPRD "Payroll Day of Month (2,0)"
    }
    REFERRAL_PAYOUT {
        decimal REFMTH PK "Processing Month YYYYMM (6,0)"
        decimal INNUMB "User Number (5,0)"
    }

    TEACHER_PAYROLL_DATE ||--|| REFERRAL_PAYOUT : "determines processing month"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Teacher Payroll Date | SGMTRD | Year/Month (CURYM) | Payroll cutoff day; determines if processing month is current or next |
| Screen Header | MENUCTL | Record 1 | School name for screen header |

Note: The payout detail entities (student referral records updated, report output) are managed by SST518 which is called by SST517. Full entity analysis of SST518 requires separate source review.

---

## Critical Findings

| Finding | Impact |
|---|---|
| Processing month depends on payroll date table | If SGMTRD not maintained, processing is blocked |
| Year rollover uses +88 arithmetic on YYYYMM | CURYM (202512) + 1 = 202513 which is > 12; +88 gives 202601 |
| All actual payout logic is in SST518 | SST517 is a thin wrapper that only determines the processing month |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
