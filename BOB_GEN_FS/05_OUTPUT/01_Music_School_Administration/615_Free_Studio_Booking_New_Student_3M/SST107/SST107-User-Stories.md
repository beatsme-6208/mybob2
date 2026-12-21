# Free Studio Booking-New Student-3M
## User Stories (Business View)

> Module: S615 -- Music School Administration
> Called program: SST107CL (CL controller) / SST107 (OPM RPG)
> Source basis: staged source only (SST107CL.CLP, SST107.RPG, SST107FM.DSPF)
> Standard: Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md)
> Generated: 2026-12-20 (v1.0 restored after the takeover v2.0 misread the
> sequence-area change markers as comment markers; the age-based household
> routing is ACTIVE in the source)

## About This Document

User stories for the "Free Studio Booking-New Student-3M" module (S615),
written in plain business language. RPG field names, indicator numbers,
opcodes and source line numbers are excluded. Screen references use the menu
name plus the green-screen title shown in the display file.

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 | Authorisation and clean temporary work space |
| Epic 2: Choosing the Class | US-003, US-004, US-005, US-006 | Template preview, class search, authorisation and date rules, class details |
| Epic 3: Recipient Contact and Message | US-007, US-008, US-009 | School contact, message preview, parent/guardian routing |
| Epic 4: Selecting Students and Sending | US-010, US-011, US-012 | Student list, selection and balance, hand-off to SMS delivery |
| Epic 5: Leaving Without Sending | US-013 | Cancel with no side effects |

## How to Access This Module

The module is opened from the Music School Administration menu, option
"Free Studio Booking-New Student-3M", which calls the controller program
SST107CL. The controller checks the signed-on user's school authorisation
before any screen appears.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- "Free Studio Booking-New Student-3M" | Unable to determine from source code (menu definition not staged) | SST107CL |

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs

As a system owner, I want the module to verify that the signed-on user is an
authorised school user before anything is displayed, so that promotional SMS
can only be initiated by staff with the required school access.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the signed-on user, when the module starts, then the shared
    authorisation program is asked to check access type "SCH" at minimum level
    1 for program "SST107".
  - Given a user who passes the check, then the user's default school is used
    as the starting school for the session.
  - Given a user who fails the check, then the program ends immediately with
    no screen, no temporary data and no SMS.
- Business Rules Covered: BR-001

### US-002 | Get a clean temporary work space for every session

As a system owner, I want each session to work in its own private,
pre-cleared temporary work space that is removed afterwards, so that one
operator's batch can never mix with another operator's or with leftovers from
a crashed session.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given a session start, then a private work member is created for the batch
    list, the batch text and the logical batch list.
  - Given leftover records from a previous session, then they are deleted
    before the entry screen appears.
  - Given session end (success or cancel), then the temporary members are
    deleted and the file overrides removed.
- Business Rules Covered: BR-002

## Epic 2: Choosing the Class

### US-003 | See the fixed SMS template and its wording before entering anything

As a school administrator, I want the exact SMS wording to be visible as a
preview from the first screen, so that I always know what will be sent before
I pick a class.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given a start, then the fixed template (number 56, hardcoded) is loaded
    and displayed as a live preview.
  - Given the template does not exist, then "Template Message does not exist."
    (11) is shown and no further work is possible.
  - Given the template is not active, then "Template Message is not active,
    not allow to send." (09) is shown and no further work is possible.
  - Given the default school's SMS contact, then the preview already contains
    the store name and contact phone inserted into the template.
- Business Rules Covered: BR-003, BR-010
- User Interface: Free Studio Booking-New Student-3M, entry screen
  (green-screen title: 'SST107-1'), mode: Key Entry. Fields: system date and
  time, error line, message preview, class number, school contact phone, name
  appeared in SMS. Action keys: Cmd 01 = Return, Cmd 02 = Search Class #,
  Cmd 03 = School Contact# (after a class is set), Cmd 05 = View Class Detail
  (after a class is set), Cmd 07 = Accept.

### US-004 | Pick a class by number or by searching

As a school administrator, I want to enter a class number directly or find one
through the class search, so that I can target the right class quickly.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the entry screen, when I press Cmd 02, then the class search program
    is offered with my default school as the starting point.
  - Given the search returns zero, then "Please enter a valid class number."
    (02) is shown.
  - Given the class does not exist in the class master, then
    "Class #       does not exist !" (03) is shown with the class number in
    alphabetic form.
  - Given a valid class, then the class becomes active and its school drives
    the subsequent contact and date checks.
- Business Rules Covered: BR-006
- User Interface: entry screen (green-screen title: 'SST107-1'), mode: Key
  Entry; class number field with numeric (4-digit display) editing.

### US-005 | Be validated on school authorisation and the class commence date

As a system owner, I want cross-school access and the "new student" date
window to be enforced when a class is selected, so that users can only text
classes they are authorised for and only classes that genuinely belong to the
campaign.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the selected class belongs to another school, when the cross-school
    authorisation check (SGM527) is made, then a non-"Y" result shows
    "You are not authorised to send sms for this class." (01).
  - Given the user's authority level is below the program-specific level for
    SST107, then the class actual commence date must be earlier than today,
    otherwise error 13.
  - Given the same lower-authority situation, then the class actual commence
    date must be on or after the first day of the previous month, otherwise
    error 14.
  - Given the user's authority level is at or above the program-specific
    level, then no commence-date restriction applies.
- Business Rules Covered: BR-007, BR-008

### US-006 | View class details while working

As a school administrator, I want to pop up the class details from either
screen, so that I can confirm I am texting the right class without leaving the
module.

