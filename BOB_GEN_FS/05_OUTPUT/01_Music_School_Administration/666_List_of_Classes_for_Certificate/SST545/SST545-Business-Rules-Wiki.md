# List of Classes for Certificate

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the List of Classes for Certificate module
(menu S666: controller program SST545CL, interactive program SST545, batch
class-list print program SST546) in plain business language. It is one of
four module documents; the companion documents are the User Stories, the
ERD, and the Complete Functional Specification (which embeds this wiki in
full).

The module lets an authorized user select the criteria for a class listing
used in certificate production -- a certificate type, a printing year/month,
optionally one school/store, and optionally one course unit -- and then
submits the actual listing as a batch print job. The screen only collects
and validates the selection; the listing itself is produced by the batch
program, whose source is not staged.

Source basis: staged members SST545CL.CLP (53 lines), SST545.RPG (280 lines)
and SST545FM.DSPF (73 lines) in
01_SOURCE_FILE\SST545CL_List_of_Classes_for_Certificate, plus staged
definitions/callers of the shared utilities and files listed in section 8.
No live system access was used; wherever the staged source cannot prove a
behaviour, the statement reads exactly "Unable to determine from source
code."

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The List of Classes for Certificate menu option supports certificate
production. The user picks the kind of certificate to produce classes for,
the year and month whose classes are to be listed, and (optionally) narrows
the run to a single school/store and/or a single course unit; the screen
confirms each choice with its description as it is made. On Accept the
controller submits the batch class-list print program (SST546) to the
configured print job queue and announces the submission.

| Program | Type | Purpose |
|---|---|---|
| SST545CL | CL controller | Resolve the print job queue from system option 8228 (via MENU16); run the selection screen; on accept submit the batch class-list job SST546; announce the submission (MSGJOBQ). The staged controller contains no user-access check program call |
| SST545 | Interactive RPG | One selection screen: collect and validate the certificate type, the printing year/month, the optional school/store and the optional course unit; look up and display descriptions; return the accept or cancel outcome |
| SST545FM | Display file | The selection screen (green-screen title: 'Printing List Of Classes For Certificate') |
| SST546 | Batch class-list print program | Runs as a batch job and produces the actual class listing. Source not staged: content, layout, data scope and destination are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module. The selection travels to the batch job as job
parameters only -- this module writes no work file that the certificate
printing chain would consume.

## 2. How to Access This Module

This module is offered as menu option "List of Classes for Certificate"
(S No 666) in the Music School Administration menu. Unlike many sibling
modules, the staged controller does not call an access-check program
(no SGM580, no GETUSR): entry is gated by the calling menu itself and by
IBM i object authority on the programs and files.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 666) | (option number not confirmed from source) | SST545CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SST545-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Class Listing for Certificate Selection Screen | P0 | BR-001 |
| US-002 | Choose the Certificate Type | P0 | BR-002, BR-003 |
| US-003 | Choose the Printing Year and Month | P0 | BR-004, BR-005, BR-006 |
| US-004 | Narrow the Listing to One School or Store | P1 | BR-007, BR-008, BR-009 |
| US-005 | Narrow the Listing to One Course Unit | P1 | BR-010, BR-011, BR-012, BR-013 |
| US-006 | Accept the Selection or Return Without Printing | P0 | BR-014, BR-015 |
| US-007 | Have the Class List Job Submitted and Announced | P0 | BR-016, BR-017, BR-018 |

## 4. Business Rules

### BR-001: The staged controller performs no user-access check

The CL controller starts by resolving the job queue and then runs the
selection screen directly: there is no call to a user-group/level access
check (no SGM580, no GETUSR) and no program-name (PRGNM) authorization
parameter anywhere in the staged controller. Access to the module is
therefore enforced only by the calling menu and by IBM i object authority.

Source: SST545CL.CLP lines 28-39 -- the only calls before the screen are
MENU16 (option 8228) and SST545; no RTVUSRPRF and no access-check call
exist in the member.

### BR-002: A certificate type must be entered

