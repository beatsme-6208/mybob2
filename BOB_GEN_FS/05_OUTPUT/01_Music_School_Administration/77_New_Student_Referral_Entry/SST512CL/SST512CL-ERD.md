# New Student Referral Entry
## Entity Relationship Diagram

**Module:** New Student Referral Entry
**Primary Program:** SST512CL
**Generated:** December 2026

---

## Entity Diagram

```mermaid
erDiagram
    STUDENT_NAME_XREF {
        decimal STUDN PK "Student Number (8,0)"
        char SSNAME "Student Name (40A)"
    }
    STUDENT_MOVEMENT {
        decimal STUDN PK "Student Number (8,0)"
        decimal CLSNUM PK "Class Number (8,0)"
        decimal SSMCSD PK "Start Date YYYYMMDD (8,0)"
        decimal SSMCED "End Date YYYYMMDD (8,0)"
        decimal SMTCDT "Registration Date (8,0)"
    }
    CLASS_MASTER {
        decimal CLSNUM PK "Class Number (8,0)"
        decimal SCMSTR "School Number (3,0)"
        decimal SCMUNM "Course Unit Number (6,0)"
    }
    REFERRAL_COMMISSION {
        char SGRCNM PK "Course Name (8A)"
        decimal SGRSTR PK "School Number (3,0)"
        char SGRSTS "Status (1A) - A=Active"
        decimal SGRSDT "Start Date (8,0)"
        decimal SGREDT "End Date (8,0)"
    }
    STUDENT_REFERRAL {
        decimal STUDN PK "Student Number (8,0)"
        char SSRPFL "Referral Status (1A) - P=Processed"
    }
    COURSE_UNIT_MASTER {
        decimal SGUNUM PK "Course Unit Number (6,0)"
        char SGUSNM "Course Short Name (8A)"
    }
    COURSE_CODE_CONTROL {
        char SGCSNM PK "Course Short Name (8A)"
        char SGCDSC "Course Description (40A)"
    }
    STORE_REFERENCE {
        decimal STRNUM PK "Store Number (3,0)"
        char STRNAM "Store Name (40A)"
    }
    SYSTEM_OPTIONS {
        decimal OPTNUM PK "Option Number (5,0)"
        decimal CTLQNV "Option Value (10,3)"
    }

    STUDENT_NAME_XREF ||--o{ STUDENT_MOVEMENT : "has movements"
    STUDENT_MOVEMENT }o--|| CLASS_MASTER : "in class"
    CLASS_MASTER }o--|| STORE_REFERENCE : "school"
    CLASS_MASTER }o--|| COURSE_UNIT_MASTER : "course unit"
    COURSE_UNIT_MASTER }o--|| COURSE_CODE_CONTROL : "course"
    REFERRAL_COMMISSION }o--|| COURSE_CODE_CONTROL : "linked course"
    STUDENT_NAME_XREF ||--o| STUDENT_REFERRAL : "referral record"
```

**Diagram Placeholder:**
![ERD](diagrams/fig_erd.jpg)

---

## Entity Descriptions

| Entity | File | Key | Notes |
|---|---|---|---|
| Student Name Cross-Reference | SSTMSX | Student Number | Validates student exists; gets name |
| Student Movement | SSTMTM | Student + Class + Date | Must exist for the referral class and date |
| Student Movement (logical L4) | SSTMTML4 | Student Number | Checks for other active classes |
| Class Master (logical) | SGMCLM | Class Number | Validates class is active |
| Referral Commission | SGMCRF | Course + School | Validates course is in referral scheme |
| Student Referral | SSTRFR | Student Number | Checks existing referral status |
| Course Unit Master | SGMCCU | Course Unit | Gets course code from class |
| Course Code Control | SGMCCT | Course Code | Course name and details |
| Store Reference | TBLSTR | Store Number | School name for display |
| System Options | OPTIONS | Option Number | 8294=referral amount; 8295=termination day window |
| System Date | INVDAT | Record 1 | Current date source |
| Screen Header | MENUCTL | Record 1 | School name for screen header |

---

## Critical Findings

| Finding | Impact |
|---|---|
| Referral scheme start date hardcoded as 01/04/2010 | No referrals possible for earlier registrations |
| Referral amount from option 8294 controls access | If option not configured, program bypasses entry |
| New student check uses option 8295 day window | Terminated students within window are still considered "new" |
| SGM527 school authority check added 21/02/2012 | Pre-2012 entries may lack the school authority validation |

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
