# Complete Functional Specification -- Print School GST Discrepancy Check List

**Program:** SPM836 / SPM836CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Print School GST Discrepancy Check List function generates a report identifying school payment transactions where the recorded GST amount does not match the expected GST for a given GST rate code and date range. The report is submitted as a background batch job with optional scheduling.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM836CL] --> B[Display selection screen via SPM836]
    B --> C{User action}
    C -->|Cancel CANCOD=KA| Z[End - no report]
    C -->|Confirm| D[Retrieve batch queue from MENU16 option 8228]
    D --> E{Run Date provided}
    E -->|Scheduled| F[Submit SPM837JQ as CHKGST with scheduled date and time]
    E -->|Immediate| G[Submit SPM837JQ as CHKGST immediately]
    F --> H[Display confirmation via MSGJOBQ]
    G --> H
    H --> Z2[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM836CL | CLP | Entry point; handles screen call and job submission |
| SPM836 | RPG | Selection screen display and parameter collection |
| SPM837JQ | RPG | Batch GST discrepancy check list report |
| MENU16 | RPG | System option retrieval (batch queue name, option 8228) |
| MSGJOBQ | RPG | Job queue confirmation message display |

---

## 4. Parameters and Variables

| Variable | Type | Length | Description |
|---|---|---|---|
| CDE | Decimal | 2,0 | GST rate code to check |
| FRDT | Decimal | 8,0 | From Date (DD/MM/YYYY) |
| TODT | Decimal | 8,0 | To Date (DD/MM/YYYY) |
| XRUNDT | Decimal | 6,0 | Scheduled run date (optional; 0 = immediate) |
| XRUNTM | Decimal | 6,0 | Scheduled run time (optional) |
| RUNQ | Character | 8 | Batch queue name (retrieved from MENU16) |
| CANCOD | Character | 2 | User exit code (KA = cancel) |

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Batch Submission Logic

1. MENU16 is called with option code 8228 to retrieve the target batch queue name.
2. If XRUNDT is non-zero, the job is submitted with a scheduled date and time.
3. If XRUNDT is zero, the job is submitted immediately.
4. Job program: SPM837JQ; job name: CHKGST.
5. SPM837JQ receives: CDEC (GST code), FRDTC (From Date), TODTC (To Date).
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
| SPM837JQ | CHKGST | School GST Discrepancy Check List |
