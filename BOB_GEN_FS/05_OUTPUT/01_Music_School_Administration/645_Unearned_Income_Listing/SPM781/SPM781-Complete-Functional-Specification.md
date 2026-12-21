# Unearned Income Listing -- Complete Functional Specification

Module S645 | Primary program SPM781 | Controller SPM781CL | Display file SPM781FM | v2 Business View

---

## 1. Overview

### 1.1 Purpose

The **Unearned Income Listing** module allows an authorised user to define and submit a batch run of the unearned income reports. On one selection screen the user chooses:

- the school scope: one school, several schools (multi-school selection), or all schools,
- the report date "as at" (defaults to the current system date),
- which report(s): Details By School, Invoice#, Item Month and/or Summary By School, Item Month,
- optionally a run at date and time, so the report job runs immediately or later as a scheduled job.

On acceptance, the controller (SPM781CL) submits a batch job named **UI_RPT** running program **SPM782JQ** to the job queue defined by menu option 8228. The report layout itself is produced by SPM782JQ and is outside the scope of this specification.

### 1.2 Scope

In scope: the selection screen program (SPM781), its controller (SPM781CL), the display file (SPM781FM), and the observable contracts of the programs it calls (SST632, SGM525, SGM527, and the shared date/menu utilities, whose staged sources were reviewed where available).

Out of scope: the batch print program SPM782JQ and its report formats (source not staged).

### 1.3 Actors

- **Report user** -- signs on and runs the selection screen.
- **System** -- enforces per-school authorization and schedules/submits the batch job.

### 1.4 Entry

The program is entered from the menu (menu id cannot be determined from staged source). The controller runs first; it creates a private work file member, calls the selection program, then either cancels or submits the batch job.

## 2. Access and Authorization

- **The controller SPM781CL performs no program-level authorization call.** It contains no SGM580 call and no GETUSR call. This is a deliberate deviation from the SGM580 pattern used by most listing CLPs in this system; it is documented as found.
- Authorization is enforced **per school** inside the selection program:
  - An entered school number must exist in the school (store) table (TBLSTR, keyed by school number); otherwise error 01.
  - The shared school-authorization check SGM527 is then called with the user number and school number. If it does not return "Y", error 02 ("You are not authorised to access this school.") is raised.
- **SGM527 contract (staged source reviewed):** returns "Y" when either
  1. an explicit user/school record exists in the school-user authorization file (\*SCHUAL), or
  2. the user has a chain-type ("C") entry in the sales team/staff file (MKTSLP) and the school's cross-reference record (TBLSTX) is flagged accessible ("Y").
  Region, district and store-type checks exist in SGM527 but are commented out of the current source; only the chain-type check is active.
- The multi-school selector (SST632) lists only schools whose cross-reference flag is accessible and which pass the shared authorization check (SGM527), so the multi-school path is restricted to the same accessible set.
- The user number used for the authorization check is resolved on entry: the per-user menu preference record (MENUPRF) is chained by user id; if found, the user number stored in that record is used; if not found, a zero user number is used (which makes the authorization check fail for every specific school, error 02).

## 3. Screen Layout (SPM781FM, record SCRN1, 24 x 80)

| Row | Col | Element | Type | Description |
|---|---|---|---|---|
| 1 | 3 | literal "SPM781" | O | program id, white |
| 1 | 20 | Centre title (CTLCTR) | O | menu centre title (40 chars, white) |
| 1 | 65 | literal "Date:" | O | white |
| 1 | 71 | System date (SCDATE) | O | DD/MM/YYYY with century, high yellow underline |
| 2 | 20 | Screen title (TITLE) | O | "Unearned Income Listing" (40 chars, white) |
| 2 | 65 | literal "Time:" | O | white |
| 2 | 71 | System time (TIME) | O | HH:MM:SS, high yellow underline |
| 6 | 10 | literal "School.....:" | O | white |
| 6 | 23 | School number (WTRNUM) | B | 3-digit, zero-decimal, edited Z |
| 6 | 28 | School name (WTRNAM) | O | 40 chars; pink underline when no multi-selection |
| 9 | 10 | literal "Report Date As At:" | O | white |
| 9 | 30 | Report date as at (WASDT) | B | 8-digit DD/MM/YYYY |
| 12 | 10 | literal "Report(s) Include" | O | white |
| 13 | 29 | literal "(X)" | O | white |
| 13 | 30 | Report 1 flag (WREP1) | B | 1 char |
| 13 | 33 | literal "1. Details By School, Invoice#, Item Month" | O | green |
| 14 | 30 | Report 2 flag (WREP2) | B | 1 char |
| 14 | 33 | literal "2. Summary By School, Item Month" | O | green |
| 18 | 10 | literal "Run at Date.......:" | O | white |
| 18 | 30 | Run at date (WWRUND) | B | 8-digit DD/MM/YYYY |
| 18 | 42 | literal "(DD/MM/YYYY)" | O | white |
| 19 | 10 | literal "Run at Time.......:" | O | white |
| 19 | 30 | Run at time (WRUNTM) | B | 6-digit HH:MM:SS |
| 19 | 42 | literal "(HH:MM:SS)" | O | white |
| 21 | 10 | Error message (ERROR) | O | 60 chars, blinking |
| 22 | 2 | Control string (CTLSCR) | O | 78 chars, white |
| 23 | 2 | literal "Cmd 01 = Return" | O | white |
| 23 | 26 | literal "Cmd 02 = Multi School" | O | white |
| 23 | 54 | literal "Cmd 07 = Accept Selections" | O | white |

Screen attributes: KEEP, BLINK, PRINT, CHGINPDFT(CS), MSGLOC(24), CF01/CF02/CF07. The DDS record text is "Event performance reporting selection screen" (verbatim; appears to be legacy copy from another screen).

## 4. Input Fields (Business View)