The Certificate Type field is mandatory. If it is blank on any Enter
(including Accept), the screen shows "Certificate Type must not be blank !"
and the field is locked until a value is entered.

Source: SST545.RPG lines 108-112 -- blank test on the certificate type,
message 07 loaded to the error line, field lock indicator 25.

### BR-003: The certificate type must be a valid certificate-table value; '?' steps through the valid values

The certificate type is a one-character code held in the shared certificate
type table (table key SGUCTY). Entering '?' replaces the entry with the
next value taken from that table. After the entry (however obtained) the
program looks the code up in the table: an unknown code is rejected with
"Certificate Type not valid !" and the field is locked; a valid code has
its description displayed beside the field.

Source: SST545.RPG lines 114-131 ('?' lookup via TBLF03, description and
found flag via TBLF04 on table SGUCTY, message 08, field lock 25) and
lines 224-240 (GETTYP subroutine calling TBLF04 and filling the certificate
description).

### BR-004: A printing year/month must be entered

The Printing YYYYMM field is mandatory. If it is left zero, the screen shows
"Student YYYYMM From must not be blank !" (the table's legacy wording for
this message) and the field is locked until a value is entered.

Source: SST545.RPG lines 135-138 -- zero test on the year/month, message 01,
field lock indicator 26; message text at lines 270-271 of the program's
message table.

### BR-005: The year/month must form a real calendar month

The entered six-digit value is read as year-month, combined with day 01 to
form a full date and converted to day/month/year form; if it does not form
a valid calendar date (for example month 13), "Year/Month must be in YYYYMM
format." is shown and the field is locked.

Source: SST545.RPG lines 139-163 -- first-of-month date built from the
year/month (day 01), converted with DAT507 (YMD to DMY), calendar validity
checked by SGM525, message 04, field lock 26.

### BR-006: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506), which reads the allowed from/to years from its own options
file. Outside the allowed range, the utility's own message text is shown on
the error line and the field is locked. The same year-range check is issued
a second time immediately afterwards; a second failure can therefore never
occur after a first pass.

Source: SST545.RPG lines 165-173 and the identical repeat at lines 178-186
-- DAT506 called on the derived date, utility message, field lock 26.

### BR-007: The school/store is optional; zero means all schools

If the School/Store number is 0 (left blank), the listing covers every
school/store: the school-name position on the screen shows "ALL SCH ".

Source: SST545.RPG lines 198-201 -- zero test on the school number, the
school name display set to "ALL SCH ".

### BR-008: A school/store that is entered must exist

Any non-zero school/store number is looked up in the shared school/store
master: an unknown number is rejected with "School Selected does not exist
!" and the number field is locked; a known number has its store name
displayed beside the field.

Source: SST545.RPG lines 188-196 -- chain on the school number against the
store master (TBLSTR), name taken when found, message 06 with field lock 21
when not found.

### BR-009: Cmd 03 searches the school/store master

Cmd 03 opens the shared store-search utility (TBL009). If the user picks a
store there, the chosen store number is placed in the School/Store field and
its name is fetched for display (name blanked if the master has no such
row); cancelling the search (or a zero return) leaves the entered number
unchanged. After the search the screen continues through the full
validation chain before re-displaying.

Source: SST545.RPG lines 75-86 -- Cmd 03 handler calling TBL009 with the
current number, copy-back when non-zero, chain to TBLSTR with indicators 89
for the name display.

### BR-010: The course unit is optional; blank means all course units of the certificate type

If the Course Unit Code field is left blank, the listing covers every
course unit of the chosen certificate type: the description position shows
"ALL CRSE". An earlier rule that made the course unit mandatory (message
09) is commented out in the source.

Source: SST545.RPG lines 203-211 -- blank test on the course unit code,
description set to "ALL CRSE"; the rejected-entry branch (message 09, lock
23) is present only as commented-out code (lines 206-208).

### BR-011: A course unit that is entered must exist

Any entered course unit code is looked up in the course unit master (by
short name). A code that does not exist is rejected with "Course Unit
selected does not exist !" and the field is locked.

