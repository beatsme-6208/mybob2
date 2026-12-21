# Miscellaneous Receipt Listing

## Functional Specification and Logical Design Document

| Item | Value |
|---|---|
| Module (S No) | S649 |
| Menu name | Miscellaneous Receipt Listing |
| Entry program (CLP) | SPM796CL |
| Interactive program | SPM796 |
| Display file | SPM796FM |
| Batch report program | SPM797JQ (submitted job name SPM797JQ) |
| Source staged folder | 01_SOURCE_FILE\SPM796CL_Miscellaneous_Receipt_Listing |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

No rendered images are produced for this module (markdown-only build). The
entity relationship diagram is embedded as a fenced mermaid erDiagram block
in section 9A.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing

## 1. Executive Summary

This module implements the "Miscellaneous Receipt Listing" menu option. A
user opens a single selection screen where they choose:

- the school scope (multi-school selection, one entered school number, or
  blank = all schools the user is authorized for),
- the misc charge code scope (multi code selection, one entered code, or
  blank = all misc codes; exam grade codes are accepted as misc charge
  receipts and are included in the all-codes load - added 11/11/2014),
- the report date range (Date From / Date To),
- one or both report formats (Detail Miscellaneous Listing, Summary
  Miscellaneous Listing), and
- optionally a future Run at Date / Run at Time for scheduling the report
  job.

The CL wrapper (SPM796CL) first performs the program access check (SGM580,
school user type, minimum level 1, program 'SPM796'); on a cancel code other
than 'OK' it ends silently without showing any screen. On success it obtains
a free working-file member name (MBRGET), adds one private member to each of
the two working files (school working file WRKDLC, misc working file
WRKDPT), overrides both to that member, and runs the interactive program
(SPM796). The interactive program validates every selection on the screen
and loops until the user cancels (Cmd 01) or accepts (Cmd 07). On accept the
selections are written to the two working files - the entered school (or,
with a blank school field, every school for which SGM527 returns authorized)
and the entered misc code with its department classification (32 exam / 34
miscellaneous) or, with a blank misc code, the entire misc charge master
plus the exam grade codes - and the CL wrapper submits the listing program
SPM797JQ as batch job SPM797JQ to the job queue named by system option 8228,
immediately or scheduled for the entered date and time, then notifies the
user via MSGJOBQ. On cancel both working-file members are deleted and all
overrides released; nothing is submitted. The actual listing is produced by
SPM797JQ, whose source is not staged for this module.

## 2. Program Overview

| Attribute | Value |
|---|---|
| Function | Collect, validate and hand off selections for the miscellaneous receipt listing(s) |
| Trigger | Menu selection (CL wrapper SPM796CL invoked from the menu) |
| User interface | One display screen, SPM796FM (24 x 80) |
| Type | Interactive RPG (OPM) driven by a CL wrapper; hands off to a batch job |
| Programs | SPM796CL (CL), SPM796 (RPG), SPM797JQ (batch, not staged) |
| Files | SPM796FM (display), MENUCTL, WRKDLC (working file), WRKDPT (working file), SGMMSH, TBLSTR, SCHGLRL1, SGMEXML2, SGMGRDL2; SCHUAL specification commented out |
| Authorization in CLP | SGM580 with type 'SCH', minimum level 1, PRGNM 'SPM796'; ends if cancel code not 'OK' |
| In-program access control | School authorization via SGM527 (active): single entered school, and per-school filter in the all-schools scan |
| Output | Submitted batch job SPM797JQ; spooled listing from SPM797JQ (layout not in staged source) |

Parameter handoff (CL wrapper to interactive program):

| # | Name (RPG) | CLP variable | Type | Meaning |
|---|---|---|---|---|
| 1 | INNUMB | &INNBR | numeric 5 0 | Internal user number (returned by SGM580) |
| 2 | XCMDKY | &KEY1 | char 2 | Command key result: KA = cancel, KG = accept |
| 3 | FDATE | &FDATE | numeric 8 0 | Report Date From (DDMMYYYY as entered) |
| 4 | TDATE | &TDATE | numeric 8 0 | Report Date To (DDMMYYYY as entered) |
| 5 | SUM | &SUM | char 1 | Summary listing flag (X = selected) |
| 6 | DET | &DET | char 1 | Detail listing flag (X = selected) |
| 7 | XRUNDT | &XRUNDT | numeric 6 0 | Schedule Run at Date (YYMMDD; pre-filled with today, see observation O2) |
| 8 | XRUNTM | &XRUNTM | numeric 6 0 | Schedule Run at Time (HHMMSS; 0 = not scheduled) |

Batch handoff (CL wrapper to SPM797JQ, as job SPM797JQ): internal number
(character 5), Date From (character 8, DDMMYYYY), Date To (character 8,
DDMMYYYY), Summary flag (char 1), Detail flag (char 1), working-file member
name (char 8).

## 3. Functional Specification

### 3.1 Purpose

Let an authorized user request a printed listing of miscellaneous receipts
for a chosen school scope and misc charge code scope over a chosen date
range, in detail and/or summary format, running immediately or at a
scheduled future date and time. See section 8 (Business Rules wiki, section
1) for the full purpose statement.

### 3.2 Selection screen

One screen (SPM796FM, 24 x 80): title " Miscellaneous Receipt Listing
Printing " (reverse video), current system date and time on the top lines,
an error message line (row 20), and the following input fields:

- Date From (DD/MM/YYYY) and Date To (DD/MM/YYYY)
- Misc Code (numeric, Z edit) with a description label (initially "(Blank =
  All Misc Code)"; the "PRINT ALL RECORDS" text is assigned on the first
  pass but is overwritten in the same pass - observation O14)
- School (3-digit, Z edit) with a name label (initially "(Blank = all
  schools)")
- Printing Options (X): one box each for "Detail Miscellaneous Listing" and
  "Summary Miscellaneous Listing"
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) under "To Schedule
  Running Of Report" (both start blank)

### 3.3 User commands

| Cmd | Name | Action |
|---|---|---|
| Cmd 01 | Return | Cancel the request; working-file members deleted; overrides released; no job submitted |
| Cmd 02 | Select School | Open the school multi-selection screen (SST632) |
| Cmd 03 | (no on-screen prompt; F3) | Re-open the school multi-selection screen (SST632); the source comment labels it "Cmd 03 = Select Nisc Code" (sic); the block is a keyed DO/ENDDO with no internal exit (observation O13) |
| Cmd 04 | Select Misc Code | Open the misc code multi-selection screen (SPM731) |
| Cmd 07 | Accept Print | Run full validation; on success write the selections to the working files and let the CL wrapper submit the report job |

Note: the display file defines control functions CF01, CF02, CF04 and CF07
only; there is no CF03, so Cmd 03 has no on-screen label and reaches the
program through the F3 key (see section 23).

### 3.4 What the module does with the selections

On accept (Cmd 07) with all validations passing:

- School scope: an entered school number is written to the school working
  file (deduplicated by key); a blank school field (which is also the state
  left by the multi-select, see observation O3) writes every school in the
  school master for which SGM527 returns authorized (Y) for this user. The
  multi-select screen (SST632) itself writes its selected schools to the
  school working file when the user selects there.
- Misc scope: an entered code is written to the misc working file with its
  department classification - 34 (ordinary misc, from the misc charge
  master) or 32 (exam grade code, from the exam grade tables); a blank misc
  code with the multi-select flag not set writes the entire misc charge
  master (department 34) plus every exam grade number collected from the
  school-group relation, exam master by group and exam grade detail tables
  (department 32) - the exam inclusion added 11/11/2014. In misc
  multi-select mode this program does not re-derive the misc set (the
  multi-select screen maintains it).
- The CL wrapper then looks up system option 8228 (MENU16) for the job
  queue, converts the numeric parameters to character, submits SPM797JQ as
  job SPM797JQ (immediately, or scheduled when both the schedule date and
  schedule time are non-zero), and notifies the user's job via MSGJOBQ.

### 3.5 Cancel behaviour

On Cmd 01 the interactive program returns command key KA; the CL wrapper
deletes both working-file members (ZAPMBR on WRKDPT and WRKDLC), releases
all file overrides (DLTOVR FILE(*ALL)) and ends without submitting any job.

## 4. Logical Application Structure

### 4.1 CL wrapper SPM796CL (step sequence)

1. RTVUSRPRF: read the current user id (&ASUSR).
2. CALL SGM580 PARM('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM,
   &CANCOD, &STRNUM, &SPELVL) with &MINLVL = 1 and &PRGNM = 'SPM796'.
3. If &CANCOD is not 'OK': END (silent end; no screen, no job, no cleanup
   needed - the working-file members do not exist yet).
4. CALL MBRGET: obtain a free working-file member name (&MBR).
5. CALL ADDMBR for WRKDLC and for WRKDPT with that member name.
6. OVRDBF WRKDLC and WRKDPT to that member.
7. CALL SPM796 with: &INNBR, &KEY1 (out), &FDATE, &TDATE, &SUM, &DET,
   &XRUNDT, &XRUNTM.
8. If &KEY1 = 'KA' (cancel): ZAPMBR WRKDPT, ZAPMBR WRKDLC, DLTOVR
   FILE(*ALL), END.
9. Else (accept): set option number 8228; CALL MENU16 PARM(&CTLQS &CTLQDS
   &CTLQST &CTLQNV &CTLQED &CTLQAL); job queue = &CTLQAL; convert &INNBR,
   &FDATE, &TDATE, &XRUNDT, &XRUNTM to character.
10. If &XRUNDT and &XRUNTM are both non-zero: SBMJOB CMD(CALL PGM(SPM797JQ)
    PARM(&INNBRC &FDATEC &TDATEC &SUM &DET &MBR)) JOB(SPM797JQ)
    JOBQ(&JOBQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); otherwise the same
    SBMJOB without schedule attributes (immediate).
11. CALL MSGJOBQ PARM('SPM797JQ'); END. The accept path performs no ZAPMBR
    and no DLTOVR (observation O9).

### 4.2 Interactive program SPM796 (structure)

- Startup: OPEN MENUCTL, CHAIN (key value 1), CLOSE; the chain-failure
  indicator (99) is not tested (observation O1). Fetch the system date
  (DATGET), convert it to century + YMD (DATCHG), fetch the
  century-inclusive screen date (DATE10) and the system time (TIME).
  Initialize: screen schedule date and time to 0, schedule date output
  parameter to today's system date (observation O2), department value to 0,
  convert the screen date to YMD (DAT507) and current YYYYMM.
