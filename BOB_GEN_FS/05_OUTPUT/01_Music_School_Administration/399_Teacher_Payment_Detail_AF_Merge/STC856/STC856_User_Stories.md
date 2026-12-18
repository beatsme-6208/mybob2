# User Stories — STC856 Teacher Payment Detail AF Merge

**Module:** STC856  
**Menu Title:** Teacher Payment Detail A/F Merge  
**Menu Number:** S399  
**Last Updated:** 2026-12-17  

---

## Epic: Teacher Payment Detail Listing Print Prompt

> As a **Payroll Administrator**, I need to initiate the Teacher Payment Details (STCTCL) print job for a payroll period so that the payment detail listing is available for review.

---

## User Stories

---

### US-STC856-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Payment Details print prompt,  
**So that** I can initiate the listing for a specific payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The Payroll Year/Month field is blank on entry.

---

### US-STC856-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify which period's payment details are printed.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value (YYYYMM format).
- AC2: If the value represents a future month, the system displays an error and does not proceed.
- AC3: If the value is not a future month, the system proceeds to submit the print job.

---

### US-STC856-003 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to accept and submit the print job,  
**So that** the Teacher Payment Details listing is generated in the background.

**Acceptance Criteria:**
- AC1: Pressing F7 applies the future-month validation.
- AC2: If validation passes, STC562JQ is submitted as a background batch job.
- AC3: The user receives a job-queue notification confirming the submission.
- AC4: After submission, the system returns the user to the menu.

---

### US-STC856-004 — Return to Menu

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
| US-STC856-001 | Payroll Administrator | SCRN1 | Open screen, authority check |
| US-STC856-002 | Payroll Administrator | SCRN1 | Enter PYYMM |
| US-STC856-003 | Payroll Administrator | SCRN1 | F7 submit job |
| US-STC856-004 | Payroll Administrator | SCRN1 | F1 return to menu |
