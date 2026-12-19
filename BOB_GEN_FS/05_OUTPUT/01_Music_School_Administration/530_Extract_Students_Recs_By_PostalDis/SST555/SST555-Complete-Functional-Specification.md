# SST555 -- Extract Students Recs By Postal Dis
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

The following diagrams are referenced by file name. In this Markdown-only batch they are NOT
rendered: each figure exists in this document (and the companion .md documents) as a
placeholder plus a Mermaid source block, to be rendered separately.

| Figure | File | Section | Description | Status |
|---|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 (also BR wiki section 5) | SST555 main process flow | to be rendered separately -- mermaid source in section 5.2 of this doc |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph | to be rendered separately -- mermaid source in section 20 of this doc |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy | to be rendered separately -- mermaid source in section 19 of this doc |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram | to be rendered separately -- mermaid source in section 9A.2 of this doc |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full content from the Business Rules Wiki)
9. User Stories (full content from the User Stories document)
9A. Embedded ERD (Business View -- full content from the ERD document)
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

---

## 1. Executive Summary

The Extract Students Recs By Postal Dis module (menu name: "Extract Students Recs By
PostalDis") lets an authorised user extract student records grouped by postal district for a
chosen student intake period. The user marks exactly one of three grouping dimensions
(Course Base, Course Code, or Course Unit), scopes the extract to one school (typed in) or
several schools (forced multi-school picker), gives an intake period (From/To Yr/Mth,
YYYYMM), chooses active/inactive/both student records, and chooses either all postal
sectors or a hand-picked sector set. The dimension pickers, (if needed) the multi-school
picker and sector selection, and the record writer then run in the INTERACTIVE program,
filling per-run work files; a background job (SST555JQ) is submitted immediately, calls the
unstaged final step SST562, and e-mails the extracted data as a CSV.

Key characteristics of the staged source:

- **Authentication is present and active:** the controller calls SGM580 ('SCH', minimum
  level 1, program 'SST555') before anything else (BR-001), and the screen enforces an
  e-mail-address gate via SGM670 (modification 031214, BR-002). The store-authorization
  check (SGM527, modification 18023) is commented out, so ERR,14 is unreachable (BR-003).
- **The record writers run in the user's interactive job**, not in the background job:
  SST557 (Base), SST560 (Course), SST561 (Course Unit) are called from SST555 and fill the
  per-run WRKDEM/SCGIRX members. The background job only performs the final step (SST562,
  unstaged) and the e-mail -- and it starts immediately; this module has no scheduled-run
  option (BR-013).
- **Anomalies/observations in the staged source:** (1) the SGM527 store-authorization check
  is commented out, so any authenticated user can extract for any existing school (BR-003);
  (2) SGM580 returns the authorized store and special level, but neither is passed
  downstream (unused); (3) on cancel, the WRKDEM/SCGIRX member removals are commented out
  in the controller (080812), leaving those members in place (BR-016); (4) the CSV uses the
  ENQ control character (X'05') as field delimiter rather than a comma (BR-019); (5) the
  pink screen advisory "if select all active & inactive students, pls specify school" is
  display text only and is not enforced by code.
- **The core extract content is unstaged:** the five dimension pickers/writers
  (SST556/SST557/SST558/SST559/SST560/SST561), the final step (SST562), the e-mail helpers
  (DEV584/DEV568/SMLFTPC1), and the work-file definitions (WRKBSE, WRKTER, WRKIMG, WRKDEM,
  SCGIRX, SGPOST1, MKTPSC) are not in the staged source -- the CSV column list is therefore
  Unable to determine from source code.
- **Two staged source folders exist:** the primary (uppercase-extension) folder carries the
  031214 e-mail-check modification; the lowercase-extension folder is near-identical but
  lacks those stamps. All facts here are from the PRIMARY folder.

### 1.1 Source Files Analyzed

| Member | Type | Lines | Role |
|---|---|---|---|
| SST555CL | CLP | 111 | Controller (SGM580 auth, member management, submission, notification) |
| SST555 | RPG OPM | 622 | Selection screen SCRN1 (validation, dimension branches, writers) |
| SST555FM | DSPF | 123 | SCRN1 display file |
| SST555JQ | CLP | 143 | Background job (SST562, stream files, e-mail, cleanup) |

All four members are staged in `01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\`
(primary, uppercase extensions).

### 1.2 Scope

**In scope:** the four staged members above; the staged sub-programs used by them (SST632,
SST640, the shared date utilities, SGM580, SGM670, MBRGET/ADDMBR/ZAPMBR, MENU55, and the
CTLSRC menu/message utilities); the staged work-file layouts (WRKDLC, WRKDPT) and masters
(TBLSTR).

**Out of scope (not staged, behaviour Unable to determine from source code):** SST556
(sector selection), SST557/SST560/SST561 (dimension writers), SST558 (school/base
selection), SST559 (course unit selection), SST562 (final extract step), DEV584/DEV568
(message and stream-file build), SMLFTPC1/SMLFTPCL (e-mail/FTP delivery), and the file
definitions of WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, MKTPSC, and MENUPRF. The
internal mechanics of the staged pickers (SST632, SST640) are documented by their own
staged sources.

---

## 2. Program Overview

### 2.1 SST555CL -- CL Controller

A 111-line CLP (created 06 JAN 2010, TeeCH; modification 080812 TAYLH "Add parameter to
date month when call SST555JQ; Remove zip SCGIRX"). Takes no parameters. Responsibilities:
RTVUSRPRF + SGM580 authentication ('SCH', minimum level 1, program 'SST555'; end on not
'OK'); obtain a unique member name (MBRGET) and add/override seven per-run members
(WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX); call SST555 with eleven
parameters; on cancel (CMDKEY 'KA') jump to cleanup; otherwise look up the job queue name
from menu option 8228 (MENU16), convert the To Yr/Mth to character, submit ONE background
job SST555JQ (member name + To Yr/Mth) immediately, and send the MSGJOBQ notification.
Cleanup (END1, reached on both paths): DLTOVR FILE(*ALL) and ZAPMBR of the five selection
members (WRKDEM/SCGIRX removals commented out).

### 2.2 SST555 -- Selection Screen RPG

A 622-line OPM RPG (created 06 JAN 2010, TeeCH; 17/08/2012 and 18/02/2013 TAYLH changed the
active/inactive selection criteria and set the record status default to 'A'; 031214 added
the e-mail-address check). F-specs: SST555FM (CF E WORKSTN); MENUCTL, MENUPRF, WRKDLC,
TBLSTR, WRKIMG (UF), MKTPSC as IF E (WRKDLC and WRKIMG keyed, WRKIMG update). Commented-out
F-specs: *GMCCTL1, *GMCCUL1, *RKBSE, *RKDPT, *RKTER, *RKDLC. E-spec: DSC and a 15-element
ERR message array. PLIST: eleven parameters (user number, three dimension flags, school,
record status, From/To months, two printing-selection flags, command key). Subroutines:
none -- a single monolithic C-spec with START/END tags and six dimension branches.

### 2.3 SST555FM -- Display File

A 123-line DSPF, record format SCRN1 (24x80, CHGINPDFT, MSGLOC(24), PRINT, ROLLUP(88),
ROLLDOWN(89)). CF07 (Accept, highlighted red) and CF01 (Return) are the only command
keys. Fields: OPT1/OPT2/OPT3 (dimension boxes), INSTR/WTRNAM (school), INYMFR/INYMTO
(intake months), RECSTS (record status), SEL1/SEL2 (printing selection), ERROR, plus the
control fields (CTLCTR/CTLSCR/SCDATE/TIME).

### 2.4 SST555JQ -- Background Job (CLP)

A 143-line CLP (created 06 Jan 2010; modification 080812 TAYLH "Add pass in parameter -
INYMTC; add zip WRKDEM"). Two parameters: &MBR1 (member name) and &INYMTC (To Yr/Mth,
character). Re-overrides WRKDEM and SCGIRX to the member; converts &INYMTC to numeric and
calls SST562 (not staged); adds/overrides the SGPOST1 message member; calls DEV584
(e-mail/message text, with a built-in house-type legend note) and DEV568 (stream-file
names); copies SGPOST1 to a CRLF message stream file and SCGIRX to a PC-ASCII,
LF-delimited, ENQ-delimited CSV stream file; guards on CPF2817 (no records -- skip e-mail,
jump to END); looks up the e-mail targets from menu options 0200/0214 (MENU55); calls
SMLFTPC1 to deliver the attachment. At END: DLTOVR FILE(*ALL) and ZAPMBR of SGPOST1,
WRKDEM, and SCGIRX. The pre-080812 program names (SST563, SPM847, SPM841, SMLFTPCL) are
preserved as comments.

---

## 3. Functional Specification

### 3.1 SST555CL -- Controller: Authentication, Member Creation, Submission

1. RTVUSRPRF RTNUSRPRF(&ASUSR); CALL SGM580 PARM('SCH' &ASUSR &MINLVL(1) &INNBR &USRLVL
   &PRGNM('SST555') &CANCOD &STRNUM &SPELVL). If &CANCOD *NE 'OK': GOTO END (program ends).
2. MBRGET &MBR1; ADDMBR + OVRDBF for WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, and
   SCGIRX (seven per-run members).
3. CALL SST555 with &INNBR, &OPT1, &OPT2, &OPT3, &INSTR, &RECSTS, &INYMFR, &INYMTO,
   &SEL1, &SEL2, &CMDKEY.
4. If &CMDKEY = 'KA': GOTO END1 (cleanup only -- no job).
5. CHGVAR &CTLQS = 8228; CALL MENU16; &JOBQ = &CTLQAL (job queue name from menu system).
6. CHGVAR &INYMTC = &INYMTO (numeric To Yr/Mth to character).
7. SBMJOB CALL PGM(SST555JQ) PARM(&MBR1 &INYMTC) JOB(SST555JQ) JOBQ(&JOBQ) -- immediate, no
   schedule.
8. CALL MSGJOBQ PARM('SST555JQ').
9. END1: DLTOVR FILE(*ALL); ZAPMBR WRKBSE, WRKDLC, WRKTER, WRKDPT, WRKIMG (&MBR1).
   (ZAPMBR WRKDEM and SCGIRX are commented out.)
10. END: DLTOVR FILE(*ALL).

### 3.2 SST555 -- Mainline Initialisation

1. PLIST defaults: OPT1/OPT2 blank, RECSTS = 'A' (17082), INSTR = 0, INYMFR = 0, INYMTO =
   0, SEL1/SEL2 blank, CMDKEY blank, SMULTI blank.
2. CHAIN MENUCTL on key 1 (screen header/footer).
3. CALL DATE10 (SCDATE with century); TTIME = TIME; CALL DAT507 (SCDATE DMY -> YMD) into
   CURDET (the 8-digit system date, unused further).
4. CHAIN MENUPRF on QUSER: on match INUSR# = MENUSR (5,0); on no record INUSR# = 0.
   (Used only by the commented-out SGM527 check.)
5. E-mail check (031214): QDWNYN blank; CALL SGM670; if result *NE 'Y', the error "You do
   not have email address in employee master." (ERR,15) is placed in the ERROR field.

### 3.3 SST555 -- SCRN1 Display and Validation Loop

1. START TAG: EXFMT SCRN1; clear the OPT1/SEL1 highlight indicators (MOVEA '0000000');
   blank the ERROR field.
2. *INKA (Cmd01 Return): CMDKEY = 'KA'; GOTO END.
3. E-mail re-check: if QDWNYN *NE 'Y': ERR,15 into ERROR; GOTO START.
4. Dimension validation (order per section 6.1): each of OPT1/OPT2/OPT3 must be X or blank
   (ERR,13); exactly one of the three must be marked (ERR,01 -- six combination tests with
   the matching indicator set).
5. School validation: if INSTR <> 0: CHAIN TBLSTR (ERR,11 if missing, indicator 24); on
   match display STSHRT in WTRNAM and (18023 modification) the SGM527 authorization check
   is commented out; then CHAIN WRKDLC on INSTR and, if a record exists, update it with
   WSTORE = INSTR (the per-run store selection).
6. From month validation: INYMFR = 0 -> ERR,04 (indicator 25); else build a first-day date
   (month + day 01, YMD 8-digit), convert to DMY, validate with SGM525 (ERR,7) and DAT506
   year range (validator's own message).
7. To month validation: same as From (ERR,05 / ERR,8, indicator 26).
8. Ordering: INYMFR > INYMTO -> ERR,06 (indicators 25+26).
9. Record status: RECSTS must be blank, 'A', or 'I' (else ERR,09, indicator 27).
10. Printing selection: exactly one of SEL1/SEL2 must be marked (else ERR,10, indicators
    28+29).
11. NKG (Cmd07 Accept): fall through to the dimension branches.

### 3.4 SST555 -- The Six Dimension Branches

All branches follow the same skeleton: dimension selection screen -> (sector handling) ->
(no-school multi-school picker) -> writer call.

| # | Condition | Dimension selection | Sector handling | Writer |
|---|---|---|---|---|
| 1 | OPT1 + SEL1 | CALL SST558 (INNUMB, CMDKEY; accept = 'KG') | Clear WRKIMG; copy ALL sectors from MKTPSC (MSPDIS -> WCNUMB) | CALL SST557 (INNUMB, INYMFR, INYMTO, RECSTS) |
| 2 | OPT1 + SEL2 | CALL SST558 | CALL SST556 (INNUMB, CMDKE1; accept = 'KG') | CALL SST557 |
| 3 | OPT2 + SEL1 | CALL SST640 (CRSSEL; accept = 'Y') | Clear WRKIMG; copy ALL sectors from MKTPSC | CALL SST560 (INNUMB, INYMFR, INYMTO, RECSTS) |
| 4 | OPT2 + SEL2 | CALL SST640 | CALL SST556 | CALL SST560 |
| 5 | OPT3 + SEL1 | CALL SST559 (CRSSEL; accept = 'Y') | Clear WRKIMG; copy ALL sectors from MKTPSC | CALL SST561 (INNUMB, INYMFR, INYMTO, RECSTS) |
| 6 | OPT3 + SEL2 | CALL SST559 | CALL SST556 | CALL SST561 |

In every branch: if the dimension selection returns its non-accept key, the main screen is
redisplayed with no error; if INSTR = 0, the multi-school picker SST632 is called and must
return 'Y' (else ERR,03, indicator 24, redisplay). The writers SST557/SST560/SST561, the
pickers SST558/SST559/SST556, and the final step SST562 are not staged.

### 3.5 SST555JQ -- Background Job Execution

1. OVRDBF WRKDEM and SCGIRX to &MBR1 (the members created by the controller).
2. &INYMTO = &INYMTC (character to numeric); CALL SST562 PARM(&INYMTO) (Not found).
3. ADDMBR + OVRDBF SGPOST1 &MBR1.
4. &FTYP = 'CSV'; CALL DEV584 (&TITLE, 'CSV', &MBR1, &EMAIL, &MSGTX1, &MSGTX2) -- &TITLE =
   'Students Records Extraction'; &MSGTX1 carries the default house-type legend note.
5. CALL DEV568 (&FNAM, 'MSG', &DOC, 36); &XDOCM1 |= &DOC; CPYTOIMPF SGPOST1 -> &XDOCM1
   (MBROPT(*ADD), RCDDLM(*CRLF), DTAFMT(*FIXED)).
6. MONMSG CPF2817 -> END (no records: skip the CSV copy and the e-mail).
7. CALL DEV568 (&FNAM, 'CSV', &DOC, 37); &XDOCMT |= &DOC; CPYTOIMPF SCGIRX -> &XDOCMT
   (MBROPT(*ADD), STMFCODPAG(*PCASCII), RCDDLM(*LF), STRDLM(*NONE), FLDDLM(X'05'),
   DECPNT(*PERIOD)).
8. MONMSG CPF2817 (no EXEC); MONMSG CPF2817 -> END.
9. MENU55 option 0200 -> &MSGTAR; MENU55 option 0214 -> &ATTTAR.
10. CALL SMLFTPC1 (&MSGFIL, &MSGTAR, 'CSV', &ATTFIL, &ATTTAR).
11. END: DLTOVR FILE(*ALL); ZAPMBR SGPOST1, WRKDEM, SCGIRX (&MBR1).

---

## 4. Logical Application Structure

| Component | Type | Layer | Responsibility |
|---|---|---|---|
| SST555CL | CLP | Tier 1 -- Controller | SGM580 authentication, per-run member creation (x7), screen call, job queue lookup (8228), immediate job submission, MSGJOBQ notification, cancel/accept cleanup |
| SST555 | RPG OPM | Tier 2 -- Selection | SCRN1 display, all validations, e-mail gate (SGM670), dimension branches (pickers + sector list build + writers), per-run store selection write |
| SST555FM | DSPF | Tier 2 -- Display | SCRN1 layout, field highlight indicators, command keys |
| SST558 / SST559 / SST640 | RPG OPM (pickers) | Tier 2 -- Dimension pickers | School/base, course unit, and course selection screens (SST558/SST559 not staged; SST640 staged) |
| SST632 | RPG OPM (picker, staged) | Tier 2 -- Multi-school picker | Forced when no school entered |
| SST556 | RPG OPM (picker, not staged) | Tier 2 -- Sector selection | Postal sector selection screen |
| SST557 / SST560 / SST561 | RPG OPM (writers, not staged) | Tier 2 -- Record writers (run in the interactive job) | Fill WRKDEM/SCGIRX by Base / Course / Course Unit |
| SST555JQ | CLP | Tier 3 -- Batch job | Re-override WRKDEM/SCGIRX, SST562 call, SGPOST1 member, stream files, CPF2817 guard, e-mail, cleanup |
| SST562 | not staged | Tier 3 -- Final extract step | Called with the To Yr/Mth; role Unable to determine from source code |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects Extract Students Recs By Postal Dis from the menu. SST555CL retrieves
   the user profile and calls SGM580 ('SCH', minimum level 1, program 'SST555'); on failure
   the program ends.
2. SST555CL obtains a unique member name (MBRGET), creates and overrides seven per-run
   work members (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX), and calls SST555
   with eleven parameters.
3. SST555 opens the MENUCTL system control record, builds the system date with century
   (DATE10 + DAT507), chains the user preference record (MENUPRF) for the logged-on user
   (the user number is retrieved but used only by the commented-out store check), and runs
   the e-mail check (SGM670) -- showing ERR,15 if the user has no e-mail address.
4. SCRN1 is displayed. The user marks X against exactly one dimension (Course Base /
   Course Code / Course Unit), optionally enters a School number, enters the Student Intake
   From and To Yr/Mth (YYYYMM), sets the Students Records status (default A; blank = both),
   and marks exactly one printing selection (Print All Postal Sector / To Select Postal
   Sector).
5. On each screen return the system validates (in order): e-mail address present; each
   dimension box X or blank; exactly one dimension marked; school exists (if entered) and
   is written to the per-run store file; From month mandatory/valid/in-range; To month
   mandatory/valid/in-range; To not before From; record status blank/A/I; exactly one
   printing selection.
   - Any failure: the relevant error message is shown and the offending field(s)
     highlighted; the screen is redisplayed.
6. **Cmd01 (Return):** the run is abandoned (CMDKEY = 'KA'); the controller removes the
   five selection members (the WRKDEM/SCGIRX removals are commented out) and ends without
   submitting anything.
7. **Cmd07 (Accept), all validations passed:** the dimension branch runs:
   - Base: SST558 school/base selection; "all sectors" rebuilds the postal list from the
     postal table, "select sectors" opens SST556; if no school was entered, the SST632
     multi-school picker runs and must return a selection; the SST557 writer runs.
   - Course: SST640 course selection; same sector handling; SST632 if needed; the SST560
     writer runs.
   - Course Unit: SST559 course unit selection; same sector handling; SST632 if needed; the
     SST561 writer runs.
8. SST555CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the To Yr/Mth to character, and immediately submits the background job
   SST555JQ (member name + To Yr/Mth).
9. SST555CL sends the job queue notification (MSGJOBQ, identifier "SST555JQ") and ends.
10. The background job SST555JQ re-overrides the WRKDEM and SCGIRX members, calls SST562
    (not staged) with the To Yr/Mth, creates the SGPOST1 message member, builds the message
    and CSV stream files (DEV584/DEV568 + CPYTOIMPF x2), and -- if records exist (CPF2817
    guard) -- looks up the e-mail targets (MENU55 options 0200/0214) and e-mails the CSV via
    SMLFTPC1.
11. At END the job clears all overrides and removes the SGPOST1, WRKDEM, and SCGIRX
    members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Extract Students Recs By Postal Dis from menu] --> B[Controller SGM580 auth SCH min level 1]
    B -- not OK --> Z0[Program ends]
    B -- OK --> C[Seven per-run members created and overridden, SST555 called]
    C --> D[SCRN1 selection screen, record status defaults to A]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CMDKEY KA, selection members removed, no job submitted]
    E -- no --> G{User has email address in employee master}
    G -- no --> D
    G -- yes --> H{Exactly one dimension marked X: Base, Course, or Course Unit}
    H -- no --> D
    H -- yes --> I{School valid when entered and written to per-run store file}
    I -- no --> D
    I -- yes --> J{From and To Yr/Mth valid, in range, To not before From}
    J -- no --> D
    J -- yes --> K{Record status blank, A, or I}
    K -- no --> D
    K -- yes --> L{Exactly one printing selection marked}
    L -- no --> D
    L -- yes --> M{Dimension branch}
    M -- Base --> N[SST558 school and base selection]
    M -- Course --> O[SST640 course selection]
    M -- Course Unit --> P[SST559 course unit selection]
    N --> Q{Printing selection}
    O --> Q
    P --> Q
    Q -- all sectors --> R[Postal list rebuilt from postal table into per-run WRKIMG]
    Q -- select sectors --> S[SST556 sector selection screen]
    R --> T{School entered}
    S --> T
    T -- no --> U[SST632 multi-school picker, must return a selection]
    T -- yes --> V[Writer runs: SST557 Base, SST560 Course, SST561 Course Unit]
    U -- none selected --> D
    U -- selected --> V
    V --> W[Controller looks up job queue from menu option 8228 via MENU16]
    W --> X[SBMJOB SST555JQ immediate, member name plus To Yr/Mth]
    X --> Y[MSGJOBQ notification SST555JQ, controller ends]
    Y --> AA[Job calls SST562 with To Yr/Mth, builds message and CSV stream files]
    AA --> AB{Records exist}
    AB -- no --> AC[CPF2817, e-mail skipped, cleanup]
    AB -- yes --> AD[MENU55 targets 200 and 214, SMLFTPC1 e-mails the CSV]
    AD --> AC
```

---

## 6. Decision Logic

### 6.1 SCRN1 Validation Order

| Order | Field / Condition | Check | Failure |
|---|---|---|---|
| 1 | E-mail address | Present in the employee master (SGM670) | ERR,15 "You do not have email address in employee master." -- no highlight |
| 2 | Course Base box | X or blank | ERR,13 "Please select by 'X' !" -- *IN21 |
| 3 | Course Code box | X or blank | ERR,13 -- *IN22 |
| 4 | Course Unit box | X or blank | ERR,13 -- *IN23 |
| 5 | Dimension combination | Exactly one of the three marked | ERR,01 "Please select only One from the THREE listed !" -- the marked box(es) |
| 6 | School (entered) | Exists in the store master | ERR,11 "School specified is not exist, please check !" -- *IN24 |
| 7 | From Yr/Mth | Not zero (blank) | ERR,04 "Student Intake From Date must not be blank !" -- *IN25 |
| 8 | From Yr/Mth | Forms a valid calendar month (SGM525) | ERR,07 "Intake From Date is not valid !" -- *IN25 |
| 9 | From Yr/Mth | Within the allowed year range (DAT506) | Validator's own message verbatim -- *IN25 |
| 10 | To Yr/Mth | Not zero (blank) | ERR,05 "Student Intake To Date must not be blank !" -- *IN26 |
| 11 | To Yr/Mth | Forms a valid calendar month (SGM525) | ERR,08 "Intake To Date is not valid !" -- *IN26 |
| 12 | To Yr/Mth | Within the allowed year range (DAT506) | Validator's own message verbatim -- *IN26 |
| 13 | From vs To | To not earlier than From | ERR,06 "Student Intake To Date cannot be earlier that From Date !" -- *IN25 + *IN26 |
| 14 | Record status | Blank, A, or I only | ERR,09 "Please input 'A' or 'I' only !" -- *IN27 |
| 15 | Printing selection | Exactly one of the two marked | ERR,10 "Please select either one of the Printing Selection !" -- *IN28 + *IN29 |

All validations run on every screen return; the OPT1 and SEL1 highlight indicators are
cleared at the start of each return (MOVEA '0000000').

### 6.2 Dimension Branch Decision

| Condition | Path |
|---|---|
| OPT1 <> blank AND SEL1 <> blank | SST558 -> (return must be 'KG') -> WRKIMG cleared + all MKTPSC sectors copied -> (INSTR = 0: SST632, must return 'Y') -> SST557 |
| OPT1 <> blank AND SEL2 <> blank | SST558 -> (INSTR = 0: SST632) -> SST556 (must return 'KG') -> SST557 |
| OPT2 <> blank AND SEL1 <> blank | SST640 -> (must return 'Y') -> WRKIMG cleared + all sectors -> (INSTR = 0: SST632) -> SST560 |
| OPT2 <> blank AND SEL2 <> blank | SST640 -> (INSTR = 0: SST632) -> SST556 -> SST560 |
| OPT3 <> blank AND SEL1 <> blank | SST559 -> (must return 'Y') -> WRKIMG cleared + all sectors -> (INSTR = 0: SST632) -> SST561 |
| OPT3 <> blank AND SEL2 <> blank | SST559 -> (INSTR = 0: SST632) -> SST556 -> SST561 |
| Any picker returns its non-accept key | Main screen redisplayed, no error (silent return) |
| SST632 returns other than 'Y' | ERR,03, *IN24, main screen redisplayed |

### 6.3 Job Submission (SST555CL)

| Condition | Action |
|---|---|
| SGM580 not 'OK' | GOTO END: DLTOVR FILE(*ALL); program ends (nothing created) |
| CMDKEY = 'KA' (Cmd01) | GOTO END1: DLTOVR FILE(*ALL); ZAPMBR WRKBSE/WRKDLC/WRKTER/WRKDPT/WRKIMG; end (no job) |
| CMDKEY = 'KG' (Cmd07, writers ran) | MENU16 (8228) -> &JOBQ; &INYMTC = &INYMTO; SBMJOB SST555JQ PARM(&MBR1 &INYMTC) JOBQ(&JOBQ) -- immediate; MSGJOBQ 'SST555JQ'; END1 cleanup; END |

### 6.4 Batch Job Routing (SST555JQ)

| Condition | Action |
|---|---|
| Job start | OVRDBF WRKDEM, SCGIRX to &MBR1; &INYMTO = &INYMTC; CALL SST562 (&INYMTO); ADDMBR/OVRDBF SGPOST1 |
| (always) | DEV584; DEV568 (MSG 36); CPYTOIMPF SGPOST1 -> message stream file |
| CPF2817 after message copy | GOTO END (skip CSV copy and e-mail) |
| (data present) | DEV568 (CSV 37); CPYTOIMPF SCGIRX -> CSV stream file (PC-ASCII, LF, FLDDLM X'05') |
| (data present) | MENU55 0200/0214; SMLFTPC1 |
| END | DLTOVR FILE(*ALL); ZAPMBR SGPOST1, WRKDEM, SCGIRX |

---

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Controller start | SGM580 result not 'OK' | Program ends (no screen shown) |
| Controller start | SGM580 'OK' | Per-run members created; SST555 SCRN1 shown |
| Screen displayed (SCRN1) | Cmd01 (Return, *INKA) | Cancelled -- CMDKEY 'KA'; controller removes selection members; no job submitted |
| Screen displayed (SCRN1) | Any return with a validation failure | Screen redisplayed with ERROR text and the offending field highlight(s) |
| Screen displayed (SCRN1) | No e-mail address (SGM670) | Screen redisplayed with ERR,15 (acceptance blocked) |
| Screen displayed (SCRN1) | Cmd07 (Accept, *INKG), all validations passed | Dimension branch: picker -> (sector handling) -> (multi-school if needed) -> writer |
| Dimension branch | Picker returns non-accept key | Main screen redisplayed (no error) |
| Dimension branch | SST632 returns no school | Main screen redisplayed with ERR,03 |
| Writers complete | CMDKEY 'KG' returned to controller | MENU16 queue lookup; immediate SBMJOB SST555JQ; MSGJOBQ notification; controller cleanup and end |
| Job start (SST555JQ) | Members re-overridden | SST562 (Not found) called with To Yr/Mth |
| Job after SST562 | Stream files built | CPF2817 guard: no data -> END cleanup; data present -> e-mail via SMLFTPC1 |
| END (job) | -- | DLTOVR FILE(*ALL); ZAPMBR SGPOST1/WRKDEM/SCGIRX; job ends |

---

## 8. Business Rules

The full Business Rules content below is embedded verbatim from
`SST555-Business-Rules-Wiki.md` (section 4). All 20 rules are reproduced in full.

### BR-001: The User Is Authenticated Against School Code 'SCH' at Minimum Level 1

**Rule:** Before anything else, the controller retrieves the user profile and calls SGM580
with school code 'SCH', the user profile, minimum access level 1, program name 'SST555', and
receives back the user number, access level, authorized store, and special level. If SGM580
does not return 'OK', the program ends without showing any screen.

**Business Impact:**
- Users without school access at level 1 or above cannot open the module.
- The authorized store (&STRNUM) and special level (&SPELVL) returned by SGM580 are NOT
  passed on to SST555 or the background job in the staged source -- they are retrieved but
  unused downstream.

**Source:** SST555CL lines 42-45 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR
&USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' THEN(GOTO END)).

---

### BR-002: The User Must Have an E-Mail Address in the Employee Master

**Rule:** At screen start (and re-checked on every screen return), the system calls SGM670
with the user profile. If the result is not 'Y', the error "You do not have email address in
employee master." is displayed and the selection cannot be accepted.

**Business Impact:**
- Users without an e-mail address in the employee master can view the screen but can never
  submit the extract.
- This gate is active (modification 031214).

**Source:** SST555 lines 109-115 (startup: MOVE *BLANKS QDWNYN; CALL SGM670; IF QDWNYN IFNE
'Y' -> MOVEL ERR,15 ERROR) and lines 130-133 (on every return: IF QDWNYN IFNE 'Y' -> ERR,15,
GOTO START).

---

### BR-003: The Store-Authorization Check Is Disabled (Commented Out)

**Rule:** A former check (modification 18023) called SGM527 with the user number and the
entered school to test whether the user is authorized for that school. In the staged source
the SGM527 call and its error branch are commented out, leaving only the store-existence
check (BR-005). The error "You are not authorised to access this school." (ERR,14) is
therefore not reachable in the staged source.

**Business Impact:**
- Any authenticated user can extract for ANY school that exists -- there is no per-school
  restriction in the staged source.
- Whether the live system still enforces school authorization at the menu layer is Unable to
  determine from source code.

**Source:** SST555 lines 210-221 (MOVEL *BLANK OUTCDA; SGM527 call and IFEQ/ELSE branch
commented out; live code is the trailing ENDIF only).

---

### BR-004: Exactly One Print Dimension Must Be Marked With X

**Rule:** The user must mark the letter X against exactly one of the three dimensions:
Course Base (OPT1), Course Code (OPT2), or Course Unit (OPT3). A value other than X or
blank in any box is refused; zero boxes or two or more boxes marked is refused.

**Business Impact:**
- Fail (wrong mark): "Please select by 'X' !" -- the offending box highlighted.
- Fail (none or more than one marked): "Please select only One from the THREE listed !" --
  the marked box(es) highlighted.

**Source:** SST555 lines 139-198 (per-box IFNE *BLANK ANDNE 'X' -> ERR,13; six combination
tests -> ERR,01 with the appropriate indicator set).

---

### BR-005: A Single School, If Given, Must Exist and Is Written to the Per-Run File

**Rule:** If the user enters a school number, the number must exist in the store master
(TBLSTR); if it does, the store short name is displayed next to the field, and the store
number is written (update, replace if present) to the per-run WRKDLC member under the store
key. A blank school means the multi-school picker will be used (BR-006).

**Business Impact:**
- Fail: "School specified is not exist, please check !" -- school field highlighted.
- The per-run store selection carries the school scope into the pickers and writers.

**Source:** SST555 lines 200-229 (INSTR CHAINTBLSTR 98 -> ERR,11, indicator 24; on match
WTRNAM = STSHRT; then INSTR CHAINWRKDLC 87 -> WSTORE = INSTR, WRITER WRKDLC).

---

### BR-006: With No School Entered, the Multi-School Picker Is Forced and Must Return a Selection

**Rule:** In every dimension branch, if no school was entered (INSTR = 0), the multi-school
picker (SST632) is called. If the picker does not return 'Y' (a school selected), the error
"No School being selected, please check !" is shown and the screen is redisplayed.

**Business Impact:**
- A school scope (single or multiple) is always in force -- the extract can never run
  unscoped at the school level.
- SST632 is staged in _SUBPROGRAMS; its own selection mechanics are documented by its
  source.

**Source:** SST555 lines 377-385, 408-416, 462-470, 493-501, 547-555, 578-586 (INSTR IFEQ 0
-> CALL SST632 PARM *BLANK MSCH; MSCH IFNE 'Y' -> ERR,3, indicator 24, GOTO START).

---

### BR-007: The Student Intake From Yr/Mth Is Mandatory, Valid, and Within the Allowed Year Range

**Rule:** The From Yr/Mth must not be blank (zero). It must form a real calendar month (the
system builds a first-day date from the month and validates it), and it must fall within the
year range accepted by the shared year range validator (DAT506), which displays its own
message on failure.

**Business Impact:**
- Fail (blank): "Student Intake From Date must not be blank !"
- Fail (invalid month): "Intake From Date is not valid !"
- Fail (out of year range): the shared validator's own message.
- In every case the From field is highlighted.

**Source:** SST555 lines 233-271 (INYMFR IFEQ 0 -> ERR,04, indicator 25; month build via
DAT507; SGM525 validity -> ERR,7; DAT506 year range -> validator message).

---

### BR-008: The Student Intake To Yr/Mth Is Mandatory, Valid, In-Range, and Not Before the From Month

**Rule:** The To Yr/Mth is checked exactly like the From month (mandatory, valid calendar
month, within the allowed year range), and additionally must not be earlier than the From
month.

**Business Impact:**
- Fail (blank): "Student Intake To Date must not be blank !"
- Fail (invalid month): "Intake To Date is not valid !"
- Fail (out of year range): the shared validator's own message.
- Fail (To earlier than From): "Student Intake To Date cannot be earlier that From Date !"
  -- both month fields highlighted.

**Source:** SST555 lines 273-311 (INYMTO checks, ERR,05/ERR,8, indicator 26) and lines 313-317
(INYMFR IFGT INYMTO -> ERR,06, indicators 25+26).

---

### BR-009: Student Record Status Is Blank, A, or I -- With A Default of A

**Rule:** The Students Records field accepts blank (both active and inactive), 'A' (active),
or 'I' (inactive). Any other value is refused. The field is pre-set to 'A' at program start
(modification 17082; previously blank). Per the 17/08/2012 and 18/02/2013 modifications,
active/inactive is judged against the FIRST DAY of the To Yr/Mth: Active = student end date
>= 1st day of To Yr/Mth; Inactive = student end date < 1st day of To Yr/Mth.

**Business Impact:**
- Fail: "Please input 'A' or 'I' only !" -- status field highlighted.
- The screen shows the definitions and a pink advisory: "Note: If select all active &
  inactive students, pls specify school" -- this advisory is display text only; the staged
  code does not enforce a school when the status is blank.

**Source:** SST555 line 78 (MOVEL 'A' RECSTS, 17082); lines 321-327 (RECSTS validation,
ERR,09, indicator 27); program header lines 14-25 (active/inactive criteria); SST555FM lines
115-122 (screen text and note).

---

### BR-010: Exactly One Printing Selection Must Be Marked

**Rule:** The user must mark exactly one of the two printing selections: "Print All Postal
Sector" (SEL1) or "To Select Postal Sector" (SEL2). Both blank or both marked is refused.
(Unlike the dimension boxes, the selection boxes are tested for blank/non-blank only -- the
character entered is not required to be X.)

**Business Impact:**
- Fail: "Please select either one of the Printing Selection !" -- both selection boxes
  highlighted.

**Source:** SST555 lines 331-343 (SEL1 IFEQ *BLANK AND SEL2 IFEQ *BLANK -> ERR,10; SEL1
IFNE *BLANK AND SEL2 IFNE *BLANK -> ERR,10; indicators 28+29).

---

### BR-011: The Print Dimension Drives Which Selection Screen and Writer Runs

**Rule:** The marked dimension selects the path:
- Course Base: the school/dimension selection screen SST558 opens (with the user number); a
  return other than 'KG' reopens the main screen; the writer SST557 runs.
- Course Code: the course selection screen SST640 opens; a return other than 'Y' reopens the
  main screen; the writer SST560 runs.
- Course Unit: the course unit selection screen SST559 opens; a return other than 'Y'
  reopens the main screen; the writer SST561 runs.

All three writers receive the user number, From Yr/Mth, To Yr/Mth, and the record status.
The writers themselves are not staged.

**Business Impact:**
- The user is taken through the dimension's own selection screen (for example, picking which
  base or course to extract) before the records are written.
