# SPM729 -- School RAS to AP Creation
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | To be rendered separately | Section 5 of this document |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | To be rendered separately | Section 20 of this document |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | To be rendered separately | Section 19 of this document |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | To be rendered separately | Section 12.5 of this document and section 9A (Embedded ERD) |

No images are generated for this build; the mermaid source blocks below are the
authoritative diagram sources.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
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

School RAS to AP Creation (module S714) is an interactive two-screen transaction
program for raising Accounts Payable (A/P) payables that originate from school RAS
activity. The entry CLP (SPM729CL) creates a private work member of the School
Transaction file (WRKSCH) for the session; the RPG program (SPM729) then lets the user
either review an existing AFD-created payable (source type 54) or create a new one.

Creating a payable writes, in one step: a Refund Payable Header record (SPMRPH) with
status V, a single Refund Payable Detail item (SPMRPD) of type C carrying the adjustment
amount, and one School Transaction row (WRKSCH work member) of transaction type 52
described "AP # " plus the new batch number. After the transaction row write succeeds
the header status is finalized to A; on write failure error 11 is shown and the header
stays at V.

On exit with a saved payable (exit key KG) the entry CLP resolves the transaction job
queue through menu option 9325 (program MENU16 over the OPTIONS table; the CLP comment
names the queue STRJOBQ) and submits batch job SPM522JQ with the work member. SPM522JQ
overrides WRKSCH to the member, calls SPM522 (comments: create SCHAUD and SPMAUD files /
create school audit records) and submits SCH509JQ (comment: create income analysis to
SCHDET) with a clear-file flag of N. SPM522 and SCH509JQ are not staged; their internals
are "Unable to determine from source code." On a normal exit without saving (exit key
KA) the work member's contents are deleted (ZAPMBR).

Notable characteristics: no application-level authentication exists in the entry CLP (no
SGM580, no GETUSR -- a family-outlier pattern like S682/S683 of batch 9); school-level
access is enforced by the SGM527 authority check (active since the 100212 change of
10 Feb 2012, replacing the commented-out SCHUAL check); and after a save the CLP loops
back to its start, placing the user immediately into a fresh session.

## 2. Program Overview

| Component | Member | Lines | Role |
|---|---|---|---|
| Entry CLP | SPM729CL.CLP | 51 | Work member lifecycle, program call, exit-key handling, batch submission |
| Interactive RPG | SPM729.RPG | 490 | Two-screen transaction logic (OPM RPG, fixed format) |
| Display file | SPM729FM.DSPF | 145 | Formats SCRN1 (batch entry) and SCRN2 (payable detail) |

Change history recorded in the source header: created 09/06/2003 by Tay Lai Hoon Janice
(Janice Tay), Yamaha Req "School RAS to AP"; change marker 100212 (read as 10 Feb 2012
in day/month/year order) "Include check for sales team/staff file for user access
stores" -- the SGM527 school authority check; change marker 10022 (exact date unable to
determine from source code) marks the commented-out SCHUAL access chain and the active
SGM527 block.

Column-7 ground truth for SPM729.RPG: 490 lines; 81 lines are comments (column 7 =
'*'); 0 lines carry column 7 = '-' (no commented-out code). Change markers in columns
1-6 with a blank column 7 are ACTIVE code (for example the SGM527 authority block at
lines 355-364).

## 3. Functional Specification

### 3.1 Entry control sequence (SPM729CL)

1. START: obtain a unique work member name (CALL MBRGET, parameter MBR1).
2. Add the member to WRKSCH (CALL ADDMBR with 'WRKSCH' and the member name).
3. Override WRKSCH so file access resolves to the member (OVRDBF FILE(WRKSCH)
   MBR(MBR1)).
4. Call the interactive program (CALL SPM729 PARM(KEY1)); KEY1 returns "KA" or "KG".
5. Remove all overrides (DLTOVR FILE(*ALL)).
6. If KEY1 = "KA": delete the member contents (CALL ZAPMBR 'WRKSCH' MBR1) and go to
   ENDALL (end of program).
7. If KEY1 = "KG": set option number 9325, call MENU16 to resolve the job queue into
   the alpha-value result, move it to the run-queue variable, and submit
   SBMJOB CMD(CALL PGM(SPM522JQ) PARM(MBR1)) JOB(SPM522JQ) JOBQ(run queue); then GOTO
   START -- a fresh member and session are created immediately.

### 3.2 Program initialisation (SPM729)

- Fetch the screen date with century (CALL DAT508 into the screen date field).
- Derive the process date: CALL DAT507 converting the screen date from day/month/year
  order to year/month/day order into the 8-digit process date field.
- Map the signed-on profile (job data structure positions 254-263) to the internal user
  number via MENUPRF (chain on profile name; found: use the profile's user number; not
  found: user number zero).
- Read the menu control record (key 1) from MENUCTL for the screen headings; the result
  is not tested.

### 3.3 Screen 1 -- AP Batch number entry

Screen 1 asks for the AP Batch number and offers Cmd 01 (Return: exit key KA, end),
Cmd 02 (Search AP Batch: open School AP Enquiry SPM671 for the current user with a
blank student number and student type 1; no returned value is used; redisplay), Cmd 07
(Accept: validate) and Cmd 09 (Add Rec: clear the batch number, enter add mode, go to
detail retrieval).

Cmd 07 validation, in order: batch number zero/blank raises error 01; the number not
found in SPMRPH raises error 02; the found record's source type not equal to 54 raises
error 03 ("Payable record must be created by AFD"). Errors redisplay screen 1 with the
batch number field highlighted. A valid number falls through to detail retrieval.

### 3.4 Detail retrieval (GETREC / RETRY)

Work display fields are initialised to blanks and zeros. The payable header is then
re-retrieved (chain on the batch number). If the retrieval fails, the record-lock
screen program DEV500 is called with program name SPM729, file name SPMRPH, cancel
allowed (Y) and the error-04 instruction text; the user can cancel (back to screen 1) or
retry the retrieval (loop). On the lock screen a further key invokes DEV504CL, which
displays the job log. (The precise indicator wiring of this branch versus the found and
new-record branches is unable to determine from source code -- see section 23, item 3;
the author's comments fix the intent: populate when found, defaults when new.)

When the header is found, the display is populated: source code and its description
(TBLF04 table SZASRC); payable status and its description (TBLF04 table SPRSTF);
student number and assembled name (chain SSTMST; on chain failure the name assembly
utility ARR004 is still called with the master's name fields -- see section 23); student
type code and description (TBLF04 table STTYPE); school code and name (chain TBLSTR);
adjustment amount; last-updated date (converted from stored order to display order via
DAT507), time and user number, plus the updater's name (chain SCHUSR on the updated-by
number).

When no header exists and the session is in add mode, defaults are applied: source code
54 (description via TBLF04), payable status A (description via TBLF04), student type 1
(description via TBLF04).

### 3.5 Screen 2 -- payable detail

View mode (existing header): all detail fields are protected; only Cmd 01 (Return to
screen 1) is active. The AP Batch number and the last-updated-by/date fields are shown.

Add mode (new payable): the user enters the student number (Cmd 02 Search Student opens
SST501; a zero return redisplays unchanged, otherwise the returned number replaces the
current one and the name is reassembled), the school code (Cmd 03 Search School opens
SGM526 with the user number and current school code; same zero-return convention) and
the adjustment amount (currency-edited). Cmd 01 returns to screen 1; Cmd 07 validates
and saves.

Add-mode validation on Cmd 07, in order: student number zero raises error 05; student
not found in SSTMST raises error 06 (name assembly runs for existing students); school
code zero raises error 07; school not found in TBLSTR raises error 08; the SGM527
authority check (user number + school code) not returning Y raises error 09; adjustment
amount zero raises error 10. Each error redisplays screen 2 with the offending field
highlighted.

### 3.6 Save (add mode, Cmd 07, all validations passed)

1. Assign the batch number: position at the highest SPMRPH record (SETGT with the
   high-value key) and read backwards (READP); on end-of-file before data the number is
   1, otherwise the read record's number plus 1.
2. Write the SPMRPH header: source 54, status V, student number, student type, school
   code, adjustment amount; class number, class start date, pending and refunded
   amounts 0; created and updated date/time/user stamps from the process date, system
   time and internal user number.
3. Write one SPMRPD detail: sequence 1, terminal blank, payment batch 0, item month =
   process date divided by 100, item type C, item code 0, item amount = adjustment
   amount, GST 0, balance = adjustment amount, GST balance / cheque request / cheque
   request GST all 0.
4. Leave add mode and run the transaction-row subroutine (CRTSTX): build and write the
   WRKSCH row (location type from the school record's store/office flag; location =
   school code; item 0; transaction type 52; century flag 1 when the process year is
   2000 or later else 0; transaction date = low-order six digits of the process date;
   quantity 1; item amount and cost = adjustment amount; description "AP # " plus the
   batch number via the 40-character description overlay; base/sub-base/category/
   sub-category 0; reference = student number; discount 0; staff number = internal user
   number; processed flag blank; processed stamps 0).
5. On row write failure: error 11, screen 2 redisplays, the status update is skipped
   (header stays V). On success: re-read the header and update its status from V to A.
6. Set exit key KG and end the program.

### 3.7 Exit

Exit key KA: the CLP deletes the member contents and ends. Exit key KG: the CLP submits
SPM522JQ and loops to START (new member, new session). There is no third exit path.

## 4. Logical Application Structure

| Block | Source lines | Responsibility |
|---|---|---|
| Error table | 22, 479-490 | 11-message table keyed 01-11, 60 chars per message |
| Data structures | 24-34 | Description overlay (40 chars with 7-16 and 17-24 subfields) and job data structure (terminal id 244-253, user id 254-263) |
| INIT | 43-63 | Screen date, process date, user number via MENUPRF, screen headings via MENUCTL |
| START | 65-67 | Clear exit key, clear batch number |
| SCR01 | 69-122 | Screen 1 loop; Cmd 01/02/09 handling; batch number validation (errors 01-03) |
| GETREC / RETRY | 124-160 | Work field init; header re-retrieval; DEV500 lock handling on failure |
| EXIST (found) | 163-229 | Populate view fields from header and lookups |
| EXIST (new) | 232-268 | Apply defaults 54 / A / 1 with table descriptions |
| SCR02 | 272-374 | Screen 2 loop; Cmd 01/02/03 handling; add-mode validation (errors 05-10) |
| SAVE | 378-420 | Batch number assignment; header write; detail write; CRTSTX call; exit key KG |
| END | 422-423 | End in run state |
| CRTSTX | 427-477 | Build and write the School Transaction row; finalise status V to A |

## 5. Process Flow

```mermaid
flowchart TD
    A[Session start - entry CLP SPM729CL] --> B[Obtain unique work member name - MBRGET]
    B --> C[Add member to WRKSCH - ADDMBR]
    C --> D[Override WRKSCH to the new member - OVRDBF]
    D --> E[Call interactive program SPM729]
    E --> F[Screen 1 - AP Batch number entry]
    F --> G{Command selected}
    G -->|Cmd 01| H[Set exit key KA - data discarded]
    H --> I[Delete work member contents - ZAPMBR]
    I --> Z[Session ends]
    G -->|Cmd 02| J[Open School AP Enquiry SPM671 for current user]
    J --> F
    G -->|Cmd 09| K[Add mode - defaults source 54, status A, student type 1]
    G -->|Cmd 07| L{Validate AP Batch number}
    L -->|Blank or zero| M[Error 01 - batch number must be entered]
    M --> F
    L -->|Not found| N[Error 02 - batch number not valid]
    N --> F
    L -->|Source not 54| O[Error 03 - record must be created by AFD]
    O --> F
    L -->|Found with source 54| P[Re-retrieve payable header - lock screen DEV500 on failure]
    P --> Q[Screen 2 - view mode from header data]
    K --> R[Screen 2 - add mode]
    R --> S{Validate entries}
    S -->|Student blank| T[Error 05]
    S -->|Student unknown| U[Error 06]
    S -->|School blank| V[Error 07]
    S -->|School unknown| W[Error 08]
    S -->|Not authorised for school| X[Error 09 - SGM527 denial]
    S -->|Amount zero| Y[Error 10]
    T --> R
    U --> R
    V --> R
    W --> R
    X --> R
    Y --> R
    S -->|All valid| AA[Assign next batch number]
    AA --> AB[Write Refund Payable Header - status V]
    AB --> AC[Write Refund Payable Detail - type C]
    AC --> AD[Write School Transaction row - type 52]
    AD -->|Write error| AE[Error 11 - back to screen 2 - header stays V]
    AE --> R
    AD -->|Write OK| AF[Update header status to A]
    AF --> AG[End program with exit key KG]
    AG --> AH[CLP resolves job queue - menu option 9325]
    AH --> AI[Submit batch job SPM522JQ with work member]
    AI --> B
```

## 6. Decision Logic

| # | Decision point | Conditions and outcomes |
|---|---|---|
| D1 | Screen 1 Cmd 07 | Batch number zero: error 01. Not found in SPMRPH: error 02. Found, source not 54: error 03. Found, source 54: proceed to detail retrieval |
| D2 | Detail retrieval | Retrieval fails: DEV500 lock screen; cancel: back to screen 1; other key: retry retrieval. Found: populate view. Not found and add mode: apply defaults 54 / A / 1 |
| D3 | Screen 2 Cmd 02 (add) | Student search returns zero: redisplay unchanged. Otherwise adopt the returned student number and reassemble the name |
| D4 | Screen 2 Cmd 03 (add) | School search returns zero: redisplay unchanged. Otherwise adopt the returned school code and look up its name |
| D5 | Screen 2 Cmd 07 (add) | Student zero: error 05. Student unknown: error 06. School zero: error 07. School unknown: error 08. Authority not Y: error 09. Amount zero: error 10. All pass: save |
| D6 | Save | Header and detail writes proceed unconditionally in the staged source (no I-O error indicators on these two writes); the transaction row write carries an I-O error indicator: failure: error 11, skip status update; success: status V to A |
| D7 | CLP exit key | KA: ZAPMBR, end. KG: MENU16 queue lookup, SBMJOB SPM522JQ, loop to START |

## 7. State Transitions

Payable status lifecycle (SPMRPH status field):

| From | Event | To |
|---|---|---|
| (none -- new) | Add-mode defaults shown | Displayed status A |
| (none) | Save: header written | V |
| V | Transaction row written successfully | A |
| V | Transaction row write failed (error 11) | V (stays; no automatic repair) |

Transaction row lifecycle (WRKSCH row): created unprocessed (processed flag blank,
processed stamps zero) -> consumed by batch job SPM522JQ (processing semantics inside
SPM522 -- not staged, unable to determine from source code).

Work member lifecycle: created (MBRGET/ADDMBR) -> written (rows appended) -> on exit
key KG: submitted to batch and the member remains for SPM522JQ -> on exit key KA:
contents deleted (ZAPMBR). After KG the CLP loops: a new member is created for the next
session.

Session lifecycle: screen 1 <-> screen 2 (view mode exits only via Cmd 01; add mode
exits via Cmd 01 without saving or Cmd 07 with a save). After a save the user is placed
directly into a fresh session (new member, screen 1).

## 8. Business Rules

# School RAS to AP Creation
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **School RAS to AP Creation** module
(module S714, primary program SPM729 with entry CLP SPM729CL). It is written in plain
business language for functional readers; program identifiers appear only where they are
the evidence source. Every rule is traceable to the staged source members: SPM729.RPG
(490 lines), SPM729CL.CLP (51 lines) and SPM729FM.DSPF (145 lines), all staged under
01_SOURCE_FILE\SPM729CL_School_RAS_to_AP_Creation\. Where the source cannot prove a
behaviour, the document says so explicitly ("Unable to determine from source code.").

Staged source for this module: the RPG program, its CL entry point and its display
file. Shared utilities and database-file definitions used by the module are staged in
01_SOURCE_FILE\_SUBPROGRAMS\ or confirmed available in BIBASSRC/CTLSRC or
BIBASSRC/MMSRC. The batch programs that consume this module's output (SPM522 and
SCH509JQ) are not staged; their internals cannot be determined from source code.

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