- Screen loop (EXFMT): clear indicator group 21-28 (field
  highlights/locks) and 29-36 (including the two working-file write-protect
  flags) and blank the error line; then:
  - Cmd 01 (KA): set command key KA, end.
  - Cmd 02 (KB): CALL SST632 (school multi-select); 'Y' return: school
    number zeroed, label "(Selected authorised schools)", write-protect set
    (the screen wrote the selection to WRKDLC itself); 'N' return:
    write-protect cleared, label blanked, flag set to 'V'; blank return:
    write-protect cleared, and if a school number is present it is chained
    to the school master (not found -> "School selected does not exist."
    and the field locks; found -> name shown).
  - School validation (only when write-protect is off): the entered school
    is chained to the school master - not found -> "School selected does
    not exist." (field locked); found -> name shown and the SGM527
    authorized-school check runs (not authorized -> "You are not authorised
    to access this school.", field locked).
  - Cmd 04 (KD): CALL SPM731 (misc multi-select); 'Y' return: misc number
    zeroed, label "(Selected MULTIPLE Misc Code)", write-protect set,
    re-display; 'N' return: write-protect cleared, label blanked, flag set
    to 'V', and the code value on screen (if any) is re-validated against
    the misc charge master (found -> description and department 34; not
    found -> "Misc Code does not exist, please check !" and the field
    locks; no exam fallback on this path - observation O4); blank return:
    write-protect cleared, label "(Blank = All Misc Code)".
  - Misc validation (only when write-protect is off): a blank code sets the
    label ("(Blank = All Misc Code)"; the "PRINT ALL RECORDS" text is also
    assigned when the multi-select flag is blank, but is overwritten by the
    same pass - observation O14); an entered code is chained to the misc
    charge master - found -> department 34 and description shown; not
    found -> the exam grade check runs (exam grade number match ->
    department 32 and exam description; no match -> department 0 and
    "Misc Code does not exist, please check !", field locked).
  - Cmd 03 (KC): a keyed DO/ENDDO block that CALLs SST632 (no on-screen
    prompt - no CF03 defined). Unlike the Cmd 01 block (same keyed-DO
    idiom, but with a GOTO out) and unlike Cmd 02 / Cmd 04 (plain IF on
    the key), this block has no GOTO and does not reset the key indicator,
    so as written the selector is called repeatedly for as long as the
    Cmd 03 indicator remains set; the selector return value is not
    processed on this path (observation O13).
  - Validate Date From / Date To (mandatory, valid date via SGM525, year
    range via DAT506, Date To not earlier than Date From), the misc and
    school labels, the printing options (at least one, X only), and the
    schedule date/time (section 10). Any failure sets the error message and
    the relevant field lock(s) and re-displays.
  - Future-date rule: a Date To later than today is accepted only when a
    Run at Date is present and Date To is on or before it (the earlier
    "must not be after today" checks are commented out - observation O7).
  - If the key was not Cmd 07: re-display.
  - Cmd 07 (KG): set command key KG; execute the working-file write routine
    (WRTDTA); set the return indicator; end.
- Working-file write routine (WRTDTA):
  - School part (when the school write-protect is off): an entered school
    number is chained to the school working file and written when not
    already present; a blank school number steps the ENTIRE school master
    in sequence and writes every school for which SGM527 returns authorized
    (deduplicated by chain).
  - Misc part (when the misc write-protect is off): an entered code is
    chained to the misc working file (key includes the department value)
    and written when not already present; a blank code with the
    multi-select flag not set writes every record of the misc charge master
    with department 34, then the exam grade load: the school-group relation
    is scanned for exam records (charge type 2) whose GL account or GL code
    field equals 671; each group number positions the exam master by group,
    each exam number positions the exam grade detail, and every exam grade
    number found is written with department 32.
- Exam grade check (CHKEXM): the same three-step lookup (school-group
  relation type 2 / GL 671, exam master by group, exam grade detail); if the
  entered code matches an exam grade number, the exam description is shown
  and the match indicator is set (department 32).
- The direct chain of the sales team/staff file (SCHUAL) that preceded the
  SGM527 check is commented out, together with the SCHUAL file
  specification (11/01/2012 change; SGM527 is the active mechanism).

## 5. Process Flow

1. User selects "Miscellaneous Receipt Listing" from the menu; SPM796CL
   starts.
2. SPM796CL checks access via SGM580 ('SCH', level 1, 'SPM796'). A cancel
   code other than 'OK' ends the run silently.
3. SPM796CL creates (MBRGET/ADDMBR) and overrides (OVRDBF) the private
   working-file members for both working files, then runs SPM796.
4. SPM796 displays the selection screen (date range, misc code, school,
   printing options, optional schedule).
5. The user may press Cmd 02 / Cmd 03 (school multi-select) and/or Cmd 04
   (misc multi-select) any number of times before accepting.
6. The user presses Cmd 07 (Accept Print).
7. SPM796 validates everything; on any failure it shows the message, locks
   the affected field(s) and returns to step 4.
8. On success SPM796 writes the selections to WRKDLC (schools) and WRKDPT
   (misc codes with department values) and returns command key KG.
9. SPM796CL retrieves the job queue from option 8228 (MENU16), converts the
   parameters, submits SPM797JQ as job SPM797JQ (immediately, or scheduled
   when both schedule fields are non-zero), and sends the MSGJOBQ
   notification.
10. The batch job SPM797JQ reads the named working-file members and
    produces the spooled listing(s) (layout not in staged source).

## 6. Decision Logic

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | SGM580 cancel code not 'OK' (CLP) | Silent end; no screen, no job |
| D2 | Cmd 01 pressed | Cancel: both working-file members deleted, overrides released, end |
| D3 | Cmd 02 (KB): SST632 returns 'Y' | School number zeroed, label "(Selected authorised schools)", school write-protected; SST632 has written the selection to WRKDLC itself |
| D4 | Cmd 02 (KB): SST632 returns 'N' | Write-protect cleared, label blanked, flag 'V' (all-schools fallback on accept) |
| D5 | Cmd 02 (KB) blank return, no school on screen | Label "(Blank = all schools)" |
| D6 | Cmd 02 (KB) blank return, school on screen | Chain school master: not found -> ERR 17 + school locked; found -> name shown (no SGM527 call on this path - observation O5) |
| D6A | Cmd 03 (KC) pressed | Keyed DO/ENDDO: SST632 called repeatedly while the Cmd 03 indicator remains set; no return-value processing, no internal exit (observation O13); exact runtime behaviour Unable to determine from source code |
| D7 | Cmd 04: SPM731 returns 'Y' | Misc number zeroed, label "(Selected MULTIPLE Misc Code)", misc write-protected, re-display |
| D8 | SPM731 returns 'N' | Write-protect cleared, label blanked, flag 'V'; the code on screen (if any) is re-chained to the misc master: found -> description + department 34; not found -> ERR 19 + misc locked (no exam fallback - observation O4) |
| D9 | SPM731 blank return | Write-protect cleared, label "(Blank = All Misc Code)" |
| D10 | School validation (editable): school not in school master | "School selected does not exist." (17), school locked, re-display |
| D11 | School validation: school found, SGM527 not 'Y' | "You are not authorised to access this school." (18), school locked, re-display |
| D12 | Misc validation: code in misc master | Accepted, department 34, description shown |
| D13 | Misc validation: code not in misc master, exam grade match | Accepted, department 32, exam description shown |
| D14 | Misc validation: code in neither | "Misc Code does not exist, please check !" (19), misc locked, re-display |
| D15 | Date From / Date To / options / schedule validation fails | Relevant error text, field(s) locked, re-display (section 10) |
| D16 | Date To later than today, and (no Run at Date, or Date To after the Run at Date) | "Date To not allowed for date Later than Schedule Date!" (13), date fields + Run at Date locked, re-display |
| D17 | Cmd 07 with all validations passing | Working files written, command key KG |
| D18 | CLP: schedule date and time both non-zero | SBMJOB scheduled (SCDDATE/SCDTIME); otherwise immediate SBMJOB |

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_AUTH | SGM580 cancel code 'OK' | WORKFILE_SETUP |
| CLP_AUTH | SGM580 cancel code not 'OK' | END |
| WORKFILE_SETUP | members created and overrides set | AWAITING INPUT |
| AWAITING INPUT | Cmd 01 | CANCEL_CLEANUP |
| AWAITING INPUT | Cmd 02 or Cmd 03 | MULTI-SELECT (SST632) |
| MULTI-SELECT | SST632 returned 'Y' | AWAITING INPUT (multi-school mode, write-protected) |
| MULTI-SELECT | SST632 returned 'N' / blank | AWAITING INPUT |
| AWAITING INPUT | Cmd 04 | MULTI-MISC (SPM731) |
| MULTI-MISC | SPM731 returned 'Y' | AWAITING INPUT (multi-misc mode, write-protected) |
| MULTI-MISC | SPM731 returned 'N' / blank | AWAITING INPUT |
| AWAITING INPUT | Cmd 07, validation failed | AWAITING INPUT (message + field lock, re-display) |
| AWAITING INPUT | Cmd 07, validation passed | WRITING WORKFILES |
| WRITING WORKFILES | WRKDLC and WRKDPT written | JOB_SUBMIT |
| JOB_SUBMIT | SBMJOB + MSGJOBQ done | END |
| CANCEL_CLEANUP | ZAPMBR x2 + DLTOVR done | END |

## 8. Business Rules

# Miscellaneous Receipt Listing -- Business Rules Wiki

Program: SPM796 (selection screen) with controller SPM796CL. Batch listing job: SPM797JQ.
Source: staged members SPM796CL.CLP, SPM796.RPG (716 lines), SPM796FM.DSPF.

## 1. Purpose

The Miscellaneous Receipt Listing menu lets a user produce printed listings of miscellaneous
receipt (miscellaneous charge) records:

- a Detail miscellaneous listing and/or a Summary miscellaneous listing,
- for a chosen school scope (one school, all schools, or several schools selected at once),
- for a chosen misc code scope (one code, all codes, or several codes selected at once; exam
  grade codes are also accepted and treated as misc charge receipts -- added 11/11/2014),
- for a chosen report date range (date from / date to),
- printed immediately as a batch job, or scheduled to run at a later date and time.

The screen only collects and validates the selection. On accept, the selections are written to
two private working files (schools, misc codes) that belong to the signed-in user, and the batch
listing program SPM797JQ is submitted to the configured print job queue with those selections.
The actual printing is done by the batch job, not by this screen.

## 2. Access and Authorization

- At entry, the controller (SPM796CL) retrieves the signed-in AS/400 user ID and calls the
  access check program SGM580 with:
  - user group 'SCH' (school),
  - minimum access level 1,
  - program name 'SPM796' (matches the module program name; no variation).
- If SGM580 returns a cancel code other than 'OK', the controller ends the program immediately.
  No message is raised by the controller itself; the failure presentation is handled by SGM580
  (not part of this module's source).
- On success, SGM580 returns the JDA user number, the user access level, and a school number.
  The user number is used for all later authorization checks and is passed to the batch job.
- School-level authorization:
  - When a specific school is entered by typing, the program checks the school exists in the
    school master and then calls the authorized-school-access check SGM527 with the user number
    and the school. If the result is not 'Y' (OK), the screen shows
    "You are not authorised to access this school." and the school field is locked until the
    selection is redone through a selection command.
  - When the report covers all schools (school left blank), the program scans the entire school
    master and includes only the schools for which SGM527 returns 'Y' for this user.
- Change history note: the 11/01/2012 change originally also checked a sales team/staff user
  access file (SCHUAL) for users with store access. In the current source that file and both of
  its checks exist only as commented-out (inactive) code; the active check is SGM527. See
  Change History.

## 3. Screen and Input Rules

- One screen, 24 rows x 80 columns. Header shows the program reference 'SPM796', the title
  "Miscellaneous Receipt Listing Printing", the current date and the current time.
- Input fields:
  - Date From (day/month/year, 4-digit year),
  - Date To (day/month/year, 4-digit year),
  - Run at Date (day/month/year, 4-digit year),
  - Run at Time (hh:mm:ss),
  - Misc Code (number, zero decimals) with its description displayed beside it,
  - School (number) with the school name displayed beside it,
  - Detail Miscellaneous Listing option,
  - Summary Miscellaneous Listing option.
- Option fields are selected by typing X (see Printing Option Rules).
- Descriptive text next to a number field is display-only; the user types numbers only.
- After an error, the affected field is locked (write-protected) so the user must correct it via
  the indicated method before the report can be accepted.

## 4. School Selection Rules

- A school can be entered by typing a school number, left blank, or chosen through the school
  multi-selection screen (Cmd 02). Cmd 03 opens the same school selection screen (the source
  comment labels it "Cmd 03 = Select Nisc Code" [sic], but the code calls the school selector;
  reported as-is -- see Source Observations in the Functional Specification).

- Direct entry (typed school number):
  - The school must exist in the school master, otherwise "School selected does not exist." is
    shown and the school field is locked.
  - The school must be one the user is authorized for (SGM527 returns 'Y'), otherwise
    "You are not authorised to access this school." is shown and the school field is locked.
  - When valid, the school name is displayed beside the number.
  - Validation repeats on every screen pass while the field remains editable.

- Blank school:
  - If no multi-selection was used: the description shows "Blank = all schools"; on accept the
    report covers every school the user is authorized for (see Access and Authorization).
  - If the school multi-selection returned a selection: the number is forced blank, the
    description shows "Selected authorised schools", and the school field is locked. The report
    covers exactly the schools selected in the multi-selection screen (that screen maintains the
    school working file itself; SPM796 does not re-derive it in this mode).
  - If the multi-selection was cancelled: the number is blank and the report falls back to all
    schools the user is authorized for.

- Multi-selection (Cmd 02):
  - Opens the school multi-selection screen (subprogram SST632).
  - Returns: selection made, cancelled, or blank.
  - Selection made: as "Blank school" above (locked field, exact selection).
  - Cancelled: treated as blank/all (description blank until the next pass shows the all-schools
    text).
  - Blank return: if no school number is on the screen the description shows "Blank = all
    schools"; if a school number is present it is validated against the school master as with
    direct entry (school must exist, else "School selected does not exist." and the field is
    locked).

## 5. Misc Code Selection Rules

- A misc code can be entered by typing a code number, left blank, or chosen through the misc
  code multi-selection screen (Cmd 04, subprogram SPM731).

- Direct entry (typed misc code):
  - The code must exist in the misc charge code master, OR be an exam grade number (exam grade
    codes are accepted as misc charge receipts -- change of 11/11/2014).
  - If the code is not found in the misc master, the program checks the exam grade tables. If it
    matches an exam grade number, the code is accepted and the exam grade description is shown.
  - If it matches neither, "Misc Code does not exist, please check !" is shown and the misc
    code field is locked until corrected.
  - When valid, the code description (misc description or exam grade description) is displayed.
  - Internal classification passed to the batch listing: department 34 for ordinary misc codes,
    department 32 for exam grade codes.

- Blank misc code:
  - If no multi-selection was used: the description shows "PRINT ALL RECORDS" on the first pass
    and "Blank = All Misc Code" after a cancelled multi-selection; on accept the report covers
    every misc code in the misc master (department 34) plus every exam grade number (department
    32).
  - If the misc multi-selection returned a selection: the number is forced blank, the
    description shows "Selected MULTIPLE Misc Code", and the field is locked. The report covers
    exactly the codes selected in the multi-selection screen (that screen maintains the misc
    working file itself; SPM796 does not re-derive it in this mode, and the exam-grade load is
    not run in this mode).
  - If the multi-selection was cancelled: the number is blank and the report falls back to all
    misc codes plus all exam grade numbers.
  - Note: on a cancelled multi-selection the source proceeds to re-validate the code on screen
    against the misc master with whatever code value is present; when the screen holds no code
    the chain is attempted with a blank key. The outcome of that chain cannot be determined
    from this source (see Unable to Determine).

- Multi-selection (Cmd 04):
  - Opens the misc code multi-selection screen (subprogram SPM731).
  - Returns: selection made, cancelled, or blank (same three-way pattern as the school
    selector).

## 6. Report Date Range Rules

- Date From and Date To are both mandatory:
  - "Date from must not be blank !"
  - "Date to must not be blank !"
- Both must be valid calendar dates in day/month/year format ("Invalid Date !").
- Both must fall within the acceptable year range (checked by a shared date utility; on failure
  the utility's own message is displayed).
- Date To must not be earlier than Date From ("Date To must be later than Date From !").
- Future date rule (change of 02/02/2009): Date To may be later than today ONLY if a Run at
  (schedule) date was entered AND Date To is on or before that schedule date. If Date To is
  later than today and no schedule date is given (or it is later than the schedule date),
  "Date To not allowed for date Later than Schedule Date!" is shown and the date fields and the
  run-at date field are locked.
- History note: earlier "report date must not be after today" checks for both dates exist in the
  source as commented-out code and are inactive; the schedule-date rule above is the active
  rule.

## 7. Printing Option Rules

- At least one of the two options must be selected:
  "Please Select at least one option !" (both option fields are locked until one is chosen).
- An option may only be selected by typing X:
  "Please Select by 'X' only !" (the offending option field is locked until corrected).
- Both options may be selected at the same time (the source imposes no restriction).
- On accept, the two flags (detail listing, summary listing) are passed to the batch job, which
  produces the selected listing(s).

## 8. Run At (Scheduling) Rules

- If both Run at Date and Run at Time are blank, the job is submitted for immediate run.
- If a schedule is requested, both fields must be entered and are validated:
  - Run at Date blank but Run at Time entered: "Invalid Run at Date entered."
  - Run at Date must be a valid date in day/month/year format ("Invalid Run at Date entered."
    on failure, or the shared date utility's own message for year-range failure).
  - Run at Date cannot be before today: "Run at Date cannot be before Current Date."
  - Run at Time is required when a Run at Date is entered: "Run at Time can only be 0 if the
    Run at Date is blank."
  - Run at Time must be a valid hh:mm:ss value: a number between 0 and 23:59:59, with minutes
    not greater than 59 and seconds not greater than 59; otherwise
    "Invalid Run at Time entered."
  - If the Run at Date is today, the Run at Time must be after the current system time,
    otherwise "Invalid Run at Time entered."
- Interaction with the report range: a Date To later than today is only accepted when the
  schedule date is on or after that Date To (see Report Date Range Rules).

## 9. Accept, Submit and Cancel Rules

- Return (Cmd 01):
  - No report is produced.
  - The controller deletes the user's two private working-file members and removes the file
    overrides, leaving no trace of the (unsubmitted) selection.
- Accept Print (Cmd 07), after all validations pass:
  1. Selections are written to the user's private working files:
     - schools: the entered school, the multi-selected schools, or all schools the user is
       authorized for (per the School Selection Rules);
     - misc codes: the entered code (department 32 or 34), the multi-selected codes, or all
       misc codes plus all exam grade numbers (per the Misc Code Selection Rules).
  2. The controller looks up the configured print job queue name from system option 8228
     (via the shared option-lookup program MENU16).
  3. The batch listing program SPM797JQ is submitted as a batch job to that job queue, passing
     the user number, date from, date to, the detail/summary flags, and the private working-file
     member name so the batch job reads exactly this user's selections.
  4. If a Run at Date and Run at Time were entered, the job is scheduled to start at that date
     and time; otherwise it is released to the job queue for immediate processing.
  5. A confirmation message about the submitted job is displayed (shared message program
     MSGJOBQ).
- Working-file members are created at entry (one private member per user in each working file).
  On Return they are deleted by the controller. On accept they are left in place for the batch
  job; whether the batch job itself deletes them afterwards cannot be verified from this
  module's source (SPM797JQ source not available).

## 10. Error Messages (verbatim from source)

On-screen messages held in the program's message table (item number in brackets):

| # | Message (verbatim) | Raised when |
|---|---|---|
| 01 | Please input School ! | Defined, not raised anywhere in the current source |
| 02 | Invalid Run at Date entered. | Run at Date blank while Run at Time entered, or Run at Date not a valid date |
| 03 | Run at Date cannot be before Current Date. | Run at Date earlier than today |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run at Date entered but Run at Time blank |
| 05 | Invalid Run at Time entered. | Run at Time out of range, minutes/seconds greater than 59, or (for today) not after the current time |
| 06 | Year/Month must be in YYYYMM format. | Defined, not raised in the current source |
| 07 | Please Select at least one option ! | Neither Detail nor Summary selected |
| 08 | Please Select by 'X' only ! | An option field contains something other than blank or X |
| 09 | Date from must not be blank ! | Date From is blank |
| 10 | Invalid Date ! | Date From or Date To is not a valid calendar date in dd/mm/yyyy form |
| 11 | Date to must not be blank ! | Date To is blank |
| 12 | Date To must be later than Date From ! | Date To earlier than Date From |
| 13 | Date To not allowed for date Later than Schedule Date! | Date To later than today without a schedule date, or later than the schedule date |
| 14 | (blank text) | Defined, unused |
| 15 |  PRINT ALL RECORDS | Not an error: used as the on-screen misc-code description when all misc codes apply |
| 16 | Misc Code not exist, please check ! | Defined, not raised (message 19 is used instead) |
| 17 | School selected does not exist. | Entered/selected school not in the school master |
| 18 | You are not authorised to access this school. | SGM527 access check failed for the entered school |
| 19 | Misc Code does not exist, please check ! | Entered code in neither the misc master nor the exam grade tables |

In addition, the shared date utilities (SGM525, DAT506, IDATE) can produce their own messages
for date/year-range failures; the year-range utility's message text is displayed verbatim on the
screen when it flags a date.

An additional numeric field labelled 'ExamGrade#' (defined in the staged copy with a
50-position, 6-decimal size, under the 11/11/2014 change marker) is not referenced anywhere
in the staged code, and its definition line carries an anomalous specification character in
the staged copy. Its purpose is Unable to determine from source code.

## 11. Change History (from source headers and line markers)

From the program header (SPM796.RPG):

- 12/04/2004, TeeCH -- original program: "Print School Miscellaneous Detail Screen".
- 08/12/2008, TeeCH -- "Additional printing options." (the source does not identify exactly
  which options this change introduced).
- 02/02/2009, TeeCH -- "To check schedule date against report print date. Allow for future
  date printing if is before and on schedule run date." (the active future-Date-To rule).
- 11/01/2012 (header shows 110112), TAYLH -- "Include check for sales team/staff file for user
  access stores".
- 11/11/2014 (header shows 121114), TAYLH -- "Add Exam Misc charge rec in list for printing".

Line-level change markers (fixed-format sequence-area markers; reported as-is):

- Marker 11012 (11/01/2012 change):
  - File specification for the sales team/staff user access file (SCHUAL) exists but is
    commented out (inactive) in the current source.
  - In the school validation: the active call to the authorized-school-access check SGM527
    (single school) is part of this change; the original chain to the SCHUAL file and its
    not-found handling (3 lines) are commented out and inactive.
  - In the all-schools scan: the active per-school SGM527 authorization filter is part of this
    change; the original SCHUAL chain (2 lines) is commented out and inactive.
- Marker 12114 (11/11/2014 change):
  - File specifications added: school-group relation (SCHGLRL1), exam master by group
    (SGMEXML2), exam grade detail (SGMGRDL2).
  - Exam grade validation of a typed misc code (CHKEXM subprocedure) and exam grade load for
    all-code selection (GETEXM subprocedure).
  - Internal department classification: 34 for ordinary misc codes, 32 for exam grade codes,
    passed to the batch listing.
  - Message-table item 50 (exam grade number field) added.
- The header date "121114" and the line markers "12114" differ by one digit (reported as-is;
  both read as 11/11/2014).

Commented-out code inventory (col-7 '*' lines and legacy C* / C** comment lines):

- Two initialisation lines superseded by the 02/02/2009 approach (a pre-fill of the run-at
  date field from the system date, and a zero-initialisation of the internal 6-digit run-at
  date).
- Two "report date must not be after today" checks (one for Date From, one for Date To) --
  replaced by the schedule-date rule.
- School validation: chain to the SCHUAL sales team/staff file plus its not-found handling and
  a related field-unlock line (3 lines total, inactive).
- All-schools scan: chain to the SCHUAL file plus its found-check line (2 lines, inactive).
- A stray ENDIF comment in the selection-write section references the wrong indicator number
  (reported as-is; no effect).

## 12. Unable to Determine

- Behavior of the batch listing program SPM797JQ, including the report layout and whether it
  deletes the working-file members after the batch run. Source not available.
- The misc code multi-selection screen SPM731: its return values beyond the Y/N/blank pattern,
  and whether it writes selected codes into the misc working file. Source not available.
  Consequently the effective outcome of cancelling that screen cannot be fully determined: the
  source then re-validates the code on screen, and when no code is present it attempts a lookup
  with a blank key whose result is not determinable from this source.
- SGM580's on-screen behavior on authorization failure (the controller simply ends the program
  when the cancel code is not 'OK').
- What the menu control file (MENUCTL) contributes: the program chains it at entry, but no
  MENUCTL field is referenced anywhere in the staged code (its fields are externally
  described; the file definition is staged but no usage is visible). Unable to determine
  from source code.
- The purpose of the print-file attribute on the display file: no output specification in the
  selection program references it; the actual listings are produced by the batch program.
- Which specific options the 08/12/2008 "Additional printing options" change introduced.

## Appendix A -- Dependencies

### Programs called by SPM796CL (controller)

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program name 'SPM796') | Available (staged) -- _SUBPROGRAMS (SGM580.rpg, SAVED) |
| MBRGET | Obtain next available working-file member name (MBRROLL counter per its staged source) | Available (staged) -- _SUBPROGRAMS (MBRGET.rpg, SAVED) |
| ADDMBR | Add a member to a working file (called twice, one per file) | Available (staged) -- _SUBPROGRAMS (ADDMBR.clp, SAVED) |
| SPM796 | The selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | System option lookup (option 8228 returns the print job queue name); chains the system options file by option number per its staged source | Available (staged) -- SST930 module folder (MENU16.rpg, real content) |
| SPM797JQ | Batch miscellaneous receipt listing job | Not found |
| MSGJOBQ | Display the submitted-job confirmation message | Available (CTLSRC) |
| ZAPMBR | Delete a working-file member (called twice, on Return) | Available (staged) -- _SUBPROGRAMS (ZAPMBR.clp, SAVED) |

### Subroutines called by SPM796 (RPG subroutine calls, not program calls)

| Name | Purpose | Availability |
|---|---|---|
| DATGET | Retrieve the system date | Available (staged) -- _SUBPROGRAMS (DATGET.clp, SAVED) |
| DATCHG | Date format conversion (SYS to YMD) | Available (CTLSRC) -- live path recorded in the staged stub; the staged copy is a 3-line placeholder |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (dd/mm/yyyy to yyyy/mm/dd) | Available (CTLSRC) |
| DAT505 | 8-digit date to 6-digit date conversion | Available (staged, CTLSRC per _SUBPROGRAMS README) |
| DAT506 | Date year-range validation | Available (staged) |
| IDATE | Date validity check | Available (staged) |
| SGM525 | Calendar date validity check (dd/mm/yyyy) | Available (staged) -- _SUBPROGRAMS (SGM525.rpg, SAVED) |
| SGM527 | Authorized school access check (user + school, returns Y/N); per its staged source it reads the direct user-to-school rows (SCHUAL) with a sales-area fallback (MKTSLP) and school-active flag (TBLSTX) | Available (staged) -- _SUBPROGRAMS (SGM527.rpg, SAVED) |
| SST632 | School multi-selection screen (writes selected schools to WRKDLC; applies SGM527 authority filtering per its staged README note) | Available (staged) -- _SUBPROGRAMS (SST632.rpg, SAVED) |
| SPM731 | Misc code multi-selection screen | Not found |

### Files used by SPM796 (RPG)

| File | Purpose | Availability |
|---|---|---|
| SPM796FM | Display screen (also declares a print file; not referenced by any output specification) | Available (SCSRC) -- staged with this module |
| MENUCTL | Menu control file, chained at entry; no MENUCTL field is referenced anywhere in the staged SPM796 code -- contribution Unable to determine from source code | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| WRKDLC | Working file: selected schools (per-user private member) | Working file (system) |
| WRKDPT | Working file: selected misc codes / exam grade numbers (per-user private member) | Working file (system) |
| SGMMSH | Misc charge code master (code and description) | Not found (file source not staged) |
| TBLSTR | School master (number and name) | Available (staged) -- TBLSTR.pf in _SUBPROGRAMS |
| SCHGLRL1 | School-group relation records (exam-related groups; added 11/11/2014) | Not found (file source not staged) |
| SGMEXML2 | Exam master by group (added 11/11/2014) | Not found (file source not staged) |
| SGMGRDL2 | Exam grade detail (grade number and description; added 11/11/2014) | Not found (file source not staged) |
| SCHUAL | Sales team/staff user access file (file specification commented out in source; 11/01/2012) | Available (staged) -- SCHUAL.pf in _SUBPROGRAMS; inactive in this program's source |

### Files used by SPM796CL

| File | Purpose | Availability |
|---|---|---|
| WRKDLC | Member added, overridden, and (on Return) deleted | Working file (system) |
| WRKDPT | Member added, overridden, and (on Return) deleted | Working file (system) |

### Notes

- Availability marks are based on the staged source in 01_SOURCE_FILE and the known CTLSRC /
  MMSRC always-available inventory; no live library search was performed for this build.
- SGM525, SGM527, SST632, SGM580, MBRGET, ADDMBR, ZAPMBR, DAT505, DAT506, IDATE and DATGET
  are staged with real content in 01_SOURCE_FILE\_SUBPROGRAMS (MENU16 is staged in the
  SST930 module folder). SGM526 is staged there as well but only as a 3-line placeholder
  and is not called by this module.
- SPM797JQ and SPM731 have no staged source anywhere in 01_SOURCE_FILE.


## 9. User Stories

# Miscellaneous Receipt Listing
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Miscellaneous
Receipt Listing module (SPM796CL/SPM796) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing
to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Miscellaneous Receipt Listing |
| Primary Program | SPM796 |
| Controller | SPM796CL |
| Batch report generator | SPM797JQ (submitted as job SPM797JQ) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Receipts / Miscellaneous charges |
| Primary Users | School / finance administration users (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM796CL.CLP, SPM796.RPG, SPM796FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Choosing the Scope and Criteria | US-002, US-003 | School scope, misc code scope (incl. exam grade codes), printing options |
| Epic 3: Scheduling and Accepting | US-004, US-005 | Optional run date/time, Accept, Cancel |
| Epic 4: Job Submission | US-006 | Controller submission of the batch listing job |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. Entry is
protected by the standard school-user access check (user group 'SCH', minimum
access level 1, program name 'SPM796').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM796CL |

---

## Epic 1: Access

---

### US-001 | Open the Miscellaneous Receipt Listing Selection Screen

**As a** school or finance administration user,
**I want to** open the "Miscellaneous Receipt Listing Printing" screen and have a
private selection area prepared for my run,
**so that** I can arrange a miscellaneous receipt listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against the
  school user group with minimum access level 1 for program 'SPM796'; if the check
  does not return OK, the module ends immediately (the failure presentation is the
  shared check program's own; the controller itself shows nothing and the screen is
  never opened).
- Given the entry check passes, then the screen shows the program reference
  'SPM796', the title "Miscellaneous Receipt Listing Printing", the current date
  and time, blank Date From / Date To fields, blank Run at Date / Run at Time
  fields, a blank Misc Code field, a blank School field, and the two unmarked
  printing options.
- Given I open the module, then a private selection area is created for me (one
  private member in the schools work file and one in the misc codes work file,
  named from a shared member-name counter); nothing is printed while I am on the
  screen.

**Business Rules Covered:** BR Access and Authorization (Business Rules Wiki,
sections 1 and 2)

#### User Interface

**Screen:** Miscellaneous Receipt Listing Printing (SCRN1, 24 rows by 80 columns).
Header row 1 shows the program reference 'SPM796' at column 18, the date at column
70, the screen title at row 2 column 18, and the time at row 2 column 70. The red
error line is at row 20. Command labels: 'Cmd 01 = Return' and 'Cmd 07 = Accept
Print' at row 22; 'Cmd 02 = Select School' and 'Cmd 04 = Select Misc Code' at row
23.

---

## Epic 2: Choosing the Scope and Criteria

---

### US-002 | Choose the School Scope for the Run

**As a** school or finance administration user,
**I want to** limit the listing to one school I am authorised for, to several
schools via the multi-school selector, or to all my authorised schools by leaving
the field blank,
**so that** the listing covers exactly the schools I intend.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a school number that exists in the school master, then the school
  name is displayed beside the field and my access to that school is checked; if I
  am not authorised, "You are not authorised to access this school." is shown and
  the school field is locked.
- Given I key a school number that does not exist, then "School selected does not
  exist." is shown and the school field is locked.
- Given I leave the school field blank, then the hint "Blank = all schools" is
  shown and, on Accept, the listing covers every school I am authorised for (the
  school master is scanned and each school is tested against my access rights).
- Given I press Cmd 02 (Select School), then the school multi-selection screen
  opens; only schools I am authorised for can be selected there (per the staged
  SST632 description).
- Given the multi-selection returns with at least one school selected, then the
  School field is blanked, shows "Selected authorised schools", becomes
  write-protected for the rest of the screen session, and the listing will cover
  exactly the schools marked.
- Given the multi-selection is cancelled, then the School field is released, the
  description is cleared, and the scope falls back to all authorised schools.
- Given I press Cmd 03, then the same school selection screen opens (the source
  comment labels this command "Select Nisc Code" [sic], but the code calls the
  school selector; reported as-is -- see Known Gaps).
- Given the School field is write-protected (multi-selected mode), then the
  single-school existence/authorisation checks are skipped.

**Business Rules Covered:** BR School Selection Rules (Business Rules Wiki,
section 4) and the school-authority parts of Access and Authorization (section 2)

#### User Interface

School field at row 10, column 27 (3-digit number, blank-allowed) with the
resolved school name at row 10, column 31. "School....:" label at row 10, column
15. Command labels: 'Cmd 02 = Select School' at row 23, column 2; 'Cmd 04 = Select
Misc Code' at row 23, column 30.

---

### US-003 | Choose the Misc Code Scope and the Printing Options

**As a** school or finance administration user,
**I want to** limit the listing to one misc charge code (or one exam grade
number), to several codes via the multi-code selector, or to all codes by leaving
the field blank, and to choose whether I get the detail listing, the summary
listing, or both,
**so that** the run produces exactly the listings I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a misc code that exists in the misc charge code master, then its
  description is displayed beside the field.
- Given I key a number that is not a misc code but is an exam grade number, then
  it is accepted as a misc charge receipt, the exam grade description is shown,
  and the listing will include that exam grade (exam grade codes were added to the
  listing scope on 11/11/2014).
- Given I key a number that is neither a misc code nor an exam grade number, then
  "Misc Code does not exist, please check !" is shown and the misc code field is
  locked.
- Given I leave the misc code field blank and did not use the multi-code selector,
  then "PRINT ALL RECORDS" is shown beside the field and, on Accept, the listing
  covers every misc charge code plus every exam grade number.
- Given I press Cmd 04 (Select Misc Code), then the misc code multi-selection
  screen opens. Given it returns with codes selected, then the Misc Code field is
  blanked, shows "Selected MULTIPLE Misc Code", becomes write-protected, and the
  listing will cover exactly the codes marked. Given it is cancelled, then the
  field is released and the scope falls back to all codes.
- Given I mark at least one of the two printing options (Detail Miscellaneous
  Listing / Summary Miscellaneous Listing) with 'X', then the selection is
  accepted; given I mark none, then "Please Select at least one option !" is
  shown and both option fields are locked.
- Given I mark an option with anything other than 'X', then "Please Select by
  'X' only !" is shown and the offending option field is locked.
- Given I mark both options, then both listings are requested (the source imposes
  no restriction on combining them).

**Business Rules Covered:** BR Misc Code Selection Rules (Business Rules Wiki,
section 5) and Printing Option Rules (section 7)

#### User Interface

Misc Code field at row 8, column 27 (6-digit number, zero decimals) with the
resolved description at row 8, column 34; "Misc Code.:" label at row 8, column 15.
Printing options block headed "Printing Options (X)" at row 12: Detail option at
row 13, column 15 with label at column 18; Summary option at row 14, column 15
with label at column 18; hint "X = To Select Option" at row 22, column 30.

---

## Epic 3: Scheduling and Accepting

---

### US-004 | Optionally Schedule the Report Run for a Later Date and Time

**As a** school or finance administration user,
**I want to** give a Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS), or leave
both blank to run now,
**so that** the listing is produced at a time that suits me.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave both Run at Date and Run at Time blank, then no schedule
  validation runs and, on Accept, the job is submitted immediately.
- Given I give a time but no date, then "Invalid Run at Date entered." is shown
  and the date field is locked.
- Given I give a date that is not a real calendar date, then "Invalid Run at Date
  entered." is shown and the date field is locked; given the date is outside the
  allowed year range, then the message supplied by the shared year-range program
  is shown and the date field is locked.
- Given I give a date earlier than today, then "Run at Date cannot be before
  Current Date." is shown and the date field is locked; today and later dates are
  accepted.
- Given I give a date but leave the time blank, then "Run at Time can only be 0 if
  the Run at Date is blank." is shown and the time field is locked.
- Given I give a time after 23:59:59, or a minute or second component greater
  than 59, then "Invalid Run at Time entered." is shown and the time field is
  locked.
- Given the date is today and the time is not after the current system time, then
  "Invalid Run at Time entered." is shown and the time field is locked.
- Given my Date To is later than today, then it is accepted only if I gave a Run
  at Date on or after that Date To; otherwise "Date To not allowed for date Later
  than Schedule Date!" is shown and both date fields and the Run at Date field are
  locked (future date range printing was allowed from 02/02/2009, bounded by the
  schedule date).

**Business Rules Covered:** BR Run At (Scheduling) Rules (Business Rules Wiki,
section 8) and the future-date part of Report Date Range Rules (section 6)

#### User Interface

"To Schedule Running Of Report" at row 16; "Run at Date.........:" label at row 17,
column 15 with the date field at column 37 and the format hint "(dd/mm/yyyy)" at
column 48; "Run at Time.........:" label at row 18, column 15 with the time field
at column 37 and the hint "(hh:mm:ss)" at column 48.

---

### US-005 | Accept the Selection or Cancel the Run

**As a** school or finance administration user,
**I want to** Accept my selection to start the listing run, or Return to discard
it,
**so that** I control whether and when the job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given every validation has passed and I press Cmd 07 (Accept Print), then my
  selections are recorded in my private work files -- schools: the keyed school,
  the multi-selected schools (already recorded by the selector), or all schools I
  am authorised for; misc codes: the keyed code or exam grade number (with its
  internal classification of 34 for ordinary misc codes and 32 for exam grade
  numbers), the multi-selected codes (already recorded by the selector), or all
  misc codes plus all exam grade numbers -- and the screen closes for the
  controller to submit the job.
- Given I press Cmd 07 while any validation is failing, then the screen redisplays
  the relevant error and the affected fields locked (Accept is processed only
  after the whole validation chain passes).
- Given I press Cmd 01 (Return) at any time, then the module closes with no
  recording, my two private work-file members are deleted, all file overrides are
  removed, and no job is submitted.
- Given the listing run was accepted, then my private work-file members are kept
  in place for the batch job to read (the controller does not delete them on the
  Accept path; whether the batch job deletes them afterwards: Unable to determine
  from source code -- the batch program is not staged).

**Business Rules Covered:** BR Accept, Submit and Cancel Rules (Business Rules
Wiki, section 9)

#### User Interface

Command labels at row 22: 'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print'
at column 59. The error line (red) is at row 20; affected fields are shown
write-protected (locked) until the error is cleared.

---

## Epic 4: Job Submission

---

### US-006 | Have the Report Job Submitted and Announced Automatically

**As a** school or finance administration user,
**I want to** the accepted selection to be turned into a batch job automatically,
**so that** I do not need any further steps and I am informed the job has been
queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program SPM797JQ
is not staged; report contents and layout cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch listing program SPM797JQ as batch
  job SPM797JQ on that queue, passing my internal user number, the date from, the
  date to, the detail/summary flags, and my private work-file member name so the
  batch job reads exactly my selections.
- Given I gave a Run at Date and Run at Time, then the job is scheduled to start
  at that date and time; given I did not, then the job is released to the job
  queue for immediate processing.
- Given the job is submitted, then a confirmation message about the submitted job
  is displayed (shared job-queue message program, message source 'SPM797JQ').
- Given the job runs, then it reads my private work-file member to determine the
  school and misc code scopes; the member is NOT deleted on the Accept path -- it
  is retained for the job.
- Given the report contents and layout (detail listing, summary listing):
  Unable to determine from source code (SPM797JQ not staged).

**Business Rules Covered:** BR Accept, Submit and Cancel Rules (Business Rules
Wiki, section 9)

#### User Interface

None -- the submission happens after the screen closes; the user returns to the
menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SPM797JQ is not in staging; report contents, layout, and whether it deletes the private work-file members after the run cannot be documented. | US-005, US-006 |
| Staged RPG missing field definitions | The staged SPM796.RPG does not contain the working-storage field definitions (input specification section absent); where behaviour depends on a field format it is marked Unable to determine. Verify against the live member. | All stories |
| Cmd 03 code/comment mismatch | The source comment labels Cmd 03 "Select Nisc Code" [sic] but the code opens the school selector (same as Cmd 02); the misc-code selector is Cmd 04. | US-002 |
| Menu control record chained but unused | The program chains the menu control file at entry, but no field from it is referenced anywhere in the staged code; its contribution is unknown. | US-001 |
| Legacy sales-team access check disabled | The 11/01/2012 change added a sales team/staff user access file check; in the current source that check is commented out and the live school-authority check is the SGM527 call only. | US-002 |
| Display file declares a print file | The display file declaration includes a print portion, but no output specification in the staged selection program references it; the actual listings are produced by the batch program. | US-001 |
| Option 8228 undocumented | The job queue for the listing job comes from system option 8228; the option's description is not staged. | US-006 |

---

## Considerations for Modernisation

1. **Complete the staged source recovery** (the input specification / field
   definitions of SPM796.RPG) or re-document from the live member before any
   migration planning.
2. **Recover or rebuild SPM797JQ** (the batch report generator) so the end-to-end
   report behaviour is known.
3. **Fix the Cmd 03 code/comment mismatch** (wire it to the intended function or
   correct the screen label and comments).
4. **Decide the fate of the disabled sales-team/staff access check** (SCHUAL):
   re-enable, formally retire, and re-document the school-authority model (SGM527
   only).
5. **Remove or explain the unused MENUCTL chain** and the unused display-file
   print portion.
6. **Replace the shared date utilities** (DATGET, DATCHG, DATE10, DAT505, DAT506,
   DAT507, SGM525, IDATE) with native IBM i date/time handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SPM796CL_Miscellaneous_Receipt_Listing\SPM796FM.DSPF*


## 9A. Embedded ERD (Business View)

# Miscellaneous Receipt Listing -- ERD

**Module:** S649 -- Miscellaneous Receipt Listing
**Primary Program:** SPM796CL / SPM796

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| SCHOOL_SELECTION_WORK_FILE : "keyed or authorised schools recorded on accept"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access via SGM527"
    USER ||--o{ SCHOOL_AUTHORIZATION : "checked for user"
    MISC_CHARGE_CODE ||--o| MISC_CODE_SELECTION_WORK_FILE : "keyed code recorded on accept"
    EXAM_GRADE ||--o| MISC_CODE_SELECTION_WORK_FILE : "exam grade number recorded on accept"
    SCHOOL_GL_RELATION ||--o{ EXAM_MASTER : "exam charge groups reference general ledger number"
    EXAM_MASTER ||--o{ EXAM_GRADE : "grades under exam"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    MISC_CHARGE_CODE {
        numeric MISC_CODE PK
        string MISC_DESCRIPTION
    }

    EXAM_GRADE {
        numeric GRADE_NUMBER PK
        string GRADE_DESCRIPTION
    }

    EXAM_MASTER {
        numeric EXAM_NUMBER PK
        numeric GL_NUMBER FK
    }

    SCHOOL_GL_RELATION {
        numeric RELATION_NUMBER PK
        numeric GL_NUMBER
        numeric CHARGE_TYPE
        numeric DIMENSION_CODE
        numeric CENTER_CODE
    }

    SCHOOL_SELECTION_WORK_FILE {
        numeric SCHOOL_NUMBER PK
        string SELECTION_FLAG
    }

    MISC_CODE_SELECTION_WORK_FILE {
        numeric ITEM_NUMBER PK
        numeric CLASS_CODE
    }

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
    }

    SCHOOL_AUTHORIZATION {
        numeric INTERNAL_USER_NO PK
        numeric SCHOOL_NUMBER FK
    }

    SALES_STAFF_AREA {
        string USER_REFERENCE PK
        numeric SCHOOL_NUMBER FK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NUMBER PK
        string ACTIVE_FLAG
    }

    MENU_CONTROL {
        numeric CONTROL_KEY PK
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    MEMBER_ROLL {
        string MEMBER_NAME PK
        numeric NEXT_NUMBER
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S649 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name; read sequentially when the school field is blank, with each school tested against the user's authority before being recorded. File definition staged (TBLSTR.pf in _SUBPROGRAMS). |
| MISC_CHARGE_CODE | SGMMSH | Misc charge code master (code and description). Chained when a misc code is entered to confirm existence and display the description; read sequentially when the code field is blank so every code is recorded for the listing. Definition not staged: Unable to determine from source code. |
| EXAM_GRADE | SGMGRDL2 | Exam grade detail (grade number and description). Read under each exam number; used to accept an entered exam grade number as a misc charge receipt (description shown) and to load every exam grade number when the code field is blank (change of 11/11/2014). Definition not staged: Unable to determine from source code. |
| EXAM_MASTER | SGMEXML2 | Exam master keyed by general ledger number. Read for each general ledger number taken from the exam charge groups; supplies the exam numbers whose grades are listed. Definition not staged: Unable to determine from source code. |
| SCHOOL_GL_RELATION | SCHGLRL1 | School general ledger relation. Scanned for exam charge rows (charge type 2) whose dimension code or centre code is 671; those rows supply the general ledger numbers that drive the exam grade load (change of 11/11/2014). Definition not staged: Unable to determine from source code. |
| SCHOOL_SELECTION_WORK_FILE | WRKDLC | Private per-user member created by the controller (MBRGET/ADDMBR/OVRDBF). On Accept the keyed school, or the full list of the user's authorised schools, is written here (multi-selected schools are written by the school selector itself). Deleted by the controller on Return; retained for the batch job on Accept. |
| MISC_CODE_SELECTION_WORK_FILE | WRKDPT | Private per-user member, same lifecycle. On Accept the keyed misc code or exam grade number is written here with a class code (34 = ordinary misc code, 32 = exam grade number); when the code field is blank, every misc code plus every exam grade number is written. Multi-selected codes are written by the misc code selector itself. |
| USER | (resolved by SGM580) | The signed-in AS/400 user, resolved at entry by the access check SGM580 (user group 'SCH', minimum level 1, program name 'SPM796') into an internal user number, a user level, and a school number. The internal user number drives all school-authority checks and is passed to the batch job. |
| SCHOOL_AUTHORIZATION | SCHUAL | Direct user-to-school access rows, read by the shared authority program SGM527 (staged). In SPM796 itself the legacy F-spec and chains to this file exist only as commented-out code (11/01/2012 change, since disabled). File definition staged (SCHUAL.pf in _SUBPROGRAMS). |
| SALES_STAFF_AREA | MKTSLP | Sales team / staff area assignment; the fallback authority path inside SGM527 when no direct row exists (per the staged SGM527 source). Definition not staged: Unable to determine from source code. |
| SCHOOL_STATUS | TBLSTX | School-active flag; read by SGM527 on the fallback path (per the staged SGM527 source). Definition not staged: Unable to determine from source code. |
| MENU_CONTROL | MENUCTL | Menu control file; chained at entry by the selection program. No MENUCTL field is referenced anywhere in the staged code, so its contribution is Unable to determine from source code. Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS). |
| SYSTEM_OPTION | OPTIONS | System options table read via MENU16 (staged in the SST930 module folder); option 8228 supplies the print job queue name for the batch submission. File definition staged (OPTIONS.pf in _SUBPROGRAMS). The meaning of option 8228 is maintained outside this module's source. |
| MEMBER_ROLL | MBRROLL | Work-file member counter used by MBRGET (staged) to build the next private member name for WRKDLC and WRKDPT. Definition not staged: Unable to determine from source code. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- SCHOOL_SELECTION_WORK_FILE | One-to-many | The single keyed school, or every school the user is authorised for (full school-master scan filtered by SGM527), is recorded in the temporary member on Accept; multi-selected schools are recorded by the selector |
| MISC_CHARGE_CODE -- MISC_CODE_SELECTION_WORK_FILE | One-to-many | The keyed misc code, or every misc code on the all-codes path, is recorded with class code 34 |
| EXAM_GRADE -- MISC_CODE_SELECTION_WORK_FILE | One-to-many | The keyed exam grade number, or every exam grade number reachable through the exam charge groups, is recorded with class code 32 |
| USER -- SCHOOL_AUTHORIZATION | One-to-many | Each user's internal number may appear on several school authorisation rows; the check is performed by SGM527 |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to several user numbers |
| SCHOOL -- SALES_STAFF_AREA | One-to-many | A school may appear in several staff area assignments used as the fallback authority path inside SGM527 |
| SCHOOL -- SCHOOL_STATUS | One-to-one | Each school carries an active-status flag read by SGM527 |
| SCHOOL_GL_RELATION -- EXAM_MASTER | One-to-many | Exam charge groups (charge type 2, dimension or centre code 671) reference a general ledger number that identifies an exam master record |
| EXAM_MASTER -- EXAM_GRADE | One-to-many | Each exam master record carries the exam numbers under which exam grade detail records are held |

---

## 4. Database Design Findings

1. **Only the work files are written.** No master file is updated by this module;
   the sole writes are school rows into the private WRKDLC member and item rows
   (misc codes / exam grade numbers with class code) into the private WRKDPT
   member.
2. **Temporary member lifecycle is in the CLP.** The member name comes from
   MBRGET (via the MBRROLL counter), the members are added (ADDMBR) to WRKDLC and
   WRKDPT, the files are overridden to them (OVRDBF); on Return they are deleted
   (ZAPMBR) and the overrides removed (DLTOVR). On Accept the members are kept
   for the batch job SPM797JQ, which receives the member name as a parameter.
3. **WRKDPT carries a class code.** Class 34 marks ordinary misc charge codes and
   class 32 marks exam grade numbers (the exam-grade part was added 11/11/2014);
   the batch job uses this to tell the two kinds of list item apart.
4. **Exam grade inclusion is a three-level nested scan.** Exam charge groups in
   SCHGLRL1 (charge type 2, dimension or centre code 671) point to general ledger
   numbers, which key the exam master (SGMEXML2), which in turn keys the exam
   grade detail (SGMGRDL2) whose grade numbers are recorded.
5. **SCHUAL appears only in disabled code inside SPM796 and actively inside
   SGM527.** The live school-authority check for this module is the SGM527 call;
   the 11/01/2012 direct sales-team/staff check was commented out afterwards.
6. **Several master file definitions are not staged.** SGMMSH, SCHGLRL1,
   SGMEXML2, SGMGRDL2, TBLSTX, MKTSLP and MBRROLL definitions are unavailable in
   staging; their record layouts are inferred from usage only where a field is
   referenced, and are otherwise Unable to determine from source code.
7. **The staged SPM796.RPG is missing its working-storage field definitions.**
   The input specification section that defines the program's local fields is not
   present in the staged copy; field formats that matter to behaviour are flagged
   Unable to determine in the Business Rules Wiki.
8. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source.
9. **No foreign-key enforcement anywhere.** All cross-file consistency (school
   exists, user authorised for school, misc code or exam grade exists) is
   enforced in application code.


## 10. Validation Rules

All validations run in the interactive program on every screen pass; a
failure sets the relevant field highlight/lock, loads the message into the
error line (row 20) and re-displays the screen. The field-highlight
indicators (21-28) and the two working-file write-protect indicators (29
school, 30 misc) are cleared before each display pass.

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | School (typed; multi-select write-protect off) | CHAIN school master (TBLSTR) on school number | "School selected does not exist." (ERR 17) when no matching record | School (24) |
| V2 | School authorization (school found) | SGM527 (user number, school) | "You are not authorised to access this school." (ERR 18) when result is not Y | School (24) |
| V3 | Date From blank | Zero test | "Date from must not be blank !" (ERR 09) | Date From (21) |
| V4 | Date From valid date | SGM525 | "Invalid Date !" (ERR 10) | Date From (21) |
| V5 | Date From year range | DAT506 | Utility-provided message | Date From (21) |
| V6 | Date To blank | Zero test | "Date to must not be blank !" (ERR 11) | Date To (22) |
| V7 | Date To valid date | SGM525 | "Invalid Date !" (ERR 10) | Date To (22) |
| V8 | Date To year range | DAT506 | Utility-provided message | Date To (22) |
| V9 | Date To not earlier than Date From | Compare | "Date To must be later than Date From !" (ERR 12) | Both dates (21, 22) |
| V10 | Future-date rule (02/02/2009 change; observation O7) | Date To after today AND (no Run at Date, or Date To after the Run at Date) | "Date To not allowed for date Later than Schedule Date!" (ERR 13) | Dates + Run at Date (21, 22, 27) |
| V11 | Misc code (typed; multi-select write-protect off) | CHAIN misc master (SGMMSH); when not found, exam-grade check (CHKEXM) | "Misc Code does not exist, please check !" (ERR 19) when in neither the misc master nor the exam grade tables | Misc (23) |
| V12 | Misc multi-select 'N' return, code on screen | CHAIN misc master (no exam fallback on this path - observation O4) | "Misc Code does not exist, please check !" (ERR 19) when not in the misc master | Misc (23) |
| V13 | Printing options: at least one selected | Detail/Summary X test | "Please Select at least one option !" (ERR 07) | Both boxes (25, 26) |
| V14 | Printing options: X only | Character test per box | "Please Select by 'X' only !" (ERR 08) | Offending box (25 or 26) |
| V15 | Run at Time present, Run at Date blank | Zero test | "Invalid Run at Date entered." (ERR 02) | Run at Date (27) |
| V16 | Run at Date calendar validity | IDATE (system format, via DAT505) | "Invalid Run at Date entered." (ERR 02) | Run at Date (27) |
| V17 | Run at Date year range | DAT506 | Utility-provided message | Run at Date (27) |
| V18 | Run at Date not before today | Century then date compare with system date | "Run at Date cannot be before Current Date." (ERR 03) | Run at Date (27) |
| V19 | Run at Time zero with Run at Date present | Zero test | "Run at Time can only be 0 if the Run at Date is blank." (ERR 04) | Run at Time (28) |
| V20 | Run at Time range | 000000 to 235959 test | "Invalid Run at Time entered." (ERR 05) | Run at Time (28) |
| V21 | Run at Time minutes component | Whole time value divided by 100, must be 59 or less (observation O6) | "Invalid Run at Time entered." (ERR 05) | Run at Time (28) |
| V22 | Run at Time seconds component | Whole time value as entered, must be 59 or less (observation O6) | "Invalid Run at Time entered." (ERR 05) | Run at Time (28) |
| V23 | Same-day Run at Time not in the past | Date equals today and time less than system time | "Invalid Run at Time entered." (ERR 05) | Run at Time (28) |

The screen also carries error texts 01 "Please input School !", 06
"Year/Month must be in YYYYMM format." and 16 "Misc Code not exist, please
check !"; no active code path loads any of them (observation O8). Error text
14 is a blank entry. Error text 15 "PRINT ALL RECORDS" is used as a label,
not an error. A message-table item 50 (a 6-position numeric exam grade
field) is defined but not used.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (RTVUSRPRF, system); internal user number returned by SGM580 |
| School / store | TBLSTR row (school number key, school name) |
| Staff access rule | SCHUAL row, consulted indirectly through SGM527 (active); the direct SCHUAL chain in SPM796 is commented out |
| Misc charge | SGMMSH row (misc number key, description) |
| Exam misc group | SCHGLRL1 row (charge type 2, GL account / GL code 671) positioning SGMEXML2 rows |
| Exam / exam grade | SGMEXML2 row (exam) and SGMGRDL2 row (exam grade detail, grade number + description); each grade number found contributes a department-32 misc row |
| School selection for a run | WRKDLC workfile row(s) in the per-user member (key WSTORE + WDEPT) |
| Misc selection for a run | WRKDPT workfile row(s) in the per-user member (6-part key ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR), department 32 (exam) or 34 (misc) |
| Report format request | Summary flag / Detail flag (X or blank) |
| Report date range | Date From, Date To (numeric DDMMYYYY, character to the batch job) |
| Schedule request | Run at date (screen field, DDMMYYYY) + run at time (HHMMSS); the 6-digit schedule date parameter is pre-filled with today (observation O2) |
| Run outcome | Command key KA = cancel, KG = accept |
| Report job | Job SPM797JQ running SPM797JQ on the option-8228 job queue |

## 12. Database Analysis

| File | Access | Use in this module |
|---|---|---|
| SPM796FM | Workstation (display) | The selection screen; also declares a PRINT attribute not referenced by any output specification (observation O1) |
| MENUCTL | Input file, keyed, UC | OPEN, CHAIN (key value 1), CLOSE at start; chain-failure indicator 99 not tested; the file's same-named CTLCTR / CTLSCR fields are what fill the two screen control lines (observation O1) |
| TBLSTR | Input file, keyed (school number) | School existence lookup in CHKSTR and in the school multi-select blank-return path; name read back for the label; stepped in full in the all-schools scan on accept |
| SGMMSH | Input file, keyed (misc number) | Single misc-code check (CHKMIS); stepped in full in the all-misc-codes load on accept |
| SCHGLRL1 | Input file, keyed | Scanned (SETLL/READ) for exam groups: charge type 2 records with GL account / GL code 671 (added 11/11/2014) |
| SGMEXML2 | Input file, keyed | Positioned by the exam group number; stepped for exam records |
| SGMGRDL2 | Input file, keyed (exam number) | Positioned by the exam number; each exam grade number found is written to the misc working file with department 32 |
| WRKDLC | Update file, keyed, appendable (working file) | School set for the run: chain + conditional write of the single school, or the full authorised-school scan (WRTDTA); per-user member created/overridden/deleted by the CLP via MBRGET/ADDMBR/ZAPMBR |
| WRKDPT | Update file, keyed (6-part), appendable (working file) | Misc set for the run: single code (department 32/34) or full misc master + exam grade codes; per-user member lifecycle as WRKDLC |
| SCHUAL | (commented-out file specification) | Part of the pre-11/01/2012 design (direct chain); access now goes through SGM527 |

No physical file definitions are modified by this module; WRKDLC and WRKDPT
are scratch working files (definitions staged in _SUBPROGRAMS).

## 13. Data Flow

```
Menu
  |
  v
SPM796CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SPM796', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |  MBRGET -> &MBR (free member name)
  |  ADDMBR  WRKDLC &MBR ; ADDMBR WRKDPT &MBR
  |  OVRDBF  WRKDLC MBR(&MBR) ; OVRDBF WRKDPT MBR(&MBR)
  |
  |  CALL SPM796 (&INNBR, &KEY1, &FDATE, &TDATE, &SUM, &DET, &XRUNDT, &XRUNTM)
  v
SPM796 (screen loop)
  |  reads:  SPM796FM, MENUCTL (chain at start), TBLSTR, SGMMSH,
  |          SCHGLRL1, SGMEXML2, SGMGRDL2
  |  writes: WRKDLC (single school, or full authorised-school scan)
  |          WRKDPT (single misc code, or full misc master + exam codes)
  |  calls:  SST632 (Cmd 02/03), SPM731 (Cmd 04), SGM527 (school auth),
  |          SGM525, DAT506, DAT505, DAT507, IDATE, DATCHG, DATGET, DATE10
  |  returns: &KEY1 = KA (cancel) / KG (accept), &FDATE, &TDATE, &SUM,
  |           &DET, &XRUNDT, &XRUNTM
  |
  v
SPM796CL (continued)
  |  &KEY1 = 'KA' -> ZAPMBR WRKDPT, ZAPMBR WRKDLC, DLTOVR FILE(*ALL), end
  |  MENU16 option 8228 -> job queue name (&JOBQ)
  |  character conversion of &INNBR, &FDATE, &TDATE, &XRUNDT, &XRUNTM
  |  SBMJOB CMD(CALL PGM(SPM797JQ)
  |           PARM(&INNBRC &FDATEC &TDATEC &SUM &DET &MBR))
  |         JOB(SPM797JQ) JOBQ(&JOBQ)
  |         [SCDDATE/SCDTIME when both schedule values non-zero]
  |  MSGJOBQ ('SPM797JQ')
  |  end (no DLTOVR / ZAPMBR on the accept path - observation O9)
  v
SPM797JQ (batch, not staged) -> spooled listing(s)
```

## 14. User Interface Analysis

Screen SPM796FM (24 x 80, DSPSIZ 24 80, CHGINPDFT CS, PRINT, KEEP; control
functions CF01/CF02/CF04/CF07 defined; no CF03 - see Cmd 03 note below; key
labels as shown on the help lines).

Layout:

| Row | Content |
|---|---|
| 1 | 'SPM796' label, control-centre display field (CTLCTR, 40A, reverse video), "Date.:" and the current system date with century (SYSDAT) |
| 2 | Title " Miscellaneous Receipt Listing Printing " (reverse video), "Time.:" and the current system time |
| 4 | "To Print Miscellaneous Listing For" |
| 6 | "Date From.:" Date From (DD/MM/YYYY)  "To.:" Date To (DD/MM/YYYY) |
| 8 | "Misc Code.:" Misc Code (6-digit numeric, Z edit) + misc code label (MISDSC, 40A) |
| 10 | "School....:" School (3-digit numeric, Z edit) + school label (SDSC, 35A) |
| 12 | "Printing Options  (X)" |
| 13 | Detail box (1 char) + "Detail Miscellaneous Listing" |
| 14 | Summary box (1 char) + "Summary Miscellaneous Listing" |
| 16 | "To Schedule Running Of Report" |
| 17 | "Run at Date.........:" Run at Date (DD/MM/YYYY) + "(dd/mm/yyyy)" |
| 18 | "Run at Time.........:" Run at Time (HH:MM:SS) + "(hh:mm:ss)" |
| 20 | Error message line (ERROR, 60A, high intensity, red) |
| 21 | Second control line (CTLSCR, 78A) |
| 22 | "Cmd 01 = Return" / "X = To Select Option" / "Cmd 07 = Accept Print" (red) |
| 23 | "Cmd 02 = Select School" (pink) / "Cmd 04 = Select Misc Code" (yellow) |

Fields and indicators:

| Field | Type | Mode | Highlight / lock indicator(s) |
|---|---|---|---|
| Date From (FDATE) | 8Y 0 | Input | 21 (reverse video + protected) |
| Date To (TDATE) | 8Y 0 | Input | 22 (reverse video + protected) |
| Misc Code (MIS#) | 6Y 0 | Input | 23 (error); 30 (no-display + protected = multi-select write-protect) |
| Misc code label (MISDSC) | 40A | Output | underlined when 30 is off |
| School (STR#) | 3Y 0 | Input | 24 (error); 29 (no-display + protected = multi-select write-protect) |
| School label (SDSC) | 35A | Output | underlined when 29 is off |
| Detail box (DET) | 1A | Input | 25 (reverse video + protected) |
| Summary box (SUM) | 1A | Input | 26 (reverse video + protected) |
| Run at Date (XXRUND) | 8Y 0 | Input | 27 (reverse video + underline + protected) |
| Run at Time (XRUNTM) | 6Y 0 | Input | 28 (reverse video + underline + protected) |
| System date (SYSDAT) | 8Y 0 | Output | top line |
| Error line (ERROR) | 60A | Output | row 20, high intensity |
| Control lines (CTLCTR, CTLSCR) | 40A / 78A | Output | reverse video / white; populated only by the MENUCTL chain (observation O1) |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (command key KA) |
| KB | Cmd 02 Select School | Call SST632 (school multi-select) |
| KC | Cmd 03 (no on-screen prompt; F3 - no CF03 defined) | Call SST632 (keyed DO/ENDDO, no internal exit - observation O13) |
| KD | Cmd 04 Select Misc Code | Call SPM731 (misc multi-select) |
| KG | Cmd 07 Accept Print | Validate, write working files, command key KG |

## 15. Reports

| Item | Value |
|---|---|
| Report job name | SPM797JQ |
| Report program | SPM797JQ (source not staged) |
| Job queue | From system option 8228 (MENU16 lookup; the option-table field stored into the job-queue variable is the one labelled alarm-queue-name - observation O10) |
| Timing | Immediate (Run at Time zero) or scheduled (SCDDATE/SCDTIME) |
| Input parameters | Internal number (char 5), Date From (char 8, DDMMYYYY), Date To (char 8, DDMMYYYY), Summary flag (char 1), Detail flag (char 1), working-file member name (char 8) |
| Formats requested | Detail Miscellaneous Listing and/or Summary Miscellaneous Listing (either or both) |
| Scope data | School set from the WRKDLC member; misc set (with department 32/34) from the WRKDPT member |
| Spool files / layout | Unable to determine from source code (SPM797JQ not staged) |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SPM796CL) | Inbound | Entry point |
| SGM580 | Outbound call (CLP) | Program access check (type 'SCH', minimum level 1, program 'SPM796') |
| SST632 (multi-store selection) | Outbound call | Cmd 02 / Cmd 03 school selection; returns Y (selection made) / N / blank; writes the selection to WRKDLC itself |
| SPM731 (multi misc-code selection) | Outbound call | Cmd 04 misc code selection; returns Y / N / blank |
| SGM527 (store authorization) | Outbound call | School authorization check (single entered school via CHKSTR, and per-school filter in the all-schools scan) |
| MENU16 (option 8228) | Outbound call (CLP) | Job queue name for the report |
| SBMJOB (job SPM797JQ) | Outbound command (CLP) | Submits SPM797JQ, immediate or scheduled |
| MSGJOBQ | Outbound call (CLP) | User notification that job SPM797JQ was submitted |
| Date utilities (DAT505, DAT506, DAT507, DATCHG, DATGET, DATE10, IDATE, SGM525) | Outbound calls | Date fetch/conversion/validation (section 10) |
| Workfile utilities (MBRGET, ADDMBR, ZAPMBR) | Outbound calls (CLP) | Per-user WRKDLC/WRKDPT member lifecycle |

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line (row 20), affected field locked,
  re-display. No error text is spooled or logged by the interactive program.
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code
  (observation O1).
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user's job queue. (MSGJOBQ is a CTLSRC utility;
  behaviour Unable to determine from source code beyond the call.)
- Cancel path: both working-file members are deleted (ZAPMBR) and all
  overrides released (DLTOVR FILE(*ALL)) so no scratch data remains.
  Accept path: no cleanup (observation O9; the members are left for the
  batch job, which references the member by name).
- SGM527 not-authorized: handled as a screen error (ERR 18), not a
  program-end.
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: authorization is performed up front via SGM580 with
  PARM('SCH', user id, minimum level 1, 'SPM796', ...) - the program name
  passed matches this module's program name. On a cancel code other than
  'OK' the wrapper ends silently (no message, no screen, no job). This is
  the only program-access gate in the module.
- In-program:
  - School authorization is enforced through SGM527 (active in this module).
    SGM527 semantics from its staged source: no SCHUAL record for the
    (user, school) pair = authorized by default; a record present =
    authorized only via a 'Chain' type sales-team authorization covering the
    school (the Region, District and Store type checks inside SGM527 are
    commented out in its current source).
  - SGM527 is applied to a directly entered school (CHKSTR) and, school by
    school, in the all-schools scan on accept - so the report scope can
    never include schools the user is not authorized for.
  - The pre-11/01/2012 direct chain of SCHUAL and its file specification
    remain as commented code; SGM527 is the active mechanism.
- Data sensitivity: the listing covers miscellaneous (and exam) receipt
  financial data. Per-school restriction depends on the SGM580 program gate,
  menu access control outside this module, and the SGM527 school checks
  (Unable to determine from source code beyond this module).

## 19. Program Call Hierarchy

```
SPM796CL (CL entry)
+-- RTVUSRPRF                  (current user id)
+-- SGM580                     (access check: 'SCH', level 1, 'SPM796')
+-- MBRGET                     (free WRKDLC/WRKDPT member name)
+-- ADDMBR                     (add member to WRKDLC and WRKDPT)
+-- OVRDBF                     (override WRKDLC and WRKDPT to that member)
+-- SPM796 (interactive)
|   +-- OPEN / CHAIN / CLOSE MENUCTL   (chain result unused - O1)
|   +-- INIT: DATGET, DATCHG, DATE10, DAT507, TIME
|   +-- [loop]
|   |   +-- SST632             (Cmd 02 / Cmd 03 multi-school select)
|   |   +-- CHKSTR: CHAIN TBLSTR, SGM527
|   |   +-- SPM731             (Cmd 04 multi-misc select)
|   |   +-- CHKMIS: CHAIN SGMMSH, [CHKEXM: SCHGLRL1/SGMEXML2/SGMGRDL2]
|   |   +-- SGM525, DAT506     (Date From / Date To validity + year range)
|   |   +-- DAT505, IDATE, DAT506, DATCHG   (schedule date/time checks)
|   |   +-- WRTDTA:
|   |       CHAIN / WRITE WRKDLC   (single school or all-schools scan)
|   |       CHAIN / WRITE WRKDPT   (single code / full SGMMSH + exam codes)
|   |       SETLL / READ SCHGLRL1, SGMEXML2, SGMGRDL2  (exam load)
|   +-- ENDPGM
+-- MENU16                     (option 8228 -> job queue)
+-- SBMJOB -> SPM797JQ         (job SPM797JQ, immediate or scheduled)
+-- MSGJOBQ                    (user notification)
+-- ZAPMBR x2 + DLTOVR         (cancel path only)
```

## 20. Component Dependency Diagram

```
+----------------+      +----------------+      +------------------+
|     Menu       |----->|   SPM796CL     |----->|     SPM796       |
| (invocation)   |      |   (CL wrapper) |      | (interactive RPG)|
+----------------+      +-------+--------+      +---------+--------+
                           |  |  |  |  |        |        |  |  |
                           v  v  v  v  v        v        v  v  v
                        +-----------+   +---------+   +-----------+
                        | SGM580    |   | MENU16  |   | SST632    |
                        | MBRGET    |   | (opt    |   | SPM731    |
                        | ADDMBR    |   | 8228)   |   | (multi-   |
                        | ZAPMBR    |   +---------+   | select)   |
                        +-----------+                  +-----------+
                           |                            |
                           v                            v
                        +-----------+   +---------+   +-----------+
                        | WRKDLC    |   | SBMJOB  |   | SGM527    |
                        | WRKDPT    |   | SPM797JQ|   | (school   |
                        | (working  |   +----+----+   |  auth)    |
                        |  files)   |        v        +-----------+
                        +-----------+  +---------------+
                                      |   SPM797JQ    |
                                      | (not staged)  |
                                      +---------------+
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM796FM) with five processed key
  commands (Cmd 01, 02, 03, 04, 07).
- Application logic: a validated screen loop (SPM796) that converts user
  input into a normalized run record (date range, formats, school scope,
  misc scope with department values, schedule, outcome).
- Orchestration: the CL wrapper owns the access gate (SGM580), the per-user
  working-file member lifecycle for both working files, job queue resolution
  (option 8228), and job submission (immediate or scheduled).
- Batch: the listing is produced asynchronously by SPM797JQ in job
  SPM797JQ, reading the accepted parameters and the named working-file
  members.
- Lookup services: shared date utilities, the school master, the misc
  charge master, the exam-charge tables and SGM527 provide validation,
  naming and authorization.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Entity relationship diagram (mermaid erDiagram) | Section 9A |
| 2 | Data flow | Section 13 (ASCII) |
| 3 | Program call hierarchy | Section 19 (ASCII) |
| 4 | Component dependency diagram | Section 20 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

- O1 (MENUCTL chain populates the screen control lines): the menu-control
  file is OPENed, CHAINed on the constant key value 1, and CLOSEd at start;
  the chain-failure indicator (99) is not tested. The file (staged .pf)
  carries fields CTLCTR (40A) and CTLSCR (78A); the display file defines
  output fields with the same names and sizes (CTLCTR row 1, CTLSCR row
  21). In OPM, same-named fields of program files are merged into one
  program field, so this chain is what fills the two screen control lines;
  no other field of the chained record is used. Separately, the display
  file declares a PRINT attribute that no output specification in the
  selection program references.
- O2 (schedule date parameter pre-fill): the 6-digit schedule date output
  parameter (XRUNDT, the 7th PARM) is initialized to today's system date
  (QDATE) at program start even though the on-screen Run at Date field
  starts blank; the two alternative initializations (pre-fill the screen
  field from the system date; zero the parameter) are the commented-out
  lines. The CLP schedules the job only when BOTH the schedule date and the
  schedule time are non-zero, so a blank schedule still results in an
  immediate submission (the time is zero). Recorded as found.
- O3 (school all-schools scan also runs in multi-select mode): the
  working-file write routine gates the school all-schools scan on the school
  number being zero only (not on the multi-select flag); the write-protect
  indicator is cleared at the start of every pass, including the accept
  pass. After a school multi-selection the school number is zeroed, so on
  accept the routine also steps the entire school master and writes every
  school for which SGM527 returns authorized, in addition to the schools
  the multi-select screen itself wrote. The misc side is different: its
  all-codes load is additionally gated on the multi-select flag being not
  set, so it is skipped in misc multi-select mode. Discrepancy: the
  embedded Business Rules wiki (section 8) states that in multi-select
  mode "the report covers exactly the schools selected" and "SPM796 does
  not re-derive it in this mode"; the traced code shows the all-schools
  scan DOES run on the accept pass, so the school working file holds the
  union of the multi-selected schools and all SGM527-authorised schools.
  Whether the multi-select
  school choice is meant to restrict the report scope (or whether the
  multi-select screen is expected to clear the member first) is Unable to
  determine from source code (SST632 does write WRKDLC itself; its full
  member-handling behaviour is outside this module's staged source).
  Recorded exactly as the source reads.
- O4 (misc 'N' return has no exam fallback): on the misc multi-select 'N'
  return the code on screen is re-checked by a direct CHAIN to the misc
  master only - the exam-grade check (CHKEXM) that the normal validation
  (CHKMIS) applies is not part of that path, and the chain is attempted
  even when no code is on screen (key zero). As written, a code that is
  only an exam grade number would be rejected with "Misc Code does not
  exist, please check !" on that path, although the same code typed
  directly is accepted; with no code on screen the outcome depends on
  whether the misc master holds a record with number zero (Unable to
  determine - the file definition is not staged). The Cmd 04 block also
  ends with an explicit unlock of the misc working file (UNLK WRKDPT);
  there is no matching unlock of the school working file after Cmd 02
  (recorded as found). Business intent Unable to determine from source
  code.
- O5 (school blank-return existence check only): on the school multi-select
  blank return, a school number on screen is re-checked by a direct CHAIN to
  the school master (existence) only; the SGM527 authorization check is not
  part of that inline path (it is reached separately through CHKSTR on the
  same pass). The 'N' return sets the school flag to 'V'; a later label
  branch tests the flag for 'N' and is therefore not reachable after an 'N'
  return (recorded as found; no functional effect beyond label text).
- O6 (run-at-time component tests): the "minutes" test divides the whole
  HHMMSS value by 100 and compares to 59; the "seconds" test compares the
  whole HHMMSS value to 59. As written, only time values of 59 or less
  numerically (00:00:00 to 00:00:59) pass when a Run at Date is entered.
  The sibling module SPM787 carries the same tests. Recorded exactly as the
  source reads; business intent Unable to determine from source code.
- O7 (future-date rule): the earlier checks "date from must not be after
  today" (error 13) and "date to must not be after today" (error 14) are
  commented out; the 02/02/2009 change replaced them with the active rule -
  a Date To later than today is accepted only when a Run at Date is present
  and the Date To is on or before it (error 13 otherwise, with the date
  fields and the Run at Date field locked).
- O8 (unused message-table entries): error texts 01 ("Please input School
  !"), 06 ("Year/Month must be in YYYYMM format.") and 16 ("Misc Code not
  exist, please check !") are defined but referenced by no active code;
  text 14 is a blank entry; message-table item 50 (a 6-position numeric
  exam-grade field added 11/11/2014) is not used by the active code.
- O9 (no cleanup on accept path): the CL wrapper releases file overrides and
  deletes the working-file members only on the cancel path; the accept path
  ends after MSGJOBQ. Harmless because the batch job references the member
  by name; whether the batch job itself deletes the members afterwards
  cannot be verified (SPM797JQ source not staged). Recorded as found.
- O10 (option 8228 mapping): the CLP comment says option 8228 gives "the
  Name of the JOBQ"; the program stores the option-table field labelled
  alarm-queue-name into the job-queue variable. Recorded as written; the
  resulting physical job queue depends on the MENU16 option-table layout
  (Unable to determine from source code). The CLP also declares &YYMM /
  &YYMMC which are not used.
- O11 (exam constants): the exam-charge identification uses charge type 2
  (Exam) in the school-group relation table and the constant 671 in that
  table's GL account / GL code fields; the department values written are 32
  (exam) and 34 (miscellaneous). The business meaning of 671, 32 and 34 is
  Unable to determine from source code.
- O12 (staged file column shift and comment inventory): the staged
  SPM796.RPG (716 lines) reads as if one leading column was dropped
  relative to standard fixed format: the format character (C/F/E/I/O) sits
  in the 6th staged column and the first operation/comment column in the
  7th, whereas in standard fixed format the format character is in column
  7. All logic in this document was traced on the staged text as it reads;
  in the true fixed format the line meanings are unchanged. In the staged
  text, 175 lines have '*' as the first character of the spec operation
  area (full-line comments such as C*, and commented-out spec lines marked
  C** / C*** - for example the SCHUAL chains and the SCHUAL file spec) and
  0 lines have '-' there. Sequence-area change markers (11012, 12114, |,
  --, and non-printable characters shown as '?') sit in columns 1-5 and
  appear on ACTIVE code lines (for example the active SGM527 calls and the
  active SCHGLRL1 / SGMGRDL2 file specs); they do not comment a line out.
  The CLP comments are /* */ blocks and /**** divider lines.
- O13 (Cmd 03 keyed DO/ENDDO, no internal exit): the Cmd 03 (KC) block is
  written as a keyed DO/ENDDO (a DO ... ENDDO guarded by the Cmd 03 key
  indicator) whose body calls the school multi-selection program (SST632).
  Unlike the Cmd 01 block (same keyed-DO idiom, but with a GOTO out) and
  unlike the Cmd 02 / Cmd 04 blocks (plain IF on the key), the Cmd 03
  block contains no GOTO and does not reset the key indicator, and the
  selector return value is not processed afterwards. As written, the
  selector is therefore called repeatedly for as long as the Cmd 03
  indicator remains set, and the rest of the pass (date, option and
  schedule validation) is reached only if the loop terminates. The
  embedded Business Rules wiki (section 8) describes Cmd 03 at a high
  level as opening the school selection screen; the exact runtime
  behaviour of this construction is Unable to determine from source code
  (no compiler available). Recorded as written.
- O14 ("PRINT ALL RECORDS" label never displayed): when the misc code is
  blank and the multi-select flag is blank, the program assigns the text
  "PRINT ALL RECORDS" to the misc label, but later in the same pass it
  assigns "(Blank = All Misc Code)" under a condition that is also true in
  that case, so the former is immediately overwritten and, as written,
  never reaches the screen. Discrepancy: the embedded Business Rules wiki
  (section 8) states that "PRINT ALL RECORDS" is shown on the first pass;
  the traced code shows it is always replaced by "(Blank = All Misc Code)"
  in the same pass. Recorded as a discrepancy; the code behaviour is as
  traced.

## Appendix A: Dependency Inventory

| Dependency | Used by | Purpose | Availability |
|---|---|---|---|
| SPM796 | SPM796CL | Interactive selection program | Available (SCSRC) - this module, staged |
| SPM796CL | Menu | CL wrapper (auth, working files, job submission) | Available (SCSRC) - this module, staged |
| SPM796FM | SPM796 | Selection screen | Available (staged) |
| SPM797JQ | SPM796CL (SBMJOB) | Batch listing program (job SPM797JQ) | Not found |
| SGM580 | SPM796CL | Program access check | Available (staged, _SUBPROGRAMS) |
| SGM525 | SPM796 | Date validity check | Available (staged, _SUBPROGRAMS) |
| SGM527 | SPM796 | Authorized-school check (active) | Available (staged, _SUBPROGRAMS) |
| SST632 | SPM796 (Cmd 02 / Cmd 03) | Multi-store selection (writes WRKDLC itself) | Available (staged, _SUBPROGRAMS) |
| SPM731 | SPM796 (Cmd 04) | Multi misc-code selection | Not found |
| MBRGET | SPM796CL | Free working-file member name | Available (staged, _SUBPROGRAMS - JDA source) |
| ADDMBR | SPM796CL | Add working-file member (x2) | Available (staged, _SUBPROGRAMS - JDA source) |
| ZAPMBR | SPM796CL (cancel path) | Delete working-file member (x2) | Available (staged, _SUBPROGRAMS - JDA source) |
| MENU16 | SPM796CL | Option 8228 lookup (job queue) | Available (staged, _SUBPROGRAMS) |
| MSGJOBQ | SPM796CL | User job-queue notification | Available (CTLSRC) |
| DAT505 | SPM796 | 8-digit to 6-digit date conversion (schedule) | Available (staged, _SUBPROGRAMS) |
| DAT506 | SPM796 | Year-range check | Available (staged, _SUBPROGRAMS) |
| DAT507 | SPM796 | Date format conversion | Available (staged, _SUBPROGRAMS; CTLSRC utility) |
| DATCHG | SPM796 | Date format conversion | Available (CTLSRC - staged placeholder points to BIBASSRC/CTLSRC) |
| DATGET | SPM796 | System date fetch | Available (CTLSRC - staged placeholder points to BIBASSRC/CTLSRC) |
| DATE10 | SPM796 | Century-inclusive screen date | Available (staged, _SUBPROGRAMS; CTLSRC utility) |
| IDATE | SPM796 | Calendar date validity | Available (staged, _SUBPROGRAMS) |
| MENUCTL | SPM796 | Control lookup at start (fills screen control lines - O1) | Available (CTLSRC; staged .pf, _SUBPROGRAMS) |
| TBLSTR | SPM796 | School master (existence + name + all-schools scan) | Available (staged .pf) |
| SGMMSH | SPM796 | Misc charge master (single-code check + full load) | Not found (file source not staged) |
| SCHGLRL1 | SPM796 | School-group relation (exam groups) | Not found (file source not staged) |
| SGMEXML2 | SPM796 | Exam master by group (exam load) | Not found (file source not staged) |
| SGMGRDL2 | SPM796 | Exam grade detail (exam misc codes) | Not found (file source not staged) |
| SCHUAL | SPM796 (COMMENTED OUT file spec) | Sales team / staff file (via SGM527) | Available (staged .pf) |
| WRKDLC | SPM796 / SPM796CL / SST632 | Per-user school working file | Available (staged .pf, _SUBPROGRAMS) |
| WRKDPT | SPM796 / SPM796CL | Per-user misc working file | Available (staged .pf, _SUBPROGRAMS) |
| MBRROLL | MBRGET | Member-roll tracking (inside MBRGET) | Unable to determine from source code (no staged definition) |

Not-found programs for this module: SPM797JQ (the batch listing program),
SPM731 (multi misc-code selection), SGMMSH (misc charge master), SCHGLRL1
(school-group relation), SGMEXML2 (exam master by group), SGMGRDL2 (exam
grade detail) - none has staged source.

## Appendix B: Source Code Listing

Staged files (01_SOURCE_FILE\SPM796CL_Miscellaneous_Receipt_Listing):

| File | Lines | Role |
|---|---|---|
| SPM796CL.CLP | 102 | CL wrapper |
| SPM796.RPG | 716 | Interactive program (716 total lines; 175 lines with '*' as first operation-area character; see observation O12) |
| SPM796FM.DSPF | 111 | Display file |

Listing note: non-printable bytes in the sequence-number area (columns 1-5)
of the staged text files are shown as '?'. The staged text reads as if one
leading column was dropped relative to standard fixed format (format
character in column 6; see observation O12); the listing is reproduced
exactly as staged.
### SPM796CL.CLP

```cl
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&SUM) TYPE(*CHAR) LEN(1)
             DCL        VAR(&DET) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SPM796')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)

             DCL        VAR(&FDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&TDATE) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&FDATEC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&TDATEC) TYPE(*CHAR) LEN(8)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)


/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(MBRGET) PARM(&MBR)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR)
             CALL       PGM(ADDMBR) PARM('WRKDPT' &MBR)
             OVRDBF     FILE(WRKDLC) MBR(&MBR)
             OVRDBF     FILE(WRKDPT) MBR(&MBR)

             CALL       PGM(SPM796) PARM(&INNBR &KEY1 &FDATE &TDATE +
                          &SUM &DET &XRUNDT &XRUNTM)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END1))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
             CHGVAR     VAR(&FDATEC) VALUE(&FDATE)
             CHGVAR     VAR(&TDATEC) VALUE(&TDATE)
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)

   /* SUBMIT SCHEDULE JOB   */


             /** to submit job as batch job **/

             IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
                          THEN(SBMJOB CMD(CALL PGM(SPM797JQ) +
                          PARM(&INNBRC &FDATEC &TDATEC &SUM &DET +
                          &MBR)) JOB(SPM797JQ) JOBQ(&JOBQ) +
                          SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))


             ELSE       CMD(SBMJOB CMD(CALL PGM(SPM797JQ) +
                          PARM(&INNBRC &FDATEC &TDATEC &SUM &DET +
                          &MBR)) JOB(SPM797JQ) JOBQ(&JOBQ))

             CALL       PGM(MSGJOBQ) PARM('SPM797JQ')

                        GOTO END

 END1:       CALL       PGM(ZAPMBR) PARM('WRKDPT  ' &MBR)
             CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR)
             DLTOVR     FILE(*ALL)

 END:        ENDPGM
