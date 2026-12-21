# Update Budget for Enrolment Enq
## Entity Relationship Diagram (Business View)
> **Module:** Update Budget for Enrolment Enq (SCH523CL / SCH523)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SENBGH, MENUCTL, SCH523FM (display)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Budget Header | SENBGH | Company + Budget name | The SENDET budget master; the user selects one budget from here |
| Menu Control | MENUCTL | Control/option key | Read at initialisation; source of the job-queue value (option 9322) |
| Budget Update Request | (business object; not a staged file) | Company + Budget name | The accepted selection handed to the background job SCH523JQ |

Note: the SENBGH and MENUCTL file definitions are not staged; only the fields referenced
by the staged program are documented. The Budget Update Request is a transient business
object built by the controller (it is not a persistent file in the staged source).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    BUDGET_HEADER ||--o| BUDGET_UPDATE_REQUEST : "selected for update"
    MENU_CONTROL ||--o{ BUDGET_UPDATE_REQUEST : "supplies job queue"

    BUDGET_HEADER {
        string Company
        string BudgetName
        string BudgetDescription
    }
    MENU_CONTROL {
        string OptionNumber
        string JobQueueName
    }
    BUDGET_UPDATE_REQUEST {
        string Company
        string BudgetName
        string JobQueue
        date ScheduledDate
        time ScheduledTime
    }
```

## 3. Entity Definitions

### 3.1 Budget Header (SENBGH)

The SENDET budget master used by the Enrolment Enquiry. The user's company plus the
budget name form the key; the file is paged (roll keys) and looked up (chain) by that
key.

| Field | Type | Business meaning |
|---|---|---|
| Company | Numeric 3 | The company/school the budget belongs to (key part 1; read-only on screen) |
| Budget name | Char 8 | The budget identifier selected by the user (key part 2) |
| Budget description | Char 40 | The description shown on screen for the selected budget |

(File definition not staged; only the fields referenced by the program are documented.
The complete layout is "Unable to determine from source code.")

### 3.2 Menu Control (MENUCTL)

The control/option store. A control record is read at initialisation by the program
(its use is not traceable), and the controller reads option 9322 from the option store
(via MENU16) to obtain the job-queue name.

| Field | Type | Business meaning |
|---|---|---|
| Control/option number | Char/Numeric | The key of a control/option record |
| Value (e.g. job queue name for option 9322) | Char | The stored value; option 9322 holds the job queue for the update job |

(File definition not staged; the option store layout and the exact fields used by
MENU16 are "Unable to determine from source code.")

### 3.3 Budget Update Request (business object)

The accepted selection assembled by the controller and passed to the background program
SCH523JQ. It is transient (built in the controller) and not a persisted file in the
staged source.

| Field | Type | Business meaning |
|---|---|---|
| Company | Char 3 | The company (from the selection) |
| Budget name | Char 8 | The budget to update (from the selection) |
| Job queue | Char 8 | The job queue taken from menu option 9322 |
| Scheduled date | Numeric/Date | The run date; zero means run immediately |
| Scheduled time | Numeric/Time | The run time (used when a future date/time is chosen) |

## 4. Relationship Descriptions

- **BUDGET_HEADER -- BUDGET_UPDATE_REQUEST:** a single budget-header record (for the
  user's company) is selected and becomes the budget-update request; the request carries
  the company and the budget name onward to the background job.
- **MENU_CONTROL -- BUDGET_UPDATE_REQUEST:** the job-queue value (option 9322) read from
  the option store is attached to the request and determines the job queue on which the
  background update runs.
- **BUDGET_UPDATE_REQUEST -> background job:** the request is submitted as a job
  (SCH523JQ) -- scheduled or immediate -- to the job queue. The background program is not
  staged; its data handling is "Unable to determine from source code."

## 5. Key Design Notes

- The module is read-only against both persisted files: SENBGH is only read (paged and
  looked up) and MENUCTL is only read. The only "output" is the transient budget-update
  request handed to the background job.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Budget Update Request is a process/selection object, not a stored entity; it is
  shown to make the controller-to-job hand-off explicit.
- The company dimension comes from the signed-in user (company-lookup program) and
  scopes all budget reads to that company.

## 6. Known Gaps and Migration Notes

- The SENBGH and MENUCTL file definitions are not staged; their full layouts (beyond the
  fields referenced in the program) are "Unable to determine from source code."
- The background program SCH523JQ (which consumes the budget-update request) is not
  staged; the files it reads or updates are "Unable to determine from source code."
- The option-store layout used by MENU16 (option 9322) is not staged; the job-queue
  value is documented behaviourally from the controller.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SCH523CL.CLP, SCH523.RPG, SCH523FM.DSPF |
