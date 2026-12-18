# User Stories — STC583 Teacher Adjustment Confirm/Unconfirm Listing

**Module:** STC583  
**Menu Title:** Teacher Adj Conf/Unconf Listing  
**Menu Number:** S398  
**Last Updated:** 2026-12-17  

---

## Epic: Teacher Adjustment Confirm/Unconfirm Listing

> As a **Payroll Administrator**, I need to print a listing of either confirmed or unconfirmed teacher adjustments for a payroll period so that the adjustment status can be reviewed and verified.

---

## User Stories

---

### US-STC583-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Adjustment Confirm/Unconfirm Listing screen,  
**So that** I can initiate the listing for a specific payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: Both fields (PYYMM and STS) are blank on entry.

---

### US-STC583-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify the payroll period for the listing.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value (YYYYMM format).
- AC2: If the value is blank, the system displays an error and does not proceed.
- AC3: If the value has an invalid format, the system displays an error and does not proceed.
- AC4: If the value represents a future month, the system displays an error and does not proceed.

---

### US-STC583-003 — Select Printing Status

**As a** Payroll Administrator,  
**I want to** specify whether I want the Confirmed or Unconfirmed listing,  
**So that** only the relevant adjustment records are included in the report.

**Acceptance Criteria:**
- AC1: Entering `C` selects the Confirmed adjustment listing.
- AC2: Entering `U` selects the Unconfirmed adjustment listing.
- AC3: If the field is blank, the system displays an error and does not proceed.
- AC4: If the value is not `C` or `U`, the system displays an error and does not proceed.

---

### US-STC583-004 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to accept and submit the print job,  
**So that** the Teacher Adjustment listing is generated in the background.

**Acceptance Criteria:**
- AC1: Pressing F7 triggers all validation checks.
- AC2: If all validations pass, STC584 is submitted as background job STC540.
- AC3: The user receives a job-queue notification confirming the submission.
- AC4: After submission, the system returns the user to the menu.

---

### US-STC583-005 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel and return to the menu,  
**So that** I can exit without submitting a job.

**Acceptance Criteria:**
- AC1: Pressing F1 at any point cancels the action and returns to the calling menu.
- AC2: No print job is submitted when F1 is used.

---

## Story Map

| Story | Actor | Screen | Key Action |
|-------|-------|--------|------------|
| US-STC583-001 | Payroll Administrator | SCRN1 | Open screen, authority check |
| US-STC583-002 | Payroll Administrator | SCRN1 | Enter PYYMM |
| US-STC583-003 | Payroll Administrator | SCRN1 | Select status C or U |
| US-STC583-004 | Payroll Administrator | SCRN1 | F7 submit job |
| US-STC583-005 | Payroll Administrator | SCRN1 | F1 return to menu |
