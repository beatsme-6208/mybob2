# FOC/Disc Student Class Enquiry
## User Stories

**Module:** FOC/Disc Student Class Enquiry
**Primary Program:** SST710
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views FOC and discounted student class records (read-only) |

---

## User Stories

### US-001: View FOC/Disc Student Class List by School/Course/Month
**As a** School Administrator, **I want to** view all FOC and discounted student class records for a school, course, and active month, **so that** I can monitor and review complimentary and discounted enrolments.
- AC: The subfile loads student movement records with FOC or discount status.
- AC: The user's default school is pre-filled from SCHUALL1.
- AC: The search can be filtered by school number, course code, and active month.
- AC: Class, teacher, school, start/end dates, and discount type are displayed per row.

### US-002: View FOC/Disc Student Class List by Student Number
**As a** School Administrator, **I want to** view FOC/disc class records for a specific student, **so that** I can review all FOC/disc enrolments for that student.
- AC: Switching to student number search mode (*IN42) loads the subfile from SSTMTML2 keyed by student.
- AC: The same subfile columns are displayed.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