Source: SST545.RPG lines 244-264 -- GETDSC subroutine: chain of the course
unit code against SGMCCUL1, message 05 with field lock 23 on a not-found.

### BR-012: A course unit must belong to the chosen certificate type

A course unit that exists must additionally carry the selected certificate
type on its master record. If the course unit's certificate type differs
from the chosen one, the screen shows "Course Unit Code not exist for
Certificate Type !" and locks the course unit field. A matching course unit
has its description displayed beside the field.

Source: SST545.RPG lines 244-256 -- GETDSC subroutine: after the chain, the
course unit's certificate type is compared with the entered certificate
type; message 10 with lock 23 on mismatch, description taken on match.

### BR-013: Cmd 04 searches the course unit master

Cmd 04 opens the shared course unit search (SGM551) in enquiry mode. If the
user picks a course unit, its short name is placed in the Course Unit Code
field and immediately validated against the certificate type (BR-011,
BR-012) before the screen re-displays; cancelling the search (blank return)
brings the user straight back to the selection screen unchanged.

Source: SST545.RPG lines 93-103 -- Cmd 04 handler: search called with unit
number zeroed and the current code passed as the starting short name; blank
return goes back to the screen; otherwise the code is copied, the GETDSC
subroutine validates it, and the screen re-displays.

### BR-014: Every entry is validated on each pass of the screen

After every display pass (Enter or Cmd 03), the program validates the whole
selection -- certificate type, year/month, school, course unit -- in that
order; the first failure shows its message, locks the affected field and
re-displays the screen. Cmd 04 short-circuits back to the screen after its
own validation (BR-013). Nothing is accepted and the loop only ends on
Cmd 01 or on a Cmd 07 pass with every check satisfied.

Source: SST545.RPG lines 60-215 -- the validation chain runs after every
EXFMT; line 213 returns to the screen unless Cmd 07 (key KG) is set.

### BR-015: Cmd 01 (Return) cancels without submitting anything

Cmd 01 at any time ends the module: the interactive program returns the
cancel outcome (key KA) to the controller, which ends immediately -- no job
is submitted. The module holds no temporary data that needs cleaning up (no
working files are used by this module).

Source: SST545.RPG lines 68-71 -- Cmd 01 handler sets command key KA and
exits; SST545CL.CLP line 41 -- IF &KEY *EQ 'KA' THEN GOTO END.

### BR-016: Accept submits the batch class-list job to the configured print queue

On Cmd 07 (Accept Print) with all validations passing, the controller reads
the configured print job queue name from system option 8228 (shared option
lookup MENU16) and submits the batch class-list print program SST546 as job
"SST536" on that queue, passing exactly four values: the certificate type,
the printing year/month, the school/store number (as text; 0 = all) and the
course unit short name (blank = all). The submitted job's name (SST536)
does not match the program it runs (SST546); the source does not explain
why (flagged in Known Gaps). The run is always immediate -- no scheduling
attributes are used.

Source: SST545CL.CLP lines 28-33 (CHGVAR 8228, CALL MENU16, job queue from
the option value) and lines 43-49 (numeric-to-text conversions and SBMJOB
CMD(CALL PGM(SST546) PARM(&CTYPE &CYYMMC &WTRNUC &WGUSNM)) JOB(SST536)
JOBQ(&JOBQ)).

### BR-017: The submission is announced to the user

After the job is submitted, the controller calls the shared job-queue
message program (MSGJOBQ) with the reference 'SST546', so the user sees a
confirmation screen naming the submitted job before returning to the menu.

Source: SST545CL.CLP line 51 -- CALL MSGJOBQ PARM('SST546'), after the
SBMJOB and before ENDPGM.

### BR-018: This module writes no data; the class list belongs to the batch job

Nothing in this module writes a work file or a class list: the selection
exists only as program variables and as the four parameters of the
submitted job. Whether the batch job SST546 writes its class list to a
work file that the certificate-printing jobs consume, or straight to a
spool, is Unable to determine from source code (SST546 is not staged).
Within the staged source of this module there is no reference to any other
certificate-printing program.

