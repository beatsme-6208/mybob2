# Studio Receipt In Advance Listing

## Business Rules Wiki -- Business View v2

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL (CL) / SPM108 (RPG OPM)
**Screen:** SPM108FM, record format SCRN1, 24x80
**Document Standard:** Business View v2

---

## 1. Purpose

This module is the interactive selection screen for the Studio Receipt in
Advance listing. From the screen the user selects:

- the school scope -- a single school number, several schools (multi-school
  selection), or blank for all authorised schools;
- the report date "as at" (pre-filled with the current date);
- which of the two report variants to produce, marked with X:
  1. Details by School
  2. Summary By School, Item Month
- optionally, a Run at Date and a Run at Time; if both are blank the report is
  run immediately.

On acceptance (Cmd 07) the interactive program returns the selection to the
control program (SPM108CL), which submits a batch job (job name SDO_RAS,
report program SPM109JQ) to the configured job queue and displays the
submission status. No report lines are produced on this screen.

The green-screen header title displayed by the program reads "Studio RIA
Sundries Listing"; the display-file screen text reads "Event performance
reporting selection screen". Neither matches the menu name "Studio Receipt In
Advance Listing" (see Section 11).

---

## 2. Access Control and Authorisation

### BR-001: No Program-Level Authorisation Gate

**Rule:** Neither the control program (SPM108CL) nor the interactive program
(SPM108) invokes the standard school authorisation service (SGM580) or the
user authorisation service (GETUSR). Entry to this module is controlled by the
menu system alone.

**Business Impact:**
- Any user able to select the menu option for this module can open the
  selection screen.
- The only data-level restriction is the per-school check in BR-002, and it
  applies only when a single school number is entered.

**Related Stories:** US-001, US-002

### BR-002: Per-School Authorisation When a Single School Is Entered

**Rule:** When a specific school number is entered and that school exists, the
system performs a user-to-school authorisation check (SGM527), passing the
user's home school reference -- taken from the user's menu preference record,
or zero if the user has no menu preference record -- together with the entered
school number.

**Business Impact:**
- Pass: the school name is displayed next to the school number and the user may
  proceed.
- Fail: "You are not authorised to access this school." is displayed and the
  screen is redisplayed with the school field highlighted.

**Detail:** The internal rules of the check cannot be determined from this
module's source (the SGM527 program is not staged). The check is not applied
when the school field is blank or when the multi-school selection has been
used.

**Related Stories:** US-002, US-003

---

## 3. School Selection

### BR-003: Entered School Must Exist in the School Table

**Rule:** A non-blank school number must match a record in the school table
(TBLSTR); otherwise the number is rejected.

**Business Impact:**
- Pass: the school name is shown in the school name area next to the number.
- Fail: "School selected does not exist." is displayed and the school field is
  highlighted.

**Related Stories:** US-003

### BR-004: Multi-School Selection via Cmd 02

**Rule:** Cmd 02 (Multi School) opens the multi-school selection screen
(SST632). If the user selects one or more schools there, the school number
field is blanked, locked against further entry, and its label changes to
"Multi-selected". If no school is selected, the field returns to normal entry
with the label "(Blank = all authorised schools)".

**Detail:** While the school field is locked, the single-school existence and
authorisation checks (BR-002, BR-003) are not run.

**Related Stories:** US-004

### BR-005: Blank School Means All Authorised Schools

**Rule:** If the school number is left blank, no school is recorded in the
batch work-file and the batch job receives an "all/multi" flag; the listing is
expected to cover all authorised schools.

**Detail:** Historically this program itself wrote every school in the school
table into the work-file when the field was blank; that block is now
commented out (see the Functional Specification, Technical Observations). The
school resolution for the blank case is therefore expected to happen inside
the batch report program SPM109JQ, whose source is not staged.

**Related Stories:** US-005

### BR-006: A Single Entered School Is Recorded in the Batch Work-File

