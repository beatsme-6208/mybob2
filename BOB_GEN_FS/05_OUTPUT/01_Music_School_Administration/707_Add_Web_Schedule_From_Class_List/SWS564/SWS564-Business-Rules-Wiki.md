# Add Web Schedule From Class List

## Business Rules Wiki (Business View)

> Module S707 - Program SWS564 - Batch 11 (S601-S765)
> Reverse-engineered from staged source only. No AS/400 access was used.

---

## About This Document

This wiki describes the business behaviour of the "Add Web Schedule From Class List"
module in Business View terms: what the user sees, what the system decides, and why.
It contains no RPG field names, indicator numbers, or opcode references in its prose;
technical evidence lines cite source locations for traceability only.

**Sources used (all staged locally):**

| Source | Location | Extent |
|---|---|---|
| SWS564.RPG | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564.RPG | 1113 lines (full) |
| SWS564FM.DSPF | 01_SOURCE_FILE\SWS564_Add_Web_Schedule_From_Class_List\SWS564FM.DSPF | 276 lines (full) |
| Dependency sources and file definitions | 01_SOURCE_FILE\_SUBPROGRAMS and module folders | as listed in section 8 |

**Document standard:** Business View v2. ASCII only. No images.

---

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
Version History

---

## 1. System Overview

"Add Web Schedule From Class List" lets a school administrator publish existing
classes onto the school's web schedule in one interactive session.

The user opens the module with two dates:

- **Date Publish To Web** - the first day the class may appear on the web.
- **Date Remove From Web** - the last day the class may appear on the web.

The system then scans the class list for classes that qualify, shows them in a
browsable list (with search modes), and on the user's command writes one web
schedule record per selected class into the WMT Class Schedule file. Each written
record carries the class, school, course unit, schedule day and time, computed
course fee, GST rate, the publish/remove window, and a full audit trail
(user, date, time).

The module is read-mostly: it only ever *writes* to the WMT Class Schedule file.
It never changes the class master, never deletes anything, and never submits batch
jobs - everything happens inside the user's interactive session.

---

## 2. How to Access This Module

- Menu function **S707 - Add Web Schedule From Class List** calls the program
  directly. No controlling CL program was staged, so no pre-menu checks can be
  described from source. Access in practice is enforced by the calling menu and by
  IBM i object authority to the program and its display file.
- The first screen presented is the **date entry screen** (two dates plus the
  command-key bar). Cmd01 (Return) exits the module from any screen.

---

## 3. User Stories

The full user-story set lives in `SWS564-User-Stories.md`. In summary:

- As a school administrator I enter a publish window and get a filtered list of
  classes that can go on the web, so that I only see classes that genuinely qualify.
- As a school administrator I can search the candidate list by school, course,
  unit, month and day, or directly by class number, so that I can find any class
  quickly.
- As a school administrator I mark classes and press the proceed key to publish
  them with the correct fee and GST rate, so that the web schedule is accurate
  without manual price lookups.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication; Menu and Object Authority Only

The program contains no sign-on, password, or user-authority check of its own, and
no controlling CL program was staged for this module. Anyone who can reach menu
function S707 and holds IBM i object authority to the program reaches the module
directly.

**Source:** SWS564.RPG - absence of any authentication call in all 1113 lines; no
CLP staged in the module folder.

### BR-002: All Work Runs in the User's Interactive Job (No Batch Job)

The program never submits a batch job. Candidate scanning, fee calculation, and
record writing all happen inside the interactive session while the user watches.

**Source:** SWS564.RPG - absence of any job-submission operation in all 1113 lines.

### BR-003: The Internal User Number Comes From the Menu Preference File

On start-up the program looks up the signed-on user's profile in the menu
preference file to resolve the internal user number. This number is stamped into
the audit fields (created by / updated by) of every web schedule record written.

**Source:** SWS564.RPG L109 (menu preference lookup by user profile); audit fields
written in the record-write routine L887-L926.

### BR-004: Both Web Window Dates Are Mandatory

