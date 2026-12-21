# To Remind Trial Lesson
## Entity Relationship Diagram (Business View)
> **Module:** To Remind Trial Lesson (SST990CL / SST990)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** TBLSTR, MKTSMT, MKTSTE, INVCAL, SGMOPN, SGMOPD, MENUCTL, OPTIONE, WRKLBL, WRKLBLL1, SST990FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School number | The run school must exist here; not-found ends silently |
| SMS Template | MKTSMT | Template number (37 fixed) | Message wording of the reminder |
| School Contact | MKTSTE | School number | Sender name/number shown in the SMS (type 'S') |
| Inventory Calendar | INVCAL | Century + date | Day-of-week existence check for the trial lesson date |
| School Operation Day | SGMOPN | School number | Operating days with valid date range |
| Operation Hour | SGMOPD | School code + day of week | Opening start/end time per day |
| Menu Control | MENUCTL | Control key 1 | Source of the SMS count value |
| System Options | OPTIONE | Option key 0183 | If present, the SMS count is forced to zero |
| SMS Recipient List | WRKLBL (logical WRKLBLL1) | Mobile number | The numbers in the batch, written during the session |
| Display File | SST990FM | (screen layout) | Entry, list, subfile, exit and handphone-entry screens |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ SCHOOL_CONTACT : "has SMS contacts"
    SCHOOL_MASTER ||--o{ SCHOOL_OPERATION_DAY : "operates on"
    SCHOOL_OPERATION_DAY ||--o{ OPERATION_HOUR : "hour window per day"
    INVENTORY_CALENDAR }o--o| DAY_TABLE : "day code resolved via"
    SMS_TEMPLATE ||--o{ SMS_RECIPIENT_LIST : "words the reminder for"
    SCHOOL_CONTACT ||--o{ SMS_RECIPIENT_LIST : "signs the reminder to"
    SYSTEM_CONTROL ||--o{ SMS_RECIPIENT_LIST : "balances the batch"
    SYSTEM_OPTIONS ||--o| SYSTEM_CONTROL : "overrides the count"

    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
    }
    SMS_TEMPLATE {
        string TemplateNumber
        string MessageText
        string Status
    }
    SCHOOL_CONTACT {
        string SchoolNumber
        string ContactType
        string ContactPhone
        string ContactName
    }
    INVENTORY_CALENDAR {
        string Century
        string Date
        string DayOfWeek
    }
    SCHOOL_OPERATION_DAY {
        string SchoolNumber
        date ValidFrom
        date ValidTo
    }
    OPERATION_HOUR {
        string SchoolCode
        string DayOfWeek
        time StartTime
        time EndTime
    }
    SYSTEM_CONTROL {
        string ControlKey
        numeric SmsCountValue
    }
    SYSTEM_OPTIONS {
        string OptionKey
    }
    SMS_RECIPIENT_LIST {
        string MobileNumber
    }
    DAY_TABLE {
        string DayCode
        string DayDescription
    }
```

## 3. Entity Definitions

### 3.1 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | The run school (key); taken from the user's default school |
| School name | Char | School name (not displayed by this module) |

### 3.2 SMS Template (MKTSMT)

| Field | Type | Business meaning |
|---|---|---|
| Template number | Numeric | Template identifier; the module hardcodes 37 (key) |
| Message text | Char | The fixed wording; date, time, store name and phone are inserted into fixed positions |
| Status | Char | Must be 'A' (active) for the module to run |

### 3.3 School Contact (MKTSTE)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Contact type | Char | 'S' = school SMS contact |
| Contact phone | Char | The phone number shown in the SMS (inserted truncated to 8 characters) |
| Contact/store name | Char | The name that appears in the SMS as the sender |

### 3.4 Inventory Calendar (INVCAL)

| Field | Type | Business meaning |
|---|---|---|
| Century + date | Numeric | Calendar day key (century and YYMMDD) |
| Day of week | Char | The day-of-week code for the date (translated via the day table) |

### 3.5 School Operation Day (SGMOPN)

| Field | Type | Business meaning |
|---|---|---|
| School number | Numeric | School (key) |
| Valid-from date | Date | Operating-day valid-from date |
| Valid-to date | Date | Operating-day valid-to date (zero = open-ended) |

### 3.6 Operation Hour (SGMOPD)

| Field | Type | Business meaning |
|---|---|---|
| School code + day of week | Char | Operating-hour key (day of week from the calendar) |
| Start time | Time | Opening start time (inclusive) |
| End time | Time | Opening end time (exclusive) |

### 3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| Control value | Numeric | The value used as the available SMS count when system option 0183 is absent |

### 3.8 System Options (OPTIONE)

| Field | Type | Business meaning |
|---|---|---|
| Option 0183 | Char | If the record exists, the available SMS count is treated as zero (blocks all adds) |

### 3.9 SMS Recipient List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| Mobile number | Char 20 | One row per candidate number added during the session; the whole list is sent on acceptance |

## 4. Relationship Descriptions

- **SCHOOL_MASTER -- SCHOOL_CONTACT:** a school's 'S'-type contacts are the candidates
  for the sender name/number in the SMS; if exactly one exists it is auto-filled,
  otherwise the user selects one.
- **SCHOOL_MASTER -- SCHOOL_OPERATION_DAY -- OPERATION_HOUR:** operating days carry a
  date range; each operating day references hour windows per day of week, used to
  check that the trial lesson time falls within opening hours.
- **INVENTORY_CALENDAR -- DAY_TABLE:** the trial lesson date must resolve to a
  day-of-week code through the calendar; the code is translated to its description
  for the screen and the message.
- **SMS_TEMPLATE -- SMS_RECIPIENT_LIST:** template 37 supplies the fixed wording of
  the message sent to every number in the recipient list.
- **SCHOOL_CONTACT -- SMS_RECIPIENT_LIST:** the chosen school contact's name and
  phone are inserted into the message addressed to each recipient.
- **SYSTEM_CONTROL -- SYSTEM_OPTIONS -- SMS_RECIPIENT_LIST:** the menu control value
  (or zero when system option 0183 is present) is the available SMS count that caps
  the size of the recipient list.
- **WRKLBL / WRKLBLL1:** the physical work file holds one row per mobile number; the
  logical view is the one the program reads and the SMS sender program (MKT660)
  consumes. Both are overridden to a per-session member by the controller.

## 5. Key Design Notes

- The module is read-only against all master files; the only writes are the
  recipient work file rows added during the session.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The recipient list is a per-session work file, not a stored master entity; it is
  created, filled and removed within a single run.
- The display file (SST990FM) is included for completeness; it is the layout of the
  entry, list, subfile, exit and handphone-entry screens.

## 6. Known Gaps and Migration Notes

- The SMS sender program MKT660 and its target files are not staged; the destination
  of the work file after acceptance is "Unable to determine from source code."
- The internal layout of WRKLBL/WRKLBLL1 beyond the field written (the mobile
  number) is not fully documented in the staged source.
- The day table (SZDAYC) looked up via TBLF04 is a table file not staged in this
  folder; its content (day codes to names) is standard.
- The school-code key field of the operating-hour entity (SGMOPD) is not explicitly
  populated in the staged code; its runtime value is "Unable to determine from
  source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST990CL.CLP, SST990.RPG, SST990FM.DSPF |
