# SST955 -- To Inform GIRO Deduction Fail
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A.2 (and 12.2) |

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

**To Inform GIRO Deduction Fail** (menu S616) allows an authorised school
administration user to send an SMS to the students (or their parents/guardians) whose
bank GIRO fee deduction failed in the latest GIRO submission batch and who still have
an active outstanding balance. The user picks the school (typed or searched within the
authorised schools) and the school contact that signs the message, reviews the
system-built recipient list (each row showing the mobile number that will be used and
its source), selects the recipients, and accepts. The accepted batch (per-student
detail plus per-student message text) is written to temporary work files and handed to
the shared SMS sender program by the controller.

The message wording comes from a fixed SMS template (number 24, hardcoded) and quotes
the GIRO admin charge (school admin fee plus GST) together with the bank deduction
month and year. All SMS sent are logged, and the user is reminded on screen that they
are responsible for the message contents.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST955CL.CLP | 52 | Controller: auth, work-file setup, call chain, cleanup |
| SST955.RPG | 885 | Main program: entry screen, validation, recipient list, batch build |
| SST955FM.DSPF | 175 | Display file: SCRN1 (entry), SCRN2 (list control), SCRN3 (subfile), SCRN4 (exit control) |

Source header history: RPG written 16/08/2012 (JANICE TAY); 07/12/2022 TAYLH "Chg
read from *STHHY for household HP#"; 18/12/2024 TAYLH "Chg msg text request by
EDU/MD -- If age < household limit will send to Parent or guardian"; header note
"Hard code message template number 24". CLP header: 03/01/2025 TAYLH "Amend logic".

### 1.2 Scope

In scope: the controller call chain, entry and list screens, all validations,
recipient list build rules, phone-number selection rules, SMS balance check, work-file
batch build, and the hand-off to the SMS sender.
Out of scope / not traceable: the internal behaviour of SST895 (SMS sender), SST862
(contact selection), SPM929 (submission update), CHKMBL (mobile check), DAT509 (month
description) and the work-file member utilities (MBRGET/ADDMBR/ADDLFMBR/ZAPMBR, staged
stubs only) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SST955CL (CLP, controller)

1. Retrieves the signed-in user profile (RTVUSRPRF).
2. Calls SGM580 with group 'SCH', the user profile, minimum level 1 (MINLVL variable
   initialised to 1), and program name 'SST955'. On a non-'OK' cancel code the program
   jumps to ENDALL and ends.
3. Creates a session work-file member (MBRGET), adds members to WRKLBL and WRKFIL
   (ADDMBR x2), adds a logical member WRKLBLL1 over WRKLBL (ADDLFMBR), and overrides
   all three files to the member with SHARE(*YES).
4. Calls SST955 with nine parameters: internal user number, school number, message
   source, message type, reference type, school, message text 1 (256), message text 2
   (203), and a two-character cancel code (returned).
5. If SST955 returns 'OK', calls SST895 with the message header fields (source, type,
   school, reference, and the two message text fields) so the accepted batch in the
   overridden work files is sent.
6. Removes all file overrides (DLTOVR *ALL) and zaps the three work-file members
   (ZAPMBR x3), then ends.

### 2.2 SST955 (RPG, main program)

A fixed-format OPM display program. It:

- initialises the message header fields (source '3 ' = by others, type 'SCH' = from
  school, reference 'C' = student), loads control values (menu control record, system
  options 0183/8220/7503, system date via DAT508, GST rate via GETGST, fixed template
  24, GIRO admin charge amount, latest GIRO submission batch);
- runs the entry screen loop (SCRN1) with all input validation (sections 3.1, 6, 10);
- builds the recipient list into subfile SCRN3 (subroutine LDSFLE);
- on acceptance builds the review screen (SCRN2 + SCRN3), validates the selection, and
  on final Accept (Cmd07) writes per-student records to WRKLBL and WRKFIL and returns
  'OK'.

Subroutines: LDSFLE (load recipient subfile), CHKOS (active outstanding check),
GETPHN (default single school contact), GETMST (student master info + phone
resolution), INTDTL (initialise subfile row), GETHHY (household phone from SSTHHYL1),
GETTYP (household relationship label).

### 2.3 SST955FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: school #, school name, bank deduction date, school contact #, name appeared in SMS, template preview, error line. Keys: Cmd01 (Return), Cmd02 (Search School), Cmd03 (School Contact#, after school found), Cmd07 (Accept) |
| SCRN3 | Subfile (SFLSIZ 9 / SFLPAG 8): Sel (X/I/S/blank), student #, student name, class start date, class end date, mobile phone, phone from |
| SCRN2 | Subfile control (overlay): bank deduction date, school #/name, message preview, Sel legend ("I-GIRO Submitted S-O/S X-Sel Rec"). Keys: Cmd01 (Return), Cmd07 (Accept, when list present), Roll keys |
| SCRN4 | Exit control screen shown behind the list screen (Return / Accept / Roll hints, error line) |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the template message preview, and input
fields: school number, school name, bank deduction date, school contact number, and
the name that appears in the SMS. A notice states that all SMS sent are logged and
that the user is responsible for the message contents.

Before the first display, the program (one-time):

- loads template 24 (must exist; no active-status check in the staged source);
- computes the GIRO admin charge amount: the annual admin-fee master is chained by the
  current system year -- if a current-year record exists the fee used is zero,
  otherwise the standard admin fee; GST (rate fetched for the GST code in system
  option 7503) is added and the result is formatted as dollars.cents into the message
  amount slot;
- finds the latest GIRO submission batch (highest submission date). If none exists, or
  if the batch's bank value date is from a year earlier than the system year, the
  module stops with the corresponding error (07 / 13) and nothing can be sent. The
  bank value date is displayed as "Bank Deduction Date" and its month description
  (DAT509) and two-digit year are kept for the message.

Sequence per screen entry:

1. Cmd01 (Return): end with a non-'OK' status; nothing is sent.
2. Cmd02 (Search School): opens the authorised school search (SGM526); the returned
   number and school name fill the fields.
3. School validation: non-zero (error 02), must exist in the school master (error 03),
   and -- when the school differs from the user's default school -- the user's school
   access authority is checked (SGM527, error 01).
4. On a newly selected school: the school contact is re-defaulted.
5. School contact check: auto-default when the school has exactly one 'S' contact
   (GETPHN), otherwise user selection via Cmd03 (SST862); phone (error 10) and name
   (error 12) mandatory.
6. Recipient list build (section 3.2) and balance/presence checks (errors 08/09).
7. The final message preview is displayed.
8. Cmd07 (Accept): proceed to the review screen.

### 3.2 Recipient List Build (subroutine LDSFLE)

The program reads the GIRO submission header file by the latest bank value date and,
for each header in range, the submission detail rows of that batch. A detail row
qualifies only if:

- its deduction status is the failed code ('1');
- its school is the school selected on screen;
- the student still has an outstanding balance: the outstanding detail is walked for
  the submission (submission number, start date, student, class, schedule date) and
  each outstanding is traced to its invoice detail; at least one invoice detail must
  carry the active status ('A') (subroutine CHKOS).

For each qualifying row the program looks up the student name (SSTMSX), the student
detail (SSTMST: birth date, own phone, household number), resolves the mobile number
to be used, and writes the subfile row with the class start date (from the detail) and
the class end date (chained from the class schedule file by student, class and start
date).

Mobile number resolution (subroutines GETMST and GETHHY):

- age (computed from the birth date via SST509, only when a birth date exists) below
  the household age limit (system option 8220) forces the household route (parent or
  guardian) per the 18/12/2024 change (active, byte-verified) -- see Business Rules
  BR-013;
- the student's own phone, if present, must carry the '+65' prefix (stripped before
  use) and pass the mobile validity check (CHKMBL); a valid own number is used,
  labelled "Student";
