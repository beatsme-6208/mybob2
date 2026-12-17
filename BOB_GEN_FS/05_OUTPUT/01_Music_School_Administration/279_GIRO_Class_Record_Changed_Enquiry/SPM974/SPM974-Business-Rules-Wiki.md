# Business Rules Wiki -- GIRO Class Record Changed Enquiry

**Program:** SPM974 / SPM974CL
**Module:** School Payment Management
**Menu Title:** GIRO Class Record Changed Enquiry

---

## Overview

This function provides an enquiry into GIRO class records that have been changed. The interactive program SPM974 is called directly after authorisation, with no parameters passed. Access requires authorisation.

---

## Business Rules

### BR-01: Access Control
- Access is restricted to authorised school users via SGM580 (module: SCH, minimum level 1).
- Unauthorised users are denied access immediately.

### BR-02: No Parameters Passed
- Unlike most SPM programs, SPM974 is called with no parameters from the CLP.
- The program manages its own context internally (school scope, date range, etc.).

### BR-03: Interactive Enquiry
- SPM974 provides an interactive subfile enquiry of GIRO class records that have been changed.
- Users can search and browse changed records.
- No batch job is submitted.

---

## Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation |
| SPM974 | Interactive GIRO class record changed enquiry (no params) |