```

### SPM796.RPG

```rpg
sH*****************************************************************
    sH*  PROGRAM NAME  :  SPM796                                      *
    sH*  DESCRIPTION   :  Print School Miscellaneous Detail Screen    *
    sH*  DATE WRITTEN  :  12/04/2004                                  *
    sH*  WRITTEN BY    :  TeeCH                                       *
    sH*  PROGRAM NAME  :  SPM796                                      *
    sH*---------------------------------------------------------------*
    sH*  Date Modified :  08/12/2008                                  *
    sH*  Modified By   :  TeeCH                                       *
    sH*  Description   :  Additional printing options.                *
    sH*---------------------------------------------------------------*
    sH*  Date Modified :  02/02/2009                                  *
    sH*  Modified By   :  TeeCH                                       *
    sH*  Description   :  To check schedule date against report print *
    sH*                   date. Allow for future date printing if     *
    sH*                   is before and on schedule run date.         *
    sH*---------------------------------------------------------------*
    sH*  Date   Name   Description                                    *
    sH* 110112  TAYLH  Include check for sales team/staff file for    *
    sH*                user access stores                             *
    sH* 121114  TAYLH  Add Exam Misc charge rec in list for printing  *
    sH*****************************************************************
     FSPM796FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FWRKDLC  UF  E           K        DISK                      A
     FWRKDPT  UF  E           K        DISK                      A
     FSGMMSH  IF  E           K        DISK
     FTBLSTR  IF  E           K        DISK
