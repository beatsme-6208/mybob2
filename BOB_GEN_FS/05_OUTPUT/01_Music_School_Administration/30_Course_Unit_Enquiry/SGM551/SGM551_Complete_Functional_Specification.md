# Complete Functional Specification: Course Unit Enquiry

**Module:** SGM551 - Course Unit Enquiry
**Program:** SGM551 / SGM551CL
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Author (original):** Janice Tay, 22 June 2000
**Last Modified:** 18 February 2014 (TAYLH - add age from/to and lessons/month columns)
**Specification Date:** December 2026

---

## 1. Module Identity

| Field | Value |
|---|---|
| Module Name | Course Unit Enquiry |
| Primary Program | SGM551 |
| Controller CLP | SGM551CL |
| Display File | SGM551FM |
| Screen Title | "Course Unit Search" |
| Called From | Other programmes requiring a Course Unit selection |
| AS400 Source Library | BIBASSRC |
| Source File | SCSRC |

---

## 2. Business Purpose

The Course Unit Enquiry is a multi-key pop-up search screen that allows users to find and select a Course Unit record. It supports four search modes (toggle between Unit Short Name, Unit Number, Course Short Name, and Course Number) and an optional Key Fields selection screen. When a user selects an entry, the calling programme receives the Course Unit Number and Short Name. It also supports a detail view (press I) to display full course unit attributes without leaving the search screen.

---

## 3. Scope and Boundaries

**In scope:**
- Display a scrollable list of Course Unit records
- Toggle search key between four options (Unit Short Name, Unit Number, Course Short Name, Course Number)
- Display a "Search Key Fields" selection screen (Cmd 04)
- Display a full detail screen for any listed unit (I selection)
- Return selected Unit Number and Short Name to the calling programme
- Read age from/to and lessons per month from the Course Unit Age Attribute file

**Out of scope:**
- Creating, updating, or deleting Course Unit records
- Authentication or access level checking (no SGM580 call in CLP)
- Multi-school filtering

---

## 4. Programme Flow

### 4.1 Startup

1. CLP (SGM551CL) initialises two parameters: Unit Number (default value 999999) and Unit Short Name (blank), then calls SGM551.
2. SGM551 reads MENUCTL for the company name, then retrieves the current date via DATE10.
3. If Unit Number is not 999999, the programme is in "selection mode" (Cmd 01 visible for the user to pick a unit); otherwise it is in "enquiry only" mode (no X selection available).
4. If the caller passed a Unit Short Name, the initial search key is set to Short Name; otherwise the search starts on Unit Number.
5. The TOGGLE subroutine is called to initialise the correct search key indicator, then NEWOPT loads the first page.

### 4.2 Main Loop

6. The command bar (SCRN3) is written, then the control record (SCRN1) is displayed.
7. **Cmd 01** - exits; output parameters are set from the last selection (or remain at initial values if none).
8. **Cmd 04** - opens the Key Fields selection screen (SCRN4); the user may choose one of the four search keys by marking it with X.
9. **Cmd 05** - cycles the search key to the next option in the toggle sequence; the subfile is reloaded.
10. **CHANGE (02)** - a new search value was entered; NEWOPT re-positions and reloads.
11. **Roll Up (03)** - loads the next page.
12. **Subfile empty** - if no records loaded, the loop restarts.
13. **Selection X** - if in selection mode, the selected unit's Number and Short Name are returned to the caller and the programme ends.
14. **Selection I** - the full detail screen (SCRN5) is displayed for that unit; Cmd 01 returns to the list.

### 4.3 Toggle Search Key

The four available search keys cycle in order:
1. Course Unit Short Name
2. Course Unit Number
3. Course Short Name (Course Code)
4. Course Number

Each search key uses a different logical file or index:
- Unit Short Name: SGMCCUL1 (keyed by unit short name)
- Unit Number: SGMCCU (keyed by unit number)
- Course Short Name: SGMCCTJ1 (join file keyed by course short name)
- Course Number: SGMCCUL2 (keyed by course number)

The screen shows "Now Searching on.." followed by the description of the current key.

### 4.4 Subfile Loading

For search keys 1, 2, and 4 (Unit Short Name, Unit Number, Course Number): sequential reads from the respective logical file. For each record read, SGMCCT (Course Master) is chained to get the Course Short Name.

For search key 3 (Course Short Name): sequential reads from the SGMCCTJ1 join file, which already includes both unit and course data.

For every record loaded, SGMCCA (Course Unit Age Attributes) is chained by Unit Number to retrieve the Age From, Age To, and Lessons per Month values.

### 4.5 Detail View (I selection)

Pressing I on a row opens SCRN5 which shows the full unit detail:
- Unit Number, Short Name, Description
- Course Code, Course Description, Course Number
- Level, Class Type (decoded description via TBLF04)
- Minimum/Maximum class size
- Age From / Age To
- Total Lessons per Month
- Certificate Type (decoded via TBLF04)
- Next Course Unit (Short Name, Number, and Description)
- Creation Date/Time and created-by user name
- Updated Date/Time and updated-by user name

---

## 5. Screen Layout

### 5.1 SCRN1 - Search Control Screen (Subfile Control)

- **Line 1**: Programme ID (SGM551-1), Company Name, Date
- **Line 2**: "Course Unit Search", Time
- **Line 4**: "Now Searching on.." - current search key description
- **Lines 5-7**: Search input fields (Unit Short Name, Unit Number / Course Short Name, Course Number), depending on active key
- **Lines 9-10**: Column headings (Code, Description, Course Code, Level, Type, Lessons/Month)
- **Lines 11+**: Subfile rows (up to 10 per page)

### 5.2 SCRN2 - Subfile Row

