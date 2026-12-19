# Dropout Report
## Entity Relationship Diagram (Business View)

> **Module:** Dropout Report (SST972CL / SST972 / SST973 / SST973JQ)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC
> **Physical Files:** TBLSTR, SGMCCT, SGMCCUL1, MENUPRF, MENUCTL, SCHUCT, SCHCPD, SGMBSE, SGMCCTL3, SGMCCUL2, SGMCLSL1, WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagram](#2-erd-diagram)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

---

## 1. Entity Overview

Eleven reference/authorisation files and six per-run work files are accessed by the
SST972 module. There is no single central movement file in this module: the batch
first builds a **Class Extraction** set (WRKDBT) from the **Class Listing**
(SGMCLSL1), filtered by the user's school and course sets, and then the termination
records for the period (WRKSCN, populated by SST974 which is not staged) carry the
dropout detail to the print programs. The **School Selection** (WRKDLC) and **Course
Selection** (WRKDPT) work files carry the selection -- or the all-authorised derived
set -- between the screen program, the batch extraction, and the print chain.
Authorisation entities (**User Profile Preference**, **User Course
Authorisation**, **User Course Table**) scope both what the screen validates and
what the batch may include when no school/course was keyed.

| Business Entity | Physical File | Access | Role in Module |
|---|---|---|---|
| School Master | TBLSTR | Read | Validate single keyed school; looped in batch to build the all-authorised-schools set |
| Course Code | SGMCCT | Read | Keyed course unit's course code must exist here |
| Course Unit Lookup | SGMCCUL1 | Read | Validate keyed course unit; resolve description and course unit number |
| User Profile Preference | MENUPRF | Read | Signed-in user profile to internal user number |
| System Control | MENUCTL | Read | Screen header/footer text |
| User Course Authorisation | SCHUCT | Read (batch) | Per-user course subscription flag ('A'/'S') driving all-course derivation |
| User Course Table | SCHCPD | Read (batch) | Course base exclusions for flag 'S' users |
| Course Base | SGMBSE | Read (batch) | Register of course bases; looped when no course unit selected |
| Course Control | SGMCCTL3 | Read (batch) | Enumerate courses of an included course base |
| Course Unit Listing | SGMCCUL2 | Read (batch) | Enumerate course units of a course |
| Class Listing | SGMCLSL1 | Read (batch) | Classes per school; source of the class set |
| School Selection | WRKDLC | Read-write (per-run member) | Selected (or derived) schools for the batch run |
| Course Selection | WRKDPT | Read-write (per-run member) | Selected (or derived) course units for the batch run |
| Class Extraction | WRKDBT | Read-write (per-run member) | Extracted class set (store, class number, class actual start date, course unit number) |
| Termination Record | WRKSCN | Read-write (per-run member) | Dropout records for the period (from SST974) |
| Termination View | WRKSCNL1 / WRKSCNL2 | Read (per-run member, logical) | Sorted views of WRKSCN consumed by the print programs |

---

## 2. ERD Diagram

> **Figure -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER ||--o{ CLASS_LISTING : "hosts classes"
    COURSE_UNIT_LOOKUP ||--o{ COURSE_UNIT_LISTING : "name and number views"
    COURSE_CODE ||--o{ COURSE_UNIT_LOOKUP : "codes the unit"
    COURSE_BASE ||--o{ COURSE_CONTROL : "contains courses"
    COURSE_CONTROL ||--o{ COURSE_UNIT_LISTING : "enumerates units"
    COURSE_UNIT_LISTING ||--o{ CLASS_LISTING : "offered in classes"
    CLASS_LISTING ||--o{ CLASS_EXTRACTION : "extracted into"
    USER_PROFILE_PREFERENCE ||--|| USER_COURSE_AUTHORIZATION : "authorises courses"
    USER_COURSE_AUTHORIZATION }o--o{ COURSE_BASE : "subscribes to"
    USER_COURSE_AUTHORIZATION }o--o{ USER_COURSE_TABLE : "excludes bases"
    CLASS_EXTRACTION ||--o{ TERMINATION_RECORD : "dropout detail for"
    TERMINATION_RECORD ||--o{ TERMINATION_VIEW : "viewed sorted as"
    SCHOOL_SELECTION }o--o{ SCHOOL_MASTER : "references"
    COURSE_SELECTION }o--o{ COURSE_UNIT_LISTING : "references"
```

Attribute details are in the Entity Definitions below; only attributes proven by
usage in the staged source are shown.

---

## 3. Entity Definitions

### SCHOOL_MASTER (physical file TBLSTR)

**Business Purpose:** Register of schools/stores.

**Attributes proven by staged usage:** STRNUM (school/store number, key), STRNAM
(school name, displayed on screen). Staged definition: TBLSTR.pf.

### COURSE_CODE (physical file SGMCCT)

**Business Purpose:** Register of course codes; the keyed course unit's course code
must exist here.

**Attributes proven by staged usage:** SGCNUM (course code, key); SGBNUM (base
number), SGBSBS (sub-base), SGBCAT (category), SGCSNM (course name) appear as
sorting/display dimensions of the termination records. Staged definition: SGMCCT.pf.

### COURSE_UNIT_LOOKUP (physical file SGMCCUL1)

**Business Purpose:** Lookup keyed by the 8-character course unit name; used for
keyed-value validation (description and course unit number).

**Attributes proven by staged usage:** 8-character course unit name (key), SGUDSC
(description displayed on screen), SGCNUM (course code, checked in SGMCCT), SGUNUM
(course unit number written to the course selection). Staged definition:
SGMCCUL1.lf.

### USER_PROFILE_PREFERENCE (physical file MENUPRF)

**Business Purpose:** Maps the signed-in user profile to an internal user number
used for the school and course authorisation checks.

**Attributes proven by staged usage:** user profile (key), internal user number.
Staged definition: MENUPRF.pf.

### SYSTEM_CONTROL (physical file MENUCTL)

**Business Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Staged
definition: MENUCTL.pf.

### USER_COURSE_AUTHORIZATION (physical file SCHUCT)

**Business Purpose:** Per-user course authorisation record keyed by user and course
base; its subscription flag (SUSBSL, 'A' or 'S' in the staged logic) decides whether
the all-course-unit derivation runs and how. Business meaning of the flags: Unable
to determine from source code (file definition not staged).

### USER_COURSE_TABLE (physical file SCHCPD)

**Business Purpose:** Per-user course base table; for subscription flag 'S' users, a
course base present here is excluded from the derived course set. Definition not
staged; exact contents Unable to determine from source code.

### COURSE_BASE (physical file SGMBSE)

**Business Purpose:** Register of course bases; looped in batch when no course unit
selection was made. Staged definition: SGMBSE.pf.

### COURSE_CONTROL (physical file SGMCCTL3)

**Business Purpose:** Course control table keyed by course base number; looped in
batch to enumerate the courses of each included base. Definition not staged.

### COURSE_UNIT_LISTING (physical file SGMCCUL2)

**Business Purpose:** Course unit lookup keyed by course number; looped in batch to
enumerate the course units of each course and write them to the course selection.
Staged definition: SGMCCUL2.lf.

### CLASS_LISTING (physical file SGMCLSL1)

**Business Purpose:** Class listing keyed by store number; read per school in batch
to build the class set.

**Attributes proven by staged usage:** store number (key), SCLNUM (class number,
written to WRKDBT), SCLASD (class actual start date, written to the WSMCSD field of
WRKDBT), SGUNUM (course unit number, written to the WITEMN field of WRKDBT and used
to test membership of the course set). Staged definition: SGMCLSL1.lf (base file
SGMCLS is staged separately; SGMCLSL1 is the listing view used here).

### SCHOOL_SELECTION (physical file WRKDLC)

**Business Purpose:** Per-run temporary member holding the selected schools -- the
single keyed school, the multi-selected set, or (in batch) the all-authorised set
inserted by SST973. Staged definition: WRKDLC.pf.

### COURSE_SELECTION (physical file WRKDPT)

**Business Purpose:** Per-run temporary member holding the selected course unit
numbers -- the single keyed unit, the multi-selected set, or (in batch) the
derived all-authorised set. Staged definition: WRKDPT.pf.

### CLASS_EXTRACTION (physical file WRKDBT)

**Business Purpose:** Per-run temporary member holding the extracted class set.
Record fields written by SST973: store number, class number (SCLNUM), class actual
start date (WSMCSD field), course unit number (WITEMN field). The staged WRKDBT
definition carries the header text "School Debtor Trx File" -- a shared
multi-member work file reused across modules; the layout for this use is what SST973
writes. Staged definition: WRKDBT.pf (shared).

### TERMINATION_RECORD (physical file WRKSCN)

**Business Purpose:** Per-run temporary member holding the student termination
(dropout) records for the From..To period, populated by SST974 (not staged).

**Attributes proven by usage (report sort keys):** SCNBNM (course base number),
SCNCSM (course name), SCNUSM (course unit name), SCNRSN (exit reason). Full layout:
Unable to determine from source code (definition not staged and populating program
not staged).

### TERMINATION_VIEW (physical files WRKSCNL1 / WRKSCNL2)

**Business Purpose:** Logical files over WRKSCN providing the sorted views consumed
by the print programs. Sorted orders proven by the driver's query keys: report 1
summary -- course base number, course name, course unit name, exit reason; report 4
-- exit reason, course base number, course name, course unit name. Definitions not
staged.

---

## 4. Relationship Descriptions

| Relationship | Cardinality | Basis in Source |
|---|---|---|
| School Master -- Class Listing | One school hosts many classes | SGMCLSL1 keyed by store number, read per school in SST973 |
| Course Unit Lookup -- Course Unit Listing | Name and number views of the unit register | SGMCCUL1 keyed by unit name; SGMCCUL2 keyed by course number |
| Course Code -- Course Unit Lookup | One course code codes many units | Keyed unit's SGCNUM chained to SGMCCT in screen validation |
| Course Base -- Course Control | One base contains many courses | SGMCCTL3 read by course base in SST973 |
| Course Control -- Course Unit Listing | One course enumerates many units | SGMCCUL2 looped by course number in SST973 |
| Course Unit Listing -- Class Listing | One unit offered in many classes | Class row's SGUNUM tested against the course set in SST973 |
| Class Listing -- Class Extraction | Extracted classes are a per-run subset | SST973 writes matching class rows to WRKDBT |
| Class Extraction -- Termination Record | One extracted class contributes dropout detail | SST974 (not staged) populates WRKSCN for the class set; linkage details Unable to determine from source code |
| Termination Record -- Termination View | View is a sorted read of the same member | WRKSCNL1/WRKSCNL2 are logicals over WRKSCN; OPNQRYF sorts per report |
| User Profile Preference -- User Course Authorisation | One internal user has course authorisation rows | SCHUCT keyed by user + course base, read in SST973 |
| User Course Authorisation -- Course Base / User Course Table | Subscription flag scopes bases and exclusions | SUSBSL 'A'/'S' logic in SST973; business meaning Unable to determine from source code |
| School Selection / Course Selection -- Masters | Temporary selections reference master data | WRKDLC/WRKDPT populated from TBLSTR / SGMCCUL1 (screen) or TBLSTR / SGMBSE-SGMCCTL3-SGMCCUL2 (batch) |

Cardinalities beyond what the staged code demonstrates (for example whether a class
can change course unit during its life) are Unable to determine from source code.

---

## 5. Key Design Notes

1. **Per-run member architecture.** Every work file (WRKDLC, WRKDPT, WRKDBT,
   WRKSCN, WRKSCNL1, WRKSCNL2) is a multi-member file; a member name is obtained at
   start (MBRGET), created (ADDMBR / ADDLFMBR), and zeroed at end (ZAPMBR). All
   programs run with file overrides pointing at that member.
2. **Selection falls back to authorisation.** When no school or course unit is
   keyed (and no multi-selection made), the batch derives the sets from the user's
   MENUPRF/SCHUCT/SCHCPD authorisation rows rather than from the master registers
   alone.
3. **The dropout period is on the termination record, not the class.** Unlike the
   sibling enrolment/dropout module (S546), the class set here is not filtered by a
   commencement-month window; SST974 applies the From..To termination-month period
   when it builds WRKSCN (not staged).
4. **Two sorted views, one data set.** The report 1 summary and report 4 read the
   same WRKSCN member through different OPNQRYF sort orders created immediately
   before each print call.

---

## 6. Known Gaps and Migration Notes

| Gap / Risk | Detail |
|---|---|
| Termination extractor not staged | SST974 absent; which movement records qualify as a termination and how they link to the WRKDBT class set is not provable |
| Print programs not staged | SST975, SST976, SST977, SST978, SST981 and their printer files absent; report columns cannot be modelled |
| Authorisation tables not staged | SCHUCT, SCHCPD, SGMCCTL3 definitions not staged; the business meaning of the subscription flags ('A'/'S') and of SCHCPD exclusions is not provable |
| Work file layouts partial | WRKSCN/WRKSCNL1/WRKSCNL2 layouts inferred from the report sort keys only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File" |
| Extraction always runs | The class and termination extractions run even when only report 3 or 4 is selected (the report gate is commented out in the staged driver) |
| Hardcoded job name | The batch job always runs as SST973JQ regardless of report mix |

---

*End of SST972 ERD (Business View v2.0)*
*Entities and attributes traced to local staged source: SST972CL.CLP, SST972.RPG, SST972FM.DSPF, SST973.RPG, SST973JQ.CLP*
*Document standard: Business View v2 | December 2026*
