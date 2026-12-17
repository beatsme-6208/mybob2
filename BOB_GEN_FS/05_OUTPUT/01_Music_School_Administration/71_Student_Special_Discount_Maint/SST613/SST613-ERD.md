# Student Special Discount Maintenance
## Entity Relationship Diagram

**Module:** Student Special Discount Maintenance
**Primary Program:** SST613CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal SSTSNO PK "Student Number (8,0)"
        char SSTNAM "Student Name (40A)"
        char SSTCTZ "Citizenship Code (1A)"
    }
    STUDENT_DISCOUNT_HEADER {
        decimal SSDSNO PK "Student Number (8,0)"
        decimal SSDCHC PK "Discount Code (2,0)"
        char SSDFLG "Status Flag (1A)"
    }
    STUDENT_DISCOUNT_DETAIL {
        decimal SSDSNO PK "Student Number (8,0)"
        decimal SSDCHC PK "Discount Code (2,0)"
        decimal SSDSEQ PK "Sequence Number (3,0)"
        decimal SSDSDT "Start Date (8,0)"
        decimal SSDEDT "End Date (8,0)"
        decimal SSDTNO "Teacher/Staff Number (8,0)"
        decimal SSDAMT "Discount Amount (9,2)"
    }
    STUDENT_DISCOUNT_EXTENSION {
        decimal SSXSNO PK "Student Number (8,0)"
        decimal SSXCHC PK "Discount Code (2,0)"
        decimal SSXSEQ PK "Sequence Number (3,0)"
        char SSXCTZ "Citizenship Code (1A)"
        char SSXICN "IC/Passport Number (4A)"
        decimal SSXDOB "Date of Birth (8,0)"
    }
    DISCOUNT_MASTER_HEADER {
        decimal SDSCDE PK "Discount Code (2,0)"
        char SDSDSC "Description (40A)"
    }
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBSTS "Membership Status (1A)"
    }
    STUDENT_MASTER ||--o{ STUDENT_DISCOUNT_HEADER : "has discounts"
    STUDENT_DISCOUNT_HEADER ||--o{ STUDENT_DISCOUNT_DETAIL : "has detail records"
    STUDENT_DISCOUNT_DETAIL ||--o| STUDENT_DISCOUNT_EXTENSION : "has child details"
    DISCOUNT_MASTER_HEADER ||--o{ STUDENT_DISCOUNT_HEADER : "defines discount type"
    GLOBAL_MEMBERSHIP ||--o{ STUDENT_MASTER : "linked by member number"
```

**Diagram Placeholder:**
![ERD - Student Special Discount Maintenance](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Master | SSTMST | Student Number | Updated (locked) during discount maintenance |
| Student Discount Header | SSTDSH | Student# + Discount Code | One header per student-discount code pair |
| Student Discount Detail | SSTDSD | Student# + Discount Code + Seq# | One row per discount period; includes amount (from Jul 2012) |
| Student Discount Extension | SSTDSX | Student# + Discount Code + Seq# | Child discount details: citizenship, IC, DOB (from Sep 2009) |
| Discount Master Header | SGMDSH | Discount Code | Reference data for discount descriptions |
| Discount Master Detail | SGMDSD | Discount Code + Level | Discount bands and rates |
| Global Membership | ECMMBR | Member Number | Checked for inactive status before allow add |
| Course Unit | SGMCCU | Course Unit Number | Supplementary validation for certain discount codes |
| Screen Header Control | MENUCTL | Record 1 | School name and footer |
| Store Reference | TBLSTR | Store Number | Store name for display |
| System Options | OPTIONS | Option Code | Option 8299 = max discount amount |

---

## Critical Findings

| Finding | Impact |
|---|---|
| SSTDSX extension file added 2009 | Only populated for certain discount codes (code 09); not all records have extension data |
| SSDAMT added Jul 2012 | Older records may have zero discount amount |
| Code 08 (ITE) blocked May 2022 | Validation rejects this code at entry; existing records unaffected |
| Multiple child discounts allowed from Sep 2023 | Previously, only one child discount per student was permitted |
| ECMMBR inactive check added Jul 2022 | New records blocked for manually inactive memberships |

---

## AS/400 Files Downloaded This Session
**None.** All source files were already staged locally.
