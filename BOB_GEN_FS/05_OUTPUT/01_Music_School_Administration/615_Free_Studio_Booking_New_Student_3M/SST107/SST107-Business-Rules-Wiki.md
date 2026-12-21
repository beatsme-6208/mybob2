# Free Studio Booking-New Student-3M
## Business Rules Wiki (Business View)

> Module: S615 -- Music School Administration
> Controller: SST107CL (CLP) | Main program: SST107 (OPM RPG)
> Source basis: staged source only (SST107CL.CLP, SST107.RPG, SST107FM.DSPF)
> Standard: Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md)
> Generated: 2026-12-20 (v1.0 restored after the takeover v2.0 misread the
> sequence-area change markers as comment markers; the age-based household
> routing is ACTIVE in the source)

## About This Document

This wiki describes the business behaviour of the "Free Studio Booking-New
Student-3M" module in plain business language. It is intended for business
users, support staff and future developers. No RPG field names or indicator
numbers are used in the prose. Screen references use the menu name plus the
green-screen title shown in the display file.

The module sends an SMS about the free studio booking offer (first 3 months)
to the students of a newly commenced class. The operator selects the class,
confirms the school contact that signs the message, reviews the list of
students with a usable phone number, marks the recipients, and accepts. The
accepted batch is handed to the shared SMS delivery program by the controller.

## System Overview

SST107 ("Free Studio Booking-New Student-3M", S615) sends a promotional SMS
about free studio booking for the first 3 months to new students of a selected
class. The controller authorises the signed-on user as a school user (access
type "SCH", minimum level 1, program "SST107"), creates a private per-session
work space in the temporary batch files, and calls the main program.

The main program shows an entry screen with a live preview of the fixed SMS
template (number 56, hardcoded), a class search with existence, cross-school
authorisation and class-actual-commence-date window validation, and a school
SMS contact resolver (automatic when the school has exactly one contact,
otherwise an operator pick screen). Accepting on the entry screen loads the
class detail and today's schedule and opens the selection screen, a paged
list of the class's currently enrolled students showing the phone number that
will be used per student (the student's own valid mobile, or the
parent/guardian number from the household phone list when the student is
below the configured household age limit or has no valid own number).
Accepting a selection writes one batch-list row and one per-student message
row per selected student; the controller then hands the batch to the SMS
delivery program and removes the temporary work space.

Key characteristics:

- Template 56 is hardcoded; wording is not editable in this module.
- The SMS balance must cover the count of selectable students.
- The "new student, first 3 months" window is enforced by the class actual
  commence date (previous month) for users whose authority level is below the
  program-specific level for SST107.
- All SMS sent are logged centrally; the screen warns the operator is
  responsible for the content.

## How to Access This Module

The module is opened from the Music School Administration menu, option
"Free Studio Booking-New Student-3M", which calls the controller program
SST107CL. The controller checks the signed-on user's school authorisation
before any screen appears, so a user without the required access level never
sees the module.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- "Free Studio Booking-New Student-3M" | Unable to determine from source code (menu definition not staged) | SST107CL |

## Process Flow (Business View)

1. The menu option calls the controller; the signed-on user is authorised as
   a school user.
2. A private, pre-cleared temporary work space is created for the session.
3. The fixed template (56) is loaded, checked to exist and be active, and its
   wording is previewed with the default school's contact details inserted.
4. Screen 1: the operator searches a class (Cmd 02). The class must exist,
   the operator must be authorised for the class's school, and -- for
   lower-authority users -- the class actual commence date must fall in the
   previous month. The school SMS contact is resolved (automatic or pick
   screen), the student list is rebuilt, and the SMS balance is checked.
5. Cmd 07 (Accept) on screen 1 loads the class detail and today's schedule
   and opens the selection screen.
6. Screen 2: the operator browses the paged student list and marks rows "X".
7. Cmd 07 (Accept) on screen 2 validates the selection, writes the batch to
   the work files, returns to the controller, which hands it to the SMS
   delivery program and removes the temporary work space.

## Business Rules

### BR-001: School User Authentication Required

The controller asks the shared authorisation program (SGM580) to verify the
signed-on user for access type "SCH" (school), at minimum access level 1, for
program "SST107". The authorisation result also supplies the user's default
school number, which is used throughout the session.

