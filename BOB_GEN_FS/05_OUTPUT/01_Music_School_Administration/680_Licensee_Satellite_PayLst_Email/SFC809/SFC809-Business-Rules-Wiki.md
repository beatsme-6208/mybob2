# Licensee/Satellite PayLst - Email

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite PayLst - Email
module (menu S680: controller program SFC809CL, interactive program SFC809,
batch job program SFC809JQ) in plain business language. It is one of four
module documents; the companion documents are the User Stories, the ERD, and
the Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request a Licensee/Satellite teacher
payroll listing for a chosen teacher-payroll year/month and a range of
licensee/satellite identifiers. The request can optionally be marked so the
pay list is delivered as a PDF file by e-mail attachment instead of (or in
addition to) printed output -- but only the request itself is collected by
this module. The actual listing production and the e-mail sending happen in
the batch job SFC809JQ, whose source is not staged.

Source basis: staged members SFC809CL.CLP (67 lines), SFC809.RPG (260 lines),
SFC809FM.DSPF (72 lines) in
01_SOURCE_FILE\SFC809CL_LicenseeSatellite_PayLst_Email. No live system access
was used; wherever the staged source cannot prove a behaviour, the statement
reads exactly "Unable to determine from source code."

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

The Licensee/Satellite PayLst - Email menu option supports the monthly
distribution of licensee/satellite teacher payroll lists. The user chooses a
range of licensee/satellite identifiers (defaulted to the full range the user
is authorized for), the teacher payroll year/month, and -- if the user has an
e-mail address registered in the employee master -- optionally marks a
one-character PDF flag. On accept, the controller submits the batch job
SFC809JQ to the configured job queue; the batch job produces the pay list and
performs the e-mail delivery. The screen legend states the intent directly:
the PDF option is "To receive report in PDF format through E-mail attachment"
and it goes "To both sender and Teacher who has email address".

| Program | Type | Purpose |
|---|---|---|
| SFC809CL | CL controller | Access check (SGM580); run the selection screen; resolve the job queue from system option 8228; submit the batch job SFC809JQ (job name PAY_LIST) immediately; announce the submission (MSGJOBQ) |
| SFC809 | Interactive RPG | One selection screen: default and validate the licensee/satellite id range against the user's access list, validate the payroll year/month, gate the PDF e-mail option on the user having an e-mail address, and return the accept or cancel outcome |
| SFC809FM | Display file | The selection screen (title "Licensee/Satellite Teacher Payroll List"); defines command keys F1 (Cmd 01 = Return) and F7 (Cmd 07 = Accept Print) |
| SFC809JQ | Batch job program | Submitted as job PAY_LIST; produces the pay list and performs the e-mail delivery. Source not staged: content, layout, spool handling, PDF conversion and mail mechanism are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite PayLst - Email"
(S No 680) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC809'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 680) | (option number not confirmed from source) | SFC809CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC809-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee/Satellite PayLst - Email Selection Screen | P0 | BR-001, BR-002 |
| US-002 | Choose the Authorized Licensee/Satellite Id Range | P0 | BR-003, BR-004, BR-005, BR-006 |
| US-003 | Choose the Teacher Payroll Year/Month | P0 | BR-007, BR-008, BR-011 |
| US-004 | Optionally Request PDF E-mail Delivery of the Pay List | P1 | BR-009, BR-010 |
| US-005 | Accept the Selection or Cancel the Run | P0 | BR-012, BR-015 |
| US-006 | Have the Pay List Job Submitted and Announced Automatically | P0 | BR-013, BR-014, BR-016 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC809'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own).

Source: SFC809CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC809'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The screen program resolves the user's internal user number from the menu profile file

Independently of the controller's access check, the screen program looks up
the signed-in user profile (system user) in the menu profile file MENUPRF to
obtain the internal user number. If the user profile is not in MENUPRF, the
internal user number is taken as 0, and no licensee id defaulting takes
place; with user number 0 no licensee id passes the access-list check of
BR-004/BR-005 unless the access file happens to contain rows under user
number 0 (the data content of SFRUAL is not staged: Unable to determine from
source code).

