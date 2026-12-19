# Act Student Cls & Initial Cls Download -- Business Rules Wiki

| Metadata | Value |
|---|---|
| Module | S533 -- Act Student Exist / Init Cls Download |
| Menu program | SST985 (CL wrapper SST985CL, screen SST985FM) |
| Batch programs | SST986JQ (calls SST987, SST986) |
| Source library | BIBASSRC/SCSRC |
| Screen title (source) | "Act Student Cls & Initial Cls Download" |
| Last change in source | 2018-12-07 create (TAYLH); 150322 (TAYLH) -- add As at Course Fee & GST base on student sts |
| Document standard | v2 Business View (md) |

## 1. Purpose

Produces an extract, as at a chosen date, of every active student within the
selected school(s) and course unit(s), together with each student's As-At class
(school, class, course unit, start/end dates), the student's initial class
record (initial school, class, unit, start/end dates), and the course fee and
GST amount as at that date. The result is built in a single background job and
delivered by email as a CSV attachment. The screen is "Extract Active Student
By As At Date"; unlike the month-based extract modules (S531/S532) it uses a
full As-At date (DD/MM/YYYY) instead of a report month.

## 2. Access and Authorization

- No in-module call to SGM580 was found in SST985CL. Access is controlled by
  menu access plus IBM i object authority.
- When a single school code is typed, only its existence is checked
  (ERR,1). The school authorization check (SGM527, ERR,16 "You are not
  authorised to access this school") is present in the source but commented
  out (29022), so the "not authorised" rejection is inactive in this module.
- Course units are validated against the course unit reference (SGMCCUL1); a
  further chain into the course code file (SGMCCT) gates ERR,17 -- see
  Observation O-05.
- The logged-in user is resolved via MENUPRF; if the user is not found the
  internal user number is set to 0 (used only in the commented-out authority
  check).

## 3. Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | School is optional. If a single code is entered, it must exist in the school master (TBLSTR); otherwise "School code does not exist." (ERR,1). The authorization check (ERR,16) is commented out and not enforced. | CHKSTR |
| BR-02 | Course unit is optional. If entered, it must exist in the course unit reference (SGMCCUL1); otherwise "Course unit does not exist." (ERR,2). If found, a chain into the course code file (SGMCCT) is performed and the error path (ERR,17) is entered when a course code is found -- see O-05. | CHKCRU |
| BR-03 | The "Student Active As At" date (DD/MM/YYYY) is required; a zero/blank value is rejected. The ERR,9 text reads "Report month must not be blank !" -- wording/field mismatch, see O-02. | SST985.RPG |
| BR-04 | The As At date must be a valid calendar date (SGM525; ERR,10 text "Report month must be in YYYYMM format" -- mismatch) and within the supported year range (DAT506). | SST985.RPG |
| BR-05 | The As At date field is pre-filled with the current system date (DAT508) when the screen opens, and converted from DMY to YMD before submission. | INIT / validation |
| BR-06 | Cmd 02 (Multi School) opens the shared multi-school selection (SST632); Cmd 04 (Multi Course Unit) opens the shared multi-course-unit selection (SST633). If a selection is returned ("Y") the name field shows "Multi-selected" and the code field is write-protected; the multi selections are written to the school work file (WRKDLC) and course-unit work file (WRKDPT). | SST985.RPG Cmd 02/04 |
| BR-07 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,5 / ERR,7 pattern). The date must be valid, in a supported year, and not before the current date (ERR,5 / ERR,6). The time must be a valid HHMMSS value (ERR,8) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SST985.RPG schedule validation |
| BR-08 | Cmd 07 (Accept Selections) writes a single selected school to WRKDLC and a single selected course unit (unit number row with department, sub-department and class fields zeroed) to WRKDPT, then returns to the controller with ACCEPT. Multi selections are already in the work files. | WRTDTA |
| BR-09 | Cmd 01 (Return) cancels: the controller removes the WRKDLC and WRKDPT work-file members and submits no batch job. | SST985CL |

## 4. Batch Processing Rules (SST985CL / SST986JQ / SST986)

