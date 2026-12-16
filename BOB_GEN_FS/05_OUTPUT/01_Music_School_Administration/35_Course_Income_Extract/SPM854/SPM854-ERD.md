# SPM854 -- Course Income Extract and Download -- ERD

**Module:** S35 | **Primary Program:** SPM854CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Entity Relationship Diagram

```mermaid
erDiagram
    EmployeeMaster ||--o| UserProfile : "matched by"
    SystemOptions ||--|| JobQueueConfig : "provides via MENU16"
    CourseIncomeExtract ||--o{ CourseIncomeRecord : "batched by"
    UserProfile ||--o{ ExtractJobSubmission : "submits"
    ExtractJobSubmission }o--|| CourseIncomeExtract : "generates"

    EmployeeMaster {
        int     EmployeeId
        string  EmailAddress
        string  EmployeeName
    }

    UserProfile {
        string  UserId
        int     UserNumber
    }

    SystemOptions {
        int     OptionCode
        string  OptionValue
        string  Description
    }

    JobQueueConfig {
        string  JobQueueName
        int     OptionCode
    }

    CourseIncomeExtract {
        string  ReportMonth
        date    GeneratedDate
        string  GeneratedByUser
    }

    CourseIncomeRecord {
        string  ReportMonth
        int     SchoolNumber
        string  CourseCode
        decimal IncomeAmount
    }

    ExtractJobSubmission {
        string  JobName
        string  ReportMonth
        date    ScheduledDate
        time    ScheduledTime
        string  SubmittedByUser
    }
```

---

---

## Relationship Notes

| Relationship | Type | Notes |
|---|---|---|
| EmployeeMaster to UserProfile | One-to-One | Email validation links IBM i user to employee record |
| SystemOptions to JobQueueConfig | One-to-One | Option code 8228 provides the job queue name via MENU16 |
| UserProfile to ExtractJobSubmission | One-to-Many | One user may submit multiple extract jobs over time |
| ExtractJobSubmission to CourseIncomeExtract | One-to-One | Each submission produces one extract output |
| CourseIncomeExtract to CourseIncomeRecord | One-to-Many | Each extract contains multiple income records |

---

## Database Design Findings

1. **Batch program SPM855JQ source is not available** -- The actual extraction logic
   and the target data files it writes to (CourseIncomeRecord) are defined in SPM855JQ,
   which is not staged. The entities above are inferred from the submission parameters
   and CL logic only.

2. **No audit log for job submissions** -- The CL does not write any record to a log
   file recording that a job was submitted, by whom, and when. If multiple users submit
   jobs for the same month, there is no way to trace who submitted what.

3. **Email check is not persisted** -- The SGM670 email check is a runtime call with
   no persistent flag. If the employee master is updated between screen load and
   job submission, there is a race condition window.

4. **Job queue sourced from system options** -- The job queue name is not hardcoded;
   it is retrieved from option code 8228 at runtime. This is a good design choice
   that allows queue changes without recompilation.

5. **No extraction idempotency check** -- The CL does not check whether a job for
   the same month is already running or queued. Duplicate submissions would result
   in duplicate extract runs.
