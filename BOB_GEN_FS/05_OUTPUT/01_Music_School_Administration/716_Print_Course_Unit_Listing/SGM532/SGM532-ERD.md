# Print Course Unit Listing
## Entity Relationship Diagram (Business View)

> **Module:** Print Course Unit Listing (SGM532; no CLP -- menu calls the RPG directly)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** MENUCTL, SGMCCUL1, SGMCCT, SGMCCU; printer file SGM532RPO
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
| Course Unit Listing Source | SGMCCUL1 (logical file; keyed by unit code per cross-referenced analysis) | Unit code (logical key, per cross-reference) | Primary read source -- one printed detail row per record; read sequentially first to last |
| Course Unit | SGMCCU | Unit number | Lookup file -- looked up by next-unit number to obtain the successor unit code |
| Course | SGMCCT | Course number | Lookup file -- looked up by course number to obtain the course name |
| Menu Control | MENUCTL | Control key (chained on 1) | Start-up control record; chained at start, not-found indicator not tested |
| Course Unit Report Output | SGM532RPO (printer file) | Header/detail/footer record formats | Report output -- header per page, one detail row per record, one footer at end |

## 2. ERD Diagrams

### Figure 1 -- Course Unit Listing Data Relationships

> **Figure 1 -- Course Unit Listing Data Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE {
        number CourseNumber
        string CourseName
    }
    COURSE_UNIT {
        number UnitNumber
        string UnitCode
    }
    COURSE_UNIT_LISTING_SOURCE {
        number UnitNumber
        number CourseNumber
        number Level
        string ClassType
        string UnitDescription
        string UnitCode
        string CertificateType
        number MinClassSize
        number MaxClassSize
        number NextUnitNumber
    }
    COURSE ||--o{ COURSE_UNIT : "groups"
    COURSE_UNIT_LISTING_SOURCE }o--o| COURSE : "looks up course name by course number"
    COURSE_UNIT_LISTING_SOURCE }o--o| COURSE_UNIT : "looks up next unit code by next unit number"
