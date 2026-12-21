# Licensee/Satellite Tch Pay Summary

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite Tch Pay Summary module
(menu S679: controller program SFC760CL, interactive program SFC760, display
file SFC760FM) in plain business language. It is one of four module documents;
the companion documents are the User Stories, the ERD, and the Complete
Functional Specification (which embeds this wiki in full).

The module lets an authorized user ask for a printed summary of the commission
amounts paid to teachers from licensee/satellite schools. The user picks a
licensee/satellite ID range (Id From / Id To) and a teacher payroll year/month
(YYYYMM) and accepts; the controller then submits the batch listing job
SFC758JQ to the configured print job queue for immediate processing. The screen
only collects and validates the selection; the actual summary listing is
produced by the batch job, whose source is not staged.

Source basis: staged members SFC760CL.CLP (74 lines), SFC760.RPG (235 lines),
SFC760FM.DSPF (55 lines) in
01_SOURCE_FILE\SFC760CL_LicenseeSatellite_Tch_Pay_Summary. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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
13. Modification History

## 1. System Overview

The Licensee/Satellite Tch Pay Summary menu supports the monthly reporting of
teacher commission amounts paid from licensee schools (program header: "This
report showed the commission amount paid to teacher from Licensee"). The user
opens the request screen, chooses the licensee/satellite ID range to report on
(the screen pre-fills the first and last IDs allocated to the signed-in user),
enters the teacher payroll year/month, and accepts. The controller reads the
print job queue from system option 8228 and immediately submits the batch
listing job SFC758JQ; a "job queued" confirmation is shown. There is no
schedule option: the job is always released at once.

| Program | Type | Purpose |
|---|---|---|
| SFC760CL | CL controller | Access check (SGM580 with program name 'SFC760'); run the selection screen; resolve the print job queue from system option 8228; submit the batch listing job SFC758JQ immediately; announce the submission (MSGJOBQ) |
| SFC760 | Interactive RPG | One selection screen (SCRN1): pre-fill and validate the licensee ID range against the user's allocations and the licensee master, validate the payroll year/month; return the accept or cancel outcome |
| SFC760FM | Display file | The selection screen (title: 'Licensee/Satellite Teacher Pay Summary'); fields Id From, Id To, descriptions, Teacher Payroll YYYYMM |
| SFC758JQ | Batch listing program (job) | Produces the actual summary listing as spooled output. Source not staged: content, layout and data scope are Unable to determine from source code |

The module performs no updates to any master or working file: it is a pure
request-and-submit module.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite Tch Pay Summary" (S
No 679) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC760'); a user who fails the check never sees the screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 679) | (option number not confirmed from source) | SFC760CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC760-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-01 | Open the Pay Summary Request Screen | P0 | BR-01 |
| US-02 | Start From the Licensees I Am Allocated | P1 | BR-02 |
| US-03 | Enter a Valid Licensee/Satellite Id Range | P0 | BR-03 to BR-07 |
| US-04 | Specify the Teacher Payroll Month | P0 | BR-08 to BR-10 |
| US-05 | Accept and Have the Print Job Submitted | P0 | BR-11, BR-12, BR-13 |
| US-06 | Leave Without Requesting Anything | P0 | BR-14, BR-15 |

## 4. Business Rules

