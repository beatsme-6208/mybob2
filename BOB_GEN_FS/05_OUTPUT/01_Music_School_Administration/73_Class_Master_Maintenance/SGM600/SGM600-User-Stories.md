# Class Master Maintenance
## User Stories

**Module:** Class Master Maintenance
**Primary Program:** SGM600CL
**Generated:** December 2026

---

## User Stories

### US-001: Authenticate and Access Class Maintenance
**As a** School Administrator, **I want to** log in securely, **so that** only authorised staff can maintain class records.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Unique work file members are allocated for the session.

### US-002: Search for and Select a Class
**As a** School Administrator, **I want to** search for an existing class, **so that** I can review or update its details.
- AC: Class search popup (SGM602) is available.
- AC: Selected class number is returned to the main screen.

### US-003: Create a New Class Record
**As a** School Administrator, **I want to** create a new class, **so that** students can be enrolled in a new course instance.
- AC: *IN61 = ON for add mode.
- AC: Course unit, teacher, school, day, time, start date, and maximum class size are required.
- AC: Maximum class size defaults from the course unit maximum.

### US-004: Maintain an Existing Class Record
**As a** School Administrator, **I want to** update class details, **so that** the class record reflects current operational data.
- AC: *IN62 = ON for maintain details mode.
- AC: Inactive classes with enrolled students cannot have certain fields changed.
- AC: Schedule end date modification is blocked when *IN82 = ON.

### US-005: Manage Class Schedule Details
**As a** School Administrator, **I want to** add or update class subject schedule rows, **so that** the class timetable is accurately recorded.
- AC: Timing clash check is performed (*IN71 = ON if clash detected).
- AC: New schedule start year/month must be after the teacher's payroll year/month.
- AC: Schedule day and start date cannot be changed when *IN85 = ON.

### US-006: Assign or Change a Teacher
**As a** School Administrator, **I want to** assign or change the teacher for a class, **so that** the class is correctly linked to the right teaching resource.
- AC: Teacher school record is validated (*IN68).
- AC: Teacher course record is validated (*IN69).
- AC: Teacher teaching fee record is validated (*IN54).

### US-007: Postpone a Class to a Future Month
**As a** School Administrator, **I want to** postpone a class to a later month, **so that** scheduled classes that cannot proceed are rescheduled without data loss.
- AC: Postpone is only available when SGM600 is called directly from SGM600CL (*IN77 = OFF).
- AC: Class start date must be within the current year/month or later.
- AC: *IN75 = ON when a class is postponed.

### US-008: Delete a Class Record
**As a** School Administrator, **I want to** delete a class that is no longer needed, **so that** the class list remains accurate.
- AC: Cannot delete an inactive class (*IN65 = ON) if students are enrolled (*IN66 = ON).
- AC: Deletion creates a log record (*IN83 = ON).

### US-009: View Class Age and Capacity Limits
**As a** School Administrator, **I want to** view the age range and maximum capacity for a class, **so that** I can verify enrolment eligibility.
- AC: Age description from SGMCCA is displayed with min and max age range.
- AC: Maximum class size is displayed; can be overridden by school/branch heads.

---

## AS/400 Files Downloaded This Session
**None.**