- What records each writer produces (filters, output fields, how WRKDEM/SCGIRX are filled)
  is Unable to determine from source code (writers not staged).

**Source:** SST555 lines 350-430 (Base branch: SST558, SST557), 436-516 (Course branch:
SST640, SST560), 521-601 (Course Unit branch: SST559, SST561).

---

### BR-012: All Postal Sectors vs a Hand-Picked Set

**Rule:**
- "Print All Postal Sector" (SEL1): the per-run postal list (WRKIMG) is cleared, then every
  postal sector in the postal table (MKTPSC) is copied into it (the sector description is
  moved to the list record's number field).
- "To Select Postal Sector" (SEL2): the sector selection screen SST556 opens (with the user
  number); a return other than 'KG' reopens the main screen. SST556 is not staged.

**Business Impact:**
- With "all sectors", the postal list is rebuilt from the postal table on every run.
- With "select sectors", the picked set is held for the writers; the exact mechanics of
  SST556 are Unable to determine from source code.

**Source:** SST555 lines 360-375 / 445-460 / 530-45 (clear WRKIMG; SETLL/READ MKTPSC,
MOVEL MSPDIS WCNUMB, WRITER WRKIMG) and lines 401-423 / 503-508 / 588-593 (SEL2 -> CALL
SST556).

---

### BR-013: One Background Job Is Submitted Immediately -- There Is No Scheduling

**Rule:** After the writers have run, the controller submits exactly one background job
(SST555JQ) with the per-run member name and the To Yr/Mth (numeric-to-character conversion,
modification 080812). The job is submitted with no schedule -- it starts immediately on the
menu-configured job queue. (This module has no run-at date/time fields, unlike the
enrolment download modules.)

**Business Impact:**
- The user cannot defer the run; the extract starts as soon as the user accepts.
- The pre-080812 submission (member name only) is preserved as a comment for reference.

**Source:** SST555CL lines 90-96 (commented old SBMJOB; CHGVAR &INYMTC VALUE(&INYMTO);
SBMJOB CALL PGM(SST555JQ) PARM(&MBR1 &INYMTC) JOB(SST555JQ) JOBQ(&JOBQ) -- no SCDDATE).

---

### BR-014: The Job Queue Name Comes From the Menu System (Option 8228)

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via MENU16). The queue name is not hardcoded.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change.
- If the menu option value is missing or empty, the job queue resolution behaviour depends
  on MENU16 -- Unable to determine from source code.

