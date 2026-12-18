# User Stories — STC800 Teacher ML/PL/SP Leave Class Pay Listing

**Program:** STC800  
**Menu S No:** 388  
**Module Title:** Teacher ML/PL/SP Leave Class Pay Listing  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to generate the Teacher ML/PL/SP Leave Class Pay Listing for a specified payroll month, either immediately or at a scheduled time, so that the leave-class pay data is captured and distributed.

---

## User Stories

### US-800-001 — Access Control

**As a** School Payroll Administrator,  
**I want** school-level authority enforced before the print prompt,  
**So that** only authorised users can generate this listing.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without displaying any screen.

---

### US-800-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** to enter the payroll year/month for the report,  
**So that** I generate the listing for the correct payroll period.

**Acceptance Criteria:**
- AC1: Blank (zero) Payroll YYYYMM triggers "Payroll YYYYMM cannot be blank!" and returns to screen.
- AC2: Invalid format triggers "Year/Month must be in YYYYMM format." and returns.
- AC3: Future month triggers "Payroll YYYYMM not allow for future month!" and returns.

---

### US-800-003 — Optional Scheduled Run

**As a** School Payroll Administrator,  
**I want** the option to schedule the report to run at a future date and time,  
**So that** I can queue it for off-peak hours without waiting at my terminal.

**Acceptance Criteria:**
- AC1: If both Run at Date and Run at Time are left blank, the job runs immediately upon submission.
- AC2: If Run at Date is provided but Run at Time is not, the system shows "Run at Time can only be 0 if the Run at Date is blank." and blocks submission.
- AC3: If Run at Date is invalid (bad format or not a real date), the system shows "Invalid Run at Date entered."
- AC4: Run at Date must not be before the current date; earlier dates trigger "Run at Date cannot be before Current Date."
- AC5: Run at Time must be valid (minutes and seconds ≤ 59, overall range valid); invalid values trigger "Invalid Run at Time entered."
- AC6: If Run at Date is today, Run at Time must be later than the current system time.

---

### US-800-004 — Submit Batch Print Job

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) to submit the print job,  
**So that** the ML/PL/SP Leave Class Pay Listing is generated without occupying my terminal.

**Acceptance Criteria:**
- AC1: After all validations pass, pressing Cmd 07 submits **STC799JQ** to the job queue configured in system option 8228.
- AC2: If a schedule is provided, the job is submitted with the specified SCDDATE and SCDTIME.
- AC3: If no schedule is provided, the job is submitted for immediate execution.
- AC4: MSGJOBQ displays the job queue confirmation message.
- AC5: The system returns to the calling menu after the message is acknowledged.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC800CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 ML/PL/SP Leave\nClass Pay List prompt]
    C -- F1 Cancel --> Z
    C -- F7 Accept --> D{Payroll YYYYMM\nValidation}
    D -- Error --> C
    D -- OK --> E{Run at Date/Time\nProvided?}
    E -- Both blank --> F[Submit STC799JQ\nImmediate]
    E -- Date/Time entered --> G{Run at Date/Time\nValidation}
    G -- Error --> C
    G -- OK --> H[Submit STC799JQ\nScheduled SCDDATE/SCDTIME]
    F --> I[MSGJOBQ Confirmation]
    H --> I
    I --> Z
```
