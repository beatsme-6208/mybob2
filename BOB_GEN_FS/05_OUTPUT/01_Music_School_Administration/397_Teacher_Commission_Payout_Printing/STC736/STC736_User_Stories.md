# User Stories — STC736 Teacher Commission Payout Printing

**Module:** STC736  
**Menu Title:** Teacher Commission Payout Printing  
**Menu Number:** S397  
**Last Updated:** 2026-12-17  

---

## Epic: Teacher Commission Payout Printing

> As a **Payroll Administrator**, I need to print the Teacher Commission Payout Listing for a selected school and payroll period so that payout details are available for review and record-keeping.

---

## User Stories

---

### US-STC736-001 — Access the Print Prompt

**As a** Payroll Administrator,  
**I want to** open the Teacher Commission Payout Printing screen,  
**So that** I can initiate the listing for a specific payroll period and school.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The Payroll Year/Month field is blank on entry.
- AC4: The School/Store field is pre-filled with the user's default school from their profile.

---

### US-STC736-002 — Enter Payroll Year/Month

**As a** Payroll Administrator,  
**I want to** enter a Payroll Year/Month,  
**So that** I can specify the payroll period for the listing.

**Acceptance Criteria:**
- AC1: The field accepts a six-digit year-month value (YYYYMM format).
- AC2: If the value is blank, the system displays an error and does not proceed.
- AC3: If the value is an invalid format, the system displays an error and does not proceed.
- AC4: If the value represents a future month, the system displays an error and does not proceed.

---

### US-STC736-003 — Search for a School

**As a** Payroll Administrator,  
**I want to** use F2 to search for a school code,  
**So that** I can find and select the correct school without manually typing the code.

**Acceptance Criteria:**
- AC1: Pressing F2 opens the school search screen (SGM526).
- AC2: Selecting a school from the search results populates the School/Store field.

---

### US-STC736-004 — Enter School/Store

**As a** Payroll Administrator,  
**I want to** specify a school or store code,  
**So that** the listing is printed for the correct organisational unit.

**Acceptance Criteria:**
- AC1: If the school field is blank, the system displays an error and does not proceed.
- AC2: If the entered school does not exist, the system displays an error and does not proceed.
- AC3: If the user is not authorised for the entered school, the system displays an error and does not proceed.

---

### US-STC736-005 — HR Payroll Completion Check

**As a** Payroll Administrator,  
**I want to** be informed if HR has not yet completed payroll processing for the selected period,  
**So that** I do not print an incomplete listing.

**Acceptance Criteria:**
- AC1: The system checks the Teacher Payroll file for a confirmed payroll record for the selected school and payroll period.
- AC2: If no confirmed record is found, the system blocks submission and displays a "Teacher payroll not processed by HR yet" message.
- AC3: If a confirmed record is found, the system proceeds to submit the print job.

---

### US-STC736-006 — Submit Print Job

**As a** Payroll Administrator,  
**I want to** press F7 to accept and submit the print job,  
**So that** the Teacher Commission Payout Listing is generated in the background.

**Acceptance Criteria:**
- AC1: Pressing F7 triggers all validation checks.
- AC2: If all validations pass, the print program STC737 is submitted as background job STC737JQ.
- AC3: The user receives a job-queue notification confirming the submission.
- AC4: After submission, the system returns the user to the menu.

---

### US-STC736-007 — Return to Menu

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
| US-STC736-001 | Payroll Administrator | SCRN1 | Open screen, authority check |
| US-STC736-002 | Payroll Administrator | SCRN1 | Enter PYYMM |
| US-STC736-003 | Payroll Administrator | SCRN1 | F2 school lookup |
| US-STC736-004 | Payroll Administrator | SCRN1 | Enter School/Store |
| US-STC736-005 | Payroll Administrator | SCRN1 | HR merge completion check |
| US-STC736-006 | Payroll Administrator | SCRN1 | F7 submit job |
| US-STC736-007 | Payroll Administrator | SCRN1 | F1 return to menu |
