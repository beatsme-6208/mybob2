# Maintain CPC/CVC Class

## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 | Screen
SFC763FM
Version 2.0 | December 2026

This ERD shows the business objects that the Maintain CPC/CVC Class module
touches, the keys it uses to move between them, and -- just as important --
which of them have no staged physical definition. No attribute is shown unless
the staged program or the staged display file actually refers to it.

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes

---

## 1. Entity Overview

| # | Entity | Physical file | Staged? | Role in this module |
|---|---|---|---|---|
| 1 | USER | none (resolved by the shared authority program) | n/a | Operator identity; internal user number passed to the search and maintenance programs |
| 2 | MENU_CONTROL | MENUCTL | Definition partially staged | Supplies the panel header system name and the bottom control line; read once on key value 1 |
| 3 | LICENSEE_CLASS_CONTROL | SFRFCL | Not staged | The class-control list the operator rolls through; source of the class number and course unit shown on the panel |
| 4 | LICENSEE_CLASS | SFRCLS | Not staged | Licensee class master; checked for existence, void-in-progress status and end date |
| 5 | COURSE_UNIT | not referenced by file in this module | Not staged | Course unit code held on the class-control record and shown beside the class number |
| 6 | CLASS_CONTROL_MAINTENANCE_REQUEST | none (in-memory parameter pair) | n/a | The handover to the class control maintenance program: class number plus internal user number |
| 7 | REFUSAL_MESSAGE | none (in-program message table) | n/a | The four refusals shown on the red error line |
| 8 | PANEL_HEADER_TEXT | none (panel fields fed from MENU_CONTROL) | n/a | The system name at the top of the panel and the control line at the bottom |

