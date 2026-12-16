# Complete Functional Specification: Course Code Enquiry

**Module:** SGM507 - Course Code Enquiry
**Program:** SGM507 / SGM507CL
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Author (original):** Yuey Low, November 1987
**Last Modified:** 21 January 2013 (TAYLH - rename course code and number; active-only filter)
**Specification Date:** December 2026

---

## 1. Module Identity

| Field | Value |
|---|---|
| Module Name | Course Code Enquiry |
| Primary Program | SGM507 |
| Controller CLP | SGM507CL |
| Display File | SGM507FM |
| Screen Title | "Search For Course Short Name" |
| Called From | Other programmes requiring a Course Code selection |
| AS400 Source Library | BIBASSRC |
| Source File | SCSRC |

---

## 2. Business Purpose

The Course Code Enquiry is a pop-up search screen that allows users to locate and select a Course record by browsing or searching by Course Short Name (Course Code). It is a utility called from other programmes; it returns the selected Course Short Name and Course Number to the caller. The screen is read-only.

---

## 3. Scope and Boundaries

**In scope:**
- Display a scrollable list of active Course records
- Allow positional search by Course Code
- Return selected Course Short Name and Number to the calling programme
- Display Base Classification short name for each course

**Out of scope:**
- Creating, updating, or deleting Course records
- Authentication or access level checking (no SGM580 call)
- Multi-school filtering

---

## 4. Programme Flow

### 4.1 Startup

1. CLP (SGM507CL) initialises two output parameters: Course Short Name (8 chars) and Course Number (6 digits), then calls SGM507 passing those parameters.
2. SGM507 reads the MENUCTL system control record for the company name.
3. The current system date (with century) is retrieved via DATE10.
4. If the caller passed in a Course Code (INCDE), the system chains to that code in SGMCCTL1 to populate the Course Description and Course Number header fields.
5. NEWOPT subroutine positions SGMCCTL1 at the entered Course Code and loads the first page of the subfile.

### 4.2 Main Loop

6. The bottom-of-screen command bar is written, then the control record is displayed.
7. **Cmd 01** - exits the programme; output parameters retain whatever was set (or remain blank/zero if no selection was made).
8. **CHANGE indicator (02)** - a new Course Code was entered; NEWOPT re-positions and reloads the subfile.
9. **Roll Up (03)** - loads the next page of records into the subfile.
10. If the subfile is empty, the loop restarts.
11. **Selection processing** - the subfile is read; any row marked with X returns that row's Course Short Name and Course Number to the caller, and the programme ends.

### 4.3 Active-Only Filter (January 2013)

- During subfile loading, any Course record whose status is not Active (A) is skipped automatically; inactive courses are never shown in the results list.

### 4.4 Base Classification Cross-Reference

- For each active course in the results, SGMBSE is chained using the course's Base number and zeroed-out Sub-Base, Category, Sub-Category values, to retrieve the Base Short Name. This name is shown in the results list.

---

## 5. Screen Layout

### 5.1 SCRN1 - Search Control Screen (Subfile Control)

- **Line 1**: Programme ID (SGM507), Company Name, Date
- **Line 2**: "Search For Course Short Name", Time
- **Line 4**: "Start at Course Code......" - input field (8-char Course Code); Course Number and Description displayed to the right (read-only)
- **Lines 6-7**: Column headings
- **Lines 8+**: Subfile rows (up to 14 per page)
- **Line 24**: Command bar

### 5.2 SCRN2 - Subfile Row

Each row displays:
- Selection field (enter X)
- Course Short Name (Course Code)
- Course Number
- Base Number
- Sub-Base, Category, Sub-Category numbers
- Base Short Name
- Course Type
- Fee Term
- Maximum Level
- Course Party Type
- MOE flag
- Royalty code

### 5.3 SCRN3 - Command Bar

- Cmd 01 = End
- Select with an X
- Roll Keys to Page

---

## 6. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INCDEX | Character | 8 | Starting Course Code for search positioning |
| CNUM | Numeric | 6,0 | (Output) returned Course Number |

---

## 7. Output Parameters

| Parameter | Description | Returned Value |
|---|---|---|
| INCDEX | Selected Course Short Name | 8-char code of selected course |
| CNUM | Selected Course Number | Numeric course identifier |

If the user exits without selecting, INCDEX is returned as blank and CNUM as zero.

---

## 8. File Usage

| File | Type | Usage | Description |
|---|---|---|---|
| MENUCTL | Physical | Read-once | System control record (company name) |
| SGMCCTL1 | Logical | Keyed read | Course Master indexed by Course Code (SGCSNM) |
| SGMBSE | Physical | Keyed read | Base Classification (cross-ref for Base Short Name) |
| SGM507FM | Display | Workstn | Screen definitions |

---

## 9. Called Sub-Programs

| Program | Purpose |
|---|---|
| DATE10 | Returns current system date with century in YYYYMMDD format |

---

## 10. Key Business Rules

| Rule | Description |
|---|---|
| BR-001 | Only courses with status Active (A) are displayed |
| BR-002 | The list is positioned by Course Code (short name) entered in the search field |
| BR-003 | If the caller supplies a Course Code on entry, the matching Course Description and Number are pre-populated in the header |
| BR-004 | The Base Short Name is looked up for each course row to aid identification |
| BR-005 | Only one selection per session; selecting X immediately returns and exits |
| BR-006 | Cmd 01 exits without returning a selection; output fields are blank/zero |

---

## 11. Modification History

| Date | Author | Description |
|---|---|---|
| November 1987 | Yuey Low | Programme created |
| 30 March 2000 | Tee Chong Hong (TEECH) | Upgraded to Course Master file |
| 21 January 2013 | TAYLH | Renamed course code and course number fields |
| 22 January 2013 | TAYLH | Added active-only filter (skip inactive courses during subfile load) |

---

## 12. Error Handling

No explicit error messages are defined. Invalid selections are silently ignored. If the SGMBSE cross-reference is not found, the Base Short Name is displayed as blank.

---

## 13. Security and Access

No authentication call (SGM580) is present in either the CLP or the RPG. Access is controlled entirely by the calling programme.

---

## 14. Performance Notes

The subfile page size is 14 records. Sequential reads of SGMCCTL1 (a logical file keyed by Course Code) are used to populate pages efficiently.

---

## 15. Dependencies

| Dependency | Type | Notes |
|---|---|---|
| SGMCCTL1 | Logical file | Keyed by Course Short Name (SGCSNM) |
| SGMBSE | Physical file | Keyed by Base/Sub-Base/Category/Sub-Category numbers |
| DATE10 | Utility program | Available in BIBASSRC/CTLSRC |
| MENUCTL | Physical file | System control record |

---

## 16. Assumptions and Limitations

- The programme is a utility search/selection screen; it has no maintenance capability.
- The active-only filter introduced in January 2013 means historical or inactive courses cannot be found through this screen.
- Only one course can be selected per invocation.

---

*Specification generated from source analysis of SGM507, SGM507CL, SGM507FM (OPM RPG, IBM i).*
