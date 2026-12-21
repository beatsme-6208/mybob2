# To Remind Trial Lesson
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S611 | Primary Program: SST990 | Controller: SST990CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **To Remind Trial
Lesson** module (menu S611). The module lets a school user compose and dispatch an
SMS reminder for an upcoming trial lesson. The user enters the trial lesson date and
time, confirms the school contact that signs the message, adds the mobile numbers of
the trial-lesson candidates (one at a time), and accepts. The accepted batch is held
in a per-session work file and the module hands it to the SMS sending program
(MKT660) for delivery.

The message wording comes from a **fixed SMS template (template number 37)** stored
in the SMS template file. The user cannot change the template number; the system
inserts the trial lesson date (with day of week), the start time, the school contact
name and phone number into the template to build the final message, which is shown in
full on screen before the user accepts.

Unlike the class-based SMS modules (for example To Inform Class Cancel), this module
does NOT build the recipient list automatically from enrolled students. The recipient
list is entered manually by the user as mobile numbers, which is appropriate for
trial-lesson candidates who are not yet students in the system.

The content is derived strictly from the staged source:

- `SST990CL.CLP` (controller, 46 lines)
- `SST990.RPG` (main program, 588 lines)
- `SST990FM.DSPF` (display file, 190 lines; record formats SCRN1, SCRN2, SCRN3, SCRN4, SCRN5)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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

**To Remind Trial Lesson** is an SMS dispatch module of the Music School Administration
System. When a trial lesson is scheduled, the school administration user:

1. Enters the trial lesson date and start time on the entry screen. The day of week is
   derived automatically and shown next to the date.
2. Confirms the school contact (name and phone number) that appears in the outgoing
   message. If the school has exactly one school-SMS contact on file it is filled in
   automatically; otherwise the user selects one.
3. Adds the mobile numbers of the trial-lesson candidates, one at a time, on the
   handphone entry screen. Each number is validated and the running total is checked
   against the available SMS count.
4. Reviews the list of added numbers on the list screen, removing any that should not
   be included, and reads the full message preview.
5. Accepts the batch. The module calls the SMS sending program with the assembled
   message and the work file containing the numbers; the run then ends.

A screen notice reminds the user: "Please be reminded that all SMS sent will be
logged. You are responsible for the message contents sent."

The module always operates for the user's **default school** (returned by the
authorisation check); there is no school selection on screen.

## 2. How to Access This Module

- Menu S611 "To Remind Trial Lesson" calls controller program **SST990CL**.
- The controller first runs the standard school-user authorisation check (program
  SGM580, group 'SCH', minimum access level 1, program name 'SST990'). If the user is
  not authorised, the controller ends immediately and the module never runs.
- The controller then sets up a temporary work-file member (one per session) and
  overrides the recipient work file (and its logical view) to that member, and runs
  program **SST990**.
- SST990 presents the entry screen, performs all validation, manages the recipient
  list, and on final acceptance calls the SMS sending program (MKT660) directly and
  returns status 'OK'.
- The controller then removes the overrides and deletes the work-file member. There
  is no further send step in the controller; sending happens inside SST990.

## 3. User Stories

