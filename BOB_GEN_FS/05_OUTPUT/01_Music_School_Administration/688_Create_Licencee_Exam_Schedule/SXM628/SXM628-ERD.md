# Create Licencee Exam Schedule

## Entity Relationship Diagram (Business View)

> **Module:** Create Licencee Exam Schedule (SXM628CL / SXM628)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SXM628CL_Create_Licencee_Exam_Schedule)
> **Physical Files:** MENUCTL, SFCMST, SGMEXML1 (logical), STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2/SXMSDHL3 (logical), RSXMSDH (logical, declared but never written); SXM628FM is a display file (not an entity)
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
| USER | AS/400 user profile (RTVUSRPRF) | user profile name | Supplies the profile to SGM580; the internal user number it returns identifies the operator throughout |
| MENU_CONTROL | MENUCTL (record 1) | control record no | Top and bottom screen captions |
| EXAM_CENTRE | SFCMST | centre number | Validates the Examination Centre field; supplies the centre description |
| EXAM | SGMEXML1 (logical; physical file DDS not staged) | exam code | Validates the Examination Code field; supplies the exam number and exam name |
| EXAMINER | SXMENR | examiner number | Validates examiners 1-3; supplies internal number and examiner type |
| TEACHER | STCMST | teacher number | Examiner name when the examiner type is '1' |
| LICENSEE_TEACHER | SXMTCH | licensee teacher number | Examiner name for every other examiner type |
| EXAMINER_INVIGILATION | SXMIVG | examiner number (NER#) | Authorization: which grades each examiner may invigilate, and the date window |
| GRADE | SGMGRD | grade code (SXIGNU) | Maps the invigilation grade to the exam number it belongs to |
| EXAM_SCHEDULE | schedule file, read through logical views SXMSDHL2 and SXMSDHL3 (DDS not staged) | SXMSDHL2: exam no, centre no, schedule YMD, studio no; SXMSDHL3: schedule YMD | Read-only: duplicate-schedule overlap check and cross-school examiner-clash check |
| EXAM_SCHEDULE_TARGET | RSXMSDH (logical, renamed SDHL3; declared, never written by SXM628) | n/a from source | The intended write target -- all persistence happens inside SXM629CL, which is not staged |
| SCHEDULE_CREATE_REQUEST | (no physical file -- 17-parameter call handed to SXM629CL on F7) | n/a | One request per accepted screen: user, centre, studio, exam no, date, 6 break/session times, 3 examiners, return key |
| STORE_SEARCH_REQUEST | (no physical file -- 2-parameter call handed to SGM526 on F2) | n/a | One request per F2: user number out, store number out |
| EXAM_SEARCH_REQUEST | (no physical file -- 1-parameter call handed to SXM505 on F4) | n/a | One request per F4: exam code in/out |
| EXAMINER_SEARCH_REQUEST | (no physical file -- 3-parameter call handed to SXM546 on F5/F6/F8) | n/a | One request per search: examiner no in/out, grade out, start date out |

Note: this module **writes no business file at all**. Every file SXM628
opens is input-only (or, for RSXMSDH, declared without any write/update
opcode). The only write path is the F7 call to SXM629CL, whose source is
not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ SCHEDULE_CREATE_REQUEST : "keys and accepts schedules"
    USER ||--o| STORE_SEARCH_REQUEST : "F2 search for authorised exam store"
    USER ||--o| EXAMINER_SEARCH_REQUEST : "F5/F6/F8 search for an examiner"
    EXAM_CENTRE ||--o{ EXAM_SCHEDULE : "sessions are held at a centre"
    EXAM ||--o{ EXAM_SCHEDULE : "sessions run one exam"
    EXAM ||--o{ EXAMINER_INVIGILATION : "grade maps to exam"
    GRADE ||--o{ EXAMINER_INVIGILATION : "invigilation carries a grade"
    EXAMINER ||--o{ EXAMINER_INVIGILATION : "examiner holds invigilation records"
    EXAMINER ||--o{ EXAM_SCHEDULE : "named in examiner slots 1 to 3"
    EXAMINER ||--o| TEACHER : "type 1 examiner is a teacher"
    EXAMINER ||--o| LICENSEE_TEACHER : "other type examiner is a licensee teacher"
    EXAM_SCHEDULE ||--o| SCHEDULE_CREATE_REQUEST : "accepted screen handed to SXM629CL"
    EXAM_CENTRE ||--o{ SCHEDULE_CREATE_REQUEST : "centre and studio carried in request"
    EXAM ||--o{ SCHEDULE_CREATE_REQUEST : "exam number carried in request"
    MENU_CONTROL ||--o| SCHEDULE_CREATE_REQUEST : "captions shown while scheduling"

    USER {
        string PROFILE "signed-on user profile"
        numeric INNUMB "internal user number returned by SGM580"
    }

    MENU_CONTROL {
        numeric CTLREC "record 1"
        string CTLCTR "top caption"
        string CTLSCR "bottom caption"
    }

    EXAM_CENTRE {
        numeric STRNO "centre number"
        string SFFRDS "centre description"
    }

    EXAM {
        string EXAM "exam code, 8 characters"
        numeric SXMNUM "exam number"
        string SXMNAM "exam name"
    }

    EXAMINER {
        numeric SXENO "examiner number keyed on screen"
        numeric SXRTNU "internal examiner number"
        string SXETTY "examiner type, 1 means teacher"
    }

    TEACHER {
        numeric STTNO "teacher number"
        string STFNAM "first name"
        string SXLNAM "middle name"
        string STONAM "last name"
    }

    LICENSEE_TEACHER {
        numeric SXTNO "licensee teacher number"
        string SXFNAM "first name"
        string SXLNAM "middle name"
        string SXONAM "last name"
    }

    EXAMINER_INVIGILATION {
        numeric NERX "examiner number, file key"
        numeric SXISDT "authorization start date"
        numeric SXIEDT "authorization end date, zero means open"
        string SXIGNU "grade code"
    }

    GRADE {
        string SXGRDN "grade code"
        numeric SXMNUM "exam number the grade belongs to"
    }

    EXAM_SCHEDULE {
        numeric EXMNUM "exam number"
        numeric SXSSTR "centre number"
        numeric SCHYMD "schedule date YMD"
        numeric SXSSTD "studio number"
        numeric SXSSTI "session start time"
        numeric SXSETI "session end time"
        numeric SXEEM1 "examiner 1"
        numeric SXEEM2 "examiner 2"
        numeric SXEEM3 "examiner 3"
        string SXSSTS "schedule status, V verified"
    }

    EXAM_SCHEDULE_TARGET {
        string NOTE "declared as RSXMSDH, never written by SXM628"
    }

    SCHEDULE_CREATE_REQUEST {
        numeric INNUMB "internal user number"
        numeric STRNO "centre"
        numeric STDNO "studio, forced equal to centre"
        numeric EXMNUM "exam number"
        string SCHDTE "date in DD/MM/YYYY display form"
        numeric SSTIME "session start"
        numeric SETIME "session end"
        numeric TB1STM "tea break 1 start"
        numeric TB1ETM "tea break 1 end"
        numeric LBSTM "lunch start"
        numeric LBETM "lunch end"
        numeric TB2STM "tea break 2 start"
        numeric TB2ETM "tea break 2 end"
        numeric EN1 "examiner 1"
        numeric EN2 "examiner 2"
        numeric EN3 "examiner 3"
        string CMDKEY "2-character return key from SXM629CL"
    }

    STORE_SEARCH_REQUEST {
        string OUTNMA "user number out, 50 characters"
        string ZTRNUM "store number out, 30 characters"
    }

    EXAM_SEARCH_REQUEST {
        string EXAM "exam code in and out"
    }

    EXAMINER_SEARCH_REQUEST {
        numeric ENX "examiner number in and out"
        numeric GRDX "grade out, unused afterwards"
        numeric ESTDX "examiner start date out, unused afterwards"
    }
```

## 3. Entity Definitions

### 3.1 USER

The signed-on AS/400 profile. The controller retrieves it with RTVUSRPRF
and passes it to SGM580; the internal user number SGM580 returns (INNUMB)
is used by SXM628 to identify the operator (passed on to SGM526 on F2 and
to SXM629CL on F7).

### 3.2 MENU_CONTROL

Record 1 of MENUCTL. Two fields (CTLCTR, CTLSCR) are referenced into the
screen by REFFLD and display as the top (line 1, col 18) and bottom
(line 21, col 2) captions. Read at start-up with no miss handler.

### 3.3 EXAM_CENTRE

Examination centre master SFCMST, keyed by centre number. The keyed centre
must exist; the description (SFFRDS, 40 characters) displays in blue on
line 3 and is also copied into the studio description.

### 3.4 EXAM

Exam master read through the logical file SGMEXML1, keyed by the 8-character
exam code. A hit supplies the exam number (SXMNUM) used by every later
check and the exam name (SXMNAM) shown in pink on line 6. The physical file
DDS is not staged.

### 3.5 EXAMINER

Examiner register SXMENR, keyed by the examiner number keyed on screen.
Supplies the internal number (SXRTNU, shown) and the type (SXETTY, shown).
Type '1' means the examiner is a system teacher; any other value means a
licensee teacher -- the two determine which name file is referenced.

### 3.6 TEACHER / LICENSEE_TEACHER

Teacher master STCMST and licensee teacher file SXMTCH, both keyed by the
examiner's internal number. Each holds three name parts of 12/16/16
characters which SST508 assembles into the 40-character display name. A
miss blanks the name -- no error.

### 3.7 EXAMINER_INVIGILATION

Invigilation file SXMIVG, keyed by examiner number (NER#). Each row says:
this examiner may invigilate grade SXIGNU between SXISDT and SXIEDT (zero
end date means no expiry). The CHKNER subroutine walks the rows for each
named examiner and requires at least one row whose window covers the
schedule date.

### 3.8 GRADE

Grade master SGMGRD, keyed by the grade code SXIGNU. The authorization
check chains this file and requires the grade's exam number (SXMNUM) to
equal the exam being scheduled -- an examiner may only be booked for an
exam their invigilation grade maps to.

### 3.9 EXAM_SCHEDULE

The schedule file, read through two logical views:

- SXMSDHL2, key (exam number, centre number, schedule YMD, studio number)
  -- the duplicate-schedule overlap check positions on this key and scans
  forward, skipping records with status 'V'.
- SXMSDHL3, key (schedule YMD) -- the examiner-clash check positions on the
  schedule date and scans forward, skipping 'V' records and records of the
  same school, comparing the three examiner slots.

Both scans run to end-of-file without re-filtering on the key (see Key
Design Notes). No DDS for the underlying physical file is staged.

### 3.10 EXAM_SCHEDULE_TARGET

Declared as `F RSXMSDH KRENAME SDHL3` (line 22) but never written: the
program has no WRITE, UPDAT, DELET or CLEAR opcode. It is shown as an
entity for completeness of the logical design; the real write happens
inside SXM629CL.

### 3.11 SCHEDULE_CREATE_REQUEST

The logical object created on F7: seventeen positional parameters handed
to SXM629CL (see the attribute list in the diagram). Note the date travels
in the DD/MM/YYYY display form, not in the YMD form used by the internal
checks. The returned 2-character command key decides whether the screen is
retained (KA) or blanked.

### 3.12 STORE_SEARCH_REQUEST / EXAM_SEARCH_REQUEST / EXAMINER_SEARCH_REQUEST

Logical request objects for the F2/F4/F5-F6-F8 search assists. Each is a
positional parameter call to an external program (SGM526, SXM505,
SXM546); none corresponds to a file in this module.

## 4. Relationship Descriptions

- One USER may create many SCHEDULE_CREATE_REQUEST over time; each request
  belongs to exactly one user.
- One EXAM_CENTRE hosts many EXAM_SCHEDULE rows; a schedule row is held at
  exactly one centre (and, since the studio is forced equal to the centre,
  in exactly one "studio").
- One EXAM is run by many EXAM_SCHEDULE rows; each row runs exactly one
  exam.
- One EXAMINER holds zero or more EXAMINER_INVIGILATION rows; each row
  references exactly one EXAMINER and one GRADE.
- One GRADE is referenced by many EXAMINER_INVIGILATION rows; each grade
  belongs to exactly one EXAM (via SGMGRD.SXMNUM).
- Each EXAM_SCHEDULE row names up to three EXAMINERs (slots 1/2/3); an
  examiner may appear on many schedule rows, but only once per row.
- An EXAMINER of type '1' references one TEACHER; any other type references
  one LICENSEE_TEACHER. The reference is optional at display time -- a miss
  shows a blank name.
- MENU_CONTROL record 1 captions the panel during all scheduling activity.
- One accepted screen yields exactly one SCHEDULE_CREATE_REQUEST; that
  request carries one centre, one exam and up to three examiners.

## 5. Key Design Notes

1. **Read-only module.** SXM628 is a pure entry/validation panel: 11
   input-only (or key-only) files plus one declared-but-unused write
   target. All persistence sits in SXM629CL.
2. **Two scan keys, one physical file family.** The duplicate check and
   the clash check read the schedule data through two differently-keyed
   logical views (SXMSDHL2, SXMSDHL3), and the unused write declaration
   renames a third logical view (SDHL3) onto RSXMSDH.
3. **The studio is not a separate entity.** The studio number and
   description are force-copies of the centre number and description; the
   studio master files that used to back the F3 search are commented out of
   the source.
4. **Status 'V' = verified.** Both guard scans skip schedule rows whose
   status is 'V', i.e. only non-verified rows count as potential clashes.
   The meaning of the other status values is "Unable to determine from
   source code." (no DDS, and SXM629CL not staged).
5. **Authorization is by grade-to-exam mapping, not by a direct
   examiner-exam link.** The join is EXAMINER -> EXAMINER_INVIGILATION
   (date window) -> GRADE -> EXAM, all resolved inside the CHKNER
   subroutine.
6. **Date duality.** Internal checks use YMD (SCHYMD); the F7 request
   carries the original DD/MM/YYYY display value (SCHDTE).

## 6. Known Gaps and Migration Notes

1. **No DDS staged for any referenced file.** MENUCTL, SFCMST, SGMEXML1,
   STCMST, SXMTCH, SXMENR, SXMIVG, SGMGRD, SXMSDHL2/3 and RSXMSDH have no
   staged definitions; field names and keys above are those referenced by
   SXM628's active code.
2. **SXM629CL not staged.** The write path -- file, fields, initial
   status, return keys other than KA -- is "Unable to determine from
   source code."
3. **SGM526, SST508, SST510 staged as stubs; SXM505 and SXM533 absent.**
   The search-assist and message-format internals are "Unable to determine
   from source code."
4. **Over-scan risk in both guard scans** (no key re-filter, reads to
   end-of-file) -- see Business Rules Wiki gaps 11.3/11.4. In a
   re-implementation these should become keyed range queries.
5. **RSXMSDH declaration is dead** and can be removed in any rebuild; the
   ERD keeps it only to document the apparent original intent.
6. **The "Schedule Batch Status" field (SCHSTS)** on the screen is
   blanked at initialization and never set or read; its intended link to a
   schedule status is untraceable.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | mermaid source embedded in section 2; rendered image to be created separately |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, generated from staged sources in 01_SOURCE_FILE\SXM628CL_Create_Licencee_Exam_Schedule. ASCII only, no rendered images; mermaid fenced block for Figure 4. |
