# Course Unit With No Active Student

**Module:** S39 | **Primary Program:** SST943CL | **Type:** Batch Report Parameter Selection
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Course Unit With No Active Student screen allows authorised users to specify a cut-off date
and optionally select specific course units, then submit a batch report identifying all course
units that had no active students as at that date. This is a management reporting tool used to
identify courses that may need to be reviewed, closed, or reassigned. The batch report is
produced by SST944JQ.

---

## 2. Access Control

**BR-001 -- No School-Level SGM580 Check**
Unlike most modules in this area, SST943CL does not call SGM580 for school access control.
Access is controlled by the IBM i user profile and menu authority. The CL controller calls
MBRGET and ADDMBR before the selection screen is displayed, suggesting the program is
designed for use by central administration users rather than individual school users.

---

## 3. Course Unit Selection

**BR-002 -- Course Unit Filter Is Optional**
A course unit short name may be entered to restrict the report to a single course unit.
If left blank, all course units are included.

**BR-003 -- Course Unit Short Name Must Exist If Entered**
If a short name is entered, it must be found in the course unit master (SGMCCUL1). If not
found, an error is shown and submission is blocked.

**BR-004 -- Cmd 02 Enables Multi-Course Unit Selection**
Pressing Cmd 02 opens the SST633 multi-course unit selection popup. When multi-unit mode is
active, the course unit field is write-protected and displays "Multi-selected." The selected
units are written to the WRKDPT work file for the batch job.

---

## 4. Cut-Off Date

**BR-005 -- Cut-Off Date Is Mandatory**
The "No Active Student After Cut-off Date" field (in DD/MM/YYYY format) must not be blank.
The batch report will identify course units with no active students as at this date.

**BR-006 -- Cut-Off Date Must Be a Valid Calendar Date**
The entered date must be a valid calendar date in DD/MM/YYYY format and within the allowed
year range. If invalid, an error is shown.

**BR-007 -- Cut-Off Date Defaults to Today**
In the INIT subroutine, the cut-off date defaults to the current system date retrieved via
DATE10 (the century-aware date utility). Users may override this default.

---

## 5. Scheduled Batch Submission

**BR-008 -- Immediate or Scheduled Submission**
If Run at Date and Run at Time are both blank, the batch job is submitted for immediate
execution. If a run date is provided, a valid run time must also be provided.

**BR-009 -- Run at Date and Time Validation**
The run date must be a valid calendar date and not before the current date. The run time
must be valid HHMMSS (0 to 235959) with minutes and seconds not exceeding 59. If the run
date is today, the run time must be after the current system time.

**BR-010 -- Job Queue from System Options**
The batch job queue name is retrieved from system options (option code 8228) via MENU16.

**BR-011 -- Batch Program Is SST944JQ**
The actual report generation is performed by SST944JQ, which receives the cut-off date
(as a character string in YYYYMMDD format), the multi-course unit flag, and the work file
member name. The SST943 RPG screen program only collects the selections before returning
control to the CL for submission.

**BR-012 -- Work File Used for Multi-Unit Selections**
Selected course unit numbers are written to WRKDPT before submission. The work file member
is allocated by MBRGET in the CL and cleaned up by ZAPMBR after submission.

---

## 6. Screen Layout

The screen (green-screen title: 'Course Unit With No Active Student') has one record format
(SCRN1) with:
- Course unit short name (with multi-select via Cmd 02)
- No Active Student After Cut-off Date (DD/MM/YYYY, mandatory, defaults to today)
- Run at Date (DD/MM/YYYY, optional)
- Run at Time (HH:MM:SS, optional)

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting (passes CANCEL code to CL) |
| Cmd 02 | Open multi-course unit selection popup (SST633) |
| Cmd 07 | Accept selections and submit the batch report job |

---

## 7. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Master | Validates course unit short name and resolves to unit number |
| System Options | Provides job queue name (option code 8228) |
| Work File -- Course Units | Temporary member file holding multi-selected course unit numbers |

---

## 8. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Accept (Cmd 07) | Course unit must exist if manually entered | ERR,1 shown |
| Accept (Cmd 07) | Cut-off date must not be blank | ERR,3 shown |
| Accept (Cmd 07) | Cut-off date must be valid DDMMYYYY | ERR,4 shown |
| Accept (Cmd 07) | Cut-off date must be in allowed year range | ERR shown from DAT506 |
| Accept (Cmd 07) | Run date must be valid and not in past | ERR,5 and ERR,6 |
| Accept (Cmd 07) | Run time must be valid if provided | ERR,7 and ERR,8 |

---

## 9. Error Messages

| Error | Condition |
|---|---|
| Course unit selected does not exist | Short name not found in course unit master |
| You are not authorised to access this school | School access check failure (unused in current flow) |
| Cut-off date as at must not be blank | Cut-off date field left empty |
| Cut-off date as at must be in DDMMYYYY format | Invalid date format |
| Invalid Run at Date entered | Run date is not a valid calendar date |
| Run at Date cannot be before Current Date | Run date is in the past |
| Run at Time can only be 0 if the Run at Date is blank | Time without date |
| Invalid Run at Time entered | Time out of valid range |

---

## 10. Modification History

| Date | Author | Description |
|---|---|---|
| 09 May 2012 | Janice Tay | Initial program written |

---

## 11. Known Gaps and Limitations

- Error message ERR,2 ("You are not authorised to access this school") is defined in the
  error array but the corresponding validation code (CHKCRU school check) is not in the
  current source. This message may be a carry-over from a template and is not triggered.
- MBRGET/ADDMBR/ZAPMBR utilities are "Not found" per project rules.
- The batch program SST944JQ is not staged locally; report format and content unknown.

---

## 12. Modernisation Notes

- The cut-off date defaulting to today is a helpful UX feature; a modern interface should
  retain this behaviour.
- The absence of school-level access control is a potential security concern; central
  admin use-only access should be enforced by role-based menu security.
