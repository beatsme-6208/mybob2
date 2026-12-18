# Franchise Teacher Class Enquiry

> **Module:** Franchise Teacher Class Enquiry (SFC576)
> **Menu:** Called from School Administration menu as S No 352
> **Business Area:** Teacher Administration -- Franchise School Operations
> **Document Version:** v2 (Business View)
> **Generated:** December 2026

---

## 1. System Overview

**Purpose:**
The Franchise Teacher Class Enquiry module allows authorised school administration staff to view the classes being taught by a franchisee teacher across one or more franchise school locations. Users can filter the class list by franchise school, course unit, teaching month, day of week, and class status (active or inactive). Two drill-down actions are available: view class details or view the students enrolled in a class.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| SFC576CL | CL Controller | Entry point; calls RPG directly (no authorisation check) |
| SFC576 | RPG | Main enquiry logic; loads subfile of franchisee class records |
| SFC576FM | Display File | Green-screen interface: search panel (SCRN1) and results list (SCRN2) |

---

## 2. How to Access

This module is accessed from the School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 352 | SFC576CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View franchisee teacher classes | P0 | BR-001, BR-002 |
| US-002 | Filter classes by school location | P1 | BR-003 |
| US-003 | Filter classes by course unit | P1 | BR-004 |
| US-004 | Filter classes by teaching month | P1 | BR-005 |
| US-005 | Filter classes by day of week | P1 | BR-006 |
| US-006 | Filter classes by class status | P1 | BR-007 |
| US-007 | View class detail | P1 | BR-008 |
| US-008 | View students in a class | P1 | BR-009 |
| US-009 | Search for a teacher by number | P1 | BR-002 |

---

## 4. Business Rules

### BR-001: Teacher number is required to load the class list

**Rule:** The enquiry always starts with a teacher number. Without a valid teacher number, no class records are shown.

**Business Impact:**
- Pass: The system displays the teacher name alongside the teacher number and loads the class subfile.
- Fail: The error message "Please enter valid teacher number." is displayed and the class list is not loaded.

**Related Stories:** US-001, US-009

---

### BR-002: Teacher must exist in the teacher master

**Rule:** The teacher number entered must correspond to an active record in the teacher master file.

**Business Impact:**
- Pass: The teacher name is retrieved and shown on screen.
- Fail: The error "Please enter valid teacher number." is shown and the user must correct the entry.

**Related Stories:** US-001, US-009

---

### BR-003: Franchise and school identifiers are validated separately

**Rule:** A franchise identifier may be entered alone or together with a school number. If a school number is entered, the system verifies the combination exists as a valid franchise school.

**Business Impact:**
- Pass: The class list is filtered to the specified franchise and school.
- Fail: "Please eneter a valid franchisee id." or "Please eneter a valid school number." is displayed (note: source contains a minor spelling error in these messages).

**Related Stories:** US-002

---

### BR-004: Course unit short name is validated against the course master

**Rule:** If a course unit short name is entered as a filter, it must match a known course unit in the system.

**Business Impact:**
- Pass: Results are filtered to classes for that course unit.
- Fail: "Please eneter a valid course unit" is displayed.

**Related Stories:** US-003

---

### BR-005: Teaching month must be a valid calendar month in YYYYMM format

**Rule:** If a teaching month filter is entered, the year and month combination must be a real calendar month (month value between 01 and 12).

**Business Impact:**
- Pass: Results are filtered to classes scheduled for that month.
- Fail: "Please eneter a valid month." is displayed.

**Related Stories:** US-004

---

### BR-006: Day-of-week code must exist in the day code reference table

**Rule:** If a day code is entered (e.g. M, T, W), the system validates it against the day code reference table (SZDAYC). The '?' prompt shows the first available code.

**Business Impact:**
- Pass: Results are filtered to classes on that day.
- Fail: "Please eneter a valid day code" is displayed.

**Related Stories:** US-005

---

### BR-007: Class status filter accepts Active, Inactive, or blank (all)

**Rule:** The class status filter can be set to Active (non-zero class size), Inactive (zero class size), or left blank to show all. The '?' prompt shows the first available status value from the class status reference table (SCLSTS).

**Business Impact:**
- Pass: The class list is filtered to the requested status category.
- Fail: "Please eneter a valid class status or blank." is displayed.

**Related Stories:** US-006

---

### BR-008: 'L' selection opens the class detail screen

**Rule:** Entering 'L' against a class record in the results list calls the class detail programme (SFC573) to display full class information for that franchise school and class.

**Business Impact:**
- Pass: Class detail is shown.
- Fail: No action if the selection field is any other value.

**Related Stories:** US-007

---

### BR-009: 'S' selection opens the class student enrolment screen

**Rule:** Entering 'S' against a class record calls the student list programme (SFC574) for that franchise school and class.

**Business Impact:**
- Pass: Students enrolled in the class are shown.
- Fail: No action if the selection field is any other value.

**Related Stories:** US-008

---

## 5. Process Flow

