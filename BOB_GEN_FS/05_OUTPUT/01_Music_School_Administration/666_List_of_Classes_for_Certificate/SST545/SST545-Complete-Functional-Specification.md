# SST545 -- List of Classes for Certificate

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S666 |
| Menu name | List of Classes for Certificate |
| Entry program (CLP) | SST545CL |
| Interactive program | SST545 |
| Display file | SST545FM (used by the RPG as SST545FMCF) |
| Batch report program | SST546 (submitted under job name SST536; source not staged) |
| Source staged folder | 01_SOURCE_FILE\SST545CL_List_of_Classes_for_Certificate |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component graph | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A, subsection 2.1 |

Images are intentionally not rendered in this document pass; the mermaid
sources above are the authoritative diagram content.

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
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

This module implements the "List of Classes for Certificate" menu option
(S666). A user opens a single selection screen and specifies the criteria
for a class listing used in certificate production:

- a one-character **certificate type** (mandatory, validated against the
  shared code table key SGUCTY, steppable with '?');
- a **printing year/month** in YYYYMM form (mandatory, must form a real
  calendar month and fall inside the configured year range);
- an optional **school/store number** (0 = all schools; validated against
  the store master; Cmd 03 opens a store search);
- an optional **course unit short name** (blank = all units; validated
  against the course unit master and must belong to the chosen certificate
  type; Cmd 04 opens a course unit search).

On Cmd 07 (Accept Print) with every check satisfied, the interactive
program hands the four selections back to the CL controller, which submits
the batch class-list print program **SST546** as job **SST536** on the job
queue named by system option 8228, then shows the shared job-queued
confirmation (MSGJOBQ). Cmd 01 cancels without submitting anything.

The module writes no data: every file it touches is read-only, and the
selection reaches the batch job purely as SBMJOB parameters. The batch
program SST546 is **not staged**, so the class listing's content, layout,
destination and school scoping are Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST545CL.CLP | 53 | CL controller: job-queue lookup, screen driver, SBMJOB, confirmation |
| SST545.RPG | 280 | OPM RPG selection program (header: "Printing Class Listing For Certificate", written 11/07/2002 by TeeCH) |
| SST545FM.DSPF | 73 | Display file, single record format SCRN1 (24x80) |

Staged support definitions read for verification: MENUCTL.pf, TBLSTR.pf,
SGMCCU.pf, SGMCCUL1.lf, TBLFLD.pf, and the sources of DATE10, DAT506,
DAT507, SGM525, TBLF03, TBLF04, SGM551, MENU16, MSGJOBQ (see Appendix A).

### 1.2 Scope

In scope: everything provable from the three staged members and the staged
definitions/callers of their dependencies.

