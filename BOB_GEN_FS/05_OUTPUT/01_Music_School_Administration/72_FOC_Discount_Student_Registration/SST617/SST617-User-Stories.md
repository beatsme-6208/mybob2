# FOC/Discount Student Registration
## User Stories

**Module:** FOC/Discount Student Registration
**Primary Program:** SST617CL
**Generated:** December 2026

---

## User Stories

### US-001: Authenticate and Access Registration Screen
**As a** School Administrator, **I want to** log in securely, **so that** only authorised staff can register students for FOC/discount courses.
- AC: SGM580 must return 'OK'; program terminates if not.

### US-002: Register a Student for a FOC or Discounted Course
**As a** School Administrator, **I want to** enter a student's registration details on screen, **so that** their FOC or discounted course enrolment is recorded correctly.
- AC: Student number, course, and discount details are captured on Screen 1 (SST617).
- AC: The work file is populated with the registration data.

### US-003: Submit Registration for Background Processing
**As a** School Administrator, **I want to** submit the completed registration for background processing, **so that** the system automatically creates the enrolment records without blocking the terminal.
- AC: Cmd 07 triggers batch job SEN501JQ on the configured job queue (option 9325).
- AC: After submission, the screen resets for another registration in the same session.

### US-004: Cancel Registration and Clear Work File
**As a** School Administrator, **I want to** cancel a registration in progress, **so that** incomplete data is not left in the work file.
- AC: Cmd 01 deletes the work file override and clears the member via ZAPMBR.
- AC: Program terminates cleanly.

---

## AS/400 Files Downloaded This Session
**None.**