Full stories with acceptance criteria are in `SST990-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Get a clean temporary workspace for every session
- US-003 | Have the module run for my default school without a school choice
- US-004 | See the fixed SMS template and its wording
- US-005 | Enter a valid trial lesson date and time
- US-006 | Have the school contact filled in or selected
- US-007 | Add the mobile numbers of the trial-lesson candidates
- US-008 | Have each mobile number validated
- US-009 | Have the SMS count guard the batch size
- US-010 | Remove a number from the batch before sending
- US-011 | See the full message that will be sent
- US-012 | Accept and send the reminder batch
- US-013 | Cancel out without sending anything

## 4. Business Rules

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user profile against
the school user authority table using the 'SCH' group at minimum access level 1 for
program name 'SST990'. If the check does not return 'OK', the controller exits
immediately and the module never runs.
Source: SST990CL.CLP lines 27-31 (RTVUSRPRF; CALL SGM580 'SCH', MINLVL 1, PRGNM 'SST990'; IF not OK GOTO ENDALL).

### BR-002: A Temporary Per-Session Workspace Is Created and Removed
The controller obtains a free work-file member name for each session (MBRGET), adds
members for the recipient work file (ADDMBR) and for its logical view (ADDLFMBR), and
overrides both to that member with sharing allowed. After processing, all overrides are
removed and the two members are zapped, so every session starts clean and leaves no
residue.
Source: SST990CL.CLP lines 34-38 (setup) and 42-44 (cleanup: DLTOVR *ALL, ZAPMBR x2).

### BR-003: Leftover Records From A Previous Session Are Cleared
On start-up the program deletes all remaining records in the session work file before
the first screen is displayed, so a previously interrupted session cannot contaminate
the new batch.
Source: SST990.RPG lines 98-104 (SETLL/READ/DELETR loop on the logical work file).

### BR-004: The Module Operates For The User's Default School Only
The school for the run is the user's default school as returned by the
authorisation check; it is passed into the program and there is no school field on any
screen. If that school cannot be found in the school master file, the program ends
silently without showing any screen.
Source: SST990CL.CLP line 39 (default school passed as second parameter); SST990.RPG lines 108-110 (school taken from the default-school parameter; school master chain, not-found ends program).

### BR-005: SMS Template Number 37 Is Hardcoded
The module always uses SMS template number 37. The template must exist in the SMS
template file and must have status 'A' (active); otherwise the module shows the
corresponding error and nothing can be sent. There is no user-selectable template
number.
Source: SST990.RPG header note line 10 ("Hard code message template number 37"), lines 112-118 (template 37 loaded) and lines 136-149 (exists/active check on every entry pass).

### BR-006: The Available SMS Count Is Derived From System Control Values
The available SMS count is derived from system control records: if a specific system
option record (option 0183) exists, the available count is treated as zero (blocking
all adds); otherwise the count equals the value held in the menu control record.
Source: SST990.RPG lines 78-80 (menu control chain for the count value; system option chain 0183 -- present forces count to zero).

### BR-007: Trial Lesson Date Is Required And Date-Rule Validated
The trial lesson date must not be blank, must be a valid DDMMYYYY calendar date, must
be within the allowed year range, must be on or after the system date, and must exist
in the inventory calendar. Each failed rule shows its specific error and returns to
entry.
Source: SST990.RPG lines 164-202 (errors 03, 04; date-format check; year-range check whose message is supplied by the utility; date >= system date error 05) and lines 204-239 (inventory calendar lookup, error 06).

### BR-008: Trial Lesson Time Is Required, In Range, And In The Future If Today
The trial lesson start time must not be blank and must be a valid HHMM time between
0000 and 2359 (minutes 00-59). If the trial lesson date is today, the time must be
later than the current system time.
Source: SST990.RPG lines 242-272 (errors 07, 08; minutes check; same-day time check error 09).

### BR-009: Trial Lesson Time Must Fall Within School Operating Hours
The trial lesson start time must fall within the school's operating hours for that day
of week, as defined in the school operating-day master (valid date range) and the
operating-hour detail (day of week, start and end time, start inclusive and end
exclusive). If no matching operating window exists, sending is blocked.
Source: SST990.RPG lines 274-280 and subroutine CHKOPN (lines 488-522; operating-day master and operating-hour detail; error 10).

### BR-010: The Day Of Week Is Derived From The Inventory Calendar
The day of week for the entered trial lesson date is derived from the inventory
calendar and translated to its description via the day-of-week table; it is displayed
next to the date on the entry screen and inserted into the message.
Source: SST990.RPG lines 204-234 (calendar lookup, table lookup, day description built).

### BR-011: School SMS Contact Must Exist And Be Confirmed
The message is attributed to a school contact (name and phone number shown in the SMS
as the sender). If the school has exactly one contact of type 'S' in the school
contact file, it is filled in automatically; otherwise the user selects one (Cmd 03,
via the school contact search program SST862). Both the contact phone number and the
contact/store name are mandatory -- if either is blank the module stops with the
corresponding error.
Source: SST990.RPG lines 151-161 (Cmd 03 search call), lines 282-311 (auto-default via subroutine GETPHN, lines 462-484; search prompt; errors 15 and 13).

### BR-012: Recipients Are Manual Mobile Number Entries
The recipient list is not derived from students or enrolments. The user adds mobile
numbers one at a time on the handphone entry screen (Cmd 09 "Add Rec" on the list
screen, or the screen appears automatically when the list is empty). Each accepted
number is validated as a mobile number (CHKMBL); an invalid number is rejected with
"Invalid mobile number entered." and stays on the entry screen. Accepted numbers are
written to the session work file and shown on the list screen.
Source: SST990.RPG subroutine ADDREC (lines 526-570: screen 3 loop, CHKMBL call, error 16, write to work file) and lines 340-348, 450-453 (list screen entry; empty list leads into the add screen).

### BR-013: The Available SMS Count Limits The Batch
When a new number is added, the program checks the planned total (numbers already in
the list plus the new one) against the available SMS count (BR-006). If the planned
total would exceed the count, the add is rejected with "SMS bal qty is not sufficient
for send message." and the number is not written. The batch can therefore never grow
past the available count.
Source: SST990.RPG lines 543-548 (planned-total check in the add routine, error 11).

### BR-014: Acceptance Requires A Non-Empty Recipient List
The final Accept on the list screen is only possible when the recipient list is not
empty. Accepting with an empty list shows the message "SMS bal qty is not sufficient
for send message." (the program reuses the SMS-count message text for this case; the
message text defined for "no record selected" is not actually used).
Source: SST990.RPG lines 397-401 (empty-list check on the accept pass, error 11; error text 12 defined but not referenced).

### BR-015: The Final SMS Text Is Built From The Template With Inserted Data
On acceptance from the entry screen the outgoing message is assembled from the
template text with the trial lesson date (DD/MM/YYYY plus the day of week), the start
time (HH:MM), the school contact name, and the school contact phone number inserted
into fixed positions in the template. The contact phone is inserted truncated to the
first 8 characters (the template's phone position holds 8 characters). The complete
assembled message is displayed on screen (message preview) on the entry and list
screens.
Source: SST990.RPG lines 315-338 (date/time/store/phone insertions into the template text; preview turned on).

### BR-016: On Final Acceptance The SMS Sending Program Is Called Directly
When the user presses Accept on the list screen, the program returns status 'OK' to
the controller and calls the SMS sending program MKT660 with the message header
(message source '3', message type 'SCH', the run's school number, source type blank)
and the assembled message text. MKT660 sends the message to every number held in the
session work file (the file is overridden for the whole run, so the sender sees the
same batch). The sending, logging and failure-handling behaviour inside MKT660 is
"Unable to determine from source code." (MKT660 is not staged), but the screen notice
confirms that all sent SMS are logged.
Source: SST990.RPG lines 402-418 (status OK; MKT660 call; end); SST990CL.CLP (no post-send call -- sending is inside SST990); SST990FM.DSPF lines 58-62 (logging notice).

### BR-017: Returning At Any Point Cancels Without Sending
Cmd 01 (Return) on the entry screen ends the run with status 'NK'; nothing is sent.
Cmd 01 (Return) on the list screen goes back to the entry screen without sending.
Cmd 01 (Return) on the handphone entry screen ends the WHOLE run with status 'NK'
(not just back to the list); any numbers already added are discarded with the session
work file and nothing is sent.
Source: SST990.RPG lines 130-133 (entry screen Return), lines 354-358 (list screen Return), lines 538-541 (handphone entry Return ends program).

### BR-018: A Number Can Be Removed From The Batch Before Sending
On the list screen the user marks a row "D" in the selection column to delete that
number from the batch. The marked number is removed from the session work file and
the list is reloaded. Any remaining numbers are all sent on acceptance (there is no
"select only some" mechanism -- every remaining row is a recipient).
Source: SST990.RPG lines 367-395 (selection "D" processing, work-file delete, reload); SST990FM.DSPF line 147 ("Sel: D = Delete Rec").

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S611 To Remind Trial Lesson] --> B[Controller SST990CL]
    B --> C[SGM580 school user auth, level 1, program SST990]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Create and override per-session work file member]
    E --> F[Run SST990, clear old work file rows]
    F --> G[Load fixed SMS template number 37]
    G --> H[Screen 1: enter trial lesson date and time]
    H --> I{Cmd 01 Return}
    I -- yes --> K[End with status NK, nothing sent]
    I -- no --> J{Template exists and active}
    J -- no --> H
    J -- yes --> L{Date valid, time valid and in operating hours}
    L -- no --> H
    L -- yes --> M{School contact phone and name present}
    M -- no --> H
    M -- yes --> N{Recipient list already has numbers}
    N -- no --> O[Screen 3: enter handphone number]
    N -- yes --> P[Screen 2: recipient list with message preview]
    O --> Q{Cmd 01 Return}
    Q -- yes --> K
    Q -- no --> R{Number valid and within SMS count}
    R -- no --> O
    R -- yes --> P
    P --> S{Cmd 09 Add Rec}
    S -- yes --> O
    P --> T{Sel D removes a number from the batch}
    T -- yes --> P
    P --> U{Cmd 01 Return}
    U -- yes --> H
    P --> V{Cmd 07 Accept with at least one number}
    V -- no --> P
    V -- yes --> W[Call MKT660 with assembled message and work file]
    W --> X[Return status OK, end program]
    X --> Y[Controller removes overrides, zaps member, end]
```