| Field | Required | Format | Default | Rules |
|---|---|---|---|---|
| School number | No | 3-digit | blank | Blank = all authorised schools. Must exist and user must be authorised; name auto-filled. Write-protected after a multi-school selection. |
| Report date as at | Yes | DD/MM/YYYY | system date | Must be a valid calendar date within the allowed year range. |
| Report 1 flag | One of 1/2 | X | blank | Details By School, Invoice#, Item Month. |
| Report 2 flag | One of 1/2 | X | blank | Summary By School, Item Month. |
| Run at date | No (paired) | DD/MM/YYYY | blank | Must be a valid calendar date, not before today. |
| Run at time | No (paired) | HH:MM:SS | blank | Mandatory when run at date entered; must be a valid time; if run at date is today, must not be before the current time. |

## 5. Command Line

| Cmd | Function | Effect |
|---|---|---|
| 01 | Return | Cancel: returns to the controller with a cancel code; no job is submitted; the private work file member is deleted. |
| 02 | Multi School | Opens the multi-school selection program (SST632). See section 6, step 5. |
| 07 | Accept Selections | Validates everything; writes the school selection to the work file; returns an accept code so the controller submits the batch job. |

## 6. Processing Flow

### Step 1 -- Controller preparation (SPM781CL)

1. Obtain a unique work file member name (MBRGET, from a member counter file).
2. Add that member to the work file (ADDMBR, JDA utility with retry logic).
3. Override the work file to that member (OVRDBF FILE(WRKDLC) MBR).
4. Call the selection program (SPM781) with: report date as at = 0, report flag 1 = blank, report flag 2 = blank, scope flag = blank, run at date = 0, run at time = 0, cancel/accept code = blank.

### Step 2 -- Selection program initialisation (SPM781, INIT)

