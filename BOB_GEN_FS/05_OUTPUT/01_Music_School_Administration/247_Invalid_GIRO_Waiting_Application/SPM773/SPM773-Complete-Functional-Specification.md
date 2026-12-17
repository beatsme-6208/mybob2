# Complete Functional Specification -- Invalid GIRO Waiting Application

**Program:** SPM773 / SPM773CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

The Invalid GIRO Waiting Application function provides an interactive enquiry into GIRO waiting account records that have been rejected or flagged as invalid. The CLP initialises default parameters to open the enquiry in full-list browse mode.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM773CL] --> B[Initialise default parameters]
    B --> C[Launch interactive enquiry via SPM773]
    C --> Z[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM773CL | CLP | Entry point; initialises default parameters and launches enquiry |
| SPM773 | RPG | Interactive invalid GIRO waiting application enquiry |

---

## 4. Parameters and Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| YTNUMB | Decimal 8 | 99999999 | Transaction number (default opens full-list mode) |
| YTTYPE | Character 1 | '1' | Transaction type filter |
| YWBNUM | Decimal 8,0 | 0 | Waiting bank number |

The default value of 99999999 for YTNUMB causes SPM773 to display all invalid GIRO waiting records rather than a single specific transaction.

---

## 5. Authorisation

- No SGM580 authorisation check is performed.
- Access is controlled by menu-level authority only.

---

## 6. Processing

- Control passes entirely to SPM773 with the default parameter values.
- SPM773 displays invalid GIRO waiting application records for review.
- No batch job is submitted; all operations are synchronous and interactive.
