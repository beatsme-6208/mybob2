# User Stories — STC578 Payroll Not Downloaded Listing

**Program:** STC578  
**Menu S No:** 389  
**Module Title:** Payroll Not Downloaded Listing  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to generate the Payroll Not Downloaded Listing for a specified payroll month, so that I can identify teachers whose payroll has not yet been downloaded to the HR system.

---

## User Stories

### US-578-001 — Access Control

**As a** School Payroll Administrator,  
**I want** school-level authority enforced before the print prompt,  
**So that** only authorised staff can generate this listing.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without displaying any screen.

---

### US-578-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** to enter a valid payroll year/month,  
**So that** the listing covers the correct payroll period.

**Acceptance Criteria:**
- AC1: Blank (zero) YYYYMM triggers "Payroll YYYYMM cannot be blank!" and returns to screen.
- AC2: Invalid format triggers "Year/Month must be in YYYYMM format." and returns.
- AC3: Future month triggers "Payroll YYYYMM not allow for future month!" and returns.

---

### US-578-003 — Submit Print Job to Batch

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) to submit the report to batch,  
**So that** the listing is generated without occupying my terminal.

**Acceptance Criteria:**
- AC1: Pressing Cmd 07 after valid input submits **STC577** to the job queue from option 8228.
- AC2: MSGJOBQ displays the submission confirmation.
- AC3: The system returns to the calling menu.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC578CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Payroll Not Downloaded\nListing prompt]
    C -- F1 Cancel --> Z
    C -- F7 Accept --> D{Payroll YYYYMM\nValidation}
    D -- Error --> C
    D -- OK --> E[Submit STC577 to Batch Queue]
    E --> F[MSGJOBQ Confirmation]
    F --> Z
```
