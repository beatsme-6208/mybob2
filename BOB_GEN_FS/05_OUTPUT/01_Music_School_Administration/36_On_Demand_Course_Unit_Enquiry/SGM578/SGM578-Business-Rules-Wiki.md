# On Demand Course Unit Enquiry

**Module:** S36 | **Primary Program:** SGM578CL | **Type:** Subfile Enquiry (Read-Only)
**Document Standard:** Business View v2 | **Date:** December 2026

---

## 1. Purpose

The On Demand Course Unit Enquiry screen allows authorised school users to browse course unit
records that have associated on-demand event records. Users can search by course unit short name,
scroll through a paginated list of on-demand entries, and view each entry's valid period,
number of lessons, and lesson duration. No data is modified -- this is a pure read-only enquiry.

---

## 2. Access Control

**BR-001 -- School-Level Authentication Required**
Access requires a valid school user account validated by the central access control check
(SGM580 with MINLVL=1). Users who fail the check are returned to the calling menu without
seeing any data.

---

## 3. Search Behaviour

**BR-002 -- Course Unit Defaults to Caller-Supplied Value**
When called with a pre-selected course unit short name (passed as a parameter), the list
opens positioned at that unit's on-demand records. This supports cross-program drilldown
from other screens.

**BR-003 -- Start-at Search by Course Unit Short Name**
The user may enter a course unit short name in the "Start at" field to position the list at
that unit. Cmd 03 opens the Course Unit Enquiry popup (SGM551) to search and select a unit
interactively.

**BR-004 -- Screen Size Controls Page Size**
The number of rows displayed per page is fixed at 15. The paginated list supports roll-up
to advance to the next page of results.

---

## 4. Subfile Display Columns

The list screen (green-screen title: 'On Demand Course Unit Enquiry') shows the following
per row:

- Course unit short name
- Course unit description (up to 33 characters)
- Valid period in months
- Number of lessons
- Lesson duration in hours (displayed with two decimal places)

---

## 5. Data Loading Logic

**BR-005 -- Rows Sourced from Two Tables**
The list is built by reading course unit records from the course unit alpha view, then for
each unit, reading all associated on-demand event records. Each on-demand record produces
one subfile row. Course units with no on-demand records produce no rows.

**BR-006 -- Roll Up Advances Through Sequential Reads**
Page advancement reads the next batch of on-demand records sequentially. The system uses
sequential file reads rather than random key access when paging forward; this means page
content depends on the read position at the time of the roll-up, not a re-query.

---

## 6. Command Keys

| Key | Action |
|---|---|
| Cmd 01 | Return to menu |
| Cmd 03 | Open course unit search popup |
| Roll Up | Advance to next page of results |
| Change (02) | Reload subfile when search field is changed |

---

## 7. Data Entities Referenced

| Business Entity | Description |
|---|---|
| Course Unit Alpha View | Alphabetically ordered logical view of course unit master |
| On Demand Event Record | Stores valid period, lesson count, and duration per course unit |
| Course Unit Master | Provides course unit description |

---

## 8. Validation Rules

| Trigger | Rule | Outcome |
|---|---|---|
| Cmd 03 pressed | Calls SGM551 course unit helper | Returns selected unit to search field |
| Course unit name entered | Used as SETLL position key | List repositions; no error if not found |

---

## 9. Known Gaps and Limitations

- September 2013 modification (TAYLH) removed the requirement for a non-blank course unit
  short name to initiate the search. The list now loads from *LOVAL if no unit is specified,
  showing all units with on-demand records.
- There is no detail view for on-demand records -- the list is the only view available.
- No filtering by on-demand status or date range is supported.

---

## 10. Modernisation Notes

- The sequential page-advance pattern (READ rather than CHAIN+READP) makes the screen
  forward-only; a back-scroll capability would require a rearchitecture of the subfile
  load logic.
- The on-demand model (valid period + lesson count + duration) suggests course units can be
  taken flexibly; a modern interface might show a calendar or timeline view.
