# Miscellaneous Receipt Listing -- Business Rules Wiki

Program: SPM796 (selection screen) with controller SPM796CL. Batch listing job: SPM797JQ.
Source: staged members SPM796CL.CLP, SPM796.RPG (716 lines), SPM796FM.DSPF.

## 1. Purpose

The Miscellaneous Receipt Listing menu lets a user produce printed listings of miscellaneous
receipt (miscellaneous charge) records:

- a Detail miscellaneous listing and/or a Summary miscellaneous listing,
- for a chosen school scope (one school, all schools, or several schools selected at once),
- for a chosen misc code scope (one code, all codes, or several codes selected at once; exam
  grade codes are also accepted and treated as misc charge receipts -- added 11/11/2014),
- for a chosen report date range (date from / date to),
- printed immediately as a batch job, or scheduled to run at a later date and time.

The screen only collects and validates the selection. On accept, the selections are written to
two private working files (schools, misc codes) that belong to the signed-in user, and the batch
listing program SPM797JQ is submitted to the configured print job queue with those selections.
The actual printing is done by the batch job, not by this screen.

## 2. Access and Authorization

- At entry, the controller (SPM796CL) retrieves the signed-in AS/400 user ID and calls the
  access check program SGM580 with:
  - user group 'SCH' (school),
  - minimum access level 1,
  - program name 'SPM796' (matches the module program name; no variation).
