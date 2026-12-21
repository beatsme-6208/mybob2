# To Inform GIRO Deduction Fail
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki documents the business rules of the **To Inform GIRO Deduction Fail** module
(S No. S616) of the Yamaha Music (Asia) Music School Administration System. The module
lets an authorised school administration user send an SMS to the students (or their
parents/guardians) of a school whose bank GIRO fee deduction failed in the latest GIRO
submission batch.

Program identifiers (for traceability only): controller SST955CL, main program SST955,
display file SST955FM. The menu name is used throughout as the module title per the
Business View v2 standard.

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

The system runs bank GIRO deduction batches: each batch has a submission date and a
bank value (deduction) date, and every student fee deduction in the batch carries a
status. When a deduction fails, the money has not come in, and the student (or parent/
guardian) must be informed that the failed amount is now due, so that payment can be
arranged.

This module does the informing step. It:

- gates the user through the school authority check;
- loads the fixed SMS template (number 24, hardcoded);
- finds the latest GIRO submission batch and refuses to run if the batch does not
  exist or is from a previous year;
- computes the GIRO admin charge (school admin fee plus GST) that is quoted in the
  message;
- takes a school (typed or searched) and a school contact (phone + name) that signs
  the message;
- builds the recipient list from the latest submission batch: only students of the
  chosen school, whose deduction status is "failed", and who still have an active
  outstanding invoice;
- resolves the mobile number per student (the student's own, else the first valid
  parent/guardian household number; under-age students always go to the household);
- lets the user select the recipients, mark information-only rows, and accept;
- hands the accepted batch (per-student detail + per-student message text) to the
  shared SMS sender program via temporary work files.

All SMS sent by this module are logged, and the screen reminds the user that they are
responsible for the message contents.

## 2. How to Access This Module

- Menu: S616 "To Inform GIRO Deduction Fail".
- The menu runs the controller program, which first checks the signed-in user's school
  authority. Users who fail the check never see any screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.
- Inside the module, the user must be authorised for the school they select (a
  cross-school authority check is applied when a school other than the user's default
  is chosen).

## 3. User Stories

Full stories with acceptance criteria are in `SST955-User-Stories.md`. Summary:

1. US-001 -- Be authorised as a school user before the module runs
2. US-002 -- Get a clean temporary workspace for every session
3. US-003 -- See the fixed SMS template wording before entering anything
4. US-004 -- Know the bank deduction date and the GIRO admin charge shown in the message
5. US-005 -- Pick the school by number or by searching my authorised schools
6. US-006 -- Choose the school contact that appears in the SMS
7. US-007 -- See the list of failed-deduction students who still owe money
8. US-008 -- Trust the mobile number that will be used per student
9. US-009 -- Select the recipients and mark information rows
10. US-010 -- Have the SMS balance checked before sending
11. US-011 -- Accept the batch and hand it to the SMS sender
12. US-012 -- Cancel out without sending anything

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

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

Error text for codes 05 and 06 (template missing / template not active) is defined in
the program error table but is not raised anywhere in the staged source.

## 7. Data Entities

Business names; physical file names in parentheses.

- School Master (TBLSTR) -- school number and name; the school the SMS is sent for.
- School Contact (MKTSTE) -- school contact phone and name shown in the SMS (type 'S').
- SMS Template (MKTSMT) -- template 24 wording of the message.
- Annual Admin Fee (SGMACT) -- current-year admin fee used to build the quoted amount.
- GIRO Submission Header (SPMGOH, read via logical SPMGOHL2) -- submission date and
  bank value date per batch; the latest batch is the module's subject.
- GIRO Submission Detail (SPMGSU) -- per-student deduction rows of a batch (status,
  school, student, class, schedule date).
- Outstanding Detail (SPMGODL3) -- outstanding amounts per failed deduction row.
- Invoice Detail (SPMIVD) -- the invoice behind an outstanding amount; must be active.
- Student Master (SSTMSX) -- student name inserted into the message.
- Student Detail (SSTMST) -- birth date, student phone, household number.
- Household Phone (SSTHHYL1) -- parent/guardian phone numbers with relationship.
- Class Schedule (SSTMTM) -- enrolment end date shown per student row.
- SMS Batch List (WRKLBL, logical WRKLBLL1) -- per-student batch detail on acceptance.
- SMS Batch Text (WRKFIL) -- per-student final message text on acceptance.
- System Control (MENUCTL) -- command control text.
- System Options (OPTIONE / OPTIONS) -- option 0183 (balance switch), option 8220
  (household age limit), option 7503 (GST code).
- Inventory Date (INVDAT) -- query date and century for the GST rate lookup.
- GIRO Submission View (SPMGSWL1) -- logical view locating a failed-deduction row for
  the 'I' mark.

## 8. External Interfaces

### Programs Called by This Module

