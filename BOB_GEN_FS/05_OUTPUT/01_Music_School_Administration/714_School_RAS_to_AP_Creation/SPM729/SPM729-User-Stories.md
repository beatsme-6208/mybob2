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
