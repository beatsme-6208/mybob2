# Complete Functional Specification -- Update GIRO Payment (IDEAL)

**Program:** SPM913 / SPM913CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Update GIRO Payment (IDEAL) function updates GIRO payment records with IDEAL bank processing results for a specific batch. The school number, batch details and dates are submitted to a background CLP for processing.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM913CL] --> B[SGM580 authorisation check]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display selection screen via SPM913]
    D --> E{User action}
    E -->|KA Cancel| Z2[End]
    E -->|Confirm| F[Retrieve batch queue from MENU16 option 8228]
    F --> G{Run schedule entered}
    G -->|Scheduled| H[Submit SPM933CL at scheduled time]
    G -->|Immediate| I[Submit SPM933CL immediately]
    H --> J[MSGJOBQ confirmation]
    I --> J
    J --> Z3[End]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM913CL | CLP | Entry point; auth, screen, batch submission |
| SGM580 | RPG | User authorisation |
| SPM913 | RPG | Selection screen (SDATE, VDATE, BTCH#, schedule) |
| SPM933CL | CLP | Batch GIRO payment update (called as job) |
| MENU16 | RPG | Batch queue (option 8228) |
| MSGJOBQ | RPG | Job queue confirmation |

---

## 4. Parameters

| Variable | Description |
|---|---|
| SDATE / SDATEC | Submission date (8-digit) |
| VDATE / VDATEC | Value date (8-digit) |
| BTCH# / BTCH#C | GIRO batch number (5-digit) |
| INNBR / INNBRC | School number (from authorisation) |
| XRUNDT / XRUNTM | Optional schedule date/time |
| KEY1 | KA = cancel |

---

## 5. Authorisation

- SGM580 | Module: SCH | Minimum level: 1