Controller (SST955CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, PRGNM 'SST955') | Available (staged) |
| MBRGET | Free work-file member name | Not found (staged stub only) |
| ADDMBR | Add members to WRKLBL, WRKFIL | Not found (staged stub only) |
| ADDLFMBR | Add logical member WRKLBLL1 | Not found (staged stub only) |
| SST955 | Main program | Available (staged) |
| SST895 | SMS sender (status 'OK' only) | Not found |
| ZAPMBR | Zap work-file members | Not found (staged stub only) |

Main program (SST955):

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | System date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| GETGST | GST rate for the GST code and date | Available (MMSRC) |
| GETALP | Numeric amount to alphabetic | Available (MMSRC) |
| DAT509 | Month number to month description | Not found |
| SGM526 | Authorised school number search (Cmd 02) | Available (staged sub-program; small staged file -- interface from call site) |
| SGM527 | School access authority check | Available (staged) |
| SST862 | School contact selection (Cmd 03) | Not found |
| CHKMBL | Mobile number validity check | Not found |
| SST509 | Age calculation from birth date | Available (staged) |
| SPM929 | GIRO submission update ('I' mark) | Not found |
| SPM938 | Outstanding action ('S' mark) | Available (staged) |

### Database Files Used

MENUCTL, OPTIONE, OPTIONS, INVDAT, TBLSTR, SGMACT, SPMGOH / SPMGOHL2, SPMGSU,
SPMGODL3, SPMIVD, SPMGSWL1, SSTMSX, SSTMST, SSTHHYL1, SSTMTM, MKTSMT, MKTSTE,
WRKLBL / WRKLBLL1, WRKFIL, and display file SST955FM. (The retired household file
*STHHD is open in source but commented out -- see section 11.)

## 9. Security and Authorization

- Entry gate: SGM580 with group 'SCH', minimum access level 1, program name 'SST955'
  (the controller's own program name; no name mismatch). A failed check ends the run
  at once; on success the user's internal number and default school number are passed
  into the program.
- School scope: SGM526 restricts the school search to the user's authorised schools;
  SGM527 explicitly re-checks access when the selected school differs from the user's
  default school.
- No user identity is embedded in the message; the sender identity is the school
  contact chosen on screen.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

| # | Text (from program error table) |
|---|---|
| 01 | You are not authorised to send sms for this store. |
| 02 | Please enter a valid school code. |
| 03 | School code does not exist. |
| 04 | There is no record in the browse list. Please check. |
| 05 | Template Message does not exist. (defined, not raised in staged source) |
| 06 | Template Message is not active, not allow to send. (defined, not raised in staged source) |
| 07 | GIRO submission record not found.Please check your record. |
| 08 | SMS bal qty is not sufficient for this school to send message. |
| 09 | There is no record selected for SMS to be sent. |
| 10 | Contact phone number not found.Pls check SMS school contact file. |
| 11 | Pls use 'X' to select student. |
| 12 | Store Name is blank, check School Contac# ! |
| 13 | GIRO submission date's month <> system month.Not allow to send. |

All validation failures show the numbered text on the error line and return the user
to the current screen; no data is lost on re-entry.

## 11. Known Gaps and Business Risks

- **Staged source format:** the sequence area (columns 1-5) of the staged SST955.RPG
  carries house change markers (5-digit change dates such as 07122 and 18124, plus
  '|' and '~' flags). These are ignored by the compiler; only a '*' or '-' in
  column 7 marks a commented-out line. The age-limit block (age-limit read, age
  calculation call, age-vs-limit comparison, household jump), the post-household
  not-selectable check and the household-search exit tag were byte-verified
  (column 7 = space) to be ACTIVE code.
- **SGMACT current-year rule:** if a record for the current system year exists in the
  annual admin-fee master, the quoted amount is zero. The business reason is not
  documented in source; if the intent was different, the quoted amount is wrong.
- **No template status check:** only template existence is verified; a deactivated
  template 24 would still be sent (error 06 exists but is never raised).
- **SMS sender not staged:** SST895 (actual delivery/logging) is not staged; its
  behaviour is "Unable to determine from source code."
- **Unstaged support programs:** SST862, SPM929, CHKMBL, DAT509 are not staged; their
  behaviour is documented from call sites only.
- **Balance not deduplicated:** the balance check counts selectable rows before
  duplicate-student removal, so the pre-flight count can exceed the count actually
  sent (conservative direction only).
- **Risk:** the "latest batch" is read by highest submission date without a school
  filter at header level; if batches from different schools share the file, the module
  acts on the globally latest batch (the school filter is applied at detail level).

## 12. Considerations for Modernisation

- Replace the tag/GOTO screen loop with a normal screen flow and structured
  subroutines; the recipient-list build interleaves four file walks with multiple
  indicator flags.
- Externalise the hardcoded template number 24, the option numbers (0183, 8220, 7503)
  and the deduction-status code '1' into named configuration.
- Add the missing template active-status check (error 06 already exists for it).
- Document or correct the SGMACT current-year-zero rule.
- Move the I/S maintenance actions (SPM929/SPM938) to explicit buttons rather than
  overloaded selection-column codes.