Source: SFC809.RPG -- QUSER (user profile) CHAIN MENUPRF; on miss the user
number is zeroed, otherwise it is set from the MENUSR (user number) field.

### BR-003: The licensee/satellite id range is defaulted to the user's authorized range

When the user has a non-zero internal user number, the screen reads the
licensee user access list (SFRUAL) for all licensee ids authorized to that
user and defaults "Id From" to the first authorized id and "Id To" to the
last, then pre-fills the two description fields from the licensee/satellite
master.

Source: SFC809.RPG -- user number non-zero branch: SETLL/READE loop over
SFRUAL keyed by the user number; first read id into Id From (only while it is
still zero), every read id into Id To; CHAIN SFCMST for both ends to fill
the description fields.

### BR-004: Id From is mandatory, authorized, and must exist

On every accept attempt: a blank (zero) Id From is rejected with "Licensee/
Satellite Id From must be entered." An Id From that the user is not authorized for (no row in
the licensee user access list for this user number and id) is rejected with
"You are not authorised to access this Id.Pls check." An id not present in
the licensee/satellite master is rejected with "Licensee/Satellite Id not
valid Id." In each case the Id From field is locked and the screen
re-displays. A successful master hit refreshes the description shown next to
the field.

Source: SFC809.RPG -- zero test (message 05), CHAIN SFRUAL by key list
(user number, Id From) (message 08), CHAIN SFCMST (message 07, description
blanked on miss, refreshed from SFFRDS on hit), lock indicator 23.

### BR-005: Id To is mandatory, authorized, and must exist

