# Class Master Enquiry
## User Stories

**Module:** Class Master Enquiry
**Primary Program:** SGM602CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views class master records (read-only) |

---

## User Stories

### US-001: Search for a Class by School/Course/Month/Day
**As a** School Administrator, **I want to** search for a class by school, course unit, month, and day, **so that** I can find classes scheduled at a specific time.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Filter by school, course unit, month, and/or day.
- AC: If month entered, only classes with actual start date in that month are shown.
- AC: Class schedule details (teacher, day, time) displayed per row.

### US-002: Search for a Class by School/Class Number
**As a** School Administrator, **I want to** search for a class by its class number, **so that** I can quickly look up a specific class.
- AC: Switching to *IN42 mode searches by school + class number.
- AC: Class details (course, teacher, schedule) are displayed.
- AC: CLNUM=99999999 from the CLP ensures row-select mode is disabled.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
