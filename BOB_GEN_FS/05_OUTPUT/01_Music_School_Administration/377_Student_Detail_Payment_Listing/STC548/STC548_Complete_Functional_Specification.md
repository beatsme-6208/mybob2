# Functional Specification — Student Detail Payment Listing (STC548)

**Module:** Student Detail Payment Listing  
**Program Group:** STC548CL → STC548 → SBMJOB (STC540JQ or STC703JQ)  
**Menu Reference:** S No 377 — Group 20, Teacher Payroll & Adjustments  
**Business Area:** School Payroll Administration — Student Payment Reports  
**Document Version:** 1.0 | **Generated:** December 2026  
**AS/400 Files Downloaded:** None | **Prepared By:** Bob (AI-assisted reverse engineering)

---

## 1. Module Overview

**Student Detail Payment Listing** (STC548) is a batch print submission module. Users enter a payroll period (YYYYMM) and optionally a school code on the prompt screen. On acceptance, the CL controller determines the target job queue from the MENU16 options table and submits the appropriate batch job (STC540JQ for all schools, STC703JQ for a specific school) to the queue. A submission confirmation message is displayed.

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Payroll & Adjustments | S No 377 | STC548CL |

---

## 3. User Interface

### Screen STC548 — Student Payment Listing Printing
*(green-screen title: 'Student Payment Listing Printing')*

| Field | Type | Description |
|-------|------|-------------|
| Payroll YYYYMM | Input | 6-digit year/month; mandatory; not future |
| School/Store | Input | 3-digit code; blank = all schools |
| School Name | Display | Resolved from store/location reference |
| Additional Feature | Input | 'X' = request PDF/email delivery (if email on profile) |

**Commands:** Cmd 01 = Return, Cmd 02 = Search Authorised School (SGM526), Cmd 07 = Accept Print

---

## 4. Screen Flow Diagram

```mermaid
flowchart TD
    A([Menu: S No 377]) --> B[STC548CL\nSGM580 SCH/Level 1]
    B -->|Not authorised| Z([Exit])
    B -->|Authorised| C[STC548 Screen\nStudent Payment Listing Printing]
    C -->|Cmd 02| D[SGM526\nAuthorised School Search]
    D -->|Selected| C
    C -->|Cmd 07 Valid\nNo school| E[STC548CL\nGet Job Queue MENU16/8228\nSBMJOB STC540JQ All Schools]
    C -->|Cmd 07 Valid\nWith school| F[STC548CL\nGet Job Queue MENU16/8228\nSBMJOB STC703JQ By School]
    E & F --> G[MSGJOBQ\nDisplay Confirmation]
    G --> H([Exit])
    C -->|Cmd 01| I([Exit])
```

*Diagram placeholder: diagrams\fig2_STC548_ScreenFlow.jpg*

---

## 5. Business Rules Summary

| Rule ID | Description | Impact if Violated |
|---------|-------------|-------------------|
| BR-001 | SGM580 SCH/level 1 authority check | Module exits |
| BR-002 | Payroll YYYYMM must be entered | Error shown |
| BR-003 | YYYYMM must be in valid format | Error shown |
| BR-004 | YYYYMM must not be future month | Error shown |
| BR-005 | School code optional; must exist and be authorised | Error shown |
| BR-006 | Default school pre-populated on entry | Convenience feature |
| BR-007 | Cmd 02 opens authorised school search helper | School selected |
| BR-008 | Additional feature 'X' requests PDF/email | Requires email on user profile |
| BR-009 | Cmd 07 submits STC540JQ or STC703JQ via SBMJOB | Batch job submitted |

---

## 6. Error Messages

| Message | Trigger |
|---------|---------|
| Payroll YYYYMM not allow for future month ! | YYYYMM is future |
| Year/Month must be in YYYYMM format. | Invalid format |
| Payroll YYYYMM must not be blank ! | YYYYMM is zero/blank |
| Please select by 'X' only. | Invalid additional feature value |
| You are not authorised to access this school. | User not authorised for the school |
| All Authorised Schools | Informational — shown when school is blank |
| School/Store not exist, please check ! | Store code not in reference |

---

## 7. External Dependencies

| Program or File | Purpose |
|-----------------|---------|
| SGM580 | Authority check — SCH, level 1 |
| SGM526 | Authorised school search helper |
| SGM527 | School authority validation |
| SGM670 | Email address check for PDF feature |
| SGM525 | Date format validation |
| DAT506 | Date range validation |
| DAT507 / DAT508 | Date conversion |
| MENU16 | Retrieves job queue (option 8228) |
| MSGJOBQ | Job submission confirmation message |
| STC540JQ | Batch print — all schools |
| STC703JQ | Batch print — single school |
| Store/Location Reference (TBLSTR) | School name lookup |
| School User Assignment (SCHUALL1) | User's default school |

---

## 8. Known Gaps

| Area | What Business Needs to Know |
|------|-----------------------------|
| Job queue dependency | MENU16 option 8228 controls the target job queue — misconfiguration misdirects batch jobs. |
| PDF/email requires infrastructure | Feature requires a configured email address and email system. |
| All-schools SCH level 1 access | Any qualifying SCH user can generate all-schools reports. |
| Future-month restriction | Business should confirm this is always the intended behaviour. |

---

*End of Functional Specification — STC548 Student Detail Payment Listing*