**Rule:** On acceptance, if a single school number was entered, that school
number is written to a temporary member of the batch work-file (WRKDLC). The
control program creates the member before the screen opens, overrides the file
to it, and passes its name to the batch job, so the job receives exactly the
selected school scope.

**Related Stories:** US-009

---

## 4. Report Date (As-At Date)

### BR-007: Report Date As At Is Mandatory

**Rule:** The Report Date As At field is pre-filled with the current system
date and displayed as DD/MM/YYYY. It cannot be left blank.

**Business Impact:**
- Pass: the date is converted to internal YMD form and passed to the batch job.
- Fail: "Report date as at must not be blank !" is displayed and the date field
  is highlighted.

**Related Stories:** US-006

### BR-008: Report Date As At Must Be a Valid Calendar Date

**Rule:** The entered DD/MM/YYYY date must be a valid calendar date (checked by
the date-format utility SGM525).

**Business Impact:**
- Fail: "Report date as at must be in YYYYMM format." is displayed. Note: the
  stored message text says YYYYMM but the field and the check are DD/MM/YYYY;
  the message text is misleading (see Section 11).

**Related Stories:** US-006

### BR-009: Report Date As At Must Be Within the Permitted Year Range

**Rule:** The year of the as-at date must lie within the range enforced by the
year-range validation utility (DAT506).

**Business Impact:**
- Fail: the utility's own error message is displayed.

**Related Stories:** US-006

---

## 5. Report Selection

### BR-010: At Least One Report Must Be Selected

**Rule:** The user marks each required report option with the character X. At
least one of the two options (1. Details by School, 2. Summary By School, Item
Month) must be marked X. Both may be marked.

**Business Impact:**
- Fail: "At least one report must be selected." is displayed and both report
  fields are highlighted.
- A stored message "Please use 'X' only" exists in the program's message table
  but is never raised by this program (see Section 11).

**Related Stories:** US-007

---

## 6. Scheduled Run Date and Time

### BR-011: Blank Run Date and Run Time Means Immediate Run

**Rule:** If both Run at Date and Run at Time are blank/zero, no scheduling
validation runs and the job is submitted to run as soon as possible.

**Related Stories:** US-008, US-009

### BR-012: Run at Time Without Run at Date Is Rejected

**Rule:** The Run at Time may only be entered together with a Run at Date.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is displayed and the Run at Date field
  is highlighted. Note: this is the stored message shown for the condition
  "time entered, date blank" -- the message whose text matches this condition
  ("Run at Time can only be 0 if the Run at Date is blank.") is used for the
  opposite condition instead (BR-013). The pairing of messages to conditions
  appears swapped (see Section 11).

**Related Stories:** US-008

### BR-013: Run at Date Without Run at Time Is Rejected

**Rule:** The Run at Date may only be entered together with a Run at Time.

**Business Impact:**
- Fail: "Run at Time can only be 0 if the Run at Date is blank." is displayed
  and the Run at Time field is highlighted.

**Related Stories:** US-008

### BR-014: Run at Date Must Be a Valid Calendar Date in the Permitted Year Range

**Rule:** A non-blank Run at Date must be a valid calendar date (checked by
IDATE) and its year must be within the range enforced by DAT506.

**Business Impact:**
- Fail (invalid date): "Invalid Run at Date entered." is displayed and the Run
  at Date field is highlighted.
- Fail (year range): the utility's own error message is displayed.

**Related Stories:** US-008

### BR-015: Run at Date Cannot Be in the Past

**Rule:** The Run at Date must not be earlier than the current system date.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is displayed and the Run
  at Date field is highlighted.

**Related Stories:** US-008

### BR-016: Run at Time Must Be Valid and, for Today, Must Be in the Future

**Rule:** A non-blank Run at Time must be between 00:00:00 and 23:59:59 with
valid minutes and seconds. If the Run at Date is today, the time must be later
than the current system time.

**Business Impact:**
- Fail: "Invalid Run at Time entered." is displayed and the Run at Time field
  is highlighted.