## 6. Validation Rules

| # | Rule | What happens if it fails |
|---|---|---|
| V01 | SMS template 37 must exist | "Template Message is does not exist." |
| V02 | SMS template 37 must be active (status A) | "Template Message is not active, not allow to send." |
| V03 | Trial lesson date must not be blank | "Trial Lesson Date must not be blank." |
| V04 | Trial lesson date must be a valid DDMMYYYY date | "Trial Lesson Date must be in DDMMYYYY format." |
| V05 | Trial lesson date must be within the allowed year range | Message supplied by the year-range utility (DAT506) |
| V06 | Trial lesson date must be on or after the system date | "Trial Lesson Date must be >= system date." |
| V07 | Trial lesson date must exist in the inventory calendar | "Trial Lesson Date not found in inventory calendar." |
| V08 | Trial lesson time must not be blank | "Trial Lesson Time must not be blank." |
| V09 | Trial lesson time must be between 0000 and 2359 | "Invalid Trial Lesson Time entered." |
| V10 | Trial lesson time minutes must be 00-59 | "Invalid Trial Lesson Time entered." |
| V11 | If the date is today, time must be after the current time | "Time must be > system time, if Trial lesson date is today." |
| V12 | Trial lesson time must fall within the school operating hours | "Trial Lesson Time not within operation hour." |
| V13 | School contact phone number must be present | "Contact phone number not found.Pls check SMS school contact file." |
| V14 | School contact / store name must be present | "Store Name is blank, check School Contac# !" |
| V15 | Each entered handphone number must be a valid mobile number | "Invalid mobile number entered." |
| V16 | Planned total (list + new number) must not exceed the available SMS count | "SMS bal qty is not sufficient for send message." |
| V17 | Recipient list must not be empty at final acceptance | "SMS bal qty is not sufficient for send message." (reused message text; see BR-014) |

