# Entity Relationship Diagram -- GIRO Submission Summary Listing

**Program:** SPM920 / SPM920CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    GIRO_BATCH { decimal batch_number PK; date submission_date }
    GIRO_SUMMARY { string summary_ref PK; decimal batch_number FK; decimal total_amount; int record_count }
    WORK_FILE_MEMBER { string member_name PK }

    GIRO_BATCH ||--|| GIRO_SUMMARY : "summarised as"
    WORK_FILE_MEMBER ||--|| GIRO_SUMMARY : "isolates session for"
```

A WRKDBA work file member is allocated per session to prevent concurrent data collision.