1. The user opens the Franchise Teacher Class Enquiry screen (green-screen title: 'Teacher Franchisee Class Enquiry').
2. The system defaults the franchise identifier to the first franchise with a royalty record and sets the class status to the default from the class status reference table.
3. The user enters or confirms the teacher number, and optionally sets filters for franchise/school, course unit, teaching month, day of week, or class status.
4. The system validates all filters. Any validation failure shows an error message and re-displays the search screen.
5. When filters are valid, the system loads a page of matching class records into the results subfile.
6. The user scrolls through the list using the Roll Up key. The list pages forward automatically.
7. The user enters 'L' (class detail) or 'S' (class students) against a row to drill down.
8. The user presses Cmd 01 to return to the calling menu.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| V-001 | Teacher Number | "Please enter valid teacher number." shown; list not loaded |
| V-002 | Franchise Identifier | "Please eneter a valid franchisee id." shown |
| V-003 | Franchise + School combination | "Please eneter a valid school number." shown |
| V-004 | Course Unit short name | "Please eneter a valid course unit" shown |
| V-005 | Teaching Month (YYYYMM) | "Please eneter a valid month." shown |
| V-006 | Day Code | "Please eneter a valid day code" shown |
| V-007 | Class Status Code | "Please eneter a valid class status or blank." shown |

---

## 7. Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| Access module | Valid system user | No programme-level authorisation check in SFC576CL |
| View class list | Menu-level access | Controlled by menu security |
| Drill-down to class detail (L) | Same session | Calls SFC573 |
| Drill-down to class students (S) | Same session | Calls SFC574 |

**Risk:** SFC576CL does not invoke SGM580 for authorisation. Access is controlled solely by menu security. Any user who can reach the menu option can run this enquiry.

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Teacher Number | Unique numeric identifier for the teacher | Must exist in teacher master |
| Teacher Name | Full name of the teacher | Retrieved from teacher master via SST508 |
| Franchise Identifier | Numeric code for the franchisee organisation | Must exist in franchise master |
| School Number | Numeric identifier for a franchise school location | Must exist as a franchise school under the given franchise |
| Course Unit Short Name | Short alphanumeric code for the course unit | Must exist in course unit master |
| Teaching Month | Year and month in YYYYMM format | Must be a valid calendar month |
| Day Code | Single-character code for day of week | Must exist in day code reference table (SZDAYC) |
| Class Status | A = Active (has students), I = Inactive (no students), blank = All | Must be blank or a valid status code |
| Class Start Date | Date the class commenced, displayed as DD/MM/YYYY | Display only |
| Class Size | Number of students currently enrolled in the class | Display only |
| Start Time | Scheduled start time of the class | Display only |
| End Time | Scheduled end time of the class | Display only |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid teacher number. | Teacher number not found in teacher master |
| Please eneter a valid course unit | Course unit short name not found in course unit master (note: typo in source) |
| Please eneter a valid day code | Day code not found in day code reference table (note: typo in source) |
| Please eneter a valid class status or blank. | Class status code not found in class status reference table (note: typo in source) |
| Please enter franchisee id. | Franchise identifier is zero/blank |
| Please eneter a valid franchisee id. | Franchise identifier not found in franchise master (note: typo in source) |
| Please eneter a valid school number. | School number not found under the specified franchise (note: typo in source) |
| Please eneter a valid month. | Teaching month is not a valid calendar month (note: typo in source) |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher number search popup | Available (SCSRC) |
| SGM551 | Course unit short name search popup | Available (SCSRC) |
| SFC563 | Franchise school search popup | Available (SCSRC) |
| SST508 | Retrieves formatted teacher name from teacher master | Available (SCSRC) |
| SFC573 | Class detail display (called with 'L' selection) | Available (SCSRC) |
| SFC574 | Class student list display (called with 'S' selection) | Available (SCSRC) |
| TBLF03 | Retrieves first value from a reference table (for '?' prompt) | Available (CTLSRC) |
| TBLF04 | Validates a value against a reference table | Available (CTLSRC) |
| DATE10 | Returns current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD and vice versa) | Available (CTLSRC) |
| Franchise Class Schedule file | Contains the class schedule records for franchise teachers | Confirmed from source (SFCCLJL1 logical file) |
| Franchise Class file | Contains class definition records | Confirmed from source (SFCCLS) |
| Teacher Master file | Contains teacher profile records | Confirmed from source (STCMST) |
| Franchise Master file | Contains franchisee organisation records | Confirmed from source (SFCMST) |
| Franchise School file | Contains franchise school location records | Confirmed from source (SFCSTR) |
| Course Unit master | Contains course unit definitions | Confirmed from source (SGMCCUL1) |
| Day Code reference table | Stores day-of-week codes (SZDAYC) | Confirmed from source (TBLFLDL1) |
| Menu Control file | Provides system date and centre code for display | Confirmed from source (MENUCTL) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No authorisation check | SFC576CL does not call SGM580. Any menu user can access this enquiry without a minimum access level check. | US-001 |
| Typos in error messages | Eight error messages contain the word "eneter" (typo for "enter"). These are verbatim from the source code and will appear on screen as-is. | US-001 to US-008 |
| Franchise ID required | The enquiry requires a franchisee identifier. If the system has no franchise master records with a royalty flag, the default franchise ID will be zero and the first search will return no results. | US-001 |
| Read-only module | No data is created, updated, or deleted by this enquiry. Data integrity risk is low. | All |

---

## 12. Considerations for Modernisation

1. The authorisation check should be added to SFC576CL (calling SGM580 as other STC modules do) to enforce minimum access level control.
2. The eight error messages containing "eneter" (typo) should be corrected to "enter" in a future source fix.
3. The '?' lookup for day code and class status could be replaced with a dropdown or value list in a modern web interface.
4. The subfile page-forward (Roll Up) pattern could be replaced with server-side pagination in a REST-based enquiry.
5. The franchise/school filter combination could be presented as a hierarchical selection in a modern UI to reduce validation errors.

---

*End of SFC576-Business-Rules-Wiki.md*