12114FSCHGLRL1IF  E           K        DISK
  |  FSGMEXML2IF  E           K        DISK
12114FSGMGRDL2IF  E           K        DISK
11012F*SCHUAL IF  E           K        DISK
     C*
    sF*****************************************************************
    sF******Calculation Specifications*********************************
    sF*****************************************************************
     E                    DSC     1   6 45
     E                    ERR     1  20 60               ERROR MESSAGE
12114E                    GRD        50  6 0             ExamGrade#
    sE*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    sI***** Input Specification ***************************************
     I            DS
     I                                        1   60YYMM1
     I                                        1   40INYY1
     I                                        5   60INMM1
    sI** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           XCMDKY  2
     C                     PARM           FDATE
     C                     PARM           TDATE
     C                     PARM           SUM
     C                     PARM           DET
     C                     PARM           XRUNDT           run at date
     C                     PARM           XRUNTM           run at time
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
    sC*
    sC** to retrieve current system date
    sC*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
    sC*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
    sC*
     C                     CALL 'DATCHG'
     C                     PARM QDATE     XNDATE  60       in date
     C                     PARM 'SYS'     XNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           XDATE     PARM 0         OTDATX  60       out date
     C           XCENT     PARM 0         OTCENT  10       out century
    sC*
    sC* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM 0         SYSDAT           With Century
     C*
     C                     Z-ADD0         XXRUND           run at date
     C*                    Z-ADDSYSDAT    XXRUND           run at date
     C                     Z-ADD0         XRUNTM           run at time
     C                     Z-ADDQDATE     XRUNDT           run at date
     C*                    Z-ADD0         XRUNDT           run at date