The user must key both Date Publish To Web and Date Remove From Web. Pressing the
proceed key (Cmd07) with the publish date blank raises "Date Publish To Web must
not be blank !"; with the remove date blank it raises "Date Remove From Web must
not be blank !". The user stays on the date screen in both cases.

**Source:** SWS564.RPG L173 (publish blank check), L215 (remove blank check).

### BR-005: Both Dates Must Be Valid Calendar Dates

Each date is passed to the date-validation service. A date that is not a valid
calendar date raises "Invalid Date keyed in !" and the user stays on the date
screen.

**Source:** SWS564.RPG L178 and L220 (date-validation calls), L182 and L224 (error
raise).

### BR-006: Both Dates Must Be Within the Allowed Year Range

Each date is also passed to the year-range service, which rejects dates outside
the permitted year window with its own message text (up to 40 characters). The
year-range service source is a placeholder, so its exact rule cannot be quoted.

**Source:** SWS564.RPG L187 and L229 (year-range calls).

### BR-007: The Remove Date Cannot Be Earlier Than the Publish Date

After both dates pass validity checks, the program compares them. If the remove
date falls before the publish date it raises "Date Remove From Web cannot be
EARLIER than Date Publish !" and the user stays on the date screen.

**Source:** SWS564.RPG L241 (date conversion), L249 (error raise).

### BR-008: The Publish Date Cannot Be Earlier Than Today

The program compares the publish date against the system date (obtained from the
date service). If the publish date is in the past it raises "Date Publish To Web
cannot be EARLIER than system date." and the user stays on the date screen.

**Source:** SWS564.RPG L199 (system date fetch), L207 (error raise).

### BR-009: Two Search Modes Are Available, Toggled by a Command Key

The candidate list can be searched in two modes, switched with the toggle command
key (Cmd05):

1. **School / Course / Unit / Month / Day** - the default mode, with pop-up lookups
   for school (Cmd02), unit (Cmd03), course (Cmd06), and a key picker (Cmd04).
2. **School / Class Number** - a narrower search by school and class number.

The screen legend labels the two modes as search options 01 and 02.

**Source:** SWS564.RPG L274 and L371 (mode toggle), L1018-L1040 (toggle routine),
SWS564FM.DSPF legend lines and the mode-specific field sets.

### BR-010: The Month Search Defaults to a Window of the Entered Month Plus 30 Days

In month/day search mode the program builds its candidate window from the entered
year and month, extending the scan 30 days forward from the start of that month.

**Source:** SWS564.RPG L603-L647 (search-option setup routine).

### BR-011: The Day Code Can Be Chosen From a Popup and Is Validated

Typing the question-mark key in the day field opens the day-code list popup; the
chosen code is validated by the day-validation service before the search runs. An
invalid day raises "Please enter valid day code."

**Source:** SWS564.RPG L495 (day-code list call), L508 (day validation call), L514
(error raise); SWS564FM.DSPF day field prompt.

### BR-012: Lookup Popups Provide School, Unit, and Course Selection

- Cmd02 opens the school selector (the selector program source is a staged
  placeholder, so its internals are not documented here).
- Cmd03 opens the unit selector (the selector program was not found in the staged
  sources).
- Cmd06 opens the course selector, which is the existing course web-course enquiry
  program; the staged copy matches the two-parameter interface used here.
- Cmd04 opens the key picker screen. Separately, at start-up the user's school
  access record pre-fills the mode-1 school search field. The picker screen itself
  shows two key rows that the program never populates (see Known Gaps).

**Source:** SWS564.RPG L298 (school selector call), L312 (unit selector call), L346
(course selector call), L1071-L1092 and L113 (key picker).

### BR-013: Only Active, Normal-Typed Classes Are Candidates

A class qualifies as a candidate only if it is not in deleted status and its type
is the normal (non-special) type.

**Source:** SWS564.RPG L652-L857 (candidate load routine - class status and class
type filters).

### BR-014: The Class Must Start Inside the Publish Window

A candidate class must have an actual start date that is after the Date Publish To
Web and not before the Date Remove From Web. The lower bound against the remove
date was added by the 240524 change; before that change only the publish-date
bound applied.

