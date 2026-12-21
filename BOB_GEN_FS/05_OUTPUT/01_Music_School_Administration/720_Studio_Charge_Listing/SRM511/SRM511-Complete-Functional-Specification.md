# SRM511 -- Studio Charge Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## Diagram Files

| Figure | File Name | Status | Mermaid Source Location in This Document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency Diagram | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Program Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.2 |

## Table of Contents
1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full Business Rules Wiki embedded)
9. User Stories (full User Stories document embedded)
9A. Embedded ERD (Business View) (full ERD document embedded)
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

The module "Studio Charge Listing" (S720) lets an authorised school user request a studio
charge listing for a chosen school -- or for all schools -- and have the listing produced
as a batch job, so the charge report does not tie up the user's session.

The staged entry point (SRM511CL) performs a school-user authority check via SGM580
(environment 'SCH', minimum level 1, program name 'SRM511' -- the controller's own name, no
mismatch quirk) and starts the selection screen SRM511 with the JDA user ID returned by the
check. The screen program is an interactive single-screen loop:

- The user enters a school number (or leaves it blank for "All Schools") and a status flag
  (blank or 'A' only). Cmd 02 opens the authorised school search (SGM526, not staged).
- A non-blank school number is validated against the store table (TBLSTR): not found shows
  "school number is not valid." Found supplies the store name for display and triggers the
  per-school authority check (SGM527): a result other than 'Y' shows "You are not authorised
  to access this school." A blank school number skips both checks and displays "All Schools".
- The status flag must be blank or 'A'; anything else shows "Status code must be Blank or
  'A'."

On the confirm key (KG) with all validations passed, the screen program returns the confirm
code. The controller then resolves the job queue (GETQJ, overridden by menu option 8228 via
MENU16), submits batch job SRM512 -- command: call program SRM512 with the school number,
the JDA user ID and the status flag; job name: SRM512 -- and notifies the job queue via
MSGJOBQ.

The batch engine SRM512 is NOT staged: what the studio charge listing contains (data
sources, sort order, print layout, output device) is: Unable to determine from source code.
Only the submission path is provable from the controller.

Module identity notes: menu name "Studio Charge Listing"; CLP header description "Print
Studio Booking Charge Listing"; RPG header description "Print Studio Charge Listing"; both
dated 17th Nov 2000 by Janice Tay; the RPG header "Modified On:" field is blank (no
recorded modifications).

### 1.1 Source Files Analyzed

| File | Lines | Staged Path | Role |
|---|---|---|---|
| SRM511CL.clp | 75 | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/ | Controller: authority check, selection-screen call, batch submission |
| SRM511.rpg | 101 | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/ | Main program: selection screen, validation, confirm hand-off |
| SRM511FM.dspf | STUB (5 lines, 243 bytes) | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/ | Display file source -- placeholder stub only; layout: Unable to determine from source code. |

Supporting staged definitions consulted (other module staging): SGM580.rpg, SGM527.rpg,
DATE10.rpg, MENUCTL.pf, TBLSTR.pf, SCHUAL.pf, SCHUALL1.lf, SCHUALL2.lf in
01_SOURCE_FILE/_SUBPROGRAMS. Placeholder stubs (no content): DATGET.clp, SGM526.rpg,
SGM526FM.dspf in the same folder.

### 1.2 Scope

In scope: everything provable from the three staged files of this module plus the staged
definitions above. Out of scope / not staged: SRM512 (batch listing engine), SGM526 and
SGM526FM (school search), DATGET local extract (placeholder stub; the utility is Available
(CTLSRC) per the shared standard), GETQJ, MENU16, MSGJOBQ (Available (CTLSRC), internals not
staged), MKTSLP, TBLSTX -- all marked "Not found" in Appendix A and treated as "Unable to
determine from source code." where their behaviour would otherwise be required. SRM511FM.DSPF
not staged (stub) -- Unable to determine from source code.

## 2. Program Overview

### 2.1 SRM511CL (CLP, controller, 75 lines)

Declares working variables (L9-40), then:

