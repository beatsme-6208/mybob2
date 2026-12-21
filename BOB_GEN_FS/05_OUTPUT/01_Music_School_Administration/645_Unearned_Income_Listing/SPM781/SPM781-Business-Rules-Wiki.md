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
