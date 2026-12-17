# Student Master Enquiry
## User Stories

**Module:** Student Master Enquiry
**Primary Program:** SST645CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views student master record information (read-only) |

---

## User Stories

### US-001: Authenticate and View Student Master Record
**As a** School Administrator, **I want to** view a student's master record details, **so that** I can review the student's registration information.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Student master data (SSTMST) is displayed for the selected student.
- AC: If the student's global membership is manually inactive (EMBSTS='I') and the user does not have SST645A special authority, access is blocked.
- AC: Access is limited to schools the user is authorised for.

### US-002: Search for a Student
**As a** School Administrator, **I want to** search for a student by number or name, **so that** I can quickly locate the student record I need to view.
- AC: The enquiry screen supports student lookup.
- AC: The student master record is displayed when found.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
