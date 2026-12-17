# On Demand Student Enquiry
## User Stories

**Module:** On Demand Student Enquiry
**Primary Program:** SPM049CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views On Demand student movement records (read-only) |

---

## User Stories

### US-001: Authenticate and View On Demand Students
**As a** School Administrator, **I want to** view On Demand student enrolment records, **so that** I can review and track On Demand course registrations.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: On Demand student records are loaded from SSTMTF.
- AC: Void and Cancel status records are excluded.
- AC: Access is restricted to authorised schools.

### US-002: Filter On Demand Students by Type or Class
**As a** School Administrator, **I want to** filter On Demand records by student, type, or class, **so that** I can find specific enrolments quickly.
- AC: When called from another program, STUDN, TYPE, CLS# can be pre-populated.
- AC: CALFLG differentiates standalone vs called mode.
- AC: The enquiry can be called standalone from the menu or as a sub-enquiry from other modules.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