1. Derives the invoking user profile (RTVUSRPRF of the returning user profile, L45).
2. Calls SGM580 (L46-47) with parameters: 'SCH' (environment), the invoking user, minimum
   level 1 (&MINLVL, numeric 1 0), &INNBR (receives the JDA user ID -- the SGM580 output
   parameter USRSCH, 50 characters in the SGM580 interface; declared here as numeric 5), the
   user level (returned), the program name variable &PRGNM whose value is 'SRM511' (the
   controller's own name), the cancel code (returned), the string number (returned) and the
   special level (returned).
3. If the returned cancel code is not 'OK', jumps to the END label (L48) and ends without
   starting the selection screen.
4. Initialises the command key to two blanks (L53) and calls SRM511 with the command key,
   the school number, the status flag and the JDA user ID (L54-55).
5. If the returned command key is 'KA' (return), jumps to END (L57) -- nothing submitted.
6. Copies the school number to &ZTDSTR (character 3, L58) and the JDA user ID to &ZUSRID
   (character 5, L59).
7. Calls GETQJ with the queue, job description, job queue and program-name variables (L61)
   -- resolves the job description and job queue for the batch job. &PGMNAM is passed
   without initialisation; GETQJ is not staged, so the parameter roles are: Unable to
   determine from source code.
8. Sets the menu option value to 8228 (L65), calls MENU16 with it (L66-67) and replaces the
   job queue name with the returned alias &CTLQAL (L68) -- the option value overrides the
   GETQJ job queue. The other MENU16 outputs (&CTLQDS, &CTLQST, &CTLQNV, &CTLQED) are never
   used after the call.
9. Submits the batch job (L70-71): SBMJOB with command CALL PGM(SRM512) PARM(&ZTDSTR
   &ZUSRID &XSTSF), job name SRM512, job description &JOBD and job queue &JOBQ as resolved.
10. Calls MSGJOBQ with program name 'SRM512' (L73) to notify the job queue.
11. END: ENDPGM (L75).

Unused declarations: &FLAG, &INCNTR, &NAME, &CMD, &ZTDNUM. No date overrides, no message
handling, no password handling.

### 2.2 SRM511 (RPG, main program, 101-line staged listing)

Fixed-format OPM RPG. Specifications:

- H-spec (L1-7): program header comments (Program Name SRM511, description "Print Studio
  Charge Listing", written 17th Nov 2000 by Janice Tay; "Modified On:" blank).
- E-specs (L12-13): ERR table (error messages, 60-character entries; three entries 01-03)
  and TXT table (text, 30-character entries; one entry 01).
- F-specs (L8-10): SRM511FMCF (external display file, WORKSTN); MENUCTL (disk, UC); TBLSTR
  (disk, keyed).
- No I-spec or D-spec field definitions appear in the staged listing; field types and
  lengths beyond the parameter declarations and opcode usage are inferred (see 23.4).

Calculation spec sequence (as staged):

1. Entry point with four parameters: XCMDKY (2), XTDSTR (30), XSTSF (1), INNUMB (50)
   (L15-19). The fourth parameter carries the JDA user ID from the controller.
2. Z-ADD INNUMB to USRID (50) (L21) -- copies the JDA user ID into the user-number field
   (a numeric opcode used as a move; see 23.2).
3. OPEN MENUCTL; CHAIN MENUCTL on the constant key value 1 with failure indicator 99 (no
   handling routine exists in the staged source); CLOSE MENUCTL (L22-24). The chained
   record is the screen header record for this module.
4. Z-ADD 0 to QDATE; CALL 'DATGET' with QDATE (60) -- system date in DMY system format
   (L27-29).
5. Z-ADD 0 to SYSDAT; CALL 'DATE10' (PARM as staged: zero literal and SYSDAT; L31-33) --
   system date with century.
6. TAG START (L35): EXFMT record SCRN1 (L36); MOVEA '000' to indicator positions 21-23
   (L37 -- clears the error-indicator area after each display); MOVE *BLANKS to ERROR (L38).
7. Cmd 01 (Return, indicator KA): MOVE 'KA' to XCMDKY; GOTO END (L41-44). The label line at
   L40 ("Cmd 01 = Return") is a one-column-misaligned comment (column 7 = '-').
8. Cmd 02 (Search School, indicator KB): CALL 'SGM526' with INNUMB (50) and INCODA (30)
   (L48-50); if INCODA is not zero, Z-ADD it into XTDSTR and clear INCODA (L51-54); GOTO
   START (L55). The trailing comment "CMD 03" on the DO line (L47) is mislabelled -- the
   block implements Cmd 02. SGM526 is not staged: search internals are Unable to determine
   from source code.
9. School validation (L59-66): if XTDSTR is not zero, CHAIN TBLSTR on the school number
   (indicator 97). Found (N97): MOVEL STRNAM to XTDSTT (school name display). Not found (97):
   ERROR = ERR,1 ("school number is not valid."), SETON 21, GOTO START.
10. Per-school authority (L67-77, runs only after a successful store-table lookup): clear
    OUTCDA; CALL 'SGM527' with USRID (50), XTDSTR (30) and OUTCDA (1); if OUTCDA is not 'Y':
    ERROR = ERR,2 ("You are not authorised to access this school."), SETON 21, GOTO START.
11. ELSE branch -- blank school number (L78-80): MOVEL TXT,1 to XTDSTT, i.e. the text
    "All Schools". No store-table lookup and no authority check.
12. Status validation (L83-88): if XSTSF is not blank and not 'A': SETON 22, ERROR = ERR,3
    ("Status code must be Blank or 'A'."), GOTO START.
13. Any key other than the confirm key: NKG GOTO START (L90 -- redispatch to the screen).
14. Confirm key (KG): MOVE 'KG' to XCMDKY (L91).
15. TAG END (L92-94): SETON LR; RETRN.

Message table (verbatim, L96-101): 01 "school number is not valid." (note: the source text
begins with a lower-case "s"), 02 "You are not authorised to access this school.", 03
"Status code must be Blank or 'A'."; text table 01 "All Schools".

### 2.3 SRM511FM (DSPF, display file, STUB)

The staged SRM511FM.DSPF is a placeholder stub (5 lines, 243 bytes). SRM511FM.DSPF not
staged (stub) -- Unable to determine from source code. The program references display file
object SRM511FMCF (F-spec L8, WORKSTN, external) and formats record SCRN1 (EXFMT L36).
Layout, field positions, labels, colours and the green-screen title cannot be documented.

Fields the staged program touches (inferred from parameter declarations and calculation
operations only): command key XCMDKY (2); school number XTDSTR (30); school name display
XTDSTT (receives STRNAM or "All Schools"); status flag XSTSF (1); error message ERROR
(receives ERR,1-3); user number INNUMB/USRID (50); date fields QDATE and SYSDAT. Error
indicators 21 (school/authority failures) and 22 (status failure) are raised on validation
failure; indicator 23 is cleared after each display but is never set in the staged code.
Indicator positions 21-23 are cleared after every EXFMT (L37).

## 3. Functional Specification

### 3.1 Controller (SRM511CL)

The controller gates the selection screen on school-user authority and, on confirmation,
submits the batch job. It never prompts and never transforms user data beyond the type
conversions at L58-59. On a failed authority check the session simply ends; no message is
issued by the staged controller (any user-facing message would come from SGM580 itself,
whose source is staged separately). After the screen returns, the controller tests only for
the return code 'KA'; because the screen program can only return 'KA' or 'KG', the "not KA"
path is the confirm path.

### 3.2 Initialization (SRM511)

Before any screen is displayed the program: copies the JDA user ID (fourth parameter) into
the user-number field; loads the menu control header record (constant key 1); retrieves the
system date twice (DATGET -- DMY system format; DATE10 -- with century). Both date values
feed the screen's date display; their on-screen positions are: Unable to determine from
source code (display file not staged).

### 3.3 Selection Screen Loop (SCRN1)

The main loop displays SCRN1, clears the previous error indicators and error text, and
branches on the command key pressed. Cmd 01 ends the program with the return code. Cmd 02
opens the school search. Any other key runs the validation chain (school, authority,
status). The confirm key is no exception: a selection that fails validation is rejected
with its error message and is NOT submitted.

### 3.4 School Search Path (Cmd 02)

Cmd 02 calls SGM526 with the user's JDA user ID, so the user can pick an authorised school
instead of typing its number. SGM526 returns a school code in INCODA; if it is not zero, the
code is copied into the school number field, INCODA is cleared, and the screen redisplays
for normal validation. SGM526 is not staged (placeholder stub): the search screen and its
behaviour are: Unable to determine from source code.

### 3.5 School Validation and Per-School Authority

Non-blank school number: chained against the store table (TBLSTR, keyed on store number).
Not found: error 01 ("school number is not valid."), indicator 21, redisplay. Found: the
store name is displayed, then the per-school authority check runs -- SGM527 is called with
the user's JDA user ID and the school number; it chains SCHUAL (user access level control)
on user number + store number, and, failing that, scans the sales team/staff file (MKTSLP)
for chain-type ('C') records of the user and checks the school status authority table
(TBLSTX) for an authorised flag ('Y'). A result of 'Y' passes; anything else raises error 02
("You are not authorised to access this school."), indicator 21, redisplay. Blank school
number: no lookup and no authority check; "All Schools" is displayed.

### 3.6 Status Flag Validation and Confirm Path

The status flag must be blank or 'A'; any other value raises error 03 ("Status code must be
Blank or 'A'."), indicator 22, redisplay. The business meaning of the 'A' value is not
documented in the staged source: Unable to determine from source code. When all validations
pass and the confirm key (KG) was pressed, the program sets the command key to 'KG' and
ends. Any other key redisplays the screen.

### 3.7 Batch Submission Path

On the returned confirm code the controller: (1) copies the school number and JDA user ID
into the submission variables; (2) calls GETQJ to resolve the job description and job queue;
(3) calls MENU16 with option value 8228 and replaces the job queue name with the returned
alias; (4) submits SBMJOB -- command CALL PGM(SRM512) with the school number, JDA user ID
and status flag, job name SRM512; (5) calls MSGJOBQ with 'SRM512'. The staged controller
performs no error checking on the GETQJ, MENU16, SBMJOB or MSGJOBQ results. What SRM512
does with the parameters: Unable to determine from source code.

## 4. Logical Application Structure

| Layer | Component | Responsibility |
|---|---|---|
| Entry | SRM511CL | Authority gate (SGM580), parameter hand-off, batch submission |
| Presentation | SRM511FMCF / SCRN1 (staged source SRM511FM.DSPF -- STUB) | Selection screen: school number, school name, status flag, error area, date |
| Presentation | SGM526 (not staged) | Authorised school search sub-screen (Cmd 02) |
| Control | SRM511 main loop | Loop control, command-key routing, confirm hand-off |
| Validation | SRM511 | Store-table lookup, per-school authority check, status flag test |
| Utilities | SGM580, SGM527, DATGET, DATE10 | Entry authority check, per-school authority, date retrieval |
| Batch | SRM512 (not staged) | Studio charge listing engine -- content: Unable to determine from source code. |
| Data | TBLSTR, MENUCTL, SCHUAL (via SGM527), MKTSLP (via SGM527, not staged), TBLSTX (via SGM527, not staged) | Store/school master, menu control, access authority sources |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects the menu option "Studio Charge Listing"; the controller derives the
   user profile and calls SGM580 ('SCH', minimum level 1, program 'SRM511'). On a cancel
   code other than 'OK' the session ends.
2. The controller initialises the command key to blank and starts SRM511 with the command
   key, the school number, the status flag and the JDA user ID.
3. SRM511 copies the user ID into its user-number field, fetches the menu control header
   record (constant key 1), retrieves the system date (DATGET DMY + DATE10 with century),
   and displays SCRN1.
4. Cmd 01: the program sets the return code 'KA' and ends; the controller ends without
   submitting anything.
5. Cmd 02: SGM526 is called with the user ID; a non-zero school code is copied into the
   school number field; the screen redisplays.
6. Any other key: if the school number is non-zero, TBLSTR is chained -- not found shows
   "school number is not valid." (indicator 21); found displays the store name and runs
   SGM527 -- a result other than 'Y' shows "You are not authorised to access this school."
   (indicator 21). A blank school number displays "All Schools" and skips both checks.
7. The status flag must be blank or 'A' -- otherwise "Status code must be Blank or 'A'."
   (indicator 22). Every failure redisplays the screen; the user may correct the selection.
8. On the confirm key (KG) with all validations passed, the program returns the confirm
   code 'KG'.
9. The controller resolves the job queue: GETQJ (job description, job queue), then MENU16
   option 8228 replaces the job queue name with the returned alias.
10. The controller submits batch job SRM512 (call program SRM512 with school number, JDA
    user ID, status flag; job name SRM512) and calls MSGJOBQ with 'SRM512'.
11. SRM512 produces the listing: content, layout and print behaviour are: Unable to
    determine from source code.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Studio Charge Listing selected] --> B[Controller derives invoking user profile]
    B --> C{SGM580 school user check returns OK}
    C -->|no| X[Controller ends, module does not start]
    C -->|yes| D[Selection screen SRM511 starts with blank command key]
    D --> E[Fetch menu control header record key 1, get system date]
    E --> F[Display SCRN1 selection screen]
    F --> G{Command key pressed}
    G -->|Cmd 01 Return| H[Set return code KA]
    H --> X
    G -->|Cmd 02 Search| I[Call SGM526 school search with user ID]
    I --> J{School code returned non-zero}
    J -->|yes| K[Copy code to school number field, clear temp field]
    K --> F
    J -->|no| F
    G -->|any other key| L{School number entered}
    L -->|yes| M{School found in store table TBLSTR}
    M -->|no| N[Error 01 school number is not valid, indicator 21]
    N --> F
    M -->|yes| O[Display store name in school name field]
    O --> P{SGM527 returns Y for user and school}
    P -->|no| Q[Error 02 You are not authorised to access this school, indicator 21]
    Q --> F
    P -->|yes| R{Status flag blank or A}
    L -->|no| S[Display All Schools in school name field]
    S --> R
    R -->|no| T[Error 03 Status code must be Blank or A, indicator 22]
    T --> F
    R -->|yes| U{Confirm key KG}
    U -->|no| F
    U -->|yes| V[Set confirm code KG, end screen program]
    V --> W[GETQJ resolves job description and job queue]
    W --> W2[MENU16 option 8228 overrides job queue name]
    W2 --> Y[SBMJOB job SRM512 calls SRM512 with school number, user ID, status flag]
    Y --> Z[MSGJOBQ notification for SRM512]
    Z --> ZZ[End - batch job submitted, listing content unknown]
```

## 6. Decision Logic

| # | Decision (business terms) | Condition | True Outcome | False Outcome |
|---|---|---|---|---|
| D1 | Authority check passed | SGM580 cancel code = 'OK' | Start selection screen | Controller ends |
| D2 | Menu control header record found | MENUCTL chain on constant key 1 succeeds | Screen header loaded for the display | Indicator 99 raised; no handling routine in staged source -- Unable to determine from source code. |
| D3 | Return key pressed (Cmd 01) | Indicator KA | Set return code 'KA', end program | Continue |
| D4 | Search key pressed (Cmd 02) | Indicator KB | Call SGM526 school search | Normal validation path |
| D5 | Search returned a school code | INCODA not zero after SGM526 | Copy code to school number, clear temp field, redisplay | Redisplay unchanged |
| D6 | School number entered | XTDSTR not zero | Store-table validation path | All Schools path (display "All Schools", skip checks) |
| D7 | School found in store table | TBLSTR chain on school number succeeds (indicator 97 off) | Display store name; run per-school authority check | Error 01, indicator 21, redisplay |
| D8 | Per-school authority granted | SGM527 returns 'Y' | Run status flag validation | Error 02, indicator 21, redisplay |
| D9 | Status flag valid | XSTSF blank or 'A' | Continue to confirm test | Error 03, indicator 22, redisplay |
| D10 | Confirm key pressed | Indicator KG | Set confirm code 'KG', end program | Any other key redisplays (NKG GOTO START) |
| D11 | Controller post-screen gate | Returned command key = 'KA' | End without submitting | Submit batch job SRM512 |

## 7. State Transitions

| State | Trigger | Next State |
|---|---|---|
| Not started | Menu option selected, authority OK | Selection screen |
| Selection screen | Cmd 01 (KA) | Ended -- nothing submitted |
| Selection screen | Cmd 02 (KB) | School search (SGM526), then back to selection screen |
| Selection screen | Other key, school validation fails (error 01) | Selection screen (indicator 21 highlighted) |
| Selection screen | Other key, authority check fails (error 02) | Selection screen (indicator 21 highlighted) |
| Selection screen | Other key, status invalid (error 03) | Selection screen (indicator 22 highlighted) |
| Selection screen | Other key, non-confirm, validations pass | Selection screen |
| Selection screen | Confirm (KG) with all validations passed | Ended -- confirm code returned, batch job submitted |
| Controller | Screen returned 'KA' | Ended -- nothing submitted |
| Controller | Screen returned 'KG' | Batch submission (GETQJ, MENU16 8228, SBMJOB SRM512, MSGJOBQ), then ended |

No persistent state is written by the staged module: TBLSTR and MENUCTL are read (chained)
only; the display file is the only update-capable file in the module. Batch-job behaviour
(SRM512, not staged) may read/write data: Unable to determine from source code.

## 8. Business Rules

# Studio Charge Listing
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This Business Rules Wiki (Business View) documents the module **Studio Charge Listing**
(module S720, called program SRM511CL / main program SRM511) of the Yamaha Music (Asia)
Music School Administration System running on the AS/400 (IBM i). It is written in plain
business language for business owners and functional analysts.

The module is a print-request procedure with two halves. The interactive half is a
selection screen: the user picks a school (or leaves the school number blank for "All
Schools"), optionally sets a status flag, and the program validates the selection (school
exists in the store table; the user is authorised for that school; status flag is blank or
'A'). The controller half submits the actual listing as a batch job: once the user confirms,
the controller resolves a job queue, submits program SRM512 as job SRM512 with the
selection parameters, and notifies the job queue. The batch engine SRM512 is NOT staged, so
what the printed listing contains is: Unable to determine from source code.

Document standard: Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md).
Source of truth: staged source folder 01_SOURCE_FILE/SRM511_Studio_Charge_Listing
(SRM511CL.CLP 75 lines, SRM511.RPG 101 lines, SRM511FM.DSPF -- STUB ONLY, see Known Gaps).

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

Purpose: allow an authorised school user to request a studio charge listing for a chosen
school (or for all schools) and to have the listing produced as a batch job, so that the
charge report can be printed without tying up the user's session.

| Program | Type | Purpose |
|---|---|---|
| SRM511CL | CLP (controller) | Derives the invoking user, runs the school-user authority check (SGM580), shows the selection screen (SRM511), and on confirmation resolves the job queue and submits batch job SRM512 |
| SRM511 | RPG (main program) | Selection screen: school number entry/search, store-table validation, per-school authority check, status flag validation; returns the confirm key to the controller |
| SRM511FM | Display file (DDS) | The selection screen layout. NOT STAGED (staged file is a placeholder stub) -- screen layout: Unable to determine from source code. |
| SGM580 | RPG (utility) | School user authority level check (Available, staged in _SUBPROGRAMS) |
| SGM526 | RPG (called) | Authorised school number search, invoked by Cmd 02. NOT STAGED (placeholder stub) -- behaviour: Unable to determine from source code. |
| SGM527 | RPG (utility) | Per-school access authority check (Available, staged in _SUBPROGRAMS) |
| GETQJ | CLP (utility) | Resolves the job description and job queue for the batch submission (Available, CTLSRC) |
| MENU16 | CLP (utility) | Returns menu option value 8228, which supplies the job queue name override (Available, CTLSRC) |
| MSGJOBQ | CLP (utility) | Sends a notification message to the job queue about job SRM512 (Available, CTLSRC) |
| DATGET | CLP (utility) | Retrieves the system date in DMY system format (Available (CTLSRC) per the shared standard; the staged local extract is a placeholder stub -- internals: Unable to determine from source code.) |
| DATE10 | RPG (utility) | Returns the current system date with century (Available, CTLSRC) |
| SRM512 | RPG (batch engine) | The actual studio charge listing batch program. NOT STAGED -- listing content, print behaviour and file usage: Unable to determine from source code. |

## 2. How to Access This Module

The user selects the menu option "Studio Charge Listing" from the calling menu. The menu
number is not recoverable from the staged sources (the local CSV mirror for this batch
carries no menu-number column); the module identity used throughout these documents is the
menu name "Studio Charge Listing" (module S720).

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Studio Charge Listing | SRM511CL |

Access requires a school user profile that passes the SGM580 authority check at minimum
level 1 for program name 'SRM511' (see section 9). After that gate, a second, per-school
authority check (SGM527) applies to the school the user selects.

## 3. User Stories

See the companion document SRM511-User-Stories.md.

| Story | Title |
|---|---|
| US-001 | Be authorised as a school user before the module runs |
| US-002 | See the selection screen with the school name, date and error area |
| US-003 | Enter a school number and have it validated |
| US-004 | Search for a school via the authorised school search |
| US-005 | Leave the school number blank to list charges for all schools |
| US-006 | Be blocked when the entered school number is not valid |
| US-007 | Be blocked when I am not authorised for the selected school |
| US-008 | Be restricted to blank or 'A' for the status flag |
| US-009 | Submit the studio charge listing as a batch job |
| US-010 | Receive a job queue notification for the submitted job |
| US-011 | Leave the module without producing anything |

## 4. Business Rules

### BR-001: School user authorisation is required before the module runs
The controller derives the invoking user profile, then calls the school-user authority
program (SGM580) with the school environment ('SCH'), the invoking user, a minimum level of
1, and the program name 'SRM511' (the controller's own name -- no name-mismatch quirk). If
the authority check does not return a cancel code of 'OK', the controller ends and the
selection screen is never displayed.
Source: SRM511CL.CLP lines 18, 45-48.

### BR-002: The authority check returns the user's JDA user ID, which flows through the whole module
The fourth parameter of the SGM580 call is an output "JDA user ID" (50 characters in the
SGM580 interface); the controller stores it and passes it to the main program as the fourth
selection-screen parameter. The main program copies it into its user-number field and later
passes it, together with the selected school number, to the per-school authority check
(SGM527). The controller also passes the same user number to the batch job (as its second
submission parameter).
Source: SGM580.rpg line 36 (interface); SRM511CL.CLP lines 13, 46-55, 59; SRM511.RPG lines 19, 21, 70.

### BR-003: The screen header record is fetched at start with no failure handling
At start the program opens, chains, and closes the menu control master (MENUCTL) with the
constant key value 1 (the screen header record for this module). A not-found condition is
raised as an indicator, but the staged program contains no error handling routine for it, so
the runtime behaviour when the record is absent is: Unable to determine from source code.
The staged menu control extract does not include the key field definition.
Source: SRM511.RPG lines 22-24; MENUCTL.PF staged extract (10 lines, key field not in extract).

### BR-004: The current system date is retrieved for the screen
The program retrieves the current system date twice before the screen loop: once through the
date utility DATGET (system date in DMY system format) and once through the date utility
DATE10 (system date with century). Both values feed the screen's date display. Because the
display file is not staged, the exact on-screen position of these values is: Unable to
determine from source code.
Source: SRM511.RPG lines 26-33.

### BR-005: Cmd 01 (Return) ends the module without producing anything
When the user presses the return key (Cmd 01), the program sets the command-key flag to the
return code and ends; the controller sees the return code and ends without submitting any
batch job. No listing is produced and no data is written.
Source: SRM511.RPG lines 40-44; SRM511CL.CLP line 57.

### BR-006: Cmd 02 opens the authorised school search
When the user presses the search key (Cmd 02), the program calls the authorised school
number search (SGM526), passing the user's JDA user ID and receiving a school code. If a
school code is returned (not zero), it is copied into the school number field and the
temporary field is cleared, and the screen is redisplayed for further validation. SGM526 is
not staged (placeholder stub): the internals of the search screen are: Unable to determine
from source code.
Source: SRM511.RPG lines 46-56.

### BR-007: The entered school number must exist in the store table (TBLSTR)
When a school number is entered, it is looked up in the store table (TBLSTR, keyed on store
number). If the record is NOT found, the message "school number is not valid." is shown and
the user is returned to the screen. If the record IS found, the store name from the record is
moved to the school name display field. (In this system family the "school" selection is
keyed against the MMS Store Table; the displayed name is the store name.)
Source: SRM511.RPG lines 58-66; TBLSTR.PF (Store Number key, Store Name field); message 01 (SRM511.RPG line 97).

### BR-008: The user must hold per-school access authority for the selected school
After the store-table lookup succeeds, the program checks the user's authority for that
school: it clears the authority flag and calls the school access authority program (SGM527)
with the user's JDA user ID and the school number. SGM527 returns 'Y' when either (a) a
User Access Level Control record (SCHUAL) exists for the user number and store number, or
(b) a chain-type ('C') record in the sales team/staff file (MKTSLP) for that user leads to a
school status table (TBLSTX) record flagged as authorised for the selected school. If the
result is not 'Y', the message "You are not authorised to access this school." is shown and
the user is returned to the screen. The region/district/store authority variants inside
SGM527 are commented out in the source (added 01/06/2018, removed 18/09/2018 per that
program's header notes).
Source: SRM511.RPG lines 67-77; message 02 (SRM511.RPG line 98); SGM527.rpg lines 44-59 (SCHUAL chain), lines 61-78 (MKTSLP/TBLSTX chain-authority scan).

### BR-009: A blank school number means "All Schools"
If the school number is left blank (zero), no store-table lookup and no per-school authority
check are performed; the text "All Schools" is displayed in the school name field instead.
The batch job is then submitted with the zero/blank school number. What the batch engine
does with a blank school number is: Unable to determine from source code.
Source: SRM511.RPG lines 59, 78-80, 100-101 (text table record 01).

### BR-010: The status flag must be blank or 'A'
The status flag may only be blank or 'A'. Any other value raises the message "Status code
must be Blank or 'A'." and the user is returned to the screen. The business meaning of the
'A' value is not documented in the staged source: Unable to determine from source code.
Source: SRM511.RPG lines 82-88; message 03 (SRM511.RPG line 99).

### BR-011: Validation runs on every key press other than Cmd 01 and Cmd 02 -- including the confirm key
The school validation (BR-007/BR-008) and status validation (BR-010) are performed whenever
the user presses any key other than the return and search keys. The confirm key is no
exception: a selection that fails validation is rejected with an error message and is NOT
submitted. Any other (non-confirm) key redisplays the screen.
Source: SRM511.RPG lines 41-56 (KA/KB blocks), 58-90 (validation fall-through), line 90 (redispatch for non-confirm keys).

### BR-012: The confirm key submits the listing as batch job SRM512
When the confirm key is pressed and validation passes, the program returns the confirm code
to the controller. The controller then: (1) resolves the job description and job queue for
program SRM511 via GETQJ; (2) calls menu option 8228 via MENU16 and replaces the job queue
name with the returned value (the option value overrides the GETQJ job queue); and (3)
submits batch job SRM512 -- command: call program SRM512 with the school number, the user's
JDA user ID and the status flag; job name: SRM512; job description and job queue as resolved
above. It then notifies the job queue via MSGJOBQ with program name 'SRM512'.
Source: SRM511.RPG lines 90-94; SRM511CL.CLP lines 58-73.

### BR-013: The batch listing engine (SRM512) is not staged
The submitted job runs program SRM512, which is not present in the staged sources. What the
studio charge listing contains (data sources, sort order, print layout, output device) is:
Unable to determine from source code. Only the submission path -- parameters, job name, job
queue resolution and the MSGJOBQ notification -- is provable from the controller.
Source: SRM511CL.CLP lines 70-73 (submission only).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

Numbered walkthrough:

1. The controller derives the invoking user profile and calls SGM580 (environment 'SCH',
   minimum level 1, program name 'SRM511'). Anything other than cancel code 'OK' ends the
   controller immediately.
2. The controller calls the selection screen (SRM511) with a blank command key, the school
   number, the status flag and the user's JDA user ID.
3. The screen program loads the screen header record (menu control, key 1), retrieves the
   system date, and displays the selection screen.
4. Cmd 01 (Return): the program ends with the return code; the controller ends without
   submitting anything.
5. Cmd 02 (Search School): SGM526 is called with the user's JDA user ID; a returned school
   code is copied into the school number field; the screen redisplays.
6. Any other key press (including the confirm key): the entered school number is validated
   against the store table (TBLSTR); on success the store name is displayed and the
   per-school authority check (SGM527) runs; a blank school number displays "All Schools"
   and skips both checks; the status flag is validated (blank or 'A').
7. Any validation failure shows its message, raises the error indicator, and redisplays the
   screen; the user may correct the selection.
8. On the confirm key with all validations passed, the program ends with the confirm code.
9. The controller resolves the job queue (GETQJ, then menu option 8228 via MENU16 overrides
   the job queue name), submits batch job SRM512 with the school number, user ID and status
   flag, and calls MSGJOBQ to notify the job queue.

```mermaid
flowchart TD
    A[Controller derives user profile] --> B{SGM580 cancel code OK}
    B -->|no| Z[End -- nothing submitted]
    B -->|yes| C[Selection screen SRM511 displayed]
    C --> D{Key pressed}
    D -->|Cmd 01 Return| E[Set return code KA] --> Z
    D -->|Cmd 02 Search| F[Call SGM526 school search]
    F --> G{School code returned non-zero}
    G -->|yes| H[Copy code to school number field] --> C
    G -->|no| C
    D -->|other key| I{School number entered}
    I -->|yes| J{Store table TBLSTR found}
    J -->|no| K[Error school number is not valid] --> C
    J -->|yes| L{SGM527 authority returns Y}
    L -->|no| M[Error not authorised to access this school] --> C
    L -->|yes| N{Status flag blank or A}
    I -->|no| O[Display All Schools] --> N
    N -->|no| P[Error status code must be Blank or A] --> C
    N -->|yes| Q{Confirm key KG}
    Q -->|no| C
    Q -->|yes| R[GETQJ then MENU16 option 8228 job queue override]
    R --> S[SBMJOB SRM512 with school number user ID status flag]
    S --> T[MSGJOBQ notification for SRM512] --> U[End -- job submitted]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School user authority (controller gate) | SGM580 cancel code must be 'OK' (environment 'SCH', minimum level 1, program name 'SRM511') | Controller ends; the selection screen never starts |
| Screen header record | Menu control record for key 1 must exist | Failure indicator raised; no handling routine in staged source -- runtime behaviour: Unable to determine from source code. |
| School number | Must exist in the store table (TBLSTR) | Message "school number is not valid." shown; error indicator raised; user returned to the screen |
| School authority | SGM527 must return 'Y' for the user/school combination | Message "You are not authorised to access this school." shown; error indicator raised; user returned to the screen |
| Status flag | Must be blank or 'A' | Message "Status code must be Blank or 'A'." shown; error indicator raised; user returned to the screen |

## 7. Data Entities

Business names are used; the physical file name is shown in parentheses.

| Business Entity | Physical File | Role in This Module |
|---|---|---|
| Store Table (school/store master: store number, store name, address and retail fields) | TBLSTR | School number validation and school name display. Available (MMSRC; staged extract in _SUBPROGRAMS) |
| Menu Control (system name, centered name, short name, screen name, fast-path users) | MENUCTL | Screen header record fetched at start (key 1). Available (CTLSRC; staged extract in _SUBPROGRAMS, key field not in extract) |
| User Access Level Control (user number, store number, access level, default flag) | SCHUAL | First authority source consulted by SGM527 for the per-school check. Available (staged in _SUBPROGRAMS) |
| Sales Team/Staff File (user, marketing type, membership) | MKTSLP | Second authority source consulted by SGM527 (chain-type 'C' scan). Not found |
| School Status Table (school key, authority flag) | TBLSTX | Authority flag checked by SGM527 during the chain-authority scan. Not found |
| Selection Screen (school number, school name, status flag, error message, date fields) | SRM511FM (display file) | The single screen of the module. NOT STAGED (placeholder stub) -- layout: Unable to determine from source code. |
| Batch Submission Parameters (school number, JDA user ID, status flag) | (parameter handoff to SRM512) | The data the batch job receives. SRM512 not staged -- downstream use: Unable to determine from source code. |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority level check (called by the controller) | Available (staged in _SUBPROGRAMS; SCSRC) |
| SRM511 | Selection screen (main program, called by the controller) | Available (staged in this module folder) |
| DATGET | System date in DMY system format | Available (CTLSRC) per shared standard; staged local extract is a placeholder stub -- internals: Unable to determine from source code. |
| DATE10 | System date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SGM526 | Authorised school number search (Cmd 02) | Not found (staged entry is a placeholder stub) -- behaviour: Unable to determine from source code. |
| SGM527 | Per-school access authority check | Available (staged in _SUBPROGRAMS) |
| GETQJ | Job description / job queue resolution for the batch job | Available (CTLSRC) |
| MENU16 | Menu option 8228 -- job queue name override | Available (CTLSRC) |
| MSGJOBQ | Job queue notification for job SRM512 | Available (CTLSRC) |
| SBMJOB | IBM i command submitting batch job SRM512 | Operating system command |
| SRM512 | Studio charge listing batch engine | Not found -- internals: Unable to determine from source code. |

### Database Files Used

| File | Accessed By | Availability |
|---|---|---|
| MENUCTL (menu control) | SRM511 (open/chain/close at start) | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| TBLSTR (store table) | SRM511 (chain on school number) | Available (MMSRC; staged extract in _SUBPROGRAMS) |
| SRM511FM (display file) | SRM511 (screen I/O) | Not found (staged file is a placeholder stub) |
| SCHUAL (user access level control) | SGM527 (chain, via SRM511's authority check) | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 / SCHUALL2 (SCHUAL logical views) | SGM527 family | Available (staged in _SUBPROGRAMS) |
| MKTSLP (sales team/staff file) | SGM527 (sequential scan) | Not found |
| TBLSTX (school status table) | SGM527 (chain) | Not found |
| SCHUSR (school user master) | SGM580 internals | Not verified for this module (SGM580 internals not re-traced here) |

## 9. Security and Authorization

Two distinct authorisation gates apply:

| Gate | Program | Check | Failure Effect |
|---|---|---|---|
| Module entry | SGM580 (from SRM511CL) | Environment 'SCH', invoking user profile, minimum level 1, program name 'SRM511'; cancel code must be 'OK' | Controller ends; screen never displayed |
| Per-school selection | SGM527 (from SRM511) | User Access Level Control record for the user number and store number, or chain-type sales-team authority via TBLSTX | "You are not authorised to access this school." shown; selection rejected |

Risk notes: the batch job SRM512 runs under job name SRM512 with the job description and
job queue resolved by GETQJ/MENU16 option 8228 -- the batch job itself does not repeat the
authority checks in the staged submission path. The module contains no password handling.

## 10. Error Messages

Quoted verbatim from the staged source (message table of SRM511.RPG, lines 96-101):

| Message | When Shown |
|---|---|
| school number is not valid. | Entered school number not found in the store table (TBLSTR). Note: the source text begins with a lower-case "school". |
| You are not authorised to access this school. | SGM527 did not return 'Y' for the user/school combination. |
| Status code must be Blank or 'A'. | Status flag is neither blank nor 'A'. |
| All Schools | Not an error: display text placed in the school name field when the school number is left blank. |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Selection screen layout unknown | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Field positions, labels, colours and the green-screen title cannot be documented; only the fields the program logic touches are known. | US-002, US-003, US-004, US-005, US-006, US-007, US-008 |
| Batch listing content unknown | SRM512 not staged -- the studio charge listing itself (data, layout, print behaviour) is: Unable to determine from source code. | US-009, US-010 |
| School search internals unknown | SGM526 not staged (placeholder stub) -- what the Cmd 02 search shows and how the school code is chosen is: Unable to determine from source code. | US-004 |
| Status flag semantics | Only the allowed values (blank or 'A') are provable; the business meaning of 'A' is: Unable to determine from source code. | US-008 |
| Screen header failure unhandled | Missing menu control record (key 1) raises an indicator with no handling routine; runtime behaviour: Unable to determine from source code. | US-002 |
| Batch authority gap | The submitted batch job does not repeat the SGM527 per-school check in the staged submission path; the batch job runs under the job profile resolved by GETQJ/MENU16. | US-009 |
| Job queue hidden configuration | The job queue name is overridden by menu option 8228 at submission time; the queue actually used is configuration data outside the source. | US-009, US-010 |

## 12. Considerations for Modernisation

1. Replace the GOTO-based screen loop (START/END tags, indicator-driven error display) with
   an explicit screen-flow model; the error-clearing behaviour (indicator area reset after
   each display cycle) is easy to break in a rewrite.
2. The error and text tables are hard-coded in the program (message records 01-03, text
   record 01); externalising them would allow translation without code changes.
3. The job queue override via menu option 8228 is implicit configuration buried in the
   controller; document or externalise it before migrating the submission path.
4. The batch engine SRM512 must be sourced and documented before this module can be
   considered complete; the current package documents the submission path only.
5. The per-school authority logic lives in SGM527 (a shared utility with its own change
   history, including commented-out region/district/store variants); any authority
   re-engineering should start at SGM527, not at this module.
6. Remove unused controller variables (declared but never referenced) during any rewrite.

## 9. User Stories

# Studio Charge Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This document captures the user stories for the module **Studio Charge Listing**
(module S720, called program SRM511CL / main program SRM511) in plain business language.
Each story is traceable to the staged source (SRM511CL.CLP, SRM511.RPG). Where the staged
source does not prove a behaviour (notably the batch engine SRM512, the school search
program SGM526, and the selection screen layout SRM511FM), the story says so explicitly
instead of guessing.

## Metadata

| Item | Value |
|---|---|
| Module | S720 -- Studio Charge Listing |
| Primary Program | SRM511 (RPG) |
| Controller | SRM511CL (CLP) |
| Menu | Studio Charge Listing (menu number: Unable to determine from source code.) |
| Access Level | School user, SGM580 minimum level 1, program name 'SRM511'; plus per-school authority via SGM527 |
| Source Files | SRM511CL.CLP (75 lines), SRM511.RPG (101 lines), SRM511FM.DSPF (STUB ONLY) |
| Display File | SRM511FM (NOT STAGED -- placeholder stub), record SCRN1; layout: Unable to determine from source code. |
| Called Programs | SGM580, SGM527, DATE10 (Available), DATGET (Available (CTLSRC); local extract is a placeholder stub), SGM526 (Not found), GETQJ, MENU16, MSGJOBQ (Available), SRM512 (Not found) |
| Batch Jobs | SRM512 -- submitted on confirm with school number, JDA user ID and status flag; job queue resolved via GETQJ then MENU16 option 8228; engine NOT STAGED |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry to the module |
| Epic 2: The Selection Screen | US-002, US-003, US-004, US-005 | Choosing a school (or all schools) and the status flag |
| Epic 3: Validation and Authority | US-006, US-007, US-008 | Being blocked when the selection is invalid or unauthorised |
| Epic 4: Submitting the Listing | US-009, US-010 | Confirming and receiving the batch listing |
| Epic 5: Leaving the Module | US-011 | Ending the session without producing anything |

## How to Access This Module

The user selects the menu option "Studio Charge Listing" from the calling menu. The menu
number is not recoverable from the staged sources (the local CSV mirror for this batch
carries no menu-number column). The module then runs the school-user authority check and
displays the selection screen.

| Menu | Option | Called Program |
|---|---|---|
| (menu number: Unable to determine from source code.) | Studio Charge Listing | SRM511CL |

## Epic 1: Access and Security

### US-001 | Be authorised as a school user before the module runs
As a school administration user, I want the system to verify my authority before the module
starts, so that only authorised users can request studio charge listings.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am logged on, when I select the menu option, the controller derives my user
  profile and calls the school-user authority check with environment 'SCH', minimum level 1
  and program name 'SRM511'.
- Given the authority check returns anything other than 'OK', when the controller continues,
  then the selection screen is never displayed and the session ends.
- Given the authority check returns 'OK', when the controller continues, then it starts the
  selection screen and passes my JDA user ID to it.

Business Rules Covered: BR-001, BR-002.

## Epic 2: The Selection Screen

### US-002 | See the selection screen with the school name, date and error area
As a school administration user, I want the selection screen to show the module's screen
header, the current system date and an error message area, so that I know which function I
am in and what date the work applies to.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given the menu control record for the screen header exists, when the screen displays, then
  the header information from the menu control master is available to the screen.
- When the screen displays, the current system date (retrieved via the date utilities, one
  in DMY system format and one with century) is available for display.
- Given a validation failure occurs, when the screen redisplays, then the corresponding error
  message is shown in the error area and the error indicator is raised.
- Note: the staged display file (SRM511FM) is a placeholder stub, so the exact field
  positions, labels, colours and green-screen title are: Unable to determine from source
  code. (green-screen title: Unable to determine from source code.)

Business Rules Covered: BR-003, BR-004.

Notes for Business Owners: the screen header record is fetched with no failure handling; if
the menu control record (key 1) is absent, the runtime behaviour is: Unable to determine
from source code.

### US-003 | Enter a school number and have it validated
As a school administration user, I want to type a school number and have it validated
against the store table, so that I can only list charges for a school the system recognises.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I enter a school number and press a validation key, when the program looks the number
  up in the store table, then a recognised school displays its store name in the school name
  field.
- Given I enter an unrecognised school number, when the program validates, then the message
  "school number is not valid." is shown and I stay on the screen.
- Note: because the display file is not staged, the exact input field and its position are:
  Unable to determine from source code.

Business Rules Covered: BR-007, BR-011.

### US-004 | Search for a school via the authorised school search
As a school administration user, I want to search for a school rather than type its number,
so that I can select from the schools I am authorised to see.

Priority: P1 | Confidence: Low

Acceptance Criteria:
- Given I press the search key (Cmd 02), when the program acts, then it calls the authorised
  school number search (SGM526) with my JDA user ID.
- Given the search returns a school code (not zero), when the program continues, then the
  code is copied into the school number field and the screen redisplays for validation.
- Note: SGM526 is not staged (placeholder stub), so the internals of the search screen are:
  Unable to determine from source code.

Business Rules Covered: BR-006.

### US-005 | Leave the school number blank to list charges for all schools
As a school administration user, I want to leave the school number blank so that I can
request the listing for all schools at once.

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I leave the school number blank (zero), when the program validates, then no
  store-table lookup and no per-school authority check are performed.
- When the school number is blank, the text "All Schools" is displayed in the school name
  field.
- Given I confirm with a blank school number, when the controller submits, then the batch
  job receives the zero/blank school number.

Business Rules Covered: BR-009.

## Epic 3: Validation and Authority

### US-006 | Be blocked when the entered school number is not valid
As a school administration user, I want to be stopped when I enter a school number that does
not exist, so that I cannot request a listing for an invalid school.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I enter an invalid school number and press a validation or confirm key, when the
  program validates, then the message "school number is not valid." is shown and the selection
  is rejected.
- Given the message is shown, when I press a key, then I remain on the selection screen to
  correct the entry.

Business Rules Covered: BR-007, BR-011.

### US-007 | Be blocked when I am not authorised for the selected school
As a school administration user, I want to be stopped when I select a school I am not
authorised to access, so that I cannot view another school's charges.

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I enter a valid school number, when the program checks my per-school authority
  (SGM527), then access is granted only if a User Access Level Control record exists for my
  user number and the store number, or a chain-type sales-team authority applies.
- Given the authority check does not return 'Y', when the program continues, then the message
  "You are not authorised to access this school." is shown and the selection is rejected.

Business Rules Covered: BR-008, BR-011.

### US-008 | Be restricted to blank or 'A' for the status flag
As a school administration user, I want the status flag to accept only blank or 'A', so that
the listing is produced only with a recognised status selection.

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I enter a status flag other than blank or 'A', when the program validates, then the
  message "Status code must be Blank or 'A'." is shown and I remain on the screen.
- Note: the business meaning of the 'A' value is not documented in the staged source:
  Unable to determine from source code.

Business Rules Covered: BR-010.

## Epic 4: Submitting the Listing

### US-009 | Submit the studio charge listing as a batch job
As a school administration user, I want my confirmed selection to be submitted as a batch job,
so that the studio charge listing is produced without tying up my session.

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given I press the confirm key and all validations pass, when the program returns the confirm
  code, then the controller submits batch job SRM512.
- When the controller submits, it resolves the job description and job queue via GETQJ, then
  replaces the job queue name with the value returned by menu option 8228 (MENU16).
- The batch job is submitted with job name SRM512 and the command to call program SRM512 with
  my school number, my JDA user ID and the status flag.
- Note: SRM512 is not staged, so what the listing contains is: Unable to determine from
  source code.

Business Rules Covered: BR-011, BR-012, BR-013.

Notes for Business Owners: the submitted batch job does not repeat the per-school authority
check in the staged submission path; it runs under the job profile resolved by GETQJ/MENU16.

### US-010 | Receive a job queue notification for the submitted job
As a school administration user, I want the job queue to be notified about my submitted job,
so that the output can be tracked and printed.

Priority: P2 | Confidence: Medium

Acceptance Criteria:
- Given the batch job SRM512 has been submitted, when the controller continues, then it calls
  MSGJOBQ with program name 'SRM512' to notify the job queue.
- Note: the notification content and the printer that receives the output are governed by
  SRM512 and the job queue configuration, which are not staged: Unable to determine from
  source code.

Business Rules Covered: BR-012.

## Epic 5: Leaving the Module

### US-011 | Leave the module without producing anything
As a school administration user, I want to leave the module without submitting a listing, so
that I can abandon a selection I no longer need.

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I press the return key (Cmd 01), when the program acts, then it ends with the return
  code and the controller ends without submitting any batch job.
- Given the controller ends, no listing is produced and no data is written.

Business Rules Covered: BR-005.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Selection screen layout unknown | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Field positions, labels, colours and green-screen title cannot be documented. | US-002, US-003, US-004, US-005 |
| Batch listing content unknown | SRM512 not staged -- the listing itself is: Unable to determine from source code. | US-009, US-010 |
| School search internals unknown | SGM526 not staged (placeholder stub) -- the Cmd 02 search behaviour is: Unable to determine from source code. | US-004 |
| Status flag semantics | Only the allowed values (blank or 'A') are provable; the meaning of 'A' is: Unable to determine from source code. | US-008 |
| Batch authority gap | The submitted batch job does not repeat the per-school authority check in the staged submission path. | US-009 |
| Job queue hidden configuration | The job queue name is overridden by menu option 8228 at submission time; the queue used is configuration data outside the source. | US-009, US-010 |

## Considerations for Modernisation

1. Replace the GOTO-based screen loop and indicator-driven error display with an explicit
   navigation and validation model.
2. Externalise the hard-coded error and text tables (messages 01-03, text record 01) to allow
   translation without code changes.
3. Document or externalise the menu option 8228 job queue override before migrating the
   submission path.
4. Source and document the batch engine SRM512 before treating this module as complete.
5. Centralise the per-school authority logic in SGM527 rather than duplicating it.
6. Remove unused controller variables during any rewrite.

## 9A. Embedded ERD (Business View)

# Studio Charge Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio Charge Listing (SRM511CL / SRM511)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MENUCTL, SCHUAL (via SGM527), MKTSLP (via SGM527, not staged), TBLSTX (via SGM527, not staged), SRM511FM (display, not staged)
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
| School Selection Screen | SRM511FM (display file; staged source is a placeholder stub) | Not applicable | The single screen of the module: school number entry, school name display, status flag, error message area. Layout: Unable to determine from source code. |
| Store/School Master | TBLSTR | Store Number | School number validation and school name display (the "school" selection is keyed against the MMS Store Table). Available (MMSRC; staged extract in _SUBPROGRAMS) |
| Menu Control | MENUCTL | Key field not in staged extract | Screen header record fetched at start (constant key 1). Available (CTLSRC; staged extract in _SUBPROGRAMS, 10 lines) |
| User Access Level Control | SCHUAL | User Number + Store Number | First authority source consulted by SGM527 for the per-school check. Available (staged in _SUBPROGRAMS) |
| Sales Team/Staff File | MKTSLP | Not staged | Second authority source consulted by SGM527 (chain-type 'C' scan). Not found |
| School Status Authority Table | TBLSTX | School number (inferred) | Authority flag checked by SGM527 during the chain-authority scan. Not found |
| Batch Listing Request | (parameter handoff to SRM512) | Not applicable | The school number, JDA user ID and status flag passed to the batch job. SRM512 not staged -- downstream use: Unable to determine from source code. |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_SELECTION_SCREEN {
        numeric SCHOOL_NUMBER "input, school/store number"
        char SCHOOL_NAME "displayed from store table or All Schools text"
        char STATUS_FLAG "input, blank or A"
        char ERROR_MESSAGE "displayed on validation failure"
        date SYSTEM_DATE "retrieved via date utilities"
    }
    STORE_SCHOOL_MASTER {
        numeric STORE_NUMBER "key, 3 digits"
        char STORE_NAME "displayed as school name"
        char ADDRESS_FIELDS "address and retail fields in staged extract"
    }
    MENU_CONTROL {
        char SYSTEM_NAME "system name"
        char SCREEN_NAME "screen name"
        char SHORT_NAME "short name"
    }
    USER_ACCESS_LEVEL {
        numeric USER_NUMBER "key part 1, 5 digits"
        numeric STORE_NUMBER "key part 2, 3 digits"
        numeric ACCESS_LEVEL "user access level"
        char DEFAULT_FLAG "default flag"
    }
    SALES_TEAM_STAFF_FILE {
        numeric USER_NUMBER "user scanned by authority check"
        char MARKETING_TYPE "C = chain authority"
    }
    SCHOOL_STATUS_AUTHORITY {
        numeric SCHOOL_NUMBER "school key, inferred"
        char AUTHORISED_FLAG "Y = authorised"
    }
    BATCH_LISTING_REQUEST {
        numeric SCHOOL_NUMBER "zero when All Schools selected"
        numeric USER_ID "JDA user ID from authority check"
        char STATUS_FLAG "blank or A"
    }
    SCHOOL_SELECTION_SCREEN ||--o| STORE_SCHOOL_MASTER : "validates school number against"
    MENU_CONTROL ||--|| SCHOOL_SELECTION_SCREEN : "supplies screen header to"
    SCHOOL_SELECTION_SCREEN }o--|| USER_ACCESS_LEVEL : "per-school authority check queries"
    USER_ACCESS_LEVEL }o--|| STORE_SCHOOL_MASTER : "grants access level for school"
    SALES_TEAM_STAFF_FILE }o--o{ SCHOOL_STATUS_AUTHORITY : "chain-authority scan joins"
    SCHOOL_STATUS_AUTHORITY }o--|| STORE_SCHOOL_MASTER : "flags authority per school"
    SCHOOL_SELECTION_SCREEN ||--|| BATCH_LISTING_REQUEST : "hands selection to batch job"
