# Course Unit Fee Listing

**Module:** S37 | **Primary Program:** SGM690CL | **Type:** Batch Report Parameter Selection
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Course Unit Fee Listing screen allows authorised school users to specify selection criteria
and submit a batch job that prints a report listing course unit fee information. Users can filter
by school, course unit, activity status, effective date range, and creation date range. The
batch report is submitted to a job queue; the actual printing is handled by a separate batch
program. This screen is the selection and submission interface only.

---

## 2. Access Control

**BR-001 -- School-Level Authentication Required**
Access requires a valid school user account validated by the central access control check
(SGM580 with MINLVL=1). Users who fail the check are returned to the calling menu without
seeing any data.

---

## 3. School and Course Unit Selection

**BR-002 -- School Number Is Optional**
The school number field may be left blank to include all schools the user is authorised for,
or a specific school number may be entered. If a school number is entered, the system validates
that the user is authorised for that school.

**BR-003 -- Cmd 02 Enables Multi-School Selection**
Pressing Cmd 02 opens a school selection popup allowing the user to select multiple schools.
When multi-school mode is active, the school number field is write-protected and shows a
"Multi-selected" label. Pressing Cmd 02 again clears the multi-school selection.

**BR-004 -- Course Unit Short Name Is Optional**
A course unit short name may be entered to restrict the report to a single course unit.
If entered, the system validates that the short name exists in the course unit master.
Cmd 04 opens a multi-course-unit selection popup; when multi-unit mode is active, the
course unit field is write-protected.

---

## 4. Activity Status Filter

**BR-005 -- Activity Status Controls Which Records Are Included**
The All Active Records field accepts:
- Y (Yes) -- include only currently active records
- N (No) -- include only currently inactive records
- Blank -- include all records regardless of status

---

## 5. Date Range Filters

**BR-006 -- Effective Date From Is Optional**
An effective date (in DD/MM/YYYY format) may be entered to restrict the report to fee records
with a start date on or after this value. If entered, the date must be a valid calendar date
within the allowed year range.

**BR-007 -- Creation Date Range Is Optional**
A creation date range (From and To, in DD/MM/YYYY format) may be entered to restrict the
report to records created within that date range. If entered, both dates must be valid calendar
dates within the allowed year range.

---

## 6. Scheduled Batch Submission

**BR-008 -- Immediate or Scheduled Submission**
If Run at Date and Run at Time are both blank, the report job is submitted for immediate
execution. If either is provided, both must be valid.

**BR-009 -- Run at Date and Time Validation**
The run date must be a valid calendar date in DD/MM/YYYY format and not before the current
date. The run time must be in HHMMSS format (0 to 235959) with minutes and seconds not
exceeding 59. If the run date is today, the run time must not be before the current system
time.

**BR-010 -- Job Queue from System Options**
The batch job queue name is retrieved at runtime from system options via MENU16. The user
does not select the queue.

**BR-011 -- Selections Written to Work Files**
Before submitting the batch job, the selected school numbers and course unit numbers are
written to temporary work files (WRKDLC for schools and WRKDPT for course units). These
work files are passed to the batch job as named members, allocated by the MBRGET and
ADDMBR utilities in the CL controller. The work files are cleaned up (ZAPMBR) after
submission.

---

## 7. Screen Layout

The screen (green-screen title: 'Print Course Unit Fee Listing') has one record format (SCRN1)
with:
- School number field (with multi-select support via Cmd 02)
- Course unit short name (with multi-select support via Cmd 04)
- All Active Records flag (Y / N / Blank)
- Effective Date From
- Creation Date From and To
- Run at Date and Run at Time

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 02 | Open multi-school selection popup |
| Cmd 04 | Open multi-course-unit selection popup |
| Cmd 07 | Accept selections and submit the batch report job |

---

## 8. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Master | Validates course unit short name on entry |
| School Location | Validates school number and provides school name |
| User School Access Level | Verifies user is authorised for entered school |
| System Options | Provides job queue name (option code from MENU16) |
| Work File -- Schools | Temporary member file holding multi-selected school numbers |
| Work File -- Course Units | Temporary member file holding multi-selected course unit numbers |

---

## 9. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Accept (Cmd 07) | School must be authorised for user | Error if not authorised |
| Accept (Cmd 07) | Course unit short name must exist if entered | ERR,1 shown |
| Accept (Cmd 07) | Effective date must be valid if entered | ERR shown |
| Accept (Cmd 07) | Creation date range must be valid if entered | ERR shown |
| Accept (Cmd 07) | Run date/time validation (if provided) | ERR,2 through ERR,5 shown |

---

## 10. Error Messages

| Error | Condition |
|---|---|
| Course code is not exist, please check | Entered course unit short name not found |
| Invalid Run at Date entered | Run date is not a valid calendar date |
| Run at Date cannot be before Current Date | Run date is in the past |
| Run at Time can only be 0 if the Run at Date is blank | Time without date, or date without time |
| Invalid Run at Time entered | Time out of valid range |

---

## 11. Known Gaps and Limitations

- The batch program submitted by the CL is not identified explicitly in the available source.
  The CL calls SGM690 (RPG) which builds the work files, then submission occurs from the CL.
  The actual batch print program is not in the staged source files.
- The MBRGET/ADDMBR/ZAPMBR utilities are marked "Not found" per project rules; their
  exact implementation is unknown.

---

## 12. Modernisation Notes

- The temporary work file pattern (MBRGET+ADDMBR+ZAPMBR) is a legacy inter-process
  communication mechanism. Modern implementations would use a direct parameter list
  or a selection table with a unique run key.
- Multi-school and multi-course-unit selection via popup helpers is a good UX pattern
  that should be retained in a web interface as a multi-select control.
