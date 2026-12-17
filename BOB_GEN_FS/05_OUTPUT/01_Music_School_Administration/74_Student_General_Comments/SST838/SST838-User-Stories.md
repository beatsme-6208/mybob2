# Student General Comments Entry
## User Stories

**Module:** Student General Comments Entry
**Primary Program:** SST838CL
**Generated:** December 2026

---

## User Roles

| Role | Description |
|---|---|
| School Administrator | Views, adds, and prints general comments for students |

---

## User Stories

### US-001: Authenticate and View Comments for a Student
**As a** School Administrator, **I want to** log in securely and view all comments for a student, **so that** I can review the student's history notes.
- AC: SGM580 must return 'OK'; program terminates if not.
- AC: Entering a student number on the main screen loads all comments in a subfile.
- AC: Each row shows the creation date (DDMMYYYY), creating user's name, store short name, and comment text.
- AC: If the student's membership is manually inactive, an error is shown and access is blocked.

### US-002: Add a New Comment for a Student
**As a** School Administrator, **I want to** add a new general comment for a student, **so that** important notes about the student are recorded in the system.
- AC: Student number must not be zero; student must exist in the student master.
- AC: Cmd 09 opens SST839 to enter the new comment.
- AC: The comment is linked to the student's default school (DFSTR from SCHUALL1).
- AC: After adding, the subfile is reloaded to show the new comment.

### US-003: View Detail of an Existing Comment
**As a** School Administrator, **I want to** view the full text of a specific comment, **so that** I can read comments that may be truncated in the subfile view.
- AC: Entering 'I' beside a subfile row opens SST840 to show the full comment detail.
- AC: The detail screen shows the full comment text, creation date, and user.

### US-004: Search for a Student
**As a** School Administrator, **I want to** search for a student by name or number, **so that** I can quickly locate the correct student without typing their full ID.
- AC: Cmd 03 (available when student number is editable) opens SST501 student search popup.
- AC: The selected student number is returned and the subfile reloads.

### US-005: Print the Comment Listing
**As a** School Administrator, **I want to** print the comments for a student, **so that** I have a paper record for filing or review.
- AC: Cmd 05 (available when student number is not zero) calls SST841CL to print.
- AC: After printing, the screen returns to normal.

---

## AS/400 Files Downloaded This Session
**None.**