```

## 3. Entity Definitions

### 3.1 School Selection Screen (SRM511FM display file -- NOT STAGED)

The staged SRM511FM.DSPF is a placeholder stub (243 bytes), so the record layout, field
positions, labels and colours are: Unable to determine from source code. The fields below
are inferred from how the staged program uses them (parameter declarations and calculation
operations only).

| Field | Type | Business meaning |
|---|---|---|
| School Number (XTDSTR) | Numeric, entered by user | School/store number to list charges for; blank means All Schools |
| School Name (XTDSTT) | Char 30, output | Store name copied from the store table on a successful lookup, or the text "All Schools" when the number is blank |
| Status Flag (XSTSF) | Char 1, input | Status selection; only blank or 'A' accepted |
| Error Message (ERROR) | Char, output | Error text copied from the program's message table on validation failure |
| Command Key (XCMDKY) | Char 2, input/output | Carries the key pressed (return 'KA' or confirm 'KG') between screen and controller |
| User Number (INNUMB / USRID) | Char 50 | The JDA user ID returned by the authority check at module entry; passed to the authority check |
| System Date (QDATE, SYSDAT) | Date fields | Current system date retrieved via the date utilities (DMY system format; with century) |

Record format name as staged in the program listing: SCRN1 (the EXFMT operation names it).

### 3.2 Store/School Master (TBLSTR)

Staged extract (TBLSTR.pf, BIBASSRC/MMSRC; "MMS Store Table", UNIQUE). The extract carries
address, commission, service-centre and retail fields; only the fields used by this module
are listed.

| Field | Type | Business meaning |
|---|---|---|
| Store Number (STRNUM, key) | Numeric 3, zoned | The school/store number; the key the screen validation chains on |
| Store Name (STRNAM) | Char 30 | Displayed as the school name after a successful lookup |
| Address and retail fields (STADD1..3, STZIP, etc.) | Various | Not used by this module; full layout in the staged extract |

### 3.3 Menu Control (MENUCTL)

Staged extract (MENUCTL.pf, BIBASSRC/CTLSRC, 10 lines; key field not in the extract).

| Field | Type | Business meaning |
|---|---|---|
| System Name (CTLNAM) | Char 40 | System name |
| Centered System Name (CTLCTR) | Char 40 | System name centered |
| Short Name (CTLSHT) | Char 10 | Short name |
| Screen Name (CTLSCR) | Char 78 | Screen name; the module chains the record with constant key 1 (screen header record) |
| Fast-Path User 01..05 (CTLUS1..CTLUS5) | Char 10 each | Fast-path user slots |

### 3.4 User Access Level Control (SCHUAL)

Staged definition (SCHUAL.pf + logical views SCHUALL1.lf, SCHUALL2.lf in _SUBPROGRAMS;
"User Access Level Control", UNIQUE).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM, key part 1) | Numeric 5 | The JDA user ID whose access is being checked |
| Store Number (STRNUM, key part 2) | Numeric 3 | The school/store the access applies to |
| User Access Level (SCHALN) | Numeric 1 | The access level granted |
| Default Flag (SCHDFS) | Char 1 | Default flag (SCHUALL1 orders by it descending) |

SGM527 chains SCHUAL on User Number + Store Number; a hit means the user is authorised for
that school (authority flag 'Y' returned to the screen program).

### 3.5 Sales Team/Staff File (MKTSLP) -- NOT STAGED

Not found in staging. Fields inferred from the staged SGM527 source only:

| Field | Type | Business meaning |
|---|---|---|
| User Number (scan start key) | Numeric | The JDA user ID; SGM527 positions on it and reads forward |
| Marketing Type (MKSTYP) | Char 1 | 'C' = chain authority record (the only type SGM527 acts on; region/district/store variants are commented out) |
| Other fields | Unknown | Unable to determine from source code. |

### 3.6 School Status Authority Table (TBLSTX) -- NOT STAGED

Not found in staging. Fields inferred from the staged SGM527 source only:

| Field | Type | Business meaning |
|---|---|---|
| School Number (chain key) | Numeric | Chained on the selected school number |
| Authorised Flag (STBSCI) | Char 1 | 'Y' = school authorisation flag set; only 'Y' grants access in the scan |
| Other fields | Unknown | Unable to determine from source code. |

### 3.7 Batch Listing Request (parameter handoff to SRM512) -- SRM512 NOT STAGED

Not a file: the three parameters the controller passes to batch program SRM512 when it
submits the job.

| Field | Type | Business meaning |
|---|---|---|
| School Number (ZTDSTR) | Numeric 3 (controller char 3) | The selected school number; zero/blank when All Schools was selected |
| JDA User ID (ZUSRID) | Char 5 (controller) | The user ID returned by the entry authority check (SGM580) |
| Status Flag (XSTSF) | Char 1 | Blank or 'A' |

What SRM512 does with these parameters (files read, sort order, print layout): Unable to
determine from source code.

## 4. Relationship Descriptions

- School Selection Screen to Store/School Master (lookup): the entered school number is
  chained against the store table; not-found blocks the selection with "school number is not
  valid."; found supplies the displayed store name.
- Menu Control to School Selection Screen (1:1): the screen header record (constant key 1)
  is fetched at start; the display mapping of its fields is: Unable to determine from source
  code (display file not staged).
- School Selection Screen to User Access Level Control (authority query): for a non-blank
  school number, the per-school check queries the access-level control keyed on the user's
  JDA user ID and the store number; a hit grants access.
- User Access Level Control to Store/School Master (many-to-one): each access-level record
  references one store number; the store table remains the master the record points at.
- Sales Team/Staff File to School Status Authority Table (chain-authority scan): when no
  access-level record exists, SGM527 scans the sales team/staff file for chain-type ('C')
  records of the user and, for each, checks the school status authority table for the
  selected school; an authorised flag ('Y') grants access.
- School Status Authority Table to Store/School Master (many-to-one): the authority flag is
  stored per school number.
- School Selection Screen to Batch Listing Request (handoff): on confirm, the selected school
  number, the user's JDA user ID and the status flag are handed to the controller, which
  submits them to batch job SRM512. Downstream use: Unable to determine from source code.

## 5. Key Design Notes

1. The module is a selection-and-submission shell: the data model covers only the selection
   gates. The studio charge listing itself is produced by SRM512 (not staged).
2. "School" and "store" are the same entity in this family: the school number is keyed
   against the MMS Store Table (TBLSTR) and the User Access Level Control (SCHUAL).
3. Authorisation is two-tier: module entry (SGM580, school environment) and per-school
   (SGM527, via SCHUAL or the chain-authority scan). A blank school number bypasses the
   second tier entirely (All Schools).
4. The batch handoff is a fixed three-parameter record with job name SRM512; the job queue
   is configuration data (menu option 8228), not source.
5. The staged SRM511.RPG listing contains only H, F, E and C specifications -- no I-spec or
   D-spec field definitions -- so field lengths and types beyond the parameter declarations
   and opcode usage are inferred: Unable to determine from source code.

## 6. Known Gaps and Migration Notes

| Gap | Detail |
|---|---|
| SRM511FM not staged | SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Screen entity is inferred from program usage only |
| SRM512 not staged | Batch listing entity: files read, layout, print behaviour all Unknown |
| SGM526 not staged | School search program (Cmd 02) is a placeholder stub; search behaviour: Unable to determine from source code. |
| MKTSLP not found | Sales team/staff file structure inferred from SGM527 usage only |
| TBLSTX not found | School status authority table structure inferred from SGM527 usage only |
| MENUCTL extract partial | 10-line extract; key field not visible; the module chains it with constant key 1 |
| No field definitions in staged RPG listing | SRM511.RPG staging omits I-spec/D-spec sections; field types inferred from PARM declarations and opcodes |
| SCHUALL2 key order | SCHUALL2 orders STRNUM before SCHNUM (SCHUALL1 orders SCHNUM, SCHDFS desc, STRNUM); neither view is used by the SRM511 call path |

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged source (batch 12, module S720) |

## 10. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| School user authority (controller gate) | SGM580 cancel code must be 'OK' (environment 'SCH', minimum level 1, program name 'SRM511') | Controller ends; the selection screen never starts |
| Menu control header record | MENUCTL record for constant key 1 must exist | Indicator 99 raised; no handling routine in staged source -- runtime behaviour: Unable to determine from source code. |
| School number | Must exist in the store table (TBLSTR) when entered | Message "school number is not valid." (ERR,1) shown; indicator 21 raised; back to selection screen |
| School authority | SGM527 must return 'Y' for the user/school combination | Message "You are not authorised to access this school." (ERR,2) shown; indicator 21 raised; back to selection screen |
| Status flag | Must be blank or 'A' | Message "Status code must be Blank or 'A'." (ERR,3) shown; indicator 22 raised; back to selection screen |

All validation failures return to the selection screen without ending the program; the error
indicators (positions 21-23) are cleared after each display (MOVEA '000' *IN,21) and the
error field is blanked, so every redisplay starts from a clean state.

## 11. Business Objects

| Business Object | Where Held | Notes |
|---|---|---|
| School (store number, store name) | TBLSTR (Available, MMSRC; staged extract in _SUBPROGRAMS) | Subject of the listing request; keyed on store number |
| Status flag | Screen input XSTSF | Blank or 'A' only; business meaning of 'A': Unable to determine from source code. |
| All Schools marker | TXT table record 01 (program table) | Display text placed in the school name field when the school number is blank |
| JDA user ID | SGM580 output (USRSCH, 50) -> controller &INNBR -> screen INNUMB/USRID -> SGM527 and SRM512 | Identifies the requesting user throughout; flows through narrow numeric-typed controller variables (see 23.2) |
| Menu control header record | MENUCTL (constant key 1) | Screen header for the module |
| Error messages | ERR table (entries 01-03) | The three validation messages, verbatim in section 17 |
| Batch listing request | Parameters handed to SRM512: school number (&ZTDSTR), JDA user ID (&ZUSRID), status flag (&XSTSF) | SRM512 not staged -- downstream use: Unable to determine from source code. |
| Job queue configuration | MENU16 option 8228 | Job queue name override at submission time; configuration data outside the source |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open Mode (as staged) | Role |
|---|---|---|
| SRM511FMCF (staged source SRM511FM.DSPF -- STUB) | WORKSTN, external | The only presentation file of the module (record SCRN1). Layout: Unable to determine from source code. |
| MENUCTL | DISK, external, UC | Read (chained) once at start on constant key 1: screen header record |
| TBLSTR | DISK, external, keyed | Read (chained) on the validation path: school number lookup, store name display |
| SCHUAL | DISK, keyed (via SGM527) | Read: per-school access authority -- first authority source (user number + store number) |
| MKTSLP | DISK, keyed (via SGM527) -- not staged | Read: chain-type ('C') authority scan -- second authority source |
| TBLSTX | DISK, keyed (via SGM527) -- not staged | Read: school authority flag ('Y' = authorised) |

No staged file in this module is updated by the staged code; all file usage is chain (read).

### 12.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`
> Full ERD document: see embedded section 9A.