- otherwise (or for an under-age student) the household phone file (SSTHHYL1) is
  walked in sequence; the first household number that starts with '+65' and passes the
  validity check is used, labelled by relationship (Father / Mother / Guardian); if
  none qualifies, the row is shown but not selectable.

The total count of selectable students drives the SMS balance check (error 08) and the
non-empty-list check (error 09).

### 3.3 Review / List Screen (SCRN2 + SCRN3)

Shows the bank deduction date, the school number/name, the full message preview, and
the recipient subfile (9 rows per page).

- Cmd01 (Return): back to the entry screen (nothing sent).
- Entry validation of the list: the subfile must be loaded (error 04), at least one
  selectable student must exist (error 09), and the Sel column must be X, I, S or
  blank (error 11, invalid values cleared).
- Sel meanings (legend on screen): 'X' = select recipient; 'I' = GIRO submitted --
  the failed-deduction submission row is located (SPMGSWL1) and the submission update
  program SPM929 is called for it; 'S' = O/S -- the outstanding program SPM938 is
  called for the student. I and S are maintenance actions; the row is then cleared,
  not selected.
- Cmd07 (Accept): for each 'X' row, the program writes a batch detail record to
  WRKLBL (student number, name, phone used, school number) and a message text record
  to WRKFIL (student number key; part 1 = template part 1 with the student's name,
  deduction month, deduction year, and the admin charge amount inserted; part 2 =
  template part 2 with the school contact name and phone inserted). A student that
  already has a batch record (second class in the failed batch) is deselected instead
  of duplicated. When at least one student was written, the program returns 'OK'.

### 3.4 Controller Hand-Off

On 'OK' the controller calls SST895 (SMS sender) with the message header and the
overridden work files; sending/logging detail is "Unable to determine from source
code." (SST895 not staged). The controller then removes overrides and zaps the work
file members.

## 4. Logical Application Structure

```
Menu S616
  +-- SST955CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- MBRGET/ADDMBR/ADDLFMBR .... session work-file member setup
      +-- SST955 ............ main program
      |     +-- DAT508, DAT507 ...... system date / format conversions
      |     +-- GETGST .............. GST rate for the admin charge
      |     +-- GETALP ................ numeric amount to alpha
      |     +-- DAT509 ................ month number to month description
      |     +-- SGM526 .............. authorised school search (Cmd02)
      |     +-- SGM527 .............. school access authority check
      |     +-- SST862 .............. school contact selection (Cmd03)
      |     +-- CHKMBL ................ mobile number validity check
      |     +-- SST509 .............. age calculation
      |     +-- SPM929 .............. submission update ('I' mark)
      |     +-- SPM938 .............. outstanding action ('S' mark)
      +-- SST895 ............ SMS sender (only when status OK)
      +-- ZAPMBR x3 ......... work-file member cleanup
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check.
Only an authorised user gets a session work-file member and the entry screen. The
program loads template 24, computes the quoted GIRO admin charge (admin fee plus GST),
and locates the latest GIRO submission batch; a missing batch or a batch from a
previous year stops the module. The user selects a school (typed or searched) and a
school contact; the school must exist and the user must be authorised for it. The
recipient list is then built from the failed deductions of the latest batch for that
school whose students still have an active outstanding balance; each row shows the
mobile number that will be used (own, else household, under-age to the household) and
its source label. If the batch fits the SMS balance and at least one student is
present, Cmd07 opens the review screen, where the user marks students 'X' (and may
mark 'I' / 'S' maintenance rows) and accepts. Acceptance writes the per-student batch
and message-text records (one record per student, duplicates removed) and returns
'OK'; the controller then calls the SMS sender and cleans up. Returning from the entry
screen at any point ends the run with a non-'OK' status and sends nothing.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S616 To Inform GIRO Deduction Fail] --> B[Controller SST955CL]
    B --> C[SGM580 school user auth, level 1, program SST955]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file members]
    E --> F[Run SST955, clear old work file records]
    F --> G[Load fixed SMS template number 24, compute GIRO admin charge plus GST]
    G --> H[Find latest GIRO submission batch]
    H --> I{Latest batch exists and is current year}
    I -- no --> Z2[Error, module stops, nothing sent]
    I -- yes --> J[Screen 1: enter school, pick school contact]
    J --> K{Cmd 01 Return}
    K -- yes --> K1[End with status NK, nothing sent]
    K -- no --> L{School valid, exists and authorised}
    L -- no --> J
    L -- yes --> M{School contact phone and name present}
    M -- no --> J
    M -- yes --> N[Build recipient list: failed deductions of this school in latest batch with active outstanding balance]
    N --> O{Batch size within SMS balance and at least one student}
    O -- no --> J
    O -- yes --> P[Screen 2: review list, select recipients, mark I or S rows]
    P --> Q{Cmd 01 Return}
    Q -- yes --> J
    Q -- no --> R{At least one student selected with X}
    R -- no --> P
    R -- yes --> S[Cmd 07 Accept: write per-student batch records and message text records]
    S --> T[Return status OK to controller]
    T --> U[Controller calls SST895 to send the SMS batch]
    U --> V[Remove overrides, zap work file members, end]
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Auth check returns 'OK' | SGM580 cancel code | controller ends (ENDALL) |
| D2 | Template 24 exists | MKTSMT chain | preview blank; no error raised in staged source |
| D3 | Latest GIRO submission batch exists | SPMGOH setgt/readp | error 07, module stops |
| D4 | Batch value-date year >= system year | SGSVDT vs system year | error 13, module stops |
| D5 | School # non-zero | user/search input | error 02, re-enter |
| D6 | School exists | TBLSTR chain | error 03, re-enter |
| D7 | User authorised for the school | SGM527 (run school vs default) | error 01, re-enter |
| D8 | School contact phone present | GETPHN / SST862 result | error 10, re-enter |
| D9 | School contact name present | GETPHN / SST862 result | error 12, re-enter |
| D10 | Deduction status '1' and school matches | SPMGSU detail row | row skipped |
| D11 | Active outstanding balance exists | SPMGODL3 -> SPMIVD status 'A' | row skipped |
| D12 | Valid mobile number found (own '+65' valid, else household) | SSPAGR / SSTHHYL1 + CHKMBL | row shown, not selectable |
| D13 | Age below household age limit (option 8220) | SST509 + WAGEL | own number route |
| D14 | Batch count <= SMS balance | count vs WBALN (option 0183) | error 08, re-enter |
| D15 | At least one student in list | count check | error 09, re-enter |
| D16 | Sel column X, I, S or blank | subfile rows | error 11, value cleared |
| D17 | At least one 'X' selected | count check | error 09, re-enter |
| D18 | Student already in batch (duplicate class) | WRKLBLL1 chain | row deselected, no duplicate send |
| D19 | Status 'OK' returned to controller | CANCOD | controller skips SST895 |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (no module run) |
| Authorising | SGM580 'OK' | Entry screen (work files prepared) |
| Entry screen | no GIRO batch / previous-year batch | Ended (error 07 / 13, nothing sent) |
| Entry screen | Cmd01 Return | Ended with non-'OK' (nothing sent) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd07 | Review/list screen |
| Review/list screen | Cmd01 Return | Entry screen |
| Review/list screen | validation failure | Review/list screen (error shown) |
| Review/list screen | Cmd07 Accept | Batch prepared ('OK') |
| Batch prepared | controller calls SST895 | Sent (behaviour: Unable to determine from source code.) |
| Sent / Ended | controller cleanup | Ended (overrides removed, members zapped) |

## 8. Business Rules

(Embedded in full from `SST955-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST955'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST955CL.CLP lines 24-30.