**Source:** SST555CL lines 83-88 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &JOBQ = &CTLQAL).

---

### BR-015: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SST555JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SST555CL line 98 (CALL MSGJOBQ PARM('SST555JQ')).

---

### BR-016: Seven Per-Run Work Members Isolate Concurrent Runs

**Rule:** The controller obtains a unique member name (MBRGET) and adds and overrides seven
per-run members: WRKBSE (by Course Base), WRKDPT (by Course Code), WRKTER (by Course Unit),
WRKDLC (by Store), WRKIMG (by Store Postal Code), WRKDEM (store student records), and
SCGIRX (store student records output). The background job re-overrides WRKDEM and SCGIRX to
the same member, adds/overrides its own SGPOST1 message member, and removes SGPOST1,
WRKDEM, and SCGIRX at the end.

**Business Impact:**
- Concurrent users do not interfere with each other: each run works on its own members.
- On cancel, the controller removes the five selection members (WRKBSE, WRKDLC, WRKTER,
  WRKDPT, WRKIMG); the WRKDEM and SCGIRX removals are commented out in the controller
  (080812) -- but since no job is submitted on cancel, those members are left in place until
  reused or purged. This is a minor storage-hygiene observation.

**Source:** SST555CL lines 51-73 (MBRGET; ADDMBR/OVRDBF x7), lines 100-107 (END1: DLTOVR
FILE(*ALL); ZAPMBR x5 live, x2 commented); SST555JQ lines 52-60 (OVRDBF WRKDEM/SCGIRX;
ADDMBR/OVRDBF SGPOST1) and lines 138-141 (END: DLTOVR; ZAPMBR SGPOST1/WRKDEM/SCGIRX).

---

### BR-017: The Final Extract Step (SST562) Runs in the Background Job

**Rule:** At the start of the background job, SST562 is called with the To Yr/Mth (the
parameter passed by the controller, modification 080812). SST562 is not staged.

**Business Impact:**
- The role of SST562 in preparing the final data (for example, filtering WRKDEM/SCGIRX by
  the To month) is Unable to determine from source code.

**Source:** SST555JQ lines 55-57 (CHGVAR &INYMTO VALUE(&INYMTC); CALL SST562 PARM(&INYMTO);
the pre-080812 no-parameter call is preserved as a comment).

---

### BR-018: No E-Mail Is Sent When There Is No Data

**Rule:** After the e-mail message stream file is copied, the job checks for the message ID
CPF2817 ("No records in file"). If it occurs, the job jumps to END -- the CSV copy, the
target lookups, and the e-mail are all skipped, and cleanup still runs.

**Business Impact:**
- When the extract produced no records, no e-mail is sent; the job cleans up and ends.

**Source:** SST555JQ line 79 (MONMSG MSGID(CPF2817) EXEC(GOTO CMDLBL(END)) after the SGPOST1
copy). Two further MONMSG CPF2817 statements appear after the CSV copy (lines 101 and 103);
the second has the GOTO END action.

---

### BR-019: The CSV and Message Are Copied to Stream Files and E-Mailed to a Configured Recipient

**Rule:** The job builds the e-mail via the unstaged helpers: DEV584 retrieves/creates the
message text (with a built-in default note explaining the house-type codes), DEV568 builds
the stream-file names, and the SGPOST1 member is copied to a CRLF-delimited fixed-length
message stream file, then the SCGIRX member is copied to a PC-ASCII, LF-delimited CSV stream
file with the ENQ (X'05') field delimiter and period decimal point. The e-mail message and
attachment targets are looked up from the menu system (options 0200 and 0214 via MENU55),
and SMLFTPC1 delivers the attachment. The menu comment says "optione# 200 & 214" (sic) but
the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- The CSV uses an ENQ character as the field separator rather than a comma -- recipients
  must handle that delimiter.
- SMLFTPC1, DEV584, DEV568, and the target semantics are Unable to determine from source
  code (not staged).
- The default e-mail note text (house-type legend: H=HDB, A=Aptment, C/K=Bldg,Condo,
  U=Walkup, S=Landed, B/G/P/W=ReferSingPost) is embedded in the job source with the
  original spelling.

**Source:** SST555JQ lines 43-46 (&MSGTX1 default), lines 62-79 (DEV584, DEV568 MSG 36,
CPYTOIMPF SGPOST1), lines 86-103 (DEV568 CSV 37, CPYTOIMPF SCGIRX with FLDDLM(X'05')),
lines 112-135 (MENU55 0200/0214, SMLFTPC1).

---

### BR-020: Cmd01 (Return) Cancels the Run and Removes the Selection Members

**Rule:** Pressing Cmd01 sets the command key to 'KA' and returns to the controller, which
removes the five selection work members (WRKBSE, WRKDLC, WRKTER, WRKDPT, WRKIMG) and clears
all file overrides. No job is submitted.

**Business Impact:**
- Cancelling at any point before acceptance discards the run cleanly; nothing is submitted.

**Source:** SST555 lines 124-127 (*INKA -> CMDKEY 'KA', GOTO END) and SST555CL lines 79-81,
100-107 (IF &CMDKEY = 'KA' THEN(GOTO END1); END1 cleanup).

---

## 9. User Stories

The full User Stories content below is embedded from `SST555-User-Stories.md`. All 5 stories
are reproduced in full.

### US-001: Open the Module and Pass the Access Checks

**As a** authorised school administration user,
**I want to** open the Extract Students Recs By Postal Dis module from the menu and be
checked for access and for a valid e-mail address,
**so that** only users who can be e-mailed the result can run the extract.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have school access at level 1 or above (school code 'SCH'), when I select the menu
  option, then the selection screen (SCRN1) opens.
- Given I do not have school access at level 1 or above, when I select the menu option, then
  the program ends without showing any screen (BR-001).
- Given I have no e-mail address in the employee master, when I open the screen and try to
  accept, then the system shows "You do not have email address in employee master." and the
  screen is redisplayed (BR-002).
- Given I have an e-mail address, then no e-mail-related error is shown.
- Given I enter a school that I am not authorised for, when I return the screen, then the
  staged source performs NO authorization check for that school (the former check is
  commented out, BR-003) -- the school only has to exist (BR-005).

**Business Rules Covered:** BR-001 (SGM580 authentication), BR-002 (e-mail address gate),
BR-003 (store authorization disabled), BR-005 (school existence)

#### User Interface

**Screen:** SCRN1 (SST555FM; identifier 'SST555' at row 2 col 2; title " Student Report
Printing By Postal-Code " at row 2 col 18; date/time top right; footer row 23; error line
row 22; command keys "Cmd 01 = Return" (row 24 col 2) and "Cmd 07 = Accept" (row 24 col 65,
highlighted red)). Authentication and the e-mail check show no screen of their own -- the
e-mail failure is shown on the ERROR line of SCRN1.

---

### US-002: Choose How the Records Are Grouped

**As a** school administration user,
**I want to** choose one grouping for the student records -- by Course Base, by Course
Code, or by Course Unit -- with the system taking me to the matching selection screen,
**so that** the extract is organised the way I need it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark X against "Course Base", when I accept, then the base/school selection screen
  (SST558) opens for me to choose the base scope (BR-011).
- Given I mark X against "Course Code", when I accept, then the course selection screen
  (SST640) opens (BR-011).
- Given I mark X against "Course Unit", when I accept, then the course unit selection screen
  (SST559) opens (BR-011).
- Given I mark anything other than X (or blank) in a dimension box, when I return the
  screen, then the system shows "Please select by 'X' !" and highlights that box.
- Given I mark none of the three dimension boxes, or two or more of them, when I return the
  screen, then the system shows "Please select only One from the THREE listed !" and
  highlights the marked box(es).
- Given I back out of the dimension selection screen without completing it, then the main
  selection screen is simply redisplayed with no error.

**Business Rules Covered:** BR-004 (exactly one dimension, X only), BR-011 (dimension drives
picker and writer)

#### User Interface

**Screen:** SCRN1. The three dimension boxes are at row 5 (Course Base), row 6 (Course
Code), and row 7 (Course Unit), col 9 -- one character each, with the labels to their right.
The offending box is highlighted when a validation fails.

---

### US-003: Scope the Extract to Schools

**As a** school administration user,
**I want to** restrict the extract to a single school I type in, or to several schools via
the multi-school picker,
**so that** the extract covers only the schools I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a school number that exists in the store master and return the screen, then
  the store short name is displayed next to the School field and the school is written to
  the per-run store selection (BR-005).
- Given I type a school number that does not exist and return the screen, then the system
  shows "School specified is not exist, please check !" and highlights the School field.
- Given I leave the School field blank and accept, then the multi-school picker (SST632)
  opens automatically (BR-006).
- Given the multi-school picker opens and I select one or more schools, then processing
  continues to the writers.
- Given the multi-school picker opens and I select no school, then the system shows "No
  School being selected, please check !" and returns me to the main screen with the School
  field highlighted.
- Given the screen field text, when I leave the School field blank, then the extract is
  scoped by the picker selection, never by "all schools" (the field text reads "( Blank to
  SELECT authorised Schools )").

**Business Rules Covered:** BR-005 (single school must exist, written to per-run file),
BR-006 (multi-school picker forced when blank)

#### User Interface

**Screen:** SCRN1. The School field is at row 9 col 27 (3 digits), the label "For
School......:" at col 9, the hint "( Blank to SELECT authorised Schools )" at col 32, and
the store short name displays at row 10 col 27. No F-key on this screen opens a school
picker directly -- the picker is invoked by the program when the field is left blank.

