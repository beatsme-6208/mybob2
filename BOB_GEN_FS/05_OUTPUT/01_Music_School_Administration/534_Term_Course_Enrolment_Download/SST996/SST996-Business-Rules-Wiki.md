# New Term Course Enrolement Download -- Business Rules Wiki

| Metadata | Value |
|---|---|
| Module | S534 -- Term Course Enrolment Download |
| Menu program | SST996 (CL wrapper SST996CL, screen SST996FM) |
| Batch programs | SST998JQ (calls SST999, SST998) |
| Source library | BIBASSRC/SCSRC |
| Screen title (source) | "New Term Course Enrolement Download" (TTL,1; spelling as in source) |
| Last change in source | 2022-07-07/08 create (TAYLH); 24022 markers in CHKSTR |
| Document standard | v2 Business View (md) |

## 1. Purpose

Extracts the new-intake term-course enrolment picture for a single report month
(YYYYMM), scoped to the selected school(s) and course code(s). The batch builds
a per-course row for each selected school (school, course base, course, level,
group/individual, peak flag, max and active student counts, class number and
actual start/end dates) and emails the result as a CSV attachment. The title
row of the output reads "New Intake Term Course Enrolment Progress Report" for
the report month.

## 2. Access and Authorization

- No in-module call to SGM580 was found in SST996CL. Access is controlled by
  menu access plus IBM i object authority.
- When a single school is typed, only its existence is checked (ERR,1). The
  school authorization check (SGM527, ERR,9 "You are not authorised to access
  this school") is present in the source but commented out (24022), so the
  "not authorised" rejection is inactive on the screen.
- When NO school is selected (blank = all), the accept step expands the school
  list by reading every school in TBLSTR and keeping only those the user is
  authorised for (SGM527 per school -- active here). This is the only active
  authorization path in the module.
- Course codes are validated against the course control (SGMCCTL1).

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If a single code is entered, it must exist in the school master (TBLSTR); otherwise "School selected does not exist." (ERR,1). The authorization rejection (ERR,9) is commented out and not enforced on the screen. | CHKSTR |
| BR-02 | Course code is optional. If entered, it must exist in the course control (SGMCCTL1); otherwise "Course code selected does not exist." (ERR,2). If found, the course description is displayed. | CHKCSE |
| BR-03 | Report Month (WRPYM, YYYYMM) is required; blank is rejected (ERR,7 "Report month must not be blank !"). | SST996.RPG |
| BR-04 | The report month must form a valid date (first day, SGM525; ERR,8 "Report month must be in YYYYMM format.") and be within the supported year range (DAT506). | SST996.RPG |
| BR-05 | The Report Month field is pre-filled with the current system year-month when the screen opens. | INIT |
| BR-06 | Cmd 02 (Multi School) opens the shared multi-school selection (SST632); Cmd 04 (Multi Course Code) opens the shared multi-course selection (SST997). If a selection is returned ("Y") the name field shows "Multi-selected" and the code field is write-protected. | SST996.RPG Cmd 02/04 |
| BR-07 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,3 / ERR,5 pattern). The date must be valid, in a supported year, and not before the current date (ERR,3 / ERR,4). The time must be a valid HHMMSS value (ERR,6) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SST996.RPG schedule validation |
| BR-08 | Cmd 07 (Accept Selections) writes the school scope to WRKDLC and the course scope to WRKDPT (see BR-09/BR-10) and returns to the controller with ACCEPT. | WRTDTA |
| BR-09 | School scope on accept: if a single school was chosen it is written to WRKDLC (flag 'Y'). If no school was chosen (and not multi), the controller walks ALL schools in TBLSTR and writes each school the user is authorised for (SGM527) to WRKDLC (flag 'Y'). Multi selections are already in the work file. | WRTDTA |
| BR-10 | Course scope on accept: if a single course was chosen (verified against SGMCCTL1) it is written to WRKDPT (flag 'Y'). If no course was chosen (and not multi), ALL course codes in SGMCCTL1 are written to WRKDPT (flag 'Y'). | WRTDTA |
| BR-11 | Cmd 01 (Return) cancels: the controller removes the WRKDLC and WRKDPT work-file members and submits no batch job. | SST996CL |

## 4. Batch Processing Rules (SST996CL / SST998JQ / SST999 / SST998)

