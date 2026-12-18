# ERD — Student Detail Payment Listing (STC548)

**Module:** Student Detail Payment Listing | **Document Version:** 1.0 | **Generated:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    PRINT_PROMPT {
        int     PayrollYYYYMM
        int     SchoolStoreCode FK
        char    AdditionalFeatureFlag
    }

    SCHOOL_STORE_REF {
        int     StoreCode PK
        string  StoreName
    }

    SCHOOL_USER_ASSIGNMENT {
        int     UserNumber FK
        int     StoreNumber FK
        char    IsDefault
    }

    BATCH_JOB_QUEUE_OPTIONS {
        int     OptionCode PK
        string  JobQueueName
    }

    PRINT_PROMPT     }o--|| SCHOOL_STORE_REF        : "for school"
    PRINT_PROMPT     }o--|| BATCH_JOB_QUEUE_OPTIONS : "submitted to job queue"
```

*Diagram placeholder: diagrams\fig1_STC548_ERD.jpg*

---

## Entity Descriptions

### Print Prompt
Not a persistent entity — represents the user's screen input (payroll YYYYMM, school code, PDF flag). These parameters are passed to the batch job on submission.

### School/Store Reference (TBLSTR)
Validates the entered school code and provides the school name for display.

### School User Assignment
Used to pre-populate the user's default school on the prompt screen.

### Batch Job Queue Options (via MENU16)
Option 8228 provides the name of the job queue to which the batch job will be submitted.

### Batch Jobs (STC540JQ / STC703JQ)
Not persistent entities — these are the actual batch print programs called by SBMJOB. They produce the Student Detail Payment Listing based on the parameters passed.

---

*End of ERD — STC548 Student Detail Payment Listing*