### BR-002: A Temporary Per-Session Workspace Is Created, Cleared and Removed
The controller creates a new work-file member for each session (via MBRGET/ADDMBR/
ADDLFMBR) and overrides the two work files (recipient batch list and message text) to
that member. On start-up the program also deletes any leftover records in the member
before the first screen is displayed. After processing, all overrides are removed and
the members are zapped, so every session starts clean and leaves no residue.
Source: SST955CL.CLP lines 33-39 and 47-50; SST955.RPG lines 166-178.

### BR-003: SMS Template Number 24 Is Hardcoded
The module always uses SMS template number 24 (stated in the program header note
"Hard code message template number 24"). The template must exist in the SMS template
master; the staged source checks existence only -- no template active-status check is
present, although two error texts for a missing or not-active template are defined in
the error table and never used in the staged code.
Source: SST955.RPG lines 13, 184-205; error table lines 877-878.

### BR-004: SMS Balance Must Cover The Batch
The available SMS count comes from the system options: if a specific system option
record (option 0183) exists, the available count is treated as zero (blocking all
sends); otherwise the count is the value held in that options record. If the number of
recipients in the list exceeds the available count, sending is not allowed.
Source: SST955.RPG lines 115-119 and 425-429.

### BR-005: The Latest GIRO Submission Batch Must Exist
The program looks up the most recent GIRO submission batch (highest submission date).
If no submission batch exists at all, the module stops with "GIRO submission record
not found. Please check your record." and nothing can be sent.
Source: SST955.RPG lines 263-300.