Source: SST545.RPG file declarations lines 7-10 (one workstation file, two
read-only input files, no output file) and SST545CL.CLP lines 48-49 (the
selection is passed as SBMJOB parameters only).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "List of Classes for Certificate" from the menu; the
   controller SST545CL starts. There is no access-check program call in the
   controller; access rests on the menu and object authority.
2. The controller resolves the print job queue name from system option 8228
   (MENU16) and runs the selection screen.
3. The screen shows: Certificate Type, Printing YYYYMM, School/Store,
   Course Unit Code, the system date banner and the command help lines.
4. The user enters the certificate type (or presses '?' in that field to
   step through the valid certificate types; the description appears beside
   the field) and the printing year/month.
5. Optionally the user narrows the run: a school/store number (or Cmd 03 to
   search the store master; 0 keeps "ALL SCH "), and/or a course unit code
   (or Cmd 04 to search the course unit master; blank keeps "ALL CRSE "). A
   picked course unit must belong to the chosen certificate type.
6. On Cmd 07 (Accept Print) the screen validates everything; on any failure
   the message is shown, the affected field is locked, and the screen is
   re-displayed. Cmd 01 (Return) exits at any time.
7. On a fully passing accept, the screen returns the accept outcome with the
   four selections to the controller.
8. The controller converts the year/month and school number to text, submits
   the batch program SST546 as job "SST536" on the option-8228 queue with
   the four selections, and displays the job-queued confirmation (MSGJOBQ).
