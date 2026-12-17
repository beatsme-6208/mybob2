# Update Customer Profile Name Only
## Entity Relationship Diagram

**Module:** Update Customer Profile Name Only
**Primary Program:** ECM714CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBFNM "First Name (20A)"
        char EMBMNM "Middle Name (20A)"
        char EMBLNM "Last Name (20A)"
        char EMBNAM "Full Name (40A)"
        char EMBCTZ "Citizenship Code (1A)"
    }
    GLOBAL_MEMBERSHIP_EXTENSION {
        decimal CIDNUM PK "Member Number (9,0)"
        char YCJMKT "YCJ Marketing Flag (1A)"
    }
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSLNAM "Last Name (20A)"
        char SSONAM "Other Name (20A)"
    }
    STUDENT_NAME_XREF {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Full Name (40A)"
    }
    ACCOUNT_RECORD {
        decimal CUSTNO PK "Customer Number (9,0)"
        char CUSTNAME "Customer Name (40A)"
    }
    MEMBER_CROSS_REF {
        decimal CIDNUM PK "Member Number (9,0)"
        char CIDSRC "Source Type (1A)"
    }
    AUDIT_LOG {
        decimal CIDNUM PK "Member Number (9,0)"
        decimal EMLCDT "Change Date (8,0)"
        char EMLMOD "Record Type (1A)"
    }
    SESSION_WORK_MCM {
        char MBRNM PK "Session Member (8A)"
    }
    SESSION_WORK_MCD {
        char MBRNM PK "Session Member (8A)"
    }

    GLOBAL_MEMBERSHIP ||--|| STUDENT_MASTER : "linked by member number"
    GLOBAL_MEMBERSHIP ||--|| STUDENT_NAME_XREF : "linked via student master"
    GLOBAL_MEMBERSHIP ||--|| ACCOUNT_RECORD : "customer account"
    GLOBAL_MEMBERSHIP ||--|| MEMBER_CROSS_REF : "cross-reference"
    GLOBAL_MEMBERSHIP ||--o{ AUDIT_LOG : "change log"
    GLOBAL_MEMBERSHIP ||--o| GLOBAL_MEMBERSHIP_EXTENSION : "extension record"
    GLOBAL_MEMBERSHIP ||--o{ SESSION_WORK_MCM : "staged for eshop"
    MEMBER_CROSS_REF ||--o{ SESSION_WORK_MCD : "staged for eshop"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Global Membership | ECMMBR | Member Number | Primary name fields updated |
| Global Membership Extension | ECMMBX | Member Number | YCJ marketing flag read (not updated) |
| Membership Migration | ECMMGT | Member Number | If record exists, maintenance blocked |
| Member Lock | ECMLCK | Member Number | Concurrent access lock |
| Audit Log | ECMMLG | Member Number | Write on name change |
| Account Record | ARCUST | Customer Number | Name field updated |
| Customer Info | CUSINF | Customer Number | Name field updated |
| Member Cross-Reference | MKTCID | Member Number | Updated |
| Member Relationship | MKTCIR | - | Updated |
| Student Master | SSTMST | Student Number | Name fields updated |
| Student Name Xref | SSTMSX | Student Number | Full name updated |
| Teacher Master | STCMST | Teacher Number | Name fields updated |
| Cancel Record | SXMCAN | - | Updated |
| Session Work MCM | WRKMCM | Session member | Staged ECMMBR data for e-shop |
| Session Work MCD | WRKMCD | Session member | Staged MKTCID data for e-shop |

---

## Critical Findings

| Finding | Impact |
|---|---|
| No SGM580 authentication | Open to any terminal user |
| Name change updates 9 files | Partial update on failure leaves inconsistent state |
| MQ messaging only for citizenship 1/2/3 | Citizenship 5 excluded from e-shop sync |
| SYSEMP/SYSEMX update removed 21/04/2026 | Employee records no longer updated on name change |
| ECMMGT blocks maintenance | Members in migration state cannot have names updated |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