### BR-01: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC760'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller itself
(the failure presentation is the shared check program's own). On success the
check also returns the user's internal user number, which drives the ID
allocation logic (BR-02, BR-05) and identifies the requester to the batch job.

Source: SFC760CL.CLP lines 40-43 -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SFC760'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-02: The Id range is pre-filled with the user's allocations

When the screen program starts and the user has a non-zero internal user
number, it scans the user-to-licensee allocation file (SFRUAL) for every
licensee/satellite ID allocated to that user: the first allocated ID becomes
Id From, the last allocated ID becomes Id To. The matching descriptions are
looked up in the licensee master (SFCMST) and shown beside the fields. A user
with no allocations gets both fields blank.

Source: SFC760.RPG lines 90-108 -- Z-ADD 0 to both work fields, SETLL/READE
scan of SFRUAL by the internal user number inside an IFNE 0 guard, first ID
into WFIDFR, every ID (leaving the last) into WFIDTO, CHAIN of SFCMST for each
end to fill the description fields WFRDSC/WTODSC from master field SFFRDS.

### BR-03: A licensee/satellite Id From must be entered

If Id From is left blank (zero) the run is rejected: the field is locked
(reverse image and cursor position) and message item 05 is loaded onto the
error line. The staged message table defines no text for item 05, so the
wording is Unable to determine from source code.

Source: SFC760.RPG lines 125-128 -- WFIDFR IFEQ 0, MOVEL ERR,05 ERROR, SETON
22, GOTO START.

### BR-04: A licensee/satellite Id To must be entered

If Id To is left blank (zero) the run is rejected in the same way (message
item 06, field lock 23); the text of item 06 is Unable to determine from
source code.

Source: SFC760.RPG lines 147-150 -- WFIDTO IFEQ 0, MOVEL ERR,06 ERROR, SETON
23, GOTO START.

### BR-05: Each end of the range must be allocated to the user

An entered Id From or Id To is chained against the user allocation file
(SFRUAL) keyed by (internal user number, licensee ID). If the ID is not one of
the IDs allocated to the signed-in user, message item 08 is shown (text Unable
to determine from source code) and the offending field is locked (22 for Id
From, 23 for Id To).

Source: SFC760.RPG lines 47-53 (KLIST KUAL1/KUAL2 = user number + ID), lines
130-135 and 152-157 -- CHAIN(KUAL1/KUAL2) SFRUAL with indicator 98, error
branch on not-found with ERR,08.

### BR-06: Each end of the range must exist in the licensee master

After the allocation check, the entered ID is chained against the
licensee/franchise master file (SFCMST). If the ID has no master row, its
description is blanked, message item 07 is shown (text Unable to determine
from source code) and the field is locked. When the ID does exist, its
description (master field SFFRDS) is displayed beside the field.

Source: SFC760.RPG lines 136-143 and 159-166 -- CHAIN SFCMST with indicator
98; not-found branch blanks WFRDSC/WTODSC, loads ERR,07, SETON 22/23; found
branch moves SFFRDS into the description field.

### BR-07: Id To cannot be lower than Id From

If the entered Id To is less than the entered Id From, message item 09 is
shown (text Unable to determine from source code) and both fields are locked
(indicators 22 and 23 together). Equal From/To is allowed (a single-licensee
run).

Source: SFC760.RPG lines 170-173 -- WFIDTO IFLT WFIDFR, MOVEL ERR,09 ERROR,
SETON 22 23, GOTO START.

### BR-08: The teacher payroll year/month must be entered

The "Teacher Payroll YYYYMM" field is mandatory. If it is left blank (zero),
the screen shows "Printing Year / Month must not be blank !" and the field is
locked until a value is entered.

Source: SFC760.RPG lines 182-185 -- YYMM IFEQ *ZERO, MOVEL ERR,1 ERROR, SETON
21, GOTO START; ERR table item 01 (file end).

### BR-09: The year/month must form a real calendar month

The entered six-digit value is combined with day 01 to form a full
YYYYMMDD date, converted to day/month/year form, and its calendar validity is
checked by the shared date-check utility SGM525. An impossible month (for
example month 13) is rejected with "Year/Month must be in YYYYMM format." and
the field is locked.

Source: SFC760.RPG lines 186-209 -- YYMM moved into the YYYYMM part of an
8-digit date (TEMDAT/TEMMM/TEMDD overlay), day 01, DAT507 YMD-to-DMY
conversion, CALL SGM525, error flag 'Y' branch with ERR,2 and field lock 21.

### BR-10: The year/month must fall within the allowed year range

The derived first-of-month date is also checked by the shared year-range
utility (DAT506). Outside the allowed range, the utility supplies its own
message text into the error line and the field is locked.

Source: SFC760.RPG lines 210-219 -- CALL DAT506 with the converted date, the
error flag and the ERROR field as parameters (the utility writes its message
text directly into ERROR); flag 'Y' sets lock 21 and re-displays.

### BR-11: Accept hands the selections back to the controller

On accept (Cmd 07, F7) with all validations passing, the screen program sets
the return command key to 'KG' and returns. The controller then holds the
internal user number, the Id From / Id To range (as entered or pre-filled) and
the payroll year/month.

Source: SFC760.RPG lines 222-224 -- NKG GOTO START (any other key loops), then
MOVE 'KG' XCMDKY; SFC760CL.CLP lines 49-50 -- CALL SFC760 PARM(&INNBR &KEY1
&FIDFR &FIDTO &YYMM).

### BR-12: The print job is always submitted immediately

The controller looks up the configured print job queue name from system option
8228 (via the shared option-lookup program MENU16) and submits the batch
listing program SFC758JQ as job SFC758JQ on that queue, passing the internal
user number, Id From, Id To and payroll year/month (each converted to
character). There is no schedule: unlike some sibling request screens this one
collects no Run at Date/Time, and the submission carries no SCDDATE/SCDTIME,
so the job is released as soon as the queue allows. The controller's declared
schedule variables (&XRUNDT, &XRUNTM, &XSCHDT, &XSCHTM) are never used.

Source: SFC760CL.CLP lines 28-31 (unused schedule declarations), lines 56-69
-- CHGVAR &CTLQS = 8228, CALL MENU16, &JOBQ = &CTLQAL, character conversions,
SBMJOB CMD(CALL PGM(SFC758JQ) PARM(&INNBRC &FIDFRC &FIDTOC &YYMMC))
JOB(SFC758JQ) JOBQ(&JOBQ) -- single unconditional submission.

### BR-13: The submission is announced to the user

After submission the controller calls the shared job-queue message program
(MSGJOBQ) with the job reference 'SFC758JQ', so the user sees a confirmation
that the job was queued.

Source: SFC760CL.CLP line 71 -- CALL MSGJOBQ PARM('SFC758JQ') after the SBMJOB,
before ENDPGM.

### BR-14: Cmd 01 (Return) cancels without submitting anything

Cmd 01 (F1, Return) at any time ends the module. The interactive program sets
the command key to 'KA' and returns; the controller sees 'KA' and ends the
program immediately -- no job queue lookup, no submission, no message. The
module holds no temporary data that needs cleaning up (no working files are
used by this module).

Source: SFC760.RPG lines 119-122 -- KA DO, MOVE 'KA' XCMDKY, GOTO END;
SFC760CL.CLP line 52 -- IF &KEY1 *EQ 'KA' THEN(GOTO CMDLBL(END)).

### BR-15: Any other key re-validates and re-displays

Cmd 02 (F2) is enabled in the display file but has no legend on the screen and
no handler in the program. Whatever key the user presses other than F1/F7
(Enter, F2, ...), the full validation chain of BR-03 to BR-10 runs first and
then, since accept (F7) was not pressed, the screen is re-displayed with any
error message shown and the offending field locked.

Source: SFC760FM.DSPF lines 9-11 (CF01, CF07, CF02) and lines 30-33 (legend
shows only Cmd 01 and Cmd 07); SFC760.RPG lines 222 -- NKG GOTO START after
the validation block.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite Tch Pay Summary" from the menu; the
   controller SFC760CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC760'). If the check does not return OK, the run ends silently.
3. The screen program reads the menu control record (screen captions) and the
   system date (header), then pre-fills Id From/Id To with the first and last
   licensee IDs allocated to the user (blank if none) plus their master
   descriptions, and displays SCRN1.
4. The user adjusts/enters Id From, Id To and the Teacher Payroll YYYYMM.
5. On any key other than Cmd 01/F1, the screen validates: both IDs present,
   both allocated to the user, both present in the licensee master, To not
   below From, year/month present, a real calendar month, and inside the
   allowed year range. On any failure the message is shown (items 05-09 have
   no staged text), the affected field is locked, and the screen re-displays.
6. On Cmd 07 (F7, Accept Print) with a fully passing validation, the screen
   returns 'KG' to the controller. (Cmd 01/F1 returns 'KA' and ends the run.)
7. The controller reads system option 8228 for the print job queue name and
   submits job SFC758JQ immediately with the user number, ID range and payroll
   year/month.
8. MSGJOBQ displays the job-queued confirmation; the module ends. The batch
   job later produces the summary listing (content and layout: Unable to
   determine from source code -- SFC758JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S679: Licensee/Satellite Tch Pay Summary"] --> B["Controller SFC760CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC760"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["SFC760: menu captions and system date header read"]
    F --> G["Id From and Id To pre-filled with first and last allocated licensee IDs"]
    G --> H["Screen SCRN1 displayed"]
    H --> I{"Cmd 01 Return pressed"}
    I -- "yes" --> J["Return code KA; controller ends, no job submitted"]
    I -- "no" --> K["Validate Id From, Id To, range order, payroll year/month"]
    K --> L{"Any validation failed"}
    L -- "yes" --> M["Message on error line, offending field locked"]
    M --> H
    L -- "no" --> N{"Cmd 07 Accept Print pressed"}
    N -- "no, any other key" --> H
    N -- "yes" --> O["Return code KG with user number, ID range, year/month"]
    O --> P["Print job queue read from system option 8228"]
    P --> Q["Submit batch job SFC758JQ on that queue, always immediate"]
    Q --> R["Job-queued confirmation shown by MSGJOBQ"]
    R --> S["End; batch job produces the summary listing"]
```

## 6. Validation Rules

All validations run in the interactive program; any failure loads the message
onto the screen error line, locks the affected field(s), and re-displays the
screen. Accept is processed only after a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From = 0 | message item 05 (text Unable to determine from source code); Id From locked (ind 22) |
| V2 | Id From must be allocated to the user | chain SFRUAL (user, Id From) not found | message item 08 (text Unable to determine from source code); Id From locked (ind 22) |
| V3 | Id From must exist in the licensee master | chain SFCMST not found | description blanked, message item 07 (text Unable to determine from source code); Id From locked (ind 22) |
| V4 | Id To must be entered | Id To = 0 | message item 06 (text Unable to determine from source code); Id To locked (ind 23) |
| V5 | Id To must be allocated to the user | chain SFRUAL (user, Id To) not found | message item 08 (text Unable to determine from source code); Id To locked (ind 23) |
| V6 | Id To must exist in the licensee master | chain SFCMST not found | description blanked, message item 07 (text Unable to determine from source code); Id To locked (ind 23) |
| V7 | Range order | Id To less than Id From | message item 09 (text Unable to determine from source code); both fields locked (ind 22 and 23) |
| V8 | Payroll year/month must be entered | year/month = 0 | "Printing Year / Month must not be blank !"; year/month locked (ind 21) |
| V9 | Year/month must form a real calendar month | year/month + day 01 via SGM525 | "Year/Month must be in YYYYMM format."; year/month locked (ind 21) |
| V10 | Year/month within allowed year range | DAT506 on the derived first-of-month date | message supplied by the shared year-range program; year/month locked (ind 21) |

Note: the checks run in the order V1-V7 (licensee range, added by the
16/04/15 change) and then V8-V10 (year/month) on every keypress other than F1;
accept (F7) is honored only when nothing failed.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User (resolved by SGM580; no file in this module) | The signed-in user, resolved at entry into an internal user number, a user level and a school number | gate at entry; the internal user number drives the allocation scan and is passed to the batch job |
| User licensee allocation (SFRUAL) | Rows linking an internal user number to a licensee/satellite ID (field SFULID); read-only here | pre-fill (BR-02) and endpoint authorization (BR-05); full record layout Unable to determine from source code (definition not staged) |
| Licensee satellite master (SFCMST) | One row per licensee/satellite/franchise ID with description (field SFFRDS); read-only here | ID existence check and description display (BR-02, BR-06); full record layout Unable to determine from source code (definition not staged) |
| Menu control (MENUCTL) | Control record 1; the two same-named control lines (CTLCTR, CTLSCR) fill the screen caption lines | read once at start; its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Internal user number, Id From, Id To, payroll year/month | passed to SFC758JQ on accept; nothing is written to disk by this module |
| Teacher pay/commission records (physical file Unable to determine from source code) | The commission payments the batch job summarizes per teacher and licensee for the requested month | read only, by the batch job SFC758JQ (source not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC760CL | Access check (user group 'SCH', minimum level 1, program 'SFC760') | Available (staged, _SUBPROGRAMS) |
| SFC760 | SFC760CL | The selection program (this module) | Available -- staged with this module |
| MENU16 | SFC760CL | System option 8228 lookup (print job queue name) | Available (staged copy, SST930 module folder) |
| SFC758JQ | SFC760CL (SBMJOB) | Batch licensee/satellite teacher pay summary job | Not found |
| MSGJOBQ | SFC760CL | Job-queued confirmation message | Available (CTLSRC) |
| DATGET | SFC760 | Retrieve the 6-digit system date | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATCHG | SFC760 | Date format conversion (system form to year-month-day) | Not found (staged copy is a 3-line placeholder; behaviour inferred, not verifiable) |
| DATE10 | SFC760 | System date with century for the screen header | Available (CTLSRC; staged with real content) |
| DAT507 | SFC760 (twice) | Date format conversion (DMY/YMD) | Available (CTLSRC; staged with real content) |
| SGM525 | SFC760 | Calendar date validity check of the payroll month | Available (staged, _SUBPROGRAMS) |
| DAT506 | SFC760 | Date year-range validation (supplies its own message) | Available (staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC760FM | SFC760 | The selection screen (SCRN1) | Available -- staged with this module |
| SFRUAL | SFC760 | User-to-licensee allocation rows (scan and CHAIN) | Not found (no DDS definition staged) |
| SFCMST | SFC760 | Licensee/satellite master (ID existence, description SFFRDS) | Not found (no DDS definition staged) |
| MENUCTL | SFC760 | Control record 1; the two same-named control lines fill the screen caption lines | Available (CTLSRC); file definition staged (MENUCTL.pf) |
| OPTIONS | SFC760CL (via MENU16) | Option 8228 -- print job queue name | Available (staged, _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC760' (SGM580, called by SFC760CL) | Failure ends the run silently; the failure presentation is SGM580's own. The PRGNM value 'SFC760' matches the program itself -- no cross-naming quirk |
| Choose the Id range | Each endpoint must be one of the licensee IDs allocated to the signed-in user (SFRUAL chain on internal user number) | Only the two endpoints are allocation-checked; the IDs between them are not re-checked in this module (see Known Gaps) |
| Accept the run | No additional in-program check in the staged source | The internal user number is passed to SFC758JQ; whether the batch job re-filters by allocation is Unable to determine from source code (SFC758JQ not staged) |

Auth pattern statement (binding): SFC760CL uses the SGM580 pattern --
RTVUSRPRF RTNUSRPRF(&ASUSR) then CALL SGM580 with user group 'SCH', minimum
level 1 and PRGNM 'SFC760' (exact value; no GETUSR is used and no PRGNM
mismatch exists). The work is not done in-job: the listing itself is produced
by a submitted batch job (SBMJOB SFC758JQ to the OPTIONS 8228 job queue),
announced via MSGJOBQ.

Risk note: the listing covers teacher commission (payroll) data. Only the
range endpoints are allocation-checked here, and school-level scoping inside
the batch job is unverifiable because SFC758JQ is not staged. Flagged in
Known Gaps.

## 10. Error Messages

On-screen messages held in the program's ERR message table (declared as 15
entries of 60 characters). Only two entries are defined in the staged member;
active code additionally references items 05, 06, 07, 08 and 09, for which the
staged table carries no text.

| # | Message (verbatim from staged table) | When Shown |
|---|---|---|
| 01 | Printing Year / Month must not be blank ! | Payroll year/month left blank on a validation pass |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 05 | (no text staged) Unable to determine from source code. | Id From left blank |
| 06 | (no text staged) Unable to determine from source code. | Id To left blank |
| 07 | (no text staged) Unable to determine from source code. | Entered ID has no row in the licensee master (description also blanked) |
| 08 | (no text staged) Unable to determine from source code. | Entered ID is not allocated to the signed-in user |
| 09 | (no text staged) Unable to determine from source code. | Id To lower than Id From |

In addition, the shared year-range utility (DAT506) supplies its own message
text for year-range failures; that text is written directly into the error
line when it flags the month.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch listing program not staged | SFC758JQ is not in staging: the report content, layout, and whether the listing re-filters the ID range by the user's allocations cannot be documented. | BR-11, BR-12; US-05 |
| Five runtime messages have no text | The staged ERR table defines only items 01 and 02; items 05-09, used by every ID-range failure, are blank -- as staged, those failures show an empty error line with only the field lock to guide the user (download truncation cannot be ruled out). | BR-03 to BR-07; US-03 |
| Only range endpoints are allocation-checked | IDs strictly between Id From and Id To are never validated against SFRUAL in this module; the range is handed to the batch job as-is. | BR-05; US-03, US-05 |
| Master/allocation file definitions not staged | SFRUAL and SFCMST have no staged DDS; only the field names visible from usage (SFULID, SFFRDS) are known. | BR-02, BR-05, BR-06 |
| Date utilities are placeholders | DATGET and DATCHG are staged only as 3-line placeholders; their standard system-date fetch/conversion behaviour is inferred, not verifiable from staged source. | BR-09 (header/derived dates) |
| Cmd 02 defined but unhandled | The display file enables CF02 (F2), but the program contains no handler; F2 merely triggers a validation pass and re-display. Its intended purpose is Unable to determine from source code. | BR-15; US-06 |
| Time header never filled | The 'Time.:' label and TIME field are defined on the screen, but the program never assigns the TIME field (the TIME operation stores into a separate unused field), so the clock area displays blank. | US-01 |
| Control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen caption lines); any other contribution is Unable to determine from source code. | US-01 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC758JQ** (the batch report generator) so the
   end-to-end report behaviour, including range/allocation filtering, is known
   and documented.
2. **Complete the message table**: define real texts for items 05-09 (ID
   required, not allocated, not in master, range order) before rebuilding the
   screen.
3. **Decide the fate of Cmd 02**: wire it to a real function (its legend and
   handler are both missing) or remove the CF02 definition.
4. **Decide the missing-range policy**: either validate every ID between Id
   From and Id To, or document that the range is trusted to the batch job.
5. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT506,
   DAT507, SGM525) with native IBM i date handling.
6. **Fill or remove the Time header field**, and remove the dead date/century
   computations and the unused schedule variables in the controller (see the
   functional specification, Technical Observations).

## 13. Modification History

Recorded in the staged sources:

- SFC760.RPG header (comment lines): written 05/02/2014 by TeeCH; change
  "181115 TAYLH Correct bugs.Get Id description for id" (15/11/2018).
- SFC760.RPG lines carrying the date-style sequence number 16045 (15/04/2016,
  ACTIVE code, not comments): SFCMST/SFRUAL file statements, the two new entry
  parameters, KUAL1, the Id To key field, the ID zero-init and the Id From
  entry of the validation chain.
- SFC760.RPG lines carrying the '|' change marker in the sequence area
  (15/04/2016 change, ACTIVE code): the allocation pre-fill scan and the whole
  Id From / Id To validation and range-order block.
- SFC760CL.CLP header: "160415 TAYLH Add ID From and ID to" -- the same change
  as seen in the RPG; the CLP parameter list &FIDFR/&FIDTO and the SBMJOB
  parameters were added for it.
- SFC760FM.DSPF: last saved 04/06/2015 by TAYLH (%%TS timestamp line).
