# Student Master Change Name
## Entity Relationship Diagram

**Module:** Student Master Change Name
**Primary Program:** SST554CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_MASTER {
        decimal STUDN PK "Student Number (8,0)"
        char SSFNAM "First Name (20A)"
        char SSLNAM "Last Name (20A)"
        char SSONAM "Other Name (20A)"
        decimal SSMSCD "Created Date YYYYMMDD (8,0)"
        decimal SSMSCM "Created By User Number (5,0)"
    }
    STUDENT_NAME_XREF {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Full Name (40A)"
    }
    MEMBER_CROSS_REF {
        char WIDSRC PK "Source Type (1A) - C=Customer"
        decimal WIDREF PK "Reference Number (9,0)"
        decimal CIDNUM "Member Number (9,0)"
    }
    GLOBAL_MEMBERSHIP {
        decimal CIDNUM PK "Member Number (9,0)"
        char EMBFNM "First Name (20A)"
        char EMBMNM "Middle Name (20A)"
        char EMBLNM "Last Name (20A)"
        char EMBNAM "Full Name (40A)"
    }
    MEMBER_LOCK {
        decimal ELKNUM PK "Member Number (9,0)"
        char ELKTID "Terminal ID (10A)"
        char ELKPGM "Program ID (10A)"
        decimal ELKDAT "Lock Date (8,0)"
        decimal ELKUID "Locked By User (5,0)"
    }
    STUDENT_LOCK {
        decimal SLCKNU PK "Student Number (8,0)"
        char SLCKTM "Terminal ID (10A)"
        decimal SLCKSQ "Lock Sequence (8,0)"
        char SLCKPG "Program ID (10A)"
    }
    SYSTEM_OPTIONS {
        decimal OPTNUM PK "Option Number (5,0)"
        decimal CTLQNV "Option Value (10,3)"
    }

    STUDENT_MASTER ||--|| STUDENT_NAME_XREF : "name cross-reference"
    STUDENT_MASTER ||--|| MEMBER_CROSS_REF : "linked via source C"
    MEMBER_CROSS_REF ||--|| GLOBAL_MEMBERSHIP : "member profile"
    GLOBAL_MEMBERSHIP ||--o| MEMBER_LOCK : "concurrent access lock"
    STUDENT_MASTER ||--o| STUDENT_LOCK : "concurrent access lock"
    SYSTEM_OPTIONS ||--o{ STUDENT_LOCK : "sequence number gen"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Master | SSTMST | Student Number | Updated with new first/last/other name |
| Student Name Cross-Reference | SSTMSX | Student Number | Updated with new full name |
| Member Cross-Reference | MKTCIDL1 | Source type 'C' + Student Number | Gets member (global) number |
| Member Cross-Reference (physical) | MKTCID | Member Number | Counts profiles to check for single profile |
| Global Membership | ECMMBR | Member Number | Updated with new first/middle/last/full name |
| Member Lock | ECMLCK | Member Number | Prevents concurrent access; deleted on exit/save |
| Student Lock | SSTLCK | Student Number | Record lock; uses sequence from option 8241 |
| System Options | OPTIONS | Option Number | 8241 = lock sequence generator |
| Screen Header | MENUCTL | Record 1 | School name for screen header |

---

## Critical Findings

| Finding | Impact |
|---|---|
| ECMMLG change logging is commented out | No change history written; audit gap |
| Strict same-day, same-creator restriction | Cannot correct names after end of day without alternative |
| ECM605CL called after every name change | Full profile synchronisation on each change |
| SSTLCK uses a numeric sequence from option 8241 | Lock sequence must be maintained; corruption possible if option 8241 missing |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
