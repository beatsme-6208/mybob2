# Extract TRM Students With Exit Rsn -- Business Rules Wiki

| Metadata | Value |
|---|---|
| Module | S531 -- Extract TRM Students With Exit Rsn |
| Menu program | SST100 (CL wrapper SST100CL, screen SST100FM) |
| Batch programs | SST101, SST101JQ (calls SST102, SST103, SST104) |
| Source library | BIBASSRC/SCSRC |
| Screen title (source) | "Extract Terminated Data With Exit Reason" |
| Last change in source | 20230201 TAYLH (form) |
| Document standard | v2 Business View (md) |

## 1. Purpose

Extracts students who terminated (dropped out / exited) within a selected
termination month range and exit reason, for the selected school(s) and
course code(s). The result is built in batch as CSV files and delivered by
email to the requesting user.

## 2. Access and Authorization

- No in-module call to SGM580 was found in SST100CL. Access is controlled by
  menu access plus IBM i object authority.
- Single-school selection is validated against the school master (TBLSTR) for
  existence. A per-school authorization check is available in the source but
  the SGM527 call in the single-school check (CHKSTR) is active: a user who
  enters a school they are not authorised for receives the "not authorised"
  error (ERR,15 pattern). When no school is entered, only schools the user is
  authorised for (checked via SGM527 per school) are included in the batch run.
- Course codes are validated against the course control table (SGMCCTL1).
- Exit reasons are validated against the exit reason master (SGMRSN).

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If entered, it must exist in the school master; otherwise "School code does not exist" (ERR,1). | CHKSTR |
| BR-02 | A school entered must be one the user is authorised for; otherwise "not authorised to access this school" error. | CHKSTR + SGM527 |
| BR-03 | Course code is optional. If entered, it must exist; otherwise "Course code does not exist" (ERR,2). | CHKCSE |
| BR-04 | Exit reason is optional. If entered, it must exist in the exit reason master; on failure the screen shows a course-code style error text (see Observation O-03). | CHKRSN |
| BR-05 | Multi-school selection (Cmd 02) is provided by the shared school multi-select program (SST632); selections are written to a school work file. If nothing is selected, the user is restricted to their authorised schools at batch time. | SST100.RPG Cmd 02 |
| BR-06 | Multi-course selection (Cmd 04) is provided by the shared course multi-select program (SST640); selections are written to a course work file. | SST100.RPG Cmd 04 |
| BR-07 | Multi exit-reason selection (Cmd 03) calls program SGM713, which was not found in any searched source library. Behaviour is: Unable to determine from source code. | SST100.RPG Cmd 03 |
| BR-08 | Termination Month From and Month To are required and must be valid YYYYMM months (ERR,9 to ERR,12 pattern for blank/format violations). | SST100.RPG |
| BR-09 | The termination month range must span a maximum of 12 months; a wider range is rejected (ERR,13/ERR,14 pattern). | SST100.RPG |
| BR-10 | Run at Date / Run at Time are optional. If either is entered both must be entered; date must be a valid date in an allowed year range, not before the current date; time must be a valid HHMMSS and, if it is the current date, not before the current time (ERR,5 to ERR,8 pattern). When left blank the job is submitted immediately. | SST100.RPG schedule validation |
| BR-11 | Cmd 07 (Accept Selections) writes the selections to three work files (schools, courses, run parameters) and returns to the CL wrapper. | WRTDTA |
| BR-12 | Cmd 01 (Return) cancels: the CL wrapper removes the temporary work-file members created for this request and does not submit a batch job. | SST100CL END1 |

## 4. Batch Processing Rules (SST101 / SST101JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-13 | The batch job (SST101JQ) runs on the job queue held in menu option 9322. | SST101JQ |
| BR-14 | The job allocates its own work-file members (student list, scan, termination detail, output), clears the student list, then calls SST101 to build the list of school-class pairs that overlap the termination month window. | SST101JQ |
| BR-15 | If no school was selected on screen, the batch fills the school list with every school the user is authorised for (SGM527 check per school). | SST101 |
| BR-16 | If no course was selected on screen, the batch fills the course list from course bases where the major flag is non-zero, then all course codes under those bases. | SST101 |
| BR-17 | A class is included in the extraction only if its class end date is not before the first day of the From month, its class start date is not after the last day of the To month, its course unit exists, and its course code is in the selected course list. | SST101 |
| BR-18 | The batch then produces the report files (SST102 applies the exit-reason and month filter, SST103 builds termination summary data, SST104 builds the final report body). SST102, SST103 and SST104 were not found in any searched source library; their internal rules are: Unable to determine from source code. | SST101JQ |
| BR-19 | Output is written to a shared output file as CSV. A message file and a CSV attachment are produced (DEV567/DEV568) and transferred to the email server by the FTP program (SMLFTPC1) using mail/attachment targets from menu options 200 and 214. | SST101JQ |
| BR-20 | If the mail attachment file path is missing (CPF2817) the job skips delivery and goes straight to cleanup. | SST101JQ MONMSG |
| BR-21 | Cleanup removes all temporary work-file members and overrides created for the run. | SST101JQ END |

## 5. Output

- Email with a message file and CSV attachment describing terminated
  students in the selected window, by exit reason, school and course code.
  (Detailed report column layout is produced by SST104, source not found --
  Unable to determine from source code.)

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SST100CL / SST100 / SST100FM | Screen and wrapper | Available |
| SST101 / SST101JQ | List build and batch driver | Available |
| SST632 | School multi-select | Available (CTLSRC family) |
| SST640 | Course code multi-select by base | Available (CTLSRC family) |
| SGM527 | Per-school authorization check | Available |
| SGM525, DATE10, DAT505, DAT506, DATCHG, IDATE | Date/month validation | Available |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Available (CTLSRC) |
| SGM713 | Multi exit-reason selection | Not found |
| SST102, SST103, SST104 | Report building (batch) | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

## 7. Observations (source hygiene)

- O-01: The display format carries the title text "Event performance
  reporting selection screen", which does not match this menu. Copy artifact
  from another program.
- O-02: Error messages ERR,3 and ERR,4 are defined in the message list but
  are never referenced by any validation in SST100.RPG. Copy artifacts.
- O-03: The exit-reason check (CHKRSN) reuses the course-code error text
  (ERR,2 pattern) on failure, so an invalid exit reason is reported with the
  wrong message.
- O-04: SST101.RPG carries a header comment naming a different program
  ("SST973 -- For print School Dropout Reports"). Copy artifact; the program
  body is consistent with this module.
- O-05: SST100CL contains a commented-out "GOTO INTERACT" line (interactive
  run path disabled; only batch submission is active).
- O-06: In SST101JQ the DEV584 call receives email/message-text parameters
  that are never assigned a value in the CLP (blank values passed).
- O-07: A commented-out line disables the SGM527 authorization check inside
  CHKSTR in later sibling copies; in SST100 the check is active (see BR-02).