### BR-006: The Submission Batch Must Be From The Current Year
If the bank value date of the latest submission batch is from a year earlier than the
system year, sending is not allowed ("GIRO submission date's month <> system month.
Not allow to send."). The bank value date of the latest batch is displayed on the
screens as the "Bank Deduction Date" and its month and year are woven into the message
text.
Source: SST955.RPG lines 266-296.

### BR-007: The Message Quotes The GIRO Admin Charge Plus GST
The amount quoted in the message is the school admin fee plus GST. The admin fee is
read from the annual admin-fee master for the current system year: if a record for the
current year is found, the fee used is zero; if no record is found, the standard admin
fee is used. The GST rate is fetched for the GST code held in system option 7503 for
the query date (rate retrieval program GETGST); if no option 7503 record exists the
code is blank and the rate is not applied. The formatted amount (dollars.cents) is
placed into the message amount slot. The business reason for the current-year-record
means zero rule is not documented in source.
Source: SST955.RPG lines 121-128, 144-159, 207-261.

### BR-008: The School Must Be Entered, Must Exist, and Must Be Authorised
A school number is mandatory (zero/blank is rejected with "Please enter a valid
school code."). The school must exist in the school master ("School code does not
exist."). For a school other than the user's default school, an explicit school access
authority check (program SGM527) is run; an unauthorised user gets "You are not
authorised to send sms for this store." The search command opens the authorised school
search (program SGM526) restricted to schools the user may access.
Source: SST955.RPG lines 316-378.

### BR-009: A School Contact With Phone And Name Is Required
The message is attributed to a school contact (name and phone shown in the SMS). If
the school has exactly one contact of type 'S' in the school contact file, it is
auto-filled; otherwise (or when the school changes) the user selects one via the
school contact selection (Cmd 03, program SST862). A missing contact phone produces
"Contact phone number not found. Pls check SMS school contact file." and a missing
contact name produces "Store Name is blank, check School Contac# !".
Source: SST955.RPG lines 380-419; subroutine GETPHN lines 686-704.

### BR-010: Only Failed Deductions Of The Selected School In The Latest Batch Are Listed
The recipient list is built from the GIRO submission details of the latest submission
batch (and any later batch with a value date at or after it). A detail row qualifies
only if its deduction status is the "failed" code ('1') and its school is the school
selected on screen. All other rows are skipped.
Source: SST955.RPG lines 587-602.

### BR-011: The Student Must Still Have An Active Outstanding Balance
For each failed-deduction student, the program checks whether an outstanding record
still exists for that submission (outstanding detail, walked by submission number,
student, class and schedule date); each outstanding record is then traced to its
invoice detail, and at least one invoice must carry the active status ('A'). If no
active outstanding balance is found, the student is not listed (the debt may already
have been settled or cancelled).
Source: SST955.RPG lines 594-609; subroutine CHKOS lines 653-682.

### BR-012: A Student Is Selectable Only If A Valid Mobile Number Is Found
For each listed student the program looks for a deliverable mobile number:
- The student's own phone number, if present, must carry the '+65' country prefix (the
  prefix is stripped before use) and must pass the mobile number validity check
  (program CHKMBL). Otherwise the row is shown but not selectable.
- A valid number is marked with the source label "Student".
Source: SST955.RPG subroutine GETMST lines 737-773.

### BR-013: Under-Age Students Are Sent To The Parent Or Guardian
Per the source change note of 18/12/2024 ("If age < household limit will send to
Parent or guardian"): if the student's age (computed from the birth date by the age
calculation program, only when a birth date exists) is below the household age limit
(system option 8220; zero when no 8220 record exists, which disables the rule), the
student's own number is not used; the program falls through to the household number
search and the SMS goes to the parent or guardian. This rule is ACTIVE in the staged
source (byte-verified: the age-limit read, the age calculation call, the age-vs-limit
comparison and the household jump are all live code; the sequence-area change
markers are not comment markers).
Source: SST955.RPG header lines 9-11; lines 123-125, 723-735.

### BR-014: The First Valid Household Number Is Used, Labelled By Relationship
When the student's own number is missing or unusable (or the under-age rule applies),
the program walks the student's household phone records in sequence and uses the first
household number that carries '+65' and passes the mobile validity check. The contact
source label is the relationship: Father, Mother or Guardian (other relationship codes
leave the label blank). If no household number qualifies, the row is shown but not
selectable.
Source: SST955.RPG subroutines GETHHY lines 809-849 and GETTYP lines 853-865.

### BR-015: The Selection Column Accepts X, I, S Or Blank
On the recipient list screen the selection column accepts:
- 'X' -- the student receives the SMS (must have at least one 'X' to accept);
- 'I' -- mark as GIRO submitted: the submission detail record is located (by
  submission number, value date, student, class and schedule date) and the GIRO
  submission update program (SPM929) is called for it;
- 'S' -- mark as outstanding: the outstanding program (SPM938) is called for the
  student with type '1';
- any other value produces "Pls use 'X' to select student." and is cleared.
The I and S actions are information/maintenance actions; the marked rows are not
themselves sent the SMS.
Source: SST955.RPG lines 461-514; screen hint "Sel: I-GIRO Submitted S-O/S X-Sel Rec".

### BR-016: A Student Appears In The Sent Batch Only Once
The recipient list can contain the same student more than once (the same student in
two classes of the failed batch). On final acceptance, when a second occurrence of a
student already written to the batch list is reached, that row is deselected instead
of writing a duplicate, so each student is SMSed only once.
Source: SST955.RPG lines 527-564.

### BR-017: At Least One Recipient Must Be Present And Selected
If the list build produces no qualifying student, "There is no record selected for
SMS to be sent." is shown. The same message is shown if, at acceptance time, no row is
marked 'X'. Acceptance is not possible without at least one selected recipient.
Source: SST955.RPG lines 432-435, 467-470, 511-514, 565-569.

### BR-018: The Final SMS Text Is Built From Template Pieces Plus Transaction Data
The per-student message is assembled from the template 24 text parts plus: the
student's name, the bank deduction month (month description) and two-digit year, the
GIRO admin charge amount, the school contact name and the school contact phone. The
assembled message is displayed on the entry screen and again on the list screen before
acceptance.
Source: SST955.RPG lines 55-70 (text parts), 302-304, 437-441, 516-519, 545-556.

### BR-019: Only An Accepted Batch Is Handed To The SMS Sender
Only when the main program returns status 'OK' does the controller call the shared SMS
sender program (SST895) with the message header fields (source '3 ' = by others, type
'SCH' = from school, reference 'C' = student) and the two work files containing the
accepted batch. The sending/logging behaviour inside SST895 is "Unable to determine
from source code." (SST895 is not staged), but the screen notice confirms that all
sent SMS are logged.
Source: SST955CL.CLP lines 40-45; SST955.RPG lines 105-109, 570; SST955FM.DSPF lines
39-43.

### BR-020: Returning From Entry Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the session with a non-'OK' status; no SMS is
prepared or sent and the controller still performs its cleanup. Cmd 01 from the list
screen returns to the entry screen without sending.
Source: SST955.RPG lines 314 and 459; SST955CL.CLP lines 43, 47-50.

## 9. User Stories

(Embedded in full from `SST955-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can send GIRO deduction-fail SMS.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program 'SST955').
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, my internal user number and default school number are available to the
  program.

### US-002 | Get a clean temporary workspace for every session
As a **school administration user**, I want each run to use its own temporary work
files that are cleared afterwards, so that a previous or interrupted run can never mix
data into my batch.
Acceptance criteria:
- The controller creates a new work-file member and overrides the recipient batch list
  and message text files to it before the program runs.
- The program deletes any leftover records in those files before the first screen.
- After the run (whether accepted or cancelled), overrides are removed and the members
  are zapped.

### US-003 | See the fixed SMS template wording before entering anything
As a **school administration user**, I want to see the exact message wording that will
be used, so that I know what students will receive.
Acceptance criteria:
- The module always loads SMS template number 24 (the number is hardcoded and not
  user-editable).
- If template 24 does not exist, no wording is loaded; the template active status is
  not checked in the staged source.
- The template preview text is displayed on the entry screen and again on the list
  screen.

### US-004 | Know the bank deduction date and the GIRO admin charge shown in the message
As a **school administration user**, I want the screen to show the bank deduction date
and the amount that will be quoted in the message, so that I can verify them before
sending.
Acceptance criteria:
- The module reads the latest GIRO submission batch; its bank value date is shown as
  "Bank Deduction Date" on both screens, and its month and year are woven into the
  message.
- If no submission batch exists, "GIRO submission record not found.Please check your
  record." is shown and nothing can be sent.
- If the batch's value-date year is earlier than the system year, "GIRO submission
  date's month <> system month.Not allow to send." is shown and nothing can be sent.
- The quoted amount is the school admin fee plus GST, computed from the annual
  admin-fee master (a current-year record yields a zero fee) and the GST rate for the
  GST code in system option 7503.

### US-005 | Pick the school by number or by searching my authorised schools
As a **school administration user**, I want to enter or search the school number, so
that I target the correct school quickly and only within my scope.
Acceptance criteria:
- A school number is mandatory; zero/blank produces "Please enter a valid school
  code."
- The school must exist; otherwise "School code does not exist." is shown.
- If the selected school differs from my default school, my school access authority
  (SGM527) is checked and "You are not authorised to send sms for this store." is
  shown on failure.
- Cmd 02 opens the authorised school search (SGM526) and fills the school field and
  name.

### US-006 | Choose the school contact that appears in the SMS
As a **school administration user**, I want the school contact (name and number) that
appears in the SMS to be correct, so that students see who the message is from.
Acceptance criteria:
- If my school has exactly one contact of type 'S' in the school contact file, it is
  filled in automatically.
- Cmd 03 (available once a school is found) opens the school contact selection (SST862)
  to change or pick the contact.
- A missing contact phone produces "Contact phone number not found.Pls check SMS
  school contact file."; a missing contact name produces "Store Name is blank, check
  School Contac# !".

### US-007 | See the list of failed-deduction students who still owe money
As a **school administration user**, I want a list built only from the students of my
school whose GIRO deduction failed in the latest batch and who still have an active
outstanding balance, so that I do not message students who have no debt.
Acceptance criteria:
- The list is built from the submission details of the latest GIRO batch; only rows
  with the failed-deduction status ('1') and with the selected school qualify.
- Each candidate is traced from the outstanding detail to its invoice detail; the
  student is listed only if at least one invoice is active ('A').
- Each row shows student number, name, enrolment start date, enrolment end date, the
  mobile number to be used, and the phone source label.
- If no student qualifies, "There is no record selected for SMS to be sent." is shown.

### US-008 | Trust the mobile number that will be used per student
As a **school administration user**, I want the displayed mobile number to be the one
that will actually receive the SMS, with its source labelled, so that I can judge
delivery.
Acceptance criteria:
- The student's own number is used when it carries the '+65' prefix (stripped before
  use) and passes the mobile validity check; the label is "Student".
- If the student's own number is missing or unusable, the first valid household number
  (also '+65', also validity-checked) is used, labelled by relationship: Father,
  Mother or Guardian.
- Per the 18/12/2024 change, a student whose age (from the birth date) is below the
  household age limit (system option 8220) is sent to the parent or guardian instead
  of the own number (this rule is active in the staged source; byte-verified).
- A row without a valid number is shown but not selectable.

### US-009 | Select the recipients and mark information rows
As a **school administration user**, I want to mark exactly which students receive the
SMS and to flag rows for maintenance, so that one screen does everything.
Acceptance criteria:
- 'X' selects the student for the SMS; at least one 'X' is required to accept.
- 'I' locates the student's failed-deduction submission row and calls the GIRO
  submission update (SPM929).
- 'S' calls the outstanding action (SPM938) for the student.
- Any other entry produces "Pls use 'X' to select student." and is cleared.
- A student who appears twice (two classes in the failed batch) is sent only once; the
  duplicate row is deselected on acceptance.
- The screen reminds me that all sent SMS are logged and that I am responsible for the
  message contents.

### US-010 | Have the SMS balance checked before sending
As a **school administration user**, I want the batch size checked against the
available SMS count, so that sending is not attempted when the count is insufficient.
Acceptance criteria:
- If system option 0183 exists, the available count is treated as zero and no send can
  proceed.
- Otherwise the available count is the value in the options record; if the number of
  selectable students exceeds it, "SMS bal qty is not sufficient for this school to
  send message." is shown and acceptance is not possible.

### US-011 | Accept the batch and hand it to the SMS sender
As a **school administration user**, I want one Accept action to prepare and hand over
the whole batch, so that sending is a single controlled step.
Acceptance criteria:
- Cmd 07 (Accept) on the list screen writes, for every 'X' student, a batch detail
  record (student, name, phone used, school) to the batch list and the final
  per-student message (template parts + student name + deduction month/year + admin
  charge amount + contact name and phone) to the message text file.
- The program returns status 'OK' to the controller.
- The controller then calls the SMS sender program (SST895) with the batch and cleans
  up the temporary files. The sender's internal behaviour is "Unable to determine
  from source code." (SST895 is not staged).

### US-012 | Cancel out without sending anything
As a **school administration user**, I want to leave the module at any point without
sending, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the run with a non-'OK' status; no SMS is
  prepared or sent, and the controller still cleans up the temporary files.
- Cmd 01 (Return) on the list screen goes back to the entry screen without sending.

## 9A. Embedded ERD (Business View)

(Full content of `SST955-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| GIRO Submission Header | SPMGOH (lookup SPMGOHL2) | Submission key (bank submission date used for the latest) | Latest bank GIRO submission drives the run; provides bank deduction (value) date |
| GIRO Submission Detail | SPMGSU | Submission date + student | Per-student rows of the submission; source of the list |
| GIRO Submission Waiting List | SPMGSWL1 | Submission key + student | Match target for the "I - GIRO Submitted" mark (SPM929) |
| Outstanding Detail | SPMGODL3 | Submission detail key | An outstanding must exist for a student to be listed |
| Invoice Detail | SPMIVD | Invoice detail key | Must have status 'A' (active) for the student to be listed |
| Student Master | SSTMSX | Student number | Student name shown and inserted into the message |
| Student Detail | SSTMST | Student number | Student phone, household number, birth date |
| Student Class Schedule | SSTMTM | Student + class + start date | Class start/end dates shown on the list |
| Household Phone | SSTHHYL1 | Household number | Fallback phone numbers (Father/Mother/Guardian) |
| SMS Template | MKTSMT | Template number (24 fixed) | Message wording |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS |
| School Master | TBLSTR | School number | School existence and school name |
| School Annual Master | SGMACT | School + system year | School GIRO administration charge amount |
| Invoice Date Control | INVDAT | Control key | GST query date and century |
| Menu Control | MENUCTL | Control key 1 | SMS balance value and default GST code |
| System Options | OPTIONE / OPTIONS | Option key 0183 / 7503 / 8220 | Balance switch; GST code; household age limit |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | Student number | Per-student batch detail written on acceptance |
| SMS Batch Text | WRKFIL | Student number | Per-student final message text written on acceptance |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_ANNUAL_MASTER : "charge per year"
    SCHOOL_MASTER ||--o{ GIRO_SUBMISSION_DETAIL : "students submitted"
    GIRO_SUBMISSION_HEADER ||--o{ GIRO_SUBMISSION_DETAIL : "contains"
    GIRO_SUBMISSION_DETAIL ||--o| OUTSTANDING_DETAIL : "has outstanding"
    OUTSTANDING_DETAIL }o--|| INVOICE_DETAIL : "against invoice"
    GIRO_SUBMISSION_DETAIL ||--o{ GIRO_SUBMISSION_WAITING : "waiting to be submitted"
    GIRO_SUBMISSION_DETAIL }o--|| STUDENT_MASTER : "for student"
    STUDENT_MASTER ||--o| STUDENT_DETAIL : "profiled in"
    STUDENT_DETAIL ||--o{ HOUSEHOLD_PHONE : "household phones"
    STUDENT_MASTER ||--o{ STUDENT_CLASS_SCHEDULE : "scheduled in"
    STUDENT_CLASS_SCHEDULE }o--|| SCHOOL_MASTER : "at school"
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "contacted via"
    SMS_TEMPLATE ||--o{ SMS_BATCH_TEXT : "words the message"
    SCHOOL_CONTACT ||--o{ SMS_BATCH_TEXT : "signed by"
    STUDENT_MASTER ||--o{ SMS_BATCH_LIST : "receives"
    GIRO_SUBMISSION_HEADER ||--o{ SMS_BATCH_LIST : "deduction date of"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    SYSTEM_CONTROL ||--o{ SMS_BATCH_LIST : "balances the batch"
    SCHOOL_ANNUAL_MASTER ||--o{ SMS_BATCH_TEXT : "charge in message"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    SCHOOL_ANNUAL_MASTER {
        string SchoolNumber
        string SystemYear
        string GiroAdminCharge
    }
    GIRO_SUBMISSION_HEADER {
        date BankSubmissionDate
        date BankValueDate
    }
    GIRO_SUBMISSION_DETAIL {
        date SubmissionDate
        string SchoolNumber
        string StudentNumber
        string ClassNumber
        date ScheduleDate
        string SubmissionStatus
    }
    GIRO_SUBMISSION_WAITING {
        date SubmissionDate
        date BankSubmissionDate
        string StudentNumber
        string ClassNumber
        date ClassStartDate
    }
    OUTSTANDING_DETAIL {
        date SubmissionDate
        string StudentNumber
        string ClassNumber
    }
    INVOICE_DETAIL {
        string InvoiceDetailKey
        string Status
    }
    STUDENT_MASTER {
        string StudentNumber
        string StudentName
    }
    STUDENT_DETAIL {
        string StudentNumber
        date BirthDate
        string StudentPhone
        string HouseholdNumber
    }
    STUDENT_CLASS_SCHEDULE {
        string StudentNumber
        string ClassNumber
        date ClassStartDate
        date ClassEndDate
    }
    HOUSEHOLD_PHONE {
        string HouseholdNumber
        string HouseholdPhone
        string Relationship
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    SMS_BATCH_LIST {
        string StudentNumber
        string StudentName
        string PhoneUsed
        string SchoolNumber
    }
    SMS_BATCH_TEXT {
        string StudentNumber
        string MessagePart1
        string MessagePart2
    }
    SYSTEM_CONTROL {
        string SmsBalanceValue
        string GstCode
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 GIRO Submission Header (SPMGOH, lookup SPMGOHL2)

| Field | Type | Business meaning |
|---|---|---|
| Bank submission date | Date | The latest record (highest date) drives the run (key for the lookup used) |
| SGSVDT | Date | Bank value date -- displayed as the "Bank Deduction Date"; its month name and year are inserted into the message |
| Submission date | Date | Links to the submission detail rows |

#### 9A.3.2 GIRO Submission Detail (SPMGSU)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Links to the header (key with the other fields) |
| School number | Numeric | Only rows for the selected school are listed |
| Student number | Numeric | Student of the submission |
| Class number | Numeric | Class of the submission |
| Schedule date | Date | Schedule date of the submission |
| SSTXSC (status) | Char 1 | Submission status; only '1' rows are listed |

#### 9A.3.3 GIRO Submission Waiting List (SPMGSWL1)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Match field for the "I" mark |
| Bank submission date | Date | Match field for the "I" mark |
| Student number | Numeric | Match field for the "I" mark |
| Class number | Numeric | Match field for the "I" mark |
| Class start date | Date | Match field for the "I" mark (then program SPM929 is called) |

#### 9A.3.4 Outstanding Detail (SPMGODL3)

| Field | Type | Business meaning |
|---|---|---|
| Submission date | Date | Match field for the outstanding check |
| Start date / student / class | Char/Numeric | Match fields for the outstanding check |
| Schedule date | Date | Match field for the outstanding check |

#### 9A.3.5 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice detail key | Char | The invoice line referenced by the outstanding (key) |
| Status | Char 1 | Must be 'A' (active) for the student to be listed |

#### 9A.3.6 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSNAME | Char | Student name shown on the list and inserted into the message |

#### 9A.3.7 Student Detail (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | Numeric | Student number (key) |
| SSBDAT | Date | Birth date (age calculation per 18/12/2024 change) |
| SSPAGR | Char | Student/parent phone number (must start with +65 to be usable) |
| SSHHDN | Char | Household number (links to household phones) |

#### 9A.3.8 Student Class Schedule (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student + class + start date | Numeric/Date | Schedule rows for a student and class (key) |
| SSSCSD | Date | Class start date shown on the list (day/month/year) |
| Class end date | Date | Chained to the start-date row; shown on the list (day/month/year) |

#### 9A.3.9 Household Phone (SSTHHYL1)

| Field | Type | Business meaning |
|---|---|---|
| SSHHDN | Char | Household number (key) |
| SHYHPN | Char | Household phone number (must start with +65 to be usable) |
| SHYTYP | Char | Relationship: F = Father, M = Mother, G = Guardian (labelled in the list) |

#### 9A.3.10 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| SMTNUM | Numeric | Template number; the module hardcodes 24 (key) |
| SMTTXT | Char | Message text (split into two parts in the program; school contact name and phone placeholders in part 2) |

#### 9A.3.11 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact (the auto-default counts these) |
| Contact phone | Char | Contact phone number (appears in the SMS; mandatory) |
| Contact name | Char | Contact/store name (appears in the SMS; mandatory) |

#### 9A.3.12 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key); must exist |
| TSNAM | Char | School name displayed once found |

#### 9A.3.13 School Annual Master (SGMACT)

| Field | Type | Business meaning |
|---|---|---|
| School + system year | Numeric/Char | Annual charge record (key by the current system year) |
| SACACA | Numeric | School GIRO administration charge amount (GST applied before use) |

#### 9A.3.14 Invoice Date Control (INVDAT)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Invoice date control record (key) |
| Query date / century | Date/Char | Used with the GST code for the GST rate lookup (GETGST) |

#### 9A.3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLQNV | Numeric | Value used as the SMS balance count when system option 0183 is absent |
| Alphabetic value | Char | Default GST code when system option 7503 is absent |

#### 9A.3.16 System Options (OPTIONE, OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 (OPTIONE) | Char | If the record exists, the SMS balance is treated as zero |
| Option 7503 (OPTIONS) | Char | GST code for the administration charge |
| Option 8220 (OPTIONS) | Char | Household age limit (18/12/2024 change, active; under-age students are texted via parent/guardian) |

#### 9A.3.17 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | One record per selected student (key) |
| Student name | Char | Student name |
| Phone used | Char | Phone number used for this student |
| School number | Numeric | The selected school |

#### 9A.3.18 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| WFKYF1 | Char | Student number key |
| WFDAF1 | Char | Message part 1 (template part 1 with student name, month, year and admin charge inserted) |
| WFDAF2 | Char | Message part 2 (template part 2 with school contact name and phone inserted) |

### 9A.4 Relationship Descriptions

- **GIRO_SUBMISSION_HEADER -- GIRO_SUBMISSION_DETAIL:** the header with the latest
  bank submission date defines the run; its detail rows (matched by submission date)
  are the raw list before filtering.
- **GIRO_SUBMISSION_DETAIL -- OUTSTANDING_DETAIL -- INVOICE_DETAIL:** a detail row is
  listed only if a matching outstanding exists and the referenced invoice detail is
  active ('A').
- **GIRO_SUBMISSION_DETAIL -- GIRO_SUBMISSION_WAITING:** the waiting list holds
  submission rows not yet marked GIRO submitted; the "I" mark matches here (by
  submission date, bank submission date, student, class and class start date) before
  SPM929 is called.
- **GIRO_SUBMISSION_DETAIL -- STUDENT_MASTER -- STUDENT_DETAIL:** each listed row
  references the student master (name) and the student detail (phone, household).
- **STUDENT_DETAIL -- HOUSEHOLD_PHONE:** the household number on the student detail
  links to household phone rows; the first row with a valid '+65' number is used as
  the fallback message number, labelled by relationship.
- **STUDENT_CLASS_SCHEDULE -- SCHOOL_MASTER:** the class schedule row (by student,
  class and start date) supplies the class start/end dates shown on the list.
- **SCHOOL_MASTER -- SCHOOL_ANNUAL_MASTER:** the annual master carries the GIRO
  administration charge per system year, inserted into the message.
- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; a unique one is auto-filled.
- **SMS_TEMPLATE -- SMS_BATCH_TEXT:** template 24 supplies the fixed wording of every
  per-student message (split into two parts).
- **STUDENT_MASTER -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** on acceptance, each
  selected student produces one batch detail record and one message text record,
  paired by student number; the controller passes both work files to the SMS sender
  (SST895).

### 9A.5 Key Design Notes

- The module is read-only against all master and GIRO files; the only writes are the
  two work files (batch list and batch text) that carry the accepted batch to the SMS
  sender, plus the status updates performed through programs SPM929 (mark "I") and
  SPM938 (mark "S").
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The household phone entity (SSTHHYL1) replaced the older household file (*STHHD) in
  the 07/12/2022 change; the old file is retired (commented out) in this module.
- The student list is a derived, in-session subfile (display file SCRN3), not a stored
  entity.
- The age limit option (8220) and its dependent rule (under-age student is sent to
  the parent/guardian number) were introduced on 18/12/2024 and are ACTIVE in the
  staged source (byte-verified); the household fallback also applies to every student
  without a usable own number.

### 9A.6 Known Gaps and Migration Notes

- The SMS sender program SST895 and the files it writes are not staged; the
  destination of the work files after acceptance is "Unable to determine from source
  code."
- The internal layouts of SPMGSWL1, SPMGODL3 and SPMIVD beyond the fields referenced
  by the calls in this module are not documented in the staged source.
- Files *STHHD (retired) and OPTIONE/OPTIONS details beyond the keys used are not
  fully documented in the staged source.
- The internal layouts of WRKLBL/WRKFIL beyond the fields written by this module are
  not fully documented in the staged source.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | School number must not be zero/blank after entry or search | 02 |
| V02 | School must exist in the school master | 03 |
| V03 | User must be authorised for the selected school | 01 |
| V04 | School contact phone must be present | 10 |
| V05 | School contact name must be present | 12 |
| V06 | Latest GIRO submission batch must exist | 07 |
| V07 | Latest batch value-date year must not be earlier than the system year | 13 |
| V08 | Recipient count must not exceed the SMS balance | 08 |
| V09 | At least one student in the list; at least one X-selected | 09 |
| V10 | Selection column accepts only X, I, S or blank | 11 |
| V11 | List screen must show the list (subfile loaded) | 04 |

Error texts for codes 05 and 06 (template missing / template not active) are defined
in the program error table but are not raised anywhere in the staged source.

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| GIRO submission batch | SPMGOH / SPMGOHL2 | Latest batch; bank deduction date for the run and the message |
| Failed deduction row | SPMGSU (status '1') | Candidate recipient of the chosen school |
| Outstanding / invoice | SPMGODL3 / SPMIVD | Proof the student still owes money (active invoice) |
| SMS template (24) | MKTSMT | Fixed wording of the message |
| School contact | MKTSTE | Sender name/number in the message |
| Recipient student | SPMGSU + SSTMSX + SSTMST (+ SSTHHYL1) | Recipient with a usable mobile number |
| Assembled message | in-session | Template + student name + deduction month/year + admin charge + contact |
| SMS batch | WRKLBL + WRKFIL | Per-student detail and text handed to SST895 |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SST955FM | Display | read/write | SCRN1 entry, SCRN2/SCRN3 list subfile, SCRN4 exit control |
| MENUCTL | Disk | read (chain 1) | Command control text |
| OPTIONE | Disk | read (chain 0183) | SMS balance switch |
| OPTIONS | Disk | read (chain 8220, 7503) | Household age limit; GST code |
| INVDAT | Disk | read (chain 1) | Query date and century for the GST lookup |
| TBLSTR | Disk | read (chain) | School existence and name |
| SGMACT | Disk | read (chain by system year) | GIRO admin fee |
| SPMGOH / SPMGOHL2 | Disk | read (setgt/readp latest; setll/reade by value date) | Latest submission batch and header walk |
| SPMGSU | Disk | read (setll/reade by submission date) | Per-student failed-deduction rows |
| SPMGODL3 | Disk | read (setll/reade) | Outstanding detail per submission |
| SPMIVD | Disk | read (setll/reade) | Invoice detail status ('A' = active) |
| SPMGSWL1 | Disk | read (chain) | Locates the submission row for the 'I' mark |
| SSTMSX | Disk | read (chain) | Student name |
| SSTMST | Disk | read (chain) | Birth date, student phone, household number |
| SSTHHYL1 | Disk | read (setll/reade) | Household phone numbers |
| *STHHD | Disk | (commented out, retired 07/12/2022) | Former household file |
| SSTMTM | Disk | read (chain) | Class start/end dates per student row |
| MKTSMT | Disk | read (chain 24) | SMS template text |
| MKTSTE | Disk | read (setll/reade) | School SMS contacts |
| WRKLBL / WRKLBLL1 | Disk | update / read (logical) | Per-student batch detail; logical chain for duplicate removal |
| WRKFIL | Disk | update / read | Per-student message text |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters/selects the school on SCRN1 (Cmd02 via SGM526) and the
   school contact (Cmd03 via SST862); selects recipients and I/S marks on SCRN2/SCRN3.
2. **Derivation:** system date via DAT508/DAT507; GST rate via GETGST (option 7503
   code, INVDAT date/century); admin charge from SGMACT; latest batch and bank
   deduction date from SPMGOH/SPMGOHL2; month description via DAT509.
3. **Validation:** school (TBLSTR, SGM527), contact (MKTSTE / SST862), balance
   (OPTIONE 0183), selection column, duplicate students (WRKLBLL1 chain).
4. **List build:** SPMGOHL2 (headers) -> SPMGSU (failed rows, school filter) ->
   SPMGODL3/SPMIVD (active outstanding) -> SSTMSX (name) -> SSTMST (birth date via
   SST509, phone, household) -> CHKMBL validity -> SSTHHYL1 fallback (GETHHY/GETTYP)
   -> SSTMTM (class dates) -> SCRN3 subfile rows.
5. **Output:** per-student WRKLBL + WRKFIL records -> controller -> SST895 (SMS send;
   behaviour "Unable to determine from source code.") -> work files zapped.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Template message preview | Template 24 text (display only); number not user-editable |
| School number | Editable; Cmd02 search; school name shown once found |
| Bank Deduction Date | Display; value date of the latest GIRO submission batch |
| School contact # (Cmd03, after school found) | Editable; auto-filled when the school has one 'S' contact |
| Name appeared in SMS | Display; from the selected contact |
| Error line | Validation messages (section 10) |
| Notice | "all SMS sent will be logged"; user responsible for the contents |
| Keys | Cmd01 Return, Cmd02 Search School, Cmd03 School Contact#, Cmd07 Accept |

### 14.2 SCRN2/SCRN3 -- Review/list screen

| Field (business) | Behaviour |
|---|---|
| Bank Deduction Date | Display |
| School #, school name | Display |
| Message preview | Full assembled message (display only) |
| Recipient rows (subfile, 9 per page) | Sel (X/I/S/blank; locked when not selectable), student #, name, class start date, class end date, mobile phone, phone from (Student/Father/Mother/Guardian) |
| Sel legend | "I-GIRO Submitted S-O/S X-Sel Rec" |
| Keys | Cmd01 Return, Cmd07 Accept (when list present), Roll keys |

### 14.3 SCRN4 -- Exit control screen

Shows Return / Accept / Roll hints, the Sel legend and the error line behind the list
screen.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SST955CL | School user authority check ('SCH', level 1, PRGNM 'SST955') | Available (staged) |
| 2 | MBRGET | SST955CL | Free work-file member name | Not found (staged stub only) |
| 3 | ADDMBR | SST955CL | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| 4 | ADDLFMBR | SST955CL | Add logical member WRKLBLL1 | Not found (staged stub only) |
| 5 | SST955 | SST955CL | Main program | Available (staged) |
| 6 | SST895 | SST955CL | SMS sender (status 'OK' only) | Not found |
| 7 | ZAPMBR | SST955CL | Zap work-file members | Not found (staged stub only) |
| 8 | DAT508 | SST955 | System date (DDMMYYYY) | Available (CTLSRC) |
| 9 | DAT507 | SST955 | DMY/YMD date conversions | Available (CTLSRC) |
| 10 | GETGST | SST955 | GST rate for the admin charge | Available (MMSRC) |
| 11 | GETALP | SST955 | Numeric amount to alphabetic | Available (MMSRC) |
| 12 | DAT509 | SST955 | Month number to month description | Not found |
| 13 | SGM526 | SST955 | Authorised school number search (Cmd02) | Available (staged sub-program) |
| 14 | SGM527 | SST955 | School access authority check | Available (staged) |
| 15 | SST862 | SST955 | School contact selection (Cmd03) | Not found |
| 16 | CHKMBL | SST955 | Mobile number validity check | Not found |
| 17 | SST509 | SST955 | Age calculation from birth date | Available (staged) |
| 18 | SPM929 | SST955 | GIRO submission update ('I' mark) | Not found |
| 19 | SPM938 | SST955 | Outstanding action ('S' mark) | Available (staged) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SST955FM | SCRN1, SCRN2 (SFLCTL), SCRN3 (SFL), SCRN4 | SST955 |

## 17. Error Handling

- All validation failures raise a numbered message (01-13, listed in section 10) on
  the error line and return the user to the current screen (GOTO SCR01 / SCR02); no
  data is lost on re-entry.
- The entry-point KA command exits with a blank (non-'OK') status; the controller
  treats any non-'OK' status as "do not send" (it skips the SST895 call) and still
  performs cleanup.
- The missing/previous-year GIRO batch checks stop the module before any screen
  acceptance (errors 07 / 13 are set on start-up and re-shown on the entry screen).
- There is no explicit error handling around the controller's utility calls
  (MBRGET/ADDMBR/ZAPMBR); their failure modes are "Unable to determine from source
  code." (staged stubs only).
- The SMS balance and empty-list checks act as pre-flight guards before the review
  screen is offered.

## 18. Security

- Entry gate: SGM580 ('SCH', minimum level 1, PRGNM 'SST955' -- the controller's own
  program name; no program-name mismatch). The user's internal number and default
  school number are passed into the program; a failed check ends the run at once.
- School scope: SGM526 restricts the school search to authorised schools; SGM527
  re-checks access when the selected school differs from the user's default school.
- No user-identifiable authorisation is embedded in the message; the sender identity
  is the school contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S616 To Inform GIRO Deduction Fail] --> L2[Level 2: SST955CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[MBRGET member name]
    L2 --> L3c[ADDMBR work members]
    L2 --> L3d[ADDLFMBR logical member]
    L2 --> L3e[SST955 main program]
    L2 --> L3f[SST895 SMS sender, on OK only]
    L2 --> L3g[ZAPMBR cleanup]
    L3e --> L4a[DAT508 system date]
    L3e --> L4b[DAT507 date convert]
    L3e --> L4c[GETGST GST rate]
    L3e --> L4d[GETALP alpha convert]
    L3e --> L4e[DAT509 month description]
    L3e --> L4f[SGM526 school search]
    L3e --> L4g[SGM527 school authority]
    L3e --> L4h[SST862 contact select]
    L3e --> L4i[CHKMBL mobile check]
    L3e --> L4j[SST509 age calc]
    L3e --> L4k[SPM929 submission update]
    L3e --> L4l[SPM938 outstanding action]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S616 | 1 |
| 2 | SST955CL | 1 |
| 3 | SGM580, MBRGET, ADDMBR, ADDLFMBR, SST955, SST895, ZAPMBR | 7 |
| 4 | DAT508, DAT507, GETGST, GETALP, DAT509, SGM526, SGM527, SST862, CHKMBL, SST509, SPM929, SPM938 | 12 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S616] --> CLP[SST955CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> A2[MBRGET]
    CLP --> A3[ADDMBR]
    CLP --> A4[ADDLFMBR]
    CLP --> P[SST955 main program]
    CLP --> A5[SST895 SMS sender]
    CLP --> A6[ZAPMBR]
    P --> B1[DAT508 system date]
    P --> B2[DAT507 date convert]
    P --> B3[GETGST GST rate]
    P --> B4[GETALP alpha convert]
    P --> B5[DAT509 month description]
    P --> B6[SGM526 school search]
    P --> B7[SGM527 school authority]
    P --> B8[SST862 contact select]
    P --> B9[CHKMBL mobile check]
    P --> B10[SST509 age calc]
    P --> B11[SPM929 submission update]
    P --> B12[SPM938 outstanding action]
    P --> F1[SST955FM display file]
    P --> F2[work files WRKLBL, WRKFIL]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN2/3 overlay list with 9-row
  subfile; SCRN4 control).
- **Business logic:** single OPM RPG program (SST955) implementing validation, list
  build, phone-number resolution, message assembly and batch preparation.
- **Control/orchestration:** OPM CL controller (SST955CL) owning authorisation,
  session work-file lifecycle, and the hand-off to the SMS sender.
- **Data:** read-only master and GIRO data (submissions, outstanding, invoices,
  students, households, contacts, templates, admin fee, options) plus two session work
  files as the hand-off payload.
- **External:** SMS delivery performed by SST895 (not staged; logging asserted by the
  screen notice).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 885-line fixed-format OPM RPG with long tag-based (GOTO/TAG) screen loops (SCR01 /
  SCR02) plus 7 subroutines.
- The recipient list build (LDSFLE) interleaves four file walks (submission header,
  submission detail, outstanding detail, invoice detail) with phone resolution and
  subfile writes, using several indicator flags.
- The per-student message is assembled by concatenating nine template sub-fields,
  which is only traceable by reading the message-text overlay definitions.

### 23.2 Notable Patterns

- Controller-managed session work files (MBRGET/ADDMBR/OVRDBF ... ZAPMBR) as the
  hand-off payload to the SMS sender -- a shared pattern across the SST SMS family.
- Hardcoded SMS template number (24) per the program header note.
- Indicator-driven screen field enablement (Cmd03 enabled only after a school is
  found; school/contact fields highlighted on error).
- Overloaded selection column: X (send), I (GIRO submitted maintenance via SPM929),
  S (O/S maintenance via SPM938).
- Duplicate-student dedup via chaining the logical work file on acceptance.

### 23.3 Staging Notes / Verified Readings

- **Staged source format:** the sequence area (columns 1-5) of the staged SST955.RPG
  carries house change markers (5-digit change dates such as 07122 and 18124, plus
  '|' and '~' flags). These are ignored by the compiler; only a '*' or '-' in
  column 7 marks a commented-out line. The 18/12/2024 age-limit block (age-limit read
  at lines 123-125, age calculation call at lines 723-729, age-vs-limit comparison
  and household jump at lines 732-735), the post-household not-selectable check
  (lines 786-789) and the household-search exit tag (line 848) were byte-verified
  (column 7 = space) to be ACTIVE code on 2026-12-20.
- **SGMACT current-year rule:** the quoted amount is zero when a current-year record
  exists; the business reason is not documented in source.
- **Template status:** errors 05/06 exist in the error table but are never raised;
  the staged source checks template existence only.
- SST895, SST862, SPM929, CHKMBL, DAT509: not staged -- interfaces documented from
  call sites only. MBRGET/ADDMBR/ADDLFMBR/ZAPMBR: staged as stubs only.

### 23.4 Commented-out / removed code

| Lines | Change marker | What was removed |
|---|---|---|
| F-spec line 32 | 07122 | *STHHD household file open (replaced by SSTHHYL1, 07/12/2022) |
| 745 | (unmarked) | Alternate phone copy before prefix validation |
| 779-781 | 07122 | Old *STHHD household chain (replaced by EXSR GETHHY) |
| 545 | 18124 | Old message prefix assembly from the full template text (WMHTX1); replaced by the MSG07-based per-student assembly (18/12/2024 message text change) |

Lines that earlier drafts misread as commented-out are in fact ACTIVE (byte-verified,
column 7 = space): 710-713 (blanks YSPAGR/YHPTYP/YSNAME/QSNAME before the student
lookup), 718-721 (student detail not found -> row marked not selectable), 725-726,
732-733, 735 (age calculation and age-limit branch), 786-789 (post-household
not-selectable check), 848 (ENDHHY exit tag). The '|' and '~' flags and the 5-digit
change dates on those lines are sequence-area change markers (columns 1-5), not
comment markers.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SST955FM | Display file (staged) | Available (staged) |
| SPMGOH / SPMGOHL2 | GIRO submission header / lookup | Available (SCSRC family, read-only use) |
| SPMGSU | GIRO submission detail | Available (SCSRC family, read-only use) |
| SPMGSWL1 | GIRO submission waiting view | Available (SCSRC family, read-only use) |
| SPMGODL3 | Outstanding detail | Available (SCSRC family, read-only use) |
| SPMIVD | Invoice detail | Available (SCSRC family, read-only use) |
| SSTMSX | Student master | Available (SCSRC family, read-only use) |
| SSTMST | Student detail | Available (SCSRC family, read-only use) |
| SSTHHYL1 | Household phone lookup | Available (SCSRC family, read-only use) |
| *STHHD | Retired household file | Not used (commented out) |
| SSTMTM | Student class schedule | Available (SCSRC family, read-only use) |
| MKTSMT | SMS template master | Available (SCSRC family, read-only use) |
| MKTSTE | School SMS contact | Available (SCSRC family, read-only use) |
| TBLSTR | School master | Available |
| SGMACT | Annual admin-fee master | Available (SCSRC family, read-only use) |
| INVDAT | Invoice date control | Available (read-only use) |
| MENUCTL | Menu control | Available (CTLSRC) |
| OPTIONE / OPTIONS | System options | Available (read-only use) |
| WRKLBL / WRKLBLL1 / WRKFIL | Session work files | Available (work files) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available (staged) |
| MBRGET | Not found (staged stub only) |
| ADDMBR | Not found (staged stub only) |
| ADDLFMBR | Not found (staged stub only) |
| SST955 | Available (staged) |
| SST895 | Not found |
| ZAPMBR | Not found (staged stub only) |
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| GETGST | Available (MMSRC) |
| GETALP | Available (MMSRC) |
| DAT509 | Not found |
| SGM526 | Available (staged sub-program) |
| SGM527 | Available (staged) |
| SST862 | Not found |
| CHKMBL | Not found |
| SST509 | Available (staged) |
| SPM929 | Not found |
| SPM938 | Available (staged) |

### A.3 Display Files

| File | Availability |
|---|---|
| SST955FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 19 external program calls: 10 Available (SGM580, SST955, DAT508, DAT507, GETGST,
  GETALP, SGM526, SGM527, SST509, SPM938) and 9 Not found (MBRGET, ADDMBR, ADDLFMBR,
  ZAPMBR -- staged stubs only; SST895, DAT509, SST862, CHKMBL, SPM929).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST955CL.CLP | 52 | 01_SOURCE_FILE/SST955CL_To_Inform_GIRO_Deduction_Fail/SST955CL.CLP |
| SST955.RPG | 885 | 01_SOURCE_FILE/SST955CL_To_Inform_GIRO_Deduction_Fail/SST955.RPG |
| SST955FM.DSPF | 175 | 01_SOURCE_FILE/SST955CL_To_Inform_GIRO_Deduction_Fail/SST955FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SST955CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SST955') | _SUBPROGRAMS (SGM580.rpg) |
| MBRGET | Free member name | Not found (staged stub only) |
| ADDMBR | Add WRKLBL/WRKFIL members | Not found (staged stub only) |
| ADDLFMBR | Add WRKLBLL1 logical member | Not found (staged stub only) |
| SST955 | Main program (9 parameters incl. returned status) | This module folder |
| SST895 | SMS sender (only when status 'OK') | Not found |
| ZAPMBR | Remove the 3 work-file members | Not found (staged stub only) |

### D.2 SST955 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date (DDMMYYYY) | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| GETGST | GST rate for the admin charge | _SUBPROGRAMS (GETGST.rpg, MMSRC) |
| GETALP | Numeric amount to alpha | _SUBPROGRAMS (GETALP.rpg, MMSRC) |
| DAT509 | Month number to month description | Not found |
| SGM526 | Authorised school search (Cmd02) | _SUBPROGRAMS (SGM526.rpg) |
| SGM527 | School access authority check | _SUBPROGRAMS (SGM527.rpg) |
| SST862 | School contact selection (Cmd03) | Not found |
| CHKMBL | Mobile number validity | Not found |
| SST509 | Age from birth date | _SUBPROGRAMS (SST509.rpg) |
| SPM929 | GIRO submission update ('I' mark) | Not found |
| SPM938 | Outstanding action ('S' mark) | _SUBPROGRAMS (SPM938.rpg) |
