# Course Income Extract and Download

**Module:** S35 | **Primary Program:** SPM854CL | **Type:** Batch Report Submission
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Course Income Extract and Download screen allows authorised users to submit a batch job
that extracts course income data for a specified month and makes it available for download.
The user selects the reporting month and optionally schedules the job to run at a future date
and time. The actual extraction and file generation is performed by a background batch program;
this screen is the selection and submission interface only.

---

## 2. Access Control

**BR-001 -- No School-Level Access Check**
Unlike other modules in the Music School Administration area, this program does not call the
school authentication routine (SGM580). Access is controlled by the IBM i user profile and
menu authority only. Any user who can reach the menu option may submit the job.

**BR-002 -- Email Address Required for Download**
Before the selection screen is displayed, the system checks whether the logged-in user has an
email address registered in the employee master (via SGM670). If no email address is found,
an error is shown and the job cannot be submitted. This check was added in December 2014
(TAYLH).

---

## 3. Month Selection

**BR-003 -- Report Month Is Required**
The report month field (in YYYYMM format) must not be left blank. Submitting with a blank
month shows an error and the screen is not accepted.

**BR-004 -- Report Month Must Be a Valid Calendar Month**
The entered YYYYMM value is validated as a real calendar month. If the value does not represent
a valid month the system shows an error.

**BR-005 -- Report Month Must Not Be a Future Month**
The report month must be less than or equal to the current system month (YYYYMM). Entering a
future month shows an error and prevents submission.

---

## 4. Scheduled Batch Submission

**BR-006 -- Immediate or Scheduled Submission**
If the Run at Date and Run at Time fields are both left blank, the batch job is submitted for
immediate execution on the designated job queue. If either field is provided, both must be valid.

**BR-007 -- Run at Date Must Be Valid and Not in the Past**
If a scheduled date is entered, it must be a valid calendar date in DD/MM/YYYY format and must
not be before the current system date. An invalid or past date shows an error.

**BR-008 -- Run at Time Must Be a Valid 24-Hour Time**
If a scheduled time is entered, it must be in HHMMSS format between 000000 and 235959. The
minutes component must not exceed 59, and the seconds component must not exceed 59. If the
scheduled date is today, the scheduled time must not be before the current system time.

**BR-009 -- Job Queue Determined from System Options**
The batch job queue name is retrieved from system options (option code 8228) using the MENU16
utility. The submitting user does not select the job queue directly.

**BR-010 -- Batch Program Is SPM855JQ**
The actual extraction is performed by the batch program SPM855JQ, which receives the report
month as its parameter. SPM854CL submits SPM855JQ to the job queue; SPM854CL itself only
handles the selection screen and submission logic.

**BR-011 -- Job Submission Confirmation Message**
After the batch job is submitted (immediately or scheduled), the MSGJOBQ utility is called to
display a confirmation message to the user indicating the job has been queued.

---

## 5. Screen Layout

The screen (green-screen title: 'Course Income Extract and Download') has one record format
(SCRN1) with:
- Extract Month field (YYYYMM format)
- Run at Date field (DD/MM/YYYY, optional)
- Run at Time field (HH:MM:SS, optional)

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting |
| Cmd 07 | Accept selections and submit the batch job |

---

## 6. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Employee Master | Checked for email address before screen is displayed |
| System Options | Provides the job queue name (option code 8228) |
| Course Income Extract Data | Produced by the batch program SPM855JQ (not read by this screen) |

---

## 7. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Screen displayed | User must have email in employee master | Error shown; submission blocked |
| Accept (Cmd 07) | Report month must not be blank | ERR,1 shown |
| Accept (Cmd 07) | Report month must be a valid YYYYMM | ERR,2 shown |
| Accept (Cmd 07) | Report month must be <= system month | ERR,3 shown |
| Accept (Cmd 07) | If run date provided, must be valid DD/MM/YYYY | ERR,4 shown |
| Accept (Cmd 07) | If run date provided, must not be before today | ERR,5 shown |
| Accept (Cmd 07) | If run time provided, must not be blank | ERR,6 shown |
| Accept (Cmd 07) | Run time must be valid HHMMSS (0-235959) | ERR,7 shown |

---

## 8. Error Messages

| Error | Condition |
|---|---|
| Report month must not be blank | Extract month left empty |
| Report month must be in YYYYMM format | Invalid month value entered |
| Report month must be less than or equal to system month | Future month selected |
| Invalid Run at Date entered | Date field value is not a valid date |
| Run at Date cannot be before Current Date | Scheduled date is in the past |
| Run at Time can only be 0 if the Run at Date is blank | Time without date, or date without time |
| Invalid Run at Time entered | Time value out of range or invalid format |
| You do not have email address in employee master | No email found for logged-in user |

---

## 9. Known Gaps and Limitations

- SPM854 source header still references "SPM826" as the program name -- this is a carry-over
  from an earlier version; the actual compiled program is SPM854.
- The batch program SPM855JQ is not staged locally; its logic is unknown from currently
  available source files. The extraction algorithm is undocumented.
- No audit trail is recorded for who submitted the job and when.

---

## 10. Modernisation Notes

- The email validation check (SGM670) is tightly coupled to screen display -- a preflight
  check before the user reaches the menu option would be a better experience.
- The job queue is a configuration value that changes without code change; this design is
  good and should be retained in any modernisation.
- A job submission history log would improve traceability for batch operations.