```mermaid
erDiagram
    SCHOOL_SELECTION_SCREEN {
        numeric SCHOOL_NUMBER "input, school/store number, blank means All Schools"
        char SCHOOL_NAME "displayed from store table or All Schools text"
        char STATUS_FLAG "input, blank or A"
        char ERROR_MESSAGE "displayed on validation failure"
        date SYSTEM_DATE "via date utilities"
    }
    STORE_SCHOOL_MASTER {
        numeric STORE_NUMBER "key, 3 digits"
        char STORE_NAME "displayed as school name"
    }
    MENU_CONTROL {
        char SYSTEM_NAME "system name"
        char SCREEN_NAME "screen name"
    }
    USER_ACCESS_LEVEL {
        numeric USER_NUMBER "key part 1, 5 digits"
        numeric STORE_NUMBER "key part 2, 3 digits"
        numeric ACCESS_LEVEL "user access level"
    }
    SALES_TEAM_STAFF_FILE {
        numeric USER_NUMBER "scan start key"
        char MARKETING_TYPE "C = chain authority"
    }
    SCHOOL_STATUS_AUTHORITY {
        numeric SCHOOL_NUMBER "chain key"
        char AUTHORISED_FLAG "Y = authorised"
    }
    SCHOOL_SELECTION_SCREEN ||--o| STORE_SCHOOL_MASTER : "validates school number against"
    MENU_CONTROL ||--|| SCHOOL_SELECTION_SCREEN : "supplies screen header to"
    SCHOOL_SELECTION_SCREEN }o--|| USER_ACCESS_LEVEL : "authority check queries"
    USER_ACCESS_LEVEL }o--|| STORE_SCHOOL_MASTER : "grants access per school"
    SALES_TEAM_STAFF_FILE }o--o{ SCHOOL_STATUS_AUTHORITY : "chain-authority scan joins"
    SCHOOL_STATUS_AUTHORITY }o--|| STORE_SCHOOL_MASTER : "flags authority per school"
```