12114C                     Z-ADD0         WDEPT   30
    sC*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C*Current YYYYMM
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
~    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'00000000'*IN,21
     C                     MOVEA'00000000'*IN,29
     C                     MOVEL*BLANKS   ERROR  60
     C*
    sC*Cmd 01 = Return
     C*
     C   KA                DO
     C                     MOVE 'KA'      XCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
    sI*----------------------------------------------------------------
    sI* Cmd 02 = Select school
    sI*----------------------------------------------------------------
 s    * Multi-Select School
 s    *   Y will be pass back if a/many store/s selected.
     C           *INKB     IFEQ '1'
     C                     CALL 'SST632'
     C                     PARM *BLANK    MTRNUM  1
 s    *
     C           MTRNUM    IFEQ 'Y'
     C                     Z-ADD0         STR#
     C                     MOVE *BLANKS   SDSC
     C                     SETON                     29    write protect
     C                     MOVELDSC,2     SDSC
     C                     ENDIF
     C           MTRNUM    IFEQ 'N'
     C                     SETOF                     29
     C                     MOVEL*BLANKS   SDSC
     C                     MOVE 'V'       MTRNUM
     C                     ENDIF
     C           MTRNUM    IFEQ *BLANK
     C                     SETOF                     29
     C           STR#      IFEQ 0
     C                     SETOF                     29
     C                     MOVELDSC,1     SDSC
     C                     ELSE
     C           STR#      CHAINTBLSTR               96
     C  N96                MOVELSTRNAM    SDSC
     C   96                DO
     C                     MOVELERR,17    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF
    sC*
    sC* Validate entered data
     C  N29                EXSR CHKSTR                     Sch
    sI*
    sI* Cmd 04 = Select Misc Code
 s    * Multi-Select Misc Code
     C           *INKD     IFEQ '1'
     C                     CALL 'SPM731'
     C                     PARM *BLANKS   MISSCD  1
 s    * check if multi-Crse code selected
     C           MISSCD    IFEQ 'Y'
     C                     Z-ADD0         MIS#
     C                     SETON                     30    write protect
     C                     MOVEL*BLANKS   MISDSC
     C                     MOVELDSC,04    MISDSC
     C                     GOTO START
     C                     ENDIF
     C           MISSCD    IFEQ 'N'
     C                     SETOF                     30
     C                     MOVEL*BLANKS   MISDSC
     C                     MOVEL'V'       MISSCD
     C                     ENDIF
     C           MISSCD    IFEQ *BLANK
     C                     SETOF                     30
     C                     MOVEL*BLANKS   MISDSC
     C                     MOVELDSC,03    MISDSC
     C                     ELSE
     C           MIS#      CHAINSGMMSH               94
     C  N94                MOVEL*BLANKS   MISDSC
     C  N94                MOVELSMMDSC    MISDSC
