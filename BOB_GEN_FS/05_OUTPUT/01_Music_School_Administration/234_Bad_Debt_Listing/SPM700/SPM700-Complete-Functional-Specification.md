# Complete Functional Specification -- Write-Off Bad Debt Listing

**Program:** SPM700 / SPM700CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Write-Off Bad Debt Listing function allows authorised school payment staff to generate a printed report of all student accounts written off as bad debts during a chosen date range. The report is produced as a batch job, with the option to schedule it for a later time.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM700CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display selection screen via SPM700]
    D --> E{User action}
    E -->|F1 Return| Z2[End - no report]
    E -->|F7 Accept Print| F[Retrieve batch queue from MENU16 option 8228]
    F --> G{Run Date and Time entered}
    G -->|Scheduled| H[Submit SPM699JQ at scheduled date and time]
    G -->|Immediate| I[Submit SPM699JQ immediately]
    H --> J[Display job queue confirmation via MSGJOBQ]
    I --> J
    J --> Z3[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM700CL | CLP | Entry point; handles authorisation, screen call, and job submission |
| SGM580 | RPG | User authorisation validation |
| SPM700 | RPG | Selection screen display and date/time parameter collection |
| SPM699JQ | RPG | Batch report generation (bad debt listing) |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| FRDT | Decimal | 8,0 | From Date (write-off period start) |
| TODT | Decimal | 8,0 | To Date (write-off period end) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| INNBR | Decimal | 5,0 | School number (from authorisation) |
| USRLVL | Decimal | 1,0 | User access level (from authorisation) |
| CANCOD | Character | 2 | Authorisation result code (OK = authorised) |
| JOBQ | Character | 10 | Batch queue name (retrieved from MENU16) |
| KEY1 | Character | 2 | User exit key (KA = cancel) |

---

## 5. Screen Specification

**Screen ID:** SCRN1 (SPM700FM)
**Title:** Write-Off Bad Debt Listing Printing

| Row | Col | Field / Label | Description |
|---|---|---|---|
| 1 | 3 | SPM700 | Program identifier |
| 1 | 70 | Date | System date (display only) |
| 2 | 18 | Write-Off Bad Debt Listing Printing | Screen title |
| 7 | 16 | Date From | From Date input (DD/MM/YYYY) |
| 7 | 47 | To | To Date input (DD/MM/YYYY) |
| 11 | 38 | Run at Date | Scheduled run date (DD/MM/YYYY, optional) |
| 12 | 38 | Run at Time | Scheduled run time (HH:MM:SS, optional) |
| 22 | 2 | Cmd 01 = Return | Cancel key hint |
| 22 | 59 | Cmd 07 = Accept Print | Confirm key hint |

---

## 6. Authorisation

- Entry program: SGM580
- Module type: SCH (School)
- Minimum access level: 1
- If CANCOD returns other than 'OK', the program ends immediately.

---

## 7. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT and XRUNTM are both non-zero, the job is submitted with a scheduled date and time.
3. If either is zero, the job is submitted immediately.
4. Job name and program for submission: SPM699JQ.
5. MSGJOBQ is called to confirm the submission.

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| User not authorised (CANCOD not OK) | Program ends immediately |
| User presses F1 (KEY1 = KA) | Program ends without submitting |

---

## 9. Related Reports

| Report Program | Description |
|---|---|
| SPM699JQ | Write-Off Bad Debt Listing (batch) |
