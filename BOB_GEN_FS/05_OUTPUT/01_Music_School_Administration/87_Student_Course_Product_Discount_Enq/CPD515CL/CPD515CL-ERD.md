# Student Course Product Discount Enquiry
## Entity Relationship Diagram

**Module:** Student Course Product Discount Enquiry
**Primary Program:** CPD515CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    CPD_HEADER {
        decimal CPDNUM PK "CPD Number (8,0)"
        char CPDCRS "Course Code (8A)"
        decimal STUDN "Student Number (8,0)"
    }
    CPD_DETAIL {
        decimal CPDNUM PK "CPD Number (8,0)"
        decimal DTLSEQ PK "Detail Sequence (3,0)"
        decimal DISCAMT "Discount Amount (9,2)"
    }
    INVOICE_MASTER {
        decimal INVNUM PK "Invoice Number (8,0)"
        decimal CPDNUM "CPD Number (8,0)"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }

    CPD_HEADER ||--o{ CPD_DETAIL : "has details"
    CPD_HEADER }o--|| INVOICE_MASTER : "linked invoice"
    CPD_DETAIL }o--|| COURSE_UNIT_MASTER : "course unit"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| CPD Header | CPDHDRL2 | - | CPD header records; logical 2 |
| CPD Detail | CPDDTL | - | CPD detail records |
| CPD Detail J1 | CPDDTLJ1 | - | Alternate logical for CPD detail |
| Invoice Master | INVMST | Invoice Number | Invoice reference |
| Course Unit Logical | SGMCCUL1 | Course Short Name | Course lookup |
| Course Unit Master | SGMCCU | Course Unit | Course unit details |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Read-only enquiry | No data modification |
| Group profile retrieved | May affect data filtering (needs full source analysis) |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