- If SGM580 returns a cancel code other than 'OK', the controller ends the program immediately.
  No message is raised by the controller itself; the failure presentation is handled by SGM580
  (not part of this module's source).
- On success, SGM580 returns the JDA user number, the user access level, and a school number.
  The user number is used for all later authorization checks and is passed to the batch job.
- School-level authorization:
  - When a specific school is entered by typing, the program checks the school exists in the
    school master and then calls the authorized-school-access check SGM527 with the user number
    and the school. If the result is not 'Y' (OK), the screen shows
    "You are not authorised to access this school." and the school field is locked until the
    selection is redone through a selection command.
  - When the report covers all schools (school left blank), the program scans the entire school
    master and includes only the schools for which SGM527 returns 'Y' for this user.
- Change history note: the 11/01/2012 change originally also checked a sales team/staff user
  access file (SCHUAL) for users with store access. In the current source that file and both of
  its checks exist only as commented-out (inactive) code; the active check is SGM527. See
  Change History.

## 3. Screen and Input Rules

- One screen, 24 rows x 80 columns. Header shows the program reference 'SPM796', the title
  "Miscellaneous Receipt Listing Printing", the current date and the current time.
- Input fields:
  - Date From (day/month/year, 4-digit year),
  - Date To (day/month/year, 4-digit year),
  - Run at Date (day/month/year, 4-digit year),
  - Run at Time (hh:mm:ss),
  - Misc Code (number, zero decimals) with its description displayed beside it,
  - School (number) with the school name displayed beside it,
  - Detail Miscellaneous Listing option,
  - Summary Miscellaneous Listing option.
- Option fields are selected by typing X (see Printing Option Rules).
- Descriptive text next to a number field is display-only; the user types numbers only.
- After an error, the affected field is locked (write-protected) so the user must correct it via
  the indicated method before the report can be accepted.

## 4. School Selection Rules

- A school can be entered by typing a school number, left blank, or chosen through the school
  multi-selection screen (Cmd 02). Cmd 03 opens the same school selection screen (the source
  comment labels it "Cmd 03 = Select Nisc Code" [sic], but the code calls the school selector;
  reported as-is -- see Source Observations in the Functional Specification).

- Direct entry (typed school number):
  - The school must exist in the school master, otherwise "School selected does not exist." is
    shown and the school field is locked.
  - The school must be one the user is authorized for (SGM527 returns 'Y'), otherwise
    "You are not authorised to access this school." is shown and the school field is locked.
  - When valid, the school name is displayed beside the number.
  - Validation repeats on every screen pass while the field remains editable.

- Blank school:
  - If no multi-selection was used: the description shows "Blank = all schools"; on accept the
    report covers every school the user is authorized for (see Access and Authorization).
  - If the school multi-selection returned a selection: the number is forced blank, the
    description shows "Selected authorised schools", and the school field is locked. The report
    covers exactly the schools selected in the multi-selection screen (that screen maintains the
    school working file itself; SPM796 does not re-derive it in this mode).
  - If the multi-selection was cancelled: the number is blank and the report falls back to all
    schools the user is authorized for.

- Multi-selection (Cmd 02):
  - Opens the school multi-selection screen (subprogram SST632).
  - Returns: selection made, cancelled, or blank.
  - Selection made: as "Blank school" above (locked field, exact selection).
  - Cancelled: treated as blank/all (description blank until the next pass shows the all-schools
    text).
  - Blank return: if no school number is on the screen the description shows "Blank = all
    schools"; if a school number is present it is validated against the school master as with
    direct entry (school must exist, else "School selected does not exist." and the field is
    locked).

## 5. Misc Code Selection Rules

- A misc code can be entered by typing a code number, left blank, or chosen through the misc
  code multi-selection screen (Cmd 04, subprogram SPM731).

- Direct entry (typed misc code):
  - The code must exist in the misc charge code master, OR be an exam grade number (exam grade
    codes are accepted as misc charge receipts -- change of 11/11/2014).
  - If the code is not found in the misc master, the program checks the exam grade tables. If it
    matches an exam grade number, the code is accepted and the exam grade description is shown.
  - If it matches neither, "Misc Code does not exist, please check !" is shown and the misc
    code field is locked until corrected.
  - When valid, the code description (misc description or exam grade description) is displayed.
  - Internal classification passed to the batch listing: department 34 for ordinary misc codes,
    department 32 for exam grade codes.

- Blank misc code:
  - If no multi-selection was used: the description shows "PRINT ALL RECORDS" on the first pass
    and "Blank = All Misc Code" after a cancelled multi-selection; on accept the report covers
    every misc code in the misc master (department 34) plus every exam grade number (department
    32).
  - If the misc multi-selection returned a selection: the number is forced blank, the
    description shows "Selected MULTIPLE Misc Code", and the field is locked. The report covers
    exactly the codes selected in the multi-selection screen (that screen maintains the misc
    working file itself; SPM796 does not re-derive it in this mode, and the exam-grade load is
    not run in this mode).
  - If the multi-selection was cancelled: the number is blank and the report falls back to all
    misc codes plus all exam grade numbers.
  - Note: on a cancelled multi-selection the source proceeds to re-validate the code on screen
    against the misc master with whatever code value is present; when the screen holds no code
    the chain is attempted with a blank key. The outcome of that chain cannot be determined
    from this source (see Unable to Determine).

- Multi-selection (Cmd 04):
  - Opens the misc code multi-selection screen (subprogram SPM731).
  - Returns: selection made, cancelled, or blank (same three-way pattern as the school
    selector).

## 6. Report Date Range Rules

- Date From and Date To are both mandatory:
  - "Date from must not be blank !"
  - "Date to must not be blank !"
- Both must be valid calendar dates in day/month/year format ("Invalid Date !").
- Both must fall within the acceptable year range (checked by a shared date utility; on failure
  the utility's own message is displayed).
- Date To must not be earlier than Date From ("Date To must be later than Date From !").
- Future date rule (change of 02/02/2009): Date To may be later than today ONLY if a Run at
  (schedule) date was entered AND Date To is on or before that schedule date. If Date To is
  later than today and no schedule date is given (or it is later than the schedule date),
  "Date To not allowed for date Later than Schedule Date!" is shown and the date fields and the
  run-at date field are locked.
- History note: earlier "report date must not be after today" checks for both dates exist in the
  source as commented-out code and are inactive; the schedule-date rule above is the active
  rule.

## 7. Printing Option Rules

- At least one of the two options must be selected:
  "Please Select at least one option !" (both option fields are locked until one is chosen).
- An option may only be selected by typing X:
  "Please Select by 'X' only !" (the offending option field is locked until corrected).
- Both options may be selected at the same time (the source imposes no restriction).
- On accept, the two flags (detail listing, summary listing) are passed to the batch job, which
  produces the selected listing(s).

## 8. Run At (Scheduling) Rules

- If both Run at Date and Run at Time are blank, the job is submitted for immediate run.
- If a schedule is requested, both fields must be entered and are validated:
  - Run at Date blank but Run at Time entered: "Invalid Run at Date entered."
  - Run at Date must be a valid date in day/month/year format ("Invalid Run at Date entered."
    on failure, or the shared date utility's own message for year-range failure).
  - Run at Date cannot be before today: "Run at Date cannot be before Current Date."
  - Run at Time is required when a Run at Date is entered: "Run at Time can only be 0 if the
    Run at Date is blank."
  - Run at Time must be a valid hh:mm:ss value: a number between 0 and 23:59:59, with minutes
    not greater than 59 and seconds not greater than 59; otherwise
    "Invalid Run at Time entered."
  - If the Run at Date is today, the Run at Time must be after the current system time,
    otherwise "Invalid Run at Time entered."
- Interaction with the report range: a Date To later than today is only accepted when the
  schedule date is on or after that Date To (see Report Date Range Rules).

## 9. Accept, Submit and Cancel Rules

- Return (Cmd 01):
  - No report is produced.
  - The controller deletes the user's two private working-file members and removes the file
    overrides, leaving no trace of the (unsubmitted) selection.
- Accept Print (Cmd 07), after all validations pass:
  1. Selections are written to the user's private working files:
     - schools: the entered school, the multi-selected schools, or all schools the user is
       authorized for (per the School Selection Rules);
     - misc codes: the entered code (department 32 or 34), the multi-selected codes, or all
       misc codes plus all exam grade numbers (per the Misc Code Selection Rules).
  2. The controller looks up the configured print job queue name from system option 8228
     (via the shared option-lookup program MENU16).
  3. The batch listing program SPM797JQ is submitted as a batch job to that job queue, passing
     the user number, date from, date to, the detail/summary flags, and the private working-file
     member name so the batch job reads exactly this user's selections.
  4. If a Run at Date and Run at Time were entered, the job is scheduled to start at that date
     and time; otherwise it is released to the job queue for immediate processing.
  5. A confirmation message about the submitted job is displayed (shared message program
     MSGJOBQ).
- Working-file members are created at entry (one private member per user in each working file).
  On Return they are deleted by the controller. On accept they are left in place for the batch
  job; whether the batch job itself deletes them afterwards cannot be verified from this
  module's source (SPM797JQ source not available).

## 10. Error Messages (verbatim from source)

On-screen messages held in the program's message table (item number in brackets):

| # | Message (verbatim) | Raised when |
|---|---|---|
| 01 | Please input School ! | Defined, not raised anywhere in the current source |
| 02 | Invalid Run at Date entered. | Run at Date blank while Run at Time entered, or Run at Date not a valid date |
| 03 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date entered but Run at Time blank |
| 05 | Invalid Run at Time entered. | Run at Time out of range, minutes/seconds greater than 59, or (for today) not after the current time |
| 06 | Year/Month must be in YYYYMM format. | Defined, not raised in the current source |
| 07 | Please Select at least one option ! | Neither Detail nor Summary selected |
| 08 | Please Select by 'X' only ! | An option field contains something other than blank or X |
| 09 | Date from must not be blank ! | Date From is blank |
| 10 | Invalid Date ! | Date From or Date To is not a valid calendar date in dd/mm/yyyy form |
| 11 | Date to must not be blank ! | Date To is blank |
| 12 | Date To must be later than Date From ! | Date To earlier than Date From |
| 13 | Date To not allowed for date Later than Schedule Date! | Date To later than today without a schedule date, or later than the schedule date |
| 14 | (blank text) | Defined, unused |
| 15 |  PRINT ALL RECORDS | Not an error: used as the on-screen misc-code description when all misc codes apply |
| 16 | Misc Code not exist, please check ! | Defined, not raised (message 19 is used instead) |
| 17 | School selected does not exist. | Entered/selected school not in the school master |
| 18 | You are not authorised to access this school. | SGM527 access check failed for the entered school |
| 19 | Misc Code does not exist, please check ! | Entered code in neither the misc master nor the exam grade tables |

In addition, the shared date utilities (SGM525, DAT506, IDATE) can produce their own messages
for date/year-range failures; the year-range utility's message text is displayed verbatim on the
screen when it flags a date.

An additional numeric field labelled 'ExamGrade#' (defined in the staged copy with a
50-position, 6-decimal size, under the 11/11/2014 change marker) is not referenced anywhere
in the staged code, and its definition line carries an anomalous specification character in
the staged copy. Its purpose is Unable to determine from source code.

## 11. Change History (from source headers and line markers)

From the program header (SPM796.RPG):

- 12/04/2004, TeeCH -- original program: "Print School Miscellaneous Detail Screen".
- 08/12/2008, TeeCH -- "Additional printing options." (the source does not identify exactly
  which options this change introduced).
- 02/02/2009, TeeCH -- "To check schedule date against report print date. Allow for future
  date printing if is before and on schedule run date." (the active future-Date-To rule).
- 11/01/2012 (header shows 110112), TAYLH -- "Include check for sales team/staff file for user
  access stores".
- 11/11/2014 (header shows 121114), TAYLH -- "Add Exam Misc charge rec in list for printing".

Line-level change markers (fixed-format sequence-area markers; reported as-is):

- Marker 11012 (11/01/2012 change):
  - File specification for the sales team/staff user access file (SCHUAL) exists but is
    commented out (inactive) in the current source.
  - In the school validation: the active call to the authorized-school-access check SGM527
    (single school) is part of this change; the original chain to the SCHUAL file and its
    not-found handling (3 lines) are commented out and inactive.
  - In the all-schools scan: the active per-school SGM527 authorization filter is part of this
    change; the original SCHUAL chain (2 lines) is commented out and inactive.
- Marker 12114 (11/11/2014 change):
  - File specifications added: school-group relation (SCHGLRL1), exam master by group
    (SGMEXML2), exam grade detail (SGMGRDL2).
  - Exam grade validation of a typed misc code (CHKEXM subprocedure) and exam grade load for
    all-code selection (GETEXM subprocedure).
  - Internal department classification: 34 for ordinary misc codes, 32 for exam grade codes,
    passed to the batch listing.
  - Message-table item 50 (exam grade number field) added.
- The header date "121114" and the line markers "12114" differ by one digit (reported as-is;
  both read as 11/11/2014).

Commented-out code inventory (col-7 '*' lines and legacy C* / C** comment lines):

- Two initialisation lines superseded by the 02/02/2009 approach (a pre-fill of the run-at
  date field from the system date, and a zero-initialisation of the internal 6-digit run-at
  date).
- Two "report date must not be after today" checks (one for Date From, one for Date To) --
  replaced by the schedule-date rule.
- School validation: chain to the SCHUAL sales team/staff file plus its not-found handling and
  a related field-unlock line (3 lines total, inactive).
- All-schools scan: chain to the SCHUAL file plus its found-check line (2 lines, inactive).
- A stray ENDIF comment in the selection-write section references the wrong indicator number
  (reported as-is; no effect).

## 12. Unable to Determine

- Behavior of the batch listing program SPM797JQ, including the report layout and whether it
  deletes the working-file members after the batch run. Source not available.
- The misc code multi-selection screen SPM731: its return values beyond the Y/N/blank pattern,
  and whether it writes selected codes into the misc working file. Source not available.
  Consequently the effective outcome of cancelling that screen cannot be fully determined: the
  source then re-validates the code on screen, and when no code is present it attempts a lookup
  with a blank key whose result is not determinable from this source.
- SGM580's on-screen behavior on authorization failure (the controller simply ends the program
  when the cancel code is not 'OK').
- What the menu control file (MENUCTL) contributes: the program chains it at entry, but no
  MENUCTL field is referenced anywhere in the staged code (its fields are externally
  described; the file definition is staged but no usage is visible). Unable to determine
  from source code.
- The purpose of the print-file attribute on the display file: no output specification in the
  selection program references it; the actual listings are produced by the batch program.
- Which specific options the 08/12/2008 "Additional printing options" change introduced.

## Appendix A -- Dependencies

### Programs called by SPM796CL (controller)

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program name 'SPM796') | Available (staged) -- _SUBPROGRAMS (SGM580.rpg, SAVED) |
| MBRGET | Obtain next available working-file member name (MBRROLL counter per its staged source) | Available (staged) -- _SUBPROGRAMS (MBRGET.rpg, SAVED) |
| ADDMBR | Add a member to a working file (called twice, one per file) | Available (staged) -- _SUBPROGRAMS (ADDMBR.clp, SAVED) |
| SPM796 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | System option lookup (option 8228 returns the print job queue name); chains the system options file by option number per its staged source | Available (staged) -- SST930 module folder (MENU16.rpg, real content) |
| SPM797JQ | Batch miscellaneous receipt listing job | Not found |
| MSGJOBQ | Display the submitted-job confirmation message | Available (CTLSRC) |
| ZAPMBR | Delete a working-file member (called twice, on Return) | Available (staged) -- _SUBPROGRAMS (ZAPMBR.clp, SAVED) |

### Subroutines called by SPM796 (RPG subroutine calls, not program calls)

| Name | Purpose | Availability |
|---|---|---|
| DATGET | Retrieve the system date | Available (staged) -- _SUBPROGRAMS (DATGET.clp, SAVED) |
| DATCHG | Date format conversion (SYS to YMD) | Available (CTLSRC) -- live path recorded in the staged stub; the staged copy is a 3-line placeholder |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (dd/mm/yyyy to yyyy/mm/dd) | Available (CTLSRC) |
| DAT505 | 8-digit date to 6-digit date conversion | Available (staged, CTLSRC per _SUBPROGRAMS README) |
| DAT506 | Date year-range validation | Available (staged) |
| IDATE | Date validity check | Available (staged) |
| SGM525 | Calendar date validity check (dd/mm/yyyy) | Available (staged) -- _SUBPROGRAMS (SGM525.rpg, SAVED) |
| SGM527 | Authorized school access check (user + school, returns Y/N); per its staged source it reads the direct user-to-school rows (SCHUAL) with a sales-area fallback (MKTSLP) and school-active flag (TBLSTX) | Available (staged) -- _SUBPROGRAMS (SGM527.rpg, SAVED) |
| SST632 | School multi-selection screen (writes selected schools to WRKDLC; applies SGM527 authority filtering per its staged README note) | Available (staged) -- _SUBPROGRAMS (SST632.rpg, SAVED) |
| SPM731 | Misc code multi-selection screen | Not found |

### Files used by SPM796 (RPG)

| File | Purpose | Availability |
|---|---|---|
| SPM796FM | Display screen (also declares a print file; not referenced by any output specification) | Available (SCSRC) -- staged with this module |
| MENUCTL | Menu control file, chained at entry; no MENUCTL field is referenced anywhere in the staged SPM796 code -- contribution Unable to determine from source code | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| WRKDLC | Working file: selected schools (per-user private member) | Working file (system) |
| WRKDPT | Working file: selected misc codes / exam grade numbers (per-user private member) | Working file (system) |
| SGMMSH | Misc charge code master (code and description) | Not found (file source not staged) |
| TBLSTR | School master (number and name) | Available (staged) -- TBLSTR.pf in _SUBPROGRAMS |
| SCHGLRL1 | School-group relation records (exam-related groups; added 11/11/2014) | Not found (file source not staged) |
| SGMEXML2 | Exam master by group (added 11/11/2014) | Not found (file source not staged) |
| SGMGRDL2 | Exam grade detail (grade number and description; added 11/11/2014) | Not found (file source not staged) |
| SCHUAL | Sales team/staff user access file (file specification commented out in source; 11/01/2012) | Available (staged) -- SCHUAL.pf in _SUBPROGRAMS; inactive in this program's source |

### Files used by SPM796CL

| File | Purpose | Availability |
|---|---|---|
| WRKDLC | Member added, overridden, and (on Return) deleted | Working file (system) |
| WRKDPT | Member added, overridden, and (on Return) deleted | Working file (system) |

### Notes

- Availability marks are based on the staged source in 01_SOURCE_FILE and the known CTLSRC /
  MMSRC always-available inventory; no live library search was performed for this build.
- SGM525, SGM527, SST632, SGM580, MBRGET, ADDMBR, ZAPMBR, DAT505, DAT506, IDATE and DATGET
  are staged with real content in 01_SOURCE_FILE\_SUBPROGRAMS (MENU16 is staged in the
  SST930 module folder). SGM526 is staged there as well but only as a 3-line placeholder
  and is not called by this module.
- SPM797JQ and SPM731 have no staged source anywhere in 01_SOURCE_FILE.