## 13. Data Flow

1. Controller: returning user profile --(RTVUSRPRF)--> user variable --(parameter)-->
   SGM580; SGM580 returns the JDA user ID, user level, cancel code, string number and
   special level; the cancel code must be 'OK'.
2. Controller -> SRM511: blank command key, school number, status flag, JDA user ID.
3. SRM511 initialization: user ID --> user-number field (USRID); MENUCTL chain (constant
   key 1) --> screen header record; DATGET --> QDATE (DMY system format); DATE10 --> SYSDAT
   (with century).
4. Selection screen: user --> school number and status flag; school number --> TBLSTR chain
   --> store name to the school name display; user ID + school number --> SGM527 --> 'Y' /
   not-'Y' decision; error text (ERR,1-3) --> error field; indicators 21/22 --> highlight
   state; SGM526 --> school code --> school number field (Cmd 02).
5. Confirm hand-off: command key 'KG', school number and status flag --> controller; school
   number --> &ZTDSTR, JDA user ID --> &ZUSRID; GETQJ --> job description and job queue;
   MENU16 option 8228 --> job queue alias override; SBMJOB --> SRM512 with &ZTDSTR, &ZUSRID,
   &XSTSF; MSGJOBQ 'SRM512'.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Selection screen (display file SRM511FMCF)

SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Field positions,
labels, colours and the green-screen title cannot be documented. The fields the staged
program touches (inferred from parameter declarations and calculation operations only):

| Business Field | Source Name | Type | I/O | Notes |
|---|---|---|---|---|
| Command key | XCMDKY | Char 2 | I/O | Initialised to two blanks by the controller; set to 'KA' (return) or 'KG' (confirm) by the program |
| School number | XTDSTR | Numeric (declared 30 in the PARM list) | I/O | Entered by user or set by the SGM526 search; blank = All Schools |
| School name | XTDSTT | Char 30 | O | Store name from TBLSTR, or the text "All Schools" |
| Status flag | XSTSF | Char 1 | I/O | Blank or 'A' only |
| Error message | ERROR | 60-character message field | O | Receives ERR,1 / ERR,2 / ERR,3 on validation failure |
| User number | INNUMB / USRID | Char 50 | I | JDA user ID from SGM580 via the controller |
| System date | QDATE, SYSDAT | Date fields | O | DATGET (DMY system format), DATE10 (with century); on-screen position: Unable to determine from source code. |

Error indicators: 21 (school validation / authority failure), 22 (status flag failure), 23
(cleared each cycle; never set in the staged code). Positions 21-23 are cleared after every
EXFMT (MOVEA '000' *IN,21) and ERROR is blanked, so every redisplay starts clean.