**Related Stories:** US-008

---

## 7. Acceptance and Batch Submission

### BR-017: Accepting Writes the Selection and Returns

**Rule:** Cmd 07 (Accept Selections) performs final processing: in single-school
mode the entered school is written to the temporary work-file member (BR-006);
in multi-school or blank mode no work-file row is written. The program then
returns "ACCEPT" to the control program and exits.

**Related Stories:** US-009

### BR-018: The Report Is Always Submitted as a Batch Job

**Rule:** The control program always submits the report as a batch job named
SDO_RAS running the report program SPM109JQ, passing the as-at date, the two
report flags, the all/multi flag, and the work-file member name. An immediate
run is a batch job submitted with no schedule; a scheduled run is the same job
submitted with the entered date and time.

**Detail:** A commented-out line in the control program ("GOTO INTERACT")
indicates that a direct interactive run path existed in an earlier version.

**Related Stories:** US-009, US-010

### BR-019: The Job Queue Is Taken from a System Control Option

**Rule:** The control program obtains the target job queue name from control
option number 8228 via the menu option service (MENU16) and submits the job to
that queue.

**Related Stories:** US-009

### BR-020: Submission Status Is Displayed to the User

**Rule:** After submission, the job status message for job SDO_RAS is displayed
to the user (MSGJOBQ).

**Related Stories:** US-009

---

## 8. Leaving the Screen

### BR-021: Cancelling Cleans Up Without Submitting

**Rule:** Cmd 01 (Return) -- or any exit without acceptance -- returns "CANCEL"
to the control program. The control program then deletes the temporary work-file
member (ZAPMBR) and removes all file overrides (DLTOVR FILE(*ALL)). No batch
job is submitted.

**Related Stories:** US-010

---

## 9. Command Keys

| Key | Function |
|---|---|
| Cmd 01 | Return -- leave the screen; the temporary work-file member is deleted and no job is submitted |
| Cmd 02 | Multi School -- open the multi-school selection screen (SST632); the result locks the school field and shows "Multi-selected" |
| Cmd 07 | Accept Selections -- validate, write the school scope to the work-file, and return to the control program for batch submission |

---

## 10. Data Entities

| Business Entity | Physical File | Usage in S647 |
|---|---|---|
| Screen Control | MENUCTL | Chained at start-up for screen header and description texts |
| Menu Preference | MENUPRF | Chained by user ID to obtain the user's home school reference |
| School Table | TBLSTR | Single-school existence check and school name lookup |
| Batch Work-File | WRKDLC | Temporary member created by the CLP; the selected school number is written here on acceptance |
| Display File | SPM108FM | Selection screen (SCRN1) |

The files used by the batch report program SPM109JQ are not visible from this
module's staged source.

---

## 11. Known Gaps and Limitations

1. **SPM109JQ not staged.** The report program itself (report content, layout,
   and how it consumes the work-file and the all/multi flag) cannot be
   determined from this module's source.
2. **SGM527 not staged.** The exact rules of the user-to-school authorisation
   check cannot be determined from source code.
3. **Error message text mismatches.** The message "Invalid Run at Date
   entered." is shown for "time without date", "Run at Time can only be 0 if
   the Run at Date is blank." is shown for "date without time", and "Report
   date as at must be in YYYYMM format." is shown for an invalid DD/MM/YYYY
   date. The stored message "Please use 'X' only" is never raised.
4. **Header text mismatch.** The program title ("Studio RIA Sundries Listing")
   and the display-file screen text ("Event performance reporting selection
   screen") do not match the menu name "Studio Receipt In Advance Listing".
5. **PRINT capability declared on the display file** but never used (no
   printer file).
6. **Control option 8228 (job queue).** The value and maintenance of this
   option are outside this module's source.
7. Utilities MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, DAT505, DAT506, DATGET,
   DATCHG, IDATE, SGM525, SGM527, DATE10 and DAT507 are called but not all are
   staged with this module (see the Functional Specification, Appendix A).