The same three checks run for Id To: mandatory ("Licensee/Satellite Id To
must be entered."), authorized on the access list ("You are not authorised to
access this Id.Pls check."), and present in the master ("Licensee/Satellite
Id not valid Id."). The Id To field is locked on failure.

Source: SFC809.RPG -- zero test (message 06), CHAIN SFRUAL by key list
(user number, Id To) (message 08), CHAIN SFCMST (message 07), lock
indicator 24.

### BR-006: Id To must not be lower than Id From

If Id To is less than Id From, the screen shows the (misworded) message
"Licensee/Satellite Id To must >= Licensee/Satellite Id To." -- its intended
meaning, clear from the test, is that Id To must be greater than or equal to
Id From -- and both id fields are locked.

Source: SFC809.RPG -- Id To less-than Id From test, message 09, lock
indicators 23 and 24.

### BR-007: The teacher payroll year/month is mandatory, must form a real month, and must be within the allowed year range

The six-digit "Teacher Payroll YYYYMM" value is mandatory ("Printing Year /
Month must not be blank !"). The program builds the first day of that month
(day 01) as a full date, converts it to day/month/year form, and validates
it as a real calendar date (shared routine SGM525; invalid gives "Year/Month
must be in YYYYMM format."). The year is then checked against the configured
allowed year range (shared utility DAT506, which reads range option rows and
supplies its own message "Year MUST be within  and     ."). On any of these
failures the year/month field is locked.

Source: SFC809.RPG -- zero test (message 03); year/month multiplied into an
eight-digit first-of-month date (day 01), DAT507 YMD to DMY conversion,
SGM525 validity (message 02), DAT506 year range (utility message on the
error line), lock indicator 21.

### BR-008: A future payroll month is refused

A year/month greater than the current system year/month is rejected with
"Payroll YYYYMM not allow for future month !" and the field is locked. Past
and current months are accepted at this step (existence of payroll data is
checked separately, BR-011).

Source: SFC809.RPG -- year/month compared against the current system
year/month (leading six digits of the converted system date), message 01,
lock indicator 21.

### BR-009: The PDF e-mail option is offered only to users who have an e-mail address

At program start the module calls the shared e-mail check utility SGM670,
which reads the company number from the company control file, resolves the
signed-in user profile to a staff number via the menu profile file, and
checks the employee master (SYSEMP) for a non-blank e-mail address. Only if
the user has one does the screen reveal the "Additional Feature" block: the
PDF flag field and the pink captions "To receive report in PDF format
through E-mail attachment" and "To both sender and Teacher who has email
address". Without an e-mail address the flag field stays protected
(uneditable and shown in blue) and the captions are hidden -- so such a user
cannot request e-mail delivery at all.

Source: SFC809.RPG -- SETOF 18, CALL SGM670, result 'Y' then SETON 18;
SFC809FM.DSPF -- indicator-18-conditioned caption lines and WPDF field,
N18 protected (DSPATR(PR)); SGM670.rpg (staged) -- GLCNTL company number,
MENUPRF staff number, SYSEMP e-mail presence.

### BR-010: The PDF flag accepts only X

The PDF flag must be blank or 'X'; any other character is rejected with
"Please select by 'X' only." and the flag field is locked.

Source: SFC809.RPG -- flag not blank and not 'X' test, message 04, lock
indicator 22.

### BR-011: Payroll/royalty data must exist for the requested month and id range

Before accepting, the program scans the licensee monthly payroll/royalty
period file (SFLPRD) for records of the requested year/month whose licensee
id lies within Id From..Id To. If none exist, "Payroll/Royalty records not
found, please check !" is shown and the year/month field is locked. (The
first matching record with an id beyond Id To ends the scan; the message
then means "no records within the requested id range".)

Source: SFC809.RPG -- SETLL by key list (year/month, Id From), partial-key
READE loop over the month's records, stop when the record id exceeds Id To,
found indicator 11; no record found gives message 10, lock indicator 21.

### BR-012: Cmd 07 accepts after full validation; any other key re-displays

The screen only accepts (returns the accept outcome) on Cmd 07 = Accept
Print (F7) once every rule above has passed. Pressing Cmd 01 = Return (F1)
cancels (BR-015). Pressing Enter or any other key runs all the validations
above first and then simply re-displays the screen (so even a plain Enter on
a fully valid screen re-displays rather than accepting).

Source: SFC809.RPG -- key-KA block first (cancel), then validations, then
"not key KG then GOTO START"; accept sets the returned command key to KG;
SFC809FM.DSPF -- CF01/CF07 and the row-22 legends.

### BR-013: Accept makes the controller submit the pay list job immediately

After an accept, the controller looks up the configured job queue name from
system option 8228 (via the shared option-lookup program MENU16, reading the
OPTIONS table's alpha value) and submits the batch program SFC809JQ as job
PAY_LIST on that queue. The job is always submitted for immediate
processing -- there is no schedule option on this screen. The id range, the
year/month, and the PDF flag are passed to the job as character-form
parameters (id from 3-char, id to 3-char, year/month 6-char, PDF flag 1-char).

Source: SFC809CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ from the
option alpha value; numeric-to-character conversions; SBMJOB
CMD(CALL PGM(SFC809JQ) PARM(&FIDFRC &FIDTOC &PYYMMC &PDF)) JOB(PAY_LIST)
JOBQ(&JOBQ); no SCDDATE/SCDTIME keywords anywhere in the CLP.

### BR-014: The submission is announced to the user

After submission the controller calls the shared job-queue message program
(MSGJOBQ) with the program reference 'SFC809JQ', so the user sees a
confirmation that the job was queued.

Source: SFC809CL.CLP -- CALL MSGJOBQ PARM('SFC809JQ') after the SBMJOB,
before ENDPGM.

### BR-015: Return cancels without submitting anything

Cmd 01 = Return at any time ends the module. The interactive program returns
the cancel outcome 'KA' to the controller, which ends immediately; no job is
submitted. The module holds no temporary data that needs cleaning up (no
working files are used by this module).

Source: SFC809.RPG -- Cmd 01 handler sets the command key to KA and returns;
SFC809CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END.

### BR-016: The pay list production and the e-mail sending happen in the batch job

The interactive module only collects and validates the request and submits
the job. Producing the payroll listing, generating the PDF, sending the
e-mail attachments (to the sender and to teachers with e-mail addresses),
and deciding spool handling all belong to SFC809JQ, which is not staged:
every aspect of the send step is Unable to determine from source code. The
staged evidence for the e-mail intent is the screen captions quoted in
BR-009, the PDF flag passed to the job, and the module name itself.

Source: SFC809CL.CLP -- SBMJOB of SFC809JQ with the PDF flag among its
parameters; SFC809JQ not found in staging.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite PayLst - Email" from the menu; the
   controller SFC809CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC809'). If the check does not return OK, the run ends silently.
3. The selection screen program resolves the user's internal user number
   (MENUPRF), defaults the licensee id range to the user's authorized range
   (SFRUAL, descriptions from SFCMST), and calls the e-mail check (SGM670)
   to decide whether the PDF e-mail option is offered.
4. The user confirms or edits Id From / Id To, enters the teacher payroll
   year/month, optionally marks the PDF flag with X, and presses Cmd 07
   (Accept Print); Cmd 01 (Return) cancels.
5. On Cmd 07 the screen validates the id range (mandatory, authorized,
   existing, ordered), the year/month (mandatory, real month, year range,
   not future), the PDF flag (X only), and the existence of payroll/royalty
   records for the month and id range (SFLPRD). On any failure the message
   is shown, the affected field is locked, and the screen re-displays.
6. On a fully passing accept, the screen returns the accept outcome 'KG' to
   the controller.
7. The controller reads system option 8228 for the job queue name and
   submits job PAY_LIST (program SFC809JQ) to it immediately, then displays
   the job-queued confirmation (MSGJOBQ).
8. The batch job SFC809JQ produces the pay list and performs the PDF e-mail
   delivery (how: Unable to determine from source code -- SFC809JQ not
   staged).

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite PayLst - Email"] --> B["Controller SFC809CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC809"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Screen start: user number from MENUPRF, id range defaulted from SFRUAL, PDF option offered only when the user has an email address per SGM670"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "validation fails" --> J["Error message shown, affected field locked, screen re-displayed"]
    J --> F
    I -- "no, other key" --> K["Screen re-displayed after validation"]
    K --> F
    I -- "yes, all checks pass" --> L["Accept outcome KG returned to controller"]
    L --> M["Job queue read from system option 8228 via MENU16"]
    M --> N["SBMJOB: program SFC809JQ as job PAY_LIST, immediate, id range plus year/month plus PDF flag"]
    N --> O["Job-queued confirmation shown by MSGJOBQ"]
    O --> P["Batch job produces the pay list and sends PDF by email: Unable to determine from source code"]
```

## 6. Validation Rules

All validations run in the interactive program on every screen pass; a
failure loads the message onto the screen error line, locks the affected
field(s), and re-displays the screen. Accept (Cmd 07) takes effect only after
a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From zero | "Licensee/Satellite Id From must be entered."; Id From locked |
| V2 | Id From authorized for the user | Key (user number, Id From) not in SFRUAL | "You are not authorised to access this Id.Pls check."; Id From locked |
| V3 | Id From exists in the master | Id From not in SFCMST | "Licensee/Satellite Id not valid Id."; Id From locked |
| V4 | Id To must be entered | Id To zero | "Licensee/Satellite Id To must be entered."; Id To locked |
| V5 | Id To authorized for the user | Key (user number, Id To) not in SFRUAL | "You are not authorised to access this Id.Pls check."; Id To locked |
| V6 | Id To exists in the master | Id To not in SFCMST | "Licensee/Satellite Id not valid Id."; Id To locked |
| V7 | Id To not below Id From | Id To less than Id From | message 09 (misworded, see BR-006); both id fields locked |
| V8 | Year/Month must be entered | Year/Month zero | "Printing Year / Month must not be blank !"; Year/Month locked |
| V9 | Year/month forms a real calendar month | First-of-month date checked by SGM525 | "Year/Month must be in YYYYMM format."; Year/Month locked |
| V10 | Year within allowed range | DAT506 on the derived first-of-month date | message supplied by the shared year-range utility; Year/Month locked |
| V11 | No future payroll month | Year/Month above current year/month | "Payroll YYYYMM not allow for future month !"; Year/Month locked |
| V12 | PDF flag is X or blank | Flag not blank and not X | "Please select by 'X' only."; PDF flag field locked |
| V13 | Payroll/royalty records exist for month and id range | No SFLPRD record with the month and an id within range | "Payroll/Royalty records not found, please check !"; Year/Month locked |

Note: the checks run in the order listed (V1, V2, V3 on Id From; then V4-V6
on Id To; then V7; then V8-V11 on the year/month; then V12; then V13), and
they run for every keypress after the screen display, not only for Cmd 07
(the Cmd 07 test itself comes last, after V13).

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Menu profile (MENUPRF) | The signed-in user profile -> internal user number (MENUSR) | resolved at screen start; drives id defaulting and the access-list checks |
| Licensee user access list (SFRUAL) | Rows pairing an internal user number with an authorized licensee/satellite id (SFULID) | id defaulting (BR-003) and authorization (BR-004/005); file definition not staged |
| Licensee/satellite master (SFCMST) | One row per licensee/satellite id with its 40-character description (SFFRDS) | existence check and description display; file definition not staged |
| Licensee monthly payroll/royalty period file (SFLPRD) | One row per (year/month, licensee id) for which payroll/royalty processing exists | existence check before accept (BR-011); file definition not staged |
| Employee master (SYSEMP, via SGM670) | Staff e-mail address (EMPMAL) checked to gate the PDF option | BR-009; file definition not staged |
| Menu control (MENUCTL) | Control record read once at start (chain key 1); its two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the target job queue for the pay list job | read-only lookup |
| Report job request (no physical file -- parameter set) | Id From, Id To, year/month, PDF flag, job queue | passed to SFC809JQ on accept; nothing is written to disk by this module |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC809CL | Access check (user group 'SCH', minimum level 1, program 'SFC809') | Available (staged, _SUBPROGRAMS) |
| SFC809 | SFC809CL | The selection program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SFC809 | Current date with century (day/month/year) for the screen header | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| DAT507 | SFC809 (twice) | Date format conversion (DMY to YMD at start; YMD to DMY for the month check) | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| SGM670 | SFC809 | E-mail check: does the signed-in user have an e-mail address (gates the PDF option) | Available (staged, _SUBPROGRAMS) |
| SGM525 | SFC809 | Calendar date validity check (day/month/year) | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC809 | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS) |
| MENU16 | SFC809CL | System option 8228 lookup (job queue name) | Available (staged, SST930 module folder) |
| SFC809JQ | SFC809CL (SBMJOB) | Batch pay list production and e-mail delivery job | Not found |
| MSGJOBQ | SFC809CL | Job-queued confirmation message | Available (CTLSRC; staged, _SUBPROGRAMS) |

Second-level calls inside staged utilities (not called by this module
directly): DAT508 calls DATCHG and reads INVDAT; DAT506 reads OPTIONX;
SGM670 reads GLCNTL, MENUPRF and SYSEMP; MENU16 reads OPTIONS.

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC809FM | SFC809 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| SFCMST | SFC809 | Licensee/satellite master (existence check, description) | Not found (file definition not staged; a field layout cannot be documented) |
| SFRUAL | SFC809 | Licensee user access list (defaults and per-id authorization) | Not found (file definition not staged; used by many staged SFC-family programs) |
| SFLPRD | SFC809 | Licensee monthly payroll/royalty period file (data-existence check) | Not found (file definition not staged) |
| MENUPRF | SFC809 (also SGM670) | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC809 | Control record read once at start; its two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC809' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Use a licensee/satellite id | A row in the licensee user access list (SFRUAL) pairing the user's internal user number with that id | Enforced twice per accept (Id From and Id To); also determines the defaulted range |
| Request PDF e-mail delivery | The signed-in user must have an e-mail address in the employee master (SGM670) | The flag field is protected (uneditable) without one; no further in-program check exists on the flag itself |
| The submitted job itself | No password, ticket, or re-check in the staged source | What the batch job does with the parameters is Unable to determine from source code (SFC809JQ not staged) |

Note the double identity resolution: the controller authenticates with SGM580
(school user master world) but does not pass its internal user number to the
screen program; the screen program independently resolves the internal user
number from MENUPRF. A user authorized by SGM580 but absent from MENUPRF
reaches the screen but cannot pass any id check (user number 0), as far as
the staged source shows.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Text is verbatim from the source, including the defects noted.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Payroll YYYYMM not allow for future month ! | Year/Month above the current year/month |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 03 | Printing Year / Month must not be blank ! | Year/Month left blank |
| 04 | Please select by 'X' only. | PDF flag holds anything other than blank or X |
| 05 | Licensee/Satellite Id From must be entered. | Id From left blank (zero) |
| 06 | Licensee/Satellite Id To must be entered. | Id To left blank (zero) |
| 07 | Licensee/Satellite Id not valid Id. | Id not present in the licensee/satellite master |
| 08 | You are not authorised to access this Id.Pls check. | Id not on the user's access list (SFRUAL) |
| 09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | Id To below Id From (the second "To" is a source wording defect; "From" is meant) |
| 10 | Payroll/Royalty records not found, please check ! | No SFLPRD record for the month within the id range |
| 11 | Teacher# is not valid. | Never referenced by the program -- dead message text |

In addition, the shared year-range utility (DAT506) supplies its own message
text (pattern "Year MUST be within  and     ." with the configured from/to
years inserted) for year-range failures; that text is displayed verbatim on
the screen error line.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch job not staged -- the e-mail half is undocumented | SFC809JQ is not in staging. How the pay list is produced, how the PDF is created, how the e-mail is actually sent (mail service, recipients, teacher address lookup) and what happens on send failure are all Unable to determine from source code. | BR-013, BR-016; US-006 |
| Master file definitions not staged | SFCMST, SFRUAL and SFLPRD layouts are not in staging; field lists beyond the names referenced by this program cannot be documented. | BR-003 to BR-006, BR-011 |
| Time field never filled | The screen shows "Time.:" at row 2 with an output field, but the program stores the clock time into a different variable name, so the time area is always blank. Cosmetic defect; as-coded behaviour reported as-is. | US-001 |
| Message 09 misworded | The id-order message reads "Id To must >= Id To" -- the second word should be "From". Users see a nonsense sentence for a clear rule. | BR-006 |
| Message 11 dead | "Teacher# is not valid." is defined but never shown by this program (the screen takes no teacher number). | US-002, US-003 |
| Enter runs the validations | Every keypress after display (including plain Enter) runs all thirteen checks before the Cmd 07 test; a plain Enter on an invalid screen shows errors even though the user did not request acceptance. | BR-012 |
| No error handling around job submission | Neither the MENU16 option lookup nor the SBMJOB has an error check in the controller; if the job cannot be queued, the user only sees what MSGJOBQ subsequently reports. | BR-013, BR-014; US-006 |
| Job name differs from program name | The submitted job runs on the name PAY_LIST while the confirmation message is issued for 'SFC809JQ'; job-log searches must know both names. | BR-013, BR-014 |
| Option 8228 undocumented | The job queue comes from system option 8228 (OPTIONS alpha value); the option's maintenance and description are outside this module's source. | BR-013 |
| PDF gate checks the requester, not the teachers | The staged code only checks that the requesting user has an e-mail address; whether each teacher in the range has an address is decided (if at all) in the unstaged batch job. | BR-009, BR-016 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC809JQ** (the batch list/e-mail generator) so the
   end-to-end delivery behaviour -- PDF creation, mail service, recipient
   resolution for senders and teachers, error retry -- is known and
   documented before any replacement is scoped.
2. **Fix the screen cosmetics**: fill the Time field (or remove it), correct
   the message 09 wording, and delete the dead message 11.
3. **Run accept-only validations on accept**: gate the thirteen checks (and
   the payroll-existence scan) behind Cmd 07 instead of running them on
   every keypress.
4. **Unify identity resolution**: the controller authenticates via SGM580
   while the screen program re-resolves the user number from MENUPRF; a
   modern design would resolve the user once and pass it through.
5. **Add error handling** around the option-8228 lookup and the SBMJOB, and
   consider naming the job after its program for easier operations.
6. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   with native IBM i date handling.