12114C  N94                Z-ADD34        WDEPT
     C   94                DO
     C                     MOVELERR,19    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C                     UNLCKWRKDPT
     C                     ENDIF
    sC*
    sC* Validate entered data
     C  N30                EXSR CHKMIS
     C*
    sI*----------------------------------------------------------------
    sI* Cmd 03 = Select Nisc Code
    sI*----------------------------------------------------------------
     C   KC                DO
     C                     CALL 'SST632'
     C                     PARM *BLANK    MTRNUM  1
     C                     ENDDO
    sC*
     C*Validate Printing Date Range
     C*
     C                     Z-ADD0         ZFRDT   80
     C           FDATE     IFEQ *ZERO
     C                     MOVELERR,9     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     CALL 'DAT507'
     C                     PARM FDATE     INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           ZFRDT     PARM           OTDATE  80        DMY
     C*
    sC*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM FDATE     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,10    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    sC*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM FDATE     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    sC*
    sC* Validate report date from < system date
     C*          ZFRDT     IFGT CURDTE
     C*                    MOVELERR,13    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDIF
    sC*
    sC* Validate report date to
     C                     Z-ADD0         ZTODT   80
     C           TDATE     IFEQ *ZERO
     C                     MOVELERR,11    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C                     CALL 'DAT507'
     C                     PARM TDATE     INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           ZTODT     PARM           OTDATE  80        DMY
     C*
    sC*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM TDATE     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,10    ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
    sC*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM TDATE     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
    sC* Validate report date from > system date
     C*          ZTODT     IFGT CURDTE
     C*                    MOVELERR,14    ERROR
     C*                    SETON                     22
     C*                    GOTO START
     C*                    ENDIF
    sC*
    sC* Validate date to < date from
     C           ZTODT     IFLT ZFRDT
     C                     MOVELERR,12    ERROR
     C                     SETON                     2122
     C                     GOTO START
     C                     ENDIF
     C*
    sC* Validate Misc #
     C           MIS#      IFEQ 0
     C           MISSCD    ANDEQ*BLANK
     C                     MOVELERR,15    MISDSC
     C                     ENDIF
     C*
     C           MIS#      IFEQ 0
     C           MISSCD    ANDNE'Y'
     C           MISSCD    ANDNE'N'
     C                     MOVELDSC,03    MISDSC
     C                     ENDIF
     C*
     C*Check Store
     C*
     C           STR#      IFEQ 0
     C           MTRNUM    ANDEQ*BLANK
     C                     MOVELDSC,01    SDSC
     C                     ENDIF
     C           STR#      IFEQ 0
     C           MTRNUM    ANDEQ'N'
     C                     MOVELDSC,01    SDSC
     C                     ENDIF
    sC*
     C**Validate Printing Options
    sC*
     C           SUM       IFEQ *BLANK
     C           DET       ANDEQ*BLANK
     C                     MOVELERR,7     ERROR
     C                     SETON                     2526
     C                     GOTO START
     C                     ENDIF
    sC*
     C           DET       IFNE *BLANK
     C           DET       ANDNE'X'
     C                     MOVELERR,8     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
    sC*
     C           SUM       IFNE *BLANK
     C           SUM       ANDNE'X'
     C                     MOVELERR,8     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
    sC*
    sC**to skip validation if run at date & time are zero
    sC*
     C           XXRUND    IFEQ 0
     C           XRUNTM    ANDEQ0
     C                     GOTO SKIP
     C                     ELSE
     C                     CALL 'DAT507'
     C                     PARM XXRUND    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    SYMD    80       SCHEDULE DATE
     C                     ENDIF                           xxrund=0
    sC*
    sC**to validate run at date
    sC*
     C           XXRUND    IFEQ 0
     C                     SETON                     27
     C                     MOVELERR,2     ERROR
     C                     GOTO START
     C                     ELSE                            xxrund<>0
    sC*
     C                     Z-ADD0         XRUNCN  10       run at cent
     C                     Z-ADD0         XRUNDT  60       run at date
     C                     CALL 'DAT505'
     C                     PARM 0         XRUNCN           run at cent
     C                     PARM 0         XRUNDT           run at date
     C                     PARM           XXRUND           run at date
    sC*
     C                     CALL 'IDATE'
     C                     PARM           XRUNDT           run at date
     C                     PARM *BLANK    ERRYN   1        error y/n?
     C                     PARM 'SYS'     XNFORM           in format
     C           ERRYN     IFEQ 'Y'
     C                     SETON                     27
     C                     MOVELERR,2     ERROR
     C                     GOTO START
     C                     ENDIF                           erryn='y'
     C                     ENDIF                           xxrund=0
    sC*
    sC**to validate run at date year
    sC*
     C                     CALL 'DAT506'
     C                     PARM           XXRUND           run at date
     C                     PARM *BLANK    XERROR  1        error y/n?
     C                     PARM *BLANK    ERRMSG 34        error msg
     C           XERROR    IFEQ 'Y'
     C                     MOVELERRMSG    ERROR
     C                     SETON                     27
     C                     GOTO START
     C                     ENDIF                           xerror='y'
    sC*
     C                     Z-ADD0         SCHCEN  10       run at cent
     C                     Z-ADD0         SCHDAT  60       run at date
     C                     CALL 'DATCHG'
     C                     PARM XRUNDT    XNDATE           in date
     C                     PARM 'SYS'     XNFORM           in format
     C                     PARM 'YMD'     OTFORX           out format
     C           SCHDAT    PARM 0         OTDATX           out date
     C           SCHCEN    PARM 0         OTCENT           out century
    sC*
    sC**to validate run at date <= current date
    sC*
     C           SCHCEN    IFLT XCENT
     C                     SETON                     27
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen<xcent
    sC*
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDLTXDATE
     C                     SETON                     27
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    sC*
    sC**to validate run at time
    sC*
     C           XRUNTM    IFEQ 0
     C                     SETON                     28
     C                     MOVELERR,4     ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm=0
    sC*
     C           XRUNTM    IFLT 0
     C           XRUNTM    ORGT 235959
     C                     SETON                     28
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           xruntm<0
    sC*
     C           XRUNTM    DIV  100       XMINUT  20       minutes
     C                     Z-ADDXRUNTM    XSECND  20       seconds
    sC*
     C           XMINUT    IFGT 59
     C                     SETON                     28
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
    sC*
     C           XSECND    IFGT 59
     C                     SETON                     28
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           xsecnd>59
    sC*
     C                     TIME           QTIME   60       system time
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDEQXDATE
     C           XRUNTM    ANDLTQTIME
     C                     SETON                     28
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    sC*
    ~C           SKIP      TAG
     C           ZTODT     IFGT CURDTE
     C           SYMD      ANDEQ0
     C                     MOVELERR,13    ERROR
     C                     SETON                     212227
     C                     GOTO START
     C                     ELSE
     C*
     C           ZTODT     IFGT CURDTE
     C           ZTODT     ANDGTSYMD
     C                     MOVELERR,13    ERROR
     C                     SETON                     212227
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF
    sC*
     C  NKG                GOTO START
     C*                                                                -----
     C                     MOVE 'KG'      XCMDKY
     C*                                                                -----
     C                     EXSR WRTDTA
     C*                                                                -----
