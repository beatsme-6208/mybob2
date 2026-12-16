# Entity Relationship Diagram: Course Base Enquiry

**Module:** SGM539 - Course Base Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Diagram

```mermaid
erDiagram
    SYSTEM_CONTROL {
        string CompanyName
        string ControlScreen
    }

    BASE_CLASSIFICATION {
        int BaseNumber PK
        int SubBaseNumber PK
        int CategoryNumber PK
        int SubCategoryNumber PK
        string ShortName
        string Status
        int MajorCode
        date CreationDate
        date UpdatedDate
    }

    CALLING_PROGRAM {
        int ReturnedBaseNumber
        int ReturnedSubBaseNumber
        int ReturnedCategoryNumber
        int ReturnedSubCategoryNumber
        string ReturnedShortName
    }

    SYSTEM_CONTROL ||--o{ BASE_CLASSIFICATION : "provides header"
    BASE_CLASSIFICATION ||--o| CALLING_PROGRAM : "selected entry returned to"
```

---

## Entity Descriptions

### SYSTEM_CONTROL
Represents the system-wide control record (MENUCTL). Provides the company name displayed in the screen header. Read once at programme startup; not modified.

### BASE_CLASSIFICATION
The central entity of this enquiry (physical file: SGMBSE). Holds the four-level hierarchical classification used to group courses. Each record is uniquely identified by the combination of Base, Sub-Base, Category, and Sub-Category numbers. The Short Name is the abbreviated label for the deepest populated level. Status indicates whether the entry is active. Creation and Updated dates record the lifecycle of each entry.

### CALLING_PROGRAM
Represents the external programme that invokes this enquiry. This is not a database entity but a logical participant: it passes search parameters in and receives the selected classification values back when the user makes a selection. If the user exits without selecting, all returned values are zero or blank.

---

## Relationships

| Relationship | Type | Description |
|---|---|---|
| SYSTEM_CONTROL to BASE_CLASSIFICATION | One-to-many | The control record provides header information displayed alongside any number of classification entries |
| BASE_CLASSIFICATION to CALLING_PROGRAM | One-to-zero-or-one | At most one classification entry is selected and returned per session; the calling programme receives the selected entry's key values and Short Name |

---

## Key Attributes

| Attribute | Business Meaning | Source File |
|---|---|---|
| BaseNumber | Root-level classification number | SGMBSE (SGBNUM) |
| SubBaseNumber | Second-level classification number | SGMBSE (SGBSBS) |
| CategoryNumber | Third-level classification number | SGMBSE (SGBCAT) |
| SubCategoryNumber | Fourth-level classification number | SGMBSE (SGBSCT) |
| ShortName | Abbreviated name for the classification level | SGMBSE (SGBSNM) |
| Status | Active/inactive flag | SGMBSE (SGBSTS) |
| MajorCode | Administrative major code reference | SGMBSE (SGBMAJ) |
| CreationDate | Date the record was created (stored YYYYMMDD) | SGMBSE (SGBCDT) |
| UpdatedDate | Date the record was last updated (stored YYYYMMDD) | SGMBSE (SGBUDT) |

---

*ERD derived from source analysis of SGM539 (OPM RPG, IBM i). Entity names are business terms; physical file names are noted in Key Attributes for traceability.*
