# Active/Inactive Student By Course Unit

**Module:** S40 | **Primary Program:** SST946CL | **Type:** Batch Report Parameter Selection
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The Active/Inactive Student By Course Unit screen allows authorised users to specify selection
criteria -- school, course unit, enrolment month, and student status -- and submit a batch report
showing active and/or inactive students grouped by course unit for a specified period. The report
is produced by the batch program SST947JQ. This screen is the selection and submission interface.

---

## 2. Access Control

**BR-001 -- No SGM580 School Authentication**
SST946CL does not call SGM580. Access is controlled by the IBM i menu and user profile.
Like SST943, this program is designed for central administration use. School access is
validated per entered school number via SGM527 when a school is explicitly entered.

---

## 3. School Selection

**BR-002 -- School Number Is Optional**
The school number field may be left blank to include all schools. If a school number is entered,
it must exist in the school location table and the user must be authorised for that school
(validated via SGM527).

**BR-003 -- Cmd 02 Enables Multi-School Selection**
Pressing Cmd 02 opens the SST632 school selection popup allowing multiple schools to be
chosen. When multi-school mode is active, the school field is write-protected and shows
"Multi-selected." Selected schools are written to the WRKDLC work file.

---

## 4. Course Unit Selection

**BR-004 -- Course Unit Filter Is Optional**
A course unit short name may be entered. If blank, all course units are included. The
short name is validated against the course unit master (SGMCCUL1).

**BR-005 -- Cmd 04 Enables Multi-Course Unit Selection**
Pressing Cmd 04 opens the SST633 multi-course unit selection popup. When multi-unit mode
is active, the course unit field is write-protected. Selected units are written to the
WRKDPT work file. The course unit's course code is also validated against the course code
master (SGMCCT) to ensure the course base exists.

---

## 5. Month and Status Filter

**BR-006 -- Enrolment Month Is Mandatory**
The "For The Month" field (YYYYMM format) must not be blank. The report shows student
activity for the period starting from this month onwards.

**BR-007 -- Month Must Be a Valid YYYYMM**
The entered month is converted to a DD/MM/YYYY date for calendar validation via SGM525
and DAT506. If not a valid month, an error is shown.

**BR-008 -- Student Status Filter**
The Active/Inactive Student field accepts a status code (such as A for Active, I for
Inactive). The "?" value cycles to the first valid code from the SZSTSF reference table
(via TBLF03). The selected status is passed to the batch job as a filter parameter.

---

## 6. Scheduled Batch Submission

**BR-009 -- Immediate or Scheduled Submission**
If Run at Date and Run at Time are both blank, the batch job runs immediately. If a run
date is provided, a valid run time must also be given.

**BR-010 -- Run at Date and Time Validation**
The run date must be a valid calendar date and not before the current date. The run time
must be valid HHMMSS (0 to 235959) with minutes and seconds not exceeding 59. If the run
date is today, the run time must be after the current system time.

**BR-011 -- Job Queue from System Options**
The job queue name is retrieved from system options (option code 9322) via MENU16. Note
that this module uses option code 9322, whereas most other modules use 8228.

**BR-012 -- Batch Program Is SST947JQ**
The actual report generation is performed by SST947JQ, which receives: enrolment month
(YYYYMM as character), multi-store flag, multi-course unit flag, student status, and work
file member name. Two work files are used: WRKDLC for schools and WRKDPT for course units.

**BR-013 -- Both Work Files Cleaned Up on Cancel**
If the user presses Cmd 01 to cancel, both WRKDLC and WRKDPT work files are cleaned up
via ZAPMBR before the program ends.

---

## 7. Screen Layout

The screen (green-screen title: 'Active/Inactive Student By Course Unit') has one record
format (SCRN1) with:
- School number (with multi-select via Cmd 02)
- Course unit short name (with multi-select via Cmd 04)
- For The Month field (YYYYMM, mandatory)
- Active/Inactive Student status code
- Run at Date (DD/MM/YYYY, optional)
- Run at Time (HH:MM:SS, optional)

| Key | Action |
|---|---|
| Cmd 01 | Return without submitting; cleans up work files |
| Cmd 02 | Open multi-school selection popup (SST632) |
| Cmd 04 | Open multi-course unit selection popup (SST633) |
| Cmd 07 | Accept selections and submit the batch report job |

---

## 8. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Master | Validates course unit short name on entry |
| Course Code Master | Validates that the entered course unit's base course code exists |
| School Location | Validates school number and provides school name |
| Fee Record Status Reference | Validates student status code (SZSTSF table) |
| System Options | Provides job queue name (option code 9322) |
| Work File -- Schools | Temporary member file holding multi-selected school numbers |
| Work File -- Course Units | Temporary member file holding multi-selected course unit numbers |

---

## 9. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Accept (Cmd 07) | School must exist and user must be authorised | ERR,1 / ERR,15 |
| Accept (Cmd 07) | Course unit short name must exist if entered | ERR,2 shown |
| Accept (Cmd 07) | Course base must exist for entered course unit | ERR,18 shown |
| Accept (Cmd 07) | Month must not be blank | ERR,11 shown |
| Accept (Cmd 07) | Month must be valid YYYYMM | ERR,12 shown |
| Accept (Cmd 07) | Student status must be a valid code | ERR,9 shown |
| Accept (Cmd 07) | Run date and time must be valid if provided | ERR,5 through ERR,8 |

---

## 10. Error Messages

| Error | Condition |
|---|---|
| School selected does not exist | School number not found in location table |
| Course unit selected does not exist | Short name not found in course unit master |
| Invalid Run at Date entered | Run date is not a valid calendar date |
| Run at Date cannot be before Current Date | Run date is in the past |
| Run at Time can only be 0 if the Run at Date is blank | Time without date |
| Invalid Run at Time entered | Time out of valid range |
| Commencement month start from must not be blank | For The Month field left empty |
| Month as at must be in YYYYMM format | Invalid month value |
| Commencement month must be in YYYYMM format | ERR,9 -- status code not valid |
| You are not authorised to access this school | School not accessible to user |
| You are not authorised to access this course unit | Course unit school access failure |
| You are not authorised to access course base | Course base not found |
| Course code does not exist for course unit selected | Course base validation failure |

---

## 11. Modification History

| Date | Author | Description |
|---|---|---|
| 18 May 2012 | Janice Tay | Initial program written |

---

## 12. Known Gaps and Limitations

- MBRGET/ADDMBR/ZAPMBR utilities are "Not found" per project rules.
- The batch program SST947JQ is not staged locally; report format and content unknown.
- Error messages ERR,3 and ERR,4 (defined in the error array as "At least one report must
  be selected" and "Please use 'X' only") are not referenced in the current RPG flow.
  These appear to be carry-over messages from a template.
- System option code 9322 (used here) differs from 8228 (used by most other batch
  submission modules); this may indicate a different job queue or queue priority.

---

## 13. Modernisation Notes

- The two work file pattern (WRKDLC for schools + WRKDPT for course units) is consistent
  with other modules in the SST/SGM family and should be retained in any modernisation
  as a selection staging approach.
- The month parameter (not a date range) suggests the report covers a fixed month window
  starting from the entered YYYYMM. The batch program's behaviour at the month boundary
  is undocumented from available source.
