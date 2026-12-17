# SPM051 — Print Lesson Plan
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to print On Demand lesson plans |

---

### US-001: Select Lesson Plan Print Options

**As a** School Administrator,
**I want to** view and confirm lesson plan print options on the SPM051 screen,
**So that** I can ensure the correct lesson plan details are sent to the printer.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with minimum level 1
- The SPM051 screen shows the lesson plan details for the given student, class, and date
- The user can review PRT01 and PRT02 printer device selections
- The user can modify options before confirming

---

### US-002: Submit the Lesson Plan Print Job to Batch

**As a** School Administrator,
**I want to** confirm and submit the lesson plan to print,
**So that** a physical copy of the lesson plan is produced on the target printer.

**Acceptance Criteria:**
- On confirmation, a batch print job is submitted
- The print targets PRT01 (and PRT02 if applicable)
- The lesson plan is printed for the specified student (STD#), class (CLS#), and date (SDATE)

---

### US-003: Cancel the Print Without Submitting

**As a** School Administrator,
**I want to** exit the print options screen without submitting,
**So that** no unwanted print jobs are sent to the printer.

**Acceptance Criteria:**
- The user can cancel from the SPM051 screen
- No batch print job is submitted
- The user is returned to the calling menu
