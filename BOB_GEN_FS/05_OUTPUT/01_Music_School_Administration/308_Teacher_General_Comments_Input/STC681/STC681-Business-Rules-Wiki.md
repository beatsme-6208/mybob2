# Teacher General Comments Entry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Teacher General Comments Entry module (STC681CL / STC681) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

The module is the landing screen of the Teacher General Comments family. It lists the
general comments held against one teacher (from the shared comment file SGMCOM,
comment class 'STCMST', comment type '1') and drives the family members: STC682
(add/amend a comment), STC683 (view comment detail), STC684CL (print listing), and the
shared teacher search STC501.

All rules are traced directly to source code. Statements marked "Unable to determine
from source code" indicate areas where the staged source does not prove the behaviour.

---

## 1. Module Summary

| Item | Value |
|---|---|
| Menu option | Teacher General Comments Entry |
| Programs | STC681CL (controller), STC681 (main, "SSR from EDU") |
| Created | Tee Chong Hong, 16/06/2008 |
| Primary file | SGMCOM -- shared comment file (read here; written by STC682) |
| Screens | STC681FM: SCRN1 (control/list), SCRN2 (subfile row), SCRN3 (command footer overlay) |
| Keyed searches | STC501 (teacher), Cmd02 reload |
| Family members called | STC682 (add/amend), STC683 (detail), STC684CL (print listing) |
| Data written by this program | None -- STC681 only reads and calls out |

---

## 2. Source Files Reviewed

| File | Type | Lines | Notes |
|---|---|---|---|
| STC681CL.CLP | CLP | 37 | SGM580 auth, then CALL STC681 with user number and teacher number 0 |
| STC681.RPG | OPM RPG | 317 | Main program; staged capture appears truncated (see section 7) |
| STC681FM.DSPF | DDS DSPF | 95 | SCRN1/SCRN2/SCRN3; TS comment dated 2008-06-17 by TEECH |

---

## 3. Authentication and Entry

| Rule | Description | Source |
|---|---|---|
| BR-001 | School User authentication required: SGM580 called with area 'SCH', the IBM i profile, minimum access level 1, and program name 'STC681'. If the cancel code is not 'OK', the program ends silently (no error message). | STC681CL.CLP lines 26-29 |
| BR-002 | The controller passes the authenticated user number (INNBR) and a teacher number that is always zero (declared VALUE(0), never assigned). The module therefore always opens with no teacher selected. | STC681CL.CLP lines 8, 35 |
| BR-003 | The acting user's default school is resolved by chaining SCHUALL1 on user number + flag 'Y'; the school number found becomes the default school (DFSTR) handed to the child programs. If no record is found, the default school stays zero. | STC681.RPG lines 72-74 |

---

## 4. Screen Behaviour

### 4.1 List Screen (SCRN1)

| Rule | Description | Source |
|---|---|---|
| BR-004 | The list is keyed strictly: Comment Class 'STCMST' + Teacher Number + Comment Type '1'. Only comments of this one class/type combination for the selected teacher are listed. | STC681.RPG lines 42-56 |
| BR-005 | Every list row shows: school short name (from TBLSTR chain on the comment's school; blank if the school is unknown), comment creation date (converted from stored YMD to display DMY), creator name (MENUPRL2 mapping of the comment's creator ID; blank if unmapped), and the comment text. | STC681.RPG lines 270-293 |
| BR-006 | A search flag mechanism (ACCF) is set to blank when no teacher is selected and 'Y' otherwise; it is passed to STC683 with the detail request. Its exact downstream meaning is inside STC683, which was not found. | STC681.RPG lines 34-40, 211-219 |
| BR-007 | Selecting 'I' on a row calls STC683 (comment detail) with teacher number, comment type, default school, user number, the raw stored creation date, and the flag; after it returns the selection is cleared and the list is redisplayed. | STC681.RPG lines 211-223 |
| BR-008 | Selection value 'X' is accepted and silently cleared (no action). | STC681.RPG lines 225-229 |

### 4.2 Command Keys