- Pass: the user is a valid school user with at least the minimum level; the
  module continues and the default school drives the initial screen.
- Fail: the authorisation program returns a non-"OK" cancel code; the
  controller ends the program immediately -- no screens, no temporary files,
  no SMS.

### BR-002: A Temporary Per-Session Work Space Is Created and Removed

For each session the controller creates a dedicated private member in the
temporary work files (batch list, batch text, and the logical view of the
batch list), overrides the files to that member, and after the main program
finishes it removes the overrides and deletes the members. Any leftover
records from a previous session in those members are also deleted at the start
of the main program.

- Pass: every session works on an isolated, empty work space; nothing is left
  behind.
- Fail: (no user-visible failure; this is session hygiene.)

### BR-003: SMS Template Number 56 Is Hardcoded And Must Exist And Be Active

The message wording is fixed: template number 56 is hardcoded in the program.
Before the entry screen is shown, the template must exist in the SMS template
file and its status must be active ("A").

- Pass: the template loads and its wording is shown as a live preview on the
  entry screen.
- Fail: if the template does not exist the operator sees
  "Template Message does not exist." (11); if it exists but is not active the
  operator sees "Template Message is not active, not allow to send." (09). No
  sending is possible.

### BR-004: SMS Balance Must Cover The Batch

The available SMS balance quantity is read from the system option file at
program start (zero if no option record exists). After the student list is
built, if the number of students who have a usable phone number exceeds the
SMS balance, the module stops with
"SMS bal qty is not sufficient for this class to send message." (05).

- Pass: the batch can proceed to selection.
- Fail: the operator must release SMS balance or choose a different class; the
  balance error remains on screen.

### BR-005: Younger Students Are Texted Via Their Household (Parent Or Guardian)

A household age limit is read from the options file at program start (zero
when no value is configured, which disables the rule). For each student, the
age is computed from the date of birth against the system date. When the
student's age is below the household age limit, the student's own number is
not used; instead the household phone list for the student's household is
searched and the first valid number is used, labelled with the contact's type
(Father, Mother or Guardian).

- Pass: the message reaches the parent or guardian of a young student.
- Fail: (silent routing rule -- no message; if no valid household number
  exists the student simply appears as not selectable, see BR-012.)

### BR-006: Class Must Exist And Be Entered

The class number may be typed directly on the entry screen or found through
the class search program (SGM602), which is offered with the user's default
school as the starting point. After a search, a zero class number is rejected
with "Please enter a valid class number." (02), and the class must exist in
the class master -- otherwise "Class #       does not exist !" (03) is shown,
with the class number rendered in alphabetic form.

- Pass: a valid, existing class is active and its school drives the contact
  and date rules.
- Fail: the operator stays on the entry screen with the error.

### BR-007: School Authorisation Is Re-checked For The Selected Class

When the selected class belongs to a school other than the user's default
school, the shared cross-school authorisation program (SGM527) is called with
the user and the class's school.

- Pass: the user is authorised for that school; processing continues.
- Fail: the user sees "You are not authorised to send sms for this class."
  (01) and must choose another class.

### BR-008: Class Actual Commence Date Must Fall In The Previous Month (For Lower Authority Users)

The user's own school authority level is compared with the program-specific
authority level recorded for SST107 in the school program authority file
(zero when no record exists). When the user's level is below that
program-specific level, the class's actual commence date is windowed:

- it must be earlier than the system date, otherwise
  "Not allow for class actual commence date >= system date." (13);
- it must be on or after the first day of the previous calendar month,
  otherwise "Class actual comm date must be within 1 mth before sys mth."
  (14).

Users whose authority level is at or above the program-specific level are
exempt from both date checks and may select any class.

- Pass: the class is treated as a "new student" class (commenced in the last
  month).
- Fail: the operator must pick a class that commenced within the allowed
  window.

### BR-009: The School SMS Contact Is Required (Phone And Store Name)

For the active class's school, the module fetches the school's SMS contact(s)
from the school contact file (contacts of type "S"). When exactly one such
contact exists, it is used automatically. When there is none or more than one,
the operator is prompted to pick one through the school contact selection
program (SST862). The operator may also re-pick the contact at any time via
command 03 on the entry screen.