School search screen (SGM526 / SGM526FM): not staged -- Unable to determine from source
code.

## 15. Reports

No printer file is staged for this module. The studio charge listing itself is produced by
batch job SRM512 (program SRM512, not staged): listing content, sort order, print layout and
output device are: Unable to determine from source code. The staged module only submits the
job (SBMJOB, job name SRM512) and notifies the job queue (MSGJOBQ 'SRM512').

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Parameters (as staged) | Purpose | Availability |
|---|---|---|---|---|
| SRM511CL | SGM580 | 'SCH', user, min level 1, JDA user ID (out, 50), user level (out), 'SRM511', cancel code (inout), string number (inout), special level (inout) | School user authority check | Available (staged in _SUBPROGRAMS; SCSRC) |
| SRM511CL | SRM511 | command key (2), school number (30), status flag (1), JDA user ID (50) | Start selection screen | Available (staged) |
| SRM511CL | GETQJ | queue (10), job description (10), job queue (10), program name (10, passed uninitialised) | Resolve job description and job queue | Available (CTLSRC) |
| SRM511CL | MENU16 | option 8228, description, status, value, edit code, job queue alias (out) | Job queue name override | Available (CTLSRC) |
| SRM511CL | MSGJOBQ | 'SRM512' | Job queue notification | Available (CTLSRC) |
| SRM511CL (SBMJOB) | SRM512 | school number, JDA user ID, status flag | Studio charge listing batch engine (job SRM512) | Not found |
| SRM511 | DATGET | QDATE (60) | System date, DMY system format | Available (CTLSRC) per shared standard; staged local extract is a placeholder stub -- internals: Unable to determine from source code. |
| SRM511 | DATE10 | PARM as staged (zero literal and SYSDAT) | System date with century | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| SRM511 | SGM526 | user ID (50), school code (30, out) | Authorised school search (Cmd 02) | Not found (staged entry is a placeholder stub) |
| SRM511 | SGM527 | user ID (50), school number (30), authority flag (1, out) | Per-school access authority check | Available (staged in _SUBPROGRAMS) |

### 16.2 Display Files

| Display File | Record Formats Staged | Notes |
|---|---|---|
| SRM511FMCF (staged source SRM511FM.DSPF) | None (staged file is a placeholder stub) | Record SCRN1 is referenced by the program (EXFMT); layout: Unable to determine from source code. |
| SGM526FM (school search screen, via SGM526) | None (staged file is a placeholder stub) | Not found |

## 17. Error Handling

- User-facing validation errors use the program's ERR table (60-character message field):
  01 "school number is not valid." (school not found in TBLSTR), 02 "You are not authorised
  to access this school." (SGM527 did not return 'Y'), 03 "Status code must be Blank or
  'A'." (status flag out of domain). All three are used by the staged logic.
- Every validation failure raises an error indicator (21 for school/authority failures, 22
  for the status failure) so the screen can highlight on redisplay; indicators 21-23 and the
  error field are cleared after every display cycle.
- The MENUCTL chain failure raises indicator 99, but the staged source defines no 99
  handling routine; the runtime outcome in that case is: Unable to determine from source
  code.
- The TBLSTR chain is tested via indicator 97 (not-found branch); SGM527's result flag is
  tested directly ('Y' vs anything else). No separate error routines exist for either.
- The staged controller performs no error checking on the GETQJ, MENU16, SBMJOB or MSGJOBQ
  results; if job queue resolution fails, the staged code proceeds with whatever values
  resulted. No message-sending or logging is performed by the staged controller.
- A failed authority check (cancel code not 'OK') ends the controller silently; any
  user-facing message would come from SGM580 itself.

## 18. Security

- Two authorisation gates: (1) module entry -- SGM580 school-user check in the controller
  (environment 'SCH', invoking user from the returning user profile, minimum level 1,
  program name 'SRM511' -- the controller's own name, no mismatch quirk); cancel code must
  be 'OK'. (2) per-school selection -- SGM527 in the screen program for any non-blank school
  number (SCHUAL user/store record, or chain-type authority via MKTSLP/TBLSTX).
- A blank school number ("All Schools") bypasses the per-school gate entirely; the batch job
  is then submitted with the zero/blank school number.
- The batch job SRM512 runs under the job profile resolved by GETQJ/MENU16 option 8228; the
  staged submission path does not repeat the authority checks.
- If SRM511 were invoked without the controller, no SGM580 check would apply; access would
  then rely on the calling menu and IBM i object authority.
- No passwords, no hard-coded credentials, no sensitive data storage in the staged source.

## 19. Program Call Hierarchy

> **Figure 3 -- Program Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu option] --> CLP[SRM511CL controller]
    CLP --> SGM580[SGM580 school user check]
    CLP --> RPG[SRM511 selection screen]
    CLP --> GETQJ[GETQJ job queue resolution]
    CLP --> MENU16[MENU16 option 8228 job queue override]
    CLP --> MSGJOBQ[MSGJOBQ job queue notification]
    CLP --> SRM512[SRM512 batch listing engine - not staged, via SBMJOB]
    RPG --> DATGET[DATGET system date DMY]
    RPG --> DATE10[DATE10 system date with century]
    RPG --> SGM526[SGM526 school search - not staged]
    RPG --> SGM527[SGM527 per-school authority check]