---

### US-004: Choose the Intake Period, Record Status, and Postal Sectors

**As a** school administration user,
**I want to** give the student intake period, choose active, inactive, or both student
records, and choose either all postal sectors or a hand-picked set,
**so that** the extract covers exactly the records I need.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the From Yr/Mth blank, when I return the screen, then the system shows
  "Student Intake From Date must not be blank !" and highlights the From field.
- Given I type a value that is not a real month (for example 202613) in From Yr/Mth, when I
  return the screen, then the system shows "Intake From Date is not valid !" and highlights
  the From field.
- Given I type a month outside the allowed year range, when I return the screen, then the
  system shows the range error message and highlights the field.
- Given I leave the To Yr/Mth blank, when I return the screen, then the system shows
  "Student Intake To Date must not be blank !" and highlights the To field.
- Given I type an invalid month or an out-of-range month in To Yr/Mth, when I return the
  screen, then the system shows "Intake To Date is not valid !" (or the range message) and
  highlights the To field.
- Given I type a To Yr/Mth earlier than the From Yr/Mth, when I return the screen, then the
  system shows "Student Intake To Date cannot be earlier that From Date !" and highlights
  both month fields.
- Given the Students Records field defaults to A, then the extract covers active students by
  default -- active meaning the student end date is on or after the first day of the To
  Yr/Mth (BR-009).
- Given I clear the Students Records field (blank), then the extract covers both active and
  inactive students; the screen shows a pink note advising to specify a school in that case
  (advisory only -- not enforced by the code).
- Given I type anything other than blank, A, or I in Students Records, when I return the
  screen, then the system shows "Please input 'A' or 'I' only !" and highlights the field.
- Given I leave both printing selections unmarked, or mark both, when I return the screen,
  then the system shows "Please select either one of the Printing Selection !" and
  highlights both boxes.
- Given I mark "Print All Postal Sector", then every postal sector in the postal table is
  used for the extract.
- Given I mark "To Select Postal Sector", when I accept, then the sector selection screen
  (SST556) opens for me to pick the sectors (BR-012).
- Given I back out of the sector selection screen without completing it, then the main
  selection screen is simply redisplayed with no error.

**Business Rules Covered:** BR-007 (From month), BR-008 (To month, ordering), BR-009
(record status), BR-010 (exactly one printing selection), BR-012 (all vs selected sectors)

#### User Interface

**Screen:** SCRN1. From Yr/Mth is at row 12 col 27 and To Yr/Mth at row 12 col 47 (each 6
digits, YYYYMM; "(YYYYMM)" hint at col 54). Students Records is at row 14 col 27 (one
character) with the legend at col 29 ("Blank=Both active and inactive"; "A=Active (Student
End Date >= 1st day of To Yr/Mth)" row 15; "I=Inactive (Student End Date <1st day of To
Yr/Mth)" row 16) and the pink advisory note at row 17. The printing selections are at row 19
(Print All Postal Sector) and row 20 (To Select Postal Sector), col 9, with labels at col 11.
The offending field is highlighted when a validation fails.

---

### US-005: Receive the Extracted Data by E-Mail

**As a** school administration user,
**I want to** have the background extract job start immediately after I accept and e-mail
me the result CSV,
**so that** I receive the data without manual file handling.

**Priority:** P0 -- Must Have | **Confidence:** Medium (writers, final step, and email
helpers not staged)

#### Acceptance Criteria

- Given I press Cmd07 with a valid selection, then the dimension selection, (if needed) the
  multi-school picker, (if needed) the sector selection, and the record writer run in
  sequence, and ONE background job (named SST555JQ) is submitted immediately -- this module
  has no scheduled-run option (BR-013).
- Given the job is submitted, then a job queue notification message identifying the job as
  "SST555JQ" is sent for me when the job completes (BR-015).
- Given the target job queue name is maintained in the menu system (option value 8228), then
  the job is placed on that queue without any change to this module (BR-014).
- Given the job runs, then the final extract step (SST562, not staged) is called with my To
  Yr/Mth, and the e-mail message file and CSV stream file are built from the per-run work
  members (BR-017, BR-019).
- Given the extract produced no records, then no e-mail is sent and the job cleans up and
  ends (BR-018).
- Given records were produced, then the CSV is e-mailed as an attachment to a recipient
  resolved from menu configuration (options 200/214); the exact e-mail mechanics are Unable
  to determine from source code (SMLFTPC1 not staged).
- Given I receive the CSV, then it is PC-ASCII with LF line endings and uses the ENQ
  (control) character as the field separator rather than a comma (BR-019).
- Given the e-mail arrives, then its body includes the standard note explaining the
  house-type codes (H=HDB, A=Aptment, C/K=Bldg,Condo, U=Walkup, S=Landed, B/G/P/W=Refer
  SingPost).
- Given I press Cmd01 (Return) at any point before the writers finish, then nothing is
  submitted and my per-run selection members are removed (BR-020).

**Business Rules Covered:** BR-013 (immediate single job), BR-014 (queue from menu 8228),
BR-015 (completion notification), BR-016 (per-run members), BR-017 (SST562 final step),
BR-018 (no e-mail when no data), BR-019 (stream files and e-mail), BR-020 (cancel cleanup)

#### User Interface

No screen is shown while the job runs. The user returns to the menu after the writers
complete and the job is submitted. The CSV arrives as an e-mail attachment; the completion
message arrives on the user's job queue.

---

## 9A. Embedded ERD (Business View)

The full ERD content below is embedded from `SST555-ERD.md`. It is reproduced in full:
Entity Overview, the Figure 4 mermaid erDiagram, all Entity Definitions, Relationship
Descriptions, Key Design Notes, and Known Gaps and Migration Notes.