## 7. Data Entities

Business names; physical file names in parentheses:

- School Master (TBLSTR) -- school number, school name; the run school must exist here
- SMS Template Master (MKTSMT) -- template number (37 fixed), message text, active status
- School SMS Contact (MKTSTE) -- contact type 'S', contact phone number, contact/store name
- Inventory Calendar (INVCAL) -- calendar days with day-of-week code
- School Operating Day Master (SGMOPN) -- operating-day records with valid-from / valid-to dates
- Operating Hour Detail (SGMOPD) -- day of week, start time, end time
- Day Table (via TBLF04, table SZDAYC) -- day-of-week codes to descriptions
- Menu Control (MENUCTL) -- control value holding the SMS count
- System Options (OPTIONE) -- option 0183 (count switch; present forces the count to zero)
- SMS Recipient Work List (WRKLBL, logical WRKLBLL1) -- the mobile numbers in the batch, written during the session

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SST990CL | School user authority check ('SCH', level 1, PRGNM 'SST990') | Available (SCSRC) |
| MBRGET | SST990CL | Obtain a free work-file member name | Not found (staged stub only) |
| ADDMBR | SST990CL | Add work-file member (WRKLBL) | Not found (staged stub only) |
| ADDLFMBR | SST990CL | Add logical file member (WRKLBLL1) | Not found (staged stub only) |
| SST990 | SST990CL | Main program (this module) | Available (SCSRC) |
| ZAPMBR | SST990CL | Remove work-file members after run (x2) | Not found (staged stub only) |
| DATE10 | SST990 | Get system date (DDMMYYYY) | Available (CTLSRC) |
| DAT507 | SST990 | Date format conversion (DMY to YMD), x2 | Available (CTLSRC) |
| SST862 | SST990 | School SMS contact search (Cmd 03 and contact prompt) | Not found |
| SGM525 | SST990 | Validate DDMMYYYY calendar date format | Available (staged in _SUBPROGRAMS) |
| DAT506 | SST990 | Validate date within allowed year range (writes its own message) | Available (staged in _SUBPROGRAMS) |
| DAT512 | SST990 | Convert date to century/YYMMDD for calendar lookups | Available (CTLSRC) |
| TBLF04 | SST990 | Table lookup (day-of-week descriptions, table SZDAYC) | Available (MMSRC) |
| CHKMBL | SST990 | Mobile number validity check | Not found |
| MKT660 | SST990 | SMS sending program, called on final acceptance | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| MENUCTL | Read (menu control value, source of the SMS count) |
| OPTIONE | Read (option 0183, count switch) |
| TBLSTR | Read (run school must exist; not-found ends silently) |
| INVCAL | Read (day-of-week lookup for the trial lesson date) |
| SGMOPN | Read (school operating days, date range) |
| SGMOPD | Read (operating hours per day of week) |
| MKTSMT | Read (SMS template 37) |
| MKTSTE | Read (school SMS contacts) |
| WRKLBL (logical WRKLBLL1) | Update (recipient mobile numbers written during the session; read by the sender) |
| SST990FM | Display (SCRN1 entry, SCRN2 list control, SCRN3 subfile, SCRN4 exit control, SCRN5 handphone entry) |

