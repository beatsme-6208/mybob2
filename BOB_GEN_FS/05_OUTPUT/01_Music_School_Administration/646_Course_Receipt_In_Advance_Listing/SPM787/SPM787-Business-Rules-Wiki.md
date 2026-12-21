# Course Receipt In Advance Listing

## Business Rules Wiki

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Batch report program | SPM788JQ (job RA_RPT) |
| Screen | SPM787FM |
| Source staged folder | 01_SOURCE_FILE\SPM787CL_Course_Receipt_In_Advance_Listing |
| Document date | 2026-12-20 |

### 1. Purpose

This module lets a user request the Course Receipt In Advance report(s). On the
selection screen the user chooses:

- which school(s) the report covers (multi-select, one single school number,
  or the implicit set built by the multi-select),
- which of the two report formats to produce (details or summary),
- the report date "as at", and
- optionally a future date and time at which the report job should run
  (scheduling).

The interactive program only collects and validates the selections. It then
hands the selections to the CL wrapper, which submits the actual report
program (SPM788JQ) as a spooled job named RA_RPT, either immediately or
scheduled for the requested time.

### 2. Authorization and access control

- BR-01: The CL wrapper (SPM787CL) performs NO authorization call (no SGM580,
  no GETUSR) before invoking the interactive program. Access gating for this
  menu is not present in the staged source of SPM787CL.
- BR-02: On startup the interactive program chains the per-user menu
  preference record (file MENUPRF) on the user id of the job (user id read
  from the job's system descriptor space). If the record does not exist, a
  new one is created for the user. The resulting user number is kept and is
  used (together with the school number) as the chain key into the school
  table (TBLSTR).
- BR-03: A school authorization check (program SGM527, checking the sales
  team / staff file for user access to the selected school) was introduced on
  12-Jan-2012 and produces the screen message "You are not authorised to
  access this school." (error text 02). This check is COMMENTED OUT of the
  active code in the current source; only the school-existence branch of the
  school-validation sub-routine is active. See Section 10 (source
  observations) for the exact structure.
- BR-04: When the user returns from the multi-school selection WITHOUT any
  school selected, the selection field is set back to "blank = all" and the
  multiple-school flag is set to N (all schools); no school is written to the
  report workfile by this program in that case.

### 3. School selection rules

- BR-05: The user may select schools in exactly two ways:
  (a) Cmd 02 "Multi School" opens the multi-store selection program (SST632).
      If SST632 returns Y, at least one store was selected: the single-school
      number field is cleared, the school label displays "Multi-selected", and
      a write-protect indicator is set so the single-school entry path (and the
      single-school validation sub-routine) is bypassed for the run.
      If SST632 returns anything other than Y, the label displays "(Blank =
      all authorised schools)" and the multiple-school flag is set to N.
  (b) The user types a single school number into the School field.
- BR-06: The multiple-school flag (one character, passed to the CL wrapper and
  on to the batch report) carries: Y = a specific school set applies
  (single school entered, or the single-school write path executed), N = all
  schools. The flag is blanked at program start and is set by the program
  during the run (Y in the multi-select branch when SST632 returns Y, N in the
  no-selection branch and in the single-school write path).
- BR-07: Single-school validation (sub-routine CHKSTR, executed only when the
  write-protect indicator is off, i.e. not in multi-select mode):
  The chain key into the school table is the combination (user number, school
  number). If the chain fails (school not found for the key), the screen
  message "School selected does not exist." (error text 01) is displayed,
  indicator 21 is set (highlights the school field), and the screen is
  re-displayed. If the chain succeeds, the school name is taken from the
  school table and shown in the school label field. The commented-out SGM527
  branch (BR-03) would additionally reject schools the user is not authorised
  for; it is not active in the current source.
  NOTE (as-patched structure): after the 12-Jan-2012 patch, in the active
  code the school-table chain executes only in the branch where no school
  number has been entered; when a school number IS entered the sub-routine
  performs no check at all (see Section 10, observation S1). This is recorded
  exactly as the source reads.
