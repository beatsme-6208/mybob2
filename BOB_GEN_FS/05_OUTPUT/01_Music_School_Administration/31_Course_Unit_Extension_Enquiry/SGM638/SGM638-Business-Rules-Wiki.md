# Business Rules Wiki: Course Unit Extension Enquiry

**Module:** SGM638 - Course Unit Extension Enquiry
**Menu Description:** Course Unit Extension Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## 1. System Overview

| Program | Type | Purpose |
|---|---|---|
| SGM638CL | CLP Controller | Initialises parameters and calls SGM638 in Enquiry mode |
| SGM638 | RPG (OPM) | Course Unit Extension search and optional selection screen |
| SGM638FM | DDS Display File | Screen definitions (SCRN1 control, SCRN2 subfile rows, SCRN3 command bar) |

This programme provides a scrollable search screen showing all Course Unit Extension records. Each row links a Course Unit to a Booking Code, a Month number, and an Enrolment Report flag. The screen operates in two modes: **Enquiry mode** (read-only browsing, no selection allowed) and **Maintenance mode** (selection with X returns the chosen unit to the calling programme). When called directly from the menu via SGM638CL, the screen is always in Enquiry mode.

---

## 2. How to Access

This programme is accessed from the School Course Administration menu as option 31 (Course Unit Extension Enquiry). It is also called internally by SGM637 (Course Unit Extension Maintenance) when the user searches for an existing extension record.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 31 | SGM638CL |
| SGM637 (internal) | Cmd 02 Search | SGM638 direct |

---

## 3. User Stories Summary

| Story ID | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Browse Extension Records by Unit Code | P0 | BR-001, BR-002 |
| US-002 | Search Starting from a Known Unit Code | P1 | BR-002, BR-003 |
| US-003 | Understand Booking Code Descriptions | P1 | BR-004 |
| US-004 | View Enrolment Report Flag per Row | P1 | BR-005 |
| US-005 | Select an Extension Record (Maintenance Mode) | P0 | BR-006, BR-007 |
| US-006 | Exit Without Selecting | P0 | BR-008 |

---

## 4. Business Rules

### BR-001: Dual Operating Mode

**Rule:** The programme operates in one of two modes determined when it is called:
- **Enquiry Mode** (default from SGM638CL): The results list is read-only. No selection with X is possible. This is the standard mode when the screen is opened from the menu.
- **Maintenance Mode** (called from SGM637 with a mode flag): X selection is active. Selecting a row returns the Course Unit Short Name to SGM637.

**Business impact if violated:** A user in Enquiry mode must not be able to accidentally change data in another programme by selecting a row. The mode is set at programme startup and cannot be changed by the user.

---

### BR-002: Position-at Search by Unit Code

**Rule:** The user may enter a Course Unit Short Name (Course Unit Code) in the "Start at Course Unit" field. The results list is positioned to begin at the first extension record whose unit code is equal to or after the entered value.

**Rule:** If a Course Unit Code is passed in by the calling programme, it is pre-filled in the search field. The matching Unit Description is auto-populated in the header.

---

### BR-003: Results List Loads Extension Records Grouped by Unit

**Rule:** The results list is loaded by reading Course Unit records in short-name order and, for each unit, reading all its Extension records. Each Extension record appears as one row in the list.

**Rule:** A unit that has no extension records does not appear in the list. Only units with at least one Extension record are shown.

---

### BR-004: Booking Code Description Decoded per Row

**Rule:** Each Extension record stores a three-character Booking Code. The programme looks up the full description for this code from the shared code table (Booking Code table) and displays it alongside the code.

**Rule:** If no description is found for the Booking Code, the description column is left blank for that row.

---

### BR-005: Enrolment Report Flag Displayed

**Rule:** Each extension row shows the Enrolment Report flag (a single character). This flag indicates whether the booking is included in enrolment reporting. Added January 2011.

---

### BR-006: X Selection Only Available in Maintenance Mode

**Rule:** In Enquiry mode, the selection field is display-only (input is blocked). The command bar does not show "Select with an X".

**Rule:** In Maintenance Mode, the user can type X in the selection field for one row. When X is entered and the screen is submitted, the Course Unit Short Name of the selected row is returned to the calling programme, and this programme closes.

---

### BR-007: One Selection per Session

**Rule:** Only one extension row may be selected per invocation. The first valid X entry is processed immediately; the programme ends and returns to the caller.

