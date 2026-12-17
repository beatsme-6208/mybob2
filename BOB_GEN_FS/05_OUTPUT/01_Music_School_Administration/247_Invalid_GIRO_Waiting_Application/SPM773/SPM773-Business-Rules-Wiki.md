# Business Rules Wiki -- Invalid GIRO Waiting Application

**Program:** SPM773 / SPM773CL
**Module:** School Payment Management
**Menu Title:** Invalid GIRO Waiting Application
**Written:** 27 May 2004

---

## Overview

This function provides an enquiry into invalid GIRO waiting applications — GIRO forms that have been rejected or flagged as invalid during bank processing. The CLP initialises default parameters and passes them to the interactive enquiry program SPM773. No authorisation check is performed.

---

## Business Rules

### BR-01: No Access Restriction
- This function does not perform a user authorisation check.
- Access is controlled by menu-level authority only.

### BR-02: Default Parameter Initialisation
- The CLP initialises three parameters with specific default values before calling SPM773.
- YTNUMB (transaction number): default 99999999, which causes SPM773 to show all invalid records rather than a specific one.
- YTTYPE (transaction type): default '1', which scopes the enquiry to a specific category of GIRO record.
- YWBNUM (waiting bank number): default 0.
- These defaults ensure the enquiry opens in a full-list browse mode.

### BR-03: Interactive Enquiry
- SPM773 displays invalid GIRO waiting application records for review.
- No batch job is submitted; all processing is interactive.

---

## Dependencies

| Component | Role |
|---|---|
| SPM773 | Interactive invalid GIRO waiting application enquiry program |
