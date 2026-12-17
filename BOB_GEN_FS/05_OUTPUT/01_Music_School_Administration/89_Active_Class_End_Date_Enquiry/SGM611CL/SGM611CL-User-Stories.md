# Active Class End Date Enquiry
## User Stories

**Module:** Active Class End Date Enquiry
**Primary Program:** SGM611CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views active class end dates; may update end dates if authorised |

---

## User Stories

### US-001: Authenticate and View Active Class End Dates
**As a** School Administrator, **I want to** view active classes and their scheduled end dates, **so that** I can monitor when classes are due to end.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Active class records with end dates are loaded from SGMCLSL2.
- AC: School, course, teacher, start and end dates displayed per row.
- AC: Student count shown for classes with end date = 0 (added 05/12/2003).

### US-002: Update a Class End Date
**As a** School Administrator, **I want to** update a class end date when needed, **so that** the class end date in the system matches the operational schedule.
- AC: MTDFLG='Y' passed from CLP (added 10/11/2008).
- AC: Update is only available to users with 'I' or 'M' authority.
- AC: WRKSST work file must be available (created by CLP) since SGM611 may call SGM600.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