---

### BR-008: Exit Without Selecting

**Rule:** Pressing Cmd 01 (End) exits the enquiry without returning any selection. The calling programme receives a blank or unchanged value for the output parameter.

---

### BR-009: Paging

**Rule:** The list displays up to 14 rows per page. The Roll Up key loads the next page of extension records.

**Rule:** When no further records exist beyond the current page, Roll Up has no effect.

---

## 5. Process Flow

1. Programme starts; system date is retrieved and formatted.
2. If a Course Unit Code was passed in, the unit description is pre-loaded for display in the header.
3. The extension records for the starting unit are loaded into the scrollable list.
4. The screen is displayed (Enquiry mode: read-only; Maintenance mode: selectable).
5. The user may type a new Course Unit Code to reposition the list, or press Roll Up to page forward.
6. In Maintenance mode, the user types X to select a row; the Short Name is returned to the caller.
7. Cmd 01 exits at any point without returning a selection.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Selection only in Maintenance mode | X entered in Enquiry mode | Input is blocked; field is display-only |
| Valid selection entry | Only X is a valid selection character | Any entry other than X is cleared |

---

## 7. Security and Access

| Action | Required Access | Notes |
|---|---|---|
| Open in Enquiry mode | Any valid IBM i user with menu authority | No authentication programme is called by SGM638CL |
| Open in Maintenance mode | Called from SGM637 which enforces its own access control | Mode determined by the calling programme |

> **Risk note:** No SGM580 authentication is called in SGM638CL. Any user with menu authority for option 31 can open this screen. Access control relies entirely on IBM i menu object authority.

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Course Unit Code | 8-character short name of the course unit | Used as the search key; pre-filled if passed by caller |
| Course Unit Description | Full name of the course unit | Auto-populated from the Course Unit Master when the unit code is entered |
| Course Unit Number | Numeric identifier for the unit (hidden field) | Used internally for file keying; not shown to the user |
| Month Number | Month number for this extension record (1-40) | Displayed in the results list |
| Booking Code | 3-character code for the booking arrangement | Displayed with its description from the Booking Code table |
| Booking Code Description | Full text description of the booking code | Decoded via shared table lookup; blank if not found |
| Enrolment Report Flag | Single character indicating report inclusion | Displayed in the results list |

---

## 9. Error Messages

No explicit error messages are defined in this programme. Invalid selections are silently cleared.

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGMCUX | Course Unit Extension Table (source of all displayed rows) | Available (BIBASSRC/SCSRC) |
| SGMCCU | Course Unit Master (look up unit description) | Available (BIBASSRC/SCSRC) |
| SGMCCUL1 | Course Unit logical file keyed by Short Name | Available (BIBASSRC/SCSRC) |
| MENUCTL | System control record (company name, screen header) | Available |
| TBLF04 | Shared table lookup utility (decode Booking Code) | Available (BIBASSRC/MMSRC) |
| DAT507 | Date format conversion utility | Available (BIBASSRC/CTLSRC) |
| DAT508 | Date retrieval utility (get current date in DDMMYYYY) | Available (BIBASSRC/CTLSRC) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No authentication | SGM638CL does not call SGM580. Any menu user can open this screen in Enquiry mode. If the booking code table is sensitive, this is a risk. | US-001 |
| Read-only vs selectable confusion | In Maintenance mode the same screen becomes selectable. Users working in Enquiry mode have no visual indication of this dual behaviour. | US-005 |
| Booking code description availability | If the TBLF04 lookup table does not contain a Booking Code, the description shows blank. The user has no way to know the correct description from this screen. | US-003 |

---

## 12. Considerations for Modernisation

1. Replace the dual-mode flag approach with two separate modern web endpoints: a read-only browse API and a selection API, to eliminate the mode-confusion risk.
2. The Booking Code description lookup could be replaced with a database join, eliminating the runtime table call.
3. Consider adding a filter by Booking Code or Enrolment Report flag to reduce scrolling through large datasets.
4. The SGM638CL controller should be updated to call SGM580 (or a modern equivalent) to enforce access control, rather than relying on IBM i menu authority alone.

---

*Document generated from source analysis of SGM638, SGM638CL, SGM638FM (OPM RPG, IBM i). This programme is read-only in Enquiry mode; no data is created or modified.*