```

Menu Control (MENUCTL) and the report output (SGM532RPO) are listed in the Entity
Overview and Entity Definitions but are deliberately not drawn as relationship partners
of the data entities: the menu control record is a start-up read with no data link, and
the printer file is an output target, not a data relationship.

## 3. Entity Definitions

> Field meanings are cross-referenced from the published SGM551 and SGM530 analyses
> (same physical files). The file definitions themselves are NOT staged; exact field
> sizes, keys and nullability cannot be determined from source code. Type basis: uses
> of the field in a numeric-add operation imply numeric; uses in a character-move
> operation imply alphanumeric.

### 3.1 Course Unit Listing Source (SGMCCUL1)

Primary read source. The program reads it sequentially (first record to last); a renamed
record format (RSGMCCU) is declared for this file, matching the declaration pattern of
course unit maintenance program SGM530. Fields referenced by this module:

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Unit number | numeric | Course unit number printed in the row | SGUNUM (line 60) |
| Course number | numeric | Owning course; lookup key to Course | SGCNUM (lines 62-63) |
| Level | numeric | Teaching level | SGULVL (line 64) |
| Class type | alphanumeric | Class type code, printed as stored | SGUTYP (line 65) |
| Unit description | alphanumeric | Full descriptive name of the unit | SGUDSC (line 66) |
| Unit code | alphanumeric | Short name of the unit | SGUSNM (line 67) |
| Certificate type | alphanumeric | Certificate type code, printed as stored | SGUCTY (line 68) |
| Max class size | numeric | Maximum class size | SGUMAX (line 69) |
| Min class size | numeric | Minimum class size | SGUMIN (line 70) |
| Next unit number | numeric | Successor unit; lookup key to Course Unit | SGUNCU (lines 71-73) |

### 3.2 Course Unit (SGMCCU)

Lookup file for the successor unit. The program clears the next-unit code area, chains
this file by the next-unit number, and takes the successor unit code if found.

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Chain key | numeric | Value used for the lookup -- the next-unit number from the listing source | WGUNCU (lines 71-73) |
| Unit code | alphanumeric | Successor unit short name, printed in the row | SGUSNM (line 74) |

Note: the key field of SGMCCU itself cannot be determined from source code (the file
DDS is not staged); the lookup uses the next-unit number value as the chain argument.

### 3.3 Course (SGMCCT)

Lookup file for the course name. The program clears the course name area, chains this
file by the record course number, and takes the course name if found.

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Course number | numeric | Chain key -- the listing source record course number | SGCNUM (lines 62-63) |
| Course name | alphanumeric | Printed in the row when the course exists | SGCSNM (line 63) |

Note: the sibling course master analysis (SGM530) also shows a course description
field; this module does not read it.

### 3.4 Menu Control (MENUCTL)

Start-up control record. Chained on key 1 at start-up; the found/not-found indicator is
not tested (established family pattern -- see Known Gaps).

| Business Field | Type | Business Meaning | Source Field |
|---|---|---|---|
| Control key | -- | Chain argument 1 (start-up control record) | line 40 |

Layout of MENUCTL cannot be determined from source code (definition not staged).

### 3.5 Course Unit Report Output (SGM532RPO, printer file)

Output target. The program writes three record types: a header record (first page and
after every page overflow), a detail record (one per course unit record) and a footer
record (once at the end). The printer file definition is not staged; its layout,
header/footer text and page depth cannot be determined from source code.

## 4. Relationship Descriptions

1. **Course groups Course Unit.** Each course unit belongs to exactly one course (the
   listing source record carries the owning course number). Established by the
   cross-referenced SGM551/SGM530 analyses; not independently provable from this
   module source beyond the course number lookup.
2. **Listing source looks up Course name (optional).** For each printed row the program
   chains SGMCCT by the record course number. Found: the course name is printed. Not
   found: the course name area stays blank; no error. Many listing rows may reference
   the same course; a row may also reference no course at all.
3. **Listing source looks up Course Unit code (optional).** For each printed row the
   program chains SGMCCU by the record next-unit number. Found: the successor unit code
   is printed. Not found: the area stays blank; no error. The successor reference is a
   curriculum-sequence pointer; a blank result means no successor exists or the pointer
   is broken -- the source does not distinguish the two.
4. **Menu Control is not data-related to the listing.** It is read once at start-up
   (chain on key 1, indicator untested) and plays no part in row construction.

## 5. Key Design Notes

1. SGMCCUL1 is a logical file keyed by unit code (cross-referenced from published
   SGM551/SGM530 analyses); the sequential read therefore prints in the logical file
   record sequence. The DDS definition is not staged.
2. Both lookups are optional and fail silently (blank area, no message) -- the report
   tolerates orphan references; no referential-integrity check exists in the module.
3. A renamed record format (RSGMCCU) is declared for SGMCCUL1 -- the same declaration
   pattern used by course unit maintenance program SGM530.
4. The start-up chain on MENUCTL never tests found/not-found (family-wide pattern).
5. The module is read-only; the only output is the printer file SGM532RPO (device 01).
6. Class type and certificate type codes are printed as stored -- no decode step exists
   in this module (the sibling enquiry module decodes them via the shared table
   utility).

## 6. Known Gaps and Migration Notes

| Gap / Risk | Note |
|---|---|
| File definitions not staged | MENUCTL, SGMCCUL1, SGMCCT, SGMCCU: exact keys, field sizes and nullability cannot be determined from source code. |
| Printer file not staged | SGM532RPO layout, header/footer text, page depth and overflow definition cannot be determined from source code. |
| No definition lines in staged member | Work fields are referenced but not declared in SGM532.rpg; member completeness cannot be determined from source code. |
| Header names SGM515 | The program header comment names SGM515 although the program is SGM532; traceability anomaly only. |
| Migration | Map the three data entities to the new schema keeping the optional-lookup semantics; preserve blank-on-missing behaviour or replace it with an explicit warning if desired. |

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 1 -- Course Unit Listing Data Relationships | diagrams/fig4_erd.jpg | To be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build (Business View v2) from staged source SGM532.rpg (78 lines); business names cross-referenced from published SGM551 and SGM530 analyses. |