- BR-08: When a single school number is entered (write-protect indicator off
  and school number not zero) the sub-routine WRTDTA writes that school number
  to the per-run workfile WRKDLC, but only if that school is not already
  present in the workfile (chain test first); the multiple-school flag is set
  to Y for the run. In multi-select mode (write-protect indicator on) this
  program writes nothing to the workfile itself; any workfile contents in
  that mode come from the multi-select program (SST632) -- SST632's own
  behaviour is not in this module's staged source.

### 4. Report format selection rules

- BR-09: Exactly two report formats exist, each with a single-character
  checkbox that may contain X or blank:
  1. Details by School, Base, Course - Unit
  2. Summary By School, Item Month
- BR-10: At least one of the two report checkboxes must contain X. If both
  are blank, the screen message "At least one report must be selected."
  (error text 03) is displayed, indicators 27 and 28 are set (highlight both
  checkboxes), and the screen is re-displayed. When at least one is X, the
  indicators are cleared.
- BR-11: The screen also carries the error text 04 "Please use 'X' only"; no
  active code path in SPM787 sets this message (the checkboxes are not
  format-checked to X in the active code). Recorded as present-but-unused in
  the source.

### 5. Report date "as at" rules

- BR-12: The report date as-at field (DD/MM/YYYY display) defaults to the
  current system date at program start.
- BR-13: The report date as-at must not be blank. If it is zero/blank, the
  message "Report date as at must not be blank !" (error text 09) is shown,
  indicator 26 is set (highlights the field), and the screen is re-displayed.
- BR-14: The report date as-at must be a valid DDMMYYYY date (checked by
  SGM525). If invalid, the message "Report date as at must be in YYYYMM
  format." (error text 10) is shown. Note: the message text says YYYYMM but
  the field is a full DD/MM/YYYY date; the message is reproduced verbatim
  from the source screen constants. Indicator 26 is set and the screen is
  re-displayed.
- BR-15: The report date as-at must be within the acceptable year range
  (checked by DAT506). If out of range, indicator 26 is set and the screen is
  re-displayed (the year-range error text comes from DAT506 itself; DAT506's
  staged source is not in this module, so its exact message is Unable to
  determine from source code).
- BR-16: After validation the date is normalized to YYYYMMDD numeric form and
  passed to the CL wrapper (which passes it to the batch report as the "as
  at" date).

### 6. Schedule (run at date / run at time) rules

- BR-17: If BOTH the run at date and run at time are left zero/blank, the
  report job is submitted immediately (no scheduling).
- BR-18: If a run at date is entered, the run at date must be non-blank
  (when the time is non-zero but the date is blank): message "Invalid Run at
  Date entered." (error text 05), indicator 31 set (highlights the date
  field), screen re-displayed.
- BR-19: The run at date must be a real calendar date (checked by IDATE in
  system format). If not: error text 05, indicator 31, re-display.
- BR-20: The run at date must be within the acceptable year range (checked by
  DAT506). If not: the error message returned by DAT506 is displayed,
  indicator 31, re-display (DAT506 message text Unable to determine from
  source code).
- BR-21: The run at date must not be before the current system date
  (compared century then date). If it is in the past: message "Run at Date
  cannot be before Current Date." (error text 06), indicator 31, re-display.
- BR-22: If a run at date is entered, the run at time must not be zero:
  message "Run at Time can only be 0 if the Run at Date is blank."
  (error text 07), indicator 32 set (highlights the time field), re-display.
- BR-23: The run at time must be within 000000 to 235959 (HH:MM:SS display).
  If out of range: message "Invalid Run at Time entered." (error text 08),
  indicator 32, re-display.
- BR-24: The run at time must have minutes and seconds components each not
  greater than 59. As written in the source, the "minutes" test value is the
  whole run-at-time value divided by 100 (i.e. the hours-and-minutes part as
  a number) and the "seconds" test value is the whole run-at-time value as
  entered; both are tested <= 59. Observable consequence: with a run at date
  entered, only time values of 59 or less numerically pass both tests (see
  Section 10, observation S2). If a test fails: error text 08, indicator 32,
  re-display.