Out of scope / not determinable: the batch program SST546 (not staged);
the store search utility TBL009 (staged only as a 3-line placeholder -- its
interface is proven from this program's call site, its internals are not);
the live values of the code table rows (SGUCTY), option 8228 and the
DAT506 year-range options rows; the menu option number under which the
calling menu presents this program.

## 2. Program Overview

### 2.1 SST545CL.CLP (CL controller, 53 lines)

Flow (line numbers from the staged member):

1. Lines 4-22: declare working variables -- selection values (&INNBR dec
   5 0 constant 0, &KEY, &CTYPE, &CYYMM dec 6 0, &WTRNUM dec 3 0,
   &WGUSNM), text conversions (&INNBRC, &CYYMMC, &WTRNUC), MENU16
   parameter block (&CTLQS..&CTLQAL) and &JOBQ. &MBR, &MBR1 and &INNBRC
   are declared but never used.
2. Lines 26-33: resolve the print job queue -- CHGVAR &CTLQS 8228,
   CALL MENU16 with the option-number block, take the "all jobs" return
   value &CTLQAL into &JOBQ.
3. Lines 36-39: CALL SST545 PARM(&INNBR &KEY &CTYPE &CYYMM &WTRNUM
   &WGUSNM) -- run the selection screen.
4. Line 41: IF &KEY *EQ 'KA' (user cancelled) THEN GOTO END -- no job.
5. Lines 43-44: convert &CYYMM and &WTRNUM to text (&CYYMMC, &WTRNUC).
6. Lines 46-49: SBMJOB CMD(CALL PGM(SST546) PARM(&CTYPE &CYYMMC &WTRNUC
   &WGUSNM)) JOB(SST536) JOBQ(&JOBQ) -- note the job name (SST536) does
   not match the program name (SST546); no scheduling, hold or message-
   delivery attributes are used.
7. Line 51: CALL MSGJOBQ PARM('SST546') -- job-queued confirmation.
8. Line 53: END: ENDPGM.

Authorization: the controller calls **no** access-check program (no
SGM580, no GETUSR, no RTVUSRPRF). This is the module's auth pattern: none.

### 2.2 SST545.RPG (OPM RPG selection program, 280 lines)

| Area | Lines | Content |
|---|---|---|
| Header comment | 1-6 | Program name, description "Printing Class Listing For Certificate", date 11/07/2002, author TeeCH |
| F-specifications | 7-10 | SST545FMCF E WORKSTN; MENUCTL IF E DISK UC; TBLSTR IF E K DISK; SGMCCUL1 IF E K DISK |
| E-specification | 15 | ERR: extension table, 15 records x 60 positions (only 10 used, items 01-10) |
| SDS | 17-22 | QPROG, QPARMS, QJOBN (job name), QUSER (user profile) -- QJOBN/QUSER are never referenced by any later statement |
| Work fields | 24-27 | TEMDAT/TEMMM/TEMDD date overlay |
| *ENTRY PLIST | 30-36 | INNUMB 5 0, CMDKEY 2, CTYPE, CYYMM, WTRNUM, WGUSNM |
| Startup | 38-58 | OPEN-CHAIN(key '1', indicator 99 -- result unused)-CLOSE MENUCTL; CALL DATE10 into SYSDAT; TIME into TTIME; DAT507 (DMY to YMD) on SYSDAT into CURDTE; CURYM = current YYYYMM |
| Main loop | 60-217 | START TAG (60) / END TAG (217); EXFMT SCRN1 (62); MOVEA '000000' to indicators 21-26 (63); ERROR blanked (64); Cmd 01 handler (68-71); Cmd 03 handler (75-86); Cmd 04 handler (93-103); validation chain (108-211); Cmd 07 gate (213-215) |
| GETTYP subroutine | 224-240 | TBLF04 lookup of the certificate type description (table key SGUCTY) into CERTXT |
| GETDSC subroutine | 244-264 | CHAIN SGMCCUL1 on the course unit short name; certificate-type match check into WGUDSC |
| O-specification | 267-280 | Extension-table records: the 10 error messages listed in section 17 |

Encoding note: the staged member carries non-ASCII mark bytes -- 41 marks
(0x9A) in column 5, all on column-7 comment lines, and 2 marks (0x98) in
column 1 on the two active lines 60 (START TAG) and 217 (END TAG). The
column-1 marks are on active code and are reported in section 23; the
Appendix B listing renders every non-ASCII byte as '?'.

### 2.3 SST545FM.DSPF (display file, 73 lines)

Single record format SCRN1, 24x80 *DS3, CHGINPDFT(CS), file-level PRINT
keyword present (print data not used -- see section 23). Function keys
CF01, CF03, CF04, CF07. Fields, constants and indicator-driven attributes
are itemized in section 14.

## 3. Functional Specification

### 3.1 Purpose

Collect and validate a class-listing request (certificate type, printing
year/month, optional school/store, optional course unit) for certificate
production and submit the batch print program SST546 with exactly those
four selections.

### 3.2 Selection screen

Title: "Printing List Of Classes For Certi-ficate" (constant split across
two DDS lines, displayed as one phrase at row 2 column 18). Program
reference 'SST545' at row 1 column 2, system date (dd/mm/yyyy) at row 1
column 70, a "Time.:" label at row 2 column 63 with a time position that
no staged statement fills. Entry fields (all left-label style):

| Row | Label | Field | Format |
|---|---|---|---|
| 5 | Certificate Type.: | CTYPE (1A) + red '?' hint at col 37 + description CERTXT (pink, 35A) | mandatory code |
| 7 | Printing YYYYMM..: | CYYMM (6Y 0, EDTCDE Z) | mandatory YYYYMM |
| 9 | School/Store.....: | WTRNUM (3Y 0, EDTCDE Z) + name WTRNAM (40A) | 0 = ALL SCH |
| 11 | Course Unit Code.: | WGUSNM (8A) + description WGUDSC (blue, 40A) | blank = ALL CRSE |

Error line: ERROR (60A) at row 20 column 11, highlighted and blinking.
Command help: 'Cmd 01 = Return' (22,2), 'Cmd 03 = Srch School' (22,26),
'Cmd 04 = Srch Course Unit' (22,55), 'Cmd 07 = Accept Print' (23,2 red).

### 3.3 User commands

| Key | Meaning | Effect |
|---|---|---|
| Enter | validate | runs the full validation chain, re-displays (unless accept) |
| Cmd 01 | Return | CMDKEY = 'KA', program returns; controller ends without submitting |
| Cmd 03 | Srch School | store search (TBL009); picked number copied back and name fetched; then falls through into the full validation chain |
| Cmd 04 | Srch Course Unit | course unit search (SGM551); picked code copied and validated by GETDSC; always returns straight to the screen (line 102 GOTO START; the END at line 103 only closes the command loop) |
| Cmd 07 | Accept Print | after a validation-clean pass, CMDKEY = 'KG' and the program returns the selections |

### 3.4 What the module does with the selections

Nothing is stored. The four PLIST parameters carry the selections back to
the controller, which converts the year/month and school number to text
and submits: CALL PGM(SST546) PARM(certificate type, printing YYYYMM text,
school number text (0 = all), course unit code (blank = all)) under job
name SST536 on the option-8228 queue, then announces via MSGJOBQ('SST546').

### 3.5 Cancel behaviour

Cmd 01 sets CMDKEY 'KA' (lines 68-71); controller line 41 branches to
END. No job is submitted; there are no work files to clean up because the
module creates none.

## 4. Logical Application Structure

### 4.1 CL controller SST545CL (step sequence)

```
declare variables
JOBQ := MENU16(option 8228).all-jobs-value
CALL SST545 (INNUMB=0, KEY, CTYPE, CYYMM, WTRNUM, WGUSNM)
IF KEY = 'KA' -> END                      (cancel)
CYYMMC := text(CYYMM); WTRNUC := text(WTRNUM)
SBMJOB CALL PGM(SST546) PARM(CTYPE, CYYMMC, WTRNUC, WGUSNM)
     JOB(SST536) JOBQ(JOBQ)
CALL MSGJOBQ('SST546')
END
```

### 4.2 Interactive program SST545 (structure)

```
*ENTRY PLIST (INNUMB, CMDKEY, CTYPE, CYYMM, WTRNUM, WGUSNM)
OPEN / CHAIN('1',99 -- result unused) / CLOSE MENUCTL
SYSDAT := DATE10();  TIME TTIME
CURDTE := DAT507(SYSDAT, DMY -> YMD);  CURYM := left-6 of CURDTE
START TAG:
    EXFMT SCRN1
    zero indicators 21-26; blank ERROR
    IF Cmd 01: CMDKEY='KA'; GOTO END
    IF Cmd 03: TBL009(school number) -> copy back, CHAIN TBLSTR (89)
               for name (blank the name when 89)  [falls through]
    IF Cmd 04: SGM551(0, WGUSNM) -> blank: GOTO START
               else copy code, EXSR GETDSC, GOTO START
    validate CTYPE: blank -> ERR07 lock25 GOTO START
               '?' -> TBLF03('SGUCTY') next value (blank if none)
               EXSR GETTYP; not found -> ERR08 lock25 GOTO START
    validate CYYMM: zero -> ERR01 lock26 GOTO START
               first-of-month date -> DAT507 YMD->DMY
               SGM525 invalid -> ERR04 lock26 GOTO START
               DAT506 out of range -> utility message lock26 GOTO START
               (DAT506 repeated identically at lines 178-186)
    validate WTRNUM: <>0 -> CHAIN TBLSTR (98); not found -> ERR06 lock21
               GOTO START; found -> WTRNAM := STRNAM
               = 0 -> WTRNAM := 'ALL SCH '
    validate WGUSNM: blank -> WGUDSC := 'ALL CRSE'
               (mandatory-check ERR09/lock23 commented out, lines 206-208)
               else EXSR GETDSC (chain SGMCCUL1; type mismatch -> ERR10
               lock23 GOTO START; not found -> ERR05 lock23 GOTO START)
    IF not Cmd 07: GOTO START
    CMDKEY := 'KG'
END TAG:  SETON LR / RETRN
GETTYP:   TBLF04('SGUCTY', CTYPE) -> CERTXT when found, else blank
GETDSC:   blank WGUDSC; CHAIN SGMCCUL1 on WGUSNM (99)
          found: SGUCTY = CTYPE -> WGUDSC := SGUDSC
                 else ERR10 lock23 GOTO START
          not found: ERR05 lock23 GOTO START
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Menu invokes SST545CL. There is no access-check call; entry rests on
   the calling menu and IBM i object authority.
2. The controller reads the print job queue name from system option 8228
   (MENU16) and calls the selection program.
3. The selection program opens and chains the menu control record (result
   unused), gets the system date (DATE10, with century) and converts it
   for display; the screen shows the date, title, four entry fields and
   command help.
4. The user fills the criteria, optionally using '?' in Certificate Type
   (steps through the code table values), Cmd 03 (store search) and Cmd
   04 (course unit search). Descriptions appear beside each accepted
   value; school 0 shows "ALL SCH ", blank unit shows "ALL CRSE".
5. Each pass runs the validation chain: certificate type (blank, then
   validity via the code table), printing year/month (blank, calendar
   validity via SGM525, year range via DAT506 -- twice), school existence
   (TBLSTR), course unit existence and certificate-type membership
   (SGMCCUL1). The first failure shows its message on the red-blink
   error line, locks the field (reverse image, cursor positioning) and
   re-displays.
6. Cmd 01 exits with 'KA' -- nothing submitted. Cmd 07 after a clean pass
   exits with 'KG' and the four selections.
7. The controller converts the numerics to text, submits SST546 as job
   SST536 on the option-8228 queue with the four parameters, and shows
   the job-queued confirmation (MSGJOBQ 'SST546').
8. The batch job produces the class listing -- content, layout,
   destination and school scoping: Unable to determine from source code
   (SST546 not staged).

### 5.2 Process Flow Diagram (fig1)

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

## 6. Decision Logic

### 6.1 Command-key dispatch (after each EXFMT)

| Condition (indicator) | Handler | Destination |
|---|---|---|
| KA (Cmd 01) | CMDKEY := 'KA' (line 69) | GOTO END -- return to controller, cancel |
| KC (Cmd 03) | TBL009 store search (75-86) | falls through to the validation chain |
| KD (Cmd 04) | SGM551 course unit search (93-103) | always GOTO START (cancel, or after GETDSC) |
| KG (Cmd 07) | CMDKEY := 'KG' (line 215) | falls to END TAG -- return to controller, accept |
| none of the above | validation chain then NKG GOTO START (213) | re-display |

### 6.2 Validation order and first-failure semantics

The chain runs on every pass (including after Cmd 03) in this order:
CTYPE blank -> CTYPE validity (with '?' stepping first) -> CYYMM zero ->
CYYMM calendar -> CYYMM year range -> CYYMM year range (repeat) ->
WTRNUM existence (when non-zero) -> WTRNUM zero display -> WGUSNM blank
display / GETDSC. Any failure does MOVEL ERR,n ERROR + SETON lock
indicator + GOTO START, so only the first failing rule is reported per
pass. Accept (KG) is therefore reached only after a pass with zero
failures.

### 6.3 '?' certificate-type stepping

CTYPE = '?' (line 114) calls TBLF03 with table name 'SGUCTY' and a blank
starting value; the utility returns the next table value, which becomes
the new CTYPE (blank when the utility returns blank). The new value then
runs the normal validity check (GETTYP / TBLYN) in the same pass.

### 6.4 Accept gate

Line 213: NKG GOTO START -- unless Cmd 07 was pressed on this pass, the
loop always re-displays. Line 215 sets CMDKEY 'KG' only on the clean
Cmd 07 pass.

## 7. State Transitions

The screen cycles through a small set of states; every transition is
driven by the indicator group 21-26, which is zeroed (MOVEA '000000' to
*IN,21) at the top of each pass.

| State | Entry condition | Screen evidence | Exit |
|---|---|---|---|
| Initial display | first EXFMT | blank entries, date shown, no locks | Enter or a command key |
| School locked | school not found (ind 21) | WTRNUM reverse image + cursor position | corrected or Cmd 01 |
| Course unit locked | unit blank-mandatory never occurs (check commented out); unit not found or type mismatch (ind 23) | WGUSNM reverse image + cursor position | corrected or Cmd 01 |
| Certificate type locked | blank or invalid type (ind 25) | CTYPE reverse image + cursor position | corrected or Cmd 01 |
| Year/month locked | zero, invalid month, or out of year range (ind 26) | CYYMM reverse image + cursor position | corrected or Cmd 01 |
| Accept | clean Cmd 07 pass | screen closes | CMDKEY 'KG', program return |
| Cancel | Cmd 01 at any time | screen closes | CMDKEY 'KA', program return |

Attributes for "underline/protect/hidden" pairs driven by indicators 22
and 24 exist in the display file but indicators 22/24 are never set on by
the program -- those visual states are unreachable (see section 23).

## 8. Business Rules (full standalone Business Rules Wiki embedded)

> The following is SST545-Business-Rules-Wiki.md embedded verbatim, in full.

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

## 9. User Stories (full standalone User Stories embedded)

> The following is SST545-User-Stories.md embedded verbatim, in full.

# List of Classes for Certificate

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the List of
Classes for Certificate module (SST545CL/SST545) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | List of Classes for Certificate (S666) |
| Primary Program | SST545 |
| Controller | SST545CL |
| Batch report generator | SST546 (submitted as job name SST536; source not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Examinations / Certificates |
| Primary Users | School administration users (no in-program access check in the staged controller) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST545CL.CLP, SST545.RPG, SST545FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (no entry access-check program in this module) |
| Epic 2: Choosing the Criteria | US-002, US-003 | Certificate type, printing year/month |
| Epic 3: Narrowing the Scope | US-004, US-005 | Optional school/store and course unit filters, with search help |
| Epic 4: Accepting or Cancelling | US-006 | Accept after full validation, or cancel |
| Epic 5: Job Submission | US-007 | Controller submission of the batch class-list job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"List of Classes for Certificate" (S No 666; option number not confirmed
from source). Unlike most sibling modules, the staged controller calls no
access-check program: entry is governed by the calling menu and by IBM i
object authority only.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SST545CL |

---

## Epic 1: Access

---

### US-001 | Open the Class Listing for Certificate Selection Screen

**As a** school administration user,
**I want to** open the "Printing List Of Classes For Certificate" screen,
**so that** I can arrange the class listing that certificate production
needs.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then the screen opens directly:
  the staged controller performs no user-group/level access check (no
  SGM580, no GETUSR call exists in it); access rests on the menu and object
  authority.
- Given the screen opens, then it shows the program reference 'SST545', the
  title "Printing List Of Classes For Certificate", the current system date,
  the four entry fields (Certificate Type with a red '?' prompt, Printing
  YYYYMM, School/Store, Course Unit Code), the error line, the two control
  lines and the command help lines.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection; the menu control record read
  at start fills the two control lines, and the "Time.:" position is not fed
  by any staged statement (its displayed value is Unable to determine from
  source code).

**Business Rules Covered:** BR-001 (no entry access check), BR-018 (nothing
is printed or written by this module) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** List of Classes for Certificate -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Printing List Of
Classes For Certificate')

Header row 1 shows the program reference 'SST545' at column 2, a control
line at column 18, "Date.:" at column 63 and the current system date at
column 70 (dd/mm/yyyy display). Row 2 shows the title at column 18,
"Time.:" at column 63 and a time position at column 70. Command labels:
'Cmd 01 = Return' (row 22 col 2), 'Cmd 03 = Srch School' (row 22 col 26),
'Cmd 04 = Srch Course Unit' (row 22 col 55), 'Cmd 07 = Accept Print'
(row 23 col 2, red). The error line is at row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Certificate Type

**As a** school administration user,
**I want to** choose the certificate type whose classes are to be listed,
with help finding a valid value,
**so that** the listing is produced for the right kind of certificate.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Certificate Type blank and press Enter or Cmd 07, then
  "Certificate Type must not be blank !" is shown and the field is locked
  until I enter a value.
- Given I type '?' in the Certificate Type field, then the field is replaced
  with the next value from the certificate type table, so I can step through
  the valid types.
- Given the type I enter is not in the certificate type table, then
  "Certificate Type not valid !" is shown and the field is locked.
- Given the type is valid, then its description is displayed beside the
  field, and the type is carried into the accepted selection.

**Business Rules Covered:** BR-002, BR-003 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** selection screen (green-screen title: 'Printing List Of Classes
For Certificate'). "Certificate Type.:" label at row 5, column 16; the
one-character type field at row 5, column 35; the red '?' prompt character at
row 5, column 37; the certificate type description (35 characters, pink) at
row 5, column 39.

---

### US-003 | Choose the Printing Year and Month

**As a** school administration user,
**I want to** enter the year and month whose classes are to be listed,
**so that** the listing covers exactly the certificate period I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Printing YYYYMM field zero and press Enter or Cmd 07,
  then "Student YYYYMM From must not be blank !" is shown (the message
  table's legacy wording) and the field is locked.
- Given I enter a value that cannot form a real calendar month (for example
  a month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a valid year/month, then it is accepted and, on Accept, is
  passed to the class-list job as the printing period.

**Business Rules Covered:** BR-004, BR-005, BR-006 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** selection screen. "Printing YYYYMM..:" label at row 7, column 16
with the six-digit year/month field at row 7, column 35 (zero-suppressed
numeric).

---

## Epic 3: Narrowing the Scope

---

### US-004 | Narrow the Listing to One School or Store

**As a** school administration user,
**I want to** restrict the listing to one school/store -- or leave it at all
schools -- with search help,
**so that** the class list covers exactly the outlets I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the School/Store number at 0, then the listing covers all
  schools: the name position shows "ALL SCH " and the run is not restricted
  by school.
- Given I enter a school number that is not in the store master, then
  "School Selected does not exist !" is shown and the number field is
  locked.
- Given I enter a valid school number, then the store's name is displayed
  beside it and the number is carried into the accepted selection.
- Given I press Cmd 03, then the store search screen opens; a store I pick
  there is copied into the School/Store field and its name fetched;
  cancelling leaves my entry unchanged. Note: the school search continues
  through the full validation chain, so an otherwise-incomplete screen will
  first raise its validation messages.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-014 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** selection screen. "School/Store.....:" label at row 9, column
16; the school number field at row 9, column 35 (three-digit numeric,
zero-suppressed); the store name (40 characters) at row 9, column 39.

---

### US-005 | Narrow the Listing to One Course Unit

**As a** school administration user,
**I want to** optionally restrict the listing to one course unit of the
chosen certificate type -- with search help,
**so that** certificates can be produced for a single course unit when
needed.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Course Unit Code blank, then the listing covers every
  course unit of the chosen certificate type: the description position shows
  "ALL CRSE ". (The former rule requiring a course unit is commented out in
  the source.)
- Given I enter a course unit code that is not in the course unit master,
  then "Course Unit selected does not exist !" is shown and the field is
  locked.
- Given the course unit exists but belongs to a different certificate type,
  then "Course Unit Code not exist for Certificate Type !" is shown and the
  field is locked.
- Given the course unit matches the chosen certificate type, then its
  description is displayed beside the field and the code is carried into the
  accepted selection.
- Given I press Cmd 04, then the course unit search opens; a unit I pick is
  copied into the field and checked against the certificate type
  immediately; cancelling the search brings me back to the screen unchanged.

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** selection screen. "Course Unit Code.:" label at row 11, column
16; the eight-character course unit field at row 11, column 35; the course
unit description (40 characters, blue) at row 11, column 44.

---

## Epic 4: Accepting or Cancelling

---

### US-006 | Accept the Selection or Return Without Printing

**As a** school administration user,
**I want to** accept my selection to queue the class-list job, or return to
discard it,
**so that** I control whether the certificate class listing is produced.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the validation chain (certificate type, year/month, school, course
  unit, in that order) runs after every screen pass and any check fails,
  then the screen re-displays the relevant error with the affected field
  locked; Accept is processed only after a pass in which every check
  succeeds.
- Given every validation has passed and I press Cmd 07 (Accept Print), then
  the screen closes and the four selections (certificate type, printing
  year/month, school number, course unit code) are handed to the controller
  for job submission.
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module uses no
  working files).

**Business Rules Covered:** BR-014, BR-015 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** selection screen. Command labels: 'Cmd 01 = Return' (row 22 col
2), 'Cmd 07 = Accept Print' (row 23 col 2, red). The error line (row 20) is
highlighted and blinking; affected fields are shown reverse video and locked
until the error is cleared.

---

## Epic 5: Job Submission

---

### US-007 | Have the Class List Job Submitted and Announced Automatically

**As a** school administration user,
**I want to** have the accepted selection turned into a batch class-list
job automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the report program
SST546 is not staged; listing contents, layout and destination cannot be
documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program MENU16) and submits the batch class-list program
  SST546 on that queue, passing exactly four values: the certificate type,
  the printing year/month, the school number as text (0 = all) and the
  course unit code (blank = all).
- Given the job is submitted, then it runs immediately (no scheduling
  attributes are offered or used by this module).
- Given the job is submitted, then the submitted job appears under the name
  "SST536" although the program it runs is SST546 -- an as-coded naming
  mismatch flagged in Known Gaps.
- Given the job is submitted, then a confirmation message about the job is
  displayed (shared job-queue message program, reference 'SST546').
- Given the job runs, then it produces the class listing for the accepted
  criteria; the listing's content, layout, destination (spool or work file
  for the certificate-printing chain) and school scoping are Unable to
  determine from source code (SST546 not staged). Nothing in this module
  itself writes any data file.

**Business Rules Covered:** BR-016, BR-017, BR-018 (Business Rules Wiki,
section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Report program not staged | SST546 is not in staging; listing content, layout, destination, and whether a work file is written for the certificate-printing jobs cannot be documented. | US-007 |
| No entry authorization | The controller calls no access-check program and the requester is not identified to the batch job (the internal-user-number slot is a constant zero, unused). | US-001, US-007 |
| Job name mismatch | The submitted job is named "SST536" while the program is SST546; job follow-up by name will mislead operators. As-coded. | US-007 |
| Store search is a placeholder | TBL009 is staged only as a 3-line placeholder; its search-screen behaviour is inferred from the call site. | US-004 |
| Legacy error wording | Message 01 says "Student YYYYMM From"; unused legacy messages 02/03 speak of "Student YYYYMM To" and "Payroll YYYYMM To"; message 09's check is commented out. | US-003, US-005 |
| Cmd 03 runs the full validation chain | A school search on an incomplete screen first raises validation messages (Cmd 04 does not behave this way). As-coded. | US-004 |
| Menu control record read at start | The menu control record is read once at start (its two same-named control lines fill the screen control lines); any other contribution is Unknown. | US-001 |
| Screen time field not fed | The program keeps its clock value in an internal field whose name does not match the screen's time position; no staged statement fills the displayed time. | US-001 |
| Display file declares a print portion | The display file includes a print portion that no output specification in the staged selection program references; the listing is produced by the batch program. | US-001 |
| Certificate chain siblings not referenced | The only program this module's source names for the actual listing is SST546; the sibling certificate-chain programs (S667/S668/S669) are not named in the staged source. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SST546** (the batch class-list program) so the
   end-to-end listing behaviour, destination and school scoping are known.
2. **Add an explicit access check** at entry (or an equivalent modern
   authorisation) and carry the requester's identity into the job.
3. **Align the job name with the program** (submit as SST546) so operators
   can find the job.
4. **Replace the shared utilities** (DATE10, DAT506, DAT507, SGM525, TBLF03,
   TBLF04, TBL009, SGM551, MENU16, MSGJOBQ) with native platform features.
5. **Clean the message table** (retire legacy messages 02/03, restate the
   "Student YYYYMM From" wording, resolve the commented-out course-unit
   mandatory rule).
6. **Wire up or remove the dead screen pieces** (unused print portion,
   never-fed time position, never-set field attributes, unused menu-control
   chain result).

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SST545CL_List_of_Classes_for_Certificate\SST545FM.DSPF*

## 9A. Embedded ERD (Business View) (full standalone ERD embedded)

> The following is SST545-ERD.md embedded verbatim, in full.

# List of Classes for Certificate

## Entity Relationship Diagram (Business View)

> **Module:** List of Classes for Certificate (SST545CL / SST545)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, TBLSTR, SGMCCUL1 (over SGMCCU), TBLFLD (via utilities), OPTIONS (via MENU16); SST545FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| MENU_CONTROL | MENUCTL | Record key (chain key not visible in staged definition) | Control record read once at start; its two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the print job queue the class-list job is submitted to |
| STORE | TBLSTR | STRNUM (3-digit store number) | School/store master: existence check for the entered school, Cmd 03 search, store name display |
| COURSE_UNIT | SGMCCU via its short-name view SGMCCUL1 | SGUSNM (8-character short name) | Course unit master: existence check, certificate-type binding, Cmd 04 search, description display |
| CERTIFICATE_TYPE_CODE | TBLFLD (read via TBLF03 / TBLF04) | Table key SGUCTY + code | One-character certificate type codes and descriptions: validity check, '?' stepping, description display |
| CLASS_LIST_PRINT_REQUEST | none -- program variables passed as batch job parameters | n/a | The accepted selection: certificate type, printing year/month, school number text, course unit code |
| CLASS_LISTING | Unable to determine from source code (produced by SST546, not staged) | Unable to determine from source code | The class listing the batch job produces for the accepted criteria |

Read/write summary: every real file in this module is **read-only**. The
module writes no work file; the selection exists only as the four
parameters of the submitted batch job.

## 2. ERD Diagrams

### 2.1 Entity Relationships (this module)

> **Figure 2 -- Component / entity graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
erDiagram
    MENU_CONTROL ||--|| CLASS_LIST_PRINT_REQUEST : "control lines shown on the selection screen"
    SYSTEM_OPTION ||--|| CLASS_LIST_PRINT_REQUEST : "option 8228 supplies the print job queue"
    CERTIFICATE_TYPE_CODE ||--o{ COURSE_UNIT : "each course unit carries its certificate type"
    CERTIFICATE_TYPE_CODE ||--o| CLASS_LIST_PRINT_REQUEST : "the chosen certificate type"
    STORE |o--o| CLASS_LIST_PRINT_REQUEST : "optional single-school filter"
    COURSE_UNIT |o--o| CLASS_LIST_PRINT_REQUEST : "optional single-course-unit filter"
    CLASS_LIST_PRINT_REQUEST ||--o| CLASS_LISTING : "submitted to the batch class-list job"
```

### 2.2 Data access map

```mermaid
flowchart LR
    subgraph SELECT["Interactive selection SST545"]
        SCR["Selection screen"]
    end
    subgraph CTRL["Controller SST545CL"]
        SBM["Submit batch job"]
    end
    MENUF["MENUCTL"] -- "read once at start" --> SCR
    OPTF["OPTIONS via MENU16"] -- "option 8228 job queue" --> SBM
    TBLSTRF["TBLSTR store master"] -- "school existence, name, Cmd 03 search" --> SCR
    CCU["SGMCCUL1 course unit view"] -- "unit existence, certificate type, Cmd 04 search" --> SCR
    TBLF["TBLFLD code table key SGUCTY via TBLF03 and TBLF04"] -- "certificate type validity and descriptions" --> SCR
    SCR -- "accepted selection: four values" --> SBM
    SBM -- "SBMJOB parameters" --> JOB["Batch job running SST546"]
    JOB -- "class listing output file not staged" --> OUT["Class listing"]
```

## 3. Entity Definitions

### 3.1 MENU_CONTROL (MENUCTL)

| Attribute | Meaning in this module |
|---|---|
| CTLCTR | Control line shown on screen row 1 (never assigned by this program -- displays blank) |
| CTLSCR | Control line shown on screen row 21 (never assigned by this program -- displays blank) |

Read once at start with chain key '1'. No chain key is visible in the
staged file definition, and neither control line is assigned by this
program. Any broader role of this record is Unable to determine from
source code.

### 3.2 SYSTEM_OPTION (OPTIONS, via MENU16)

| Attribute | Meaning in this module |
|---|---|
| 8228 | The job-queue name the class-list batch job is submitted to (returned as the "all jobs" option value) |

### 3.3 STORE (TBLSTR)

| Attribute | Meaning in this module |
|---|---|
| STRNUM | 3-digit school/store number -- the School/Store field value |
| STRNAM | 30-character store name -- displayed beside the number (blanked if the master has no row) |

### 3.4 COURSE_UNIT (SGMCCU, read through view SGMCCUL1)

| Attribute | Meaning in this module |
|---|---|
| SGUNUM | 6-digit course unit number (the view's record key; not used by this module) |
| SGUSNM | 8-character short name -- the Course Unit Code field value; the view's access key |
| SGUDSC | 40-character course unit description -- displayed beside the code |
| SGUCTY | 1-character certificate type the unit belongs to -- compared with the chosen certificate type (mismatch rejected) |

### 3.5 CERTIFICATE_TYPE_CODE (TBLFLD via TBLF03 / TBLF04)

| Attribute | Meaning in this module |
|---|---|
| Table key 'SGUCTY' | Selects the certificate-type rows from the shared code table |
| Code value | One-character certificate type -- the Certificate Type field value |
| Description | Certificate type description -- displayed beside the field |

### 3.6 CLASS_LIST_PRINT_REQUEST (no physical file)

| Attribute | Meaning in this module |
|---|---|
| Certificate type | One character, as accepted |
| Printing year/month | YYYYMM as text, day 01 implied by the validation date |
| School number | 3-digit number as text; '0' = all schools |
| Course unit code | 8-character short name; blank = all units of the certificate type |

Held only in program variables and passed as the four parameters of the
submitted job (job name SST536, program SST546). Nothing is written to disk.

### 3.7 CLASS_LISTING (not staged)

Produced by the batch program SST546 for the accepted criteria. File name,
key, attributes, destination (spool or work file) and school scoping are all
Unable to determine from source code.

## 4. Relationship Descriptions

| # | Relationship | Cardinality | Evidence and business meaning |
|---|---|---|---|
| R1 | CERTIFICATE_TYPE_CODE to COURSE_UNIT | 1 code to many course units | Every course unit master row carries a certificate type (SGUCTY); the screen rejects a unit whose type differs from the chosen code ("Course Unit Code not exist for Certificate Type !") |
| R2 | CERTIFICATE_TYPE_CODE to CLASS_LIST_PRINT_REQUEST | exactly one | The request requires one certificate type; blank or unknown types are rejected before accept |
| R3 | STORE to CLASS_LIST_PRINT_REQUEST | 0 or 1 store | The school filter is optional: number 0 means all schools; a non-zero number must exist in the store master |
| R4 | COURSE_UNIT to CLASS_LIST_PRINT_REQUEST | 0 or 1 course unit | The course unit filter is optional: blank means all units of the certificate type; an entered code must exist and match the certificate type |
| R5 | SYSTEM_OPTION to CLASS_LIST_PRINT_REQUEST | 1 option value per submission | Option 8228 supplies the job queue on which the request becomes a job |
| R6 | CLASS_LIST_PRINT_REQUEST to CLASS_LISTING | 1 request to 0..1 listing output | The controller submits the batch job with the request; the listing itself is produced by SST546 (not staged) |
| R7 | MENU_CONTROL to the selection screen | read once | The control record is chained at start; its two control lines are display fields the program never assigns |

## 5. Key Design Notes

1. **No work file anywhere.** The certificate-selection chain normally
   communicates through work files, but this module writes nothing: the
   selection reaches SST546 purely as SBMJOB parameters. Whether SST546 in
   turn writes a class-list work file consumed by certificate printing is
   Unable to determine from source code.
2. **Certificate type is the binding dimension.** The code table (key
   SGUCTY) validates the type itself, and every course unit must carry that
   same type -- so the course unit master is effectively partitioned by
   certificate type, and this module enforces that partition on screen.
3. **'ALL' sentinels are display/job conventions, not data.** School 0 shows
   "ALL SCH " and a blank unit shows "ALL CRSE "; both are passed on to the
   job as 0 / blank rather than as expanded lists.
4. **The store lookup uses the base master, the course unit lookup uses a
   view.** School numbers are chained directly against TBLSTR; course units
   are chained against SGMCCUL1, the unique short-name logical over SGMCCU,
   because the user enters the short name rather than the unit number.
5. **Shared code table.** Certificate types are not a dedicated file: they
   are rows of the general-purpose code table TBLFLD under key SGUCTY,
   reached only through the shared utilities TBLF03 (next value for '?') and
   TBLF04 (description lookup).
6. **Job naming anomaly (as-coded).** The submitted job is named SST536
   while the program it runs is SST546; the entity model therefore has no
   SST536 program at all.
7. **Year-range gate from options.** The allowed printing years come from the
   year-range utility's own options rows (9911 from-year, 9912 to-year), not
   from any file this module reads directly.

## 6. Known Gaps and Migration Notes

| Gap | Impact for migration | Suggested action |
|---|---|---|
| CLASS_LISTING entity unknown (SST546 not staged) | The actual output of this module cannot be modelled: file, layout, spool vs work file, and school scoping are all unknown | Recover SST546 source or run `DSPOBJD`/`DSPOBJD *OUTQ` evidence on the live system and document the listing |
| Store search utility (TBL009) placeholder only | Its read scope over TBLSTR and its screen behaviour are inferred from the call site | Retrieve TBL009 from MMSRC and verify |
| MENU_CONTROL record purpose | Chain key '1' and blank control lines leave the record's role unexplained | Inspect MENUCTL on the live system |
| No requester identity in the request | The job parameters contain no user identity; audit trail for certificate class listings is limited to the IBM i job entry | Add requester identity to the request in any redesign |
| Job name mismatch SST536 vs SST546 | Job monitoring and retention rules keyed on program name will miss the job | Confirm intended name with operations; align job name and program name |

## 7. Diagram File Index

| Figure | Content | Mermaid source location | Rendered file (to be created separately) |
|---|---|---|---|
| Fig 2 | Entity relationships | section 2.1 | diagrams/fig2_component_graph.jpg |
| Fig 2B | Data access map | section 2.2 | (same figure slot) |

## 8. Version History

| Version | Date | Changes |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD for S666 built from staged source (SST545CL.CLP, SST545.RPG, SST545FM.DSPF plus staged file definitions) |

---

*Document standard: Business View v2 | Built December 2026 from staged source only*

## 10. Validation Rules

All validations run in the interactive program on every screen pass (and
on every pass after Cmd 03); a failure loads the message into the error
line (row 20), sets the field lock indicator, and re-displays the screen
via GOTO START. The lock indicators 21-26 are zeroed at the top of each
pass (MOVEA '000000' *IN,21, line 63).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) | Source lines |
|---|---|---|---|---|---|
| V1 | Certificate Type blank | IFEQ *BLANK | "Certificate Type must not be blank !" (ERR 07) | CTYPE (25) | 108-112 |
| V2 | Certificate Type in code table SGUCTY | TBLF04 found flag = 'Y' after EXSR GETTYP ('?' value resolved first) | "Certificate Type not valid !" (ERR 08) | CTYPE (25) | 114-131, 224-240 |
| V3 | Printing YYYYMM entered | IFEQ *ZERO | "Student YYYYMM From must not be blank !" (ERR 01, legacy wording) | CYYMM (26) | 135-138 |
| V4 | Year/month forms a real calendar month | first-of-month date built (CYYMM + day 01), DAT507 YMD->DMY, SGM525 flag | "Year/Month must be in YYYYMM format." (ERR 04) | CYYMM (26) | 139-163 |
| V5 | Year within allowed range | DAT506 on the derived DMY date; utility returns its own message text | utility-supplied text | CYYMM (26) | 164-173 |
| V5R | Identical repeat of V5 immediately after the ELSE branch closes | DAT506 again on the same date | utility-supplied text | CYYMM (26) | 176-186 |
| V6 | School/store exists (non-zero only) | CHAIN TBLSTR, indicator 98 | "School Selected does not exist !" (ERR 06) | WTRNUM (21) | 188-196 |
| V7 | Course unit exists (entered only) | CHAIN SGMCCUL1 on short name, indicator 99 (in GETDSC) | "Course Unit selected does not exist !" (ERR 05) | WGUSNM (23) | 244-264 |
| V8 | Course unit belongs to chosen certificate type | SGUCTY of the unit = entered CTYPE | "Course Unit Code not exist for Certificate Type !" (ERR 10) | WGUSNM (23) | 249-255 |

Notes: (a) the course-unit-mandatory rule (ERR 09 + lock 23) is commented
out at lines 206-208 -- the field is optional; (b) V5R can never fail
after V5 has passed because both calls receive the identical unchanged
date (technical observation, section 23); (c) a zero school number and a
blank course unit are not errors -- they render the "ALL SCH " /
"ALL CRSE" display values (lines 198-201, 203-205) and are passed to the
job as 0 / blank.

## 11. Business Objects

| Business object | Where it lives | Persistence |
|---|---|---|
| Certificate type (code + description) | code table TBLFLD key SGUCTY (read via TBLF03/TBLF04) | master data, read-only here |
| Store / school | TBLSTR (STRNUM, STRNAM) | master data, read-only |
| Course unit | SGMCCU via SGMCCUL1 (SGUSNM, SGUDSC, SGUCTY) | master data, read-only |
| Class-list print request | program variables + the four SBMJOB parameters | never persisted by this module |
| Class listing | output of batch program SST546 | Unable to determine from source code (not staged) |
| Print job queue selection | OPTIONS row 8228 via MENU16 | master data, read-only |

## 12. Database Analysis

File declarations (F-spec, SST545.RPG lines 7-10):

| File | Type | Access | Use |
|---|---|---|---|
| SST545FMCF | WORKSTN, externally described (SST545FM) | EXFMT SCRN1 | the selection screen; the PRINT keyword of the DSPF is never exercised (no O-spec output) |
| MENUCTL | DISK, input, UC | OPEN / CHAIN key '1' (indicator 99, result unused) / CLOSE at startup only | its CTLCTR/CTLSCR fields map to the two screen control lines, which the program never assigns |
| TBLSTR | DISK, input, keyed | CHAIN on STRNUM (ind 89 after Cmd 03, ind 98 in validation) | school existence and name display |
| SGMCCUL1 | DISK, input, keyed | CHAIN on SGUSNM (ind 99, in GETDSC) | course unit existence, certificate-type check, description |

Files reached indirectly: TBLFLD (code values, via TBLF03/TBLF04),
OPTIONS (via MENU16), the year-range options rows (via DAT506), the store
master again (inside TBL009). Writes: none -- no output file, no
update/delete/add anywhere in the module.

## 13. Data Flow

1. Screen -> program: CTYPE, CYYMM, WTRNUM, WGUSNM arrive as the
   externally-described display fields on EXFMT; command keys arrive as
   indicators KA/KC/KD/KG.
2. Program -> program: lookups fill the display-only fields CERTXT,
   WTRNAM, WGUDSC, ERROR, SYSDAT.
3. Program -> controller: *ENTRY PLIST returns CMDKEY ('KA' or 'KG') plus
   the four selections (CTYPE, CYYMM dec, WTRNUM dec, WGUSNM).
4. Controller -> batch job: &CYYMMC = text(&CYYMM), &WTRNUC =
   text(&WTRNUM); SBMJOB passes &CTYPE, &CYYMMC, &WTRNUC, &WGUSNM to
   SST546. Numeric-to-text conversion is implicit CHGVAR; a zero school
   number arrives as '0 0' style text with leading zeros/space per CL
   rules (the literal '0' semantics = all schools).
5. Batch job -> output: Unable to determine from source code.

## 14. User Interface Analysis

Screen SCRN1, 24 rows x 80 columns, CHGINPDFT(CS), file-level PRINT.

| Position | Item | Type / attributes | Indicator behavior |
|---|---|---|---|
| 1,2 | 'SST545' | constant, white | - |
| 1,18 | CTLCTR (40A out, RI, white) | program never assigns -> blank | - |
| 1,63 | 'Date.:' constant | white | - |
| 1,70 | SYSDAT (8Y 0 out, UL, yellow, EDTWRD '  /  /    ') | dd/mm/yyyy from DATE10 + DAT507 | - |
| 2,18 | 'Printing List Of Classes For Certi-ficate' | constant, RI, white | - |
| 2,63 | 'Time.:' constant | white | - |
| 2,70 | TIME (out, UL, yellow) | no staged statement assigns it (program clock field is TTIME) -- displays blank/unknown | - |
| 5,16 | 'Certificate Type.:' | constant, white | - |
| 5,35 | CTYPE (1A both) | entry | 25: RI + PC (cursor) |
| 5,37 | '?' | constant, red | help hint for stepping values |
| 5,39 | CERTXT (35A out) | certificate type description | pink |
| 7,16 | 'Printing YYYYMM..:' | constant, white | - |
| 7,35 | CYYMM (6Y 0 both, EDTCDE Z) | entry | 26: RI + PC |
| 9,16 | 'School/Store.....:' | constant, white | - |
| 9,35 | WTRNUM (3Y 0 both, EDTCDE Z) | entry | 21: RI + PC; 22: ND/UL/PR toggles (never set) |
| 9,39 | WTRNAM (40A out) | store name / 'ALL SCH ' | N22: UL |
| 11,16 | 'Course Unit Code.:' | constant, white | - |
| 11,35 | WGUSNM (8A both) | entry | 23: RI + PC; 24: ND/UL/PR toggles (never set) |
| 11,44 | WGUDSC (40A out) | course unit description / 'ALL CRSE' | blue |
| 20,11 | ERROR (60A out) | message line | HI + BL (highlight, blink) |
| 21,2 | CTLSCR (78A out, white) | program never assigns -> blank | - |
| 22,2 | 'Cmd 01 = Return' | constant, white | CF01 |
| 22,26 | 'Cmd 03 = Srch School' | constant, white | CF03 |
| 22,55 | 'Cmd 04 = Srch Course Unit' | constant, white | CF04 |
| 23,2 | 'Cmd 07 = Accept Print' | constant, red | CF07 |

## 15. Reports

The class listing itself is produced entirely by the batch program
SST546. Job submission facts (from SST545CL lines 48-49):

| Attribute | Value |
|---|---|
| Submitted program | SST546 |
| Job name | SST536 (mismatch with the program name -- as-coded) |
| Job queue | value returned by MENU16 for option 8228 |
| Parameters | certificate type (1A), printing YYYYMM (6A text), school number (3A text), course unit code (8A) |
| Schedule / hold / print attributes | none specified -- job is immediate |
| Output (spool file, work file, device) | Unable to determine from source code (SST546 not staged) |
| Confirmation to user | MSGJOBQ called with 'SST546' after submission |

## 16. External Interfaces

### Programs called by this module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SST545 | SST545CL | selection program (this module) | Available (SCSRC) -- staged with this module |
| MENU16 | SST545CL | option 8228 lookup -> job queue name | Available (CTLSRC; staged in the SST930 folder) |
| SST546 | SST545CL (SBMJOB, job SST536) | batch class-list print job | Not found |
| MSGJOBQ | SST545CL | job-queued confirmation | Available (CTLSRC; staged) |
| DATE10 | SST545 | system date with century | Available (CTLSRC) |
| DAT507 | SST545 (twice) | date format conversion | Available (CTLSRC) |
| SGM525 | SST545 | calendar date validity | Available (staged, real content) |
| DAT506 | SST545 (twice -- duplicate, section 23) | year-range validation with own message | Available (staged, real content) |
| TBLF03 | SST545 | next code value from SGUCTY ('?') | Available (MMSRC) |
| TBLF04 | SST545 | code description lookup | Available (MMSRC) |
| TBL009 | SST545 (Cmd 03) | store search utility | Not found (staged copy is a 3-line placeholder; interface proven from the call site: PARM OUTNM2 dec 5 0 / 30-wide return) |
| SGM551 | SST545 (Cmd 04) | course unit search | Available (staged, own folder; PLIST XGUNUM 6 0, XGUSNM 8A) |

### Database files used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SST545FM | SST545 | the selection screen | Available (SCSRC) |
| MENUCTL | SST545 | control record, startup chain | Available (CTLSRC); definition staged |
| TBLSTR | SST545, TBL009 | store master | Available (MMSRC); definition staged |
| SGMCCUL1 / SGMCCU | SST545, SGM551 | course unit master and short-name view | Available; definitions staged |
| TBLFLD | TBLF03/TBLF04 | code value table (key SGUCTY) | Available (MMSRC); definition staged |
| OPTIONS | MENU16 | option 8228 = job queue | Available (CTLSRC) |

## 17. Error Handling

Mechanism: an O-specification extension table ERR (E-spec line 15: 15
records, 60 positions; items 01-10 populated, 11-15 empty). Failures do
MOVEL ERR,n ERROR, SETON the field lock indicator, and GOTO START; the
ERROR field displays on row 20 highlighted and blinking. ERROR is blanked
at the top of every pass (line 64), so messages never persist across
passes. DAT506 writes its message text directly into ERROR through its
parameter list instead of using the table.

| Item | Message (verbatim, from O-spec lines 270-279) | When shown |
|---|---|---|
| 01 | Student YYYYMM From must not be blank ! | printing year/month zero (legacy wording for the "Printing YYYYMM" field) |
| 02 | Student YYYYMM To must not be blank ! | never referenced by this program |
| 03 | Payroll YYYYMM To must not be earlier than YYYYMM From ! | never referenced by this program |
| 04 | Year/Month must be in YYYYMM format. | derived first-of-month date invalid per SGM525 |
| 05 | Course Unit selected does not exist ! | GETDSC chain of SGMCCUL1 not found |
| 06 | School Selected does not exist ! | non-zero school number not in TBLSTR |
| 07 | Certificate Type must not be blank ! | CTYPE blank |
| 08 | Certificate Type not valid ! | CTYPE not in SGUCTY code table |
| 09 | Course Unit must not be blank ! | check commented out (lines 206-208) -- never shown |
| 10 | Course Unit Code not exist for Certificate Type ! | unit's SGUCTY differs from chosen CTYPE |

Plus: the DAT506 year-range utility supplies its own message text (from
its options data) which is displayed verbatim.

## 18. Security

| Aspect | Finding |
|---|---|
| Entry authorization | none in the staged controller: no SGM580, no GETUSR, no RTVUSRPRF, no PRGNM parameter -- the module's auth pattern is "no auth program call"; access rests on the calling menu and IBM i object authority |
| Requester identity | the CLP passes &INNBR as a constant 0 (dec 5 0, VALUE(0)) into INNUMB, and SST545 never references INNUMB after the PLIST; the SDS user field QUSER (line 22) is never used; the batch job therefore carries no application-level requester |
| Data scope | no school scoping anywhere in the staged code: any user reaching the screen may request any school / any course unit |
| Audit trail | only the IBM i job entry for job SST536 / program SST546 |

## 19. Program Call Hierarchy

```
Menu (option number not confirmed from source)
 \-- SST545CL (CL controller; no auth call)
      |-- MENU16 ............ option 8228 -> job queue
      |-- SST545 ............ selection screen
      |    |-- MENUCTL ...... file chain (startup)
      |    |-- TBLSTR ....... file chain (school)
      |    |-- SGMCCUL1 ..... file chain (course unit)
      |    |-- DATE10 ....... system date
      |    |-- DAT507 ....... date conversion (x2)
      |    |-- SGM525 ....... date validity
      |    |-- DAT506 ....... year range (x2, duplicate)
      |    |-- TBLF03 ....... '?' next code value
      |    |-- TBLF04 ....... code description (via GETTYP)
      |    |-- TBL009 ....... store search (Cmd 03) [placeholder staged]
      |    \-- SGM551 ....... course unit search (Cmd 04)
      |-- SBMJOB SST546 ..... batch class-list job (job name SST536) [Not found]
      \-- MSGJOBQ ........... job-queued confirmation
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`
> Mermaid source: SST545-ERD.md section 2.2 (data access map), embedded in
> full in section 9A of this document.

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Menu / entry | calling menu -> SST545CL | no in-program auth gate |
| Presentation | SST545FM.SCRN1 via OPM RPG EXFMT | single-screen, indicator-driven |
| Application logic | SST545 validation chain + GETTYP/GETDSC subroutines; SST545CL submit sequence | no subfiles, no lists, no work files |
| Shared services | DATE10, DAT506, DAT507, SGM525, TBLF03, TBLF04, TBL009, SGM551, MENU16, MSGJOBQ | all plain CALL, parameter-list interfaces |
| Data | MENUCTL, TBLSTR, SGMCCUL1/SGMCCU, TBLFLD, OPTIONS | all read-only |
| Batch | SST546 under job SST536 on the option-8228 queue | not staged |

## 22. Diagram Index

| Figure | Content | Location |
|---|---|---|
| fig1 | process flow | section 5.2 (mermaid) |
| fig2 | component graph / data access map | section 20 (slot) and section 9A, ERD section 2.2 |
| fig3 | call hierarchy | section 19 (tree; jpg slot) |
| fig4 | ERD | section 9A, ERD section 2.1 |

## 23. Technical Observations

1. **Job name / program name mismatch.** SBMJOB runs PGM(SST546) under
   JOB(SST536) (CLP line 48-49); MSGJOBQ then announces 'SST546'. Job
   follow-up by name will not find a job called SST546. As-coded.
2. **No authorization at all.** No auth program (SGM580/GETUSR) call, no
   user profile retrieval; INNUMB is a constant zero and unused; QUSER in
   the SDS is unused.
3. **Duplicate DAT506 call.** Lines 164-173 and 178-186 are identical
   year-range calls on the same unchanged date; the second can never fail
   if the first passed.
4. **Cmd 03 falls through into validation.** After the store search the
   KC block ends at ENDDO (line 86) and execution continues into the
   certificate-type validation, so a search on an otherwise-incomplete
   screen first raises validation errors. Cmd 04 always GOTO STARTs and
   does not. As-coded.
5. **Commented-out mandatory course unit.** Lines 206-208 (ERR,9 + SETON
   23 + GOTO START) are commented out; message 09 remains in the table.
   The intended-then-withdrawn rule must be recorded in any rewrite.
6. **Unused legacy messages.** ERR items 02 and 03 (Student YYYYMM To /
   Payroll YYYYMM To wording) are never referenced -- the message table
   was evidently copied from a payroll-family range program; message 01
   still carries that family's wording for the Printing YYYYMM field.
7. **CTLCTR / CTLSCR never assigned.** The two control lines (rows 1 and
   21) are display fields fed only by the never-referenced MENUCTL record
   fields; the program never moves anything into them, and the MENUCTL
   chain result (indicator 99) is ignored -- the record's purpose here is
   opaque.
8. **Time position never fed.** The screen's TIME field (2,70) is never
   assigned; the program's clock read goes to internal TTIME (line 47)
   which is never used. CURYM (current YYYYMM, line 58) is likewise never
   referenced later.
9. **DSPF PRINT keyword unused.** SST545FM declares PRINT at file level
   and the RPG F-spec is a plain WORKSTN E-spec with no printer override;
   no O-spec output exists. Screen print data is a dead legacy feature.
10. **Unreachable END and unused indicators.** Line 103 END only closes
    the KD DO group (every path through the KD block leaves via GOTO
    START). Indicators 22/24 (underline/protect/hidden toggles in the
    DSPF) are never set on; the MOVEA at line 63 zeroes 21-26 every pass.
11. **CL leftovers.** &MBR, &MBR1, &INNBRC are declared but never used in
    the CLP.
12. **Encoding marks in the RPG source.** 41 non-ASCII bytes (0x9A) sit
    in column 5, all on column-7 comment lines (change marks), and two
    non-ASCII bytes (0x98) sit in column 1 of active lines 60 and 217
    (START/END TAG). The staged DSPF has one further mark (0x9A, line 6
    comment). Appendix B renders all of them as '?'.
13. **Indicator 99 reuse.** The MENUCTL startup chain and the GETDSC
    course-unit chain share indicator 99; harmless because the first
    result is ignored, but fragile.
14. **E-spec table oversized.** ERR is declared for 15 records; only 10
    items exist.

## Appendix A: Dependency Inventory

| Object | Kind | Needed for | Status |
|---|---|---|---|
| SST545CL.CLP, SST545.RPG, SST545FM.DSPF | programs / display file | the module | Available (SCSRC, staged) |
| SST546 | batch class-list program | the actual listing | Not found (referenced only by SST545CL; searched all of 01_SOURCE_FILE) |
| TBL009 | store search utility | Cmd 03 | Not found (staged copy in _SUBPROGRAMS is a 3-line placeholder pointing at BIBASSRC/MMSRC/TBL009) |
| TBL009FM | its display file | Cmd 03 | staged alongside (definition only) |
| SGM551 (+ SGU001FM) | course unit search | Cmd 04 | Available (staged, own module folder) |
| SGM525 | date validity | V4 | Available (staged, real content) |
| DAT506 | year-range check | V5 | Available (staged, real content; reads OPTIONX chains 9911/9912) |
| DATE10 | system date with century | header date | Available (CTLSRC) |
| DAT507 | date format conversion | header date, V4 | Available (CTLSRC) |
| TBLF03 / TBLF04 | code table next-value / description | '?' stepping, V2 | Available (MMSRC) |
| MENU16 | option lookup | option 8228 -> job queue | Available (CTLSRC; staged in the SST930 folder) |
| MSGJOBQ | job-queued message | post-submit confirmation | Available (CTLSRC; staged) |
| MENUCTL | menu control file | startup chain | Available (CTLSRC); definition staged (no K line visible) |
| TBLSTR | store master | school checks | Available (MMSRC); definition staged |
| SGMCCU / SGMCCUL1 | course unit master / short-name logical | unit checks | Available; definitions staged |
| TBLFLD | code value table (SGUCTY) | certificate types | Available (MMSRC); definition staged |
| OPTIONS / OPTIONX | system options | 8228 (via MENU16); year range (via DAT506) | Available (CTLSRC) |

## Appendix B: Source Code Listing

All listings below are verbatim from the staged members with two
mechanical conversions only: every non-ASCII byte is rendered as '?', and
line endings are normalized to LF. No line was otherwise altered.

### B.1 SST545CL.CLP (53 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&MBR) TYPE(*CHAR) LEN(8)
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
             DCL        VAR(&CYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&CYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&WTRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&WTRNUC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&WGUSNM) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTYPE) TYPE(*CHAR) LEN(1)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             DCL        VAR(&KEY) TYPE(*CHAR) LEN(2)


      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)


        /*   To request screen                        **/

             CALL       PGM(SST545) PARM(&INNBR &KEY &CTYPE &CYYMM +
                          &WTRNUM &WGUSNM)

             IF         COND(&KEY *EQ 'KA') THEN(GOTO CMDLBL(END))

             CHGVAR     VAR(&CYYMMC) VALUE(&CYYMM)
             CHGVAR     VAR(&WTRNUC) VALUE(&WTRNUM)

  /* SUBMIT REPORT IN BATCH*/

             SBMJOB     CMD(CALL PGM(SST546) PARM(&CTYPE &CYYMMC +
                          &WTRNUC &WGUSNM)) JOB(SST536) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SST546')

 END:        ENDPGM
