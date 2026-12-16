# Listing of Courses Conducted by YMS

**Module:** S38 | **Primary Program:** SGM653CL | **Type:** Batch Report Parameter Selection
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Listing of Courses Conducted by YMS screen allows authorised school users to specify a
course code filter and schedule a batch report that lists all courses conducted at YMS locations.
Users may select a single course code, or use Cmd 02 to multi-select course codes. The batch
job is then submitted to a job queue with an optional future run date and time. This screen is
the selection and submission interface; the actual report printing is performed by the batch
program SGM653JQ.

---

## 2. Access Control

**BR-001 -- School-Level Authentication Required**
Access requires a valid school user account validated by the central access control check
(SGM580 with MINLVL=1). Users who fail the check are returned to the calling menu.

---

## 3. Course Code Selection

**BR-002 -- Course Code Filter Is Optional**
A course short name may be entered in the Course Code field to restrict the report to a
specific course. If left blank, all course codes are included in the report.

**BR-003 -- Course Code Must Exist If Entered**
If a course short name is entered, it must be found in the course master (SGMCCTL1 keyed by
short name). If the code is not found, an error is shown and submission is blocked.

**BR-004 -- Cmd 02 Enables Multi-Course Selection**
Pressing Cmd 02 opens an interactive course selection popup (SST640) allowing multiple course
codes to be selected. When multi-course mode is active, the Course Code field is write-protected
and displays "Multi-selected." Pressing Cmd 02 again clears the selection.

---

## 4. Scheduled Batch Submission

**BR-005 -- Immediate or Scheduled Submission**
If the Run at Date and Run at Time fields are both blank, the batch job is submitted for
immediate execution. If a run date is entered, a run time must also be provided.

**BR-006 -- Run at Date Validation**
If a run date is entered, it must be a valid calendar date in DD/MM/YYYY format and not
before the current date.

**BR-007 -- Run at Time Validation**
If a run time is entered, it must be in HHMMSS format between 000000 and 235959, with minutes
and seconds not exceeding 59. If the run date is today, the run time must be after the current
system time.

**BR-008 -- Job Queue from System Options**
The batch job queue name is retrieved at runtime from system options (option code 8228) via
the MENU16 utility.

**BR-009 -- Selections Written to Work File Before Submission**
Before the batch job is submitted, selected course codes are written to a temporary work file
(WRKDPT) using the MBRGET and ADDMBR utilities. The work file member name is passed to the
batch program SGM653JQ as a parameter. Work file cleanup (ZAPMBR) occurs after submission.

**BR-010 -- Batch Program Is SGM653JQ**
The actual report generation is performed by SGM653JQ, which receives the work file member
name and school number as parameters. The screen (SGM653) only collects and validates the
selections before returning control to the CL for submission.

---

## 5. Screen Layout

The screen (green-screen title: 'List Of Courses Conducted By Location') has one record
format (SCRN1) with:
- Course Code short name field (with multi-select via Cmd 02)
- Run at Date field (DD/MM/YYYY, optional)
- Run at Time field (HH:MM:SS, optional)

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 02 | Open multi-course code selection popup (SST640) |
| Cmd 07 | Accept selections and submit the batch report job |

---

## 6. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Master | Validates course short name; provides course number and description |
| System Options | Provides job queue name (option code 8228) |
| Work File -- Course Codes | Temporary member file holding multi-selected course codes |

---

## 7. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Accept (Cmd 07) | Course code must exist if entered | ERR,1 shown |
| Accept (Cmd 07) | Run date valid if provided | ERR,2 shown |
| Accept (Cmd 07) | Run date not before current date | ERR,3 shown |
| Accept (Cmd 07) | Run time must be non-zero if run date provided | ERR,4 shown |
| Accept (Cmd 07) | Run time must be valid HHMMSS | ERR,5 shown |

---

## 8. Error Messages

| Error | Condition |
|---|---|
| Course code is not exist, please check | Entered course code not found in course master |
| Invalid Run at Date entered | Run date is not a valid calendar date |
| Run at Date cannot be before Current Date | Run date is in the past |
| Run at Time can only be 0 if the Run at Date is blank | Time without date |
| Invalid Run at Time entered | Time is out of valid range |

---

## 9. Modification History

| Date | Author | Description |
|---|---|---|
| 10 Jun 2011 | TeeCH | Initial program written |
| 14 Jul 2011 | TeeCH | Added schedule date/time for submit job functionality |

---

## 10. Known Gaps and Limitations

- The MBRGET/ADDMBR/ZAPMBR utilities are marked "Not found" per project rules; their
  exact implementation is unknown.
- The batch program SGM653JQ is not staged locally; the report format and content
  are undocumented from available source files.

---

## 11. Modernisation Notes

- The temporary work file pattern (MBRGET+ADDMBR+ZAPMBR) is a legacy mechanism
  that should be replaced with a parameterised submission approach in any modernisation.
- The SST640 multi-course selection popup is shared with other modules and would
  translate well to a modern multi-select checkbox or token input.