| Key | Rule | Source |
|---|---|---|
| Cmd 01 | Return -- exit the module. | STC681.RPG lines 88 |
| Cmd 02 | Reload the list for the current teacher (re-set the SGMCOM position and re-read). | STC681.RPG lines 92-95, 243-253 |
| Cmd 03 | Teacher search: allowed only when a teacher number has been entered (indicator 14 guard). Calls STC501, reloads the teacher name from STCMST, then reloads the list. | STC681.RPG lines 99-115 |
| Cmd 05 | Print listing: allowed only with a teacher entered. Calls STC684CL (no parameters shown), then reloads the list. | STC681.RPG lines 119-125 |
| Cmd 09 | Add/Amend comments: allowed only with a teacher entered. Teacher number must not be blank (ERR,1) and the teacher must exist in STCMST (ERR,2). Calls STC682 with teacher number, comment type, default school, and user number. | STC681.RPG lines 129-161 |
| Enter | Validates teacher number (ERR,1 if zero / ERR,2 if the teacher does not exist); handles subfile Change (reload) and Roll-up (load next page); scans subfile rows for selections. | STC681.RPG lines 163-234 |

### 4.3 Error Handling

| Rule | Description | Source |
|---|---|---|
| BR-009 | The error line shows one of a table of compile-time messages (ERR array, 15 slots x 60 chars). Only two messages appear in the staged capture: 01 "Teacher Number must not be blank !" and 02 "Teacher not exist, please check !". Errors do not abort; the list screen redisplays. | STC681.RPG lines 22, 315-317 |
| BR-010 | Indicators 50/51/55 control subfile state: 50 = subfile cleared, 51 = subfile has no records, 55 = end of comment records reached while loading. | STC681.RPG lines 245-296; STC681FM.DSPF lines 38-40 |

---

## 5. Process Flow (Summary)

```mermaid
flowchart TD
    A[Menu option selected] --> B{School user auth min level 1}
    B -- fail --> Z[Silent exit]
    B -- pass --> C[Resolve default school and teacher name]
    C --> D[List screen with teacher filter]
    D --> E{User action}
    E -- Cmd 03 --> F[Teacher search then reload list]
    F --> D
    E -- Cmd 05 --> G[Print listing via STC684CL]
    G --> D
    E -- Cmd 09 --> H{Teacher entered and exists}
    H -- no --> I[Show error message]
    I --> D
    H -- yes --> J[Comment entry or amend via STC682]
    J --> D
    E -- Select I --> K[Comment detail via STC683]
    K --> D
    E -- Cmd 01 --> Z
```

---

## 6. Validation Rules Summary

| ID | Field / Action | Rule | Message |
|---|---|---|---|
| V-001 | Teacher Number (Enter, Cmd09) | Must not be zero | ERR,1 "Teacher Number must not be blank !" |
| V-002 | Teacher Number (Enter, Cmd09) | Must exist in STCMST | ERR,2 "Teacher not exist, please check !" |
| V-003 | Cmd 03 / 05 / 09 | Require a teacher number first (indicator 14 guard) | Key suppressed (no message) |
| V-004 | Entry authentication | SGM580 must return OK | Silent exit (no message) |

The full ERR table (15 slots) is not visible in the staged capture; additional messages
may exist in the live source. Unable to determine from source code.

---

## 7. Known Gaps and Notes

| Item | Note |
|---|---|
| Truncated staged capture | The staged STC681.RPG ends mid ERR-table (after message 02) and contains no working-storage (D-spec) section. Field lengths/formats below are inferred from usage. Live member should be re-read to confirm. |
| Child programs not staged | STC682 (comment entry/amend), STC683 (comment detail), STC684CL (print listing) were not found in local staging or the shared sub-program inventory. Their internal validation and data writes are NOT documented here. |
| Comment file shared | SGMCOM is a common comment file shared across the system; this module reads only class 'STCMST', type '1'. Other modules write other classes. |
| Creator name mapping | Creator names come from MENUPRL2 (comment-creator mapping), which is distinct from MENUPRF used in other modules. |
| MENUCTL opened uninitialized | The F-spec for MENUCTL carries the UC (uninitialized control) flag; the chain at open may fail with indicator 99 and no header text would display. |
| Subfile page limit | The load loop is hard-coded to 99 iterations where the commented-out original used a screen-size constant; more than one page of comments can theoretically load. |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business Rules Wiki from local staged sources (Business View v2) |

---

*End of Teacher General Comments Entry -- Business Rules Wiki*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC681_Teacher_General_Comments_Input\*
