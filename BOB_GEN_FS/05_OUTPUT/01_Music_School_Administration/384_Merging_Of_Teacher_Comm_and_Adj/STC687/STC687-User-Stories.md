# User Stories — STC687 Merging Of Teacher Comm and Adjustment

**Program:** STC687  
**Menu S No:** 384  
**Module Title:** Merging Of Teacher Comm and Adjustment  
**Last Updated:** 2026-12-17

---

## Epic

As an **HRD Payroll Administrator**, I need to merge teacher commission and adjustment records into a consolidated payroll file for a specified payment month, so that the payroll batch can be finalised and submitted for processing.

---

## User Stories

### US-687-001 — Access Control: HRD User Verification

**As an** HRD Payroll Administrator,  
**I want** the system to verify that I am an authorised HRD user before showing me the merge screen,  
**So that** only designated HRD personnel can initiate the payroll merge process.

**Acceptance Criteria:**
- AC1: When a non-HRD user opens the program, the system displays a warning screen stating "You must be a HRD user to access the program!" and shows only the option to press F1 to quit.
- AC2: When an HRD user opens the program, the system proceeds to call the Teacher Pay Status Enquiry (STC854) before showing the merge screen.
- AC3: School-level authority is verified first; if the user does not have the required level, the program exits without displaying any screen.

---

### US-687-002 — Pre-Step: Review Teacher Pay Status Before Merging

**As an** HRD Payroll Administrator,  
**I want** to review the teacher pay status overview before confirming the merge,  
**So that** I can verify that payroll has been properly processed before initiating the merge.

**Acceptance Criteria:**
- AC1: The system automatically presents the Teacher Pay Status Enquiry screen (STC854) before the merge prompt screen.
- AC2: If I press Cancel/Return from the Teacher Pay Status screen, the entire merge process is aborted.
- AC3: After reviewing the pay status, the system presents the Teacher Referral Commission view (STC857).
- AC4: If I press Cancel/Return from the Referral Commission screen, the entire merge process is aborted.

---

### US-687-003 — Enter Payment Year/Month

**As an** HRD Payroll Administrator,  
**I want** to enter or confirm the Payment Year/Month for which the merge should be performed,  
**So that** only the correct payroll period is merged.

**Acceptance Criteria:**
- AC1: The merge screen (SCRN2 "Merging Of Tchr Comm+Adj (Incl Licensee)") displays a Payment Yr/Mth field pre-filled with the current system Yr/Mth.
- AC2: If I leave the field blank (zero), the system shows "Payment Yr/Mth must not be blank!" and returns to the screen.
- AC3: If I enter an invalid calendar date, the system shows "Year/Month not in correct format!" and returns to the screen.
- AC4: I can press Cmd 01 (F1) at any time to cancel and return without performing a merge.

---

### US-687-004 — Payroll Readiness Validation

**As an** HRD Payroll Administrator,  
**I want** the system to confirm that all necessary payroll components are ready before the merge proceeds,  
**So that** an incomplete or unapproved payroll cannot be accidentally merged.

**Acceptance Criteria:**
- AC1: If no Teacher Payroll Header records exist for the entered Yr/Mth, the system shows "Payment Yr/Mth has no records, please check!" and blocks the merge.
- AC2: If no payroll header batch has status Approved, the system shows "Records have either been merged or not been approved!" and blocks the merge.
- AC3: If YMS teacher payroll records (STCLPR) do not exist for the Yr/Mth, the system shows "YMS Teacher Payroll not process yet, please check! -STCLPR" and blocks the merge.
- AC4: If Licensee payroll records (SFLPRD) do not exist for the Yr/Mth, the system shows "Licensee Payroll not process yet, please check w EDUCATION!" and blocks the merge.
- AC5: If outstanding adjustment records (class number = 0) remain in STCLPR, the system shows "Payroll Processing is over, please check!" and blocks the merge.
- AC6: If the Yr/Mth has already been processed (status 'C' in STCLPR), the system shows "Payroll YM already processed. Not allow to process again." and blocks the merge.

---

### US-687-005 — Approve-Day Window Enforcement

**As an** HRD Payroll Administrator,  
**I want** the system to enforce the teacher commission approval window,  
**So that** the merge can only be executed within the permitted time frame each month.

**Acceptance Criteria:**
- AC1: The system retrieves the Payroll Processing Date (PDAY) from the SGM Transaction Date table for the current month; if not found, the system shows "Tchr Payroll Processing Date not found, check with EDU!" and blocks the merge.
- AC2: If the current day is not yet past the Payroll Processing Date, the system shows "Teacher commission pay for this month not process yet." and blocks the merge.
- AC3: The system retrieves the approval window (number of days) from the OPTIONS table (key 8439); if zero, the system shows the configuration error message and blocks the merge.
- AC4: If the calculated approve-due-day is on or after the 27th, the system shows a configuration error and blocks the merge.
- AC5: If the current day has not yet passed the approve-due-day, the system shows "Not allow to merge. This month approve due day is {day}." and blocks the merge.

---

### US-687-006 — Submit Merge Batch Job

**As an** HRD Payroll Administrator,  
**I want** to confirm the merge by pressing Cmd 07 (Accept), and have the system submit the merge job to the batch queue,  
**So that** the payroll merge runs in the background without occupying my terminal.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 submits the batch merge job (STC553JQ) to the job queue configured in system option 8228.
- AC2: The job is submitted under the name STC553 with the payment Yr/Mth as a parameter.
- AC3: After submission, the system displays the job queue confirmation message via MSGJOBQ.
- AC4: After the message is acknowledged, the system returns to the calling menu.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC687CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[Call STC854 Pay Status Enquiry]
    C -- Cancel KA --> Z
    C -- OK --> D[Call STC857 Referral Commission View]
    D -- Cancel KA --> Z
    D -- OK --> E{HRD User Check}
    E -- Not HRD --> F[SCRN1 Warning Screen\nPress F1 to quit]
    F --> Z
    E -- Is HRD --> G[SCRN2 Merge Confirmation Screen\nPayment Yr/Mth entry]
    G -- F1 Cancel --> Z
    G -- F7 Accept --> H{Validations:\nBlank Yr/Mth?\nDate format?\nSTCLPR status C?}
    H -- Fail --> G
    H -- Pass --> I{PDAY & Approve-Day\nWindow Checks}
    I -- Fail --> G
    I -- Pass --> J{STCPRHL1 Approved?\nSTCLPR exists?\nSFLPRD exists?\nSTCLPR adj=0?}
    J -- Fail --> G
    J -- Pass --> K[Submit STC553JQ to Batch Queue]
    K --> L[MSGJOBQ — Display submission message]
    L --> Z
```
