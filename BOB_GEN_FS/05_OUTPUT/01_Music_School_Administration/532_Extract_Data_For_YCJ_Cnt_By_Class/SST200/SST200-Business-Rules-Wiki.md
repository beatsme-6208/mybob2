# Extract Data For YCJ Cnt By Class# -- Business Rules Wiki

| Metadata | Value |
|---|---|
| Module | S532 -- Extract Data For YCJ Cnt By Class# |
| Menu program | SST200 (CL wrapper SST200CL, screen SST200FM) |
| Batch programs | SST201, SST201JQ (calls SST202, SST204) |
| Source library | BIBASSRC/SCSRC |
| Screen title (source) | "Extract Data For YCJ Cnt By Class#" |
| Last change in source | 20251105 TAYLH (CLP), 2025-11-07 (RPG) |
| Document standard | v2 Business View (md) |

## 1. Purpose

Extracts class-level data for a single report month, scoped to the selected
school(s) and course code(s), and enriches each class with its class schedule
details (class day, start time, class teacher). The result is used to build the
"YCJ count by class" report, which is produced in batch and delivered by email as
CSV. Unlike the terminated-student extract (S531), this module uses a single
report month (no From/To range) and has no exit-reason selection.

## 2. Access and Authorization

- No in-module call to SGM580 was found in SST200CL. Access is controlled by menu
  access plus IBM i object authority.
- When no school is selected, the batch restricts the run to the schools the user
  is authorised for (SGM527 per school).
- Course codes are validated against the course control / base references.

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If entered, it must exist (ERR,1) and be authorised (ERR,9 pattern). | CHKSTR |
| BR-02 | Course code is optional. If entered, it must exist (ERR,2). | CHKCSE |
| BR-03 | Report Month (WRPYM, YYYYMM) is required. Blank is rejected (ERR,3) and a bad format is rejected (ERR,4). | SST200.RPG |
| BR-04 | The Report Month field is pre-filled with the current system year-month when the screen opens. | INIT |
| BR-05 | Multi-school and multi-course selection are provided by shared multi-select screens; selections are written to the school (WRKDLC) and course (WRKDPT) work files. | SST200.RPG Cmd 02/04 |
| BR-06 | Run at Date / Run at Time are optional. If either is entered both must be entered; date must be valid and not before the current date; time must be a valid HHMMSS and, if the current date, not before the current time (ERR,5 to ERR,8 pattern). Blank submits immediately. | SST200.RPG schedule validation |
| BR-07 | Cmd 07 (Accept Selections) writes the selections to the school and course work files and returns to the CL wrapper. | WRTDTA |
| BR-08 | Cmd 01 (Return) cancels: the CL wrapper removes the temporary work-file members and does not submit a batch job. | SST200CL |

## 4. Batch Processing Rules (SST201 / SST201JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-09 | The batch job (SST201JQ) runs on the job queue held in menu option 9322. | SST201JQ |
| BR-10 | The job allocates its own work-file members (WRKDBT, WRKSCN, WRKSCNL2, WORKF999), clears the data file, then calls SST201 to build the class list. | SST201JQ |
| BR-11 | The report month is converted to a day window: From = first day of the month (YM*100 + 1) and To = last day of the month (YM*100 + 31). | SST201 |
| BR-12 | If no school was selected on screen, the batch fills the school list with every school the user is authorised for (SGM527 per school). | SST201 |
| BR-13 | If no course was selected on screen, the batch fills the course list from the user's course bases where the major flag is non-zero, then all course codes under those bases. | SST201 |
| BR-14 | A class is included only if its class end date is not before the first day of the report month, its class start date is not after the last day of the month, its course unit exists, and its course code is in the selected course list. | SST201 |
| BR-15 | For each included class, the class schedule (SGMCLJL1) is searched for a detail record whose schedule start is on or before the month end, schedule end is on or after the month start, and start differs from end. The matched record supplies the class day, start time and class teacher. If none matches, the search falls back to the first schedule record for the class. | SST201 GETTCH |
| BR-16 | The batch then calls SST202 (builds the YCJ count scan data) and SST204 (builds the report body/title). SST202 and SST204 were not found in any searched source library; their internal rules are: Unable to determine from source code. | SST201JQ |
| BR-17 | Output is written to the shared output file as CSV. A message file and a CSV attachment are produced (DEV567/DEV568) and transferred to the email server by the FTP program (SMLFTPC1) using mail/attachment targets from menu options 200 and 214. | SST201JQ |
| BR-18 | If the mail attachment file path is missing (CPF2817) the job skips delivery and goes straight to cleanup. | SST201JQ MONMSG |
| BR-19 | Cleanup removes all temporary work-file members and overrides created for the run (WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, WRKDPT, WORKF999). | SST201JQ END |

## 5. Output

- Email with a message file and CSV attachment listing the classes for the report
  month (school, class, class start/end, class teacher, class day, start time),
  with the YCJ count columns produced by SST202/SST204 (source not found --
  Unable to determine from source code).

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SST200CL / SST200 / SST200FM | Screen and wrapper | Available |
| SST201 / SST201JQ | Class list build and batch driver | Available |
| SGM527 | Per-school authorization check | Available |
| SGM525, DATE10, DAT505, DAT506, DATCHG, IDATE | Date/month validation | Available |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| ADDMBR, ADDLFMBR, ZAPMBR | Work-file member management | Available (CTLSRC) |
| Multi-select school / course | Selection screens | Shared family (SST632/SST640 pattern); specific names in SST200 not re-confirmed from staged source |
| SST202 | YCJ count scan build (batch) | Not found |
| SST204 | Report body / title build (batch) | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

## 7. Observations (source hygiene)

- O-01: The display format carries the title text "Event performance reporting
  selection screen", which does not match this menu. Copy artifact from another program.
- O-02: The DSPF places the "Cmd 04" label at row 23 column 25 (the Cmd 02
  position) and has no Cmd 03 label. Copy artifact from the selection-screen family.
- O-03: Error message ERR,10 is defined in the message list but is not referenced by
  any validation in SST200.RPG. Copy artifact.
- O-04: In SST201JQ the DEV584 call receives email/message-text parameters that are
  never assigned a value in the CLP (blank values passed).
- O-05: This module uses a single report month with no From/To range and no exit
  reason selection, distinguishing it from the terminated-student extract (S531).
