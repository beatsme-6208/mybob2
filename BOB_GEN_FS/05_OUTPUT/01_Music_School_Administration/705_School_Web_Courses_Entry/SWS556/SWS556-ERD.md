# School Web Courses Entry
## Entity Relationship Diagram (Business View)

> **Module:** School Web Courses Entry (SWS556CL / SWS556)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMCCT (via logical SGMCCTL1), SGMWCH, MENUCTL, SWS556FM
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4 | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Master (web code view) | SGMCCTL1 (unique logical over SGMCCT) | Course code (Course Short Name) | Validation of the entered code; show-back of number + description |
| Web Course | SGMWCH | Course code (layout not staged) | Browse source for the roll keys; holds the published web courses |
| Course Search Result | (returned by SGM507; no file of its own) | Selected course code | Cmd02 path: supplies the code passed to the hand-off program |
| Web Course Enquiry Result | (returned by SWS561; no file of its own) | Picked course code | Cmd03 path: supplies the code passed to the hand-off program |
| Hand-off Target Data | (SWS557; not staged) | Unable to determine from source code | Receives the user number + course code after Accept |
| Screen Control | MENUCTL | Control record | System name / screen name text at the top of SCRN1 |
| Entry Screen | SWS556FM | -- | Display file (SCRN1 course-code entry) |

## 2. ERD Diagrams

### Figure 4 -- School Web Courses Entry (Business View)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER ||--o{ WEB_COURSE : "code shared with control"
    COURSE_SEARCH_RESULT }o--|| COURSE_MASTER : "lists active codes"
    WEB_COURSE_ENQUIRY_RESULT }o--|| WEB_COURSE : "lists published courses"
    HANDOFF_TARGET_DATA ||--o{ COURSE_MASTER : "receives accepted code"
    COURSE_MASTER {
        string CourseCode
        number CourseNumber
        string CourseDescription
    }
    WEB_COURSE {
        string WebCourseCode
        number CourseNumber
        string CourseDescription
    }
    COURSE_SEARCH_RESULT {
        string SelectedCourseCode
        number CourseNumber
    }
    WEB_COURSE_ENQUIRY_RESULT {
        string PickedCourseCode
    }
    HANDOFF_TARGET_DATA {
        string Layout unknown, SWS557 not staged
    }
```

## 3. Entity Definitions

### 3.1 Course Master -- web code view (SGMCCTL1 over SGMCCT)

The logical file SGMCCTL1 (staged in _SUBPROGRAMS as SGMCCTL1.lf) is a UNIQUE view over the
physical Course Master File SGMCCT (staged in _SUBPROGRAMS as SGMCCT.pf, text "Course Master
File"), keyed on the course code. Fields referenced by this module:

| Field | Type | Business meaning |
|---|---|---|
| SGCSNM | char(8) | Course Short Name -- the course code; CHAIN key for validation |
| SGCNUM | packed(6,0) | Course Number -- shown back on SCRN1 after a valid code |
| SGCDSC | char(40) | Course Description -- shown back on SCRN1 after a valid code |

Other Course Master fields (base number, category, fee term, royalty vendor, record status,
audit stamps) exist in the physical file but are not touched by this module.

### 3.2 Web Course (SGMWCH)

The table of courses published to the Yamaha Music School web site. This module only reads
it: the roll keys step through its records and fill the screen with each record's web course
code, course number, and course description. The physical file definition is NOT staged;
fields used in source:

| Field | Type | Business meaning |
|---|---|---|
| SGHCDE | char (length per usage) | Web course code -- moved to the Course Code For Web field |
| SGHCD# | numeric | Course number -- moved (zero-suppressed) to the course-number field |
| SGHCDS | char | Course description -- moved to the description field |

Full layout, key structure, and record count: Unable to determine from source code.

### 3.3 Course Search Result (via SGM507)

SGM507 (staged, Course Search folder) displays the active course codes; on selection it
returns the course code (from the course master) and the course number to the caller by
reference. No file of its own -- a program-to-program result.

### 3.4 Web Course Enquiry Result (via SWS561)

SWS561 (staged, School Web Course Enquiry folder, module S709) lists the school's web
courses from the web course table; when the user picks one it returns the picked course
code to the caller. No file of its own -- a program-to-program result.

### 3.5 Hand-off Target Data (SWS557)

The program that receives the user's internal number and the accepted course code (Accept
path), or the searched/picked code (Cmd02/Cmd03 paths). SWS557 is NOT staged; file names,
layout, and behaviour: Unable to determine from source code.

### 3.6 Screen Control (MENUCTL) and Entry Screen (SWS556FM)

MENUCTL (staged in _SUBPROGRAMS, record RMENUCTL) supplies the centered system name
(CTLCTR) and screen name (CTLSCR) shown at the top of SCRN1; its chain fail indicator is
set but never tested in SWS556. SWS556FM (staged in this folder) defines SCRN1: a 24x80
workstation record with KEEP, command keys F01/F02/F03/F07, the red ERROR line, and the
Course Code For Web (input), Course Number (output, zero-suppressed), and Course
Description (output) fields; indicator 21 highlights the course-code field on a validation
failure.

## 4. Relationship Descriptions

- The **Course Master** (web code view) is the authority for which course codes exist; the
  **Web Course** table reuses the same course code for each published course (the module
  validates entered codes against the Course Master and browses the Web Course table).
- The **Course Search Result** lists active Course Master codes and supplies the selected
  code to the hand-off.
- The **Web Course Enquiry Result** lists the **Web Course** records and supplies the picked
  code to the hand-off.
- The **Hand-off Target Data** receives the accepted/searched/picked course code together
  with the user's internal number; what it then writes is Unable to determine from source
  code (SWS557 not staged).
- The **Screen Control** record supplies the screen text for the entry screen; it carries no
  business data.

## 5. Key Design Notes

1. SWS556 itself never writes to any file: validation reads the Course Master (chain) and
   the roll keys read the Web Course table (set/relative and backward reads); all data
   maintenance is delegated to SWS557.
2. The course code is the join point of the whole module: it is the validation key, the
   search result, the enquiry pick, and the hand-off parameter.
3. The roll-up/roll-down browse implements wrap-around at both ends of the Web Course table
   (blank-key reposition for forward wrap; highest-value key plus backward read for
   backward wrap).
4. The screen-text chain and the validation chain share one fail indicator (99); the
   startup result is overwritten before it could be tested.

## 6. Known Gaps and Migration Notes

- SWS557 (hand-off target / only write path) is not staged; the Hand-off Target Data entity
  is therefore undefined.
- SGMWCH (web course table) physical definition is not staged; only the three fields this
  module reads are known.
- SGMCCTL1.lf and SGMCCT.pf, MENUCTL.pf, and the utility programs (SGM580, DAT507, DAT508)
  are staged in _SUBPROGRAMS; SGM507 and SWS561 are staged in their own folders.
- The SWS556.RPG staged member carries 23 non-ASCII staging bytes in the sequence/change
  marker area (cols 1-5); they are staging artefacts and carry no business meaning (same
  pattern as other staged members in this batch).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SWS556 (S705) from staged source |