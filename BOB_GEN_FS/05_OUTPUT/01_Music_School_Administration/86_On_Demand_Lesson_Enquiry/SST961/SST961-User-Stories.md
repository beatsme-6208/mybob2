# On Demand Lesson Enquiry
## User Stories

**Module:** On Demand Lesson Enquiry
**Primary Program:** SST961
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views On Demand lesson schedules (read-only) |

---

## User Stories

### US-001: View On Demand Lesson Schedule by School
**As a** School Administrator, **I want to** view On Demand lesson records for my school, **so that** I can track scheduled On Demand lessons.
- AC: User's default school is loaded from SCHUALL1 at startup.
- AC: Subfile loads On Demand lesson records from SSTMTFL2/SSTMTFL4.
- AC: Class type 'D' (On Demand) is used as the filter key.

### US-002: Filter Lessons by Course or Student
**As a** School Administrator, **I want to** filter the lesson list, **so that** I can find records for a specific course or student.
- AC: Filter fields on the screen allow narrowing by school, course, or student.
- AC: Student names are displayed from SSTMSX.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