~    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
      *****************************************************************
      * CHKSTR - validates if store number entered exist in TBLSTR
      *****************************************************************
     C           CHKSTR    BEGSR
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INNUMB
     C                     KFLD           STRNUM
     C*
     C                     MOVEL*BLANK    SDSC
     C           STR#      IFEQ *ZEROS
     C           MTRNUM    IFEQ 'Y'
     C                     MOVELDSC,2     SDSC
     C                     ELSE
     C                     MOVELDSC,1     SDSC
     C                     ENDIF
     C                     ELSE
     C           STR#      CHAINTBLSTR               99
     C           *IN99     IFEQ '1'
     C                     MOVE ERR,17    ERROR
     C                     SETON                     24
     C                     GOTO START
     C                     ELSE
     C                     MOVELSTRNAM    SDSC
     C*
11012C                     MOVEL*BLANK    OUTCDA
  |  C                     CALL 'SGM527'
  |  C                     PARM INNUMB    QNUSR#  50        User#
  |  C                     PARM STR#      QTRNUM  30        SchoolCde
  |  C                     PARM           OUTCDA  1         Y-OK,N-Err
  |  C           OUTCDA    IFNE 'Y'
  |  C***        KEYSTR    CHAINSCHUAL               98
  |  C*          *IN98     IFEQ '0'
  |  C*                    SETOF                     24
