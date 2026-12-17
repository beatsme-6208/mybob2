# Complete Functional Specification -- Print G/L Balance Check List

**Program:** SPM029 / SPM029CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Print G/L Balance Check List function generates a reconciliation report comparing the school payment sub-ledger against the General Ledger balance for a chosen date range. The report is submitted as a background batch job with optional scheduling. Dates use a 6-digit YYMMDD format unique to this function.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM029CL] --> B[Display selection screen via SPM029]
    B --> C{User action}
    C -->|Cancel CANCOD=KA| Z[End - no report]
    C -->|Confirm| D[Retrieve batch queue from MENU16 option 8228]
    D --> E{Run Date provided}
    E -->|Scheduled| F[Submit SPM025JQ as CHKBAL with scheduled date and time]
    E -->|Immediate| G[Submit SPM025JQ as CHKBAL immediately]
    F --> H[Display confirmation via MSGJOBQ]
    G --> H
    H --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM029CL | CLP | Entry point; handles screen call and job submission |
| SPM029 | RPG | Selection screen display and parameter collection |
| SPM025JQ | RPG | Batch G/L balance check list report |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| FRDT | Decimal | 6,0 | From Date (YYMMDD format -- 6 digits) |
| TODT | Decimal | 6,0 | To Date (YYMMDD format -- 6 digits) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional; 0 = immediate) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| RUNQ | Character | 8 | Batch queue name (retrieved from MENU16) |
| CANCOD | Character | 2 | User exit code (KA = cancel) |

**Note:** Unlike most SPM reports which use 8-digit YYYYMMDD dates, this program uses 6-digit YYMMDD dates.

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT is non-zero, the job is submitted with a scheduled date and time.
3. If XRUNDT is zero, the job is submitted immediately.
4. Job program: SPM025JQ; job name: CHKBAL.
5. SPM025JQ receives: FRDTC (From Date 6-digit), TODTC (To Date 6-digit).
6. MSGJOBQ is called to confirm the submission.

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| User cancels at selection screen (CANCOD = KA) | Program ends without submitting |

---

## 8. Related Reports

| Report Program | Job Name | Description |
|---|---|---|
| SPM025JQ | CHKBAL | G/L Balance Check List |