```

### B.2 SST545.RPG (280 lines)

```
    ?H*****************************************************************
    ?H*  PROGRAM NAME  :  SST545                                      *
    ?H*  DESCRIPTION   :  Printing Class Listing For Certificate      *
    ?H*  DATE WRITTEN  :  11/07/2002                                  *
    ?H*  WRITTEN BY    :  TeeCH                                       *
    ?H*****************************************************************
     FSST545FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     FSGMCCUL1IF  E           K        DISK
     C*
    ?F*****************************************************************
    ?F******Calculation Specifications*********************************
    ?F*****************************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ?E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ?I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     I*=====================================================================
     C*
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C                     PARM           CMDKEY  2
     C                     PARM           CTYPE
     C                     PARM           CYYMM
     C                     PARM           WTRNUM
     C                     PARM           WGUSNM
     C*
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
    ?C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DATE10'
     C                     PARM           SYSDAT           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SYSDAT    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C*--------------------Current YYYYMM
     C*
     C                     MOVELCURDTE    CURYM   60
     C*
?    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
    ?C*--------------------Cmd 01 = Return
     C*
     C   KA                DO
     C                     MOVEL'KA'      CMDKEY
     C                     GOTO END
     C                     ENDDO                           KA
    ?C*
    ?C** Cmd 03 = Search school
    ?C*
     C   KC                DO
     C                     Z-ADD*ZEROS    OUTNM2
     C                     Z-ADDWTRNUM    OUTNM2
     C                     CALL 'TBL009'
     C                     PARM           OUTNM2  30
     C           OUTNM2    IFNE *ZEROS
     C                     Z-ADDOUTNM2    WTRNUM
     C           WTRNUM    CHAINTBLSTR               89
     C  N89                MOVELSTRNAM    WTRNAM
     C   89                MOVEL*BLANKS   WTRNAM
     C                     ENDIF
     C                     ENDDO                           KB
    ?C*
    ?C*================================================================
    ?C** Search Course Unit
    ?C*================================================================
    ?C*
    ?C*  Cmd 04 = Search Course Unit
     C   KD                DO
     C                     Z-ADD0         XGUNUM
     C                     MOVEL*BLANK    XGUSNM
     C                     CALL 'SGM551'
     C                     PARM           XGUNUM  60
     C                     PARM WGUSNM    XGUSNM  8
     C           XGUSNM    CABEQ*BLANK    START
     C                     MOVELXGUSNM    WGUSNM
     C                     EXSR GETDSC
     C                     GOTO START
     C                     END
    ?C*
    ?C*
    ?C*  Validate Certificate Type
    ?C*
     C           CTYPE     IFEQ *BLANK
     C                     MOVELERR,7     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
    ?C*
     C           CTYPE     IFEQ '?'
     C                     MOVEL'SGUCTY'  TBLNAM
     C                     MOVEL*BLANKS   TBLVAL
     C                     CALL 'TBLF03'
     C                     PARM           TBLNAM  6
     C                     PARM           TBLVAL  6
     C           TBLVAL    IFNE *BLANK
     C                     MOVELTBLVAL    CTYPE
     C                     ELSE
     C                     MOVEL*BLANK    CTYPE
     C                     ENDIF
     C                     ENDIF
     C                     EXSR GETTYP
     C           TBLYN     IFNE 'Y'
     C                     MOVELERR,8     ERROR
     C                     SETON                     25
     C                     GOTO START
     C                     ENDIF
    ?C*
     C** Validate Year and month FROM
    ?C*
     C           CYYMM     IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDCYYMM     TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,4     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
    ?C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
    ?C*
    ?C*  in valid year range
    ?C*
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
     C           WTRNUM    IFNE 0
     C           WTRNUM    CHAINTBLSTR               98
     C  N98                MOVELSTRNAM    WTRNAM
     C   98                DO
     C                     MOVELERR,6     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C                     ENDIF
     C*
     C           WTRNUM    IFEQ 0
     C                     MOVEL*BLANKS   WTRNAM
     C                     MOVEL'ALL SCH 'WTRNAM
     C                     ENDIF
     C*
     C           WGUSNM    IFEQ *BLANK
     C                     MOVEL*BLANK    WGUDSC
     C                     MOVEL'ALL CRSE'WGUDSC
     C*                    MOVELERR,9     ERROR
     C*                    SETON                     23
     C*                    GOTO START
     C                     ELSE
     C                     EXSR GETDSC
     C                     ENDIF
     C*
     C  NKG                GOTO START
     C*
     C   KG                MOVEL'KG'      CMDKEY
     C*                                                                -----
