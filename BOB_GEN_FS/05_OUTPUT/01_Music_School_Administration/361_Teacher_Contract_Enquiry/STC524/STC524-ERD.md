# ERD — Teacher Contract Enquiry (STC524)

**Module:** Teacher Contract Enquiry  
**Program Group:** STC524CL → STC524  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Entity Relationship Diagram

```mermaid
erDiagram
    TEACHER_MASTER {
        int     TeacherNumber PK
        string  FirstName
        string  LastName
        string  OtherName
    }

    TEACHER_CONTRACT {
        int     TeacherNumber PK,FK
        char    ContractType  PK
        date    ContractStartDate PK
        date    ContractEndDate
        int     CreatedByUserID
        date    CreatedDate
        int     CreatedTime
        int     UpdatedByUserID
        date    UpdatedDate
        int     UpdatedTime
    }

    CONTRACT_TYPE_REF {
        char    TypeCode PK
        string  TypeDescription
    }

    USER_MASTER {
        int     UserID PK
        string  UserName
    }

    TEACHER_MASTER      ||--o{ TEACHER_CONTRACT  : "holds contracts"
    TEACHER_CONTRACT    }o--|| CONTRACT_TYPE_REF : "categorised by"
    TEACHER_CONTRACT    }o--|| USER_MASTER        : "created by"
    TEACHER_CONTRACT    }o--|| USER_MASTER        : "updated by"
```

*Diagram placeholder: diagrams\fig1_STC524_ERD.jpg*

---

## Entity Descriptions

### Teacher Master
YMS internal teacher master. Provides the teacher's full name (assembled from first/last/other name). Referenced in both the list and detail views.

### Teacher Contract
Core data entity. Each record represents one contract term for a teacher. The composite key is teacher number, contract type, and start date. Stores the end date and a full audit trail (created-by/updated-by IDs and timestamps).

### Contract Type Reference
Code table (STNCNT) that maps contract type codes to their full descriptions. Used in the detail view to show the human-readable contract type name.

### User Master
System user master. Maps user IDs to display names. Referenced twice per contract record — for the creating user and for the last-updating user.

---

## Relationship Notes

- One teacher may have zero or many contract records (representing successive contract terms or different contract types).
- Each contract record is associated with exactly one contract type code.
- Contract status (Active/Inactive) is derived at runtime by comparing the contract end date to the current date; it is not stored in the entity.
- The User Master is referenced twice per contract record for the audit trail.

---

*End of ERD — STC524 Teacher Contract Enquiry*