- Fail cases: if no contact phone number is available the module shows
  "Contact phone number not found.Pls check SMS school contact file." (07);
  if the store name is blank it shows "Store Name is blank, check School
  Contac# !" (10).

### BR-010: The SMS Text Is Built From The Template With Placeholders Replaced

The final message is the template text with placeholders replaced:

- the school's store name and the contact phone number are written into fixed
  positions inside the template (positions 87-94 and 104-111 of the
  template);
- for each selected student, a per-student message is built by replacing the
  name area of the template (positions 6-49) with the student's name as held
  in the student detail record.

The message is tagged for the delivery program as: source "by class number",
origin "from school", destination "student".

- Pass: the preview on screen is exactly what will be sent.
- Fail: (build cannot fail independently; missing inputs are caught by BR-009
  and BR-012.)

### BR-011: Only Currently Enrolled Students Are Listed

The student list is built from the student class enrolment records of the
selected class. A student is included only when:

- the enrolment has an end date that is not set (still enrolled) and the
  enrolment start date differs from the end date; and
- the enrolment start date is not after the system date (enrolments that
  commence in the future are skipped -- change marker 25085).

The list also shows the enrolment start and end dates, and the list screen
header shows the class number, school name, course unit, class actual
commence/end dates, and -- when a schedule covering today exists for the
class -- the teaching day, start/end time and teacher number/name for today's
lesson.

- Pass: the list reflects the current class population.
- Fail: (no error; a class with no qualifying enrolments produces an empty
  list and error 06, see BR-013.)

### BR-012: A Student Is Selectable Only If A Valid Mobile Number Is Found

A phone number is usable only when it starts with the international prefix
"+65" and the digits after the prefix pass the mobile number validation
program (CHKMBL).

- Student's own number: if the student has a number that passes validation,
  the row is selectable and labelled "Student". A blank or invalid own number
  falls through to the household search (BR-005 routing also lands here).
- Household numbers: the household phone list is searched in order; the first
  number that starts with "+65" and passes validation is used, labelled
  "Father", "Mother" or "Guardian" according to the contact type stored
  against the number.
- A student for whom no valid number is found appears in the list but is not
  selectable.

### BR-013: Selection Discipline On The Student List

On the selection screen:

- the list must not be empty, otherwise
  "There is no record in the browse list. Please check." (04);
- every row's selection field must contain "X" (selected) or be blank; any
  other character is rejected with "Pls use 'X' to select student." (08) and
  the offending marks are cleared back to blank;
- at least one row must be marked "X", otherwise
  "There is no record selected for SMS to be sent." (06).

The same "at least one selectable" check runs on the entry screen after the
list is built (error 06), so an unusable class is flagged early.

### BR-014: On Final Acceptance, Per-Student Records Are Written To The Work Files

When the operator accepts the batch (command 07 on the selection screen), each
selected student produces two records in the session work files:

- a batch list record: student number, student name, phone number, class
  number, school number, teacher contact name, and the start/end time of the
  class schedule covering today;