?    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Get Student/payer type description                          **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETTYP    BEGSR
     C                     MOVEL*BLANK    TBLYN
     C                     MOVEL*BLANK    TBLVAL
     C                     MOVEL*BLANK    TBLDSC
     C                     MOVELCTYPE     TBLVAL
     C                     CALL 'TBLF04'
     C                     PARM 'SGUCTY'  TBLNAM
     C                     PARM           TBLVAL
     C                     PARM           TBLDSC 35
     C                     PARM           TBLYN   1
     C*
     C           TBLYN     IFEQ 'Y'
     C                     MOVELTBLDSC    CERTXT
     C                     ELSE
     C                     MOVEL*BLANK    CERTXT
     C                     ENDIF
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
    ?C** Get Item Description                                        **
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C           GETDSC    BEGSR
     C*
     C                     MOVEL*BLANK    WGUDSC
     C           WGUSNM    CHAINSGMCCUL1             99
     C  N99                DO
     C           SGUCTY    IFEQ CTYPE
     C                     MOVELSGUDSC    WGUDSC
     C                     ELSE
     C                     MOVELERR,10    ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDIF
     C                     ENDDO
     C*
     C   99                DO
     C                     MOVELERR,5     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C                     ENDSR
    ?C**+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++**
     C*
     O* T A B L E S
     O*=====================================================================