**Source:** SWS564.RPG L652-L857 (candidate load routine); header change note
"240524" for the remove-date bound.

### BR-015: Master-File Existence Is Required for Class, Course Unit, and School

Each candidate row is skipped unless: the class exists in the class master, the
course unit exists in the course unit master, and the school exists in the school
master. A failed school check raises the school error message in the search screens
and skips the row during the load scan.

**Source:** SWS564.RPG L386 and L392 (school existence), L687 (class master
check), L698 (course unit check).

### BR-016: The Course Unit Must Be a Valid Web Unit

The unit is checked against the web course unit file: some web course detail record
for the unit must span the system date for the unit to be considered web-publishable.
The web course files were not staged, so the exact field layout behind this check
cannot be described; the business effect is that only units currently live on the
web can be published.

**Source:** SWS564.RPG L443, L450-L461 (web unit validity scan), L702 (validity
check in load).

### BR-017: A Class Subject Schedule Row Must Span the Class Actual Start Date

For each candidate class the program finds the class subject schedule row that
covers the class's actual start date:

- Rows that end before the class starts are skipped, unless the row is open-ended.
- Rows whose start and end dates are identical are skipped.
- If no forward match is found, the search walks backward through the schedule.
- The row's day code must match the day being searched (in day-search mode).

**Source:** SWS564.RPG L767-L793 (forward and backward schedule search).

### BR-018: Classes Already on the Web Are Excluded

Before a class is offered as a candidate it is checked against the existing web
schedule records: if a matching web schedule row exists with a date on or after the
system date, the class is skipped (it is already published for a future date).

**Source:** SWS564.RPG L840-L846 (duplicate web-schedule check).

### BR-019: School Authority Is Checked at Search Time and Silently During the Scan

The authority service is called in exactly two places:

1. During mode-1 search validation, the keyed school is checked and a failure
   raises "You are not authorised to access this school." and locks the school
   field.
2. During the candidate load scan, each candidate row's school is checked and a
   row in an unauthorised school is skipped silently - no message is shown.

The load path (Cmd07) performs no further authority check: a queued row has
already passed the scan-time check by the time it is written.

**Source:** SWS564.RPG L398 (search-time check, visible error), L748 (scan-time
check, silent skip); the record-write routine L887-L926 contains no authority call.

### BR-020: Monthly Fee Is Store-Specific First, All-Store Second; No Fee Means No Load

For each marked class the program computes the course fee:

- It first looks for a fee for the unit at the class's school with the peak-season
  flag, where the class actual start date falls inside the fee's validity window.
- Failing that, it retries with the all-store key (quarter zero).
- The fee is the sum of tuition, facility, miscellaneous, and assessment amounts.
- If the resulting fee is zero, the row is silently skipped - no web schedule
  record is written and no message is shown.

**Source:** SWS564.RPG L930-L983 (fee routine), L586-L589 (zero-fee skip at load).

### BR-021: Row Actions - Info Popup and Mark-for-Load

Each list row can be marked by the user:

- Marking a row with the info code and moving to the next screen pass opens the
  class-info popup for that row's class (the class-info program is staged and
  available).
- Marking a row with the delete/cross code queues it; pressing Cmd07 then processes
  all queued rows.

**Source:** SWS564.RPG L566-L576 (info popup), L586-L589 (queued-row processing).

### BR-022: A Written Web Schedule Record Carries the Full Business Payload

Each accepted class produces one WMT Class Schedule record containing:

- Schedule month = current year with the schedule's month position, school fixed ID
  value 1, school number and name.
- Course unit, schedule date = the class actual start date, schedule day, start and
  end times.
- Computed course fee and the GST rate resolved at write time (see BR-023).
- School type value 1 and record status "active".
- Date Publish To Web and Date Remove From Web as keyed by the user.
- The class number (added by the 051223 change) and the unit code.
- Audit trail: created/updated user number, date, and time.

**Source:** SWS564.RPG L887-L926 (record-write routine); header change note
"051223" for the class number.