Entities 6 and 7 are program-local: they exist only while the panel is open and
are not stored anywhere by this module.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`. This is a
> markdown-only build: the mermaid source below is the deliverable.

```mermaid
erDiagram
    MENU_CONTROL ||--|| PANEL_HEADER_TEXT : "read once on key value 1"
    USER ||--o{ CLASS_CONTROL_MAINTENANCE_REQUEST : "raises"
    LICENSEE_CLASS ||--o{ LICENSEE_CLASS_CONTROL : "class number"
    COURSE_UNIT ||--o{ LICENSEE_CLASS_CONTROL : "course unit code"
    LICENSEE_CLASS ||--o{ CLASS_CONTROL_MAINTENANCE_REQUEST : "identified by class number"
    REFUSAL_MESSAGE ||--o| CLASS_CONTROL_MAINTENANCE_REQUEST : "refused with"

    MENU_CONTROL {
        char SYSTEM_NAME_40 "CTLNAM not used here"
        char SYSTEM_NAME_CENTERED_40 "CTLCTR panel header line"
        char SCREEN_TEXT_78 "CTLSCR panel control line"
        char SHORT_NAME_10 "CTLSHT not used here"
    }
    LICENSEE_CLASS_CONTROL {
        numeric CLASS_NUMBER_8 "SFFCLS class number, rolled through"
        char COURSE_UNIT_8 "SFFCRU course unit shown on panel"
    }
    LICENSEE_CLASS {
        numeric CLASS_NUMBER_KEY "chain key, field name not staged"
        char CLASS_STATUS "SFCSTS V means being voided"
        numeric CLASS_END_DATE_8 "SFCCED yyyymmdd, 0 means no end date"
        char ADDED_FIELD_1 "SFCLLV history note only, unused here"
        char ADDED_FIELD_2 "SFCLCC history note only, unused here"
    }
    COURSE_UNIT {
        char COURSE_UNIT_CODE_8 "code only, no file in this module"
    }
    USER {
        char USER_ID_10 "signed-on user id"
        numeric INTERNAL_USER_NUMBER_5 "returned by the authority program"
        numeric USER_LEVEL_1 "minimum level 1 required"
    }
    CLASS_CONTROL_MAINTENANCE_REQUEST {
        numeric CLASS_NUMBER_8 "class handed to the maintenance program"
        numeric INTERNAL_USER_NUMBER_5 "operator who raised it"
    }
    REFUSAL_MESSAGE {
        numeric MESSAGE_NUMBER "1 to 4 of 15 places"
        char MESSAGE_TEXT_60 "shown on the red error line"
    }
    PANEL_HEADER_TEXT {
        char SYSTEM_NAME_SHOWN "row 1 of the panel"
        char CONTROL_LINE_SHOWN "row 21 of the panel"
    }
```

Cardinality note: the class-number link between LICENSEE_CLASS and
LICENSEE_CLASS_CONTROL is drawn one-to-many only in the sense that every
class-control record carries a class number and every accepted class number
must exist in the class master. Whether one class may have more than one
class-control record cannot be determined from source code, because neither
file's key structure is staged.

---

## 3. Entity Definitions

### 3.1 USER (no physical file in this module)

The operator who opens the module. The signed-on user id is read by the
controller and handed to the shared school-user authority program, which
returns the internal user number, the user's access level and the
authorisation result. The module requires the education/school user group with
minimum level 1. The internal user number is not used for any decision inside
this module: it is only passed on to the search program and to the class
control maintenance program.

Key: internal user number (5 digits). Definition of the user master is not part
of this module: Unable to determine from source code.

### 3.2 MENU_CONTROL (MENUCTL)

A shared control file holding the system name, a centred system name, a short
name, the screen text and five fast-path user names. This module reads one
record -- the one whose key is the fixed value 1 -- and displays the centred
system name at the top of the panel and the screen text on the bottom control
line. Nothing else from the record is used, and a read failure is not reported.

The staged definition of this file lists no key field, so the name and type of
the key field used by the read cannot be determined from source code.

### 3.3 LICENSEE_CLASS_CONTROL (SFRFCL)

The list of classes under class control -- the objects this module maintains
through the called program. This module reads it sequentially in both
directions (next record, previous record, wrapping at both ends) and takes two
values from each record: the class number and the course unit. It is opened
read-only, and its read position -- not the class number on the panel -- is
what the roll keys move along.

Known attributes (only those the program touches):

| Attribute | Source field | Evidence |
|---|---|---|
| Class number | SFFCLS | copied to the panel class number field after each roll |
| Course unit | SFFCRU | copied to the panel course unit field after each roll, and again after the class master read |

### 3.4 LICENSEE_CLASS (SFRCLS)

The licensee class master. This module reads one record of it, by class number,
and uses three of its attributes to decide whether the class may be maintained:
whether the record exists at all, the class status (value 'V' means the class
record is being voided), and the class end date (zero means no end date, any
other value is compared with the date the panel was opened). The program header
records that two further fields were added to this file in 2005 and again that
the program was recompiled for them in 2015; neither field is referenced by the
active code of this program.

Known attributes (only those the program touches):

| Attribute | Source field | Evidence |
|---|---|---|
| Class number (chain key) | name not visible in source | the panel class number is the search argument |
| Class status | SFCSTS | compared with 'V' |
| Class end date | SFCCED | compared with zero and with the session date |
| Two later additions | SFCLLV, SFCLCC | named in the change history only, never used here |

### 3.5 COURSE_UNIT (no file read by this module)

The course unit that a class belongs to. This module never reads a course unit
file: it displays the course unit code that is stored on the class-control
record. It is shown in pink beside the class number, without a label of its
own, and is never validated.

### 3.6 CLASS_CONTROL_MAINTENANCE_REQUEST (logical entity)

The handover object: two values -- the class number and the operator's internal
user number -- passed to the class control maintenance program when the class
is accepted (or when the search program returns a class). It has no storage, no
status and no history: nothing records who pointed at which class, and no
result comes back.

### 3.7 REFUSAL_MESSAGE (logical entity)

A built-in message table of 15 places, of which four are filled and all four
are used: 1 class number blank, 2 class does not exist, 3 class already ended,
4 class record being voided. Each is a 60-character text line, displayed on the
single red error line of the panel.

---

## 4. Relationship Descriptions

| # | Relationship | How the module uses it |
|---|---|---|
| R1 | MENU_CONTROL to panel header text | One read, fixed key value 1, at panel preparation time; failure silent |
| R2 | USER to CLASS_CONTROL_MAINTENANCE_REQUEST | The operator's internal user number travels with every handover, and with the search |
| R3 | LICENSEE_CLASS_CONTROL to LICENSEE_CLASS | The class number on the class-control record must exist in the class master before the class can be accepted |
| R4 | COURSE_UNIT to LICENSEE_CLASS_CONTROL | The course unit code is stored on, and read from, the class-control record; it is display information for the operator |
| R5 | LICENSEE_CLASS to CLASS_CONTROL_MAINTENANCE_REQUEST | The accepted class number identifies the class the maintenance program is asked to work on |
| R6 | REFUSAL_MESSAGE to CLASS_CONTROL_MAINTENANCE_REQUEST | A failed check attaches one refusal message to the attempt and returns the operator to the class number field |

There is no relationship from this module to any transaction, fee, receipt or
teacher entity: the module touches only the licensee class objects above.

---

## 5. Key Design Notes

- **Two files, two different identities for the same business key.** The
  class-control list stores the class number in a field prefixed one way and
  the class master stores it in a field prefixed another way (and the class
  master's key field name never appears in the program). Any migration mapping
  must be built from the physical definitions, not from this program.
- **The class number is the only key that crosses the boundary.** Everything
  the module passes to the maintenance program is a class number and a user
  number; the maintenance program is expected to re-read the class itself.
- **Read-only access to both licensee files.** Both licensee files are opened
  for input only and are only ever read, so the entity model of this module
  contains no state change at all. The state change happens in an entity
  service outside this module.
- **The course unit is denormalised onto the class-control record.** The
  program never joins to a course unit file, so a modern service that normalises
  the course unit must supply it explicitly, or the panel will show a stale or
  empty value.
- **The class master read does not refresh the course unit.** After the class
  master is read for the checks, the program copies the course unit from the
  class-control record area, not from the class master, which is why the value
  shown beside a typed class number can belong to a previously rolled record.
- **The menu control record is a singleton in practice.** It is read with the
  fixed key value 1, so the model treats it as one shared system-name record
  rather than one per licensee.

---

## 6. Known Gaps and Migration Notes

| # | Gap | Migration consequence |
|---|---|---|
| E1 | The physical definitions of SFRFCL and SFRCLS are not staged | Attribute list, key structure, field lengths and file relationships are limited to what the program touches: Unable to determine from source code |
| E2 | The key field of LICENSEE_CLASS is not named in the program | The migration mapping must be taken from the file, not from the code |
| E3 | The class-control list's own key is unknown; the program reads it positionally | Whether the roll order is the physical key order or a logical-file order cannot be established |
| E4 | Cardinality between class and class-control record is unprovable | A target model must confirm whether one class can have several class-control entries |
| E5 | The class status domain is only evidenced by the value 'V' | The full status code list is Unable to determine from source code and must be extracted from the data or the maintenance program |
| E6 | The class end date format is only implied | The program converts the panel date to year-month-day before comparing, so the stored format must be an 8-digit year-month-day number; not confirmable without the file definition |
| E7 | The search program may expose further entities | SFC765 is not staged: whatever list it shows, and any entity behind it, is outside this model |
| E8 | No history of class-control maintenance is kept by this module | Audit and lineage requirements must be met by the maintenance program or by a new service |

---

## Diagram File Index

| Figure | Content | Location |
|---|---|---|
| fig4 | Entity relationship diagram (mermaid erDiagram) | section 2 of this document; embedded in section 9A of the functional specification |
| fig1 | Process flow | functional specification section 5.2 |
| fig2 | Component dependency | functional specification section 20 |
| fig3 | Program call hierarchy | functional specification section 19 |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD for module S671, built from the three staged members only; no live IBM i access; markdown-only build |