```

| Level | Program | Called By | Calls |
|---|---|---|---|
| 0 | Calling menu | -- | SRM511CL |
| 1 | SRM511CL | menu | SGM580, SRM511, GETQJ, MENU16, MSGJOBQ; SBMJOB -> SRM512 |
| 2 | SGM580 | SRM511CL | (utility; own source staged in _SUBPROGRAMS) |
| 2 | SRM511 | SRM511CL | DATGET, DATE10, SGM526, SGM527 |
| 3 | DATGET / DATE10 | SRM511 | Shared utilities (CTLSRC) |
| 3 | SGM526 | SRM511 | Not found |
| 3 | SGM527 | SRM511 | SCHUAL, MKTSLP, TBLSTX |
| 3 | SRM512 | SBMJOB from SRM511CL | Not found |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency Diagram**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SRM511CL controller] --> SGM580[SGM580 school user check]
    CLP --> RPG[SRM511 selection screen]
    CLP --> GETQJ[GETQJ job queue resolution]
    CLP --> MENU16[MENU16 option 8228]
    CLP --> MSGJOBQ[MSGJOBQ notification]
    CLP --> SRM512[SRM512 batch engine - not staged, via SBMJOB]
    RPG --> DSPF[SRM511FMCF display file - staged source SRM511FM stub]
    RPG --> MENUCTL[MENUCTL menu control]
    RPG --> TBLSTR[TBLSTR store table]
    RPG --> DATGET[DATGET date utility]
    RPG --> DATE10[DATE10 date utility]
    RPG --> SGM526[SGM526 school search - not staged]
    RPG --> SGM527[SGM527 authority check]
    SGM527 --> SCHUAL[SCHUAL user access level control]
    SGM527 --> MKTSLP[MKTSLP sales team staff file - not staged]
    SGM527 --> TBLSTX[TBLSTX school status authority - not staged]
```

## 21. Logical Architecture

- Presentation: SCRN1 selection screen (single screen; layout unknown -- the staged display
  source is a placeholder stub). The school search sub-screen (SGM526/SGM526FM) is not
  staged.
- Control: a single GOTO-driven screen loop in SRM511 (START / END tags); command-key
  routing decides exit, search, validation or re-display. The controller is a linear
  gate-then-submit script.
- Domain rules: school existence (TBLSTR), per-school authority (SGM527), status flag domain
  (blank / 'A'); blank school number means "All Schools" and bypasses the per-school gates.
- Data: read-only chaining against the store table and menu control; no writes in the staged
  code. Authority data is read through SGM527.
- Batch: the confirm hand-off is a three-parameter submission (school number, JDA user ID,
  status flag); job name SRM512; job queue resolved via GETQJ and overridden by MENU16
  option 8228.
- Cross-cutting: two-tier authority (SGM580 at entry, SGM527 per school).

## 22. Diagram Index

| Figure | Title | Mermaid Source | Rendered File |
|---|---|---|---|
| Figure 1 | Process Flow | Section 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency Diagram | Section 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Program Call Hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | Entity Relationship Diagram | Section 12.2 (also embedded section 9A) | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Low for the staged portion: a 101-line fixed-format listing with one screen loop, eleven
decisions (section 6) and four program calls; the controller is a 75-line linear script with
one batch submission. Complexity is dominated by the GOTO-based loop structure and the
indicator-driven error display.

### 23.2 Notable Patterns

- Copy/paste family pattern: SRM511 shares the controller gate-and-submit skeleton with its
  sibling print-listing modules (same SGM580 call shape; same GETQJ / MENU16 option 8228 /
  SBMJOB / MSGJOBQ submission path).
- Z-ADD used as a move: Z-ADD INNUMB USRID (L21) copies the 50-character JDA user ID
  parameter into the user-number field, and Z-ADD INCODA XTDSTR (L52) copies the searched
  school code -- numeric opcodes used as character moves; behaviour as staged.
- Narrow controller variables: &INNBR is declared numeric (5) but receives the SGM580
  output JDA user ID (50 characters in the SGM580 interface), and &ZUSRID is character 5.
  The JDA user ID therefore flows through narrow numeric-typed variables; behaviour as
  staged.
- Controller post-screen gate tests for the return code ('KA') rather than the confirm code
  ('KG'); because the screen program can only return 'KA' or 'KG', the behaviour is
  equivalent.
- Mislabelled trailing comment: the KB (Cmd 02 search) DO line (L47) carries the comment
  "CMD 03"; the block implements Cmd 02.
- Error indicator 23 is cleared after every display cycle but is never set anywhere in the
  staged code.
- Unused declarations: controller &FLAG, &INCNTR, &NAME, &CMD, &ZTDNUM; MENU16 outputs
  &CTLQDS, &CTLQST, &CTLQNV, &CTLQED are never used after the call; &PGMNAM is passed to
  GETQJ without initialisation.
- Display file object name SRM511FMCF (F-spec) versus staged DDS name SRM511FM -- the
  family naming pattern for display file references.
- MENUCTL is chained on the constant key value 1 (not on a menu-item parameter): the screen
  header record for this module is hard-coded.
- PRGNM='SRM511' is the controller's own program name (no mismatch quirk, in contrast to
  other CLPs in the system family that pass a different program name).

### 23.3 Missing Documentation

- SRM512 (batch listing engine) is not staged: listing content, sort order, print layout and
  output device are: Unable to determine from source code.
- SGM526 and SGM526FM are not staged (placeholder stubs): the Cmd 02 school search screen
  and its behaviour are: Unable to determine from source code.
- SRM511FM.DSPF not staged (stub) -- Unable to determine from source code. Screen layout,
  field positions, labels, colours and green-screen title cannot be documented; only the
  fields the program logic touches are known.
- The DATGET local extract is a placeholder stub; the utility is Available (CTLSRC) per the
  shared standard, but its internals are: Unable to determine from source code.
- GETQJ, MENU16 and MSGJOBQ are Available (CTLSRC) but their internals are not staged.
- MKTSLP and TBLSTX are not found; their structures are inferred from SGM527 usage only.
- The local CSV mirror for this batch carries no menu-number column, so the exact calling
  menu/option number cannot be quoted: Unable to determine from source code.
- The staged RPG listing contains no I-spec or D-spec sections; field types and lengths
  beyond the parameter declarations and opcode usage are inferred.

### 23.4 Commented-out / removed code

- Column-7 ground truth for the staged SRM511.RPG: 101 lines, 8 lines with column 7 '*'
  (all section-header/separator lines: 1, 7, 11, 14, 26, 58, 82, 95), 1 line with column 7
  '-' (line 40).
- Line 40 is `    C*---- Cmd 01 = Return` -- misaligned one column to the left (C at column
  5, '*' at column 6, '-' at column 7). Per the column-7 rule it is a comment; its content
  is a help label, not disabled code. The sibling label at line 46 (`C*  CMD 02 = Search
  School`) carries the same one-column-left shift but its column 7 is a space, so it does
  not count under the strict column-7 rule.
- No hard-commented-out code in the staged listing.
- SGM527 (the authority utility called by this module) contains commented-out region /
  district / store authority variants (added 01/06/2018, removed 18/09/2018 per its header
  notes); they do not affect the SRM511 call path, which uses the SCHUAL chain and the
  chain-type ('C') MKTSLP/TBLSTX scan only.
- Staging/encoding artifacts in the staged listing: spec-type characters appear in column 6
  with the field name immediately following (F-specs L8-10); the trailing E-spec message
  table lines (L96-101) sit at the end of the listing with misplaced or missing leading spec
  characters; the PARM lines of the SGM527 call carry extra tokens (OUTNMA, OUTNMB) and the
  DATE10 call carries a zero-literal token that do not match the callee PLIST names --
  staging notation quirks. The positional mapping follows the callee PLISTs (SGM527:
  USRID -> INNUMA, XTDSTR -> INNUMB, OUTCDA -> OUTCDA). No behaviour was inferred from any
  artifact.
- The RPG header "Modified On:" field (L6) is blank: no recorded modifications.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability |
|---|---|---|
| SRM511FMCF (staged source SRM511FM.DSPF) | Display file | Not found (staged file is a placeholder stub) |
| MENUCTL | Physical file (menu control master) | Available (CTLSRC; staged extract in _SUBPROGRAMS; key field not in extract) |
| TBLSTR | Physical file (store/school master) | Available (MMSRC; staged extract in _SUBPROGRAMS) |
| SCHUAL | Physical file (user access level control) | Available (staged in _SUBPROGRAMS) |
| SCHUALL1 / SCHUALL2 | Logical views over SCHUAL | Available (staged in _SUBPROGRAMS); not referenced by SRM511 or SGM527 |
| MKTSLP | Physical file (sales team/staff file) | Not found |
| TBLSTX | Physical file (school status authority table) | Not found |

### A.2 Programs

| Program | Availability |
|---|---|
| SRM511CL | Available (staged in this module folder) |
| SRM511 | Available (staged in this module folder) |
| SGM580 | Available (staged in _SUBPROGRAMS; SCSRC) |
| SGM527 | Available (staged in _SUBPROGRAMS; SCSRC) |
| DATE10 | Available (CTLSRC; staged extract in _SUBPROGRAMS) |
| DATGET | Available (CTLSRC) per shared standard; staged local extract is a placeholder stub |
| SGM526 | Not found (staged entry is a placeholder stub) |
| GETQJ | Available (CTLSRC) |
| MENU16 | Available (CTLSRC) |
| MSGJOBQ | Available (CTLSRC) |
| SRM512 | Not found |

### A.3 Display Files

| Display File | Availability |
|---|---|
| SRM511FMCF (referenced by F-spec; staged source SRM511FM.DSPF) | Not found (staged file is a placeholder stub) |
| SGM526FM (school search screen, via SGM526) | Not found (staged entry is a placeholder stub) |

### A.4 Printer Files

None staged for this module. The listing printing is performed by SRM512 (not staged):
Unable to determine from source code.

### A.5 Summary

Staged and confirmed: SRM511CL, SRM511, SGM580, SGM527, DATE10, MENUCTL, TBLSTR, SCHUAL.
Not found: SRM512, SGM526 (placeholder stub), SGM526FM (placeholder stub), SRM511FM
(placeholder stub), DATGET local extract (placeholder stub), MKTSLP, TBLSTX.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SRM511CL.clp | 75 | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/SRM511CL.clp |
| SRM511.rpg | 101 | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/SRM511.rpg |
| SRM511FM.dspf | STUB (5 lines, 243 bytes) | 01_SOURCE_FILE/SRM511_Studio_Charge_Listing/SRM511FM.dspf |

Full text is in the staged source folder; no source text is reproduced in this document.

## Appendix C: Prompt Version History

| Version | Standard | Note |
|---|---|---|
| 2.0 | Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md) | Generated under S601_S765_DOC_BUILD_INSTRUCTIONS.md (batch 12, module S720) and the shared S401_S450 standard, sections 1-8 |

## Appendix D: Program Call Matrix

### D.1 SRM511CL (controller)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| SGM580 | School user authority check ('SCH', minimum level 1, program name 'SRM511') | _SUBPROGRAMS (SCSRC) |
| SRM511 | Selection screen (command key, school number, status flag, JDA user ID) | This module folder |
| GETQJ | Job description / job queue resolution | CTLSRC (not staged locally) |
| MENU16 | Option 8228 -- job queue name override | CTLSRC (not staged locally) |
| MSGJOBQ | Job queue notification for SRM512 | CTLSRC (not staged locally) |
| SRM512 | Batch listing engine, via SBMJOB (job name SRM512) | Not found |

### D.2 SRM511 (main program)

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DATGET | System date, DMY system format | Available (CTLSRC); local extract is a placeholder stub |
| DATE10 | System date with century | _SUBPROGRAMS (CTLSRC) |
| SGM526 | Authorised school search (Cmd 02) | Not found (placeholder stub) |
| SGM527 | Per-school access authority check | _SUBPROGRAMS (SCSRC) |