| No | Rule | Source basis |
|---|---|---|
| BR-10 | On accept, the controller obtains a unique work-file member (MBRGET), queries menu option 9322 (MENU16) for the background job queue name, and submits one background job (SST986JQ) with the As At date, multi-school flag, multi-course-unit flag and member ID. If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SST985CL |
| BR-11 | The background job creates its own work-file members (SGPOST1 message file, WORKFILE output, WRKSSN student-active list opened as share) and overrides all of them plus the WRKDPT/WRKDLC selection files to the run's member. | SST986JQ |
| BR-12 | SST987 (called with the multi flags and the As At date) builds the student-active list (WRKSSN). SST987 source was not found in any searched library; its selection rules are: Unable to determine from source code. | SST986JQ |
| BR-13 | The student-active list is re-opened with OPNQRYF, ordered by student number, class day, SSNTX2 and SSNTX1, before the report program reads it. | SST986JQ |
| BR-14 | SST986 reads each student row and outputs, per student: student number and name (student master SSTMSX), school short name (TBLSTR), As-At class number, course unit and unit description (SGMCCU), class start/end dates; then the initial class block from the student initial class record (SSTMTML1) and the class master (SGMCLS): initial school, initial class number, initial course unit and description, initial class start/end dates. | SST986 GETDTA |
| BR-15 | The As-At course fee is looked up in the course unit fee table (SGMCUF) by course unit + school + class day, taking the record whose effective-from/effective-to window covers the As At date; if none exists for the student's school the lookup is retried at the all-store level (school = zero). Fee = tuition + faculty + miscellaneous + assistant fees. | SST986 GETFEE |
| BR-16 | Mid-month proration (fee halved when the class started or ended mid-month) and the discount computation (SST609 call) exist only as commented-out code; the run therefore writes the full As-At fee with a zero discount amount. | SST986 GETFEE |
| BR-17 | The GST rate is obtained from the GST code stored in OPTIONS (key 7503) via GETGST, effective as of the As At date (not the system date). GST amount = (fee - discount) x rate / 100; if the code is not valid the rate is 0. | SST986 GETRAT / GETFEE |
| BR-18 | Output layout: a title row ("Active Student Class and initial Class Details As At DD/MM/YYYY"), a column header row, then one detail row per student (512-column fixed record) in the WORKFILE; the message file is written to SGPOST1 with CRLF line endings and the CSV with PC-ASCII, LF line endings. | SST986 O specs / SST986JQ CPYTOIMPF |
| BR-19 | Delivery: DEV567 prepares the CSV export, DEV568 resolves the message and attachment file names (options 36/37), DEV584 sets up the email parameters (values passed are blank -- see O-07), and SMLFTPC1 transfers the message file and CSV attachment to the mail and attachment targets configured in menu options 200 and 214. | SST986JQ |
| BR-20 | If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. Cleanup removes all overrides and the SGPOST1, WORKFILE, WRKSSN, WRKDPT and WRKDLC work-file members. | SST986JQ MONMSG / END |

## 5. Output

- Email with a message file (SGPOST1 export) and a CSV attachment: one row per
  active student -- Student#, Student Name, School, Class#, Course Unit,
  Description, Start Date, End Date, Initial School, Initial Class#, Course
  Unit, Description, Init Class Str Date, Init Class End Date, As at Mth Course
  Fee, As at Mth GST Amt -- prefixed by a title row and a column header row.

## 6. Dependencies and Availability

| Program | Role | Availability |
|---|---|---|
| SST985CL / SST985 / SST985FM | Screen and wrapper | Available |
| SST986JQ | Background job driver | Available |
| SST986 | Student detail + fee/GST writer | Available |
| SST987 | Student-active list build (batch) | Not found |
| SST632 / SST633 | Multi-school / multi-course-unit selection | Available |
| SGM525 / SGM527 | Date validity / school authorization (commented out) | Available |
| DATE10, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, IDATE | Date handling and validation | Available |
| GETGST | GST rate lookup | Available (MMSRC) |
| MENU16, MENU55, MENUCTL, MENUPRF, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ZAPMBR | Work-file member management | Not found |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |
| SST609 | Discount lookup (commented out in SST986) | Unable to determine from source code |

## 7. Observations (source hygiene)

- O-01: The display format header text carries "Event performance reporting
  selection screen", which does not match this menu. The on-screen title
  (row 2) is "Act Student Cls & Initial Cls Download". Copy artifact from
  another program.
- O-02: ERR,9 ("Report month must not be blank !") and ERR,10 ("Report month
  must be in YYYYMM format.") guard the As At DATE field (DD/MM/YYYY).
  Message/field wording mismatch.
- O-03: ERR,3, ERR,4, ERR,11 to ERR,15 and ERR,18 are defined in the message
  list but not referenced by any validation in SST985.RPG. Copy artifact.
- O-04: The school-authorization block (SGM527 call and ERR,16 handling) in
  CHKSTR is commented out with a 29022 marker; only the school-existence check
  is active.
- O-05: In CHKCRU the chain into SGMCCT enters the error path (ERR,17
  "Course code does not exist for course unit selected") when a course code IS
  found for the unit, and clears the lock when it is not found. The
  condition/message relationship is not clear from source; the rule is
  documented as observed.
- O-06: In SST985CL the scheduled-path MSGJOBQ call has no PARM (the
  immediate path passes 'SST986JQ  '). The submission confirmation may not be
  displayed for scheduled runs.
- O-07: In SST986JQ the &TITLE parameter (passed to SST986 and DEV567/DEV584)
  and the &EMAIL / &MSGTX1 / &MSGTX2 parameters (passed to DEV584) are never
  assigned; blank values are passed.
- O-08: The half-month proration blocks (15032) and the SST609 discount call
  in SST986 GETFEE are commented out; only the full As-At fee and GST are
  produced. The 150322 change note ("Add As at Course Fee & GST base on
  student sts") matches the active code.
