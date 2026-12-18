# User Stories — STC622 Teacher Payroll Report By All Courses

**Program:** STC622  
**Menu S No:** 390  
**Module Title:** Teacher Payroll by All Courses Report  
**Last Updated:** 2026-12-17

---

## Epic

As a **School Payroll Administrator**, I need to generate the Teacher Payroll Report By All Courses for a specified payroll month, so that I can review teachers' payroll amounts broken down by all course types.

---

## User Stories

### US-622-001 — Access Control

**As a** School Payroll Administrator,  
**I want** authority enforced before the print prompt,  
**So that** only authorised users can generate this report.

**Acceptance Criteria:**
- AC1: SGM580 level-1 authority check is performed; failure exits without displaying any screen.

---

### US-622-002 — Enter Payroll Year/Month

**As a** School Payroll Administrator,  
**I want** to enter a valid payroll year/month,  
**So that** the report covers the correct payroll period.

**Acceptance Criteria:**
- AC1: Blank (zero) YYYYMM triggers "Teacher Payroll YYYYMM must not be blank!" and returns.
- AC2: Invalid format triggers "Year/Month must be in YYYYMM format." and returns.
- AC3: Future month triggers "Teacher Payroll YYYYMM not allow for future month!" and returns.

---

### US-622-003 — Submit Print Job to Batch

**As a** School Payroll Administrator,  
**I want** to press Cmd 07 (Accept) to submit the report to batch,  
**So that** the report is generated without occupying my terminal.

**Acceptance Criteria:**
- AC1: Pressing Cmd 07 after valid input submits **STC622JQ** to the job queue from option 8228.
- AC2: MSGJOBQ displays the submission confirmation.
- AC3: The system returns to the calling menu.

---

## Screen Flow

```mermaid
flowchart TD
    A[Menu calls STC622CL] --> B{SGM580 Authority Check}
    B -- Fail --> Z[Exit]
    B -- Pass --> C[SCRN1 Teacher Payroll\nReport By All Courses prompt]
    C -- F1 Cancel --> Z
    C -- F7 Accept --> D{Payroll YYYYMM\nValidation}
    D -- Error --> C
    D -- OK --> E[Submit STC622JQ to Batch Queue]
    E --> F[MSGJOBQ Confirmation]
    F --> Z
```
