# Teacher Class Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules enforced by the Teacher Class Enquiry
module (program STC571, launched by controller STC571CL; screen title "Teacher
Teaching Class Enquiry"). It is written in plain business language for business
analysts, testers and future developers. RPG technical names appear only in the
source-evidence lines.

The module lists, for one teacher, every class the teacher is scheduled to
teach. Each row shows the school number, class number, course unit short name,
the class actual start date, the current schedule start date, the weekday code,
the schedule start and end times, the studio number, the class maximum size,
the current enrolment, the reserved size (shown net of kiosk bookings) and the
kiosk booking count. Optional filters narrow the list by course unit, weekday
code, class status, an actual-start-date lower bound and an end month. The list
rows can open class detail ('L') or the class student list ('S').

## Metadata

| Item | Value |
|---|---|
| Module | Teacher Class Enquiry |
| Primary Program | STC571 |
| Controller | STC571CL |
| Screen Title | Teacher Teaching Class Enquiry |
| Menu | Music School Administration |
| Access Level | School user, minimum level 1 (program STC571) |
| Source Files | STC571.RPG (661 lines), STC571CL.CLP (42 lines), STC571FM.DSPF (156 lines) |
| Called Programs | SGM580, STC501, SGM551, SST508, SGM525, DAT506, DAT507, DATE10, TBLF03, TBLF04, STC773, SGM601, SST605, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR |
| Files Used | STC571FM (display), MENUCTL, STCMST, SGMCLS, SGMCLJL1, SGMCLJL2 (over SGMCLJ), SGMCCU, SGMCCUL1, TBLFLDL1, KSCKLDL1, WRKREGL1 (over WRKREG, per-run member) |

## 1. Business Rules

### BR-001: Access requires school-user authorisation at minimum level 1

The controller retrieves the signed-on user profile and passes it, with
minimum level 1 and program name STC571, to the school authority check
(SGM580). If the check does not return an OK cancel code, the module ends
before any screen or work-file setup.

Source evidence: STC571CL.CLP lines 23-26 (RTVUSRPRF; CALL SGM580 with 'SCH',
MINLVL 1, PRGNM 'STC571'; IF CANCOD <> 'OK' GOTO END).

### BR-002: The module runs in two entry modes

The enquiry accepts a teacher-number entry parameter and a one-character flag.
With a blank flag (the normal launch from STC571CL) the teacher-number field is
enterable and the search command prompts are shown. With flag 'I' -- passed
when the class-selection module STC565 hands off to this enquiry -- the
teacher number is taken as given, the teacher-number field is protected and the
Cmd 02/03/06 prompts are hidden. The source header records the flag as
"I = call by program STC565" and "blank = call by program STC567CL"; the
staged controller passes blank.

Source evidence: STC571.RPG lines 58-69 (PARM XTCNUM, XFLG; XFLG IFEQ 'I'
SETON 60); STC571FM.DSPF lines 43 (CF02 only when indicator 60 off), 77 (field
protected when 60 on), 147/151/155 (prompts hidden when 60 on); header lines
62-63.

### BR-003: Three search commands assist the enquiry

- Cmd 01 (F3): return to the menu.
- Cmd 02 (F4): teacher-number search -- calls STC501, which returns a selected
  teacher number; the search result replaces the entered teacher number.
- Cmd 03 (F5): course-unit search -- calls SGM551 to pick a course unit short
  name; the chosen name is resolved to the course-unit number and description
  shown beside the field. An empty search result simply redisplays the screen.
- Cmd 06 (F6): relieved classes -- calls STC773 (Teacher Relieved Class
  Enquiry) with the current teacher number in enquiry mode, then returns to
  this screen.

Source evidence: STC571.RPG lines 117 (KA GOTO END), 120-125 (KB: CALL STC501;
ZTCNUM = VTCNUM), 129-143 (KC: CALL SGM551; blank result GOTO START; chain
SGMCCUL1 by short name for number/description), 166-171 (KF: CALL STC773 with
'I'; GOTO START).

### BR-004: The teacher number must exist in the teacher master

On every search, the entered teacher number is chained in the teacher master
(STCMST). If no record is found, error 01 "Please enter valid teacher
number." is shown, the teacher-number field is highlighted and the screen
redisplays without running the list. If the teacher exists, the name is
assembled from the master's first, last and other name fields by the name
utility SST508 and displayed beside the field.

Source evidence: STC571.RPG lines 148-163 (chain STCMST; not-found: ERR 01,
indicator 21, GOTO START; found: CALL SST508, ZTCNAM = assembled name);
STC571.RPG line 653 (message 01).

### BR-005: The list can be filtered by five optional criteria

- **Course unit**: a course-unit short name, when entered, must resolve in the
  course-unit file (via SGMCCUL1); otherwise error 02 "Please eneter a valid
  course unit" (typo preserved). Only classes of that course unit are listed.
- **Day code**: a single weekday code, validated against the SZDAYC table;
  otherwise error 03 "Please eneter a valid day code" and the day description
  is cleared. Entering '?' substitutes the table default day code. Only
  schedule rows with that day are kept.
- **Class status**: 'A' (Active) / 'I' (Inactive) or blank (all statuses);
  validated against the SCLSTS table; otherwise error 04 "Please eneter a valid
  class status or blank." Entering '?' substitutes the table default status.
  Only classes with that status are listed.
- **Actual Start Date From**: a DDMMYYYY lower bound, format-checked by the
  date validator SGM525; otherwise error 06 "Actual Date From must be in
  DDMMYYYY format." Classes whose actual start date is earlier than this date
  are excluded.
- **End Month**: a YYYYMM value, format-checked and year-range-checked (SGM525
  and DAT506); otherwise error 07 "End month must be in YYYYMM format." or the
  year-range error returned by DAT506. Schedule rows whose schedule end date
  is earlier than the first day of the entered month are excluded.

Source evidence: STC571.RPG lines 175-186 (course-unit validation, ERR 02),
190-219 (day code: '?' via TBLF03 'SZDAYC'; TBLF04 check, ERR 03; description
shown; last day remembered), 223-242 (FRDATE conversion and SGM525 check,
ERR 06), 244-293 (end month: build first-of-month, SGM525 ERR 07, DAT506 year
range, status-consistency errors 08/09), 297-319 (class status: '?' via TBLF03
'SCLSTS'; TBLF04 check, ERR 04).

### BR-006: End month and class status must agree with the current month

If the entered end month is at or after the current system month, the class
status must be 'A' (Active); otherwise error 08 "End month >= System Month,
class status must be 'A'-Active." If the end month is before the current system
month, the status must be 'I' (Inactive); otherwise error 09 "End month <
System Month, class status must be 'I'-Inactive." The current year-month is
computed in the module from the system date. Note: this check runs before the
status value is expanded from '?' or validated, so a '?' status passes it.

Source evidence: STC571.RPG lines 83-89 (SYSDAT via DATE10 + DAT507; WSYSM =
SYSDAT / 100), 281-292 (WNDMTH GE/LS WSYSM vs ZCLSTS 'I'/'A'), 660-661
(messages 08/09).

### BR-007: The class-status field starts from the table default

At start-up the module reads the SZSTSF table default (via TBLFLDL1) and
initialises the class-status field with it; when no default exists the field
starts blank (meaning all statuses).

Source evidence: STC571.RPG lines 100-104 (TBLNAM 'SZSTSF', chain TBLFLDL1;
found: ZCLSTS = table value).

### BR-008: The list shows one row per class with its current schedule

For the teacher, the module reads the class-schedule records (SGMCLJL2, keyed
by teacher first) forward. For each schedule row it applies the filters of
BR-005, fetches the class master record (SGMCLS) -- a schedule row without a
class master record is skipped -- and the course unit (SGMCCU) for the unit
short name. At most one row per class number appears in the list: once a class
has been written, later schedule rows for the same class are skipped. Each row
carries the school number, class number, unit short name, class actual start
date, schedule start date, day code, schedule start/end times, studio number,
maximum size, current enrolment and reserved size.

Source evidence: STC571.RPG lines 391-437 (SETLL/READE SGMCLJL2 by teacher;
skip when SCLNUM = last written class VCLNUM; day filter; end-month filter
WYMD > SCJEDT), 444-470 (chain SGMCLS required; SCLASD < FRDATE filter; status
filter; unit filter; SGMCCU chain for short name; copy class data to work
fields).

### BR-009: Schedule detail comes from a class-keyed schedule lookup, with its own checks

After the class-master and filter checks, the module performs a second,
class-keyed read of the class-schedule file (SGMCLJL1, keyed by class number
with the schedule end/start dates carried in the record area) to obtain the
schedule day, start/end times, studio number and schedule start date shown on
the row. The lookup result is used only if it passes: the row belongs to this
teacher; (when a day filter is set) the row's day matches; the row is not a
single-day schedule (start = end); a not-yet-started class does not take a
schedule starting after the system date when the class already started; and a
future class does not take a schedule starting after its actual start date.
When any check fails, the class row is dropped from the list entirely.

Source evidence: STC571.RPG lines 473-476 and 525-528 (the earlier forward
JL1 scan block is commented out), 538-573 (CHAIN SGMCLJL1; checks
ZTCNUM/SCJTCH, day, SCJSDT > SYSDAT with SCLASD < SYSDAT, SCJSDT = SCJEDT,
SCLASD > SYSDAT with SCJSDT > SCLASD; copy SCJDAY/SCJSTI/SCJETI/STDSTR/STDNUM/
SCJSDT to work fields; set found indicator 62), 575-579 (write only when the
schedule was found).

### BR-010: Kiosk bookings are subtracted from the reserved size

For each row, the module chains the kiosk class list (KSCKLDL1) on class
number and status 'A'. When a kiosk booking record exists, its booking count is
shown in the KIOSK column and subtracted from the reserved size, so the
Reserved column shows the net reservation (reserved minus kiosk).

Source evidence: STC571.RPG lines 617-622 (YKIOSK = 0; KKLD1 chain KSCKLDL1
with status 'A'; found: YKIOSK = kiosk booking count; YCLRES = YCLRES -
YKIOSK); 91-94 (KKLD1 klist: class number + status 'A').

### BR-011: Matched rows are staged in a per-run work-file member before display

The controller creates a unique member in the attendance work file WRKREG,
links it to the WRKREGL1 logical, and overrides both files to that member;
after the enquiry ends it deletes the member. During the run, LDSFLE first
deletes every row in the member, writes each matched class row (marked with
class type 'G'), then reads the member back row by row to fill the screen
subfile (dates converted from internal to DDMMYYYY display form). This
isolate-per-run pattern keeps concurrent users from seeing each other's rows.

Source evidence: STC571CL.CLP lines 31-41 (MBRGET, ADDMBR 'WRKREG', ADDLFMBR
'WRKREGL1', OVRDBF both, CALL STC571, DLTOVR, ZAPMBR both); STC571.RPG lines
405-411 (delete loop), 575-579 (write with WGUTYP 'G'), 586-625 (read-back and
subfile fill with DAT507 conversions).

### BR-012: Selection opens class detail or the class student list

When a subfile row carries a selection letter, the row's select mark is cleared
and: 'L' calls SGM601 (class detail) with the class number; 'S' calls SST605
(class students) with the class number; any other letter is simply cleared.
The screen prompts "'L' - Class Detail" and "'S' - Class Students". Note: the
select column is defined Bypass (not enterable) in the current screen
definition, so the letters cannot be keyed as the screen stands -- see Known
Gaps.

Source evidence: STC571.RPG lines 340-364 (READC; SEL = 'L' CALL SGM601;
SEL = 'S' CALL SST605; clear and update); STC571FM.DSPF lines 14-15 (SEL 1A B
CHECK(ER)), 149/153 (prompts).

### BR-013: The list pages 10 rows, loaded in a single pass

The subfile shows 10 rows (buffer 11). The whole matching schedule set is
loaded in one pass -- there is no page-by-page read. The roll-up key is active
only while the schedule read has not reached end-of-file; because the full read
completes before the screen is shown, the end-of-file indicator is already set
and further rows beyond the first page cannot be reached by the roll key.
Whether this is an intentional limitation is Unable to determine from source
code.

Source evidence: STC571FM.DSPF lines 39-40 (SFLSIZ 11 / SFLPAG 10), 45 (ROLLUP
only when indicator 55 off); STC571.RPG lines 415-417 (READE loop runs to
end-of-file 55 in one pass), 629 (SFSTRT set to 1).

### BR-014: Error presentation

Errors are shown in a red message line (position 21, column 12) and the
offending field is highlighted (reverse image and colour change) until the next
Enter. There are nine defined messages (01-09); message 05 "Actual Date From
must be entered." is defined but never referenced by the program -- the Actual
Start Date From field is optional.

Source evidence: STC571.RPG lines 48 (ERR array, 10 entries x 60), 652-661
(messages 01-09); lines 112-114 (error indicators 21-27 cleared at every
screen); STC571FM.DSPF line 146 (ERROR red line 21).

## 2. Screen Flow

1. Controller: authenticate (BR-001), set up the per-run work-file member
   (BR-011), call STC571 with the teacher number (initially zero) and flag.
2. Screen shows: teacher number (enterable or protected per mode), teacher
   name once resolved, course unit, day, Actual Start Date From, End Month,
   class status (table default), the column headings, and the subfile area.
3. The user enters/changes criteria and presses Enter. The module validates in
   order: teacher (BR-004), course unit, day code, Actual Start Date From, End
   Month (with the end-month/status consistency rules), class status (BR-005,
   BR-006). On any error the screen redisplays with the message.
4. On success the list is rebuilt (BR-008, BR-009, BR-010) and displayed
   (BR-011, BR-013).
5. From the list: 'L'/'S' open detail screens (BR-012); Cmd 06 opens relieved
   classes (BR-003); Cmd 02/03 search (BR-003); Cmd 01 returns.

## 3. Diagrams

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[CLP: authenticate via SGM580] --> B[CLP: create per-run work member]
    B --> C[Enter or receive teacher number]
    C --> D{Validate teacher in master}
    D -->|not found| E[Error 01: redisplay]
    E --> C
    D -->|found| F[Validate unit, day, dates, status]
    F -->|error| G[Show error message: redisplay] --> C
    F -->|ok| H[Read teacher schedule rows, apply filters]
    H --> I[Class-keyed schedule lookup with checks]
    I --> J[Stage matched rows in work member]
    J --> K[Fill subfile and display, net kiosk bookings]
    K --> L{User action}
    L -->|Cmd 01| Z[End]
    L -->|Cmd 02/03/06| C
    L -->|L or S select| M[Class detail or students] --> K
```

## 4. Known Gaps and Caveats

1. **STC565 is Not found** -- the hand-off caller that passes flag 'I' could
   not be examined; its exact behaviour is documented only from this program's
   flag handling.
2. **SST605 is Not found** -- the 'S' selection callee (class students) is not
   staged; its behaviour beyond the call interface is unknown.
3. **SST508 is a stub** -- the name-assembly utility is staged only as a
   155-byte placeholder; the assembled name format is assumed to be
   first/last/other per the parameter layout.
4. **Select column reachability** -- the SEL field is defined Bypass with
   CHECK(ER), which conflicts with the prompted 'L'/'S' selection; as the
   screen stands the selection branches cannot be keyed. Whether this is
   intentional is Unable to determine from source code.
5. **Paging limitation** -- see BR-013: teachers with more than 10 matching
   schedule rows cannot page to the remainder.
6. **End-month check ordering** -- the end-month/status consistency check
   (BR-006) runs before the '?' default expansion and status validation, so a
   '?' status is not caught by it.
7. **Message 05 unused** -- "Actual Date From must be entered." is defined but
   never shown; the field is optional.
8. **JL1 lookup key semantics** -- the class-keyed schedule read relies on the
   record area carrying the schedule dates from the teacher-keyed read; the
   exact key-match behaviour is Unable to determine from source code. The
   teacher/day/date checks (BR-009) show the code anticipates a lookup result
   that may not be the row just read.
9. **Work-file field reuse** -- the shared attendance work file WRKREG is
   repurposed here: WSTELH (captioned "Telephone Number") carries the course
   unit short name, WPRDTE (captioned "Printing Date") carries the schedule
   start date, and WGUTYP 'G' flags a matched row. Captions are stale for this
   module.
10. **Menu definition not staged** -- access is documented from the CLP
    authentication only.

## 5. Source Evidence Index

| Fact | Source |
|---|---|
| Authentication pattern | STC571CL.CLP lines 23-26 |
| Work-member lifecycle | STC571CL.CLP lines 31-41 |
| Entry parameters and flag mode | STC571.RPG lines 58-69 |
| Command keys | STC571.RPG lines 116-171 |
| Validation chain | STC571.RPG lines 146-319 |
| Subfile load (LDSFLE) | STC571.RPG lines 403-632 |
| Selection handling | STC571.RPG lines 340-364 |
| Error messages | STC571.RPG lines 652-661 |
| Screen layout | STC571FM.DSPF lines 11-156 |
| Column interpretation | A `*` immediately after the C op-char marks a comment; `-`/`|`/digit characters in columns 1-5 are sequence-area markers on executable lines. The forward JL1 scan block (lines 474-528) and the old "skip get last rec" check (lines 531-534) are genuinely commented out; all other command, roll and selection code is executable. |