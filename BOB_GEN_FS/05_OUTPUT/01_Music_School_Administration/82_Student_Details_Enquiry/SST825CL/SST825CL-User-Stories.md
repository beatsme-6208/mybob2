# Student Details Enquiry
## User Stories

**Module:** Student Details Enquiry
**Primary Program:** SST825CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views detailed student information (read-only) |

---

## User Stories

### US-001: Authenticate and View Student Details
**As a** School Administrator, **I want to** view comprehensive details for a student, **so that** I can review their current status, class history, and profile information.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Student details from SSTMST and SSTMTM are displayed.
- AC: If the student's global membership is manually inactive (EMBSTS='I') and the user does not have SST604A special authority, access is blocked.
- AC: Access is restricted to schools the user is authorised for.

### US-002: Browse Student Class History
**As a** School Administrator, **I want to** see the student's class history, **so that** I can understand which classes the student has attended or is currently enrolled in.
- AC: SSTMTM records for the student are retrieved and displayed.
- AC: Class details from SGMCLS are shown for each movement record.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