- BR-25: If the run at date equals today, the run at time must not be earlier
  than the current system time. If it is: error text 08, indicator 32,
  re-display.

### 7. Accept / cancel behaviour

- BR-26: Cmd 01 (Return key) on the screen cancels the request: the cancel
  code is set to CANCEL and the interactive program ends. The CL wrapper then
  deletes the per-run workfile member (ZAPMBR) it had created, releases all
  file overrides, and ends without submitting any report job.
- BR-27: Cmd 07 (Accept Selections key) accepts: the interactive program
  writes the selected school to the workfile per BR-08 (if applicable), sets
  the cancel code to ACCEPT, and ends. The CL wrapper then submits the report
  job.
- BR-28: The interactive program is a screen loop: after each display it
  re-validates all fields (BR-07 through BR-25); any failed validation sets
  the relevant highlight indicator and re-displays the screen. The per-field
  error highlight indicators (26, 27, 28, 31, 32) are reset before each
  re-display, so only the current failure is highlighted.

### 8. CL wrapper behaviour (SPM787CL)

- BR-29: Before invoking the interactive program the CL wrapper:
  (a) calls MBRGET to obtain a free workfile member name,
  (b) calls ADDMBR to add that member to the workfile WRKDLC, and
  (c) overrides WRKDLC to that member (OVRDBF), so all workfile activity of
  the run (and later the batch job) is isolated in one member.
- BR-30: The CL wrapper calls the interactive program with: report date as-at
  (defaulted to 0/blank by the CLP), report 1 flag, report 2 flag,
  multiple-school flag, run at date, run at time, and a cancel/accept code
  output.
- BR-31: If the interactive program returns CANCEL (BR-26), the CL wrapper
  deletes the workfile member (ZAPMBR), releases all overrides (DLTOVR
  FILE(*ALL)) and ends.
- BR-32: If the interactive program returns ACCEPT, the CL wrapper:
  (a) looks up system option 8228 (via MENU16) to obtain the job queue name
      for the report (the CLP comment labels the option "the name of the
      JOBQ"; the program actually stores the returned alarm-queue-name field
      of the option table in the job queue variable -- recorded as written,
      see Section 10 observation S5),
  (b) converts the numeric report date to its character form,
  (c) submits the report program SPM788JQ as job RA_RPT with parameters:
      report date as at (character), report 1 flag, report 2 flag,
      multiple-school flag, and the workfile member name.
- BR-33: If the run at date was zero, the job is submitted to the job queue
  immediately. If the run at date was non-zero, the job is submitted to the
  same job queue but SCHEDULED (SCDDATE/SCDTIME) for the entered date and
  time.
- BR-34: After submission the CL wrapper calls MSGJOBQ to notify the user's
  job queue about job RA_RPT, releases all file overrides (DLTOVR FILE(*ALL))
  and ends. The batch job later picks up its own workfile member by name
  (passed as a parameter), so releasing the override in the interactive job
  does not affect the batch job.

### 9. Batch report handoff

- BR-35: The actual listing is produced by SPM788JQ, a spooled job named
  RA_RPT. SPM788JQ's source is not staged; its report layout, selection
  logic, and spool files are Unable to determine from source code.

### 10. Screen messages and constants (verbatim from source)

Screen constants (display file SPM787FM + program constant area):

Title (TTL 01): Receipt-In-Advance Listing
Control-line descriptions (DSC):
  01: (Blank = all)
  02: (Blank = all authorised schools)
  03: Multi-selected
Error texts (ERR):
  01: School selected does not exist.
  02: You are not authorised to access this school.
  03: At least one report must be selected.
  04: Please use 'X' only
  05: Invalid Run at Date entered.
  06: Run at Date cannot be before Current Date.
  07: Run at Time can only be 0 if the Run at Date is blank.
  08: Invalid Run at Time entered.
  09: Report date as at must not be blank !
  10: Report date as at must be in YYYYMM format.