11012C***                  ELSE
   | C                     MOVE ERR,18    ERROR
   | C                     SETON                     24
   | C                     GOTO START
   --C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
      *****************************************************************
      * WRTDTA - write selections to their respective workfile if
      *            applicable.
      *****************************************************************
     C           WRTDTA    BEGSR
      * Write selected store to the workfile WRKDLC
     C           *IN29     IFNE '1'
     C           STR#      IFNE 0
     C                     MOVE 'Y'       MTRNUM
     C                     Z-ADDSTR#      WSTORE
     C           STR#      CHAINWRKDLC               99
     C           *IN99     IFEQ '1'
     C                     WRITERWRKDLC
     C                     ENDIF
     C                     ENDIF
     C*
     C           STR#      IFEQ 0
     C                     MOVE 'Y'       MTRNUM
     C           *LOVAL    SETLLTBLSTR
     C                     READ TBLSTR                   98
     C           *IN98     DOWEQ'0'
11012C                     MOVEL*BLANK    OUTCDA
  |  C                     CALL 'SGM527'
  |  C                     PARM INNUMB    QNUSR#  50        User#
  |  C                     PARM STRNUM    QTRNUM  30        SchoolCde
  |  C                     PARM           OUTCDA  1         Y-OK,N-Err
  |  C           OUTCDA    IFEQ 'Y'
  |  C**         KEYSTR    CHAINSCHUAL               97
11012C**         *IN97     IFEQ '0'
     C           STRNUM    CHAINWRKDLC               99
     C           *IN99     IFEQ '1'
     C                     Z-ADDSTRNUM    WSTORE
     C                     WRITERWRKDLC
     C                     ENDIF
     C                     ENDIF
     C                     READ TBLSTR                   98
     C                     ENDDO
     C                     ENDIF
     C                     ENDIF                            *IN22
     C*
      * Write selected store to the workfile WRKDPT
     C           *IN30     IFNE '1'
     C           MIS#      IFNE 0
     C                     MOVE 'Y'       MISSCD
12114C                     Z-ADDWDEPT     IDEPT
     C                     Z-ADDMIS#      ASNUM
     C           MIS#      CHAINWRKDPT               99
     C           *IN99     IFEQ '1'
     C                     WRITERWRKDPT
     C                     ENDIF
     C                     ENDIF
     C*
     C           MIS#      IFEQ 0
     C           MISSCD    ANDNE'Y'
     C                     MOVE 'Y'       MISSCD
     C           *LOVAL    SETLLSGMMSH
     C                     READ SGMMSH                   98
     C           *IN98     DOWEQ'0'
12114C                     Z-ADD34        IDEPT
     C                     Z-ADDSMMNUM    ASNUM
     C                     WRITERWRKDPT
     C                     READ SGMMSH                   98
     C                     ENDDO
12114C                     EXSR GETEXM
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
      *****************************************************************
12114 * CHKEXM - Chk Exam grade code under misc charges
      *****************************************************************
     C           CHKEXM    BEGSR
     C                     MOVEL*BLANK    MISDSC
     C                     Z-ADD2         WBCH#   20       Exam =2
     C           WBCH#     SETLLSCHGLRL1
     C           WBCH#     READESCHGLRL1                 55
     C           *IN55     DOWEQ'0'
     C           SGLDM2    IFEQ 671
     C           SGLCM2    OREQ 671
     C                     Z-ADDSGLNUM    WGLNUM  60
     C                     ENDIF
     C           WGLNUM    SETLLSGMEXML2
     C           WGLNUM    READESGMEXML2                 56
     C           *IN56     DOWEQ'0'
     C           SXMNUM    SETLLSGMGRDL2
     C           SXMNUM    READESGMGRDL2                 57
     C           *IN57     DOWEQ'0'
     C           MIS#      IFEQ SXMGNU
     C                     MOVELSXMGDS    MISDSC
     C                     SETON                     15
     C                     GOTO ENDCHK
     C                     ENDIF
     C           SXMNUM    READESGMGRDL2                 57
     C                     ENDDO
     C           WGLNUM    READESGMEXML2                 56
     C                     ENDDO
     C           WBCH#     READESCHGLRL1                 55
     C                     ENDDO
12114C           ENDCHK    ENDSR
      *****************************************************************
12114 * GETEXM - Load Exam grade code under misc charges
      *****************************************************************
     C           GETEXM    BEGSR
     C                     Z-ADD2         WBCH#   20       Exam =2
     C           WBCH#     SETLLSCHGLRL1
     C           WBCH#     READESCHGLRL1                 55
     C           *IN55     DOWEQ'0'
     C           SGLDM2    IFEQ 671
     C           SGLCM2    OREQ 671
     C                     Z-ADDSGLNUM    WGLNUM  60
     C                     ENDIF
     C           WGLNUM    SETLLSGMEXML2
     C           WGLNUM    READESGMEXML2                 56
     C           *IN56     DOWEQ'0'
     C           SXMNUM    SETLLSGMGRDL2
     C           SXMNUM    READESGMGRDL2                 57
     C           *IN57     DOWEQ'0'
12114C                     Z-ADD32        IDEPT
     C                     Z-ADDSXMGNU    ASNUM
     C                     WRITERWRKDPT
     C           SXMNUM    READESGMGRDL2                 57
     C                     ENDDO
     C           WGLNUM    READESGMEXML2                 56
     C                     ENDDO
     C           WBCH#     READESCHGLRL1                 55
     C                     ENDDO
12114C                     ENDSR
 s    *****************************************************************
 s    * CHKMIS - validates if Misc Code exist in SGMMSH
 s    *****************************************************************
     C           CHKMIS    BEGSR
     C*
     C                     MOVEL*BLANK    MISDSC
     C           MIS#      IFEQ *ZEROS
     C           MISSCD    IFEQ 'Y'
     C                     MOVELDSC,04    MISDSC
     C                     ELSE
     C                     MOVELDSC,03    MISDSC
     C                     ENDIF
     C                     ELSE
     C           MIS#      IFNE *ZERO
     C           MIS#      CHAINSGMMSH               99
     C           *IN99     IFEQ '1'
12114C                     SETOF                     15
12114C                     EXSR CHKEXM
12114C   15                Z-ADD32        WDEPT   30
12114C  N15                DO
12114C                     Z-ADD0         WDEPT
     C                     MOVELERR,19    ERROR
     C                     SETON                     23
     C                     GOTO START
12114C                     ENDDO                           Do N15
     C                     ELSE
12114C                     Z-ADD34        WDEPT
     C                     MOVELSMMDSC    MISDSC
     C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
     C*=====================================================================
     C*
     O* T A B L E S
     O*=====================================================================
** DSC
(Blank = all schools)                                       01
(Selected authorised schools)                               02
(Blank = All Misc Code)                                     03
(Selected MULTIPLE Misc Code)                               04
** ERR
     Please input School !                                          01
                Invalid Run at Date entered.                        02
         Run at Date cannot be before Current Date.                 03
   Run at Time can only be 0 if the Run at Date is blank.           04
               Invalid Run at Time entered.                         05
   Year/Month must be in YYYYMM format.                             06
                Please Select at least one option !                 07
                Please Select by 'X' only !                         08
   Date from must not be blank !                                    09
   Invalid Date !                                                   10
   Date to must not be blank !                                      11
   Date To must be later than Date From !                           12
   Date To not allowed for date Later than Schedule Date!           13
                                                                    14
 PRINT ALL RECORDS                                                  15
   Misc Code not exist, please check !                              16
   School selected does not exist.                                  17
   You are not authorised to access this school.                    18
   Misc Code does not exist, please check !                         19
```

### SPM796FM.DSPF

```dspf
A*%%TS  SD  20090703  083909  TEECH       REL-V5R4M0  5722-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    sA*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20090703  083909  TEECH       REL-V5R4M0  5722-WDS
     A                                      CF01
     A                                      CF07
     A                                      CF02
     A                                      CF04
     A                                  1  2'SPM796'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18' Miscellaneous Receipt Listing Pri-
     A                                      nting '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  4 14'To Print Miscellaneous Listing For'
     A                                      DSPATR(UL)
     A                                      COLOR(GRN)
     A                                  6 15'Date From.:'
     A                                      COLOR(WHT)
     A                                 17 15'Run at Date.........:'
     A                                      COLOR(WHT)
     A                                 18 15'Run at Time.........:'
     A                                      COLOR(WHT)
     A                                 17 48'(dd/mm/yyyy)'
     A                                      COLOR(WHT)
     A                                 18 48'(hh:mm:ss)'
     A                                      COLOR(WHT)
     A            XXRUND         8Y 0B 17 37
     A  27                                  DSPATR(RI)
     A  27                                  DSPATR(UL)
     A  27                                  DSPATR(PC)
     A                                      EDTWRD('  /  /    ')
     A            XRUNTM         6Y 0B 18 37
     A  28                                  DSPATR(RI)
     A  28                                  DSPATR(UL)
     A  28                                  DSPATR(PC)
     A                                      EDTWRD('  :  :  ')
     A                                 12 15'Printing Options  (X)'
     A                                      DSPATR(UL)
     A                                      COLOR(GRN)
     A            DET            1A  B 13 15
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A            SUM            1A  B 14 15
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                 13 18'Detail Miscellaneous Listing'
     A                                      COLOR(BLU)
     A                                 14 18'Summary Miscellaneous Listing'
     A                                      COLOR(PNK)
     A                                 16 15'To Schedule Running Of Report'
     A                                      DSPATR(UL)
     A                                      COLOR(GRN)
     A                                 22 30'X = To Select Option'
     A                                      COLOR(BLU)
     A            FDATE          8Y 0B  6 27EDTWRD('  /  /    ')
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                  6 39'To.:'
     A                                      COLOR(WHT)
     A            TDATE          8Y 0B  6 44EDTWRD('  /  /    ')
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                  8 15'Misc Code.:'
     A                                      COLOR(WHT)
     A                                 10 15'School....:'
     A                                      COLOR(WHT)
     A            MIS#           6Y 0B  8 27EDTCDE(Z)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A  30                                  DSPATR(ND)
     A N30                                  DSPATR(UL)
     A  30                                  DSPATR(PR)
     A            MISDSC        40A  O  8 34
     A N30                                  DSPATR(UL)
     A                                      COLOR(PNK)
     A            STR#           3Y 0B 10 27EDTCDE(Z)
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A  29                                  DSPATR(ND)
     A N29                                  DSPATR(UL)
     A  29                                  DSPATR(PR)
     A            SDSC          35A  O 10 31
     A N29                                  DSPATR(UL)
     A                                 23  2'Cmd 02 = Select School'
     A                                      COLOR(PNK)
     A                                 23 30'Cmd 04 = Select Misc Code'
     A                                      COLOR(YLW)
```