## 9. Security and Authorization

- Entry authorisation: controller SST990CL calls SGM580 with group 'SCH', the
  signed-in user profile, minimum access level 1, and program name 'SST990' (the main
  program's name -- no mismatch). The user's internal number and default school number
  returned by SGM580 are passed into SST990. A non-'OK' result ends the program at
  once (jump to the end label; nothing has been set up yet, so no cleanup is needed).
- There is no cross-school re-check (no SGM527 call): the module is locked to the
  user's default school, and no school can be selected or entered on any screen.
- There is no additional control visible in the staged source; access is enforced by
  the calling menu, the SGM580 check above, and IBM i object authority.

## 10. Error Messages

Messages as defined in the program (number, text, typical trigger):

| # | Text | When shown |
|---|---|---|
| 01 | Template Message is does not exist. | Template 37 not found in the template file |
| 02 | Template Message is not active, not allow to send. | Template 37 status is not active |
| 03 | Trial Lesson Date must not be blank. | Entry date empty at accept pass |
| 04 | Trial Lesson Date must be in DDMMYYYY format. | Date fails the calendar-format check |
| 05 | Trial Lesson Date must be >= system date. | Date earlier than today |
| 06 | Trial Lesson Date not found in inventory calendar. | Date has no inventory calendar day |
| 07 | Trial Lesson Time must not be blank. | Entry time empty/zero |
| 08 | Invalid Trial Lesson Time entered. | Time outside 0000-2359, or minutes greater than 59 |
| 09 | Time must be > system time, if Trial lesson date is today. | Same-day time not in the future (also reused for the defensive empty-list check after entry accept; see Known Gaps) |
| 10 | Trial Lesson Time not within operation hour. | Time outside the school operating window for that day |
| 11 | SMS bal qty is not sufficient for send message. | Adding a number would exceed the available count; or accepting with an empty list |
| 12 | There is no record selected for SMS to be sent. | Text defined but not referenced in the staged code (the empty-list case actually shows message 11) |
| 13 | Store Name is blank, check School Contac# ! | Contact/store name still blank |
| 14 | Invalid mobile number. | Text defined but not referenced in the staged code (the invalid-number case actually shows message 16) |
| 15 | Contact phone number not found.Pls check SMS school contact file. | Contact phone number still blank |
| 16 | Invalid mobile number entered. | A handphone number fails the mobile validity check |

Note: the year-range check (V05) carries no message of its own in this program; the
utility writes its message text into the screen error field.

## 11. Known Gaps and Business Risks

- **MKT660 (SMS sender) is not staged.** The sending channel, logging format, failure
  handling and retry behaviour are "Unable to determine from source code." The
  "all SMS sent will be logged" assurance depends on MKT660.
- **SST862 (school contact search) and CHKMBL (mobile number validity) are not
  staged.** Their internal logic is "Unable to determine from source code."; their
  roles are documented from the call sites.
- **MBRGET, ADDMBR, ADDLFMBR and ZAPMBR are marked Not found (staged stub only)** per
  the batch dependency rule. Their behaviour is inferred from the controller flow
  only.
- **Template 37 is hardcoded.** If template 37 is deleted or deactivated, the module
  is unusable and no alternative template can be selected. Message wording changes
  require template maintenance, not user action.
- **The contact phone is truncated to 8 characters in the message.** The template's
  phone position holds 8 characters, so only the first 8 characters of the stored
  (20-character) contact number appear in the SMS. If contacts are stored with an
  area code prefix, the visible number may look wrong.
- **Error catalog inconsistencies:** messages 12 and 14 are defined but never used;
  the empty-list accept case reuses the SMS-count message (11) and the defensive
  empty-list check after entry reuses the same-day time message (09). Users may see
  a misleading message in these corner cases.
- **The SMS count derivation is unusual.** If system option record 0183 exists the
  available count is forced to zero, otherwise it equals a menu control value; the
  business intent (switch vs balance storage) is "Unable to determine from source
  code."
- **Silent exit when the default school is missing.** If the user's default school is
  not present in the school master, the program ends with no screen and no message.
- **The Return key on the handphone entry screen ends the whole run.** A user who
  accidentally presses Return while adding numbers loses the whole session
  (status 'NK', nothing sent).
- **Operating-hours key population:** the staged code builds the operating-hour
  lookup key from the operating-hour file's school-code field and the day-of-week
  code, but does not show where the school-code field is set; its runtime value is
  "Unable to determine from source code."
- **Commented-out code** (never silently ignored): the controller declares a
  message-text variable (160 characters) that is commented out and replaced by the
  two-part message text fields (256 + 203). No column-7 minus commented-out lines were
  found in the staged RPG.

## 12. Considerations for Modernisation

- Allow configurable templates per message type instead of a hardcoded number, and
  let the user review the final text before sending.
- Derive the recipient list automatically from a trial-lesson registration/enquiry
  record (where one exists) instead of manual one-by-one number entry.
- Widen the phone position in the message template (or insert the full stored number)
  so the sender number is never truncated.
- Repair the error catalog: use the defined "no record selected" and "invalid mobile
  number" messages where appropriate instead of reusing unrelated texts.
- Centralise the work-file member lifecycle (MBRGET/ADDMBR/ZAPMBR) into a shared
  utility with error handling; the controller currently assumes the calls succeed.
- Surface the available SMS count on screen, rather than failing with a single error
  message.
- Make the Return key on the handphone entry screen go back to the list instead of
  ending the run, or add a confirmation prompt.
- Add confirmation of what MKT660 does (sending channel, logging, retry) as part of
  any modernisation effort, since it is outside the staged source.