| No | Rule | Source basis |
|---|---|---|
| BR-12 | On accept, the controller queries menu option 8228 (MENU16) for the background job queue name and submits one background job (SST998JQ) with the report month, multi-school flag, multi-course flag and member ID. If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SST996CL |
| BR-13 | The background job overrides WRKDLC/WRKDPT to the run's member, creates and clears the course build file (WRKDBT) and creates the output file member (WORKF999), opening both as share. | SST998JQ |
| BR-14 | SST999 (called with report month, multi flags) builds the course build list (WRKDBT). SST999 source was not found in any searched library; its selection/build rules are: Unable to determine from source code. | SST998JQ |
| BR-15 | SST998 reads WRKDBT in sequence and writes one output row per course per school: school short name (TBLSTR), course base name (SGMBSE chain by base key), course (WSTELH), level and group/individual type (SGMCCU), peak classification (peak / non-peak / Sat-Sun from flag P/N/S), max students, active students, class number, actual start date, actual end date. | SST998 GETDTA |
| BR-16 | Output layout: a title row ("YYMM, New Intake, Term Course, Enrolment, Progress, Report"), a column header row, then detail rows in WORKF999 (999-column fixed record). | SST998 O specs |
| BR-17 | Both the message file and the CSV attachment are exported from the same WORKF999 member: message file with CRLF line endings (DEV568 option 36) and CSV with PC-ASCII, LF line endings (DEV568 option 37). DEV567 prepares the CSV export; DEV584 sets up the email parameters (email/message values passed are blank -- see O-04). | SST998JQ |
| BR-18 | Delivery via SMLFTPC1: message file and CSV attachment sent to the mail and attachment targets configured in menu options 200 and 214 (MENU55). If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. | SST998JQ |
| BR-19 | Cleanup removes all overrides and the WORKF999, WRKDBT, WRKDLC and WRKDPT work-file members at the end of the job. | SST998JQ END |

## 5. Output

- Email with a message file and a CSV attachment (both exported from
  WORKF999): title row "YYMM, New Intake, Term Course, Enrolment, Progress,
  Report", header row (School Name, School, Course Base, Course, Level,
  Group/Individual, Peak/No Peak/Sat/Sun, Max No Of Students, Active Students,
  Class#, Actual Start Date, Actual End Date), then one row per course per
  school for the report month.

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SST996CL / SST996 / SST996FM | Screen and wrapper | Available |
| SST998JQ | Background job driver | Available |
| SST998 | Report writer (WORKF999) | Available |
| SST999 | Course build list (WRKDBT) build (batch) | Not found |
| SST997 | Multi-course-code selection | Not found |
| SST632 | Multi-school selection | Available |
| SGM525 / SGM527 | Date validity / school authorization (active in WRTDTA) | Available |
| DATE10, DAT505, DAT506, DAT507, DATCHG, DATGET, IDATE | Date handling and validation | Available |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

## 7. Observations (source hygiene)

- O-01: The display format header text carries "Event performance reporting
  selection screen", which does not match this menu. The on-screen title is
  taken from the program's TTL message ("New Term Course Enrolement Download",
  spelling as in source). Copy artifact from another program.
- O-02: The school-authorization block (SGM527 call and ERR,9 handling) in
  CHKSTR is commented out with a 24022 marker; only the school-existence check
  is active on the screen. The blank-school expansion in WRTDTA is the only
  active SGM527 usage.
- O-03: ERR,9 ("You are not authorised to access this school.") is therefore
  reachable only as dead code on the screen path.
- O-04: In SST998JQ the &TITLE parameter (passed to SST998 and
  DEV567/DEV584) and the &EMAIL / &MSGTX1 / &MSGTX2 parameters (passed to
  DEV584) are never assigned; blank values are passed.
- O-05: In SST996CL the scheduled-path MSGJOBQ call has no PARM (the immediate
  path passes 'SST998JQ'); the submission confirmation may not display for
  scheduled runs.
- O-06: In SST998 the title row is assembled from the report month and the
  literals "New Intake", "Term Course", "Enrolment", "Progress", "Report"
  (ADDRC0) while MSG,1 reads "New Term Course Enrolment For The Month" -- the
  MSG,1 title is passed as WTITLE but the on-file title row is built from the
  literals, so the two wordings differ.
- O-07: Both the message file and the CSV attachment are copied from the same
  WORKF999 member; the "message file" is a second formatted copy of the report.
- O-08: The job queue option for this module is 8228 (MENU16), unlike 9322
  used by the sibling extract modules.
