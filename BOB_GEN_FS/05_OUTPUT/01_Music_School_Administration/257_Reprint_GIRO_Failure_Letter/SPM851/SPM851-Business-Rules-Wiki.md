# Business Rules Wiki -- Re-Print GIRO Failure Letter and Create Deposit

**Program:** SPM851 / SPM851CL
**Module:** School Payment Management
**Menu Title:** Re-Print GIRO Failure Letter and Create Deposit

---

## Overview

This function allows authorised school payment staff to re-print the GIRO failure letter for a student and optionally create a deposit record. The user searches for the student and class, then the letter is printed via SST819CL. The process loops to allow multiple re-prints in one session. Access requires authorisation under program name 'SST500'.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- **Note:** The authorisation check passes PRGNM='SST500' (not 'SPM851') -- this is intentional; it validates the user against the SST500 access level, not SPM851.
- Unauthorised users are denied access immediately.

### BR-02: Student and Class Selection
- The user selects a student number (STD#), class number (CLS#), and schedule date (SDATE) on the SPM851 screen.
- These parameters identify the specific GIRO failure event for the re-print.

### BR-03: Loop Print Pattern
- After selecting the student and class, SST819CL is called to print the GIRO failure letter and create the deposit.
- After each print, the program automatically returns to the SPM851 selection screen.
- The loop continues until the user exits (KEY = 'KA').

### BR-04: Exit Without Printing
- If the user exits at the SPM851 screen (KEY = 'KA'), the function ends without printing.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | User authorisation (PRGNM='SST500') |
| SPM851 | Student/class selection screen |
| SST819CL | GIRO failure letter print and deposit creation |