1. Chain the menu control file (MENUCTL) to load the screen titles and control text. The not-found condition is not checked in the source.
2. Chain the per-user menu preference file (MENUPRF) by user id: found -> user number = the user number stored in the record; not found -> user number = 0.
3. Initialise: school number = 0, school name = blank, screen title = "Unearned Income Listing" (from the program's title text), school display = "(Blank = all authorised schools)", scope flag = blank.
4. Retrieve the system date (DATGET), convert it to year-month-day with century (DATCHG), and obtain the system date with century (DATE10).
5. Set the report date as at default to the current system date.

### Step 3 -- Screen loop (per display pass)

1. Display the screen; clear the error message area; reset the error highlighting (school, run at date, run at time, report flags, as-at date).
2. **Cmd 01 (Return):** set the cancel code and end.
3. **Cmd 02 (Multi School):** call the multi-school selection program (SST632), which lists accessible schools, lets the user mark any number of them, and stores the marked schools in the work file (clearing earlier selections first).
   - If at least one school was marked: school number cleared, school display = "Multi-selected", school field write-protected.
   - Otherwise: school display = "(Blank = all authorised schools)", scope flag = "N" (all schools).
4. **School validation (skipped when in multi-selected mode):**
   - School blank: display "(Blank = all authorised schools)".
   - School entered: look up the school by school number.
     - Not found: error 01, highlight school field, redisplay.
     - Found: display the school name; call the shared authorization check (SGM527) with user number and school number.
       - Result not "Y": error 02, highlight school field, redisplay. (An older fallback that additionally consulted the school-user authorization file before raising this error is commented out of the current source.)
5. **Report date as at validation:**
   - Blank: error 09, highlight date, redisplay.
   - Convert DDMMYY to YYYYMMDD (DAT507) for return to the controller.
   - Calendar validity (SGM525): invalid -> error 10, highlight date, redisplay.
   - Year range (DAT506): out of range -> display the message returned by DAT506, highlight date, redisplay.
6. **Report selection validation:** both report flags not 'X' -> error 03, highlight both report lines, redisplay. Otherwise clear the highlights.
7. **Run at date/time validation:**
   - Both blank: valid (immediate run); skip the remaining schedule checks.
   - Date blank but time entered: error 05, highlight run at date, redisplay.
   - Date entered: expand to century plus 6-digit date (DAT505); check calendar validity (IDATE) -- invalid -> error 05; check year range (DAT506) -- out of range -> show DAT506 message; convert to YMD with century (DATCHG);
   - Run at date earlier than the system date (century, then date comparison): error 06, highlight run at date, redisplay.
   - Time zero while date entered: error 07, highlight run at time, redisplay.
   - Time outside 000000..235959, or minutes or seconds above 59: error 08, highlight run at time, redisplay.
   - Run at date equals today and run at time earlier than the current system time: error 08, highlight run at time, redisplay.
8. Wait for **Cmd 07 (Accept Selections)**; any other key returns to the top of the loop.

### Step 4 -- Accept (SPM781)

1. Write the selection to the work file:
   - Not in multi-selected mode and a school number was entered: scope flag = "Y", write the school number row to the work file (create if the member has no row for it yet).
   - Not in multi-selected mode and no school number: scope flag = "N" (all schools). (An older version populated the work file with every school the user was authorised for, via the school-user authorization file; that loop is commented out of the current source.)
   - In multi-selected mode: nothing further is written here; the work file already holds the schools marked on the multi-school screen.
2. Set the accept code and end, returning the final values (report date as at YYYYMMDD, report flags, scope flag, run at date DDMMYY, run at time HHMMSS) to the controller.

### Step 5 -- Controller submission (SPM781CL)

1. If the cancel code = cancel: delete the work file member (ZAPMBR) and finish (after removing overrides). No job is submitted.
2. Look up menu option 8228 via MENU16 to obtain the target job queue name.
3. Convert the report date as at to a character string.
4. If run at date = 0: submit immediately:
   - SBMJOB CALL SPM782JQ (parameters: report date as at, report flag 1, report flag 2, scope flag, work file member name), job name UI_RPT, to the job queue from step 2.
   - Post the job-queue confirmation message (MSGJOBQ with job name "UI_Rpt").
5. If run at date is entered: submit scheduled:
   - SBMJOB with the same job and parameters, with SCDDATE = run at date (6 digits) and SCDTIME = run at time (6 digits).
   - Post the job-queue confirmation message (MSGJOBQ).
6. Remove all file overrides (DLTOVR FILE(*ALL)) and end.

## 7. Validation and Error Messages

| No. | Message (verbatim) | Condition | Highlight |
|---|---|---|---|
| 01 | School selected does not exist. | School number not found in the school (store) table | School field |
| 02 | You are not authorised to access this school. | SGM527 returned not "Y" | School field |
| 03 | At least one report must be selected. | Neither report flag is 'X' | Both report lines |
| 04 | Please use 'X' only | Defined on the screen; never raised by the current source | -- |
| 05 | Invalid Run at Date entered. | Time entered with blank date; or date not a valid calendar date | Run at date |
| 06 | Run at Date cannot be before Current Date. | Run at date earlier than the system date | Run at date |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Date entered, time is zero | Run at time |
| 08 | Invalid Run at Time entered. | Time out of range; minutes/seconds over 59; or same-day time already passed | Run at time |
| 09 | Report date as at must not be blank ! | As-at date is blank/zero | As-at date |
| 10 | Report date as at must be in YYYYMM format. | As-at date fails calendar validity per SGM525 | As-at date |

Notes: message 10 text is verbatim from source; the field is entered as DD/MM/YYYY. Message 06/08 conditions for the same-day past-time case reuse the generic "Invalid Run at Time entered." text.

## 8. Business Rules

The following is the complete Business Rules Wiki for this module (identical to SPM781-Business-Rules-Wiki.md).

# Unearned Income Listing -- Business Rules Wiki

Module S645 | Program SPM781 (selection screen) with controller SPM781CL | v2 Business View

Source basis: staged fixed-format source SPM781.RPG (382 lines), SPM781CL.CLP (77 lines), SPM781FM.DSPF (102 lines), plus staged supporting sources for SST632, SGM525, SGM527, MBRGET, ADDMBR, ZAPMBR.

---

## 1. Purpose

This module lets an authorised user prepare a batch run of the **Unearned Income Listing** reports. The user chooses:

- which school(s) the report covers,
- the report date "as at",
- which report(s) to produce,
- optionally, when the report job should run (run at date and time), or run it immediately.

On acceptance, the selection screen controller submits a batch job (job name UI_RPT, program SPM782JQ) to a controlled job queue. The report layout itself is produced by the batch program and is outside the scope of this selection module.

Two report options exist:

1. **Details By School, Invoice#, Item Month**
2. **Summary By School, Item Month**

## 2. Access and Authorization

- The controller CL (SPM781CL) performs **no program-level authorization call**. It contains neither the standard SGM580 authorization call nor a GETUSR call. This deviates from the pattern used by most listing CLPs in this system.
- Access control is enforced **per school** inside the selection program: when a specific school number is entered, the system checks whether the user is authorised to access that school through the shared school-authorization check (program SGM527). An unauthorised school is rejected with error message 02 (see section 9).
- The shared school-authorization check (SGM527, staged source reviewed) authorises a user for a school when either:
  1. an explicit user-to-school authorization record exists for that user and school, or
  2. the user has a **chain-type ("C")** entry in the sales team/staff file, and the school's cross-reference record is flagged as accessible ("Y").
  - Checks for region, district and store types of sales team/staff file entries exist in SGM527 but are commented out of the current source; only the chain-type check is active.
- When using the multi-school selector (section 4), only schools whose cross-reference record is flagged as accessible and for which the shared authorization check (SGM527) returns "Y" are offered for selection.
- The user's own user number is resolved from the per-user menu preference record: when that record exists, the user number stored in it is used; when it does not exist, a zero user number is used, which makes the shared authorization check fail for every specific school (error 02).

## 3. Screen and Input Rules

The screen is the "Unearned Income Listing" selection screen (24 x 80 display).

| Area | Rule |
|---|---|
| Title | Screen displays the title "Unearned Income Listing" and the system date and time in the top right. |
| School number | Optional, 3-digit number. When entered, the school name is looked up and displayed automatically. Blank means "all authorised schools". |
| School name display | Shows "(Blank = all authorised schools)" by default; shows the school name when a school is entered; shows "Multi-selected" after a multi-school selection. |
| Report date as at | Required, format DD/MM/YYYY. Defaults to the current system date. |
| Report options | Two check positions; only the character 'X' is accepted; at least one must be marked. |
| Run at date | Optional, format DD/MM/YYYY. |
| Run at time | Optional, format HH:MM:SS. |
| Command line | Cmd 01 = Return (cancel); Cmd 02 = Multi School (multi-school selection); Cmd 07 = Accept Selections. |

General validation behaviour: when a validation fails, an error message is shown on the screen and the offending field is highlighted; the screen is redisplayed for correction. Validation is re-run from the top on every keypress, so a single accepted pass must satisfy all rules.

## 4. School Scope Rules

- **Single school (BR-010):** The user may enter one school number. The school must exist (otherwise error 01) and the user must be authorised for it (otherwise error 02). On acceptance, that school is written to a private temporary work file that the batch job will read.
- **Multi-school (BR-011):** Cmd 02 opens the multi-school selection program (SST632). That program lists the schools available to the user (schools whose cross-reference record is flagged accessible and which pass the shared authorization check), lets the user mark any number of them, and on its own accept stores the marked schools in the same temporary work file. If at least one school is marked, the selection screen shows "Multi-selected", clears the single-school field, and makes the school field write-protected. If none is marked (or the multi-screen is cancelled), the single-school behaviour continues and the scope flag is set to "not multi-selected".
- **Blank / all schools (BR-012):** If no school is entered and no multi-selection was made, the scope flag is set to "all schools" and no rows are written to the work file. The batch job then covers all schools.
- **Scope flag (BR-013):** The scope flag passed to the batch job is: blank/initial = not yet determined; "N" = all schools; "Y" = a specific set of schools held in the work file.
- **Work file privacy (BR-014):** The temporary work file member is created privately for the user's job (unique member name obtained from a member counter utility), so selections do not mix between users.

## 5. Report Date Rules (as at)

- **BR-020:** The report date as at must not be blank; otherwise error 09.
- **BR-021:** The report date as at must be a valid calendar date (correct month 1-12, day within the month including leap-year February); otherwise error 10. (Validation is performed by the shared date-format checker SGM525.)
- **BR-022:** The report date as at must be within the allowed year range; otherwise the error message returned by the shared year-range checker (DAT506) is displayed and the date field is highlighted.
- **BR-023:** The accepted report date is converted to YYYYMMDD form and returned to the controller, which passes it (as a character string) to the batch job.

## 6. Report Selection Rules

- **BR-030:** At least one of the two report options must be marked with 'X'; otherwise error 03 ("At least one report must be selected.").
- **BR-031:** Both report flags are passed through to the batch job unchanged, so either report, or both, can run in a single submission.
- **BR-032 (observed, no rule enforced):** Error message 04 ("Please use 'X' only") is defined on the screen but is never raised by the current source code. Any character other than 'X' simply fails the "at least one report selected" rule.

## 7. Run At (Scheduling) Rules

- **BR-040:** Run at date and run at time may both be blank; the job then runs immediately.
- **BR-041:** A run at time without a run at date is not allowed; error 05 is shown.
- **BR-042:** An entered run at date must be a valid calendar date; otherwise error 05. (Checked by the shared date validity checker IDATE after century expansion by DAT505.)
- **BR-043:** An entered run at date must be within the allowed year range; otherwise the message from the shared year-range checker (DAT506) is displayed.
- **BR-044:** The run at date must not be earlier than the current system date; otherwise error 06.
- **BR-045:** If a run at date is entered, a run at time is mandatory; a time of zero is rejected with error 07.
- **BR-046:** The run at time must be within 000000 to 235959 and the minutes and seconds parts must each be 59 or less; otherwise error 08.
- **BR-047:** If the run at date is the current date, the run at time must not be earlier than the current system time; otherwise error 08. (The message text shown is the generic "Invalid Run at Time entered." -- verbatim from source.)

## 8. Accept, Submit and Cancel Rules

- **BR-050 (Accept):** On Cmd 07, if the scope is a single school, that school is written into the temporary work file member; if no school is entered, the scope flag is set to "all schools". (When the multi-school screen was used, the work file was already populated by that screen.)
- **BR-051 (Cancel):** Cmd 01 returns to the controller with a cancel code. The controller then deletes the temporary work file member and ends without submitting any job.
- **BR-052 (Job queue):** The controller obtains the target job queue from menu option 8228 (looked up via the shared menu-option program MENU16). The option label for 8228 cannot be determined from this source.
- **BR-053 (Submission):** The controller submits a batch job named UI_RPT running program SPM782JQ, passing: the report date as at (YYYYMMDD character), report flag 1, report flag 2, the scope flag, and the temporary work file member name.
- **BR-054 (Scheduling):** If a run at date was entered, the job is submitted scheduled (SCDDATE/SCDTIME) to run at the entered date and time; otherwise it is submitted to run immediately in the job queue.
- **BR-055 (Confirmation):** After submission, the controller calls the job-queue message utility (MSGJOBQ) with the job name "UI_Rpt" so the user is informed of the submitted job.
- **BR-056 (Cleanup):** On completion (accepted or cancelled), the controller removes the database file override that had redirected the work file to the temporary member.
- **BR-057 (Work file member creation):** Before the selection screen runs, the controller obtains a unique member name (MBRGET), adds the member to the work file (ADDMBR) and overrides the work file to that member (OVRDBF). On cancel, the member is removed (ZAPMBR).

## 9. Error Messages (verbatim from source)

| No. | Message | Raised when |
|---|---|---|
| 01 | School selected does not exist. | Entered school number not found in the school (store) table. |
| 02 | You are not authorised to access this school. | School exists but the shared authorization check (SGM527) does not return "Y". |
| 03 | At least one report must be selected. | Neither report option is marked 'X'. |
| 04 | Please use 'X' only | Defined on screen; never raised by current source (see BR-032). |
| 05 | Invalid Run at Date entered. | Run at time entered with blank run at date; or run at date not a valid calendar date. |
| 06 | Run at Date cannot be before Current Date. | Run at date earlier than the system date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. | Run at date entered but run at time is zero. |
| 08 | Invalid Run at Time entered. | Run at time out of range, minutes/seconds over 59, or (same-day) earlier than the current system time. |
| 09 | Report date as at must not be blank ! | Report date as at is zero/blank. |
| 10 | Report date as at must be in YYYYMM format. | Report date as at is not a valid calendar date per SGM525. (The message text is verbatim from source; the field itself is entered as DD/MM/YYYY.) |

## 10. Change History (from source headers and line markers)

| Date | Initials | Description (as recorded) |
|---|---|---|
| 21 Jun 2004 | (Janice Tay) | Program created. |
| 030406 | TAYLH | Add flag for multi-school selected or blank for all schools. |
| 110112 | TAYLH | Include check for sales team/staff file for user access stores. |

Note: the recorded change date 030406 (6 Apr 2003 under DDMMYY reading) precedes the recorded creation date (21 Jun 2004). The inconsistency is present in the source header; it is reported as-is.

Commented-out code observed in the current source (per project convention, noted here rather than ignored):

1. **School check (SGM527 follow-up):** after the authorization check failed, an older path that also consulted the school-user-authorization file before raising error 02 is commented out. Current behaviour: the SGM527 result alone decides authorization.
2. **Work file population (blank school case):** an older loop that populated the work file with all schools the user was authorised for (via the school-user-authorization file) when no school was entered has been commented out and replaced by the simple "all schools" flag (BR-012).
3. **Controller:** a `GOTO INTERACT` instruction is commented out; no interactive branch exists in the current flow.

## 11. Unable to Determine

- The exact report layouts and contents of the two Unearned Income reports: the batch program SPM782JQ source is not staged. Unable to determine from source code.
- The menu label for option 8228 (the job queue selector option). Unable to determine from source code.
- Internal behaviour of the shared date utilities (DAT505, DAT506, DATCHG, DATGET, IDATE, DATE10) and MENU16 beyond their observable call/return contracts in this module (sources not staged; confirmed available in CTLSRC per handover notes). Unable to determine from source code.
- Consequence if the menu control table record is missing: the selection program does not check the not-found indicator after chaining it; downstream effect cannot be determined from source code.

---

## Appendix A -- Dependencies

Mark key: Available (SCSRC) = confirmed in BIBASSRC/SCSRC; Available (CTLSRC) = confirmed in BIBASSRC/CTLSRC; Available (MMSRC) = confirmed in BIBASSRC/MMSRC; Available (staged) = real source staged in 01_SOURCE_FILE\_SUBPROGRAMS; Not found = absent from staged sources and not on a confirmed list.

### Programs called by SPM781 (RPG)

| Program | Role in this module | Mark |
|---|---|---|
| SST632 | Multi-school selection screen; stores selections in the work file | Available (staged) |
| DAT507 | Date format conversion (DDMMYY to YYYYMMDD) | Available (CTLSRC) |
| SGM525 | Calendar-date validity check (returns error Y/N) | Available (staged) |
| DAT506 | Allowed year range check (returns error Y/N plus message) | Available (CTLSRC) |
| DAT505 | Century/date expansion for run at date | Available (CTLSRC) |
| IDATE | Calendar-date validity check for run at date | Available (CTLSRC) |
| DATCHG | Date format conversion with century (SYS to YMD) | Available (CTLSRC) |
| DATE10 | System date with century | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| SGM527 | Shared user/school authorization check (returns Y/N) | Available (staged) |

### Programs called by SPM781CL (controller)

| Program | Role in this module | Mark |
|---|---|---|
| MBRGET | Obtain unique work file member name (member counter file) | Available (staged) |
| ADDMBR | Add the member to the work file (JDA utility, retry logic) | Available (staged) |
| SPM781 | The selection program (this module) | Available (staged) |
| MENU16 | Look up menu option 8228 value (job queue name) | Available (CTLSRC) |
| SPM782JQ | Batch print program for the Unearned Income reports (job UI_RPT) | Not found |
| MSGJOBQ | Post job-queue submission message to the screen | Available (CTLSRC) |
| ZAPMBR | Remove the temporary work file member (JDA utility) | Available (staged) |

### Files used by SPM781 (RPG)

| File | Role |
|---|---|
| SPM781FM | Selection screen display file (staged) |
| MENUCTL | Menu control table (screen titles and control text) |
| MENUPRF | Per-user menu preference (keyed by user id) |
| TBLSTR | School (store) table, keyed by school number; provides the school name |
| \*SCHUAL | School-user authorization file (declared; all access code in current source is commented out) |
| WRKDLC | Temporary work file holding selected schools (keyed by school number) |

### Files used by SPM781CL

| File | Role |
|---|---|
| WRKDLC | Work file, overridden to a private member for the run |

### Notes

- SPM782JQ is the only program dependency not found in staged sources.
- The *SCHUAL file remains declared by the selection program, but no active statement references it in the current source.

## 9. User Stories

The following is the complete User Stories document for this module (identical to SPM781-User-Stories.md).

# Unearned Income Listing -- User Stories

Module S645 | Program SPM781 with controller SPM781CL | v2 Business View

Persona: an authorised Yamaha Music School administration user who runs the Unearned Income Listing reports (for example, a sales team member, school head, or central staff with school access).

---

## US-01 Select the school scope of the report

As a report user, I want to limit the Unearned Income Listing to a single school, so that I can review unearned income for that school only.

Acceptance criteria:
- I can type a 3-digit school number on the selection screen.
- When the school exists, its name is displayed next to the number.
- If the school number does not exist, I see "School selected does not exist." and the school field is highlighted.
- If I am not authorised for the school, I see "You are not authorised to access this school." and the school field is highlighted.
- On acceptance, only that school is included in the report run.

## US-02 Report on all schools

As a report user, I want to leave the school field blank, so that the report covers all schools without typing anything.

Acceptance criteria:
- The screen shows the hint "(Blank = all authorised schools)" when no school is entered.
- I can press Accept Selections with the school field blank.
- The batch run covers all schools.

## US-03 Select several schools at once

As a report user, I want to pick several schools with a multi-school selection screen, so that one report run covers a set of schools (for example, the schools in my chain).

Acceptance criteria:
- Pressing the Multi School command (Cmd 02) opens the school selection screen.
- The selection screen lists the schools available to me; schools I may not access are not listed.
- I mark the schools I want and accept on that screen; any number of schools can be marked.
- Back on the selection screen, the school area shows "Multi-selected" and the school number field is protected against further typing.
- If I cancel out of the multi-school screen or mark no school, the single-school/blank behaviour continues.
- On acceptance, the schools I marked are the ones included in the report run.

## US-04 Choose the report date as at

As a report user, I want to set the report date "as at" (defaulting to today), so that the report reflects unearned income at a specific date.

Acceptance criteria:
- The date field is pre-filled with the current system date in DD/MM/YYYY format.
- If I clear the date, I see "Report date as at must not be blank !" and the date field is highlighted.
- If I enter a date that is not a real calendar date (for example a 31st February), I see the invalid-date message and the date field is highlighted.
- If I enter a date outside the allowed year range, I see the year-range message from the shared date utility and the date field is highlighted.
- The accepted date (YYYYMMDD) is what the report is based on.

## US-05 Choose which report(s) to run

As a report user, I want to select one or both of the two report types, so that I get the detail I need without running extra reports.

Acceptance criteria:
- Report 1 is "Details By School, Invoice#, Item Month" and Report 2 is "Summary By School, Item Month".
- I mark a report by typing 'X' at its position.
- If I accept with no report marked, I see "At least one report must be selected." and both report lines are highlighted.
- I may run either report alone or both in one submission.

## US-06 Run the report immediately

As a report user, I want to submit the report to run right away, so that it is produced without scheduling.

Acceptance criteria:
- If I leave Run at Date and Run at Time blank and accept, a batch job named UI_RPT is submitted immediately to the standard report job queue (the queue is determined by menu option 8228).
- After submission I receive the job-queue confirmation message for job UI_Rpt.

## US-07 Schedule the report for later

As a report user, I want to set a future run at date and time, so that the report runs automatically when I want it.

Acceptance criteria:
- I enter the run at date (DD/MM/YYYY) and run at time (HH:MM:SS).
- If I enter a time but no date, I see "Invalid Run at Date entered."
- If the date is not a real calendar date, I see "Invalid Run at Date entered."
- If the date is before the current date, I see "Run at Date cannot be before Current Date."
- If the date is entered but the time is left blank, I see "Run at Time can only be 0 if the Run at Date is blank."
- If the time is out of range (for example 25:00:00 or seconds above 59), I see "Invalid Run at Time entered."
- If the date is today and the time is already in the past, I see "Invalid Run at Time entered."
- On acceptance, the job is submitted scheduled for the entered date and time.

## US-08 Cancel without running anything

As a report user, I want to leave the screen without submitting, so that no report job is created.

Acceptance criteria:
- Pressing Return (Cmd 01) ends the program with a cancel result.
- No batch job is submitted.
- The private temporary work file member created for my session is removed.

## US-09 Be restricted to schools I am authorised for

As a system administrator, I want school access to be enforced per user (explicit authorizations or chain authority via the sales team/staff file), so that users only ever report on schools they are allowed to see.

Acceptance criteria:
- Entering a school the user is not authorised for is rejected with "You are not authorised to access this school."
- The multi-school selector only lists schools the user may access.
- Authorization follows the shared school-authorization rules (explicit user/school record, or chain-type sales team/staff entry with the school flagged accessible).
- Note: this module's controller performs no separate minimum-level authorization call; enforcement relies on the per-school checks above.

## US-10 Keep each user's selection private

As a system administrator, I want each user's school selection stored in a private work file member, so that two users running the report at the same time do not overwrite each other's selections.

Acceptance criteria:
- A unique work file member is created for the session before the screen is shown.
- The member name travels with the submitted job, so the batch run reads exactly the selections made at acceptance.
- On cancel or completion, the override is cleared; on cancel, the member is deleted.

## 9A. Entity Relationship Diagram

The following is the complete ERD document for this module (identical to SPM781-ERD.md).

# Unearned Income Listing -- Entity Relationship Diagram

Module S645 | Program SPM781 with controller SPM781CL | v2 Business View

Entities are derived from the files declared by SPM781, its controller, and the staged authorization/selection utilities (SGM527, SST632) that this module calls. File names in brackets are the IBM i source file names; attribute names follow the source.

## Entities

### USER_PROFILE
The signed-on user, taken from the job descriptor (user id). All per-user records in this module are keyed by it.

- user_id (PK)

### MENUPRF
Per-user menu preference file. One record per user id. Its user number field is the value used as the user number for the shared school-authorization check (SGM527); absence results in a zero user number, which fails the check for every specific school.

- user_id (PK)
- user_number (5-digit user number; source of the user number passed to SGM527)

### MENUCTL
Menu control file, treated as a single control record in this module. Supplies the screen centre title, control string, and the screen text literals (screen title, school hints, error messages).

- centre_title
- control_string
- text_literals (screen title, school hints, error messages)

### SCHOOL
School (store) table (file TBLSTR). Rows are keyed by school number only. Provides the school name shown on the screen. The user number is not part of this key; it is passed separately to the shared authorization check.

- school_no (PK)
- school_name

### SCL_AUTH
School-user authorization file (file \*SCHUAL). Explicit user-to-school grants. Declared by SPM781 but, in the current source, all access code for it is commented out; the file is still consulted by the shared authorization check SGM527.

- user_no (PK, part 1)
- school_no (PK, part 2)

### SALES_TEAM
Sales team/staff file (file MKTSLP, used by SGM527). One row per user per sales team/staff entry, with an authority type. Only the chain type ("C") is active in the current SGM527 source; region, district and store type checks are commented out.

- user_no (PK, part 1)
- team_no (PK, part 2)
- authority_type (C, R, D, S)

### SCHOOL_XREF
School cross-reference file (file TBLSTX, used by SGM527 and SST632). Carries the flag that marks a school as accessible/selectable for chain-authority users.

- school_no (PK)
- accessible_flag (Y/N)

### WORK_DLC
Temporary work file holding the schools selected for the current run. One private member per user session, created by the controller and named by the MBRGET counter. The batch job reads this member.

- school_no (PK, per member)
- member (session-private member name)

### BATCH_JOB
The submitted batch report job (job name UI_RPT, program SPM782JQ). Not a database file; modelled here because the module's output is the parameter hand-off to it.

- report_date_as_at (YYYYMMDD)
- report_flag_1 (X or blank)
- report_flag_2 (X or blank)
- scope_flag (blank not set / N all / Y selected)
- work_member (member of WORK_DLC)

## Relationships

1. USER_PROFILE 1 to 0..1 MENUPRF -- a user may or may not have a preference record.
2. USER_PROFILE 1 to M SCHOOL (logical) -- the user number from the user profile is passed with each school number to the shared authorization check (SGM527); the school rows themselves are keyed by school number.
3. USER_PROFILE M to M SCL_AUTH -- explicit per-user, per-school grants.
4. SCHOOL 1 to 0..1 SCHOOL_XREF -- each school has at most one cross-reference record.
5. USER_PROFILE 1 to M SALES_TEAM -- a user can appear in several sales team/staff entries.
6. SALES_TEAM M to M SCHOOL_XREF -- a chain-type entry authorises every school whose cross-reference flag is accessible.
7. USER_PROFILE 1 to M WORK_DLC -- the user's selection rows in his session member.
8. SCHOOL 1 to M WORK_DLC -- each selected school contributes one row.
9. WORK_DLC M to 1 BATCH_JOB -- the submitted job references the work file member.
10. MENUCTL supplies the screen titles and control text; it has no key relationship to the other entities.

## Diagram

```mermaid
erDiagram
    USER_PROFILE {
        char user_id PK
    }
    MENUPRF {
        char user_id PK
        int user_number "user number used for SGM527"
    }
    MENUCTL {
        char centre_title
        char control_string
        char text_literals
    }
    SCHOOL {
        char school_no PK
        char school_name
    }
    SCL_AUTH {
        char user_no PK
        char school_no PK
    }
    SALES_TEAM {
        char user_no PK
        char team_no PK
        char authority_type
    }
    SCHOOL_XREF {
        char school_no PK
        char accessible_flag
    }
    WORK_DLC {
        char school_no PK
        char member
    }
    BATCH_JOB {
        char report_date_as_at
        char report_flag_1
        char report_flag_2
        char scope_flag
        char work_member
    }

    USER_PROFILE ||--o| MENUPRF : "optional per-user preference"
    USER_PROFILE ||--o{ SCHOOL : "user number passed with school to authorization check"
    USER_PROFILE }o--o{ SCL_AUTH : "explicit school grants"
    SCHOOL ||--o| SCHOOL_XREF : "by school number"
    SCHOOL ||--o{ SCL_AUTH : "by school number"
    USER_PROFILE ||--o{ SALES_TEAM : "sales team and staff entries"
    SALES_TEAM }o--o{ SCHOOL_XREF : "chain authority lookup"
    USER_PROFILE ||--o{ WORK_DLC : "selected schools for run"
    SCHOOL ||--o{ WORK_DLC : "rows per selected school"
    WORK_DLC ||--o| BATCH_JOB : "work member passed to job"
```

## Notes

- SPM782JQ (the batch program) and its report tables are not staged; the data it reads cannot be modelled. Unable to determine from source code.
- SCL_AUTH is still declared by SPM781 but no active statement in the current SPM781 source references it; it is shown because the shared authorization check (SGM527) and the change history both concern it.
- WORK_DLC is a keyed work file; its member is private to the user session (created by the controller with a unique name).

## 10. Technical Appendix

This section may use RPG names and indicator numbers; the sections above are Business View.

### 10.1 Parameter list (SPM781 *ENTRY PLIST)

| # | Name | Type | Direction | Meaning |
|---|---|---|---|---|
| 1 | ZASDT | 80A | in/out | Report date as at; receives YYYYMMDD (from DAT507); CLP variable &ASDT DEC(8 0) |
| 2 | WREP1 | 1A | in | Report 1 flag ('X' to include) |
| 3 | WREP2 | 1A | in | Report 2 flag ('X' to include) |
| 4 | MTRNUM | 1A | in/out | Scope flag: blank initial, 'N' all schools, 'Y' multi/specific |
| 5 | WRUNDT | 6 0 | in/out | Run at date, 6 digits DDMMYY (expanded from the 8-digit screen field by DAT505) |
| 6 | WRUNTM | 6 0 | in | Run at time HHMMSS |
| 7 | CANCOD | 8A | out | 'CANCEL  ' or 'ACCEPT  ' |

### 10.2 File specifications

| File | Spec | Key | Notes |
|---|---|---|---|
| SPM781FM | CF E WORKSTN | -- | display file, record SCRN1 |
| MENUCTL | IF E DISK UC | factor '1' | chained; not-found not checked; supplies CTLCTR, CTLSCR and the screen text |
| TBLSTR | IF E K DISK | WTRNUM (chain factor) | school (store) table keyed by school number; supplies STRNAM; the 2-field KEYSTR (INUSR#, STRNUM) is built for the commented-out *SCHUAL chain |
| MENUPRF | IF E K DISK | USERID | *IN97 not-found handling: found -> INUSR# = MENUSR; not found -> INUSR# = 0 |
| \*SCHUAL | IF E K DISK | (user, school) | declared with 11012 change marker; all access statements commented out |
| WRKDLC | UF E K DISK A | WSTORE | keyed work file, allocate on use; CLP overrides to private member |

Input spec: SDS USERID at offset 254 (10 chars). An unnamed data structure (TEMDAT 1,80 / TEMMM 1,60 / TEMDD 7,80) is declared but no active statement references it.

E-spec literals: TTL (1 row, 40): "Unearned Income Listing". DSC (3 rows, 45): "(Blank = all)" / "(Blank = all authorised schools)" / "Multi-selected" (rows 2 and 3 are used; row 1 is not moved into any field in the current source). ERR (rows 1-15, 60): messages 01-10 of section 7.

### 10.3 Indicator map (screen)

| Indicator | Set | Reset | Effect (SPM781FM) |
|---|---|---|---|
| *INKA | Cmd 01 key | -- | cancel |
| *INKB | Cmd 02 key | -- | multi-school selection |
| *INKG | Cmd 07 key | -- | accept |
| 21 | SETON in CHKSTR on error 01/02 | SETOF each pass (group "21 23") | WTRNUM highlighted RI/PC |
| 22 | SETON when multi-selected; SETOF otherwise | SETOF each pass (group "21 23") | WTRNUM ND/PR (write-protected); WTRNAM pink underline via N22 |
| 23 | -- | SETOF each pass (group "21 23") | no corresponding DDS condition in the staged display file |
| 25 | -- | MOVEA '00000000' *IN,25 each pass (resets 25-32) | no corresponding DDS condition in the staged display file |
| 26 | SETON on as-at date errors 09/10/year-range | MOVEA reset each pass | WASDT highlighted RI/PC/UL |
| 27 | SETON on error 03 | MOVEA reset each pass | WREP1 highlighted RI/PC |
| 28 | SETON on error 03 | MOVEA reset each pass | WREP2 highlighted RI/PC |
| 31 | SETON on run at date errors 05/05/DAT506/06/06 | MOVEA reset each pass | WWRUND highlighted RI/PC/UL |
| 32 | SETON on run at time errors 07/08 (4 sites) | MOVEA reset each pass | WRUNTM highlighted RI/PC/UL |

File indicators: *IN97 (MENUPRF in SPM781; TBLSTX in SST632/SGM527), *IN98 (SCHUAL/TBLSTX in SGM527; commented SCHUAL in SPM781), *IN99 (MENUCTL, TBLSTR, WRKDLC), *IN71 and *IN55 (SST632 only).

### 10.4 Subroutines (SPM781)

| Name | Purpose |
|---|---|
| INIT | Initialise fields; chain MENUCTL/MENUPRF is done in mainline before INIT; system date retrieval (DATGET/DATCHG/DATE10/DAT507); default as-at date |
| CHKSTR | Validate entered school: TBLSTR lookup by school number (chain factor WTRNUM), then SGM527 authorization with (INUSR#, WTRNUM); sets errors 01/02 |
| WRTDTA | Write single-school selection to WRKDLC (chain then write if absent) or set scope flag 'N' when blank |

### 10.5 Controller statement flow (SPM781CL)

1. PGM; declarations (see section 6, step 1 for variables).
2. CALL MBRGET PARM(&MBR1) -- member counter file MBRROLL gives next 'M'xxxxxx member name.
3. CALL ADDMBR PARM('WRKDLC' &MBR1) -- ADDPFM with retry/monitor logic.
4. OVRDBF FILE(WRKDLC) MBR(&MBR1).
5. CALL SPM781 PARM(&ASDT &REP1 &REP2 &MTRNUM &XRUNDT &XRUNTM &CANCOD) -- all in-vars zero/blank on entry.
6. If &CANCOD = 'CANCEL  ' -> GOTO END1.
7. (Commented out: GOTO INTERACT.)
8. CHGVAR &CTLQS 8228; CALL MENU16 PARM(&CTLQS &CTLQDS &CTLQST &CTLQNV &CTLQED &CTLQAL) -> &CTLQAL = job queue name.
9. &RUNQ = &CTLQAL; &ASDTC = &ASDT.
10. If &XRUNDT = 0 -> GOTO SCREEN1.
11. Else: &XSCHDT = &XRUNDT; &XSCHTM = &XRUNTM; SBMJOB CALL SPM782JQ PARM(&ASDTC &REP1 &REP2 &MTRNUM &MBR1) JOB(UI_RPT) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); CALL MSGJOBQ 'UI_Rpt   '; GOTO END.
12. SCREEN1: SBMJOB CALL SPM782JQ (same parameters) JOB(UI_RPT) JOBQ(&RUNQ); CALL PGM(MSGJOBQ) PARM('UI_Rpt    '); GOTO END.
13. END1: CALL ZAPMBR PARM('WRKDLC  ' &MBR1).
14. END: DLTOVR FILE(*ALL); ENDPGM.

### 10.6 Date flow (technical)

- As-at: screen WASDT (8Y 0, DDMMYYYY) -> DAT507 (DMY to YMD) -> ZASDT (YYYYMMDD) -> CLP &ASDT -> &ASDTC -> SPM782JQ.
- Run at: screen WWRUND (8Y 0, DDMMYYYY) -> DAT505 -> WRUNCN (century) + WRUNDT (6 0, DDMMYY) -> IDATE/DAT506 validation -> DATCHG (SYS to YMD) -> SCHDAT/SCHCEN compared with system XDATE/XCENT -> CLP &XRUNDT (6 0) -> &XSCHDT (6A) -> SBMJOB SCDDATE; WRUNTM (6 0) -> &XSCHTM -> SCDTIME.

### 10.7 Commented-out code (fixed-format col-7 '*' lines, per project convention)

SPM781.RPG (0 col-7 '-' lines; 110 col-7 '*' comment lines):

1. Line 125: `MOVE *BLANKS ERROR` -- commented out inside the report-selection else branch.
2. Lines 268-283 (WRTDTA): original blank-school logic -- `SETL/READ TBLSTR`, `CHAIN SCHUAL`, and a loop writing every authorised school to WRKDLC -- replaced by the current `MOVE 'N' MTRNUM` (change markers 03046/tlh--).
3. Lines 315-318 (CHKSTR): `KEYSTR CHAIN SCHUAL 98` / `*IN98 IFEQ '0' SETOF 21` / `ELSE` -- the older second-chance authorization path; current code raises error 02 directly when SGM527 returns not "Y".

Change markers (sequence area, active code -- not comments): date stamps `11012` (approx 110112 change), `12012` (approx 120112 change), `03046` (approx 030406 change), initials `tlh--`, pipe `|`, and untranslatable marker characters in column 5. Per the project parsing rule these mark changed lines of ACTIVE code.

SPM781CL.CLP: line 45 `GOTO INTERACT` commented out.

### 10.8 Source observations (reported as-is)

- Error message 10 text ("must be in YYYYMM format") does not match the actual entry format DD/MM/YYYY.
- Error message 04 is defined but never raised.
- The change-log date 030406 precedes the recorded creation date 21 Jun 2004.
- The DDS record text is "Event performance reporting selection screen" (legacy wording).
- The CLP passes job name UI_RPT to SBMJOB but message strings 'UI_Rpt   ' / 'UI_Rpt    ' (10 chars) to MSGJOBQ.
- The first MSGJOBQ call (line 64) uses the plain `CALL MSGJOBQ 'literal'` form; the second uses `CALL PGM(MSGJOBQ) PARM(...)`.

## 11. Unable to Determine (consolidated)

- Report layouts/contents produced by SPM782JQ. Unable to determine from source code.
- Menu option 8228 label. Unable to determine from source code.
- Internal logic of DAT505, DAT506, DATCHG, DATGET, IDATE, DATE10, MENU16 beyond observable contracts. Unable to determine from source code.
- Behaviour when the MENUCTL chain fails (no not-found check). Unable to determine from source code.
