# Business Rules Wiki -- GIRO Waiting Account Maintenance

**Program:** SPM756 / SPM756CL
**Module:** School Payment Management
**Menu Title:** GIRO Waiting Account Maintenance

---

## Overview

This function provides interactive maintenance of GIRO waiting account records. The GIRO waiting account holds student GIRO applications that are pending bank submission. No authorisation check is performed; access is controlled at the menu level.

---

## Business Rules

### BR-01: No Access Restriction
- This function does not perform a user authorisation check.
- Access is controlled by menu-level authority only.

### BR-02: Waiting Account Parameters
- The CLP initialises five parameters with default values and passes them directly to the interactive maintenance program SPM756.
- YTNUMB (student transaction number): default 0
- YWBNUM (waiting bank number): default 0
- YSRC (source code): default 0
- YFLG (flag): default blank
- YSTS (status): default blank
- These default values allow SPM756 to open in a general browse mode showing all waiting accounts.

### BR-03: Interactive Maintenance
- The maintenance program SPM756 allows authorised staff to view, update, and manage GIRO waiting account records.
- No batch job is submitted; all processing is interactive.

---

## Dependencies

| Component | Role |
|---|---|
| SPM756 | Interactive GIRO waiting account maintenance program |