Each row displays:
- Selection field (X to select, I for detail)
- Course Unit Short Name (Code)
- Course Unit Description
- Course Short Name
- Level
- Type
- Lessons per Month

Hidden fields: Unit Number, Course Number, Age From, Age To (passed to detail screen).

### 5.3 SCRN3 - Command Bar

- Cmd 01 = Return
- Cmd 04 = Search Key Fields
- Cmd 05 = Toggle Search
- X = Select (shown only in selection mode)
- I = Details
- Roll Key To Page

### 5.4 SCRN4 - Available Searches Selection Screen

Displays all four available search key descriptions. User marks one with X to jump directly to that search key.

- Cmd 01 = Return (without changing key)
- X to Select

### 5.5 SCRN5 - Course Unit Detail Screen

Full detail view of a selected unit. All fields are display-only. Cmd 01 returns to the list.

---

## 6. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| XGUNUM | Numeric | 6,0 | Unit Number (999999 = called from CLP; selection mode if not 999999) |
| XGUSNM | Character | 8 | Unit Short Name (pre-fills search field if provided) |

---

## 7. Output Parameters

| Parameter | Description | Returned Value |
|---|---|---|
| XGUNUM | Selected Course Unit Number | 6-digit numeric identifier |
| XGUSNM | Selected Course Unit Short Name | 8-character code |

If the user exits without selecting, XGUNUM is 0 and XGUSNM is blank.

---

## 8. File Usage

| File | Type | Usage | Description |
|---|---|---|---|
| MENUCTL | Physical | Read-once | System control record (company name) |
| SGMCCU | Physical | Keyed read | Course Unit master (key: unit number) |
| SGMCCUL1 | Logical | Keyed read | Course Unit by Short Name |
| SGMCCUL2 | Logical | Keyed read | Course Unit by Course Number |
| SGMCCTJ1 | Logical | Keyed read | Course Unit join with Course by Course Short Name |
| SGMCCT | Physical | Keyed chain | Course master (get Course Short Name per unit) |
| SGMCCA | Physical | Keyed chain | Course Unit Age Attributes (age range, lessons/month) |
| SCHUSR | Physical | Keyed chain | System Users (resolve user ID to name for audit fields) |
| SGM551FM | Display | Workstn | Screen definitions |

---

## 9. Called Sub-Programs

| Program | Purpose |
|---|---|
| DATE10 | Returns current system date with century in YYYYMMDD format |
| DAT507 | Converts dates between formats (YMD to DMY for display) |
| TBLF04 | Looks up a code value description from a named table (SGUTYP, SGUCTY) |

---

## 10. Key Business Rules

| Rule | Description |
|---|---|
| BR-001 | Four search keys are available; the user toggles between them with Cmd 05 or selects directly via Cmd 04 |
| BR-002 | When the search key is changed, the unused input fields are cleared and protected |
| BR-003 | Age From, Age To, and Lessons per Month are retrieved from the Age Attributes file for each unit row |
| BR-004 | Class Type and Certificate Type descriptions are decoded via the shared table lookup (TBLF04) in the detail view |
| BR-005 | Selection mode (X available) is active only when the caller passed a Unit Number other than 999999 |
| BR-006 | In enquiry-only mode (called from CLP with default 999999), the X selection indicator is hidden from the command bar |
| BR-007 | I selection opens the full detail screen; Cmd 01 on the detail screen returns to the list |
| BR-008 | Only one selection per session; selecting X immediately returns and exits |
| BR-009 | Dates in the detail view are displayed in DD/MM/YYYY format; times are HH:MM:SS |

---

## 11. Modification History

| Date | Author | Description |
|---|---|---|
| 22 June 2000 | Janice Tay | Programme created |
| 08 August 2006 | TAYLH | Added detail display screen (SCRN5 / I selection) |
| 22 October 2008 | TAYLH | Removed close files during toggle (performance improvement) |
| 21 January 2013 | TAYLH | Renamed unit code and course code fields |
| 18 February 2014 | TAYLH | Added Age From/To, Lessons per Month columns; renamed list fields |

---

## 12. Error Handling

No explicit error messages are defined. Failed cross-reference chains (Course Short Name, Age Attributes, User Name) result in blank or zero values being displayed for those fields; no programme interruption occurs.

---

## 13. Security and Access

No authentication call (SGM580) is present. Access is controlled entirely by the calling programme.

---

## 14. Performance Notes

The page size is 10 records. The TOGGLE subroutine changes the active logical file without closing and reopening files (since the October 2008 change), improving toggle performance. Each page load chains SGMCCA once per record for age attributes.

---

## 15. Dependencies

| Dependency | Type | Notes |
|---|---|---|
| SGMCCU | Physical file | Course Unit master |
| SGMCCUL1 | Logical file | Keyed by Unit Short Name |
| SGMCCUL2 | Logical file | Keyed by Course Number |
| SGMCCTJ1 | Logical file | Join: Course Unit + Course by Course Short Name |
| SGMCCT | Physical file | Course master |
| SGMCCA | Physical file | Course Unit Age Attributes |
| SCHUSR | Physical file | System Users |
| DATE10 | Utility | Available in BIBASSRC/CTLSRC |
| DAT507 | Utility | Available in BIBASSRC/CTLSRC |
| TBLF04 | Utility | Available in BIBASSRC/MMSRC |

---

## 16. Assumptions and Limitations

- The programme is a utility search/selection screen; it has no maintenance capability.
- The detail view (SCRN5) is display-only; no editing is possible.
- Only one course unit can be selected per invocation.
- The "enquiry only" mode (default from CLP) suppresses the X selection option entirely.

---

*Specification generated from source analysis of SGM551, SGM551CL, SGM551FM (OPM RPG, IBM i).*
