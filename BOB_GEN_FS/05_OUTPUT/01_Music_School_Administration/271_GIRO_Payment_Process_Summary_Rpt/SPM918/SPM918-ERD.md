# Entity Relationship Diagram -- GIRO Payment Process Summary Report

**Program:** SPM918 / SPM918CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; date submission_date }
    GIRO_PROCESS_SUMMARY { string summary_ref PK; decimal batch_number FK; int success_count; int rejection_count }
    WORK_FILE_MEMBER { string member_name PK }

    GIRO_BATCH ||--|| GIRO_PROCESS_SUMMARY : "summarised as"
    WORK_FILE_MEMBER ||--|| GIRO_PROCESS_SUMMARY : "isolates session for"
```

A WRKDBA work file member (and WRKDBAL1 logical file member) are allocated per session for concurrent user safety.
