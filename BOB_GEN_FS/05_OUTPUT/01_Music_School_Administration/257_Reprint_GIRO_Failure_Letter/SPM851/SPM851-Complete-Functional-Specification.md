# Complete Functional Specification -- Re-Print GIRO Failure Letter and Create Deposit

**Program:** SPM851 / SPM851CL
**Module:** School Payment Management
**Version:** 1.0
**Date:** December 2026

---

## 1. Purpose

This function re-prints the GIRO failure letter for a student and optionally creates a deposit record. It uses a loop pattern so multiple re-prints can be processed in one session.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[User invokes SPM851CL] --> B[SGM580 auth check PRGNM=SST500]
    B --> C{Authorised}
    C -->|No| Z[End - access denied]
    C -->|Yes| D[Display student and class selection via SPM851]
    D --> E{User action}
    E -->|KA Exit| Z2[End]
    E -->|Select| F[Call SST819CL with STD# CLS# SDATE INNBR]
    F --> D
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SPM851CL | CLP | Entry point; auth, loop, calls SST819CL |
| SGM580 | RPG | Authorisation check (PRGNM='SST500') |
| SPM851 | RPG | Student/class/date selection screen |
| SST819CL | CLP | GIRO failure letter print and deposit creation |

---

## 4. Parameters

| Variable | Description |
|---|---|
| INNBR | School number (from authorisation) |
| STD# | Student number (from SPM851) |
| CLS# | Class number (from SPM851) |
| SDATE | Schedule date (from SPM851) |
| KEY | KA = exit |

---

## 5. Authorisation Note

- PRGNM passed to SGM580 is 'SST500' (not 'SPM851') -- intentional design.
