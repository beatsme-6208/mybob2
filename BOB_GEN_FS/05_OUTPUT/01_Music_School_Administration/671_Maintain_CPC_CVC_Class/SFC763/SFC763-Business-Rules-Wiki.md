# Maintain CPC/CVC Class

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | Menu option "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 |
Screen SFC763FM
Version 2.0 | December 2026

This wiki states, in business terms, every rule that the staged source of the
"Maintain CPC/CVC Class" module enforces, and every place where it enforces
nothing at all. It is written for business analysts, testers and
modernisation designers, not for programmers: no RPG field names, no
indicator numbers and no file names are used in the rule statements. The
technical traceability for each rule is in the Complete Functional
Specification for this module.

---

## About This Document

**What this module is.** One green-screen panel ("Maintain Licensee Class
Control") that lets an authorized user point at one licensee/satellite class
and hand that class to the class-control maintenance program. This module
finds the class, checks that the class may be worked on, and passes it on. It
does not itself change any class data.

**Source basis.** Three staged members, read end to end:

| Member | Type | Lines |
|---|---|---|
| SFC763CL | CL controller | 31 |
| SFC763 | OPM RPG (fixed format) interactive program | 133 |
| SFC763FM | OPM display file | 54 |

**What is not provable from source.** The two programs this module calls to do
the real work -- the class-control search program (SFC765) and the class
control maintenance program (SFC764) -- are not staged anywhere in
01_SOURCE_FILE, and the physical layouts of the class-control list, the
licensee class master and the menu control file are not staged. Anything
about their internal behaviour is marked "Unable to determine from source
code." rather than guessed.

**Reading conventions.** Rule numbers (BR-nnn) are stable within this wiki and
are referenced from the User Stories and the functional specification. Where a
key on the screen is quoted, the on-screen legend is quoted exactly ("Cmd 01 =
Return", "Cmd 02 = ViewClassInControl", "Cmd 07 = Accept").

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

---

## 1. System Overview

The module is the menu route for maintaining the class-control record of a
single licensee/satellite class ("CPC/CVC Class" in menu terms; the panel
itself is headed "Maintain Licensee Class Control" and the program header
calls it "Liceesee Class Control Maintenance").

The panel has exactly one keyable field: the class number. Everything else on
it is display-only: the licensee system name, the system date and time, the
course unit that belongs to the class shown, a red error line and the two
menu control lines.

The user reaches a class in one of three ways:

- typing the class number directly;
- stepping through the class-control list with the Roll Up and Roll Down keys;
- pressing Cmd 02 (ViewClassInControl), which calls a separate search program
  that returns the class the operator picked.

Once a class number is on the panel, Cmd 07 (Accept) checks it -- the class
must exist, must not be in the process of being voided, and must not have
already ended -- and then calls the class control maintenance program for that
class. When that program returns, the panel is shown again, so the operator
can work through a run of classes without leaving the module. Cmd 01 (Return)
closes it.

Nothing in this module writes to a file. The class-control list and the
licensee class master are both opened read-only; all updating is inside the
maintenance program, which is outside this module.

The whole module runs interactively in the user's own job. No batch job is
submitted, no report is printed and no work is queued.

---

## 2. How to Access This Module

| Step | What happens |
|---|---|
| 1 | The user chooses menu option S671 "Maintain CPC/CVC Class". |
| 2 | The controller takes the signed-on user id and asks the shared school-user authority program to check it, as an education/school user (user group 'SCH'), minimum level 1, for program 'SFC763'. |
| 3 | If the authority check does not come back with 'OK', the module ends immediately: no panel, no message, no explanation. |
| 4 | On 'OK', the controller passes the internal user number it was given to the interactive program, which shows the panel and stays on it until Cmd 01. |

The signed-on user's own IBM i object authority to the programs, the screen
and the licensee class files is a second, separate gate that this module does
not control.

---

## 3. User Stories

The full stories, with acceptance criteria, are in the User Stories document
for this module (SFC763-User-Stories.md).

| ID | Story |
|---|---|
| US-001 | Open the Maintain CPC/CVC Class panel as an authorized user |
| US-002 | Move through the class-control list with the Roll Up and Roll Down keys |
| US-003 | Use View Class In Control (Cmd 02) to pick the class from a list |
| US-004 | Have the class checked before it is accepted |
| US-005 | Hand the class to the class control maintenance program with Cmd 07 |
| US-006 | Return from the module (Cmd 01) with nothing left running |

---

## 4. Business Rules

### BR-001: Entry is restricted to authorized school (education) users

Before anything is shown, the signed-on user is checked against the shared
school-user authority program as an education user (user group 'SCH') with a
minimum user level of 1, for program 'SFC763'. Only a check that returns the
result 'OK' lets the module continue.

The minimum level required is the lowest one (1); the module asks for no
special or store-level permission beyond that.

### BR-002: A rejected user sees nothing at all

If the authority check returns anything other than 'OK', the controller ends
straight away. No panel is displayed, no message is sent to the user and no
job is started. From the operator's point of view the menu option simply does
nothing. Whether the authority program itself shows an explanation is outside
this module: Unable to determine from source code.

### BR-003: The panel header names the licensee system from the menu control record

When the panel is prepared, the module reads one menu control record (using
the fixed key value 1) and shows its system name at the top of the panel and
its screen text on the bottom control line. If that record cannot be read,
the module does not report it and does not stop; the two control lines are
simply left without their values.

### BR-004: The header date is captured once, when the panel is first prepared

The date shown at the top right of the panel is fetched once, before the panel
is first displayed, and is not refreshed afterwards; the clock time next to it
is refreshed every time the panel is shown. The same one-time date value is
also the "today" used by the ended-class test (BR-009, BR-010).

### BR-005: The class number is the only thing the user can type

The panel offers one keyable field, the class number (up to 8 digits). Every
other value on the panel -- system name, date, time, course unit, error line,
control lines -- is display-only. The screen itself applies no format, range
or value test to the class number; all tests are made when a command key is
pressed.

### BR-006: A class number must be present to Accept

Pressing Cmd 07 (Accept) with no class number on the panel is refused with
"Class# cannot be blank !" and the cursor is thrown back to the class number
field. The same test also rejects the value 0, because the class number is
held as a number and a blank keying result is zero.

### BR-007: The class must exist in the licensee class master

The class number on the panel is looked up in the licensee class master. If
there is no such class, the module refuses with "Class# is not exist, please
check !" and the cursor is thrown back to the class number field.

### BR-008: A class that is being voided cannot be worked on

If the class's status is the voided-in-progress status 'V', the module refuses
with "Class record BEING VOIDED......." and the cursor is thrown back to the
class number field. This is the newest rule in the program (change note
231017).

### BR-009: A class that has already ended cannot be worked on

If the class carries an end date (the end date is not zero) and that end date
is the same as, or earlier than, today's date, the module refuses with
"Class# is ENDED, please check !" and the cursor is thrown back to the class
number field. A class with no end date recorded (zero) is treated as never
ending and is allowed through.

### BR-010: The "today" used for the ended-class test is the date the panel was opened

The comparison date is fixed once at the start of the session (BR-004) and is
never recomputed. A panel left open across midnight is therefore tested
against the previous day. This is a minor precision defect, not a business
rule change.

### BR-011: Roll Up steps forward through the class-control list, and wraps

The Roll Up key reads the next record of the class-control list and puts that
record's class number on the panel, together with its course unit. When the
end of the list is reached, the module wraps round to the first record, so the
operator can keep pressing the key in a circle.

### BR-012: Roll Down steps back through the class-control list, and wraps

The Roll Down key reads the previous record of the class-control list and puts
that record's class number and course unit on the panel. When the start of the
list is reached, the module wraps round to the last record.

Note on direction: as coded, Roll Up moves forward through the list and Roll
Down moves back, which is the opposite of the way operators normally read
"roll up" (towards earlier records) and "roll down". Reported as found.

### BR-013: Rolling follows the list's own position, not the typed class number

Rolling never repositions the list to the class number that is on the panel.
The list keeps its own read position from the last roll, so the first Roll Up
after entering the module returns the first record of the list, whatever
number the operator had typed. A class number typed by the operator and a roll
key pressed immediately afterwards therefore do not connect.

### BR-014: The course unit shown beside the class number comes from the class-control list

The course unit in pink next to the class number is filled from the
class-control list record. After a roll operation that is the record just
rolled to. After the operator types a class number and presses a key other
than a roll key, the value shown is still whatever the class-control list
record last held -- for a session in which no roll key has been pressed, that
is blank. The class master record that the module checks is not used to fill
this display.

### BR-015: View Class In Control (Cmd 02) searches the class-control list

Cmd 02 calls a separate search program, passing it the operator's internal
user number and the class number currently on the panel; the search program
returns the class number the operator selected (zero when nothing was
selected). What the search shows, and how it limits the classes offered to
this operator, is outside this module: Unable to determine from source code.

### BR-016: A class found by the search goes straight to maintenance, unchecked

When the search returns a class number other than zero, the module jumps
directly to the handover to the class control maintenance program. The blank,
does-it-exist, being-voided and already-ended checks (BR-006 to BR-009) are
made only on the Cmd 07 route, so a class reached through the search is not
re-tested by this module.

### BR-017: Accept hands a checked class to the class control maintenance program

When Cmd 07 is pressed and all four checks pass, the module calls the class
control maintenance program with two values: the class number and the
operator's internal user number. What that program does to the class-control
record -- and what it shows or asks -- is outside this module: Unable to
determine from source code.

### BR-018: The module itself never changes class data

The class-control list and the licensee class master are both opened read-only
and are only ever read. The module writes, updates, adds and deletes nothing.
All maintenance happens inside the called program (BR-017).

### BR-019: The panel comes back after the maintenance program finishes

After the maintenance program returns -- whether it changed anything or not --
the panel is shown again with the same class number on it, and the operator
can continue. The module keeps the panel's previous appearance on screen, so
the redisplay is fast and does not flash.

### BR-020: Return is the only key that ends the module

Cmd 01 (Return) ends the interactive program at any point, with no confirmation
and no cleanup, because the module holds nothing: no work file, no printed
output, no queued job, no file overrides. No other key is tested by the
program, and the screen defines no other command key, so the module stays open
however many other keys the operator presses.

### BR-021: Everything runs in the user's own job

The authority check, the panel, the reads of the licensee class files, the
search and the maintenance program all run inside the interactive job. There
is no job submission, no job queue lookup and no "job queued" notification
anywhere in this module.

---

## 5. Process Flow

Narrative:

1. Menu option S671 starts the controller.
2. The controller checks the user (education group, level 1, program 'SFC763').
   Not 'OK' -> end silently.
3. The interactive program reads the menu control record (key 1) for the header
   and footer text, reads today's date once, and shows the panel.
4. The operator either types a class number, rolls through the class-control
   list (Roll Up = next record with wrap; Roll Down = previous record with
   wrap), or presses Cmd 02 to search.
5. Cmd 02 route: the search returns a class number. Zero -> panel again.
   Otherwise -> go straight to step 8.
6. Cmd 07 route: the module checks the class number is present, the class
   exists, is not being voided and has not ended. Any failure -> red message,
   cursor back to the class number, panel again.
7. All four checks pass -> step 8.
8. The class control maintenance program is called with the class number and
   the operator's internal user number.
9. It returns -> panel again (step 4), so a run of classes can be worked
   through.
10. Cmd 01 -> the interactive program ends and the controller ends. Nothing is
    submitted, nothing is printed.

```mermaid
flowchart TD
    A["Menu option S671 Maintain CPC/CVC Class"] --> B["Controller starts and checks the user"]
    B --> C{"Authority result is OK"}
    C -- "no" --> D["End silently: no panel, no message"]
    C -- "yes" --> E["Read menu control record and today date, show panel"]
    E --> F{"Which key"}
    F -- "Cmd 01 Return" --> G["End module, nothing left running"]
    F -- "Roll Up" --> H["Read next class-control record, wrap at end"]
    F -- "Roll Down" --> I["Read previous class-control record, wrap at last"]
    H --> E
    I --> E
    F -- "Cmd 02 ViewClassInControl" --> J["Search program returns a class number"]
    J --> K{"A class was selected"}
    K -- "no" --> E
    K -- "yes" --> P["Call class control maintenance program"]
    F -- "Cmd 07 Accept" --> L{"Class number present"}
    L -- "no" --> M["Class number cannot be blank, cursor back to class number"]
    L -- "yes" --> N{"Class exists, not being voided, not ended"}
    N -- "no" --> O["Show the matching refusal, cursor back to class number"]
    M --> E
    O --> E
    N -- "yes" --> P
    P --> E
```

---

## 6. Validation Rules

All validation happens when a command key is pressed; nothing is tested while
the operator is keying.

| # | Test | Result when it fails | Which route |
|---|---|---|---|
| V1 | Authority check for the signed-on user | Module ends silently, no panel | Before the panel |
| V2 | Class number present (not blank, not zero) | "Class# cannot be blank !" | Cmd 07 only |
| V3 | Class exists in the licensee class master | "Class# is not exist, please check !" | Cmd 07 only |
| V4 | Class is not being voided (status 'V') | "Class record BEING VOIDED......." | Cmd 07 only |
| V5 | Class end date is zero, or later than the session date | "Class# is ENDED, please check !" | Cmd 07 only |

Every failure behaves the same way: the refusal is written to the red error
line, the class number field is highlighted and the cursor is placed back in
it, and the panel is shown again. The previous error message is cleared each
time the panel is prepared, so an old refusal can never be mistaken for a new
one.

There is no validation at all on the Cmd 02 search route (BR-016), and no test
of the search program's result beyond "is the returned class number zero".

---

## 7. Data Entities

| Business object | Where it lives | How this module uses it |
|---|---|---|
| Licensee/satellite class control record (the CPC/CVC class entry being maintained) | Class-control list file SFRFCL (definition not staged) | Read only: roll through it, take the class number and course unit from it |
| Licensee class (the class master) | File SFRCLS (definition not staged) | Read only: existence, status and end-date checks |
| Menu control record | File MENUCTL (partially staged) | Read once, key 1: supplies the header system name and the bottom control line |
| Course unit | Course unit code held on the class-control record | Display only, next to the class number |
| Authorized user | Resolved by the shared authority program | Internal user number passed to the search and maintenance programs |
| Maintenance request | No file: two values in memory (class number, internal user number) | Passed to the class control maintenance program |
| Refusal message | Built-in message table (15 places, 4 used) | Shown on the red error line |

The entity names, keys and relationships between these objects are set out in
the ERD document for this module.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check ('SCH', level 1, 'SFC763') | Available (shared utility, staged source) |
| SFC763 | The interactive panel itself, called by the controller | Available (this module) |
| DAT508 | Today's date with century, for the panel header | Available (shared utility) |
| DAT507 | Date format conversion (display date to year-month-day) | Available (shared utility) |
| SFC765 | View Class In Control search, returns the selected class number | Not found (no staged source) |
| SFC764 | Class control maintenance program, called with the class number and user number | Not found (no staged source) |

### Database Files Used

| File | Use | Read/write |
|---|---|---|
| SFC763FM | The panel | Display only |
| MENUCTL | Header system name and bottom control line | Read only |
| SFRFCL | Class-control list (roll up / roll down, class number and course unit) | Read only |
| SFRCLS | Licensee class master (existence, status, end date) | Read only |

No printer file, no work file and no data queue is used by this module.

---

## 9. Security and Authorization

- **Front gate:** one call to the shared school-user authority program, as
  education group 'SCH', minimum level 1, program name 'SFC763'. This is the
  only authorization decision inside the module. A non-'OK' result ends the
  module with no message.
- **Inside the panel:** none. The interactive program never re-checks the
  user's level, and it does not restrict which licensee or which school a class
  belongs to: any class number the operator can think of is checked against the
  whole licensee class master.
- **Pass-through:** the operator's internal user number is handed to the search
  program (Cmd 02) and to the maintenance program (Cmd 07). Any licensee-by-
  licensee restriction is therefore enforced -- or not enforced -- inside those
  two programs, which are not staged: Unable to determine from source code.
- **Platform authority:** normal IBM i object authority to the programs, the
  display file and the two licensee class files still applies and is not
  managed here.

---

## 10. Error Messages

The panel has one red error line (row 19). The four messages below are the
complete message set of this module; all four are used, and the table holds
eleven unused places.

| # | Message, exactly as stored | Raised when | Follow-up |
|---|---|---|---|
| 1 | "Class# cannot be blank !" | Accept with no class number | Cursor back to class number |
| 2 | "Class# is not exist, please check !" | Class number not in the licensee class master | Cursor back to class number |
| 3 | "Class# is ENDED, please check !" | Class end date is today or earlier | Cursor back to class number |
| 4 | "Class record BEING VOIDED......." | Class status is 'V' | Cursor back to class number |

Each message is stored with leading blanks, so the four refusals start at
slightly different columns on the error line.

Messages the module does **not** produce: no refusal message when the menu
control record cannot be read, no message when the authority check fails, no
message when the search program returns nothing, and no confirmation after the
maintenance program has been called.

---

## 11. Known Gaps and Business Risks

| # | Gap or risk | Impact |
|---|---|---|
| G1 | The Cmd 02 search route skips all four class checks (BR-016) | A class that is blank-in-name-only, non-existent, being voided or already ended can be handed to the maintenance program through the search without this module objecting. Whether the maintenance program makes the same checks is unknown (not staged). |
| G2 | The maintenance program is called after every Accept, and the module has no notion of "add" versus "change" | The module cannot tell the operator what the maintenance program did; there is no success or failure return value tested after the call. |
| G3 | No licensee/school restriction inside the module | Any authorized user may attempt any class number. Data scoping, if it exists, depends entirely on the two unstaged programs. |
| G4 | The course unit shown beside a typed class number is stale (BR-014) | The operator can see a course unit that does not belong to the class number in front of them. |
| G5 | Roll keys ignore the typed class number (BR-013) | The first Roll Up after entering the module jumps to the first record of the list, which can be far from the class the operator was looking at. |
| G6 | Roll Up / Roll Down directions are reversed from the usual convention (BR-011, BR-012) | Operators stepping the "wrong way" can miss classes; wrap-around makes it hard to tell where the list starts. |
| G7 | The session date is captured once (BR-010) | A panel open across midnight tests the end date against yesterday. |
| G8 | A failed menu control read is silent (BR-003) | The header can be blank, which makes it impossible to prove which system the operator was in from a screen print. |
| G9 | Authority refusal is silent (BR-002) | Help desk cannot tell "not authorized" from "program broken". |
| G10 | No dead-time protection: nothing is written by this module | Any damage window is entirely inside the maintenance program; this module cannot log who pointed at which class. |

---

## 12. Considerations for Modernisation

- **Replace the three ways of reaching a class with one.** Typed number, roll
  keys and the search all arrive at the same place, but only one of them is
  checked and only two of them fill the course unit consistently. A single
  searchable class list, with the class and its course unit always read
  together, removes G4, G5 and G6 and makes G1 structurally impossible.
- **Move the four checks into the handover step.** Blank / exists / being
  voided / ended must apply to every route, including the search route, and
  the checks should run against the record that is about to be changed, not
  against a value captured at panel open time.
- **Make the return from the maintenance program meaningful.** The current
  design has no status coming back, so a modern replacement should return a
  result (updated, unchanged, rejected, locked) and show it.
- **Decide the authorization question explicitly.** Today the module knows the
  operator's internal user number but uses it only as a pass-through
  parameter. Modernisation should state which licensees a given user may
  maintain, and enforce it before the class is displayed, not inside an
  undocumented called program.
- **Keep the read-only contract.** This module is a safe place to put a new
  user interface: it changes nothing, so it can be re-pointed at a new
  maintenance service without data-migration risk.
- **Retire the silent failure modes** (authority refusal, missing menu control
  record) with real messages; they are cheap to fix and remove two of the
  reported "the option did nothing" support cases.
- **Naming:** the menu says "CPC/CVC Class", the panel says "Maintain
  Licensee Class Control" and the program header says "Liceesee Class Control
  Maintenance". The expansion of CPC and CVC is not stated anywhere in the
  staged source: Unable to determine from source code. A modern screen set
  should pick one business name for the object.
