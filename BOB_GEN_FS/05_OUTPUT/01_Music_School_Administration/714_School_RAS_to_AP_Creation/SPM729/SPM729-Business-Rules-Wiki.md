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
