# Business Rules Wiki: Course Unit Enquiry

**Module:** SGM551 - Course Unit Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

The Course Unit Enquiry is a multi-key pop-up search screen that allows staff to find and select a Course Unit from within other programmes. It supports four different search approaches and an optional detail view. No data is created or changed.

---

## BR-001: Four Search Keys Available

**Rule:** The user may search the Course Unit list using any one of four keys:

| Search Mode | What is Entered | List Ordered By |
|---|---|---|
| 1 | Course Unit Short Name | Unit Short Name |
| 2 | Course Unit Number | Unit Number |
| 3 | Course Short Name (Course Code) | Course Short Name |
| 4 | Course Number | Course Number |

**Rule:** Only one search key is active at any time. The screen displays "Now Searching on.." followed by the description of the current key.

---

## BR-002: Toggle Between Search Keys

**Rule:** Pressing Cmd 05 (Toggle Search) cycles the search key to the next option in the sequence (1 -> 2 -> 3 -> 4 -> 1).

**Rule:** When the search key changes, all input fields that are not relevant to the new key are automatically cleared and made non-enterable.

---

## BR-003: Select Search Key via Key Fields Screen

**Rule:** Pressing Cmd 04 opens a "Display Available Searches" screen listing all four search options. The user may mark one with X to jump directly to that search mode.

**Rule:** Pressing Cmd 01 on the Key Fields screen returns to the list without changing the current search key.

---

## BR-004: Results List Columns

**Rule:** Each row in the results list displays:

| Column | Business Meaning |
|---|---|
| Selection field | Enter X to select; enter I to view details |
| Course Unit Code | Short name identifier for the unit |
| Course Unit Description | Full descriptive name of the unit |
| Course Code | Short name of the parent course |
| Level | Teaching level number |
| Type | Class type code |
| Lessons per Month | Total number of lessons per calendar month |

---

## BR-005: Age Attributes Shown per Row

**Rule:** For each unit displayed in the list, the system retrieves the Age From, Age To, and Lessons per Month values from the Course Unit Age Attributes record. These are stored as separate fields.

**Rule:** If no Age Attributes record exists for a unit, those values are displayed as zero.

---

## BR-006: Paging

**Rule:** The list displays up to 10 records per page. Pressing Roll Up loads the next page.

**Rule:** When the last page is reached, Roll Up has no effect.

---

## BR-007: Selection Mode vs Enquiry-Only Mode

**Rule:** When this screen is called from the system controller (CLP) for standalone browsing, it operates in Enquiry-Only mode: the X selection option is not shown in the command bar and no unit can be selected to return to a caller.

**Rule:** When this screen is called from another programme that needs a unit returned, it operates in Selection mode: the X selection option is shown and the user may select one unit.

---

## BR-008: Select a Course Unit

**Rule:** In Selection mode, the user selects a Course Unit by typing X in the selection field. The programme immediately returns the selected Unit Number and Unit Short Name to the calling programme and closes.

**Rule:** Only one course unit can be selected per session.

---

## BR-009: View Full Unit Details

**Rule:** The user may type I in the selection field for any listed unit to open the Course Unit Detail screen. This screen is display-only and shows the following information:

| Detail | Business Meaning |
|---|---|
| Unit Number | Numeric unit identifier |
| Short Name | 8-character unit code |
| Description | Full unit name |
| Course Code | Parent course short name |
| Course Description | Parent course full name |
| Course Number | Parent course numeric identifier |
| Level | Teaching level |
| Class Type | Decoded description of the type code |
| Minimum / Maximum Size | Minimum and maximum class enrolment |
| Age From / Age To | Eligible student age range |
| Total Lessons per Month | Lessons per calendar month |
| Certificate Type | Decoded description of the certificate category |
| Next Course Unit | The unit that follows this one in the curriculum sequence |
| Creation Date/Time and By | When and by whom the record was created |
| Updated Date/Time and By | When and by whom the record was last updated |

**Rule:** Pressing Cmd 01 on the detail screen closes it and returns to the search list.

---

## BR-010: Decoded Descriptions in Detail View

**Rule:** The Class Type code is decoded using the shared table lookup service (TBLF04) with table name SGUTYP; the resulting description is displayed alongside the code.

**Rule:** The Certificate Type code is decoded using the same service with table name SGUCTY.

**Rule:** If no matching description is found, the description field is left blank.

---

## BR-011: Next Course Unit Link

**Rule:** The detail view shows the Next Course Unit in the curriculum sequence. Both the Short Name and the full Description of the next unit are displayed.

**Rule:** If no next unit is configured, the Next Course Unit fields are left blank.

---

## BR-012: Audit Trail in Detail View

**Rule:** Creation and update dates are displayed in DD/MM/YYYY format. Times are displayed in HH:MM:SS format.

**Rule:** The User ID of the person who created or last updated the record is resolved to their full name from the system users file. If the user is not found, only the User ID is shown.

---

## BR-013: Exit Without Selection

**Rule:** Pressing Cmd 01 on the main search screen exits the enquiry. If in Selection mode, the calling programme receives a zero Unit Number and blank Unit Short Name.

---

## Key Business Terms

| Term | Definition |
|---|---|
| Course Unit | A specific instructional unit within a course, with its own level, type, and scheduling attributes |
| Course Unit Code | An 8-character short name uniquely identifying a course unit |
| Unit Number | A 6-digit numeric identifier for a course unit |
| Course Code | The 8-character short name of the parent course |
| Course Number | A 6-digit numeric identifier for a course |
| Level | The teaching level number associated with a course unit |
| Class Type | A code indicating the instructional format (e.g. individual, group) |
| Age Attributes | Age eligibility range and lesson frequency settings for a course unit |
| Certificate Type | The category of certification associated with a course unit |
| Next Course Unit | The course unit that students typically progress to after completing this one |

---

*Document generated from source analysis of SGM551, SGM551CL, SGM551FM (OPM RPG, IBM i). This programme is read-only; no data is created or modified.*
