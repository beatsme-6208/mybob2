# User Stories — STC871 Merge Fixed Pay Incentive To Adj

**Module:** STC871  
**Menu Title:** Merge Fixed Pay Incentive To Adj  
**Menu Number:** S400  
**Last Updated:** 2026-12-17  

---

## Epic: Merge Teacher Fixed-Pay Incentives into Payroll Adjustment Batch

> As a **Payroll Administrator**, I need to merge fixed-pay teacher incentive records into an existing or newly created adjustment batch so that the incentives are included in the payroll adjustment processing for the current period.

---

## User Stories

---

### US-STC871-001 — Access the Merge Screen

**As a** Payroll Administrator,  
**I want to** open the Merge Teacher Incentive To Pay Adjustment screen,  
**So that** I can initiate the incentive merge for the current payroll period.

**Acceptance Criteria:**
- AC1: The system verifies the user holds application-level authority before displaying the screen.
- AC2: Users without authority are redirected to the menu without accessing the screen.
- AC3: The system automatically retrieves the current active payroll period from the system master (SGMTRD) using the Payroll Day (PDAY).
- AC4: If the system master record is not found, an error is displayed and the screen cannot be used.

---

### US-STC871-002 — Enter Adjustment Batch Number

**As a** Payroll Administrator,  
**I want to** enter an Adjustment Batch Number,  
**So that** the incentive records are merged into the correct batch.

**Acceptance Criteria:**
- AC1: If the batch number field is blank, the system displays an error and does not proceed.
- AC2: If the batch number does not exist in the payroll header, the system displays an error.
- AC3: If the batch status is not New, the system displays an error.
- AC4: If the batch type is not an incentive adjustment type (type `4`), the system displays an error.
- AC5: If the batch belongs to a different payroll period, the system displays an error.
- AC6: If the user is not authorised for the batch's school, the system displays an error.

---

### US-STC871-003 — Search for an Existing Batch

**As a** Payroll Administrator,  
**I want to** use F3 to search for an existing adjustment batch,  
**So that** I can find the correct batch without manually typing the number.

**Acceptance Criteria:**
- AC1: Pressing F3 opens the batch search screen (STC544).
- AC2: Selecting a batch from search results populates the Adjustment Batch # field on SCRN1.

---

### US-STC871-004 — Create a New Adjustment Batch

**As a** Payroll Administrator,  
**I want to** use F9 to create a new incentive adjustment batch,  
**So that** I have a target batch ready for the merge when none exists.

**Acceptance Criteria:**
- AC1: Pressing F9 opens STC543 to create a new adjustment batch of type `4`.
- AC2: After batch creation, a pop-up (SCRN2) displays the newly created batch number.
- AC3: The new batch number is automatically populated in the Adjustment Batch # field on SCRN1.

---

### US-STC871-005 — Enter Incentive Item Month

**As a** Payroll Administrator,  
**I want to** enter the Incentive Item Month,  
**So that** only incentive records for the specified month are merged.

**Acceptance Criteria:**
- AC1: If the Incentive Item Month field is blank, the system displays an error and does not proceed.
- AC2: If the Incentive Item Month is not a valid YYYYMM format, the system displays an error and does not proceed.

---

### US-STC871-006 — Execute Merge

**As a** Payroll Administrator,  
**I want to** press F7 to accept and execute the merge,  
**So that** the teacher incentive records are merged into the adjustment batch for further payroll processing.

**Acceptance Criteria:**
- AC1: Pressing F7 triggers all validation checks in sequence.
- AC2: If all validations pass, STC872 is called to perform the merge.
- AC3: STC872 receives the Installation Number, current PYYMM, Incentive Item Month, and Batch Number as parameters.
- AC4: After the merge, the system returns the user to the menu.

---

### US-STC871-007 — Return to Menu

**As a** Payroll Administrator,  
**I want to** press F1 to cancel and return to the menu,  
**So that** I can exit without performing a merge.

**Acceptance Criteria:**
- AC1: Pressing F1 at any point cancels the action and returns to the calling menu.
- AC2: No merge is performed when F1 is used.

---

## Story Map

| Story | Actor | Screen | Key Action |
|-------|-------|--------|------------|
| US-STC871-001 | Payroll Administrator | SCRN1 | Open screen, authority check, SGMTRD lookup |
| US-STC871-002 | Payroll Administrator | SCRN1 | Enter and validate PBTH# |
| US-STC871-003 | Payroll Administrator | SCRN1 | F3 batch search (STC544) |
| US-STC871-004 | Payroll Administrator | SCRN1/SCRN2 | F9 create batch (STC543) |
| US-STC871-005 | Payroll Administrator | SCRN1 | Enter and validate ITMYM |
| US-STC871-006 | Payroll Administrator | SCRN1 | F7 execute merge (STC872) |
| US-STC871-007 | Payroll Administrator | SCRN1 | F1 return to menu |