- Priority: P2 | Confidence: High
- Acceptance Criteria:
  - Given a class is active, when I press Cmd 05 on the entry screen or Cmd 03
    on the list screen, then the class details display program (SGM601) is
    shown for the class number.
  - Given I close the details, then I return to the screen I came from with my
    data intact.
- Business Rules Covered: --

## Epic 3: Recipient Contact and Message

### US-007 | Choose the school contact that appears in the SMS

As a school administrator, I want the correct school contact (phone and store
name) to appear in the message, with automatic selection when there is
exactly one and a pick screen otherwise, so that the SMS carries a valid
sender identity.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given the class's school has exactly one SMS-type contact, then it is used
    automatically without prompting.
  - Given the school has none or several SMS-type contacts, then the school
    contact selection program (SST862) prompts me to choose one.
  - Given I press Cmd 03 on the entry screen (after a class is set), then I
    can re-pick the contact at any time.
  - Given no contact phone can be resolved, then error 07 is shown.
  - Given the chosen contact's store name is blank, then error 10 is shown.
- Business Rules Covered: BR-009
- User Interface: entry screen (green-screen title: 'SST107-1'); fields:
  school contact phone, name appeared in SMS.

### US-008 | See the full message that will be sent

As a school administrator, I want the complete message text shown on both
screens, so that I am never surprised by the wording that goes out.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given any change of class or contact, when I return to a screen, then the
    preview is rebuilt with the new store name and phone in the template
    placeholder positions.
  - Given the list screen, when it opens, then the same full message is shown
    above the student list.
- Business Rules Covered: BR-010
- User Interface: message preview field on both screens (green-screen titles:
  'SST107-1' and 'SST107-2').

### US-009 | Have younger students texted through their parent or guardian

As a system owner, I want students younger than the configured household age
limit to receive the SMS via a parent or guardian number, so that minors are
reached through an adult.

- Priority: P1 | Confidence: Medium
- Acceptance Criteria:
  - Given the household age limit is configured, when a student's age is below
    the limit, then the student's own number is bypassed and the household
    phone list is used.
  - Given a household phone is used, then the list row is labelled "Father",
    "Mother" or "Guardian".
  - Given the age limit is not configured (zero), then the rule is disabled.
  - Given no valid household number exists, then the student appears in the
    list but is not selectable.
- Business Rules Covered: BR-005, BR-012

## Epic 4: Selecting Students and Sending

### US-010 | See the list of class students with the phone number that will be used

As a school administrator, I want a paged list of the class's currently
enrolled students showing enrolment dates, the phone number to be used and its
source, so that I can verify recipients before sending.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given a class is active, when I accept on the entry screen, then the list
    screen opens with the class header (class number, school name, course
    unit, actual dates, and today's teaching day/time and teacher when a
    schedule covers today).
  - Given a student is currently enrolled (no end date, start not after
    today, start not equal to end), then the student appears in the list.
  - Given a valid own mobile, then the row shows that number labelled
    "Student".
  - Given the age-below-limit or household fallback applies, then the row
    shows the household number labelled "Father"/"Mother"/"Guardian".
  - Given no valid number is found, then the row appears but cannot be
    selected.
  - The list pages 6 rows at a time with roll keys.
- Business Rules Covered: BR-011, BR-012, BR-005
- User Interface: student list screen (green-screen title: 'SST107-2'), mode:
  Detail (subfile). Columns: Sel, #, Name, Start Date, End Date, Phone From.
  Action keys: Cmd 01 = Return, Cmd 03 = Class Details, Cmd 07 = Accept,
  "Roll Keys to Page".

### US-011 | Select the students to be informed and respect the SMS balance

As a school administrator, I want to mark exactly the students who should
receive the SMS, with the system enforcing the SMS balance and selection
discipline, so that an over-balance or malformed batch can never be sent.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given the selectable count exceeds the SMS balance, then error 05 is shown
    and the batch cannot proceed.
  - Given no selectable student, then error 06 is shown on the entry screen.
  - Given Accept on an empty list, then error 04 is shown.
  - Given an invalid selection character, then error 08 is shown and the marks
    are cleared.
  - Given no row marked "X" at Accept, then error 06 is shown.
- Business Rules Covered: BR-004, BR-013

### US-012 | Hand the accepted batch to the SMS delivery program

As a school administrator, I want the accepted batch to be written up and
handed to the shared SMS delivery program, so that the messages are sent and
logged centrally.

- Priority: P0 | Confidence: High
- Acceptance Criteria:
  - Given Accept with a valid selection, then per selected student a batch
    list row and a per-student message row are written.
  - Given the batch is accepted, then the controller calls SST895 with tags
    "by class number", "from school", "student", the school number and the
    message texts.
  - Given the operator returned without accepting, then no delivery call is
    made.
- Business Rules Covered: BR-014, BR-015, BR-016

## Epic 5: Leaving Without Sending

### US-013 | Leave the module without sending anything

As a school administrator, I want to back out at any point without side
effects, so that I can check a class and decide not to send.

- Priority: P1 | Confidence: High
- Acceptance Criteria:
  - Given Cmd 01 on the entry screen, then the module ends, the work space is
    removed and no SMS is sent.
  - Given Cmd 01 on the list screen, then I return to the entry screen with my
    class and contact intact.
- Business Rules Covered: BR-017

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Delivery program not staged | SST895 behaviour, failure handling and logging are Unable to determine from source code | US-012 |
| Contact selection prompt not staged | SST862 pick screen layout Unknown | US-007 |
| Mobile validation not staged | CHKMBL rules beyond the "+65" prefix Unknown | US-010 |
| Hardcoded template | Template 56 is hardcoded | US-003 |
| Household age limit source | Generic options-file value controls routing | US-009 |
| Leftover error message | Error 12 is a leftover from another module, never shown | -- |
| No re-sending guard | Same class can be texted again the same day | US-012 |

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
