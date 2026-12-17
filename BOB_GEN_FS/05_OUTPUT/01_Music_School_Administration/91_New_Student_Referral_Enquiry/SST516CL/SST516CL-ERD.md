# New Student Referral Enquiry
## Entity Relationship Diagram

**Module:** New Student Referral Enquiry
**Primary Program:** SST516CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026

---

## ERD Diagram

```mermaid
erDiagram
    STUDENT_REFERRAL {
        string ReferralNumber PK
        string StudentNumber FK
        string ReferralCode
        string SchoolNumber
        date ReferralDate
        string Status
    }
    REFERRAL_STUDENT_LINK {
        string ReferralCode PK
        string StudentNumber FK
    }
    SCREEN_CONTROL {
        string RecordKey PK
        string SystemName
        string CompanyName
    }

    STUDENT_REFERRAL ||--o| REFERRAL_STUDENT_LINK : "linked via referral code"
    SCREEN_CONTROL ||--o{ STUDENT_REFERRAL : "provides header context"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | Source File | Access | Description |
|---|---|---|---|
| Student Referral | SSTRFR | Read | Referral master records keyed by referral code |
| Referral Student Link | FARSLSP | Read | Links referral codes to student records |
| Screen Control | MENUCTL | Read | Provides system name and company name for the screen header |

---

## Key Relationships

| Relationship | Description |
|---|---|
| Student Referral to Referral Student Link | Referral code links referral record to student |
| Screen Control provides header | System name and company name for screen display |

---

## Critical Findings

| Finding | Detail |
|---|---|
| Output parameters returned | STD#, CLS#, SDATE passed back to caller on selection |
| Page size fixed at 14 | Subfile page size hardcoded to 14 (SCRNSZ = 14) |
| Read-only enquiry | No create, update, or delete |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
