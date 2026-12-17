# Complete Functional Specification -- GIRO eDDA NETs Terminal ID Enquiry

**Program:** SGM710 | **Module:** School / GIRO Administration | **Version:** 1.0

---

## 1. Purpose

The GIRO eDDA NETs Terminal ID Enquiry function provides a read-only view of NETs terminal identifiers associated with GIRO eDDA processing. It is called directly without a CLP controller.

---

## 2. Functional Flow

```mermaid
flowchart TD
    A[Menu calls SGM710 directly] --> B[Display NETs terminal ID enquiry screen]
    B --> Z[End on user exit]
```

---

## 3. Programs and Components

| Program | Type | Role |
|---|---|---|
| SGM710 | RPG | Interactive NETs terminal ID enquiry (no CLP wrapper) |
| SGM710FM | DSPF | Display file for enquiry screen |

---

## 4. Authorisation

- No CLP wrapper. No SGM580 check.
- Access controlled by menu-level authority only.

---

## 5. Processing

- SGM710 is an enquiry-only program. No data is updated.
- Users can search and view GIRO eDDA NETs terminal ID records.
