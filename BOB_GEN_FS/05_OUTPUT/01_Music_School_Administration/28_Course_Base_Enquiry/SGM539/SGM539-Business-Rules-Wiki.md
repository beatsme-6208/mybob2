# Business Rules Wiki: Course Base Enquiry

**Module:** SGM539 - Course Base Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

The Course Base Enquiry provides a pop-up search screen allowing users to locate and select a Base Classification entry from the course structure hierarchy. It is called from other programs that need a Base Classification value returned. The screen is read-only; no data is created or modified.

---

## BR-001: Hierarchical Classification Search

**Rule:** The course base classification system is hierarchical with four levels:

| Level | Business Name | Description |
|---|---|---|
| 1 | Base | The root department grouping |
| 2 | Sub-Base | A subdivision within a Base |
| 3 | Category | A category within a Sub-Base |
| 4 | Sub-Category | The most specific classification level |

**Rule:** The user may enter a starting point at any of the four levels. Only the levels the user has selected to filter by are active as input fields.

---

## BR-002: Toggle Filter Levels

**Rule:** Pressing Cmd 05 cycles through four filter configurations, activating progressively more levels of the hierarchy:

| Step | Active Filters | Input Fields Visible |
|---|---|---|
| 0 (default) | Base only | Base number only |
| 1 | Base + Sub-Base | Base and Sub-Base numbers |
| 2 | Base + Sub-Base + Category | Base, Sub-Base, Category numbers |
| 3 | All four levels | Base, Sub-Base, Category, Sub-Category |

**Rule:** When a higher-level filter is removed (stepping back), all lower-level filter values are automatically cleared to zero.

---

## BR-003: Position-at Search

**Rule:** The list is positioned to begin at the entered Base number. If no Base number is entered, the system defaults to Base 1.

**Rule:** When additional filter levels are active, the system scrolls to the nearest matching position for all specified levels.

---

## BR-004: Results List Columns

**Rule:** Each row in the results list displays the following information for one classification record:

| Column | Business Meaning |
|---|---|
| Selection field | Enter X to select this entry |
| Base | Root level number (yellow) |
| Sub-Base | Second level number (white) |
| Category | Third level number (blue) |
| Sub-Category | Fourth level number (pink) |
| Short Name | Abbreviated name of the classification at the deepest populated level |
| Status | Active or inactive indicator |
| Major Code | Associated major code number |
| Creation Date | Date the record was created (DD/MM/YYYY) |
| Updated Date | Date the record was last updated (DD/MM/YYYY) |

**Rule:** The Short Name column is colour-coded to indicate which level it describes: yellow = Base only, white = Sub-Base, blue = Category, pink = Sub-Category.

---

## BR-005: Paging Through Results

**Rule:** The list displays up to 12 records per page. Pressing the Roll Up key loads the next page of results.

**Rule:** When only Base-level filtering is active, the system skips automatically to the next Base entry after the current one, so Sub-Base, Category, and Sub-Category rows under the same Base are shown grouped together.

**Rule:** Similar skip-logic applies when filtering by Base and Sub-Base (skips to the next Sub-Base within the same Base), and when filtering by Base, Sub-Base and Category (skips to the next Category).

---

## BR-006: Selection and Return Values

**Rule:** The user selects an entry by typing X in the selection field. Only entries with a valid, non-zero Base number may be selected.

**Rule:** When a valid selection is made, the program returns four values to the calling program:
- Base number
- Sub-Base number
- Category number
- Sub-Category number

**Rule:** The calling program also receives the Short Name (up to 8 characters) of the selected classification.

**Rule:** Only one record may be selected per session. The first valid X selection terminates the search and returns the values immediately.

---

## BR-007: Date Display Conversion

**Rule:** Dates stored in the database in YYYYMMDD (YMD) format are displayed to the user in DD/MM/YYYY format using the system date conversion utility (DAT507).

---

## BR-008: Session Header

**Rule:** The screen header displays the current system date (with century) and the current time, refreshed each time the screen is presented.

**Rule:** The company name is read from the system control record (MENUCTL) and displayed in the header.

---

## BR-009: Exit Without Selection

**Rule:** Pressing Cmd 01 exits the enquiry without returning a selection. All output parameters are returned as zero or blank to the calling program.

---

## BR-010: No Records Found Behaviour

**Rule:** If no records match the entered search criteria, no results rows are displayed. The Roll Up key is disabled when no further records exist beyond the current page.

---

## Key Business Terms

| Term | Definition |
|---|---|
| Base Classification | A hierarchical grouping used to categorise courses within the music school's curriculum structure |
| Base | The highest (root) level of the classification hierarchy |
| Sub-Base | The second level, subdividing a Base |
| Category | The third level within a Sub-Base |
| Sub-Category | The most specific fourth-level classification |
| Short Name | An 8-character abbreviated label for a classification entry |
| Major Code | A numeric code associated with the classification for administrative reference |

---

*Document generated from source analysis of SGM539, SGM539FM (OPM RPG, IBM i). No data is written or changed by this programme.*
