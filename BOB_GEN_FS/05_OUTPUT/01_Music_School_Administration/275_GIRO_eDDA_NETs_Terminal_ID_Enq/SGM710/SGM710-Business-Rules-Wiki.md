# Business Rules Wiki -- GIRO eDDA NETs Terminal ID Enquiry

**Program:** SGM710
**Module:** School / GIRO Administration
**Menu Title:** GIRO eDDA NETs Terminal ID Enquiry
**Note:** No CLP controller -- called directly as an RPG program.

---

## Overview

This function provides an enquiry into GIRO eDDA NETs terminal ID records. Unlike most functions in this system, SGM710 has no CLP controller -- it is invoked directly as an RPG program from the menu. No authorisation wrapper is applied at the CLP level.

---

## Business Rules

### BR-01: No CLP Controller
- SGM710 is called directly by the menu system without a CLP wrapper.
- No SGM580 authorisation check is performed at the entry point.
- Access is controlled by menu-level authority only.

### BR-02: NETs Terminal ID Enquiry
- SGM710 provides an interactive enquiry screen for GIRO eDDA NETs terminal identifiers.
- Users can search and view NETs terminal ID records linked to GIRO eDDA processing.

### BR-03: Display-Only Function
- This is an enquiry (read-only) function. No updates are made to any records.

---

## Dependencies

| Component | Role |
|---|---|
| SGM710 | Interactive NETs terminal ID enquiry (RPG program, no CLP) |
| SGM710FM | Display file for the enquiry screen |
