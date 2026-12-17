# Student Master Change Name
## User Stories

**Module:** Student Master Change Name
**Primary Program:** SST554CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator (Record Creator) | Can correct a student name only on the day of creation and only if they created the record |

---

## User Stories

### US-001: Authenticate and Search for a Student
**As a** School Administrator, **I want to** log in securely and find the student whose name needs correction, **so that** I can ensure I am editing the correct student record.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Student number can be entered directly or found via Cmd 02 (SST501 student search popup).
- AC: Student must exist in student master; student name is displayed from SSTMSX.

### US-002: Change Student Name with Eligibility Check
**As a** School Administrator, **I want to** correct a student's name, **so that** the name is accurate across all system records.
- AC: Student record must have been created today (same day as current system date).
- AC: The user requesting the change must be the same staff member who created the record.
- AC: The student must hold only a single member profile (not a multi-profile member).
- AC: On the change screen, surname (SURNM) must not be blank; given name (GIVENM) must not be blank.
- AC: Cmd 07 saves the name change to SSTMST (first/last/other), ECMMBR (first/middle/last/full name), and SSTMSX (full name).
- AC: ECM605CL is called to synchronise the rest of the profile after the update.
- AC: Cmd 01 on the change screen cancels and releases all locks.

### US-003: Handle Concurrent Access Locks
**As a** School Administrator, **I want to** be informed if another user is accessing the same student record, **so that** I do not overwrite or corrupt their changes.
- AC: If SSTMST is locked (locked in DEV500), a dialog is shown; user can retry or exit.
- AC: If ECMLCK is held by another terminal, the system shows which terminal has the lock (ERR,10).
- AC: If the same terminal holds ECMLCK, the lock is rewritten.
- AC: On exit or save, ECMLCK is deleted and SSTLCK is released.

---

## AS/400 Files Downloaded This Session
**None. All source files were already staged locally.**