School RAS to AP Creation is an interactive two-screen transaction program. School
administration staff use it to raise Accounts Payable (A/P) payables that originate from
school RAS activity. For each payable raised, the program:

1. Creates a **Refund Payable Header** record (physical file SPMRPH, "Refund Payable
   Header") carrying source type 54, the student number, the student type, the school
   code and the adjustment amount. Source type 54 identifies records created by this
   module's AFD process -- error message 03 states "Payable record must be created by
   AFD."
2. Creates a matching **Refund Payable Detail** record (physical file SPMRPD, "Refund
   Payable Detail"): one item of type C, amount equal to the adjustment amount, balance
   equal to the adjustment amount, all GST and cheque-request amounts zero.
3. Writes one **School Transaction** row (physical file WRKSCH, "School Transaction")
   into a private work file member created for the session: transaction type 52,
   quantity 1, amount and cost equal to the adjustment amount, description "AP # " plus
   the payable batch number, reference equal to the student number, staff number equal
   to the current user number, processed flag blank.
4. On exit with a saved payable, the entry CLP resolves the transaction job queue
   (menu option 9325) and submits batch job **SPM522JQ** against the work member. The
   staged batch CLP SPM522JQ overrides WRKSCH to that member, calls SPM522
   ("CREATE SCHOOL AUDIT RECORDS") and then submits SCH509JQ. The internals of SPM522
   and SCH509JQ are not staged -- "Unable to determine from source code."

The header and detail records are written to their database files immediately during
the interactive session. Only the School Transaction rows travel through the work-file
member and the batch path. Error message 11 ("Error in creating SCHAUD.Pls check with
ITD.") shows that the downstream consumer creates SCHAUD (school audit) records.

The program was created on 09/06/2003 by Tay Lai Hoon Janice (Janice Tay) for the Yamaha
requirement "School RAS to AP". Change marker 100212 (read as 10 Feb 2012 in day/month/
year order, matching the author's dated change history elsewhere) added the
"sales team/staff file" user access store check -- the school access authority check
described in rule BR-010. Change marker 10022 (exact date unable to determine from
source code) marks the commenting-out of the older school-user access file check
(SCHUAL) that the SGM527 authority call replaced.

## 2. How to Access This Module

- Entry point: CLP SPM729CL, called from the application menu for module S714
  ("School RAS to AP Creation"). Screen titles on both screens read "School RAS To AP
  Creation".
- Session setup performed by the entry CLP before the interactive program runs:
  1. Obtain a unique work member name (MBRGET).
  2. Add that member to the WRKSCH physical file (ADDMBR).
  3. Override WRKSCH so that all session writes go to the new member (OVRDBF).
  4. Call the interactive program SPM729, which returns a two-character exit key.
- Exit handling performed by the entry CLP after the program returns:
  - Exit key "KA" (user returned from screen 1 with Cmd 01): the work member's contents
    are deleted (ZAPMBR) and the session ends. Unsaved data is discarded.
  - Exit key "KG" (a payable was saved): overrides are removed, the transaction job
    queue is resolved through menu option 9325 (program MENU16), batch job SPM522JQ is
    submitted to that queue with the work member as its parameter, and the CLP loops
    back to its start label -- a fresh work member and a fresh interactive session are
    created immediately, so the user is placed back at screen 1 for the next payable.
- No authorization program call exists in the entry CLP. Unlike most sibling modules,
  SPM729CL contains no SGM580 and no GETUSR call (a family-outlier pattern also seen in
  S682/S683 of batch 9). Access is enforced by menu authority and IBM i object authority
  only; school-level access is enforced inside the program (rule BR-010).

## 3. User Stories

Full stories with acceptance criteria are in SPM729-User-Stories.md. Summary:

| Story | Title |
|---|---|
| US-001 | Run the module from the menu |
| US-002 | Search existing AP batches through the enquiry program |
| US-003 | View an existing AFD payable record |
| US-004 | Start a new payable |
| US-005 | Select the student for the payable |
| US-006 | Select the school for the payable |
| US-007 | Enter the adjustment amount |
| US-008 | Accept and create the payable and its transaction row |
| US-009 | Automatic batch handoff after saving |
| US-010 | Be restricted to authorised schools |
| US-011 | Recover from a record-lock situation |
| US-012 | Discard session data on exit |

## 4. Business Rules

### BR-001: One private work member per session

Every session gets a fresh, uniquely named member of the WRKSCH (School Transaction)
file. All School Transaction rows written by the program go into that member, never
directly into a shared file. The member is either submitted to batch (after a save) or
deleted (on a normal exit) -- see BR-017 and BR-018.

### BR-002: Internal user number from the menu profile

At start-up the program reads the signed-on user's profile name (job user profile,
program data structure positions 254-263) and looks it up in the menu profile file
(MENUPRF, keyed by user profile). If a profile record exists, its user number becomes
the program's internal user number; if no profile record exists, the internal user
number is set to zero. The internal user number is used for the school authority check,
for the "created by / updated by" stamps and for the staff number on transaction rows.

### BR-003: Screen headings from the menu control file

At start-up the program opens the menu control file (MENUCTL) and reads the record with
key value 1. The centered system name and screen name fields of that record are passed
to the display file as screen headings. The read result is not tested -- a missing
record would simply leave the headings unpopulated.

### BR-004: Screen 1 -- AP Batch number entry

Screen 1 (display format SCRN1, marked "SPM729-1") asks for the AP Batch number. Its
commands are:

| Command | Meaning | Behaviour |
|---|---|---|
| Cmd 01 | Return | Sets exit key "KA" and ends the session (data discarded, BR-018) |
| Cmd 02 | Search AP Batch | Opens the School AP Enquiry program (SPM671) for the current user; the enquiry is called with a blank student number and student type "1"; no value returned by the enquiry is used by this program; screen 1 is redisplayed afterwards |
| Cmd 07 | Accept | Validates the entered AP Batch number and opens screen 2 in view mode |
| Cmd 09 | Add Rec | Enters add mode: clears the batch number, applies new-record defaults (BR-007) and opens screen 2 in add mode |

### BR-005: AP Batch number validation (view path)

When Cmd 07 is pressed on screen 1:

1. A zero or blank batch number raises error 01 "Payable batch # must be entered."
2. A batch number that does not exist in the Refund Payable Header raises error 02
   "Payable batch # is not valid."
3. A batch number whose record source type is not 54 raises error 03 "Payable record
   must be created by AFD." -- only AFD-created payables (source 54) may be viewed or
   extended through this module.

Any error redisplays screen 1 with the batch number field highlighted.

### BR-006: Record-lock handling when the payable header is re-retrieved

Before screen 2 is displayed, the program re-retrieves the payable header. If the
retrieval fails, the record-lock message program DEV500 is called with program name
"SPM729", file name "SPMRPH", cancel allowed ("Y") and the instruction text of error 04
"Determine who is using payable rec before pressing Cmd 05." On that screen the user can
cancel (back to screen 1), invoke the job-log display utility (DEV504CL -- a short CLP
that displays the job log, staged) or retry the
retrieval; a retry loops until the retrieval succeeds or the user cancels. (The exact
indicator wiring of the retrieval-failure branch could not be fully resolved from the
staged source -- see section 11.)

### BR-007: New-record defaults

When screen 2 is opened in add mode with no existing header, the program applies:

- Source code 54 (AFD), with its description taken from the source-type table (TBLF04,
  table "SZASRC").
- Payable status "A", with its description taken from the payable-status table (TBLF04,
  table "SPRSTF").
- Student type "1", with its description taken from the student-type table (TBLF04,
  table "STTYPE").

Source code, payable status and student type are output-only on screen 2 -- the user
cannot change them. All other display values (student name, school name, source and
status descriptions, type description) come from table or master-file lookups; missing
lookup results are left blank.

### BR-008: Screen 2 -- view mode

When an existing payable header was found, screen 2 (display format SCRN2, marked
"SPM729-2") is displayed in view mode: source code and description, payable status and
description, student number and assembled name, student type code and description,
school code and name, adjustment amount, plus the AP Batch number, the last-updated-by
user number and name (name looked up in the School User Master, SCHUSR, by the header's
updated-by user number), and the last-updated date and time (date converted from
year/month/day to day/month/year for display). In view mode the detail fields are
protected and only Cmd 01 (Return to screen 1) is active.

### BR-009: Student selection and validation (add mode)

In add mode the student number is required and must exist in the Student Master
(SSTMST). A missing student number raises error 05 "Student # must be entered."; a
student number not found in the master raises error 06 "Student # is not valid." When
the student exists, the display name is assembled from the master's three name fields
(first name/surname 12 chars, middle-or-last 16 chars, last-or-maiden 16 chars) by the
name formatting utility ARR004 into a single 40-character name. Cmd 02 (Search Student)
on screen 2 opens the student search program SST501 with the current student number; if
the search returns zero (no selection), the screen is redisplayed unchanged, otherwise
the returned student number replaces the current one and its name is reassembled.
(SST501's staged member is a placeholder; its internals cannot be determined from
source code.)

### BR-010: School selection, validation and access authority (add mode)

The school code is required and must exist in the Store/School table (TBLSTR). A
missing school raises error 07 "School code must be entered."; an unknown school raises
error 08 "School code is not valid." Cmd 03 (Search School) opens the school search
program SGM526 with the current user number and school code; a zero return (no
selection) redisplays the screen, otherwise the returned school code is adopted and its
name looked up.

After the school passes existence validation, the school access authority check runs
(active code since the 100212 change): the authority utility SGM527 is called with the
internal user number and the school code and returns "Y" (allowed) or anything else
(denied). A non-"Y" result raises error 09 "You are not authorised to access this
school." and redisplays screen 2 with the school field highlighted. SGM527's own header
records its evolution: created 30/10/2000 to check authorised school access; 18/10/11
added the sales team/staff file check; 13/01/12 limited it to chain-based checks;
16/10/14 restricted it to the TBLSTX table; 01/06/18 allowed region authority; 18/09/18
excluded the discover role from region authority (school heads keep all-school access
under region authority). The older direct check against the school-user access file
(SCHUAL) is commented out in the source and no longer runs.

### BR-011: Adjustment amount validation (add mode)

The adjustment amount must not be zero; a zero amount raises error 10 "Payable amount
must not be zeros." and redisplays screen 2 with the amount field highlighted. The
amount is entered with a currency-edited numeric field (7 digits, 2 decimals). No upper
limit is checked in this program.

### BR-012: Batch number assignment on save

The new Refund Payable Batch Number is the highest existing batch number plus one. The
program positions at the highest header record and reads backwards; if the file is
empty (end of file before data), the first batch number is 1.

### BR-013: Header creation values

The Refund Payable Header record is written with: batch number as assigned; source type
54; status "V"; the entered student number; the (fixed) student type; class number 0;
the entered school code; class start date 0; total refund payable amount equal to the
adjustment amount; total refund pending amount 0; total refunded amount 0; created date,
created time and created user number equal to the process date, system time and internal
user number; updated date, updated time and updated user number likewise.

Status "V" is the written-then-pending state: the status is only finalized to "A" after
the School Transaction row is written successfully (BR-016). The business meaning of the
status codes themselves comes from the payable-status table (TBLF04, table "SPRSTF"),
whose contents are not staged -- "Unable to determine from source code."

### BR-014: Detail creation values

Exactly one Refund Payable Detail record is written per payable: sequence number 1;
terminal ID blank; payment batch number 0; payable item month equal to the process date
in year-month form (the 8-digit process date divided by 100); item type "C"; item code
0; item amount equal to the adjustment amount; GST amount 0; balance amount equal to the
adjustment amount; GST balance, cheque request amount and cheque request GST amount all
0.

### BR-015: School Transaction row values

One School Transaction row is built and written to the session's WRKSCH work member:

- Location type: the school's store/office flag from the Store/School table (STRHDO).
- Location: the school code.
- Item number 0; transaction type 52 (the business meaning of type 52 is not defined in
  the staged source -- "Unable to determine from source code.").
- Century flag: 1 when the process year is 2000 or later, otherwise 0; transaction date:
  the low-order six digits of the 8-digit process date (year-month-day within century).
- Quantity 1; item amount and cost amount equal to the adjustment amount.
- Description: "AP # " followed by the new batch number, built through a 40-character
  description overlay (text at positions 1-5, batch number right-justified in positions
  7-16).
- Base, sub-base, category and sub-category numbers all 0; reference number equal to the
  student number; discount amount 0.
- Staff number equal to the internal user number; processed flag blank (the row is
  created unprocessed); processed century, processed date and processed-by all 0.

### BR-016: Status finalisation and write-error handling

After the transaction row write succeeds, the program re-reads the header it just wrote
and updates its status from "V" to "A". If the transaction row write fails (I/O error),
error 11 "Error in creating SCHAUD.Pls check with ITD." is displayed, screen 2 is
redisplayed, and the header status is left at "V" (the status update is skipped).

### BR-017: Save completion and batch submission

After a successful save the program sets exit key "KG" and ends. The entry CLP then
removes all overrides, resolves the transaction job queue through menu option 9325
(program MENU16 -- staged: it chains the OPTIONS table by the option number and returns
that record's alpha-value field as the job queue name through its parameter overlay; the
CLP comment names the transaction queue STRJOBQ; the OPTIONS table definition is
staged), and submits batch job SPM522JQ (job name SPM522JQ) to that queue with the
work member name as parameter. The staged SPM522JQ CLP then: overrides WRKSCH to the
member, calls SPM522 (comment: "CREATE SCHOOL AUDIT RECORDS" / "CREATE SCHAUD AND
SPMAUD FILES" -- SPM522 itself is not staged, internals unable to determine from source
code), resolves the same transaction job queue again, and submits SCH509JQ (comment:
"CREATE INCOME ANALYSIS TO SCHDET" -- SCH509JQ is not staged, internals unable to
determine from source code) with the member name and a clear-file flag fixed at "N" as
job name SCH509JQ. The CLP loops
back to its start label, creating the next work member and session immediately.

### BR-018: Normal exit discards session data

Cmd 01 on screen 1 sets exit key "KA"; the entry CLP deletes the work member's contents
(ZAPMBR) and ends. Any screen 2 entries that were never saved are lost. There is no
path that returns a blank exit key: the program always ends either through the Cmd 01
path or after a save.

### BR-019: Date and time stamping

Two date conversions happen at start-up: the screen date with century (DAT508) for
display, and the process date in year/month/day form (DAT507, day/month/year to
year/month/day-ordered conversion) used for every stamp written by the program. System
time (TIME operation) supplies the time-of-day stamps.

### BR-020: No program-level authentication

The entry CLP calls no authentication program (no SGM580, no GETUSR). Authorization
relies on menu authority and IBM i object authority for module access, on the menu
profile file for the internal user number, and on the SGM527 check for school-level
access (BR-010). This is a deliberate documentation-as-found note: no auth program
exists in the source, and none is claimed here.

## 5. Process Flow

```mermaid
flowchart TD
    A[Session start - entry CLP SPM729CL] --> B[Obtain unique work member name - MBRGET]
    B --> C[Add member to WRKSCH - ADDMBR]
    C --> D[Override WRKSCH to the new member - OVRDBF]
    D --> E[Call interactive program SPM729]
    E --> F[Screen 1 - AP Batch number entry]
    F --> G{Command selected}
    G -->|Cmd 01| H[Set exit key KA - data discarded]
    H --> I[Delete work member contents - ZAPMBR]
    I --> Z[Session ends]
    G -->|Cmd 02| J[Open School AP Enquiry SPM671 for current user]
    J --> F
    G -->|Cmd 09| K[Add mode - defaults source 54, status A, student type 1]
    G -->|Cmd 07| L{Validate AP Batch number}
    L -->|Blank or zero| M[Error 01 - batch number must be entered]
    M --> F
    L -->|Not found| N[Error 02 - batch number not valid]
    N --> F
    L -->|Source not 54| O[Error 03 - record must be created by AFD]
    O --> F
    L -->|Found with source 54| P[Re-retrieve payable header - lock screen DEV500 on failure]
    P --> Q[Screen 2 - view mode from header data]
    K --> R[Screen 2 - add mode]
    R --> S{Validate entries}
    S -->|Student blank| T[Error 05]
    S -->|Student unknown| U[Error 06]
    S -->|School blank| V[Error 07]
    S -->|School unknown| W[Error 08]
    S -->|Not authorised for school| X[Error 09 - SGM527 denial]
    S -->|Amount zero| Y[Error 10]
    T --> R
    U --> R
    V --> R
    W --> R
    X --> R
    Y --> R
    S -->|All valid| AA[Assign next batch number]
    AA --> AB[Write Refund Payable Header - status V]
    AB --> AC[Write Refund Payable Detail - type C]
    AC --> AD[Write School Transaction row - type 52]
    AD -->|Write error| AE[Error 11 - back to screen 2 - header stays V]
    AE --> R
    AD -->|Write OK| AF[Update header status to A]
    AF --> AG[End program with exit key KG]
    AG --> AH[CLP resolves job queue - menu option 9325]
    AH --> AI[Submit batch job SPM522JQ with work member]
    AI --> B
```

## 6. Validation Rules

| Seq | Screen | Field (business term) | Rule | Error on failure |
|---|---|---|---|---|
| 1 | 1 | AP Batch # | Required (Cmd 07) | 01 Payable batch # must be entered. |
| 2 | 1 | AP Batch # | Must exist in Refund Payable Header | 02 Payable batch # is not valid. |
| 3 | 1 | AP Batch # | Existing record source must be 54 (AFD) | 03 Payable record must be created by AFD. |
| 4 | 2 (add) | Student # | Required | 05 Student # must be entered. |
| 5 | 2 (add) | Student # | Must exist in Student Master | 06 Student # is not valid. |
| 6 | 2 (add) | School | Required | 07 School code must be entered. |
| 7 | 2 (add) | School | Must exist in Store/School table | 08 School code is not valid. |
| 8 | 2 (add) | School | User must hold access authority (SGM527 returns Y) | 09 You are not authorised to access this school. |
| 9 | 2 (add) | Adjust Amount | Must not be zero | 10 Payable amount must not be zeros. |
| 10 | 2 (add) | School Transaction row | Write to work member must succeed | 11 Error in creating SCHAUD.Pls check with ITD. |

Validation runs in this order on accept; the first failure redisplays screen 2 with the
offending field highlighted (student, school, amount). Lock-screen message 04 is raised
outside the field validation, from the header re-retrieval step (BR-006).

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Refund Payable Header | SPMRPH | Created and read; keyed by batch number; opened for update |
| Refund Payable Detail | SPMRPD | Created; one detail item per header; keyed by batch number plus sequence |
| School Transaction | WRKSCH | Created into the session work member; consumed by batch job SPM522JQ |
| Student Master | SSTMST | Read-only validation and name source |
| Store/School table | TBLSTR | Read-only school validation, name and location-type source |
| School User Master | SCHUSR | Read-only name source for the last-updated-by display |
| Menu Profile | MENUPRF | Read-only user profile to internal user number mapping |
| Menu Control | MENUCTL | Read-only screen heading source (record key 1) |
| School-user access file (SCHUAL) | SCHUAL | Not used -- the access check was commented out and replaced by SGM527 |

Full field-level definitions are in SPM729-ERD.md.

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET / ADDMBR / ZAPMBR | SPM729CL | Work member create / add / delete (JDA family) | Available (full source staged) |
| MENU16 | SPM729CL | Resolve transaction job queue for menu option 9325 | Available (staged, SST930 folder): chains the OPTIONS table by option number and returns its alpha-value field as the queue name; OPTIONS.pf staged |
| SPM522JQ | SPM522JQ submit (SBMJOB) | Batch processing of the work member | Available (staged CLP) |
| SPM522 | SPM522JQ | CREATE SCHOOL AUDIT RECORDS | Not found |
| SCH509JQ | SPM522JQ | Follow-on batch job | Not found |
| DAT508 | SPM729 | Screen date with century | Available (CTLSRC) |
| DAT507 | SPM729 | Date format conversion (DMY to YMD and back) | Available (CTLSRC) |
| TBLF04 | SPM729 | Table description lookup (source type, payable status, student type) | Available (MMSRC) |
| ARR004 | SPM729 | Assemble 40-character display name from three name parts | Available (staged) |
| SPM671 | SPM729 | School AP Enquiry (Cmd 02 on screen 1) | Available (staged, module SPM671) |
| SST501 | SPM729 | Student search (Cmd 02 on screen 2) | Available in live library; staged member is a placeholder -- internals unable to determine from source code |
| SGM526 | SPM729 | School search (Cmd 03 on screen 2) | Available in live library; staged member is a placeholder -- internals unable to determine from source code |
| SGM527 | SPM729 | School access authority check | Available (staged) |
| DEV500 | SPM729 | Record-lock message screen | Available (CTLSRC; staged) |
| DEV504CL | DEV500 | Job-log display invoked from the lock screen | Available (staged): short CLP running DSPJOBLOG |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| SPMRPH | Update (UF), keyed | Read headers for view; write new headers; update status after transaction row |
| SPMRPD | Output, keyed | Write the single detail item |
| WRKSCH | Output, keyed; overridden to session member | Write School Transaction rows |
| MENUPRF | Input, keyed | User profile to user number |
| MENUCTL | Input, keyed (update-capable open, key 1) | Screen headings |
| SCHUSR | Input, keyed | Last-updated-by name |
| TBLSTR | Input, keyed | School name and location type |
| SSTMST | Input, keyed | Student validation and name parts |
| SCHUAL | Commented out | Not used |

## 9. Security and Authorization

- Module access: menu authority plus IBM i object authority only. The entry CLP contains
  no SGM580 and no GETUSR call (family-outlier pattern; documented as found).
- Identity: the signed-on user profile is mapped to an internal user number through the
  menu profile file; an unmapped profile yields user number 0.
- School-level access: SGM527 must return "Y" for the user/school pair before a payable
  can be saved (error 09 otherwise). The check is active code; the older SCHUAL-based
  check is commented out.
- Audit trail: every created payable carries created/updated date, time and user number
  stamps; every transaction row carries the staff number and starts unprocessed.
- The internal user number 0 case: when no menu profile exists, the user number 0 is
  passed to the authority check and to the audit stamps. Downstream behaviour for user
  number 0 is unable to determine from source code.

## 10. Error Messages

| Key | Message (exact text from source) | Trigger |
|---|---|---|
| 01 | Payable batch # must be entered. | Cmd 07 with blank/zero batch number |
| 02 | Payable batch # is not valid. | Batch number not found in Refund Payable Header |
| 03 | Payable record must be created by AFD. | Found record source type not 54 |
| 04 | Determine who is using payable rec before pressing Cmd 05. | Lock-screen instruction text when the header re-retrieval fails |
| 05 | Student # must be entered. | Add-mode student number blank/zero |
| 06 | Student # is not valid. | Student not found in Student Master |
| 07 | School code must be entered. | Add-mode school code zero |
| 08 | School code is not valid. | School not found in Store/School table |
| 09 | You are not authorised to access this school. | SGM527 authority check did not return Y |
| 10 | Payable amount must not be zeros. | Adjustment amount is zero |
| 11 | Error in creating SCHAUD.Pls check with ITD. | School Transaction row write failed |

Messages are held in a 60-character-per-entry error table keyed 01 to 11 and moved to
the screen error line as needed. Note the message text of key 04 refers to "Cmd 05";
the display file defines no Cmd 05 -- screen 1's add command is Cmd 09 (see section 11).

## 11. Known Gaps and Business Risks

1. Downstream batch internals unknown: SPM522 and SCH509JQ are not staged. What happens
   to the School Transaction rows after SPM522JQ starts -- specifically how SCHAUD
   records are created -- is "Unable to determine from source code."
2. Status code meanings: the payable-status descriptions come from the TBLF04 table
   contents, which are not staged. The V-to-A transition is documented; the business
   meaning of V and A is "Unable to determine from source code."
3. Transaction type 52: no definition of type 52 exists in the staged source.
4. Locked-header retrieval branch: the two-indicator result wiring of the header
   re-retrieval (source line 141) cannot be fully resolved from the staged member --
   the populate and default branches follow the author's found/not-found comment
   conventions, while the lock-handler branch is guarded by the complementary indicator.
   The exact conditions under which the lock screen is offered versus defaults applied
   are "Unable to determine from source code." The lock handler itself (DEV500) and its
   call parameters are fully documented.
5. Staged SPM729.RPG contains no D-spec lines (working-field definitions). Field names,
   lengths and types were reconstructed from the display file, the physical-file
   definitions and usage. This is a staging artifact, not a source defect.
6. Stale command references: error 04 and an inline comment refer to "Cmd 05", but the
   display file defines Cmd 09 as the add command; the add path is Cmd 09.
7. Source line 284 (student search call) carries a malformed parameter line in the
   staged member ("PARM WTNUMB    ZTNUMB  80" merged onto one line); the intended
   parameters are the current student number in and the search result out, per the
   surrounding logic.
8. The Cmd 02 enquiry call on screen 1 passes a student number field that is zeroed
   before the call and never used afterwards; no value from the enquiry program is
   consumed by this module.
9. After a save, the entry CLP loops back to its start label, so the user is immediately
   placed into a new session (new work member) without an intermediate exit. This is
   documented behaviour, flagged here because it can surprise users.
10. Indicator 22 is set by the transaction-row write error handler but is not referenced
    by the display file (harmless, noted for completeness).
11. SST501, SGM526 (placeholder staged members) and the batch programs SPM522 and
    SCH509JQ (absent from staging) are not available from staged source; they are
    marked accordingly throughout. MENU16, DEV504CL and OPTIONS are staged and are
    documented at the level their source supports.

## 12. Considerations for Modernisation

1. The work-member pattern (unique WRKSCH member per session, batch consumption,
   delete-on-exit) is the module's integration contract with SPM522JQ; any re-platform
   must preserve the member handoff or replace it with a direct queue of transaction
   rows.
2. The V-then-A status transition with the error-11 fallback leaves headers stuck at
   status V when the transaction row write fails; a compensating delete or retry was
   never built. Modernise with a transactional write or a repair report.
3. Authentication is delegated entirely to the menu and IBM i object authority; a
   modernised entry point should make the (absent) application-level auth explicit.
4. The school authority check depends on SGM527's evolving rules (sales team/staff
   file, region authority, role exclusions); any migration must port SGM527 or replace
   it with an equivalent authority service.
5. Table-description lookups (TBLF04) are used for every code shown to the user;
   migrating codes without the table contents would break the descriptions.
6. The commented-out SCHUAL check should stay removed unless the business confirms the
   SGM527 replacement is insufficient.
7. Error message 04's stale "Cmd 05" reference should be corrected if the program is
   ever edited.

## 9. User Stories

# School RAS to AP Creation
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **School RAS to AP Creation** module (module S714, primary program
SPM729 with entry CLP SPM729CL), derived strictly from the staged source members
SPM729.RPG (490 lines), SPM729CL.CLP (51 lines) and SPM729FM.DSPF (145 lines). Each
story carries acceptance criteria traceable to the source; where the source cannot prove
a behaviour, the criterion says so ("Unable to determine from source code."). Business
rules are numbered BR-001 to BR-020 in SPM729-Business-Rules-Wiki.md.

## Metadata

| Item | Value |
|---|---|
| Module | S714 -- School RAS to AP Creation |
| Primary program | SPM729 (RPG, interactive) |
| Entry point | SPM729CL (CL controller) |
| Display file | SPM729FM (formats SCRN1, SCRN2) |
| Created | 09/06/2003, Tay Lai Hoon Janice (Janice Tay), Yamaha Req "School RAS to AP" |
| Key change | 100212 (10 Feb 2012): sales team/staff file user access store check (school authority via SGM527) |
| Output files | Refund Payable Header (SPMRPH), Refund Payable Detail (SPMRPD), School Transaction work member (WRKSCH) |
| Batch handoff | SPM522JQ via menu option 9325 job queue (STRJOBQ per CLP comment) |

## Story Map Overview

| Epic | Theme | Stories |
|---|---|---|
| Epic 1: Access and Session Setup | Getting in, identity, work area | US-001 |
| Epic 2: Locating and Reviewing Payables | Enquiry and view of existing AFD payables | US-002, US-003 |
| Epic 3: Creating a Payable | The core transaction: student, school, amount, save | US-004 to US-009 |
| Epic 4: Authority, Recovery and Exit | School restrictions, lock recovery, discard | US-010 to US-012 |

## How to Access This Module

The module is opened from the application menu for module S714. The entry CLP creates a
private work member, overrides the School Transaction file to it, and starts the
interactive program. There is no application-level sign-on check inside the module
(no SGM580, no GETUSR -- a family-outlier pattern); access depends on menu authority and
IBM i object authority. The signed-on profile is mapped to an internal user number
through the menu profile file; an unmapped profile yields user number zero.

## Epic 1: Access and Session Setup

### US-001 | Run the module from the authorized menu

**As a** school administration user,
**I want** to open School RAS to AP Creation from the menu and get a clean private work
area,
**So that** my transaction rows cannot collide with other users' sessions.

Acceptance criteria:
1. The entry CLP obtains a unique work member name (MBRGET), adds it to the School
   Transaction file (ADDMBR) and overrides the file to that member before calling the
   interactive program. (BR-001)
2. The signed-on user profile is mapped to an internal user number via the menu profile
   file; if no profile record exists, the user number is zero. (BR-002)
3. Screen headings are taken from the menu control file record with key value 1; a
   missing record leaves headings unpopulated and does not stop the session. (BR-003)
4. The session date (with century) is fetched at start-up for display, and the process
   date (year/month/day order) is derived for all stamps. (BR-019)
5. No application-level authentication program is called by the entry CLP; module access
   relies on menu and IBM i object authority. (BR-020; documented as found.)

## Epic 2: Locating and Reviewing Payables

### US-002 | Search existing AP batches through the enquiry program

**As a** school administration user,
**I want** a search key on the batch entry screen that opens the School AP Enquiry
program,
**So that** I can find batch numbers before viewing a payable.

Acceptance criteria:
1. Pressing Cmd 02 (Search AP Batch) on screen 1 opens the School AP Enquiry program
   (SPM671) for the current internal user number, with a blank student number and
   student type "1". (BR-004)
2. No value returned by the enquiry is used by this module; screen 1 is redisplayed
   after the enquiry ends. (BR-004; source anomaly noted in the wiki, section 11.)

### US-003 | View an existing AFD payable record

**As a** school administration user,
**I want** to enter an AP Batch number and see the payable as recorded,
**So that** I can review a previously created AFD payable without changing it.

Acceptance criteria:
1. Pressing Cmd 07 (Accept) with a blank or zero batch number shows error 01 "Payable
   batch # must be entered." and highlights the entry field. (BR-005)
2. A batch number not present in the Refund Payable Header shows error 02 "Payable
   batch # is not valid." (BR-005)
3. A batch number whose record source is not 54 shows error 03 "Payable record must be
   created by AFD." -- only AFD-created payables can be reviewed. (BR-005)
4. For a valid batch number, screen 2 opens in view mode showing: source code and its
   description, payable status and its description, student number and assembled name,
   student type code and description, school code and name, adjustment amount, the AP
   Batch number, and the last-updated user number/name and date/time. (BR-008)
5. In view mode the detail fields are protected and only Cmd 01 (Return) is active.
   (BR-008)
6. If the header re-retrieval before screen 2 fails, the record-lock screen (DEV500) is
   offered with instruction text "Determine who is using payable rec before pressing
   Cmd 05."; the user can cancel back to screen 1, display the job log (DEV504CL) or
   retry. (BR-006; exact failure-branch wiring unable to determine from source code --
   wiki section 11, item 4.)

## Epic 3: Creating a Payable

### US-004 | Start a new payable

**As a** school administration user,
**I want** an add command on screen 1,
**So that** I can raise a new payable for an AFD source.

Acceptance criteria:
1. Pressing Cmd 09 (Add Rec) on screen 1 clears the batch number, switches the session
   to add mode and opens screen 2. (BR-004)
2. New-record defaults are applied: source code 54 (AFD), payable status "A", student
   type "1"; descriptions come from the table lookups. Source code, status and student
   type are display-only -- the user cannot change them. (BR-007)
3. No batch number is assigned until the payable is accepted. (BR-012)

### US-005 | Select the student for the payable

**As a** school administration user,
**I want** to type a student number or search for one, and see the student's name,
**So that** the payable is raised against the right student.

Acceptance criteria:
1. Cmd 02 (Search Student) on screen 2 opens the student search (SST501) with the
   current student number; cancelling (zero return) redisplays the screen unchanged; a
   selection replaces the student number and reassembles the name. (BR-009; SST501
   internals unable to determine from source code -- placeholder staged member.)
2. A blank student number on accept shows error 05 "Student # must be entered." (BR-009)
3. A student number not found in the Student Master shows error 06 "Student # is not
   valid." (BR-009)
4. When the student exists, the 40-character display name is assembled from the
   master's three name fields by the name formatting utility (ARR004). (BR-009)

### US-006 | Select the school for the payable

**As a** school administration user,
**I want** to type a school code or search for one, and see the school name,
**So that** the payable is charged to the right school.

Acceptance criteria:
1. Cmd 03 (Search School) on screen 2 opens the school search (SGM526) with the current
   user number and school code; a zero return redisplays the screen unchanged; a
   selection replaces the school code and looks up its name. (BR-010; SGM526 internals
   unable to determine from source code -- placeholder staged member.)
2. A zero school code on accept shows error 07 "School code must be entered." (BR-010)
3. A school code not found in the Store/School table shows error 08 "School code is not
   valid." (BR-010)

### US-007 | Enter the adjustment amount

**As a** school administration user,
**I want** to enter the payable amount with currency editing,
**So that** the payable carries the right value.

Acceptance criteria:
1. The adjustment amount is entered on a currency-edited numeric field (7 digits, 2
   decimals). (BR-011)
2. A zero amount on accept shows error 10 "Payable amount must not be zeros." (BR-011)
3. No upper limit is checked in this program. (BR-011)

### US-008 | Accept and create the payable and its transaction row

**As a** school administration user,
**I want** pressing Cmd 07 in add mode to create everything in one step,
**So that** the payable, its detail item and the audit transaction row all exist.

Acceptance criteria:
1. Validation runs in order: student required/exists, school required/exists, school
   access authority, amount not zero; the first failure redisplays screen 2 with the
   offending field highlighted. (BR-009, BR-010, BR-011)
2. The new batch number is the highest existing batch number plus one, or 1 when the
   file is empty. (BR-012)
3. The Refund Payable Header is written with source 54, status "V", the student number,
   the fixed student type, the school code, the adjustment amount, zero class/pending/
   refunded amounts, and created/updated date, time and user stamps. (BR-013)
4. Exactly one Refund Payable Detail item is written: sequence 1, type "C", item month
   from the process date (year-month), item amount and balance equal to the adjustment
   amount, all GST and cheque-request amounts zero, terminal blank, payment batch 0.
   (BR-014)
5. One School Transaction row is written to the session work member: location type from
   the school's store/office flag, location = school code, transaction type 52,
   quantity 1, amount and cost = adjustment amount, description "AP # " plus the batch
   number, reference = student number, staff number = internal user number, processed
   flag blank, processed stamps zero. (BR-015)
6. After the transaction row write succeeds, the header status is updated from "V" to
   "A". If the write fails, error 11 "Error in creating SCHAUD.Pls check with ITD." is
   shown, screen 2 is redisplayed, and the header stays at status "V". (BR-016)

### US-009 | Automatic batch handoff after saving

**As a** school administration user,
**I want** the saved transaction to be queued for batch processing automatically,
**So that** the school audit records are created without further action.

Acceptance criteria:
1. After a save the program ends with exit key "KG"; the entry CLP removes all file
   overrides. (BR-017)
2. The CLP resolves the transaction job queue via menu option 9325 (program MENU16,
   which chains the OPTIONS table by option number and returns its alpha-value field;
   the CLP comment names the transaction queue STRJOBQ). (BR-017)
3. The CLP submits batch job SPM522JQ (job name SPM522JQ) to that queue with the work
   member as parameter. (BR-017)
4. The staged SPM522JQ CLP overrides WRKSCH to the member, calls SPM522 (comments:
   "CREATE SCHOOL AUDIT RECORDS", "CREATE SCHAUD AND SPMAUD FILES"; SPM522 not staged --
   internals unable to determine from source code), then submits SCH509JQ (comment:
   "CREATE INCOME ANALYSIS TO SCHDET"; not staged -- internals unable to determine from
   source code) with the member name and clear-file flag "N". (BR-017)
5. The entry CLP then loops back to its start: a new work member and a fresh screen 1
   session are created immediately, so the next payable can be raised at once.
   (BR-017; flagged as a user-surprise risk in the wiki, section 11.)

## Epic 4: Authority, Recovery and Exit

### US-010 | Be restricted to authorised schools

**As a** school administration user,
**I want** the system to reject schools I am not authorised for,
**So that** payables are only raised for schools within my remit.

Acceptance criteria:
1. Before saving, the authority utility SGM527 is called with the internal user number
   and the school code; it must return "Y". (BR-010)
2. Any other result shows error 09 "You are not authorised to access this school." and
   redisplays screen 2 with the school field highlighted. (BR-010)
3. The check is active code added by the 100212 change (10 Feb 2012); the older direct
   check against the school-user access file (SCHUAL) is commented out and does not
   run. (BR-010)
4. SGM527's own evolution (sales team/staff file check, region authority, discover-role
   exclusion, school heads keeping all-school access under region authority) is recorded
   in its header history; the exact current rule set lives inside SGM527. (BR-010)
5. When the signed-on profile has no menu profile record, the internal user number is
   zero; downstream behaviour of the authority check for user number zero is unable to
   determine from source code. (BR-002; wiki section 9.)

### US-011 | Recover from a record-lock situation

**As a** school administration user,
**I want** a clear message and retry/cancel choices when a payable record cannot be
retrieved,
**So that** I do not work against a record someone else is using.

Acceptance criteria:
1. The lock screen (DEV500) is called with program name "SPM729", file name "SPMRPH",
   cancel allowed, and the instruction text of error 04. (BR-006)
2. Cancel returns to screen 1; the job-log display key runs DEV504CL (displays the job
   log); another key retries the retrieval, looping until it succeeds or the user
   cancels. (BR-006)
3. The precise indicator conditions that route into the lock branch versus the default
   branch are unable to determine from source code (wiki section 11, item 4); the
   handler itself and its parameters are fully documented.

### US-012 | Discard session data on exit

**As a** school administration user,
**I want** Cmd 01 on screen 1 to end the session cleanly,
**So that** nothing half-entered is left behind.

Acceptance criteria:
1. Cmd 01 sets exit key "KA"; the entry CLP deletes the work member's contents (ZAPMBR)
   and ends the session. (BR-018)
2. Screen 2 entries that were never saved are lost; there is no partial-save path.
   (BR-018)
3. The program always returns either "KA" or "KG" -- no other exit key exists.
   (BR-018)

## Known Gaps and Business Risks

- Downstream batch internals (SPM522, SCH509JQ) are not staged: how SCHAUD/SPMAUD and
  the income analysis are actually created is "Unable to determine from source code."
- Status code V/A business meanings and transaction type 52's definition are not in the
  staged source.
- A header left at status "V" after a transaction-row write failure (error 11) has no
  automatic repair path.
- The lock-branch wiring ambiguity (wiki section 11, item 4) should be re-verified
  against live source before any re-platform.
- User number zero (no menu profile) passes through to the authority check and audit
  stamps; behaviour is unable to determine from source code.

## Considerations for Modernisation

- Preserve the work-member handoff contract with SPM522JQ, or replace it with a direct
  integration (queue/message) -- it is the module's only batch interface.
- Make the post-save auto-loop (new session immediately after save) an explicit user
  choice if the screen flow is redesigned.
- Replace the DEV500/DEV504CL lock dance with platform-native lock diagnostics if the
  system moves off IBM i.
- Correct the stale "Cmd 05" references (error 04 text and one inline comment) if the
  program is edited; the add command is Cmd 09.

## 9A. Embedded ERD (Business View)

# School RAS to AP Creation
## Entity Relationship Diagram (Business View)

> **Module:** School RAS to AP Creation (S714; entry CLP SPM729CL calls RPG SPM729)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SPMRPH, SPMRPD, WRKSCH; lookups SSTMST, TBLSTR, SCHUSR, MENUPRF,
> MENUCTL; unused SCHUAL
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
| Refund Payable Header | SPMRPH ("Refund Payable Header", record RSPMRPH) | SPRNUM (batch number) | Primary write target; read for view; status updated after the transaction row is written. Opened update (UF), keyed |
| Refund Payable Detail | SPMRPD ("Refund Payable Detail", record RSPMRPD) | SPRNUM + SPRPIN | One detail item written per payable. Opened output (O), keyed |
| School Transaction | WRKSCH ("School Transaction", record RWRKSCH) | None -- keyless physical file | One transaction row written per payable into the session's private member (override per session). Opened output (O) |
| Student Master | SSTMST ("Student Master File", record RSSTMST) | SSNUMB | Read-only existence validation and three name fields for display-name assembly |
| Store/School Master | TBLSTR ("MMS Store Table", record RTBLSTR) | STRNUM | Read-only school existence validation, school name, and the store/office location-type flag |
| School User Master | SCHUSR ("School User Master", record RSCHUSR) | SCHNUM | Read-only name lookup for the last-updated-by display |
| Menu Profile | MENUPRF (record RMENUPRF) | MENPRF (user profile) | Read-only mapping from signed-on profile to internal user number |
| Menu Control | MENUCTL (record RMENUCTL) | Read on fixed key value 1 | Read-only screen-heading source (centered system name, screen name) |
| User Access Level Control (unused) | SCHUAL ("User Access Level Control", record RSCHUAL) | SCHNUM + STRNUM | Defined in the library but NOT used by this module -- the access check against it is commented out in source and replaced by the SGM527 authority utility |

## 2. ERD Diagrams

### Figure 1 -- School RAS to AP Creation Data Relationships

> **Figure 1 -- School RAS to AP Creation Data Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`. No image is
> generated for this build; the mermaid source below is the authoritative diagram.

```mermaid
erDiagram
    REFUND_PAYABLE_HEADER ||--|{ REFUND_PAYABLE_DETAIL : "batch number SPRNUM - one or more detail items, this program writes exactly one"
    STUDENT_MASTER ||--o{ REFUND_PAYABLE_HEADER : "student number STNUMB"
    STORE_SCHOOL_MASTER ||--o{ REFUND_PAYABLE_HEADER : "school code SPRSTR"
    SCHOOL_USER_MASTER ||--o{ REFUND_PAYABLE_HEADER : "created and updated by user number - name lookup only"
    MENU_PROFILE ||--o{ REFUND_PAYABLE_HEADER : "internal user number stamped by this module"
    STORE_SCHOOL_MASTER ||--o{ SCHOOL_TRANSACTION : "location STRLOC equals school code"
    REFUND_PAYABLE_HEADER ||--o{ SCHOOL_TRANSACTION : "logical reference only - description carries the AP batch number and reference carries the student number"
    REFUND_PAYABLE_HEADER {
        number SPRNUM "Refund Payable Batch Number - key, 8 digits, assigned as highest existing plus one, 1 when file empty"
        number SPRSRC "Refund Payable Source Type - 2 digits, always 54 here, 54 means AFD"
        string SPRSTF "Refund Payable Status - 1 char, written V then finalized to A"
        number STNUMB "Student Number - from screen entry"
        number SPRSTY "Student Type - fixed 1 for records created here"
        number SPRCLN "Class Number - always 0 here"
        number SPRSTR "Store Number, used as school code - from screen entry"
        number SPRCSD "Class Start Date - always 0 here"
        number SPRRAA "Total Refund Payable Amount - the adjustment amount, 7 digits 2 decimals"
        number SPRRPA "Total Refund Pending Amount - always 0 here"
        number SPRRDA "Total Refunded Amount - always 0 here"
        number SPRCDT "Created Date - process date YYYYMMDD"
        number SPRCTI "Created Time - system time HHMMSS"
        number SPRCID "Created By - internal user number"
        number SPRUDT "Updated Date - process date YYYYMMDD"
        number SPRUTI "Updated Time - system time HHMMSS"
        number SPRUID "Updated By - internal user number"
    }
    REFUND_PAYABLE_DETAIL {
        number SPRNUM "Refund Payable Batch Number - key part 1"
        number SPRPIN "Payable Sequence Number - key part 2, always 1 here"
        string SPRTRM "Terminal ID - blank"
        number SPRHNM "Payment Batch Number - 0"
        number SPRIYM "Payable Item Month YYYYMM - process date divided by 100"
        string SPRTYP "Payable Item Type - always C here"
        number SPRITC "Payable Item Code - 0"
        number SPRITA "Payable Item Amount - the adjustment amount"
        number SPRGST "Payable GST Amount - 0"
        number SPRBAL "Payable Balance Amount - the adjustment amount"
        number SPRBGS "Payable GST Balance Amount - 0"
        number SPRQIA "Payable Cheque Request Amount - 0"
        number SPRQGS "Payable Cheque Request GST Amount - 0"
    }
    SCHOOL_TRANSACTION {
        string STRLTP "Location Type Store or Warehouse - copied from the school record flag STRHDO"
        number STRLOC "Location - the school code"
        number STITEM "Item Number - 0"
        number STXTYP "Transaction Type - always 52 here"
        number STRCEN "Transaction Date Century Code - 1 when process year 2000 or later else 0"
        number STXDAT "Transaction Date - low-order six digits of the process date"
        number STRQTY "Transaction Qty - 1"
        number STRRET "Item Amount - the adjustment amount"
        number STRCST "Cost Amount - the adjustment amount"
        string STRDSC "Description - AP number prefix plus the batch number"
        number SGBNUM "Base Number - 0"
        number SGBSBS "Sub-Base Number - 0"
        number SGBCAT "Category Number - 0"
        number SGBSCT "Sub-Category Number - 0"
        string STRREF "Reference Number - the student number"
        number STDAMT "Discount Amount - 0"
        string STSTNM "Staff Number - the internal user number"
        string STFLAG "Processed Flag - blank at creation, P when processed downstream"
        number STPCEN "Date Processed Century Code - 0 at creation"
        number STPDTE "Date Processed - 0 at creation"
        number STPPID "Processed By - 0 at creation"
    }
    STUDENT_MASTER {
        number SSNUMB "Student Number - key, existence validated here"
        string SSFNAM "First Name, Surname, 12 chars - display name part 1"
        string SSLNAM "Middle or Last Name, 16 chars - display name part 2"
        string SSONAM "Last or Maiden Name, 16 chars - display name part 3"
    }
    STORE_SCHOOL_MASTER {
        number STRNUM "Store Number, used as school code - key"
        string STRNAM "Store Name, used as school name - display only"
        string STRHDO "Store S Office O flag - becomes the transaction location type"
    }
    SCHOOL_USER_MASTER {
        number SCHNUM "User Number - key, chained by the header updated-by number"
        string SCHNAM "User Name - shown as Last Updated By"
    }
    MENU_PROFILE {
        string MENPRF "User Profile - key, the signed-on profile name"
        number MENUSR "User Number - the internal user number used everywhere by this module"
    }
```

Menu Control (MENUCTL) is listed in the Entity Overview and Entity Definitions but is
deliberately not drawn: it is a start-up read on fixed key value 1 with no data link to
the transaction entities. SCHUAL (User Access Level Control) is also excluded: its
access-check chain is commented out in source, so the entity plays no part in this
module's data flow.

## 3. Entity Definitions

Field definitions below are taken from the staged physical-file members (all staged
with real content under 01_SOURCE_FILE\_SUBPROGRAMS\ except SCHUSR.pf and MENUCTL.pf,
staged in module folders). The staged SPM729.RPG member contains no D-spec lines, so
program-side field types are reconstructed from these definitions, the display file and
usage.

### 3.1 Refund Payable Header -- SPMRPH (RSPMRPH, UNIQUE, key SPRNUM)

| Field | Type | Decimals | Business meaning (column heading) | Use in this module |
|---|---|---|---|---|
| SPRNUM | 8 | 0 | Refund Payable Batch Number | Key. Assigned as highest existing + 1, or 1 when the file is empty; displayed as AP Batch # |
| SPRSRC | 2 | 0 | Refund Payable Source Type | Written as 54; view path requires 54 (error 03 otherwise) |
| SPRSTF | 1 | - | Refund Payable Status | Written as V; updated to A after the transaction row write succeeds |
| STNUMB | 8 | 0 | Student Number | From the screen student number |
| SPRSTY | 1 | - | Student Type | Written as the screen type code; fixed 1 for records created here |
| SPRCLN | 8 | 0 | Class Number | Written as 0 |
| SPRSTR | 3 | 0 | Store Number | Holds the school code from the screen |
| SPRCSD | 8 | 0 | Class Start Date | Written as 0 |
| SPRRAA | 7 | 2 | Total Refund Payable Amount | The adjustment amount entered on screen 2 |
| SPRRPA | 7 | 2 | Total Refund Pending Amount | Written as 0 |
| SPRRDA | 7 | 2 | Total Refunded Amount | Written as 0 |
| SPRCDT | 8 | 0 | Created Date | Process date (YYYYMMDD) |
| SPRCTI | 6 | 0 | Created Time | System time |
| SPRCID | 5 | 0 | Created By | Internal user number |
| SPRUDT | 8 | 0 | Updated Date | Process date (YYYYMMDD); converted to display order for the view screen |
| SPRUTI | 6 | 0 | Updated Time | System time |
| SPRUID | 5 | 0 | Updated By | Internal user number; chained against SCHUSR for the name display |

### 3.2 Refund Payable Detail -- SPMRPD (RSPMRPD, UNIQUE, key SPRNUM + SPRPIN)

| Field | Type | Decimals | Business meaning | Value written |
|---|---|---|---|---|
| SPRNUM | 8 | 0 | Refund Payable Batch Number | Key part 1 -- the new batch number |
| SPRPIN | 2 | 0 | Payable Sequence Number | Key part 2 -- always 1 |
| SPRTRM | 10 | - | Terminal ID | Blank |
| SPRHNM | 6 | 0 | Payment Batch Number | 0 |
| SPRIYM | 6 | 0 | Payable Item Month YYYYMM | Process date divided by 100 |
| SPRTYP | 1 | - | Payable Item Type | C |
| SPRITC | 6 | 0 | Payable Item Code | 0 |
| SPRITA | 7 | 2 | Payable Item Amount | The adjustment amount |
| SPRGST | 7 | 2 | Payable GST Amount | 0 |
| SPRBAL | 7 | 2 | Payable Balance Amount | The adjustment amount |
| SPRBGS | 7 | 2 | Payable GST Balance Amount | 0 |
| SPRQIA | 7 | 2 | Payable Cheque Request Amount | 0 |
| SPRQGS | 7 | 2 | Payable Cheque Request GST Amount | 0 |

### 3.3 School Transaction -- WRKSCH (RWRKSCH, no key defined)

The physical file carries no key line; rows are written in sequence into the session's
private member and consumed by batch job SPM522JQ.

| Field | Type | Decimals | Business meaning | Value written |
|---|---|---|---|---|
| STRLTP | 1 | - | Location Type - Store/Warehouse | The school record's STRHDO flag |
| STRLOC | 3 | 0 | Location | The school code |
| STITEM | 6 | 0 | Item Number | 0 |
| STXTYP | 2 | 0 | Transaction Type | 52 (meaning of the code not defined in staged source) |
| STRCEN | 1 | 0 | Transaction Date Century Code | 1 when process year is 2000 or later, else 0 |
| STXDAT | 6 | 0 | Transaction Date | Low-order six digits of the process date |
| STRQTY | 7 | 0 | Transaction Qty | 1 |
| STRRET | 9 | 2 | Item Amount | The adjustment amount |
| STRCST | 9 | 3 | Cost Amount | The adjustment amount |
| STRDSC | 40 | - | Description | "AP # " text at positions 1-5, batch number right-justified at positions 7-16 |
| SGBNUM | 3 | 0 | Base Number | 0 |
| SGBSBS | 3 | 0 | Sub-Base Number | 0 |
| SGBCAT | 3 | 0 | Category Number | 0 |
| SGBSCT | 3 | 0 | Sub-Category Number | 0 |
| STRREF | 10 | - | Reference Number | The student number |
| STDAMT | 9 | 2 | Discount Amount | 0 |
| STSTNM | 6 | - | Staff Number | The internal user number |
| STFLAG | 1 | - | P - Processed | Blank at creation |
| STPCEN | 1 | 0 | Date Processed Century Code | 0 at creation |
| STPDTE | 6 | 0 | Date Processed | 0 at creation |
| STPPID | 5 | 0 | Processed By | 0 at creation |

### 3.4 Student Master -- SSTMST (RSSTMST, UNIQUE, key SSNUMB)

Staged in full; this module references only the key and the three name fields:
SSNUMB (Student Number, key), SSFNAM (First Name (Surname), 12), SSLNAM (Middle or Last
Name, 16), SSONAM (Last or Maiden Name, 16). The three name fields are passed to the
name formatting utility (ARR004) which assembles the 40-character display name. All
other Student Master fields (address, contact, demographic, registration and audit
fields) are untouched by this module.

### 3.5 Store/School Master -- TBLSTR (RTBLSTR, "MMS Store Table", UNIQUE, key STRNUM)

Staged in full; this module references: STRNUM (Store Number, key -- chained by the
school code), STRNAM (Store Name -- displayed as the school name), STRHDO (Store(S)
Office(O) flag -- becomes the transaction row location type). The file carries the full
store master layout (address, tax, POS, commission and allocation fields); none of the
remaining fields is referenced by this module.

### 3.6 School User Master -- SCHUSR (RSCHUSR, UNIQUE, key SCHNUM)

Referenced fields: SCHNUM (User Number, key -- chained by the header's updated-by
number), SCHNAM (User Name -- displayed as Last Updated By). Staged under
01_SOURCE_FILE\04_School_Fee_Term_Table\SCHUSR.pf.

### 3.7 Menu Profile -- MENUPRF (RMENUPRF, UNIQUE, key MENPRF)

Referenced fields: MENPRF (USER PROFILE, key -- the signed-on profile name from the job
data structure), MENUSR (USER NUMBER -- becomes the internal user number; zero when no
profile record exists). The file also holds default menu, job description, output queue,
user override job queue and default company fields -- none referenced here.

### 3.8 Menu Control -- MENUCTL (RMENUCTL)

Referenced fields: CTLCTR (SYSTEM NAME CENTERED, 40) and CTLSCR (SCREEN NAME, 78) --
displayed as screen headings on both screens. The record is read on fixed key value 1;
the result is not tested. The key field definition was not confirmed from the staged
excerpt -- "Unable to determine from source code." Staged copies exist under
01_SOURCE_FILE\_SUBPROGRAMS\ and module folders.

### 3.9 User Access Level Control -- SCHUAL (RSCHUAL, "User Access Level Control",
### UNIQUE, key SCHNUM + STRNUM) -- NOT USED

Layout (staged, 01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf): SCHNUM (User Number), STRNUM
(Store Number), SCHALN (User Access Level), SCHDFS (Default Flag). The program's F-spec
for SCHUAL and its chain against the user/school key pair are commented out in source
(change marker 10022); the SGM527 authority utility replaced the direct check. The
entity is documented for completeness only -- it plays no part in this module's data
flow.

## 4. Relationship Descriptions

1. **Refund Payable Header to Refund Payable Detail (identifying, by convention):**
   every detail row carries the header's batch number (SPRNUM) as its first key part.
   This program writes exactly one detail item (sequence 1) per header. The link is a
   value link; IBM i physical files carry no referential-integrity constraint.
2. **Student Master to Header:** the header's student number (STNUMB) holds the student
   master key (SSNUMB). Existence is validated at entry time; the master is never
   modified.
3. **Store/School Master to Header:** the header's store number field (SPRSTR) holds
   the school code, i.e. the TBLSTR key (STRNUM). Existence is validated at entry time;
   the table is never modified.
4. **School User Master to Header:** the header's created-by/updated-by user numbers are
   chained against SCHNUM to obtain the Last Updated By name. Name lookup only; the
   user master is never modified.
5. **Menu Profile to Header (and to everything else):** the internal user number from
   MENUSR is stamped into the header created/updated-by fields and the transaction row
   staff number. Value-level link only.
6. **Store/School Master to School Transaction:** the transaction row location (STRLOC)
   holds the school code; the row's location type (STRLTP) is copied from the school
   record's store/office flag (STRHDO).
7. **Header to School Transaction (logical, not enforced):** the transaction row carries
   no batch-number key field. The linkage is by convention: the description holds the
   AP batch number text ("AP # " plus number) and the reference field holds the student
   number. Downstream batch processing must resolve the linkage from these fields.

## 5. Key Design Notes

1. **Work-member pattern for WRKSCH:** WRKSCH is keyless. Each session creates a unique
   member (MBRGET + ADDMBR), overrides the file to it (OVRDBF), writes its transaction
   rows into it, and hands the member to batch job SPM522JQ, which overrides the same
   member name before calling SPM522. On a normal exit the member's contents are
   deleted (ZAPMBR). Row order within a member equals write order.
2. **Batch number assignment:** position at the highest header record (SETGT with the
   high-value key) and read backwards (READP); if end-of-file is hit first, start at 1.
   The source shows no record lock or allocation around the assignment, so two
   concurrent sessions could in principle receive the same batch number -- noted as a
   design risk, not as an observed fault.
3. **File open modes:** SPMRPH is opened update (UF) because the status is finalized
   after the transaction row write; SPMRPD and WRKSCH are opened output (O) -- write
   only. All read-only lookups (MENUPRF, MENUCTL, SCHUSR, TBLSTR, SSTMST) are opened
   input.
4. **Date conventions:** header dates are stored as 8-digit process dates (YYYYMMDD);
   the transaction row stores the low-order six digits plus a separate century flag;
   the view screen converts the header's updated date from stored order to
   day/month/year order for display.
5. **Status lifecycle:** V at write, A after the transaction row write succeeds; a
   write failure leaves the header at V with error 11 on screen. The business meaning
   of V and A comes from the TBLF04 payable-status table whose contents are not staged
   -- "Unable to determine from source code."
6. **No D-specs in the staged RPG member:** a staging artifact. All program-side field
   names, lengths and types in this document are reconstructed from the physical-file
   definitions, the display file and operator usage.

## 6. Known Gaps and Migration Notes

1. SCHUAL is defined and staged but unused in this module (commented-out chain); the
   SGM527 authority utility is the live check. Do not "restore" the SCHUAL chain
   without business confirmation.
2. TBLF04 table contents (source-type, payable-status and student-type descriptions)
   are not staged; description text shown on screen 2 cannot be reproduced from staged
   source.
3. WRKSCH rows have no key and no uniqueness constraint; the batch consumer (SPM522,
   not staged) owns deduplication and processing semantics -- "Unable to determine from
   source code."
4. MENU16 resolves job queues from the OPTIONS table (staged: key CTLQS# question
   number; CTLQAL alpha value carries the queue name); option 9325 is the transaction
   queue (CLP comment: STRJOBQ). The OPTIONS table contents are live-library data.
5. The MENUCTL key field is not confirmed from the staged excerpt.
6. Migration note: the member handoff (WRKSCH member name passed to SPM522JQ) is the
   integration contract; any re-platform must either preserve it or replace it with an
   explicit queue of transaction rows.

## 7. Diagram File Index

| Figure | File | Status | Mermaid Source Location |
|---|---|---|---|
| Figure 1 -- ERD | diagrams/fig4_erd.jpg | Not generated for this build -- mermaid source below/section 2 is authoritative | Section 2 of this document; embedded in the Complete Functional Specification section 9A |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source under Business View v2 and batch S601_S765 build instructions |

## 10. Validation Rules

| Seq | Screen / mode | Field (business term) | Rule | Error | Source lines |
|---|---|---|---|---|---|
| 1 | 1 | AP Batch # | Required on Cmd 07 | 01 | 101-104 |
| 2 | 1 | AP Batch # | Must exist in SPMRPH | 02 | 106-118 |
| 3 | 1 | AP Batch # | Source type must be 54 | 03 | 107-112 |
| 4 | 2 add | Student # | Required | 05 | 318-321 |
| 5 | 2 add | Student # | Must exist in SSTMST | 06 | 323-336 |
| 6 | 2 add | School | Required (non-zero) | 07 | 341-344 |
| 7 | 2 add | School | Must exist in TBLSTR | 08 | 346-352 |
| 8 | 2 add | School | SGM527 authority must return Y | 09 | 355-364 |
| 9 | 2 add | Adjust Amount | Must not be zero | 10 | 369-373 |
| 10 | 2 add | Transaction row | WRKSCH write must succeed | 11 | 464-469 |

Validation order is the source order; the first failure redisplays screen 2 with the
offending field highlighted (student, school or amount). Error 04 is not a field
validation: it is the lock-screen instruction text used when the header re-retrieval
fails.

## 11. Business Objects

- **Payable**: a Refund Payable Header (batch number, source 54, status, student,
  student type, school, adjustment amount, audit stamps) plus exactly one detail item
  (type C, amount, balance, zero GST/cheque-request amounts).
- **Transaction row**: one School Transaction record per payable, carrying the school
  location and type, transaction type 52, the amount, the AP batch description, the
  student reference and the creating staff number; created unprocessed.
- **Student reference**: the Student Master supplies existence validation and the three
  name fields assembled for display.
- **School reference**: the Store/School table supplies existence validation, the school
  name and the store/office location-type flag.
- **User identity**: the menu profile maps the signed-on profile to the internal user
  number used for authority checks and audit stamps.

## 12. Database Analysis

| File | Record | Access | Keys | Usage |
|---|---|---|---|---|
| SPMRPH | RSPMRPH (Refund Payable Header) | UF, keyed | SPRNUM | Chain for view (96/98/99 indicators); SETGT+READP for numbering; WRITE new header; UPDATE status V to A |
| SPMRPD | RSPMRPD (Refund Payable Detail) | O, keyed | SPRNUM, SPRPIN | WRITE one detail item per payable |
| WRKSCH | RWRKSCH (School Transaction) | O, overridden to session member | none (keyless) | WRITE one transaction row per payable |
| MENUPRF | RMENUPRF | IF, keyed | MENPRF | Chain by profile name for the user number |
| MENUCTL | RMENUCTL | IF (UC open), keyed | read on fixed key 1 | Screen headings |
| SCHUSR | RSCHUSR | IF, keyed | SCHNUM | Chain by updated-by number for the name |
| TBLSTR | RTBLSTR | IF, keyed | STRNUM | Chain by school code for name and location type |
| SSTMST | RSSTMST | IF, keyed | SSNUMB | Chain by student number for validation and name parts |
| SCHUAL | RSCHUAL | -- | -- | Not used (F-spec and chain commented out) |

Description lookups go through TBLF04 (tables SZASRC source type, SPRSTF payable
status, STTYPE student type); the table contents are not staged.

### 12.5 ERD

The full entity-relationship analysis is embedded in section 9A (Embedded ERD) and
exists as the standalone document SPM729-ERD.md. Figure 4 (diagrams/fig4_erd.jpg) is to
be rendered separately from that source.

## 13. Data Flow

1. Signed-on profile -> MENUPRF -> internal user number.
2. Screen date -> DAT508 display; DAT507 -> process date used for every stamp.
3. Screen 1 batch number -> SPMRPH chain -> view population (TBLF04 descriptions,
   SSTMST + ARR004 name, TBLSTR name, SCHUSR updater name, DAT507 date conversion).
4. Add-mode entries (student, school, amount) -> validations (SSTMST, TBLSTR, SGM527)
   -> batch number assignment -> SPMRPH write (V) -> SPMRPD write -> WRKSCH member row
   write -> SPMRPH status update (A).
5. Exit key KG -> CLP: MENU16(9325) -> job queue -> SBMJOB SPM522JQ(member).
6. SPM522JQ: OVRDBF WRKSCH member -> SPM522 (SCHAUD/SPMAUD per comments) -> MENU16
   queue -> SBMJOB SCH509JQ(member, N) (income analysis to SCHDET per comments).
7. Exit key KA -> CLP: ZAPMBR member contents -> end.

## 14. User Interface Analysis

### 14.1 SCRN1 -- AP Batch entry ("SPM729-1")

| Screen label | Content | Mode | Notes |
|---|---|---|---|
| (heading line 1) | Centered system name from MENUCTL | Output | Record key 1 |
| (title line 2) | "School RAS To AP Creation" | Constant | Plus Date/Time at right |
| AP Batch #...: | Batch number | Entry | Dash-edited numeric, 8 digits |
| (error line) | Error message text | Output | 60-char error table |
| (command lines) | Cmd 01 = Return; Cmd 02 = Search AP Batch; Cmd 07 = Accept; Cmd 09 = Add Rec; Roll keys to Page | Constant | Keys F01/F02/F07/F09 |

Field highlighting: the batch number field is highlighted when errors 01/02/03 fire.

### 14.2 SCRN2 -- payable detail ("SPM729-2")

| Screen label | Content | Mode | Notes |
|---|---|---|---|
| Source Code......: | Source code + description | Output both | Description via TBLF04 SZASRC |
| Payable Status...: | Status + description | Output both | Description via TBLF04 SPRSTF |
| Student #........: | Student number | Entry (add) / output value (view) | Name shown at right, 40 chars |
| Student Type.....: | Type code + description | Output both | Fixed 1 for new payables; TBLF04 STTYPE |
| School...........: | School code | Entry (add) / output value (view) | Name shown at right, 30 chars |
| Adjust Amount....: | Adjustment amount | Entry (add) / output value (view) | Currency-edited, 7 digits 2 decimals |
| AP Batch #.......: | Batch number | Output (view only) | Hidden in add mode |
| Last Updated By..: | User number + name | Output (view only) | Name via SCHUSR |
| Last Updated Date: | Date + time | Output (view only) | Date converted for display |
| (error line) | Error message text | Output | 60-char error table |

Commands: Cmd 01 = Return always active. In add mode only: Cmd 02 = Search Student,
Cmd 03 = Search School, Cmd 07 = Accept. In view mode only Cmd 01 is active; entry
fields are protected.

Field highlighting (add mode): student errors 05/06 highlight the student field; school
errors 07/08/09 highlight the school field; amount error 10 highlights the amount
field. The transaction-row write error (11) highlights the entry fields collectively
before returning to screen 2.

### 14.3 Technical field mapping (for traceability)

| DSPF field | Business term | Format | Mode |
|---|---|---|---|
| WPRNUM | AP Batch number | 8Y 0, B (screen 1), O (screen 2, view only) | Entry / display |
| ERROR | Error line | 60A output | -- |
| CTLCTR / CTLSCR | Screen headings | 40A / 78A output | -- |
| SCDATE | Screen date | 8Y 0 output | -- |
| WPRSRC / WPRSRT | Source code / description | 2Y 0 / 35A output | -- |
| WPRSTF / WPRSTT | Payable status / description | 1A / 35A output | -- |
| WTNUMB / WTNAME | Student number / name | 8Y 0 B / 40A output | Entry (add) |
| WPRSTY / WPTYPE | Student type / description | 1A / 35A output | -- |
| WPRSTR / WTRNAM | School code / name | 3Y 0 B / 30A output | Entry (add) |
| WPRRAA | Adjustment amount | 7Y 2 B, currency edit | Entry (add) |
| WPRUID / WPRUIT | Last updated by number / name | 5Y 0 / 30A output | View only |
| VPRUDT / WPRUTI | Last updated date / time | 8Y 0 / 6Y 0 output | View only |

## 15. Reports

None. The module has no printer file and produces no printed output; its outputs are
database records (SPMRPH, SPMRPD) and the WRKSCH work member row consumed by batch.

## 16. External Interfaces

Programs called (with availability):

| Program | Caller | Purpose | Availability |
|---|---|---|---|
| MBRGET / ADDMBR / ZAPMBR | SPM729CL | Work member create / add / delete | Available (full source staged) |
| MENU16 | SPM729CL, SPM522JQ | OPTIONS-table queue lookup (option 9325) | Available (staged, SST930 folder) |
| SPM522JQ | SBMJOB from SPM729CL | Batch processing of the member | Available (staged CLP) |
| SPM522 | SPM522JQ | CREATE SCHOOL AUDIT RECORDS (SCHAUD/SPMAUD per comments) | Not found |
| SCH509JQ | SBMJOB from SPM522JQ | CREATE INCOME ANALYSIS TO SCHDET (per comments) | Not found |
| DAT508 | SPM729 | Screen date with century | Available (CTLSRC) |
| DAT507 | SPM729 | Date order conversion | Available (CTLSRC) |
| TBLF04 | SPM729 | Table description lookup | Available (MMSRC) |
| ARR004 | SPM729 | 40-char display-name assembly | Available (staged) |
| SPM671 | SPM729 | School AP Enquiry (screen 1 Cmd 02) | Available (staged) |
| SST501 | SPM729 | Student search (screen 2 Cmd 02) | Available (SCSRC); staged member is a placeholder -- internals unable to determine from source code |
| SGM526 | SPM729 | School search (screen 2 Cmd 03) | Available (SCSRC); staged member is a placeholder -- internals unable to determine from source code |
| SGM527 | SPM729 | School access authority check | Available (staged) |
| DEV500 | SPM729 | Record-lock message screen | Available (CTLSRC; staged) |
| DEV504CL | DEV500 | Job-log display (DSPJOBLOG) | Available (staged) |

Database files: see section 12.

## 17. Error Handling

- Error table: 11 messages, 60 characters each, keyed 01-11 (source lines 479-490;
  the E-type table line is at line 22). Messages are moved to the screen error line and
  the offending field highlighted; the screen redisplays.
- Lock handling: DEV500 with program name SPM729, file name SPMRPH, cancel allowed,
  instruction text = error 04. Cancel returns to screen 1; the job-log key runs
  DEV504CL; any other key retries the header retrieval (loop).
- I-O errors: only the WRKSCH row write carries an explicit I-O error indicator; its
  failure produces error 11 and skips the status finalisation. The header and detail
  writes carry no I-O error indicators in the staged source (a file error there would
  surface through the job log -- unable to determine any handling from source code).
- Search programs (SST501, SGM526): a zero return means cancel; the screen redisplays
  unchanged.

## 18. Security

- Module access: menu authority and IBM i object authority only. No SGM580, no GETUSR
  in the entry CLP (family-outlier pattern, documented as found; no auth program is
  claimed).
- Identity: signed-on profile -> MENUPRF -> internal user number (zero when no profile
  record exists).
- School access: SGM527 (user number + school code -> Y/N) must return Y before a
  payable is saved; error 09 otherwise. Active since the 100212 change (10 Feb 2012);
  the SCHUAL direct check is commented out.
- Audit: created/updated date, time and user number on every header; staff number and
  unprocessed flag on every transaction row.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
    MENU[Application menu option 714] --> CLP[Entry CLP SPM729CL]
    CLP --> MBRGET[MBRGET work member name]
    CLP --> ADDMBR[ADDMBR add member to WRKSCH]
    CLP --> RPG[Interactive RPG SPM729]
    RPG --> DAT508[DAT508 screen date]
    RPG --> DAT507[DAT507 date conversion]
    RPG --> TBLF04[TBLF04 table descriptions]
    RPG --> ARR004[ARR004 name assembly]
    RPG --> SPM671[SPM671 AP enquiry - screen 1 Cmd 02]
    RPG --> SST501[SST501 student search - screen 2 Cmd 02]
    RPG --> SGM526[SGM526 school search - screen 2 Cmd 03]
    RPG --> SGM527[SGM527 school authority check]
    RPG --> DEV500[DEV500 record lock screen]
    DEV500 --> DEV504CL[DEV504CL job log display]
    CLP --> MENU16[MENU16 option 9325 queue lookup]
    CLP --> ZAPMBR[ZAPMBR delete member contents]
    CLP --> SBM[SBMJOB SPM522JQ to resolved queue]
    SBM --> BATCH[Batch CLP SPM522JQ]
    BATCH --> SPM522[SPM522 school audit records - not staged]
    BATCH --> MENU16B[MENU16 queue lookup]
    BATCH --> SCH509[SCH509JQ income analysis - not staged]
```

## 20. Component Dependency Diagram

```mermaid
flowchart TD
    CLPF[Entry CLP SPM729CL] --> RPG[Interactive RPG SPM729]
    DSPF[Display file SPM729FM] --> RPG
    RPG --> SPMRPH[Refund Payable Header SPMRPH]
    RPG --> SPMRPD[Refund Payable Detail SPMRPD]
    RPG --> WRKSCHM[School Transaction work member WRKSCH]
    RPG --> LOOKUPS[Lookups SSTMST TBLSTR SCHUSR MENUPRF MENUCTL]
    RPG --> UTILS[Utilities DAT507 DAT508 TBLF04 ARR004 SGM527 DEV500 SPM671 SST501 SGM526]
    CLPF --> QUEUE[Transaction job queue via MENU16 option 9325]
    QUEUE --> BATCH[Batch job SPM522JQ]
    BATCH --> SPM522X[SPM522 - not staged]
    BATCH --> SCH509X[SCH509JQ - not staged]
```

## 21. Logical Architecture

- Presentation: display file SPM729FM (two formats, mode-gated fields and commands).
- Control: CLP SPM729CL (member lifecycle, program call, exit-key dispatch, batch
  handoff).
- Transaction logic: RPG SPM729 (OPM, fixed format; screen loops, validation, file
  writes, description lookups).
- Data: SPMRPH / SPMRPD (payable records, written immediately), WRKSCH member (audit
  rows, batch-consumed), read-only masters and tables.
- Authority: menu + IBM i object authority (module), SGM527 (school level), MENUPRF
  (identity mapping).
- Batch integration: work-member handoff to SPM522JQ (SPM522 then SCH509JQ).

## 22. Diagram Index

| Figure | Description | Mermaid source | Image |
|---|---|---|---|
| Figure 1 | Session process flow | Section 5 (also in the embedded Business Rules Wiki) | diagrams/fig1_process_flow.jpg -- not generated for this build |
| Figure 2 | Component dependencies | Section 20 | diagrams/fig2_component_graph.jpg -- not generated for this build |
| Figure 3 | Program call hierarchy | Section 19 | diagrams/fig3_call_hierarchy.jpg -- not generated for this build |
| Figure 4 | Entity relationship diagram | Section 9A (embedded ERD) and SPM729-ERD.md | diagrams/fig4_erd.jpg -- not generated for this build |

## 23. Technical Observations

1. **No D-specs in the staged SPM729.RPG** (zero D-spec lines). Working-field
   definitions are absent; field names, lengths and types were reconstructed from the
   physical-file definitions, the display file and usage. Staging artifact, not a
   source defect.
2. **Column-7 ground truth:** 490 lines; 81 comment lines (column 7 = '*'); 0 lines
   with column 7 = '-'. No commented-out code marked with '-' exists, so the
   modification-history dash rule has no entries. The commented-out SCHUAL F-spec
   (line 15) and the SCHUAL chain (lines 353-354, 365) use column 7 = '*' or the
   change-marker convention and are noted in the modification history regardless.
   Change markers 100212 and 10022 in columns 1-6 with blank column 7 mark ACTIVE code.
3. **Header re-retrieval indicator ambiguity (line 141):** the chain carries the
   two-indicator result field 99/98; the lock-handler block is guarded by 98, the
   populate block by N99 (comment: "If rec was found") and the defaults block by
   99+51 (comment: "If new rec"). The single-indicator chains elsewhere in the program
   follow the error-table semantics (indicator set = record not found), and the
   populate/defaults blocks follow the author's comments, but the exact wiring of the
   98-guarded lock branch versus the found/new branches cannot be fully resolved from
   the staged source: "Unable to determine from source code." The DEV500 handler call
   itself and its parameters are fully documented.
4. **Malformed PARM line (line 284):** the student-search call shows
   "PARM WTNUMB    ZTNUMB  80" merged on one line. Per the surrounding logic the
   intended parameters are the current student number (in) and the search result (out);
   flagged as a staged-member anomaly.
5. **Unused enquiry output (lines 84-88):** the screen 1 Cmd 02 call zeroes the student
   number field before calling SPM671 and never uses it afterwards; no value from the
   enquiry is consumed.
6. **Stale "Cmd 05" references:** error 04's text and the inline comment at line 93
   refer to Cmd 05, but the display file defines Cmd 09 as the add command and no
   Cmd 05 exists on either screen.
7. **Indicator 22 (line 467):** the transaction-row write error handler sets
   indicators 21, 22 and 23; the display file references only 21 (student), 23 (school)
   and 24 (amount). Indicator 22 is unreferenced (harmless).
8. **Question marks in sequence areas:** several comment lines carry '?' in columns
   1-5 (for example lines 161, 313). Extraction artifact; columns 1-5 are ignored by
   the compiler, no semantic impact.
9. **CLP loop after batch submission:** SPM729CL's GOTO START after SBMJOB creates the
   next work member and session immediately -- the user lands on screen 1 of a fresh
   cycle without an intermediate exit. Documented behaviour; flagged as a
   user-surprise risk.
10. **TERMID unreferenced:** the job data structure terminal-id field (positions
    244-253) is defined but never used in the logic.
11. **E-type table line (line 22):** a legacy "E"-type line (ERR, 1, 20, 60, "ERROR
    MESSAGES") accompanies the 11 message rows at lines 480-490. The table's D-spec
    definition is not present in the staged member (see item 1); message access is via
    array references ERR,1 to ERR,11.
12. **DSPF REF parameter:** SPM729FM carries REF(*LIBL/TBLBYR); its purpose in this
    module is not determinable from the staged source.
13. **Concurrency risk on numbering:** no record lock or allocation surrounds the
    highest-plus-one batch number assignment; concurrent sessions could collide in
    principle. Noted as a design risk observed from the source.
14. **Batch number display quirk:** SCRN2 shows the AP Batch number and the
    last-updated fields only in view mode; in add mode the batch number is not yet
    assigned. Normal design, noted for completeness.
15. **SPM522JQ clear-file flag:** the batch CLP fixes the clear-file parameter at 'N'
    (declared default); the flag's consumption inside SCH509JQ is not staged --
    "Unable to determine from source code."

## Appendix A: Dependency Inventory

| Dependency | Type | Availability | Notes |
|---|---|---|---|
| SPM729 | RPG program | Available | Staged: 01_SOURCE_FILE\SPM729CL_School_RAS_to_AP_Creation\SPM729.RPG (490 lines) |
| SPM729CL | CLP | Available | Staged, same folder (51 lines) |
| SPM729FM | DSPF | Available | Staged, same folder (145 lines) |
| DAT507 | Shared utility | Available (CTLSRC) | Date conversion; also staged in _SUBPROGRAMS |
| DAT508 | Shared utility | Available (CTLSRC) | Screen date with century |
| DEV500 | Shared utility | Available (CTLSRC) | Record-lock screen; staged in _SUBPROGRAMS |
| MENUCTL | Database file | Available (CTLSRC) | Screen headings; staged copies in _SUBPROGRAMS and module folders |
| MENUPRF | Database file | Available (CTLSRC) | Profile-to-user-number mapping; staged in _SUBPROGRAMS |
| TBLF04 | Shared utility | Available (MMSRC) | Table description lookups (SZASRC, SPRSTF, STTYPE) |
| TBLSTR | Database file | Available (MMSRC) | School/store master; staged in _SUBPROGRAMS |
| SGM580 | Auth utility | Available (MMSRC) | NOT called by this module -- auth deviation, documented as found |
| GETUSR | Auth utility | Not called | NOT called by this module -- auth deviation |
| MBRGET / ADDMBR / ZAPMBR | JDA family programs | Available | Full source staged in _SUBPROGRAMS |
| SPMRPH | PF | Available | Staged in _SUBPROGRAMS; Refund Payable Header |
| SPMRPD | PF | Available | Staged in _SUBPROGRAMS; Refund Payable Detail |
| WRKSCH | PF | Available | Staged in _SUBPROGRAMS; School Transaction (keyless, member work file) |
| SSTMST | PF | Available | Staged in _SUBPROGRAMS; Student Master |
| SCHUSR | PF | Available | Staged: 01_SOURCE_FILE\04_School_Fee_Term_Table\SCHUSR.pf; School User Master |
| SCHUAL | PF | Available (unused) | Staged in _SUBPROGRAMS; access chain commented out in source |
| OPTIONS | PF | Available | Staged in _SUBPROGRAMS; MENU16 lookup table (queue names by option number) |
| SPM671 | RPG program | Available | Staged: 01_SOURCE_FILE\SPM671_School_AP_Enquiry\; School AP Enquiry |
| ARR004 | Utility | Available | Staged in _SUBPROGRAMS; name assembly |
| SGM527 | Utility | Available | Staged in _SUBPROGRAMS; school access authority check |
| SST501 | Utility | Available (SCSRC) | Staged member is a placeholder -- internals unable to determine from source code |
| SGM526 | Utility | Available (SCSRC) | Staged member is a placeholder -- internals unable to determine from source code |
| MENU16 | Utility | Available | Staged: SST930 module folder; chains OPTIONS by option number, returns the alpha-value queue name |
| DEV504CL | CLP | Available | Staged in _SUBPROGRAMS; runs DSPJOBLOG |
| SPM522JQ | Batch CLP | Available | Staged in _SUBPROGRAMS; OVRDBF + CALL SPM522 + SBMJOB SCH509JQ |
| SPM522 | Batch program | Not found | Called by SPM522JQ; not staged -- internals unable to determine from source code |
| SCH509JQ | Batch CLP | Not found | Submitted by SPM522JQ; not staged -- internals unable to determine from source code |

## Appendix B: Source Code Listing

Staged sources: SPM729.RPG (490 lines), SPM729CL.CLP (51 lines), SPM729FM.DSPF (145
lines) at 01_SOURCE_FILE\SPM729CL_School_RAS_to_AP_Creation\. Full listings are not
reproduced here; the analysis above is line-referenced throughout.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source under Business View v2 and batch S601_S765 build instructions |

## Appendix D: Program Call Matrix

| Caller | Callee | Type | Condition |
|---|---|---|---|
| Menu S714 | SPM729CL | CLP call | Option selected |
| SPM729CL | MBRGET | Program call | Session start |
| SPM729CL | ADDMBR | Program call | Session start |
| SPM729CL | SPM729 | Program call, PARM KEY1 | Session start |
| SPM729CL | ZAPMBR | Program call | Exit key KA |
| SPM729CL | MENU16 | Program call, option 9325 | Exit key KG |
| SPM729CL | SPM522JQ | SBMJOB to resolved queue | Exit key KG |
| SPM729 | DAT508 | Call | Initialisation |
| SPM729 | DAT507 | Call | Initialisation; view-mode date conversion |
| SPM729 | TBLF04 | Call | Description lookups (source, status, type) |
| SPM729 | ARR004 | Call | Name assembly (existing student or search result) |
| SPM729 | SPM671 | Call | Screen 1 Cmd 02 |
| SPM729 | SST501 | Call | Screen 2 Cmd 02 (add mode) |
| SPM729 | SGM526 | Call | Screen 2 Cmd 03 (add mode) |
| SPM729 | SGM527 | Call | Add-mode accept, school authority |
| SPM729 | DEV500 | Call | Header re-retrieval failure |
| DEV500 | DEV504CL | Call | Lock screen job-log key |
| SPM522JQ | SPM522 | Call | Batch, after WRKSCH override |
| SPM522JQ | MENU16 | Call | Batch, queue lookup (option 9325) |
| SPM522JQ | SCH509JQ | SBMJOB | Batch, with member name and clear-file flag N |