### BR-023: The GST Rate Is Resolved at Write Time

Before writing each record the program resolves the GST rate: it reads the current
date from the current-date file, reads the tax-option entry numbered 7503 from the
options file to obtain the GST version code, and calls the GST service with those
inputs to obtain the rate that applies on the schedule date.

**Source:** SWS564.RPG L987-L1012 (GST routine), L992 (current date), L998
(option 7503), L1004 (GST service call).

### BR-024: After a Load, the User Returns to the Date Screen for the Next Batch

Once the queued rows are processed the program clears the list and returns to the
date entry screen, so the user can key a new publish window and publish another
batch without leaving the module. Cmd01 (Return) exits the module from any screen.

**Source:** SWS564.RPG L608 (list refresh), L1071-L1092 (key handling / exit).

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Open Add Web Schedule From Class List] --> B[Date Entry Screen]
    B --> C[Key Date Publish To Web and Date Remove From Web]
    C --> D{Cmd07 Proceed}
    D --> E{Validate Both Dates}
    E -->|Blank, Invalid, Wrong Year Range, Remove Before Publish, or Publish in Past| F[Show Error Message and Stay on Date Screen]
    F --> B
    E -->|Valid| G[Build Candidate List from Class Files]
    G --> H[Candidate List Screen with Search Modes]
    H --> I{Search Mode}
    I -->|Mode 1: School Course Unit Month Day| J[Popups for School, Unit, Course and Key Picker]
    I -->|Mode 2: School and Class Number| K[Narrow Search by Class Number]
    J --> L[Apply Filters: Active Normal Classes Starting in Publish Window, Web Unit Valid, Schedule Row Spans Start, Not Already on Web, School Authority]
    K --> L
    L --> M{User Marks Rows}
    M -->|Info Mark| N[Open Class Info Popup on Next Screen Pass]
    M -->|Cross Mark then Cmd07| O[Get Fee per Row: Store Fee First, All-Store Second]
    O -->|Fee Zero| P[Silently Skip Row]
    O -->|Fee Found| Q[Resolve GST Rate and Write WMT Class Schedule Record with Audit Trail]
    N --> R[Refresh List and Return to Date Screen]
    P --> R
    Q --> R
    R --> B
    H -->|Cmd01 Return| S[Exit Module]