- a batch text record keyed by student number: the per-student message
  (template with the student's name inserted) plus the message text part that
  carries the school name and contact phone.

- Pass: the work files hold exactly the accepted batch, ready for delivery.
- Fail: (validation failures are covered by BR-013; nothing is written and
  the operator stays on the selection screen.)

### BR-015: The Controller Hands An Accepted Batch To The SMS Sender Only On Success

Only when the main program returns the "OK" status does the controller call
the SMS delivery program (SST895), passing the message source ("1 " = by class
number), origin ("SCH" = from school), the selected school number,
destination ("C" = student), and the message texts. The internal behaviour of
the delivery program is outside this module -- Unable to determine from
source code (SST895 is not staged).

- Pass: the accepted batch is sent (and logged, per the screen note).
- Fail: on any other status the controller skips the delivery call and only
  cleans up.

### BR-016: The Batch Is Tagged By Class Number

The message source is set to the "by class number" mode and carries the user's
default structure number and the school number resolved from the menu control
record; the delivery program uses these tags to log which class and school the
SMS belongs to.

- Pass: every sent SMS can be traced back to a class and a school in the SMS
  log.
- Fail: (no user-visible failure.)

### BR-017: Returning From Entry Cancels Without Sending

Command 01 (Return) on either screen ends the module: the main program returns
a non-"OK" status, the controller performs no delivery call, and the
temporary work space is removed. No SMS is sent.

- Pass: the operator can back out at any time with no side effects.
- Fail: (n/a.)

## Validation Rules (Business View)

- The signed-on user must be an authorised school user (access type "SCH",
  minimum level 1) before the module runs.
- The fixed SMS template (number 56) must exist and be active.
- The class number must not be blank and must exist in the class master.
- A class belonging to another school requires cross-school authorisation for
  the signed-on user.
- For lower-authority users, the class actual commence date must be earlier
  than today and on or after the first day of the previous calendar month.
- The school SMS contact must have both a phone number and a store name.
- The SMS balance must cover the number of selectable students in the class.
- At least one selectable student must exist in the class.
- On the selection screen: the list must not be empty, the selection field
  accepts only "X" or blank, and at least one "X" is required.
- A phone number is usable only if it starts with "+65" and passes mobile
  validation.
- Only currently enrolled students (no enrolment end date, enrolment start not
  after today) are listed.

## Data Entities (Business View)

| Entity (business term) | Role in this module |
|---|---|
| Class master | The class being texted; existence, school, course unit, actual dates |
| Class schedule | Schedules of the class; the one covering today supplies day/time and teacher |
| Course unit | Course unit of the class (display) |
| Teacher master | Teacher contact name for the schedule (display + batch record) |
| Student master | Student full name (list display) |
| Student detail | Student name used in the message, date of birth, own mobile, household number |
| Student class enrolment | Per-class enrolment records; determines who is listed |
| Household phone | Parent/guardian phone numbers and contact type (F/M/G) |
| SMS template | Fixed template 56 (wording, status) |
| School contact | School SMS contacts (type "S"): phone and store name |
| School master | School name for the list screen header |
| School user authority | User's authority level at the default school |
| School program authority | Program-specific authority level for SST107 |
| System option | SMS balance quantity; household age limit |
| SMS batch list | Session work file: one row per selected student |
| SMS batch text | Session work file: per-student message, keyed by student number |

Full entity definitions, the ERD diagram and relationships are in the
companion ERD document (SST107-ERD.md) and section 9A of the Complete
Functional Specification.

## External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 | School user authorisation (controller) | Available (CTLSRC) |
| SST895 | SMS delivery of the accepted batch (controller) | Not found (not staged) |
| SGM602 | Class number search (Cmd 02) | Available (SCSRC) |
| SGM527 | Cross-school user authorisation | Available (SCSRC) |
| SST862 | School SMS contact selection | Not found (not staged) |
| SGM601 | View class details (Cmd 05 / Cmd 03) | Available (SCSRC) |
| SST509 | Age computation from date of birth | Available (SCSRC) |
| GETALP | Numeric-to-alphabetic class number | Available (SCSRC, staged in _SUBPROGRAMS) |
| CHKMBL | Mobile phone validation | Not found (not staged) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| TBLF04 | Table lookup (day of week) | Available (MMSRC) |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | Session work member lifecycle (controller) | Not found (staged stub only) |

## Security

- Program-level gate: the shared authorisation program is asked to verify the
  signed-on user for access type "SCH" at minimum level 1 for program
  "SST107". A non-"OK" result ends the program before any screen appears.
- Cross-school gate: the user must be authorised for the class's school when
  it differs from the user's default school.
- Authority-window gate: the user's authority level compared with the
  program-specific level for SST107 decides whether the class commence-date
  window (previous month only) applies.
- Session isolation: a private per-session work space, removed at the end.
- Content control: the template is fixed and must be active; the screen warns
  that all SMS are logged and the operator is responsible for the contents.

## Error Messages (verbatim)

| No | Message | When |
|---|---|---|
| 01 | You are not authorised to send sms for this class. | Cross-school authorisation failed |
| 02 | Please enter a valid class number. | Blank/zero class after search |
| 03 | Class #       does not exist ! | Class not found in the class master |
| 04 | There is no record in the browse list. Please check. | Accept on an empty student list |
| 05 | SMS bal qty is not sufficient for this class to send message. | Selectable count exceeds the SMS balance |
| 06 | There is no record selected for SMS to be sent. | No selectable student, or nothing marked "X" |
| 07 | Contact phone number not found.Pls check SMS school contact file. | No school contact phone resolved |
| 08 | Pls use 'X' to select student. | Selection field holds an invalid character |
| 09 | Template Message is not active, not allow to send. | Template 56 not active |
| 10 | Store Name is blank, check School Contac# ! | Contact store name blank |
| 11 | Template Message does not exist. | Template 56 not found |
| 12 | Please enter road name, period of road closure. | Not referenced anywhere in this program (leftover from another module) |
| 13 | Not allow for class actual commence date >= system date. | Lower-authority user; commence date not in the past |
| 14 | Class actual comm date must be within 1 mth before sys mth. | Lower-authority user; commence date older than the previous month |

Contact labels: 01 Student, 02 Father, 03 Mother, 04 Guardian.

No error handling for delivery failure is visible in this module (the
controller does not inspect a return status after the delivery call) --
Unable to determine from source code.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know |
|---|---|
| Delivery program not staged | SST895 is not in the staged source; actual send behaviour, failure handling and logging are Unable to determine from source code |
| Contact selection prompt not staged | SST862 is not staged; the exact pick screen is Unable to determine from source code |
| Mobile validation not staged | CHKMBL is not staged; rules beyond the "+65" prefix are Unable to determine from source code |
| Hardcoded template | Template 56 is hardcoded; campaign wording changes require template maintenance at that fixed number |
| Household age limit source | A generic options-file value controls parent/guardian routing; misconfiguration silently changes recipients |
| Leftover error message | Error 12 ("Please enter road name, period of road closure.") is a leftover from another module and is never shown |
| No re-sending guard | The same class can be texted again the same day; only the central SMS log records history |

## Considerations for Modernisation

1. Make the campaign template configurable instead of hardcoded to number 56.
2. Name and document the household age limit and SMS balance configuration
   values.
3. Show per-student send results (sent/failed) instead of an opaque hand-off.
4. Add a duplicate-send guard per class and campaign period.
5. Surface a visible reason when a student row is not selectable (missing/
   invalid number) instead of a silently unselectable row.
6. Present the authority-level rules (user level vs program-specific level)
   in an admin screen.
7. Replace the private-member temporary files with a transaction-scoped store.
8. Combine the two screens into one modern page: class selector, message
   preview and recipient checklist.

## Modification History

From the source header and change markers:

| Change | Description |
|---|---|
| 18/04/2023 (original, JANICE TAY) | Created: "Send to inform Free Studio Booking for new student for first 3 months". Header note: hard code message template number 56. |
| 201224 (TAYLH) | Message text change requested by EDU/MD: if age < household limit, send to parent or guardian. Added the options-file age limit read (into WAGEL), the SST509 age computation, and the age-below-limit household routing (ALL ACTIVE in the staged source, byte-verified). |
| 25085 | Skip enrolments whose start date is after the system date in the list build. |
| 07122 | Household lookup switched to the household phone list; the older household master file spec and its chain block are commented out. Added the active check after the household lookup: if no household number was found, the row is blanked and marked not selectable. |
| 03015 | Batch list record name changed from the student master name to the detail-record name; the old move line is commented out. |

Commented-out code (noted per the project rule, not ignored):

- Controller: a message text variable declaration is commented out (superseded
  by the two active message text variables).
- RPG: the file spec for the older household master is commented out (07122).
- RPG: the chain block to the older household master is commented out (07122),
  superseded by the household phone list lookup.
- RPG: the move of the student master name into the batch record is commented
  out and replaced by the detail-record name (03015).
- RPG: a combined conditional test beside the contact-phone check is commented
  out and not active.
- RPG: the pipe ('|') and 5-digit change dates (07122, 20124, 25085, 03015)
  in the sequence area (columns 1-5) are house change markers and are
  compiler-ignored; the lines carrying them are active code. Only a '*' or '-'
  in column 7 marks a commented-out line (byte-verified against the staged
  file on 2026-12-20).
- Error text 12 ("Please enter road name, period of road closure.") is present
  in the message table but never referenced by the program.