9. The batch job SST546 later produces the class listing (content, layout
   and destination: Unable to determine from source code -- SST546 not
   staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: List of Classes for Certificate"] --> B["Controller SST545CL starts; no access check program call"]
    B --> C["Print job queue read from system option 8228 via MENU16"]
    C --> D["Selection screen shown: certificate type, printing year and month, school, course unit"]
    D --> E{"Cmd 01 Return pressed"}
    E -- "yes" --> F["End: no job submitted"]
    E -- "no" --> G{"Cmd 03 school search pressed"}
    G -- "yes" --> H["Store search utility returns a school number; store name fetched"]
    H --> V
    G -- "no" --> I{"Cmd 04 course unit search pressed"}
    I -- "yes" --> J{"Search returned a course unit code"}
    J -- "yes" --> J2["Code entered and validated against the certificate type"]
    J2 --> D
    J -- "no, search cancelled" --> D
    I -- "no" --> V["Full validation chain runs for every pass"]
    V --> L{"Any validation fails"}
    L -- "yes" --> M["Error message shown, affected field locked"]
    M --> D
    L -- "no" --> N{"Cmd 07 Accept Print pressed"}
    N -- "no" --> D
    N -- "yes" --> O["Accept outcome with the four selections returned to controller"]
    O --> P["Batch program SST546 submitted as job SST536 on the option 8228 queue"]
    P --> Q["Job-queued confirmation shown by MSGJOBQ"]
    Q --> R["End; batch job produces the class listing"]
```

## 6. Validation Rules

All validations run in the interactive program on every screen pass; any
failure loads the message onto the screen error line, locks the affected
field, and re-displays the screen. Accept (Cmd 07) is processed only after a
pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Certificate type entered | Certificate Type | "Certificate Type must not be blank !"; type locked |
| V2 | Certificate type exists in the certificate type table | Certificate Type (after '?' stepping, if used) | "Certificate Type not valid !"; type locked |
| V3 | Printing year/month entered | Printing YYYYMM | "Student YYYYMM From must not be blank !"; year/month locked |
| V4 | Year/month forms a real calendar month | derived first-of-month date | "Year/Month must be in YYYYMM format."; year/month locked |
| V5 | Year/month within allowed year range | derived first-of-month date | message supplied by the shared year-range program; year/month locked |
| V6 | School/store number exists (when non-zero) | School/Store | "School Selected does not exist !"; school number locked |
| V7 | Course unit exists (when entered) | Course Unit Code | "Course Unit selected does not exist !"; course unit locked |
| V8 | Course unit belongs to the chosen certificate type | Course Unit Code vs Certificate Type | "Course Unit Code not exist for Certificate Type !"; course unit locked |

Notes: the course-unit-mandatory rule (message 09) exists in the message
table but its check is commented out in the source and is not enforced; a
second identical year-range check follows the first and can never fire
separately (see BR-006).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Store / school (TBLSTR) | The master list of schools/stores: number and name | existence check and Cmd 03 search; name shown beside the number |
| Course unit (SGMCCU, via its short-name view SGMCCUL1) | The course unit master: short name, description and the certificate type it belongs to | existence check, certificate-type binding and Cmd 04 search; description shown |
| Certificate type code (TBLFLD, read via the shared table utilities) | The certificate type code table (table key SGUCTY): one-character codes and their descriptions | validity check, '?' stepping and description display |
| Menu control (MENUCTL) | Control record read once at start; its two same-named control lines fill the screen control lines | read-only; any broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the class-list job | read-only lookup |
| Report job request (no physical file -- parameter set) | Certificate type, printing year/month, school number (text), course unit code | passed to the batch job on accept; nothing is written to disk by this module |
| Class listing output (physical file Unable to determine from source code) | The class records the batch job SST546 lists for the chosen criteria | produced only by the batch job (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SST545 | SST545CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SST545CL | System option 8228 lookup (print job queue name) | Available (staged, SST930 module folder) |
| SST546 | SST545CL (SBMJOB, as job SST536) | Batch class-list print job | Not found |
| MSGJOBQ | SST545CL | Job-queued confirmation message | Available (CTLSRC) |
| DATE10 | SST545 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SST545 (twice) | Date format conversion | Available (CTLSRC; staged with real content) |
| SGM525 | SST545 | Calendar date validity check | Available (staged, _SUBPROGRAMS with real content) |
| DAT506 | SST545 (twice -- the second call is a redundant repeat) | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS with real content) |
| TBLF03 | SST545 | Next-value lookup from the certificate type table ('?') | Available (MMSRC; staged with real content) |
| TBLF04 | SST545 | Table description lookup for the certificate type | Available (MMSRC; staged with real content) |
| TBL009 | SST545 (Cmd 03) | Store/school search utility | Not found (staged copy is a 3-line placeholder; interface known from the call site) |
| SGM551 | SST545 (Cmd 04) | Course unit search | Available (staged, own module folder) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST545FM | SST545 (as workstation file SST545FMCF per the file declaration) | The selection screen | Available (SCSRC) -- staged with this module |
| MENUCTL | SST545 | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| TBLSTR | SST545 (and TBL009) | Store/school master (number, name) | Available (MMSRC); file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| SGMCCUL1 | SST545 | Short-name view of the course unit master (description, certificate type) | Available; logical over SGMCCU; definition staged (SGMCCUL1.lf and SGMCCU.pf in _SUBPROGRAMS) |
| TBLFLD | TBLF03/TBLF04 (called by SST545) | Field/code value table holding the certificate types (key SGUCTY) | Available (MMSRC); file definition staged (TBLFLD.pf in _SUBPROGRAMS) |
| OPTIONS | MENU16 (called by SST545CL) | Option 8228 = print job queue name | Available (CTLSRC) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | No in-program check in the staged controller | No SGM580/GETUSR call exists in SST545CL; enforcement rests on the calling menu and IBM i object authority (BR-001) |
| Accept the run | No additional in-program check in the staged source | The controller hands the internal-user-number slot to the screen as a constant zero and the screen never uses it; nothing identifies the requester in the submitted job |

Risk notes: the class listing supports certificate production for any school
and course unit; nothing in the staged source restricts a user to their own
school. Whether the batch job SST546 applies any school scoping is Unable
to determine from source code (not staged). Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Seven of the ten entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Student YYYYMM From must not be blank ! | Printing year/month left zero (legacy wording; the field label is "Printing YYYYMM") |
| 02 | Student YYYYMM To must not be blank ! | Not referenced by any active code in this program (legacy entry) |
| 03 | Payroll YYYYMM To must not be earlier than YYYYMM From ! | Not referenced by any active code in this program (legacy payroll-family wording) |
| 04 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 05 | Course Unit selected does not exist ! | Entered course unit code not found in the course unit master |
| 06 | School Selected does not exist ! | Non-zero school number not found in the store master |
| 07 | Certificate Type must not be blank ! | Certificate Type left blank |
| 08 | Certificate Type not valid ! | Certificate type not found in the certificate type table |
| 09 | Course Unit must not be blank ! | Its check is commented out; not shown (course unit is optional -- BR-010) |
| 10 | Course Unit Code not exist for Certificate Type ! | Course unit's certificate type differs from the chosen certificate type |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is displayed verbatim on the screen
when it flags the date.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch print program not staged | SST546 is not in staging: the class listing's content, layout, data scope, destination (spool or work file), and any school scoping cannot be documented. Whether it writes a work file consumed by certificate-printing jobs is Unable to determine from source code. | BR-016, BR-018; US-007 |
| No entry authorization at all | The controller calls no access-check program and the requester is not identified to the batch job (the internal-user-number slot is passed as a constant zero and unused). Anyone who can run the CLP can queue the class-list job for any school. | BR-001, BR-016; US-001, US-007 |
| Submitted job name mismatch | The batch program is SST546 but the job is submitted under the name "SST536"; operator follow-up by job name will not find "SST546". As-coded behaviour, reported as-is. | BR-016; US-007 |
| Store search utility is a placeholder | TBL009 is staged only as a 3-line placeholder; its search-screen behaviour is inferred from the call site, not verifiable from staged source. | BR-009; US-004 |
| Legacy error wording | Messages 01-03 still carry "Student YYYYMM From/To" and "Payroll YYYYMM To" wording from a payroll-family program; entries 02/03 are unused and 09's check is commented out. Screen wording may confuse users. | BR-004; section 10 |
| Cmd 03 runs the full validation chain | Pressing the school-search key falls through into the whole validation chain, so a school search on an otherwise-incomplete screen first raises validation errors (certificate type blank, etc.); Cmd 04 does not. As-coded behaviour. | BR-009, BR-014; US-004 |
| Menu control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen control lines; the chain key is not visible in the staged definition); any other contribution is Unable to determine from source code. | US-001 |
| Screen time field not fed | The screen shows a "Time.:" position at row 2, but the program keeps its clock value in an internal field whose name does not match the screen field; no staged statement fills the displayed time. The value actually displayed is Unable to determine from source code. | US-001 |
| Display file declares a print portion | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the listing is produced by the batch program. | US-001 |
| Related certificate chain not referenced here | The batch program named by this module's source is SST546. None of the sibling certificate-chain menu programs (S667 SST538 request, S668 SST702 batch select, S669 SST741 individual print) is named anywhere in this module's staged source; their relationship to this listing is Unable to determine from source code. | BR-018 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SST546** (the batch class-list program) so the
   end-to-end listing behaviour, destination and school scoping are known
   and documented.
2. **Add an explicit access check** (or an equivalent modern authorisation)
   at entry: today the staged controller contains none, and the requester is
   not carried into the job.
3. **Align the job name with the program** (submit as SST546, not SST536) so
   operators can find the job.
4. **Replace the shared utilities** (DATE10, DAT506, DAT507, SGM525, TBLF03,
   TBLF04, TBL009, SGM551, MENU16, MSGJOBQ) with native IBM i / platform
   features (SQL validation, lookup views, job submission messaging).
5. **Clean the message table**: retire unused legacy messages 02/03 and the
   commented-out course-unit-mandatory check (message 09), or restate them
   in current terminology ("Printing YYYYMM" rather than "Student YYYYMM
   From").
6. **Decide the fate of the dead screen pieces**: the unused print portion,
   the never-fed time field, the two never-set field attributes, and the
   unused control record chain key should be wired up or removed.

---

*Document standard: Business View v2 | Built December 2026 from staged source
only*