**
              Student YYYYMM From must not be blank !       01
              Student YYYYMM To must not be blank !         02
   Payroll YYYYMM To must not be earlier than YYYYMM From ! 03
            Year/Month must be in YYYYMM format.            04
           Course Unit selected does not exist !            05
             School Selected does not exist !               06
            Certificate Type must not be blank !            07
            Certificate Type not valid !                    08
               Course Unit must not be blank !              09
     Course Unit Code not exist for Certificate Type !      10
*****************************************************************
```

### B.3 SST545FM.DSPF (73 lines)

```
     A*%%TS  SD  20020712  131241  TEECH       REL-V4R4M0  5769-PW1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    ?A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20020712  131241  TEECH       REL-V4R4M0  5769-PW1
     A                                      CF01
     A                                      CF07
     A                                      CF03
     A                                      CF04
     A                                  1  2'SST545'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18'Printing List Of Classes For Certi-
     A                                      ficate'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      DSPATR(BL)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23  2'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SYSDAT         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A            CYYMM          6Y 0B  7 35EDTCDE(Z)
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                  5 16'Certificate Type.:'
     A                                      COLOR(WHT)
     A                                  7 16'Printing YYYYMM..:'
     A                                      COLOR(WHT)
     A                                  9 16'School/Store.....:'
     A                                      COLOR(WHT)
     A                                 11 16'Course Unit Code.:'
     A                                      COLOR(WHT)
     A            WTRNUM         3Y 0B  9 35EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  22                                  DSPATR(ND)
     A N22                                  DSPATR(UL)
     A  22                                  DSPATR(PR)
     A            CTYPE          1A  B  5 35
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A            WGUSNM         8A  B 11 35
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A  24                                  DSPATR(ND)
     A N24                                  DSPATR(UL)
     A  24                                  DSPATR(PR)
     A            WTRNAM        40A  O  9 39
     A N22                                  DSPATR(UL)
     A            WGUDSC        40A  O 11 44COLOR(BLU)
     A                                  5 37'?'
     A                                      COLOR(RED)
     A            CERTXT        35A  O  5 39COLOR(PNK)
     A                                 22 26'Cmd 03 = Srch School'
     A                                      COLOR(WHT)
     A                                 22 55'Cmd 04 = Srch Course Unit'
     A                                      COLOR(WHT)
