# Complete Functional Specification -- GIRO Payment Rejection Update

**Program:** SPM906 / SPM906CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The GIRO Payment Rejection Update function processes GIRO payment rejections received from the bank for a specific batch. After the user selects the batch details, a background job updates all rejection records for that submission.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM906CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display selection screen via SPM906]
    D --> E{User action}
    E -->|KA Cancel| Z2[End]
    E -->|Confirm| F[Retrieve batch queue from MENU16 option 8228]
    F --> G{Run schedule entered}
    G -->|Scheduled| H[Submit SPM912JQ at scheduled time]
    G -->|Immediate| I[Submit SPM912JQ immediately]
    H --> J[MSGJOBQ confirmation]
    I --> J
    J --> Z3[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM906CL | CLP | Entry point; auth, screen call, batch submission |
| SGM580 | RPG | User authorisation |
| SPM906 | RPG | Selection screen (SDATE, VDATE, BTCH#, schedule) |
| SPM912JQ | RPG | Batch GIRO rejection update |
| MENU16 | RPG | Batch queue (option 8228) |
| MSGJOBQ | RPG | Job queue confirmation |

---

## 4. Parameters

| Variable | Description |
|---|---|
| SDATE / SDATEC | Submission date (8-digit) |
| VDATE / VDATEC | Value date (8-digit) |
| BTCH# / BTCH#C | GIRO batch number (5-digit) |
| XRUNDT / XRUNTM | Optional schedule date/time |
| KEY1 | KA = cancel |

---

## 5. Authorisation

- SGM580 | Module: SCH | Minimum level: 1