Screen layout (24 x 80, from SPM787FM.DSPF):
  Row 1: title (receipt-in-advance listing name), control centre indicator,
         current system date, current system time
  Row 2: error message line
  Row 6: School.....: [3-digit school number] [school label]
  Row 9: Report Date As At: [DD/MM/YYYY]
  Row 12-14: Report(s) Include  (X) [1. Details by School, Base, Course -
            Unit]  [2. Summary By School, Item Month]
  Row 18: Run at Date.......: [DD/MM/YYYY]
  Row 19: Run at Time.......: [HH:MM:SS]
  Row 23: help: Cmd 01 = Return | Cmd 02 = Multi School |
         Cmd 07 = Accept Selections

The display file header comment reads "Event performance reporting selection
screen"; this is a carry-over from an earlier version of the screen and does
not match the current menu name. Recorded as source observation S6.

### 11. Source observations (patched code, recorded as found)

- S1 (school validation bypass): The 12-Jan-2012 patch (TAYLH) commented out
  the school-number-branches and the SGM527 authorization call inside the
  school-validation sub-routine. In the resulting active code the school-table
  existence chain sits inside the "school number is zero" branch, so:
  entering a school number performs NO validation (existence or
  authorization), while a blank school number attempts the chain and, since a
  zero school number is not a valid school key, will display error text 01.
  The sub-routine's header comment ("validates if store number entered exist
  in TBLSTR") no longer matches the active logic. Recorded exactly as the
  source reads; business intent is Unable to determine from source code.
- S2 (run-at-time tests): The minutes test divides the whole HHMMSS value by
  100 and compares to 59; the seconds test compares the whole HHMMSS value to
  59. Any time whose value exceeds 59 (i.e. effectively any real clock time)
  fails with error text 08. Recorded exactly as the source reads; business
  intent is Unable to determine from source code.
- S3 (dead branch in workfile sub-routine): A "tlh--"-marked line (active,
  column 7 is not a comment) opens a branch "school number = 0" inside the
  single-school write path that sets the multiple-school flag to N. It is
  unreachable (the enclosing branch requires the school number to be
  non-zero) and the flag is already N at that point. Recorded as found.
- S4 (MSGJOBQ job-name literal): The CL wrapper passes the job-name string
  'RA_Rpt   ' (4 trailing blanks) in one call form and 'RA_Rpt    ' (5
  trailing blanks, 11 characters -- one beyond the 10-character job name) in
  the other. Minor inconsistency; recorded as found.
- S5 (option 8228 mapping): The CLP comment says option 8228 determines "the
  name of the JOBQ"; the option-table field received and used is the field
  labelled alarm-queue-name in the MENU16 parameter list. Recorded as
  written; which physical job queue ends up selected depends on the MENU16
  option-table layout (Unable to determine from source code).
- S6 (screen header): Display file header comment says "Event performance
  reporting selection screen" (see Section 10).
- S7 (user preference): When the user has no menu-preference record, the
  program adds one (Z-ADDMENUSR); the indicator that confirms the add is not
  subsequently tested. If the user number is zero (record could not be
  created), the program continues with a zero user number as part of the
  school chain key. Recorded as found.
- S8 (SCHUAL file): A sales-team/staff file (SCHUAL) appears in a commented-out
  file specification (column 7 = * with a change marker in the sequence
  area); no active code opens or chains it. It is part of the disabled SGM527
  authorization design (BR-03).

### 12. Modification history (from source comments)

| Date | Who | Change |
|---|---|---|
| 30-Jun-2004 | Janice Tay | Original program (CLP, RPG, screen) |
| 04-Apr-2006 | TAYLH | Add flag MTRNUM to indicate multi school selected or blank for all schools (N = all, Y = multi selected); single-school flag set to N when no school selected; MTRNUM blanked at start |
| 11-Jan-2012 | TAYLH | Include check for sales team/staff file (SCHUAL) for user access stores -- SGM527 authorization check added |
| 12-Jan-2012 | TAYLH | Patched the school-validation sub-routine: school-number branches and the SGM527 call commented out; see observation S1. Commented-out block also references an earlier loop over the school table writing all schools of the user's key to the workfile (no longer active) |