```

## Appendix C: Prompt Version History

| Item | Value |
|---|---|
| Build session | December 2026 (S661-S670 batch, batch 7 of 17) |
| Document standard | v2 Business View (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) |
| Standalone documents embedded | SST545-Business-Rules-Wiki.md (section 8), SST545-User-Stories.md (section 9), SST545-ERD.md (section 9A) -- each embedded verbatim by raw append and verified by content match |
| Source basis | 01_SOURCE_FILE\SST545CL_List_of_Classes_for_Certificate (3 members, read end-to-end) plus staged dependency sources/definitions; no live IBM i access in this session |
| Validation performed | ASCII-only (0 bytes above 127), no BOM, LF endings; mermaid blocks free of '?' and parenthesis-wrapped labels; sections 8/9/9A content-equal to the standalone files; validate pass after any docx conversion (docx conversion out of scope for this pass) |

## Appendix D: Program Call Matrix

| Caller | Callee | Mechanism | Parameters / note |
|---|---|---|---|
| calling menu | SST545CL | CALL | none |
| SST545CL | MENU16 | CALL | option number 8228; returns description/flags/all-jobs value (&CTLQAL -> &JOBQ) |
| SST545CL | SST545 | CALL | INNUMB (0, unused), CMDKEY out ('KA'/'KG'), CTYPE, CYYMM, WTRNUM, WGUSNM |
| SST545CL | SST546 | SBMJOB | CTYPE, CYYMMC, WTRNUC, WGUSNM; JOB(SST536) JOBQ(&JOBQ) |
| SST545CL | MSGJOBQ | CALL | 'SST546' |
| SST545 | MENUCTL | OPEN/CHAIN/CLOSE | key '1'; result ignored |
| SST545 | DATE10 | CALL | SYSDAT (with century) |
| SST545 | DAT507 | CALL x2 | DMY->YMD for the header date; YMD->DMY for the derived first-of-month |
| SST545 | TBLSTR | CHAIN | STRNUM; indicators 89 / 98 |
| SST545 | SGM525 | CALL | INDATE (DMY), ERRFDT flag |
| SST545 | DAT506 | CALL x2 | INDATE (DMY), ERRFDT flag, ERRMSG into ERROR |
| SST545 | TBLF03 | CALL | TBLNAM 'SGUCTY', TBLVAL next value |
| SST545 | TBLF04 | CALL (GETTYP) | 'SGUCTY', value, 35-char description, found flag |
| SST545 | TBL009 | CALL | OUTNM2 (current school number in, picked number out, 30-wide) |
| SST545 | SGM551 | CALL | XGUNUM 0 in, WGUSNM in / XGUSNM 8A out |
| SST545 | SGMCCUL1 | CHAIN (GETDSC) | SGUSNM; indicator 99 |

---

*End of document -- SST545 Complete Functional Specification (S666,
List of Classes for Certificate). Built December 2026 from staged source
only; statements not provable from source read "Unable to determine from
source code."*
