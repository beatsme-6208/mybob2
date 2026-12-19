# School Enrolment Download ( 3 Years ) -- Business Rules Wiki

| Metadata | Value |
|---|---|
| Module | S535 -- School Enrolment Download 3 Yrs |
| Menu program | SEN525 (CL wrapper SEN525CL, screen SEN525FM) |
| Batch program | SEN525JQ (calls SEN527, SEN529, SEN528) |
| Source library | BIBASSRC/SCSRC |
| Screen title (source) | "School Enrolment Download ( 3 Years )" (TTL,1) |
| Last change in source | 2022-04/06 create (TAYLH); 301122 amend month from compute error; 301224 temporary allow future month; 271224 temporary stop remove WORKF999 |
| Document standard | v2 Business View (md) |

## 1. Purpose

Produces a school enrolment extract covering a three-year (36 month) period
ending at a chosen "As At Month". The user enters only the As At Month (YYYYMM);
the Period From and Period To are computed automatically (From = As At Month
minus 35 months, To = As At Month) and displayed on the screen. The batch builds
the enrolment data for the period (SEN527/SEN529), writes the report (SEN528),
and emails the result as a CSV attachment. Unlike the sibling download modules
(S532-S534) there is no school or course selection -- the extract is for all
schools -- and the user must have an email address on file.

## 2. Access and Authorization

- The controller (SEN525CL) performs the standard program authorization check
  via SGM580 (category 'SCH', program 'SEN525', minimum level 1). If the check
  fails the program ends without displaying the screen.
- The user must have an email address in the employee master. SGM670 is called
  on entry; if it does not return 'Y' the error "You do not have email address
  in employee master." (ERR,8) is displayed and acceptance is blocked until the
  check passes.
- The logged-in user is resolved via MENUPRF to an internal user number.

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | A registered email address is mandatory. SGM670 checks the user's email in the employee master; if not 'Y', ERR,8 "You do not have email address in employee master." is shown and the screen blocks acceptance. | SEN525.RPG entry + loop |
| BR-02 | As At Month (WREPYM, YYYYMM) is required; blank is rejected (ERR,1 "As at month must not be blank."). | SEN525.RPG |
| BR-03 | The As At Month must form a valid date (first day, SGM525; ERR,2 "As at month must be in YYYYMM format.") and be within the supported year range (DAT506). | SEN525.RPG |
| BR-04 | The "As At Month must be <= system month" check (ERR,3) is commented out (301224, "Temporary allow future month"); future months are temporarily permitted. | SEN525.RPG |
| BR-05 | The report period is computed automatically: To = As At Month; From = As At Month minus 35 months (a 36-month, 3-year window ending at the As At Month). The month arithmetic normalizes month overflow (while month > 12, subtract 88) and applies a boundary fix when the month portion lands on 00 (301122, "Amend month from compute error"). Period From and Period To are displayed (output only) on the screen. | SEN525.RPG |
| BR-06 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,4 / ERR,6 pattern). The date must be valid, in a supported year, and not before the current date (ERR,4 / ERR,5). The time must be a valid HHMMSS value (ERR,7) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SEN525.RPG schedule validation |
| BR-07 | Cmd 07 (Accept) returns the computed From/To months to the controller with code 'OK'; Cmd 01 (Return) cancels with code 'KA'. | SEN525.RPG |
| BR-08 | There is no school or course selection in this module; the extract covers the full business scope (all schools). | SEN525.RPG (no multi-select, no work-file scope) |

## 4. Batch Processing Rules (SEN525CL / SEN525JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-09 | On accept, the controller queries menu option 8228 (MENU16) for the background job queue name and submits one background job (SEN525JQ) with the From and To months (as text). If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SEN525CL |
| BR-10 | The background job allocates its own unique member (MBRGET inside the job) and creates members for the enrolment work file (WRKERP), its logical file (WRKERPL1, linked to WRKERP via ADDLFMBR) and the output file (WORKF999); all three are overridden as share. | SEN525JQ |
| BR-11 | The batch calls SEN527 (From/To), then SEN529 (From/To), then SEN528 (title) to build the enrolment data and the report. SEN527, SEN528 and SEN529 source was not found in any searched library; their internal rules are: Unable to determine from source code. | SEN525JQ |
| BR-12 | Output layout: report rows in WORKF999 (fixed record); the same member is exported twice -- as the message file (CRLF line endings, DEV568 option 36) and as the CSV attachment (PC-ASCII, LF line endings, DEV568 option 37). DEV567 prepares the CSV export; DEV584 sets up the email parameters (email/message values passed are blank -- see O-06). | SEN525JQ |
| BR-13 | Delivery via SMLFTPC1: message file and CSV attachment sent to the mail and attachment targets configured in menu options 200 and 214 (MENU55). If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. | SEN525JQ |
| BR-14 | Cleanup removes all overrides and the WRKERPL1 and WRKERP work-file members. The ZAPMBR for WORKF999 is commented out (271224, "Temporary stop remove work file WORKF999") -- the output member is deliberately retained after the run. | SEN525JQ END |

## 5. Output

- Email with a message file and a CSV attachment (both exported from
  WORKF999): the school enrolment report for the 36-month period ending at the
  As At Month. The report columns and title are produced by SEN528, whose
  source is not staged: Unable to determine from source code.

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SEN525CL / SEN525 / SEN525FM | Screen and wrapper | Available |
| SEN525JQ | Background job driver | Available |
| SEN527 / SEN529 | Enrolment data build (batch) | Not found |
| SEN528 | Report writer (WORKF999) | Not found |
| SGM580 | Program authorization (SCH category) | Available |
| SGM670 | User email address check (employee master) | Available |
| SGM525 / DAT505 / DAT506 / DAT507 / DAT508 / DATCHG / DATGET / IDATE | Date handling and validation | Available |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ADDLFMBR, ZAPMBR | Work-file member management | Available |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

## 7. Observations (source hygiene)

- O-01: The display format header text carries "Event performance reporting
  selection screen", which does not match this menu. The on-screen title is
  taken from the program's TTL message ("School Enrolment Download ( 3 Years )").
  Copy artifact from another program.
- O-02: The future-month gate (ERR,3 "As at month must be <= system month.") is
  commented out with a 30124 marker (change 301224 "Temporary allow future
  month"); ERR,3 is defined but unreachable.
- O-03: The "Cmd 07 = Accept Selections" label on the screen is a copy artifact;
  this screen has no multi-selections to accept (only As At Month and optional
  schedule).
- O-04: In SEN525CL the scheduled-path MSGJOBQ call has no PARM (the immediate
  path passes 'SEN525JQ  '); the submission confirmation may not display for
  scheduled runs.
- O-05: In SEN525JQ the ZAPMBR('WORKF999') cleanup line is commented out
  (271224 "Temporary stop remove work file WORKF999"); the output member is
  retained after each run.
- O-06: In SEN525JQ the &TITLE parameter (passed to SEN528 and
  DEV567/DEV584) and the &EMAIL / &MSGTX1 / &MSGTX2 parameters (passed to
  DEV584) are never assigned; blank values are passed.
- O-07: Work-file member allocation (MBRGET/ADDMBR/ADDLFMBR) happens inside the
  background job rather than the controller, so the member name is not known to
  the interactive session.
- O-08: The From-month computation (WREPYM - 35 with month normalization) is
  the source of the 301122 "Amend month from compute error" boundary fix for
  the month-00 case.
