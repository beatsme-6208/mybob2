# Student Class Enquiry
## User Stories

**Module:** Student Class Enquiry
**Primary Program:** SST604CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views student class enrolment history and payment status (read-only) |

---

## User Stories

### US-001: View Student Class Enrolment History
**As a** School Administrator, **I want to** view a student's complete class enrolment history, **so that** I can see which classes the student has attended, is currently enrolled in, or has ended.
- AC: The subfile displays all movement records for the student from SSTMTM.
- AC: Each row shows class number, teacher, school, start date, end date, FOC/Discount and GIRO status.
- AC: If the student's global membership is inactive (EMBSTS='I' or 'J') and the user lacks SST604A authority, access is blocked.
- AC: NRIC is masked to last 4 characters for privacy.

### US-002: View Class Details and Payment Status
**As a** School Administrator, **I want to** view payment and financial details for a student's class, **so that** I can answer queries about fees and payments.
- AC: Deposit amount is shown per student.
- AC: Bad debt amount is shown if applicable; Cmd 12 opens the bad debt detail.
- AC: GIRO status and start month are displayed for GIRO students.
- AC: LMS email and e-Statement LAST sent date are displayed.

### US-003: Access Linked Enquiry Functions
**As a** School Administrator, **I want to** navigate to related enquiries from the student class list, **so that** I can get more context without leaving the student view.
- AC: Cmd 11 opens bounced/invalid cheque enquiry.
- AC: Row options open payment enquiry (SST609) and on demand class enquiry (SGM663).

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
