# Business Rules Wiki -- GIRO Termination Form Printing

**Program:** SPM760 / SPM760CL
**Module:** School Payment Management
**Menu Title:** GIRO Termination Form Printing

---

## Overview

This function allows authorised school payment staff to print GIRO termination forms for students. The user selects students from a subfile and forms are printed per selection via SPM761CL. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).

### BR-02: School-Scoped Printing
- The school number (INNBR) from authorisation is passed to SPM760.
- Only GIRO termination records for the user's school are displayed.

### BR-03: Interactive Subfile Selection
- SPM760 displays GIRO termination records in a subfile format.
- For each selected record, SPM761CL is called to print the GIRO termination form.
- No batch job is submitted from the CLP.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SPM760 | Interactive GIRO termination subfile |
| SPM761CL | Prints individual GIRO termination form |