> **Module:** Extract Students Recs By Postal Dis (SST555CL / SST555 / SST555JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST555FM (DSPF), MENUCTL, MENUPRF, TBLSTR, MKTPSC, WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX, SGPOST1
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

### 9A.1 Entity Overview

The interactive part of this module touches control/preference files and six per-run
selection work files (the chosen base/course/course-unit scope, the chosen store, and the
postal list). The record writers (not staged) fill the per-run student record files; the
background job builds the e-mail message file and copies the per-run output file to the CSV
stream file.

| Business Entity | Physical File | Key | Role in this module | Staged? |
|---|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used for SGM580 authentication and the User Preference chain | System |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a 5-digit user number is retrieved but used only by the commented-out store check (BR-003) | CTLSRC (def not staged) |
| System Control | MENUCTL | control key 1 | Screen title, centred name, and footer shown on SCRN1 | CTLSRC |
| Store | TBLSTR | Store Number | Validates the single school entry and displays the store short name (SST555) | Staged (_SUBPROGRAMS) |
| Postal Sector | MKTPSC | (not staged) | Source of the "all sectors" list (sector description copied into the per-run postal list) | Not staged |
| Base Selection | WRKBSE (per-run member) | (not staged) | Per-run selection list by Course Base (built by the unstaged SST558/SST557) | Not staged |
| Course Selection | WRKDPT (per-run member) | (repurposed layout) | Per-run selection list by Course Code (built by the staged SST640 / unstaged SST560) | Staged (_SUBPROGRAMS; "Vendor/Dept/Sub Dept as Key" layout, repurposed) |
| Course Unit Selection | WRKTER (per-run member) | (not staged) | Per-run selection list by Course Unit (built by the unstaged SST559/SST561) | Not staged |
| School Selection | WRKDLC (per-run member) | Billing Store (WSTORE) | Per-run single-store selection written by SST555 | Staged (_SUBPROGRAMS; "Delivery Charge Work File" layout, repurposed) |
| Postal List | WRKIMG (per-run member) | (not staged) | Per-run list of postal sectors -- all sectors from the postal table, or the hand-picked set | Not staged |
| Student Extract Record | WRKDEM (per-run member) | (not staged) | Per-run store student records written by the unstaged writers | Not staged |
| Extract Output | SCGIRX (per-run member) | (not staged) | Per-run store student records output; copied to the CSV stream file by the job | Not staged |
| Download Message | SGPOST1 (per-run member) | (not staged) | E-mail message body; created and copied by the job | Not staged |

### 9A.2 ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. The seven per-run
> work files (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX) and MKTPSC/SGPOST1
> are not staged as definitions; their attributes are inferred from usage in
> SST555/SST555CL/SST555JQ and the CPYTOIMPF parameters.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string UserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenFooter
    }
    STORE {
        string StoreNumber PK
        string StoreName
        string StoreShortName
    }
    POSTAL_SECTOR {
        string SectorDescription
    }
    SCHOOL_SELECTION {
        string SelectedStore "Billing Store"
    }
    BASE_SELECTION {
        string BaseEntry "per-run list"
    }
    COURSE_SELECTION {
        string CourseEntry "per-run list"
    }
    COURSE_UNIT_SELECTION {
        string UnitEntry "per-run list"
    }
    POSTAL_LIST {
        string PostalEntry "per-run list"
    }
    STUDENT_EXTRACT_RECORD {
        string RecordFields "per unstaged writers"
    }
    EXTRACT_OUTPUT {
        string OutputRecord "CSV source"
    }
    DOWNLOAD_MESSAGE {
        string MessageBody
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    STORE ||--o| SCHOOL_SELECTION : "the entered school becomes the per-run selection"
    STORE ||--o{ STUDENT_EXTRACT_RECORD : "has zero or more extracted students"
    POSTAL_SECTOR ||--o{ POSTAL_LIST : "each sector can appear in the per-run list"
    POSTAL_LIST }o--|| STUDENT_EXTRACT_RECORD : "scopes the extracted records"
    STUDENT_EXTRACT_RECORD }o--|| EXTRACT_OUTPUT : "each record appears in the output"
    EXTRACT_OUTPUT ||--o| DOWNLOAD_MESSAGE : "the output is attached to the email"
```

> **Rendering note:** The three per-run dimension selection files (Base, Course, Course
> Unit) have no provable field-level relationship to the other entities from the staged
> source -- the programs that populate them (SST558/SST557, SST560, SST559/SST561) are not
> staged -- and are therefore described in the entity definitions and design notes rather
> than drawn with relationships.

### 9A.3 Entity Definitions

#### 9A.3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SST555CL
retrieves it (RTVUSRPRF) for SGM580 authentication, and SST555 reads the profile name
(SDS columns 254-263) to chain the User Preference record. No business attributes are
stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

#### 9A.3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SST555 chains it by user profile
name at startup and retrieves a 5-digit user number (INUSR# = MENUSR when found, 0 when
not). The retrieved value is used only by the commented-out store-authorization check
(BR-003); the staged source never uses it otherwise. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| User Number | Numeric 5,0 (MENUSR, from source usage) | Retrieved at startup; only referenced by the commented-out SGM527 check |

#### 9A.3.3 System Control (MENUCTL)

**Purpose:** Screen title, centred name, and footer for SCRN1. Opened, chained on key 1,
and closed at startup of SST555. Source library: BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Footer | Char (CTLSCR) | Bottom-of-screen footer on SCRN1 |

#### 9A.3.4 Store (TBLSTR)

**Purpose:** The store master. SST555 chains it on the entered school number to validate
the school (ERR,11 if missing) and to display the store short name. Definition staged in
_SUBPROGRAMS; source library BIBASSRC/MMSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Store Number | (chain key, from INSTR) | 3-digit store code entered on SCRN1 |
| Store Name | (from source usage) | Store name |
| Store Short Name | (STSHRT) | Displayed next to the School field on SCRN1 (WTRNAM) |

#### 9A.3.5 Postal Sector (MKTPSC)

**Purpose:** The postal sector table. When "Print All Postal Sector" is selected, SST555
reads every sector record and copies the sector description (MSPDIS) into the per-run
postal list (WRKIMG). Definition not staged; the attribute names are inferred from usage in
SST555.

| Field | Type | Business meaning |
|---|---|---|
| (sector key) | (not staged) | Chain/read key of the postal table |
| Sector Description | (MSPDIS, from source usage) | Copied into the per-run postal list record (WCNUMB field) |

#### 9A.3.6 Base Selection (WRKBSE, per-run member)

**Purpose:** Per-run work file holding the selected base scope for the "by Course Base"
path. Created and overridden by the controller; populated by the unstaged SST558 (school/
base selection) and consumed by the unstaged writer SST557. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| (base entries) | (not staged) | The chosen base selection list; layout Unable to determine from source code |

#### 9A.3.7 Course Selection (WRKDPT, per-run member)

**Purpose:** Per-run work file holding the selected course scope for the "by Course Code"
path. Created and overridden by the controller; populated by the staged course selection
screen SST640 and consumed by the unstaged writer SST560. Physical file: WRKDPT (staged in
_SUBPROGRAMS; staged layout is "Vendor/Dept/Sub Dept as Key" -- repurposed here).

| Field | Type | Business meaning |
|---|---|---|
| (course entries) | (staged layout fields) | The chosen course selection list under the repurposed layout; exact field usage Unable to determine from source code |

#### 9A.3.8 Course Unit Selection (WRKTER, per-run member)

**Purpose:** Per-run work file holding the selected course-unit scope for the "by Course
Unit" path. Created and overridden by the controller; populated by the unstaged SST559 and
consumed by the unstaged writer SST561. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| (course unit entries) | (not staged) | The chosen course-unit selection list; layout Unable to determine from source code |

#### 9A.3.9 School Selection (WRKDLC, per-run member)

**Purpose:** Per-run selection work file: when a single store is chosen, its number is
written under Billing Store (WSTORE) by SST555. SST555CL creates the member; SST555 writes
it; the controller removes it on both the accept and cancel paths. Physical file: WRKDLC
(staged in _SUBPROGRAMS; staged layout is the "Delivery Charge Work File" -- repurposed
here).

| Field | Type | Business meaning |
|---|---|---|
| Selected Store | Numeric 3,0 (WSTORE, key) | The chosen single school number |

#### 9A.3.10 Postal List (WRKIMG, per-run member)

**Purpose:** Per-run list of postal sectors. For "Print All Postal Sector", SST555 clears
the member and writes one record per sector in the postal table (sector description copied
into the record's number field, WCNUMB). For "To Select Postal Sector", the unstaged
SST556 is the picker that fills the list. Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Postal Entry | (WCNUMB, from source usage) | Holds the postal sector description copied from the postal table |

#### 9A.3.11 Student Extract Record (WRKDEM, per-run member)

**Purpose:** Per-run work file holding the store student records written by the unstaged
writers (SST557/SST560/SST561). The background job re-overrides this member and removes it
at the end. Definition not staged; the row layout is defined by the unstaged writers and is
Unable to determine from source code.

| Field | Type | Business meaning |
|---|---|---|
| (record fields) | (not staged) | Student records for the selected scope; layout Unable to determine from source code |

#### 9A.3.12 Extract Output (SCGIRX, per-run member)

**Purpose:** Per-run work file holding the store student records output written by the
unstaged writers. The background job re-overrides this member and copies it to the CSV
stream file (PC-ASCII, LF-delimited, ENQ X'05' field delimiter, period decimal point).
Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Output Record | (not staged) | One output row per extracted record; the CSV source; layout per the unstaged writers |

#### 9A.3.13 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. SST555JQ creates and
overrides the member, and copies it to the message stream file (CRLF-delimited, fixed
length). Who populates it is Unable to determine from source code (presumed DEV584 or an
unstaged helper). Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Message Body | (not available) | Text copied to the e-mail message stream file; layout Unable to determine from source code |

### 9A.4 Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SST555 chains User Preference on the logged-on user profile. If no record exists, the retrieved user number is set to zero. |
| R-002 | System Control | (selection screen) | MENUCTL -> SCRN1 | One-to-one, read-only | Confirmed | SST555 chains the single System Control record and displays its centred name and footer. |
| R-003 | Store | School Selection | TBLSTR -> WRKDLC (per-run member) | One-to-one per run, application-enforced (chain by store) | Confirmed | SST555 chains the store master on the entered school number; on a match the number is written to the per-run WRKDLC member under the store key. |
| R-004 | Store | Student Extract Record | TBLSTR <- WRKDEM (per-run member) | One-to-many, application-enforced | Unable to determine | The writers (not staged) are presumed to scope the extracted student records to the selected store(s); no chain in the staged source proves the linkage. |
| R-005 | Postal Sector | Postal List | MKTPSC -> WRKIMG (per-run member) | One-to-many, application-enforced (sequential copy) | Confirmed (usage) | For "all sectors", SST555 reads every postal table record and copies the sector description into the per-run list. |
| R-006 | Postal List | Student Extract Record | WRKIMG (per-run member) -> WRKDEM (per-run member) | Many-to-one (the list scopes the records) | Unable to determine | The writers (not staged) consume the per-run postal list; the field-level linkage is not provable from the staged source. |
| R-007 | Student Extract Record | Extract Output | WRKDEM (per-run member) -> SCGIRX (per-run member) | One-to-many / one-to-one | Unable to determine | Both files are written by the unstaged writers and handled together by the job; the exact relationship is not provable from the staged source. |
| R-008 | Extract Output | Download Message | SCGIRX <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body), but no field-level relationship is provable from the staged source. |
| R-009 | Base / Course / Course Unit Selection | Student Extract Record | WRKBSE / WRKDPT / WRKTER (per-run members) -> WRKDEM (per-run member) | One-to-many (the selected dimension scopes the records) | Unable to determine | The pickers (SST558/SST640/SST559) fill the selection lists and the writers (SST557/SST560/SST561) consume them; none of the writers is staged. |
| R-010 | System User | (authentication) | *USRID -> SGM580 (call) | One-to-one, application-enforced | Confirmed | SST555CL authenticates the logged-on user (school code 'SCH', minimum level 1, program 'SST555') before anything else. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent runs | SST555CL creates seven per-run members (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX) during the interactive run; SST555JQ re-overrides WRKDEM/SCGIRX, creates SGPOST1, and removes its three members at the end. All overrides are cleared (DLTOVR FILE(*ALL)) on every path. On cancel, the WRKDEM/SCGIRX member removals are commented out in the controller (080812), so those two members are left in place until reused or purged. |
| WRKDLC/WRKDPT are repurposed layouts | WRKDLC is the "Delivery Charge Work File" and WRKDPT is the "Vendor/Dept/Sub Dept as Key" layout; this module reuses a single key field of each to carry the selected store / course scope. |
| Writers run in the interactive job | Unlike the sibling download modules, the record writers (SST557/SST560/SST561) are called from SST555 (the user's interactive job); the background job only performs the final step (SST562) and the e-mail. The interactive run therefore takes as long as the writers take. |
| No locking in the interactive part | SST555 chains TBLSTR read-only and writes only the per-run selection members (WRKDLC) and the per-run postal list (WRKIMG). |
| MENUPRF user number unused | The retrieved 5-digit user number is referenced only by the commented-out SGM527 store check (BR-003). |
| CSV uses a control-character field delimiter | The SCGIRX-to-stream-file copy uses FLDDLM(X'05') (ENQ) rather than a comma, with LF record delimiters and period decimal point. |
| File definitions missing from staging | MKTPSC, WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, and MENUPRF definitions are not staged; TBLSTR, WRKDLC, and WRKDPT definitions are staged in _SUBPROGRAMS (the latter two as repurposed layouts). |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Dimension pickers and writers not staged | SST556, SST557, SST558, SST559, SST560, SST561 are absent. | The dimension selection mechanics, the record selection criteria, and the WRKDEM/SCGIRX row layout (hence the CSV column list) cannot be documented. |
| Final extract step not staged | SST562 (called by the job with the To Yr/Mth) is absent. | Its role in the final data preparation is Unable to determine from source code. |
| Email helpers not staged | DEV584, DEV568, SMLFTPC1 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code. |
| Work file definitions not staged | WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, and MKTPSC have no staged definitions. | ERD attributes for these entities are limited to what usage in the staged programs proves. |
| Store authorization disabled in staged source | The SGM527 check is commented out (BR-003). | Migration must decide to restore the check or enforce school scoping elsewhere. |
| Non-standard CSV delimiter | ENQ (X'05') field delimiter rather than comma. | Migration to a standard CSV format is a compatibility decision. |
| No database-level integrity | As with the rest of this system, all relationships are application-enforced only. | Migration must re-implement any checks in the target. |

---

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | E-mail address (accept) | Present in the employee master (SGM670) | "You do not have email address in employee master." (ERR,15) -- no field highlight |
| V-002 | SCRN1 | Course Base box | X or blank only | "Please select by 'X' !" (ERR,13) -- box highlighted |
| V-003 | SCRN1 | Course Code box | X or blank only | "Please select by 'X' !" (ERR,13) -- box highlighted |
| V-004 | SCRN1 | Course Unit box | X or blank only | "Please select by 'X' !" (ERR,13) -- box highlighted |
| V-005 | SCRN1 | Dimension combination | Exactly one of the three boxes marked | "Please select only One from the THREE listed !" (ERR,01) -- the marked box(es) highlighted |
| V-006 | SCRN1 | School (entered) | Must exist in the store master | "School specified is not exist, please check !" (ERR,11) -- school highlighted |
| V-007 | SCRN1 | From Yr/Mth (accept) | Must not be zero (blank) | "Student Intake From Date must not be blank !" (ERR,04) -- From highlighted |
| V-008 | SCRN1 | From Yr/Mth | Must form a valid calendar month (SGM525) | "Intake From Date is not valid !" (ERR,07) -- From highlighted |
| V-009 | SCRN1 | From Yr/Mth | Must be within the allowed year range (DAT506) | Validator's own message shown verbatim -- From highlighted |
| V-010 | SCRN1 | To Yr/Mth (accept) | Must not be zero (blank) | "Student Intake To Date must not be blank !" (ERR,05) -- To highlighted |
| V-011 | SCRN1 | To Yr/Mth | Must form a valid calendar month (SGM525) | "Intake To Date is not valid !" (ERR,08) -- To highlighted |
| V-012 | SCRN1 | To Yr/Mth | Must be within the allowed year range (DAT506) | Validator's own message shown verbatim -- To highlighted |
| V-013 | SCRN1 | From vs To Yr/Mth | To must not be earlier than From | "Student Intake To Date cannot be earlier that From Date !" (ERR,06) -- both highlighted |
| V-014 | SCRN1 | Students Records | Blank, A, or I only | "Please input 'A' or 'I' only !" (ERR,09) -- status highlighted |
| V-015 | SCRN1 | Printing selection | Exactly one of the two boxes marked | "Please select either one of the Printing Selection !" (ERR,10) -- both highlighted |
| V-016 | (post-accept) | Multi-school picker (no school entered) | The picker must return a selection | "No School being selected, please check !" (ERR,03) -- school highlighted; screen redisplayed |
| V-017 | (post-accept) | Dimension / sector picker | Must return its accept key (KG / Y) | No message -- the main screen is simply redisplayed |

All validations run on every screen return; the OPT1 and SEL1 highlight indicators are
cleared at the start of each return (MOVEA '0000000'). V-016 and V-017 are checked after
Cmd07 accept, in the dimension branch.

---

## 11. Business Objects

| Entity | Description | Attributes Referenced | Related Files | Related Processing |
|---|---|---|---|---|
| Download Selection | The user's request: print dimension, school, intake period, record status, postal mode | OPT1, OPT2, OPT3, INSTR, RECSTS, INYMFR, INYMTO, SEL1, SEL2 | SST555FM (SCRN1) | Validated by SST555; carried to SST555CL as parameters; single store written to WRKDLC |
| System Control | Screen centred name and footer | CTLCTR, CTLSCR | MENUCTL | Chained at startup (SST555) |
| User Preference | Per-profile settings including a user number | 5-digit user number (key = profile) | MENUPRF | Chained at startup (SST555); result used only by the commented-out SGM527 check |
| Store | Store master record | store number, STSHRT | TBLSTR | Chained by SST555 (validation + short name) |
| Postal Sector | Postal sector table record | MSPDIS | MKTPSC | Read by SST555 (all-sector list build) |
| Base Selection | Per-run base scope list | (not staged) | WRKBSE (per-run member) | Built by SST558 (not staged); consumed by SST557 (not staged) |
| Course Selection | Per-run course scope list | (staged layout) | WRKDPT (per-run member) | Built by SST640 (staged); consumed by SST560 (not staged) |
| Course Unit Selection | Per-run course-unit scope list | (not staged) | WRKTER (per-run member) | Built by SST559 (not staged); consumed by SST561 (not staged) |
| School Selection | Per-run single-store carrier | WSTORE | WRKDLC (per-run member) | Written by SST555 (single school) |
| Postal List | Per-run list of postal sectors | WCNUMB | WRKIMG (per-run member) | Built by SST555 (all sectors) or SST556 (select sectors) |
| Student Extract Record | One record per extracted student (per writers) | (not staged) | WRKDEM (per-run member) | Written by SST557/SST560/SST561 (not staged); re-overridden by the job |
| Extract Output | One output row per extracted record (CSV source) | (not staged) | SCGIRX (per-run member) | Written by the writers; copied to the CSV stream file by the job |
| Download Message | E-mail message body | (not available) | SGPOST1 (per-run member) | Created and copied by the job; populated by an unstaged program |

---

## 12. Database Analysis

### 12.1 SST555FM -- Display File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Screen Identifier | (literal) | -- | -- | 'SST555' at row 2 col 2, WHITE |
| System Name Centred | CTLCTR | Char (from MENUCTL) | -- | Row 1 col 18, REFFLD(MENUCTL), Reverse Image WHITE |
| Screen Title | (literal) | -- | -- | " Student Report Printing By Postal-Code " at row 2 col 18, Reverse Image WHITE |
| System Date (with century) | SCDATE | Numeric 8,0 | -- | Row 1 col 71, EDTWRD('  /  /    '), HIGHLIGHT YELLOW underline |
| Current Time | TIME | -- | -- | Row 2 col 71, HIGHLIGHT YELLOW underline |
| Course Base box | OPT1 | Char 1 | -- | Row 5 col 9, TRQ; *IN21 RI+cursor; label "Course Base" at col 11 |
| Course Code box | OPT2 | Char 1 | -- | Row 6 col 9, YELLOW; *IN22 RI+cursor; label "Course Code" at col 11 |
| Course Unit box | OPT3 | Char 1 | -- | Row 7 col 9, TRQ; *IN23 RI+cursor; label "Course Unit" at col 11 |
| School | INSTR | Numeric 3,0 | -- | Row 9 col 27, YELLOW; *IN24 RI+cursor; hint "( Blank to SELECT authorised Schools )" at col 32 |
| School Name | WTRNAM | Char 40 | -- | Row 10 col 27, output; store short name (STSHRT) |
| From Yr/Mth | INYMFR | Numeric 6,0 | -- | Row 12 col 27, TRQ; *IN25 RI+cursor; label "From Yr/Mth.....:" at col 9 |
| To Yr/Mth | INYMTO | Numeric 6,0 | -- | Row 12 col 47, YELLOW; *IN26 RI+cursor; label "To Yr/Mth..:" at col 34; "(YYYYMM)" at col 54 |
| Students Records | RECSTS | Char 1 | -- | Row 14 col 27, TRQ; *IN27 RI+cursor; legend at col 29 (rows 14-16); pink advisory at row 17 |
| Print All Postal Sector box | SEL1 | Char 1 | -- | Row 19 col 9, TRQ; *IN28 RI+cursor; label at col 11 |
| To Select Postal Sector box | SEL2 | Char 1 | -- | Row 20 col 9, TRQ; *IN29 RI+cursor; label at col 11 |
| Error Message | ERROR | Char 60 | -- | Row 22 col 11, HIGHLIGHT RED |
| Screen Footer | CTLSCR | Char (from MENUCTL) | -- | Row 23 col 2, WHITE underline |
| Command key text | (literal) | -- | -- | "Cmd 01 = Return" (row 24 col 2, WHITE); "Cmd 07 = Accept" (row 24 col 65, HIGHLIGHT RED) |

File keywords: DSPSIZ(24 80 *DS3), CHGINPDFT, MSGLOC(24), PRINT, ROLLUP(88), ROLLDOWN(89).
SCRN1 keywords: CF07, CF01, KEEP.

### 12.2 MENUCTL -- System Control File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| System Name Centred | CTLCTR | Char | key 1 (single record) | Screen top-of-page centred name |
| Screen Footer | CTLSCR | Char | -- | Screen bottom-of-page footer |

(CTLSRC; chained read-only at startup.)

### 12.3 MENUPRF -- User Preference File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile Name | (key) | Char | key 1 | Chain key -- the logged-on IBM i user profile |
| User Number | (5 digits from source usage, MENUSR) | Numeric 5,0 | -- | Retrieved at startup (INUSR#); used only by the commented-out SGM527 check. File definition not staged -- field name inferred from usage only. |

### 12.4 TBLSTR -- Store Master File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | (chain key, from INSTR) | Numeric 3,0 | key | Chain key from the entered school number |
| Store Name | (from source usage) | Char | -- | Store name |
| Store Short Name | (STSHRT) | Char | -- | Displayed on SCRN1 (WTRNAM) |

(Definition staged in `_SUBPROGRAMS`; source library BIBASSRC/MMSRC.)

### 12.5 MKTPSC -- Postal Sector Table

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (sector key) | (not staged) | -- | key | Chain/read key of the postal table |
| Sector Description | MSPDIS (from source usage) | Char | -- | Copied into the per-run postal list (WRKIMG) for "all sectors" |

(Definition not staged; attributes inferred from usage in SST555.)

### 12.6 WRKBSE -- Base Selection Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (base entries) | (not staged) | (mixed) | (not staged) | Per-run member; built by SST558 (not staged), consumed by SST557 (not staged); layout Unable to determine from source code |

### 12.7 WRKDPT -- Course Selection Work File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (course entries) | (staged layout fields) | (mixed) | staged key | Per-run member; WRKDPT staged layout is "Vendor/Dept/Sub Dept as Key" -- repurposed; built by SST640 (staged), consumed by SST560 (not staged) |

(Definition staged in `_SUBPROGRAMS`; layout is a repurposed one.)

### 12.8 WRKTER -- Course Unit Selection Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (course unit entries) | (not staged) | (mixed) | (not staged) | Per-run member; built by SST559 (not staged), consumed by SST561 (not staged); layout Unable to determine from source code |

### 12.9 WRKDLC -- School Selection Work File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Selected Store | WSTORE | Numeric 3,0 | WRKDLC key | WRKDLC staged layout is "Delivery Charge Work File" -- repurposed; written by SST555 for a single school |

(Definition staged in `_SUBPROGRAMS`; layout is a repurposed one.)

### 12.10 WRKIMG -- Postal List Work File

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Postal Entry | WCNUMB (from source usage) | Char | (not staged) | Per-run member; holds the postal sector description (MSPDIS) copied for "all sectors", or the SST556 (not staged) picked set |

### 12.11 WRKDEM -- Student Extract Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| (record fields) | (not staged) | (mixed) | (not staged) | Per-run member; written by SST557/SST560/SST561 (not staged); re-overridden and removed by SST555JQ; row layout Unable to determine from source code |

### 12.12 SCGIRX -- Extract Output Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Output Record | (not staged) | (mixed) | (not staged) | Per-run member; written by the writers; copied to the CSV stream file by SST555JQ (PC-ASCII, LF, FLDDLM X'05'); row layout per the unstaged writers |

### 12.13 SGPOST1 -- E-mail Message Work File

| Business Field Name (inferred) | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Message Body | (not staged) | Char | (not staged) | Per-run member; created and copied by SST555JQ (CRLF, fixed length); contents Unable to determine from source code |

### 12.14 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, definitions, relationships, design notes) is embedded in
section 9A above and reproduced there in full; the mermaid erDiagram source is in section
9A.2.

---

## 13. Data Flow

| Stage | Data In | Processing | Data Out |
|---|---|---|---|
| Controller start | None | SST555CL: RTVUSRPRF; SGM580 ('SCH', min level 1); MBRGET; ADDMBR/OVRDBF x7 (WRKBSE, WRKDPT, WRKTER, WRKDLC, WRKIMG, WRKDEM, SCGIRX) | Auth result; per-run members; parameters to SST555 |
| SST555 init | User profile (*USRID), system clock | MENUCTL chain; MENUPRF chain; DATE10 + DAT507 (system date); SGM670 (e-mail check) | Screen header/footer; ERR,15 if no e-mail address |
| SCRN1 display | (none) | EXFMT SCRN1 | User marks dimension, school, From/To months, record status, printing selection |
| Validation | OPT1/OPT2/OPT3, INSTR, INYMFR, INYMTO, RECSTS, SEL1, SEL2 | Dimension boxes + combination; TBLSTR chain (school); SGM525/DAT507/DAT506 (months); RECSTS; printing selection | Errors + highlights, or pass |
| Store selection write | INSTR | CHAIN WRKDLC (on INSTR); on match WSTORE = INSTR, WRITER | Per-run WRKDLC member |
| Accept (dimension branch) | Dimension + sector mode | SST558 / SST640 / SST559 (dimension picker); WRKIMG clear + MKTPSC copy (all sectors) or SST556 (select sectors); SST632 (if INSTR = 0) | Per-run WRKBSE / WRKDPT / WRKTER / WRKIMG members |
| Writers | User number, From/To months, record status, per-run selection members | SST557 (Base) / SST560 (Course) / SST561 (Course Unit) -- all not staged | Per-run WRKDEM and SCGIRX members filled |
| Queue lookup | Menu option value 8228 | MENU16 | Job queue name (&JOBQ) |
| Job submission | Member name, To Yr/Mth (char) | &INYMTC = &INYMTO; SBMJOB SST555JQ (immediate) | Background job on the menu queue |
| Notification | Job identifier 'SST555JQ' | MSGJOBQ | Job queue message to the user |
| Job members | &MBR1 | OVRDBF WRKDEM/SCGIRX to &MBR1; ADDMBR/OVRDBF SGPOST1 | Per-run output + message members |
| Final extract step | &INYMTO (To month) | SST562 (Not found) | WRKDEM/SCGIRX prepared for output (role Unable to determine from source code) |
| Stream files | Per-run SGPOST1 and SCGIRX members, &TITLE, &MSGTX1 | DEV584; DEV568 (MSG 36 / CSV 37); CPYTOIMPF x2 | Message stream file (CRLF); CSV stream file (PC-ASCII, LF, FLDDLM X'05') |
| E-mail (conditional) | Stream files, MENU55 targets 0200/0214 | SMLFTPC1 (Not found) | E-mail with CSV attachment (skipped on CPF2817) |
| Cleanup | Member name | DLTOVR FILE(*ALL); ZAPMBR SGPOST1/WRKDEM/SCGIRX (job); ZAPMBR WRKBSE/WRKDLC/WRKTER/WRKDPT/WRKIMG (controller) | Overrides cleared; per-run members removed |

---

## 14. User Interface Analysis

### 14.1 SCRN1 -- Extract Students Recs By PostalDis Selection (SST555FM, record format: SCRN1)

**Screen identifier:** `SST555` (row 2, col 2, WHITE)
**Title:** ` Student Report Printing By Postal-Code ` (row 2, col 18, Reverse Image WHITE)
**Screen size:** 24 rows x 80 columns, DS3
**File keywords:** CHGINPDFT, MSGLOC(24), PRINT, ROLLUP(88), ROLLDOWN(89), CF01, CF07
**SCRN1 keywords:** KEEP

| Row | Column | Field/Label | Type | Notes |
|---|---|---|---|---|
| 1 | 18 | CTLCTR | Output | System name centred, Reverse Image WHITE |
| 1 | 65 | 'Date:' | Literal | WHITE |
| 1 | 71 | SCDATE (8Y,0) | Output | EDTWRD('  /  /    '), HIGHLIGHT YELLOW underline |
| 2 | 2 | 'SST555' | Literal | Program identifier, WHITE |
| 2 | 18 | ' Student Report Printing By Postal-Code ' | Literal | Screen title, Reverse Image WHITE |
| 2 | 65 | 'Time:' | Literal | WHITE |
| 2 | 71 | TIME | Output | HIGHLIGHT YELLOW underline |
| 4 | 9 | 'Records To Be Printed By: (Select - only one)' | Literal | BLUE underline |
| 5 | 9 | OPT1 (1A) | Input/Output | TRQ; *IN21: RI+cursor |
| 5 | 11 | 'Course Base' | Literal | WHITE |
| 6 | 9 | OPT2 (1A) | Input/Output | YELLOW; *IN22: RI+cursor |
| 6 | 11 | 'Course Code' | Literal | WHITE |
| 7 | 9 | OPT3 (1A) | Input/Output | TRQ; *IN23: RI+cursor |
| 7 | 11 | 'Course Unit' | Literal | WHITE |
| 9 | 9 | 'For School......:' | Literal | WHITE |
| 9 | 27 | INSTR (3Y,0) | Input/Output | YELLOW; *IN24: RI+cursor |
| 9 | 32 | '( Blank to SELECT authorised Schools )' | Literal | WHITE |
| 10 | 27 | WTRNAM (40A) | Output | Store short name |
| 11 | 9 | 'Student Intake:' | Literal | BLUE underline |
| 12 | 9 | 'From Yr/Mth.....:' | Literal | WHITE |
| 12 | 27 | INYMFR (6Y,0) | Input/Output | TRQ; *IN25: RI+cursor |
| 12 | 34 | 'To Yr/Mth..:' | Literal | WHITE |
| 12 | 47 | INYMTO (6Y,0) | Input/Output | YELLOW; *IN26: RI+cursor |
| 12 | 54 | '(YYYYMM)' | Literal | BLUE |
| 14 | 9 | 'Students Records:' | Literal | WHITE |
| 14 | 27 | RECSTS (1A) | Input/Output | TRQ; *IN27: RI+cursor |
| 14 | 29 | ' Blank=Both active and inactive' | Literal | WHITE |
| 15 | 30 | 'A=Active (Student End Date >= 1st -day of To Yr/Mth)' | Literal | BLUE |
| 16 | 30 | 'I=Inactive (Student End Date <1st -day of To Yr/Mth)' | Literal | BLUE |
| 17 | 9 | 'Note: If select all active & inactive students, pls specify school' | Literal | PINK (advisory only) |
| 18 | 9 | 'Printing Selection:' | Literal | BLUE underline |
| 19 | 9 | SEL1 (1A) | Input/Output | TRQ; *IN28: RI+cursor |
| 19 | 11 | 'Print All Postal Sector' | Literal | WHITE |
| 20 | 9 | SEL2 (1A) | Input/Output | TRQ; *IN29: RI+cursor |
| 20 | 11 | 'To Select Postal Sector' | Literal | WHITE |
| 22 | 11 | ERROR (60A) | Output | HIGHLIGHT RED |
| 23 | 2 | CTLSCR | Output | Screen footer from MENUCTL, WHITE underline |
| 24 | 2 | 'Cmd 01 = Return' | Literal | WHITE |
| 24 | 65 | 'Cmd 07 = Accept' | Literal | HIGHLIGHT RED |

#### SCRN1 Command Keys

| Key | Indicator | Action |
|---|---|---|
| CF01 | *INKA | Return to menu -- CMDKEY 'KA'; no job submitted (controller removes selection members) |
| CF07 | *INKG | Accept -- all validations pass -> dimension branch (picker + sector handling + writer); job submitted by SST555CL |

#### SCRN1 Error Highlights

| Indicator | Field Highlighted | Triggered by |
|---|---|---|
| *IN21 | OPT1 (Course Base) | ERR,13 (wrong mark); ERR,01 (dimension combinations) |
| *IN22 | OPT2 (Course Code) | ERR,13 (wrong mark); ERR,01 (dimension combinations) |
| *IN23 | OPT3 (Course Unit) | ERR,13 (wrong mark); ERR,01 (dimension combinations) |
| *IN24 | INSTR (School) | ERR,11 (school not in store master); ERR,03 (no school from picker) |
| *IN25 | INYMFR (From) | ERR,04 (blank); ERR,07 (invalid month); ERR,06 (order); DAT506 year-range failure |
| *IN26 | INYMTO (To) | ERR,05 (blank); ERR,08 (invalid month); ERR,06 (order); DAT506 year-range failure |
| *IN27 | RECSTS (Students Records) | ERR,09 (not blank/A/I) |
| *IN28 | SEL1 (Print All Postal Sector) | ERR,10 (printing selection) |
| *IN29 | SEL2 (To Select Postal Sector) | ERR,10 (printing selection) |

---

## 15. Reports

| Report | Program | Trigger | Type | Description |
|---|---|---|---|---|
| Student Records CSV | Writers SST557/SST560/SST561 (write, not staged); SST555JQ (e-mail) | Always, after accept | Background CSV e-mailed as attachment | One CSV per run, one per chosen dimension (Base / Course / Course Unit); row layout defined by the unstaged writers and the unstaged final step SST562 -- Unable to determine from source code |

CSV delivery characteristics (from SST555JQ):

| Property | Value | Source |
|---|---|---|
| Source member | SCGIRX &MBR1 (per-run) | SST555JQ OVRDBF |
| Stream-file code page | *PCASCII | CPYTOIMPF |
| Record delimiter | *LF | CPYTOIMPF RCDDLM |
| Field delimiter | X'05' (ENQ control character -- NOT a comma) | CPYTOIMPF FLDDLM(X'05') |
| Leading delimiter | *NONE | CPYTOIMPF STRDLM |
| Decimal point | *PERIOD | CPYTOIMPF DECPNT |
| Column layout / headers | Unable to determine from source code | WRKDEM/SCGIRX and the writers (SST557/560/561) and SST562 are not staged |
| E-mail body (message file) | SGPOST1 &MBR1, CRLF, fixed length | CPYTOIMPF (message stream file) |
| E-mail targets | Menu options 0200 / 0214 (MENU55) | SST555JQ |
| Delivery helper | SMLFTPC1 (Not found) | SST555JQ |

The e-mail body carries a built-in note explaining the house-type codes (the default
&MSGTX1 text: "Hsetype:H=HDB,A=Aptment,C/K=Bldg,Condo,U=Wa lkup,S=Landed,B/G/P/W=
ReferSingPost" -- original spelling preserved). No printer file (PRTF) member is staged;
delivery is by e-mail attachment. No e-mail is sent when the extract has no records
(CPF2817 guard, BR-018).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SST555 | SST555CL | Selection screen (11 parameters) | Available (staged in this module folder) |
| SST555JQ | SST555CL (SBMJOB) | Background job (2 parameters) | Available (staged in this module folder) |
| SGM580 | SST555CL | School user authentication ('SCH', min level 1) | Available (staged in _SUBPROGRAMS) |
| MBRGET | SST555CL | Next available work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | SST555CL (x7), SST555JQ (x1) | Add per-run member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | SST555CL (x5 live, x2 commented), SST555JQ (x3) | Remove per-run work member | Available (staged in _SUBPROGRAMS) |
| MENU16 | SST555CL | Job queue name lookup (option 8228) | Available (CTLSRC) |
| MSGJOBQ | SST555CL | Job queue completion notification | Available (CTLSRC) |
| DATE10 | SST555 | System date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | SST555 (x3) | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM670 | SST555 | E-mail address check (ACTIVE gate) | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST555 (x2) | Month validity (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST555 (x2) | Year range validation | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST555 (call commented out) | Store authorization check | Available (staged in _SUBPROGRAMS) -- NOT called (BR-003) |
| SST558 | SST555 (Base branch) | School/base dimension selection | Not found |
| SST557 | SST555 (Base branch) | Record writer by Course Base | Not found |
| SST640 | SST555 (Course branch) | Course dimension selection | Available (staged in _SUBPROGRAMS) |
| SST560 | SST555 (Course branch) | Record writer by Course Code | Not found |
| SST559 | SST555 (Course Unit branch) | Course unit dimension selection | Not found |
| SST561 | SST555 (Course Unit branch) | Record writer by Course Unit | Not found |
| SST556 | SST555 (select-sector branches) | Postal sector selection screen | Not found |
| SST632 | SST555 (no-school branches) | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| SST562 | SST555JQ | Final extract step (To Yr/Mth) | Not found |
| DEV584 | SST555JQ | E-mail/message text | Not found |
| DEV568 | SST555JQ (x2) | Document/stream-file names | Not found |
| SMLFTPC1 | SST555JQ | E-mail/FTP delivery | Not found |
| SMLFTPCL | SST555JQ (call commented out) | Former FTP helper | Not found (call commented out) |

### 16.2 Display Files

| File | Library | Program | Purpose |
|---|---|---|---|
| SST555FM | BIBASSRC/SCSRC | SST555 | SCRN1 selection screen |
| SST632FM | staged in _SUBPROGRAMS | SST632 | Multi-school picker |
| SST640FM | staged in _SUBPROGRAMS | SST640 | Course dimension picker |

(The dimension/sector picker screens SST556FM, SST558FM, SST559FM are not staged.)

### 16.3 External E-Mail / FTP Interface

The e-mail delivery is performed by SMLFTPC1 (Not found) using targets resolved at runtime
from menu options 0200 (message target) and 0214 (attachment target) via MENU55 in
SST555JQ. The actual e-mail/FTP mechanism, address format, and failure handling are Unable
to determine from source code. The CSV stream file is PC-ASCII, LF-delimited, with the ENQ
(X'05') field delimiter and period decimal point; the message stream file is CRLF-delimited,
fixed length.

### 16.4 Database Files Used

| File | Library | Role | Availability |
|---|---|---|---|
| SST555FM | BIBASSRC/SCSRC | SCRN1 selection screen | Available (staged) |
| MENUCTL | BIBASSRC/CTLSRC | System control (header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | User preference (user number; unused downstream) | Available (CTLSRC) -- definition not staged |
| TBLSTR | staged in _SUBPROGRAMS | Store master (school validation) | Available (staged) |
| MKTPSC | not staged | Postal sector table (all-sector list source) | Not found |
| WRKBSE | not staged | Per-run selection by Course Base | Not found |
| WRKDPT | staged in _SUBPROGRAMS | Per-run selection by Course Code (repurposed layout) | Available (staged) -- repurposed layout |
| WRKTER | not staged | Per-run selection by Course Unit | Not found |
| WRKDLC | staged in _SUBPROGRAMS | Per-run selection by Store (repurposed layout) | Available (staged) -- repurposed layout |
| WRKIMG | not staged | Per-run postal list by Store Postal Code | Not found |
| WRKDEM | not staged | Per-run store student records | Not found |
| SCGIRX | not staged | Per-run store student records (CSV source) | Not found |
| SGPOST1 | not staged | Per-run e-mail message body | Not found |
| *USRID | QSYS | Logged-on user profile | Available (system) |

---

## 17. Error Handling

All error messages are stored in a compile-time ERR array in SST555 (15 elements, 60
characters each, starting at element 1) and displayed in the ERROR field (row 22, columns
11-70, HIGHLIGHT RED).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Please select only One from the THREE listed !" | Zero or two or more dimension boxes marked | The marked box(es) (*IN21/*IN22/*IN23 combinations) |
| ERR,2 | "School is not specify, pls input or <F2> to select school." | Defined but never referenced in the staged C-spec | (none) |
| ERR,3 | "No School being selected, please check !" | No school entered and the multi-school picker returned no selection | School (*IN24) |
| ERR,4 | "Student Intake From Date must not be blank !" | From Yr/Mth is zero | From (*IN25) |
| ERR,5 | "Student Intake To Date must not be blank !" | To Yr/Mth is zero | To (*IN26) |
| ERR,6 | "Student Intake To Date cannot be earlier that From Date !" | To earlier than From | From + To (*IN2526) |
| ERR,7 | "Intake From Date is not valid !" | From does not form a valid month | From (*IN25) |
| ERR,8 | "Intake To Date is not valid !" | To does not form a valid month | To (*IN26) |
| ERR,9 | "Please input 'A' or 'I' only !" | Record status is not blank/A/I | Status (*IN27) |
| ERR,10 | "Please select either one of the Printing Selection !" | Zero or two printing selections marked | Both selections (*IN2829) |
| ERR,11 | "School specified is not exist, please check !" | Entered school not in the store master | School (*IN24) |
| ERR,12 | "Multiple School Selected, do not need any input !" | Defined but never referenced in the staged C-spec | (none) |
| ERR,13 | "Please select by 'X' !" | A dimension box holds a value other than X or blank | The box (*IN21/*IN22/*IN23) |
| ERR,14 | "You are not authorised to access this school." | Defined; the SGM527 check that would display it is commented out (BR-003) | School (per the commented code) |
| ERR,15 | "You do not have email address in employee master." | SGM670 returns other than 'Y' (BR-002) | (none) |

Reachable: ERR,1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15 (12 of 15). Not referenced in live
code: ERR,2, ERR,12. Unreachable: ERR,14 (commented check).

DAT506 failures (From and To year ranges) do not use the local ERR array: the validator
returns its own message (up to 34 characters) which is copied verbatim into the ERROR field.

**Background job error handling:** SST555JQ has explicit guards -- MONMSG MSGID(CPF2817)
(no records in file) jumps to END and skips the CSV copy and the e-mail. There is no
MONITOR/BEGMON around any CALL: if SST562, a DEV helper, or SMLFTPC1 terminates abnormally,
the remaining statements (including the DLTOVR/ZAPMBR cleanup) do not run. Detailed failure
behaviour of the unstaged programs is Unable to determine from source code.

---

## 18. Security

| Aspect | Implementation | Notes |
|---|---|---|
| Program entry | SGM580 in the controller with school code 'SCH', minimum access level 1, program 'SST555' | Active; the program ends if the result is not 'OK' (BR-001) |
| E-mail gate | SGM670 in SST555 at startup and on every return | Active (031214); blocks acceptance without an e-mail address (BR-002) |
| Store authorization | SGM527 check commented out (18023) | ERR,14 unreachable; no per-school restriction in the staged source (BR-003) |
| Record locking | No locking of business records -- SST555 chains the masters read-only; its writes are the per-run selection members (WRKDLC) and the per-run postal list (WRKIMG) | Job runs are isolated by per-run member names |
| File overrides | The controller creates/overrides seven per-run members and clears them (DLTOVR FILE(*ALL)) at the end on both paths; the job re-overrides WRKDEM/SCGIRX, creates SGPOST1, clears all overrides, and removes its three members | Per-run isolation throughout (BR-016) |
| Job queue | Target queue name from menu option value 8228 (MENU16) | Configuration, not code (BR-014) |
| E-mail targets | From menu options 0200/0214 (MENU55) | Configuration, not code (BR-019) |

---

## 19. Program Call Hierarchy

### Call Hierarchy Diagram

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu] --> CL[SST555CL controller]
    CL --> S580[SGM580 auth SCH min level 1]
    CL --> SST555[SST555 selection screen SCRN1]
    CL --> M16[MENU16 job queue lookup option 8228]
    CL --> JOBQ[SBMJOB SST555JQ immediate]
    CL --> MJ[MSGJOBQ notification SST555JQ]
    SST555 --> D10[DATE10 date with century]
    SST555 --> D507[DAT507 date format]
    SST555 --> S670[SGM670 email check active]
    SST555 --> S525[SGM525 month validity]
    SST555 --> D506[DAT506 year range]
    SST555 --> TBLSTR[TBLSTR store master chain]
    SST555 --> WRKDLCW[WRKDLC store selection write]
    SST555 --> MKTPSC[MKTPSC to WRKIMG postal list build]
    SST555 --> P558[SST558 base selection not staged]
    SST555 --> P640[SST640 course selection staged]
    SST555 --> P559[SST559 course unit selection not staged]
    SST555 --> P556[SST556 sector selection not staged]
    SST555 --> P632[SST632 multi-school picker staged]
    SST555 --> W557[SST557 Base writer not staged]
    SST555 --> W560[SST560 Course writer not staged]
    SST555 --> W561[SST561 Course Unit writer not staged]
    JOBQ --> JQ[SST555JQ background job]
    JQ --> S562[SST562 final extract step not staged]
    JQ --> DEV[DEV584 DEV568 stream file build not staged]
    JQ --> M55[MENU55 options 0200 and 0214]
    JQ --> SMTP[SMLFTPC1 email delivery not staged]
```

### Call Hierarchy Table

| Caller | Called | Purpose | Trigger |
|---|---|---|---|
| (menu) | SST555CL | Module entry | Menu selection |
| SST555CL | SGM580 | Authentication ('SCH', minimum level 1, program 'SST555') | Controller start |
| SST555CL | MBRGET / ADDMBR / ZAPMBR | Per-run member management (x7 create, x5 remove) | Controller start and end |
| SST555CL | SST555 | Selection screen with validation (11 parameters) | Program entry |
| SST555CL | MENU16 | Job queue name (option 8228) | After the writers ran |
| SST555CL | SBMJOB SST555JQ | Background job (member name + To Yr/Mth) | After the writers ran |
| SST555CL | MSGJOBQ | Completion notification ('SST555JQ') | After SBMJOB |
| SST555 | MENUCTL / MENUPRF (CHAIN) | System control record; user preference (user number) | Startup (once) |
| SST555 | DATE10 / DAT507 | System date with century | Startup (once) |
| SST555 | SGM670 | E-mail address check | Startup + each return |
| SST555 | SGM525 / DAT507 / DAT506 | Month validity, first-day build, year range | Each SCRN1 return (From and To) |
| SST555 | TBLSTR (CHAIN) | School existence; store short name | Each SCRN1 return (when entered) |
| SST555 | WRKDLC (update) | Write selected store (WSTORE) | Each SCRN1 return (when entered) |
| SST555 | MKTPSC (SETLL/READ) + WRKIMG (write) | All-sector postal list build | Accept (all-sector branches) |
| SST555 | SST558 / SST559 / SST640 | Dimension selection screen | Accept (per dimension) |
| SST555 | SST556 | Postal sector selection screen | Accept (select-sector branches) |
| SST555 | SST632 | Multi-school picker | Accept (when INSTR = 0) |
| SST555 | SST557 / SST560 / SST561 | Record writer (per dimension) | Accept (after pickers) |
| SST555JQ | OVRDBF / ADDMBR / ZAPMBR | WRKDEM/SCGIRX/SGPOST1 member management | Job start and end |
| SST555JQ | SST562 | Final extract step (To Yr/Mth) | Job body |
| SST555JQ | DEV584 / DEV568 | Stream-file name/build helpers | After SST562 |
| SST555JQ | CPYTOIMPF (x2) | Message and CSV stream files | After helpers |
| SST555JQ | MONMSG CPF2817 | No-records guard (skip e-mail, GOTO END) | After the message copy |
| SST555JQ | MENU55 / SMLFTPC1 | E-mail targets and delivery | Data present |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    SST555CL[SST555CL CLP controller] --> S580[SGM580 auth staged]
    SST555CL --> SST555[SST555 RPG]
    SST555 --> SST555FM[SST555FM DSPF SCRN1]
    SST555 --> MENUCTL[MENUCTL system control CTLSRC]
    SST555 --> MENUPRF[MENUPRF user preference CTLSRC]
    SST555 --> TBLSTR[TBLSTR store master staged]
    SST555 --> MKTPSC[MKTPSC postal table not staged]
    SST555 --> P558[SST558 base picker not staged]
    SST555 --> P640[SST640 course picker staged]
    SST555 --> P559[SST559 unit picker not staged]
    SST555 --> P556[SST556 sector picker not staged]
    SST555 --> P632[SST632 multi-school picker staged]
    SST555 --> UTILS[Shared date utilities DATE10 DAT507 SGM525 DAT506 SGM670]
    SST555 --> WMSEL[WRKBSE WRKDPT WRKTER WRKDLC WRKIMG per-run selection members]
    SST555 --> WRW[WRKDEM SCGIRX per-run extract members]
    SST555CL --> MENU16[MENU16 CTLSRC]
    SST555CL --> MSGJOBQ[MSGJOBQ CTLSRC]
    SST555CL -. submits job .-> SST555JQ[SST555JQ CLP batch job]
    SST555JQ -. calls .-> SST562[SST562 final step not staged]
    SST555JQ -. calls .-> DEV[DEV584 DEV568 not staged]
    SST555JQ --> MENU55[MENU55 option lookup]
    SST555JQ -. calls .-> SML[SMLFTPC1 email helper not staged]
    SST555JQ --> SGPOST1[SGPOST1 work file per-run member not staged]
```

| Component | Type | Role | Availability |
|---|---|---|---|
| SST555CL | CLP | Controller | Available (staged) |
| SST555 | RPG OPM | Selection screen | Available (staged) |
| SST555FM | DSPF | SCRN1 display file | Available (staged) |
| SST555JQ | CLP | Background job | Available (staged) |
| SST562 | CLP/RPG (presumed) | Final extract step | Not found |
| SST558 | RPG OPM | Base dimension picker | Not found |
| SST557 | RPG OPM | Base record writer | Not found |
| SST640 | RPG OPM | Course dimension picker | Available (staged in _SUBPROGRAMS) |
| SST560 | RPG OPM | Course record writer | Not found |
| SST559 | RPG OPM | Course unit dimension picker | Not found |
| SST561 | RPG OPM | Course unit record writer | Not found |
| SST556 | RPG OPM | Postal sector picker | Not found |
| SST632 | RPG OPM | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| DEV584 | CLP/RPG (presumed) | E-mail/message text | Not found |
| DEV568 | CLP/RPG (presumed) | Document/stream-file names | Not found |
| SMLFTPC1 | CLP/RPG (presumed) | E-mail/FTP delivery | Not found |
| SMLFTPCL | CLP/RPG (presumed) | Former FTP helper (call commented out) | Not found |
| MKTPSC | PF (source table) | Postal sector table | Not found (definition not staged) |
| WRKBSE | PF (work file, multi-member) | Base selection (per-run member) | Not found (definition not staged) |
| WRKDPT | PF (work file, multi-member) | Course selection (per-run member) | Available (staged in _SUBPROGRAMS; "Vendor/Dept/Sub Dept as Key" layout, repurposed) |
| WRKTER | PF (work file, multi-member) | Course unit selection (per-run member) | Not found (definition not staged) |
| WRKDLC | PF (work file, multi-member) | Selected store (per-run member) | Available (staged in _SUBPROGRAMS; "Delivery Charge Work File" layout, repurposed) |
| WRKIMG | PF (work file, multi-member) | Postal list (per-run member) | Not found (definition not staged) |
| WRKDEM | PF (work file, multi-member) | Student extract (per-run member) | Not found (definition not staged) |
| SCGIRX | PF (work file, multi-member) | Extract output (per-run member) | Not found (definition not staged) |
| SGPOST1 | PF (work file, multi-member) | E-mail message body | Not found (definition not staged) |
| TBLSTR | PF (MMSRC) | Store master | Available (staged in _SUBPROGRAMS) |
| MENUCTL | PF (CTLSRC) | System control | Available (CTLSRC) |
| MENUPRF | PF (CTLSRC) | User preference | Available (CTLSRC) -- definition not staged |
| MENU16 | CTLSRC utility | Menu option value lookup (8228) | Available (CTLSRC) |
| MENU55 | utility | Menu option value lookup (e-mail targets) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | CTLSRC utility | Job queue notification | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | utilities | Work-file member management | Available (staged in _SUBPROGRAMS) |
| DATE10 | CTLSRC utility | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT506 | CTLSRC utility | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | CTLSRC utility | Date format conversion | Available (staged in _SUBPROGRAMS) |
| SGM525 | utility | Month (DDMMYYYY) validity | Available (staged in _SUBPROGRAMS) |
| SGM527 | utility | Store authorization check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |
| SGM670 | utility | E-mail address check | Available (staged in _SUBPROGRAMS) -- ACTIVE (BR-002) |

---

## 21. Logical Architecture

SST555CL/SST555 follows the standard three-tier architecture common to the Yamaha Music
(Asia) system, with one notable difference from the sibling download modules: the record
writers run in the interactive (user) job, not in the batch job.

**Tier 1 -- Controller (CLP):** SST555CL performs SGM580 authentication ('SCH', minimum
level 1, program 'SST555'; the program ends on failure), per-run member creation (seven
members), parameter hand-off, job-queue resolution (MENU16, option 8228), the IMMEDIATE job
submission (no schedule), the MSGJOBQ notification, and the cancel/accept cleanup. It
contains no business logic beyond the submission decision.

**Tier 2 -- Selection Program (OPM RPG):** SST555 contains all screen logic and validation
(SGM670 e-mail gate, the dimension/school/month/status/printing-selection validations). It
is a monolithic OPM RPG with a single C-spec (START/END tags and six dimension branches). It
touches control/preference files (MENUCTL, MENUPRF, *USRID) and the read-only masters
(TBLSTR, MKTPSC); its only interactive writes are the per-run selection members (WRKDLC,
WRKIMG). In the dimension branches it calls the pickers (SST558/SST559/SST640/SST556/SST632)
and, critically, the record writers (SST557/SST560/SST561) -- all in the user's job -- which
fill WRKDEM/SCGIRX.

**Tier 3 -- Batch Job (CLP):** SST555JQ re-overrides the WRKDEM/SCGIRX members, calls the
final extract step SST562 (unstaged) with the To Yr/Mth, creates the SGPOST1 message member,
builds the message and CSV stream files (DEV584/DEV568 + CPYTOIMPF x2), guards on CPF2817,
looks up the e-mail targets (MENU55), and delivers via SMLFTPC1. At END it clears all
overrides and removes its three members.

**Shared Utilities:** SGM580, SGM670, SGM525, DAT506, DAT507, DATE10, MENU16, MENU55,
MSGJOBQ, MBRGET/ADDMBR/ZAPMBR, and the staged pickers SST632 and SST640 are called
dynamically.

---

## 22. Diagram Index

| Figure | File | Section | Description |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | 5.2 | SST555 main process flow (mermaid in 5.2) |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | 20 | Component dependency graph (mermaid in 20) |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | 19 | Program call hierarchy (mermaid in 19) |
| Figure 4 | `diagrams/fig4_erd.jpg` | 9A.2 | Entity relationship diagram (mermaid in 9A.2) |

---

## 23. Technical Observations

### 23.1 Code Complexity

| Metric | Value |
|---|---|
| Total SST555CL lines | 111 (CLP) |
| Total SST555 lines | 622 (OPM RPG) |
| Total SST555FM lines | 123 (DSPF) |
| Total SST555JQ lines | 143 (CLP) |
| Subroutines in SST555 | 0 -- a single monolithic C-spec with START/END tags and six dimension branches |
| External program calls in SST555 | 13 distinct in live code (SST558, SST557, SST640, SST560, SST559, SST561, SST556, SST632, SGM670, SGM525, DAT506, DAT507, DATE10) + SGM527 (commented out) |
| External program calls in SST555CL | 4 (SST555, MENU16, MSGJOBQ, SGM580) + MBRGET/ADDMBR/ZAPMBR + SBMJOB SST555JQ |
| External program calls in SST555JQ | 5 distinct (SST562, DEV584, DEV568, MENU55, SMLFTPC1) + 2 CPYTOIMPF + MONMSG CPF2817 |
| Files accessed | SST555FM, MENUCTL, MENUPRF, *USRID, TBLSTR, WRKDLC, MKTPSC, WRKIMG (interactive); WRKDEM, SCGIRX, SGPOST1 (batch) |
| Error messages | 15 defined, 12 reachable (1,3,4,5,6,7,8,9,10,11,13,15); ERR,14 unreachable (commented check); ERR,2 and ERR,12 unreferenced |
| Screen formats | 1 (SCRN1) |

### 23.2 Notable Patterns and Defects

| Pattern / Defect | Detail |
|---|---|
| Store authorization disabled in staged source | The SGM527 check (modification 18023) is commented out; ERR,14 ("You are not authorised to access this school.") is unreachable. Any authenticated user can extract for any existing school (BR-003). |
| Unused SGM580 results | SGM580 returns the authorized store (&STRNUM) and special level (&SPELVL), but neither is passed downstream (unused). |
| Non-standard CSV delimiter | The CSV uses the ENQ (X'05') control character as field delimiter (FLDDLM(X'05')) rather than a comma, with LF record delimiters and period decimal point (BR-019). |
| SST555JQ parameter gap | The job receives only &MBR1 and &INYMTC (the To Yr/Mth); the From month and the record status are NOT passed to SST562. How the extract scope (from/status) reaches the final step is Unable to determine from source code. |
| Writers run in the interactive job | SST557/SST560/SST561 are called from SST555 (the user's job), not from the batch job; the background job only performs SST562 and the e-mail. This is the opposite of the sibling download modules, where the writers run in batch. |
| Duplicate MONMSG CPF2817 | SST555JQ has two MONMSG CPF2817 statements after the CSV copy (one without an EXEC clause, one GOTO END) -- a leftover; the routing guard that actually sends the job to END is the one after the message copy. |
| Cancel leaves two work members | On cancel, the WRKDEM/SCGIRX ZAPMBR calls in the controller are commented out (080812); those members are left in place until reused or purged (BR-016). |
| No scheduled runs | The job is always submitted immediately (no run-at date/time; no SCDDATE in SBMJOB) (BR-013). |
| Advisory not enforced | The pink screen note "If select all active & inactive students, pls specify school" is display text only; the code does not enforce a school when the record status is blank (BR-009). |
| Old program names in comments | SST555JQ preserves the pre-080812 program names as comments: SST563, SPM847, SPM841, and SMLFTPCL. |
| Default e-mail note typos | &MSGTX1 carries the house-type legend with original spelling ("Hsetype", "Wa lkup", "ReferSingPost"). |
| Two staged source folders | A primary (uppercase-extension) folder `SST555_Extract_Students_By_PostalDist\` carries the 031214 e-mail-check modification stamps; a near-duplicate lowercase-extension folder `SST555_Extract_Students_Recs_By_PostalDis\` is older and lacks those stamps. All facts in this document are from the primary folder. |
| Stale DDS screen title | The SCRN1 title reads " Student Report Printing By Postal-Code ", which differs from the menu name "Extract Students Recs By PostalDis". |
| No error handling in batch | No MONITOR/BEGMON around the CALLED programs; an abnormal end skips the END cleanup (DLTOVR/ZAPMBR). The CPF2817 guard is the only explicit message check. |

### 23.3 Missing Documentation

| Item | Status |
|---|---|
| SST556 | Not staged -- the postal sector selection mechanics are Unable to determine from source code. |
| SST557 / SST560 / SST561 | Not staged -- the record writers that fill WRKDEM/SCGIRX; the record selection criteria and the WRKDEM/SCGIRX row layout (hence the CSV column list) are Unable to determine from source code. |
| SST558 / SST559 | Not staged -- the base and course-unit dimension selection screens are Unable to determine from source code. |
| SST562 | Not staged -- the final extract step (called by the job with the To Yr/Mth); its role in final data preparation is Unable to determine from source code. |
| DEV584, DEV568 | Not staged -- the e-mail/message text and stream-file naming mechanics are Unable to determine from source code. |
| SMLFTPC1 / SMLFTPCL | Not staged -- e-mail/FTP delivery, address handling, and failure behaviour are Unable to determine from source code. |
| MKTPSC, WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1, MENUPRF (file definitions) | Not staged -- only the CPYTOIMPF parameters and the usage in the staged programs prove the shape of the output; field meanings are inferred from usage. |
| MENU16 / MSGJOBQ | Available (CTLSRC) per the shared-utility inventory; handling of a missing menu option value (8228) is Unable to determine from source code. |

### 23.4 Commented-out / removed code

| Location | Detail |
|---|---|
| SST555CL lines 90-91 | The pre-080812 SBMJOB SST555JQ (member name only, no month parameter) is preserved as a comment. |
| SST555CL lines 106-107 | The ZAPMBR WRKDEM and ZAPMBR SCGIRX on the END1 path are commented out (080812 "Remove zip SCGIRX"). |
| SST555 lines 210-221 | The SGM527 store-authorization check (modification 18023) and its error branch are commented out; ERR,14 is unreachable (BR-003). |
| SST555 F-specs | The *GMCCTL1, *GMCCUL1, *RKBSE, *RKDPT, *RKTER, *RKDLC F-spec lines are commented out (legacy keyed files). |
| SST555JQ lines 56, 63-64, 90, 131-132 | The pre-080812 program calls are commented out: the no-parameter SST562, SST563, SPM847, SPM841, and SMLFTPCL. |
| SST555FM / DSPF | %%TS history stamps (20120817 171359 TAYLH REL-V6R1M0 5761-WDS; earlier 91/05/15 VINCENT REL-R03M00, QPGMR REL-R08M00) -- template provenance of the screen. |

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Type | Role | Status |
|---|---|---|---|---|
| SST555FM | BIBASSRC/SCSRC | DSPF | SCRN1 selection screen | Available |
| MENUCTL | BIBASSRC/CTLSRC | PF | System control (screen header/footer) | Available (CTLSRC) |
| MENUPRF | BIBASSRC/CTLSRC | PF | User preference (chained; result used only by the commented-out check) | Available (CTLSRC) -- definition not staged |
| TBLSTR | BIBASSRC/MMSRC | PF | Store master (validation + short name) | Available (staged in _SUBPROGRAMS) |
| MKTPSC | not staged | PF | Postal sector table (all-sector list source) | Not found |
| WRKBSE | not staged | PF (work file, multi-member) | Per-run selection by Course Base | Not found |
| WRKDPT | staged in _SUBPROGRAMS | PF (work file, multi-member) | Per-run selection by Course Code | Available (staged) -- "Vendor/Dept/Sub Dept as Key" layout, repurposed |
| WRKTER | not staged | PF (work file, multi-member) | Per-run selection by Course Unit | Not found |
| WRKDLC | staged in _SUBPROGRAMS | PF (work file, multi-member) | Per-run selection by Store | Available (staged) -- "Delivery Charge Work File" layout, repurposed |
| WRKIMG | not staged | PF (work file, multi-member) | Per-run postal list by Store Postal Code | Not found |
| WRKDEM | not staged | PF (work file, multi-member) | Per-run store student records | Not found |
| SCGIRX | not staged | PF (work file, multi-member) | Per-run store student records (CSV source) | Not found |
| SGPOST1 | not staged | PF (work file, multi-member) | Per-run e-mail message body | Not found |
| *USRID | QSYS | pseudo file | Logged-on user profile | Available (system) |

### A.2 Programs

| Program | Library | Type | Role | Status |
|---|---|---|---|---|
| SST555CL | BIBASSRC/SCSRC | CLP | Controller | Available |
| SST555 | BIBASSRC/SCSRC | RPG OPM | Selection screen | Available |
| SST555JQ | BIBASSRC/SCSRC | CLP | Background job | Available |
| SST562 | -- | -- | Final extract step | Not found |
| SST558 | -- | -- | Base dimension selection | Not found |
| SST557 | -- | -- | Record writer by Course Base | Not found |
| SST640 | staged in _SUBPROGRAMS | RPG OPM | Course dimension selection | Available (staged in _SUBPROGRAMS) |
| SST560 | -- | -- | Record writer by Course Code | Not found |
| SST559 | -- | -- | Course unit dimension selection | Not found |
| SST561 | -- | -- | Record writer by Course Unit | Not found |
| SST556 | -- | -- | Postal sector selection screen | Not found |
| SST632 | staged in _SUBPROGRAMS | RPG OPM | Multi-school picker | Available (staged in _SUBPROGRAMS) |
| DEV584 | -- | -- | E-mail/message text | Not found |
| DEV568 | -- | -- | Document/stream-file names | Not found |
| SMLFTPC1 | -- | -- | E-mail/FTP delivery | Not found |
| SMLFTPCL | -- | -- | Former FTP helper (call commented out) | Not found (call commented out) |
| SGM580 | staged in _SUBPROGRAMS | RPG OPM | School user authentication | Available (staged in _SUBPROGRAMS) |
| SGM527 | staged in _SUBPROGRAMS | RPG OPM | Store authorization check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out, BR-003) |
| SGM670 | staged in _SUBPROGRAMS | RPG OPM | E-mail address check | Available (staged in _SUBPROGRAMS) -- ACTIVE (BR-002) |
| SGM525 | BIBASSRC | RPG OPM | Month (DDMMYYYY) validity | Available (staged in _SUBPROGRAMS) |
| DATE10 | BIBASSRC/CTLSRC | CLP | Date with century | Available (staged in _SUBPROGRAMS) |
| DAT506 | BIBASSRC/CTLSRC | RPG OPM | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT507 | BIBASSRC/CTLSRC | RPG OPM | Date format conversion | Available (staged in _SUBPROGRAMS) |
| MBRGET | staged in _SUBPROGRAMS | CLP/RPG | Next work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | staged in _SUBPROGRAMS | CLP | Add work-file member | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | staged in _SUBPROGRAMS | CLP | Remove work-file member | Available (staged in _SUBPROGRAMS) |
| MENU16 | BIBASSRC/CTLSRC | CLP/RPG | Menu option value lookup (8228) | Available (CTLSRC) |
| MENU55 | staged in _SUBPROGRAMS | RPG OPM | Menu option value lookup (0200, 0214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | BIBASSRC/CTLSRC | CLP/RPG | Job queue notification | Available (CTLSRC) |

### A.3 Display Files

| File | Library | Program | Status |
|---|---|---|---|
| SST555FM | BIBASSRC/SCSRC | SST555 | Available |
| SST632FM | staged in _SUBPROGRAMS | SST632 | Available (staged) |
| SST640FM | staged in _SUBPROGRAMS | SST640 | Available (staged) |

(The dimension/sector picker screens SST556FM, SST558FM, SST559FM are not staged.)

### A.4 Printer Files

| File | Library | Program | Status |
|---|---|---|---|
| (none staged) | -- | -- | No PRTF members staged for this module; output is a CSV e-mailed as an attachment (delivery helper not staged). |

### A.5 Summary

| Category | Available | Missing | Total |
|---|---|---|---|
| Database Files | 6 (+1 system pseudo) | 7 (MKTPSC, WRKBSE, WRKTER, WRKIMG, WRKDEM, SCGIRX, SGPOST1) | 14 |
| Programs | 18 | 11 (SST562, SST557, SST558, SST559, SST560, SST561, SST556, DEV584, DEV568, SMLFTPC1, SMLFTPCL) | 29 |
| Display Files | 3 | 0 | 3 |
| Printer Files | 0 | 0 (none expected in staged scope) | 0 |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| Member | Type | Lines | Last Modified | Author | Notes |
|---|---|---|---|---|---|
| SST555CL | CLP | 111 | 080812 (Add parameter to date month when call SST555JQ; Remove zip SCGIRX) | TAYLH | Controller; created 06 Jan 2010 TeeCH |
| SST555 | RPG OPM | 622 | 031214 (e-mail-address check); 17/08/2012 & 18/02/2013 (active/inactive criteria; RECSTS default 'A') | TeeCH / TAYLH | Selection screen; created 06 Jan 2010 TeeCH |
| SST555FM | DSPF | 123 | 20120817 171359 (REL-V6R1M0 5761-WDS) | TAYLH | SCRN1; earlier 91/05/15 VINCENT REL-R03M00, QPGMR REL-R08M00 |
| SST555JQ | CLP | 143 | 080812 (Add pass in parameter INYMTC; add zip WRKDEM) | TAYLH | Background job; created 06 Jan 2010 |

Full text of all four members is in the primary staged source folder:
`01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\` (uppercase extensions, carries the
031214 header block). A near-duplicate lowercase-extension folder,
`01_SOURCE_FILE\SST555_Extract_Students_Recs_By_PostalDis\`, also exists (older; lacks the
031214 stamps) and is used here only as a provenance note.

---

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 1.0 | December 2026 | Initial generation of the BR wiki, User Stories, and ERD from local staged source files in `01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\` |
| 1.1 | December 2026 | Functional Specification completed; sections 8 (full BR), 9 (full US), and 9A (full ERD) embedded verbatim from the companion documents; tail sections (10-23) and Appendices A-D authored from the staged source |

---

## Appendix D: Program Call Matrix

### D.1 SST555CL (4 called programs + 1 SBMJOB + member management)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | RTVUSRPRF + SGM580 | 'SCH' &ASUSR &MINLVL(1) &INNBR &USRLVL &PRGNM('SST555') &CANCOD &STRNUM &SPELVL | Authentication (program ends if not 'OK') |
| 2 | MBRGET | &MBR1 | Unique per-run member name |
| 3 | ADDMBR / OVRDBF | 'WRKBSE'/'WRKDPT'/'WRKTER'/'WRKDLC'/'WRKIMG'/'WRKDEM'/'SCGIRX', &MBR1 (x7) | Add and override per-run members |
| 4 | SST555 | &INNBR, &OPT1, &OPT2, &OPT3, &INSTR, &RECSTS, &INYMFR, &INYMTO, &SEL1, &SEL2, &CMDKEY | Selection screen with validation (11 parameters) |
| 5 | MENU16 | &CTLQS(8228) -> &JOBQ | Job queue name lookup |
| 6 | SBMJOB SST555JQ | CALL PGM(SST555JQ) PARM(&MBR1 &INYMTC) JOB(SST555JQ) JOBQ(&JOBQ) | Background job (immediate, no schedule) |
| 7 | MSGJOBQ | 'SST555JQ' | Job queue completion notification |
| 8 | DLTOVR / ZAPMBR | FILE(*ALL); 'WRKBSE '/'WRKDLC '/'WRKTER '/'WRKDPT '/'WRKIMG ' &MBR1 (x5 live) | Cleanup (WRKDEM/SCGIRX removals commented out) |

### D.2 SST555 (external calls in live code)

| Call Site | Called Program | Parameters | Purpose |
|---|---|---|---|
| Mainline | MENUCTL (OPEN/CHAIN/CLOSE) | key 1 | Screen header/footer |
| Mainline | MENUPRF (CHAIN) | IBM i user profile | User number (used only by the commented-out SGM527 check) |
| Mainline | DATE10 / DAT507 | SCDATE, 'DMY', 'YMD', CURDET | System date with century |
| Mainline | SGM670 | (user profile) -> QDWNYN | E-mail address check (BR-002) |
| Validation | DAT507 / SGM525 / DAT506 | XYYMM, 'YMD', 'DMY', ZYYMM, ERRFDT | From/To month validity, first-day build, year range |
| Validation | TBLSTR (CHAIN) | INSTR | School existence; store short name |
| Validation | WRKDLC (CHAIN/UPDATE) | INSTR -> WSTORE | Write selected store to the per-run member |
| Accept | SST558 / SST559 / SST640 | INNUMB / CRSSEL | Dimension selection screen (per dimension) |
| Accept | SST556 | INNUMB, CMDKE1 | Postal sector selection (select-sector branches) |
| Accept | SST632 | *BLANK, MSCH | Multi-school picker (when INSTR = 0) |
| Accept | MKTPSC (SETLL/READ) + WRKIMG (clear/write) | MSPDIS -> WCNUMB | All-sector postal list build |
| Accept | SST557 / SST560 / SST561 | INNUMB, INYMFR, INYMTO, RECSTS | Record writer (per dimension) |
| (commented) | SGM527 | INUSR#, INSTR, OUTCDA | Store authorization check (BR-003 -- NOT called) |

### D.3 SST555JQ (5 called programs + 2 CPYTOIMPF + member management)

| Step | Called Program | Parameters | Purpose |
|---|---|---|---|
| 1 | OVRDBF / ADDMBR | WRKDEM, SCGIRX to &MBR1; 'SGPOST1' &MBR1 | Per-run members |
| 2 | SST562 | &INYMTO (To Yr/Mth) | Final extract step (Not found) |
| 3 | DEV584 | &TITLE, 'CSV', &MBR1, &EMAIL, &MSGTX1, &MSGTX2 | E-mail/message text (Not found) |
| 4 | DEV568 | &FNAM(&MBR1), 'MSG', &DOC, 36 | Message stream-file name (Not found) |
| 5 | CPYTOIMPF | SGPOST1 &MBR1 -> &XDOCM1, MBROPT(*ADD), RCDDLM(*CRLF), DTAFMT(*FIXED) | Message stream file |
| 6 | MONMSG | MSGID(CPF2817) | No-records guard -- skip e-mail, GOTO END |
| 7 | DEV568 | &FNAM(&MBR1), 'CSV', &DOC, 37 | CSV stream-file name (Not found) |
| 8 | CPYTOIMPF | SCGIRX &MBR1 -> &XDOCMT, STMFCODPAG(*PCASCII), RCDDLM(*LF), STRDLM(*NONE), FLDDLM(X'05'), DECPNT(*PERIOD) | CSV stream file |
| 9 | MENU55 | &CTLQS(0200)/&CTLQS(0214) -> &MSGTAR/&ATTTAR | E-mail message / attachment targets |
| 10 | SMLFTPC1 | &MSGFIL, &MSGTAR, 'CSV', &ATTFIL, &ATTTAR | E-mail delivery (Not found) |
| 11 | DLTOVR / ZAPMBR | FILE(*ALL); 'SGPOST1'/'WRKDEM'/'SCGIRX' &MBR1 (x3) | Cleanup |

### D.4 Summary Statistics

| Metric | Value |
|---|---|
| Total programs in call tree (staged) | 4 (SST555CL, SST555, SST555FM, SST555JQ) |
| Programs called, available | 18 (module programs + pickers + work-file helpers + menu/message + date utilities + 1 commented-only caller SGM527) |
| Programs called, not found | 11 (SST556, SST557, SST558, SST559, SST560, SST561, SST562, DEV584, DEV568, SMLFTPC1, SMLFTPCL) |
| Total database files referenced | 14 (see A.1, including the *USRID pseudo file) |
| Total display files | 3 (SST555FM + 2 picker screens) |
| Total printer files | 0 staged |

---

*End of SST555 Complete Functional Specification*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SST555_Extract_Students_By_PostalDist\*
*Document standard: Business View v2 | December 2026*
