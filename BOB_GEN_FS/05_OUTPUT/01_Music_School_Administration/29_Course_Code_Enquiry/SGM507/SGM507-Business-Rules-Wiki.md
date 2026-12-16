# Business Rules Wiki: Course Code Enquiry

**Module:** SGM507 - Course Code Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026

---

## Overview

The Course Code Enquiry is a pop-up search screen used by other programmes to allow staff to find and select a Course record by Course Code (short name). It is read-only and returns the selected Course Short Name and Course Number to the calling programme.

---

## BR-001: Active Courses Only

**Rule:** Only courses with an Active status are shown in the search results list.
Courses that are inactive are silently skipped during page loading and are never visible to the user.

**Introduced:** January 2013.

---

## BR-002: Search Positioning by Course Code

**Rule:** The user may type a Course Code (short name) in the "Start at Course Code" field. The results list is then positioned to begin at the first Course Code that is equal to or greater than what was entered.

**Rule:** If the caller passes a Course Code when invoking the screen, that code is pre-filled in the search field and the matching Course Description and Course Number are shown in the header as a reference.

---

## BR-003: Base Classification Cross-Reference

**Rule:** For each course displayed in the results list, the system looks up the Base Classification record using the course's root Base number. The Base Short Name is shown in the results list to help the user identify the department grouping the course belongs to.

**Rule:** If no matching Base Classification record is found, the Base Short Name column is left blank for that row.

---

## BR-004: Results List Columns

**Rule:** Each row in the results list shows:

| Column | Business Meaning |
|---|---|
| Selection field | Enter X to select this course |
| Course Code | Short name identifier for the course |
| Course Number | Numeric course identifier |
| Base Number | Root-level Base Classification number |
| Sub-Base Number | Sub-Base Classification number |
| Category Number | Category Classification number |
| Sub-Category Number | Sub-Category Classification number |
| Base Short Name | Abbreviated name of the Base Classification |
| Course Type | Two-character course type code |
| Fee Term | Number of fee terms |
| Maximum Level | Highest level offered for this course |
| Party Type | Indicates individual or group teaching |
| MOE Flag | Ministry of Education registration flag |
| Royalty | Royalty fee indicator |

---

## BR-005: Paging

**Rule:** The list displays up to 14 records per page. Pressing the Roll Up key loads the next page of active courses.

**Rule:** When the last page is reached, the Roll Up key is disabled.

---

## BR-006: Selection and Return Values

**Rule:** The user selects a course by typing X in the selection field next to the desired row.

**Rule:** When a valid selection is confirmed, the programme immediately returns to the calling programme, passing back:
- The selected Course Short Name (Course Code)
- The selected Course Number

**Rule:** Only one course may be selected per session. The first X selection terminates the search.

---

## BR-007: Exit Without Selection

**Rule:** Pressing Cmd 01 exits the enquiry without selecting any course. The calling programme receives a blank Course Short Name and zero Course Number.

---

## BR-008: Session Header

**Rule:** The screen header always shows the current date (with century, in DD/MM/YYYY format) and current time, plus the company name from the system control record.

---

## Key Business Terms

| Term | Definition |
|---|---|
| Course Code | An 8-character short name uniquely identifying a course (also called Course Short Name) |
| Course Number | A 6-digit numeric identifier for a course |
| Base Classification | The root-level department or discipline grouping a course belongs to |
| Base Short Name | An abbreviated label for the Base Classification |
| Active Course | A course with status A; eligible for enrolment and visible in search results |
| Fee Term | The number of billing periods in a course fee cycle |
| MOE Flag | Indicates whether the course is registered with the Ministry of Education |

---

*Document generated from source analysis of SGM507, SGM507CL, SGM507FM (OPM RPG, IBM i). This programme is read-only; no data is created or modified.*