```

---

## 6. Validation Rules

| Screen / Field | Rule | On Failure |
|---|---|---|
| Date Publish To Web | Must not be blank | "Date Publish To Web must not be blank !" - stay on date screen |
| Date Remove From Web | Must not be blank | "Date Remove From Web must not be blank !" - stay on date screen |
| Both dates | Must be valid calendar dates | "Invalid Date keyed in !" - stay on date screen |
| Both dates | Must be within allowed year range | Year-range service's own message - stay on date screen |
| Date Remove From Web | Must not be earlier than Date Publish To Web | "Date Remove From Web cannot be EARLIER than Date Publish !" - stay |
| Date Publish To Web | Must not be earlier than system date | "Date Publish To Web cannot be EARLIER than system date." - stay |
| School (search) | School number must exist in school master | "Please enter valid school number." - row or search rejected |
| Course (search) | Course must exist | "Please enter valid course." - search rejected |
| Unit (search) | Course unit must exist | "Please enter valid course unit." - search rejected |
| Month (search) | Month must be valid | "Please enter valid month." - search rejected |
| Month (search) | Yr/Month must be greater than system month | "Yr/Month must be greater than system month." - search rejected |
| Day (search) | Day code must validate | "Please enter valid day code." - search rejected |
| School authority (search, mode 1) | User must be authorised for the keyed school | "You are not authorised to access this school." - search rejected, field locked |
| School authority (candidate scan) | Each candidate row's school is checked | Unauthorised rows are skipped silently - no message |
| Unit web validity | Unit must be a valid web course unit | "Course unit is not valid web course unit." - row rejected |
| Course web validity | Course code must be a valid web course code | "Course code is not valid web course code." - row rejected |
| Fee | Computed fee must not be zero | Row silently skipped - no record written, no message |

---

## 7. Data Entities

| Entity (file) | Role in this module |
|---|---|
| WMT Class Schedule (SGMWSD) | **Output** - one record written per published class |
| Class Master (SGMCLS) | Candidate existence and status/type check |
| School Class Master (SGMCLM + L1) | Candidate scan driver and class attributes |
| Class Subject Schedule (SGMCLJ + L1) | Day/time/studio rows; must span class actual start |
| Course Master (SGMCCT + L1) | Course name lookup and validity |
| Course Unit Master (SGMCCU + L1) | Unit name lookup and existence |
| Course Unit Fee (SGMCUF) | Fee source: tuition + facility + misc + assessment |
| Web Course Unit file (SGMWCDL1) | Web-unit validity scan - **file definition not staged** |
| Web Course file (SGMWCD) | Web-course code validity - **file definition not staged** |
| Existing web schedule (SGMWSDL3) | Duplicate check: class already published for a future date |
| School Master (TBLSTR) | School existence and name |
| Teacher Master (STCMST) + name service (ARR004) | Teacher display name on list rows |
| Menu Preference (MENUPRF) | Profile to internal user number (audit trail) |
| Menu Control (MENUCTL) | Screen header control |
| School Access (SCHUALL1) | Start-up pre-fill of the mode-1 school search field from the user's access record |
| Current Date (INVDAT) | Current date for GST resolution |
| Options (OPTIONS) | Entry 7503 gives the GST version code |
| Student/Class transaction master (STCMST) | See Teacher Master row above |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Staged status |
|---|---|---|
| DAT507 | Date service (conversion / system date) | Available |
| DAT508 | Date service (start-up date preload) | Available |
| SGM525 | Calendar-date validation | Available |
| SST510 | Year-range validation | Placeholder (3-line stub; marked SAVED) |
| SGM526 | School selector popup | Placeholder (3-line stub; marked SAVED) |
| SWS562 | Unit selector popup | **Not found** in staged sources |
| SWS561 | Course selector popup (web course enquiry) | Available (matching two-parameter interface) |
| SGM527 | Per-school authority check | Available |
| SGM601 | Class-info popup | Available (program and screen both staged) |
| TBLF03 | Day-code list popup | Available |
| TBLF04 | Day-code validation | Available |
| ARR004 | Teacher display-name service for list rows | Available |
| GETGST | GST rate resolution | Available |

### Database Files Used

Read: MENUCTL, MENUPRF, SCHUALL1, SGMCLS, SGMCLM (+LF), SGMCLJ (+LF), SGMCCT (+LF),
SGMCCU (+LF), SGMCUF, SGMWCD, SGMWCDL1, SGMWSDL3, TBLSTR, STCMST, INVDAT, OPTIONS.
Written: SGMWSD (WMT Class Schedule) only.

---

## 9. Security and Authorization

- **No program-level authentication.** No sign-on, password, or user check exists
  in the program, and no controlling CLP was staged for this module (rule 10.4:
  CLP/controller behaviour is "Unable to determine from source code").
- **Access path:** menu function S707 calls the program directly; in practice access
  is enforced by the calling menu and by IBM i object authority to the program, its
  display file, and the files it reads and writes.
- **In-RPG school authority:** the only authorisation logic inside the program is
  the per-school authority check (SGM527). It runs visibly during mode-1 search
  validation (a failure raises the authorisation error and locks the school field)
  and silently during the candidate scan (unauthorised rows are skipped without
  message). The load path performs no further authority check.
- **Audit trail:** every written record records the internal user number resolved
  from the signed-on profile via the menu preference file, plus date and time.

---

## 10. Error Messages

The program's fixed message table is defined in a trailing legend block of the
source. The texts below are reproduced verbatim. **How the messages are loaded at
run time is "Unable to determine from source code."** - no initialisation code for
the message array was found in the active source.

| # | Message text |
|---|---|
| 01 | Please enter valid school number. |
| 02 | Please enter valid course unit. |
| 03 | Please enter valid month. |
| 04 | Please enter valid day code. |
| 05 | Please enter valid course. |
| 06 | Yr/Month must be greater than system month. |
| 07 | You are not authorised to access this school. |
| 08 | Date Publish To Web must not be blank ! |
| 09 | Date Remove From Web must not be blank ! |
| 10 | Date Remove From Web cannot be EARLIER than Date Publish ! |
| 11 | Invalid Date keyed in ! |
| 12 | Date Publish To Web cannot be EARLIER than system date. |
| 13 | DatePublishToWeb cannot be SAME/LATER than CommencementDate! |
| 14 | DateRemoveFromWeb cannot be SAME/LATER than CommencementDate! |
| 15 | Course code is not valid web course code. |
| 16 | Course unit is not valid web course unit. |

Notes:

- Messages 13 and 14 are defined in the legend but are never referenced by active
  code.
- The year-range service raises its own message (up to 40 characters) that is not
  part of this table.
- In the School/Class Number search mode, a failed school check shows message 02
  (course unit) instead of message 01 (school) - a copy-paste defect in the source;
  the user-visible effect is a misleading message text.

---

## 11. Known Gaps and Business Risks

1. **No CLP staged.** Any menu-level or controller behaviour around S707 is
   "Unable to determine from source code."
2. **Web course files not staged.** SGMWCD, SGMWCDL1, and the existing-web-schedule
   logical (SGMWSDL3) have no staged definitions, so their internal structure is
   "Unable to determine from source code." Only the business effect of each check
   is documented.
3. **Unit selector not found.** SWS562 was not found anywhere in the staged
   sources; its popup behaviour is "Unable to determine from source code."
4. **Placeholder dependencies.** SGM526 (school selector) and SST510 (year-range
   check) are staged as 3-line placeholders and are marked SAVED (available on the
   source system); their internal behaviour is not documented here.
5. **Message load mechanism unknown.** The 16-message table exists only in a
   trailing non-compiled legend block; how the messages reach the screen is
   "Unable to determine from source code."
6. **Unused messages 13/14.** Defined but never raised; possibly vestigial from an
   earlier design that compared the window against a commencement date.
7. **Misleading message in mode 2.** The school check in the School/Class Number
   mode shows the course-unit message (see section 10).
8. **Silent skips.** Candidate rows in unauthorised schools and zero-fee rows at
   load are skipped without any user feedback; a user may not realise some classes
   were not published.
9. **Unexplained change marker.** A "27054" change marker appears at two places in
   the source but is not described in the program header (which lists only 051223
   and 240524); the change intent is "Unable to determine from source code."
10. **Menu control indicator never tested.** The screen-control record is chained at
    start-up but its result indicator is never tested, so a missing control record
    has no defined effect.
11. **Fixed school ID value.** Written records always carry fixed school ID value 1
    (see BR-022); if the business ever needs multiple school IDs this is hard-coded.
12. **Key picker screen anomaly.** The Cmd04 picker shows two key rows that the
    program never populates, and its selection column accepts only the characters
    E and R per the display file while the program tests for 'X'; as written the
    picker cannot set a selection. Whether the screen was ever usable in production
    is Unable to determine from source code.

---

## 12. Considerations for Modernisation

- The dual silent/visible authority behaviour (BR-019) should be unified so users
  see why rows disappear.
- Fee resolution (BR-020) and GST resolution (BR-023) are good candidates for a
  shared pricing service; both are inline here.
- The candidate filter chain (BR-013 through BR-018) is a single long scan; a
  materialised "publishable class" view would simplify it and speed the list.
- The message table should move to a message file so messages 13/14 can be removed
  cleanly and the mode-2 message defect fixed.
- Business View replacement should expose the publish window as first-class
  scheduling metadata rather than as keyed dates re-entered per batch.

---

## Version History

| Version | Date | Author | Change |
|---|---|---|---|
| 1.0 | 2026-12-21 | RE team (bob) | Initial Business View wiki from staged SWS564.RPG (1113 lines) and SWS564FM.DSPF (276 lines); no AS/400 access. |
