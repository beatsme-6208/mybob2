# Business Rules Wiki — Teacher Qualification Enquiry (STC582)

**Module:** Teacher Qualification Enquiry  
**Program Group:** STC582CL → STC582  
**Menu Reference:** S No 359 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Qualifications  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised users to view the examination qualifications recorded against a teacher. Users enter a teacher number and teacher type, and the system displays a list of all qualifications — showing the examining body, grade level, qualification type, description, and the date the qualification was obtained. Selecting a qualification from the list opens a full detail view that also shows audit information (who created and last updated the record).

| Program | Type | Purpose |
|---------|------|---------|
| STC582CL | CL Controller | Entry point; launches the RPG enquiry program |
| STC582 | RPG Enquiry | Displays subfile list and detail view of teacher qualifications |

---

## 2. How to Access

This module is accessed from the Teacher Reports & Enquiries menu.

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 359 | STC582CL |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules Covered |
|-------|-------|----------|------------------------|
| US-001 | Enter Teacher to View Qualifications | P0 | BR-001, BR-002, BR-003 |
| US-002 | Browse Qualification List | P0 | BR-004 |
| US-003 | View Qualification Detail | P1 | BR-005, BR-006 |
| US-004 | Search for YMS Teacher | P1 | BR-007 |
| US-005 | Search for Non-YMS Teacher | P1 | BR-008 |
| US-006 | Look Up Teacher Type | P2 | BR-009 |

---

## 4. Business Rules

### BR-001 — Teacher Number Is Required
A teacher number must be provided to load the qualification list. If the number entered does not match any teacher record, the system displays the message *"Please enter valid teacher number."* and returns to the entry screen.

**Pass:** Qualification list loads for the teacher.  
**Fail:** Error shown; list does not load.

---

### BR-002 — Teacher Type Must Be Entered
The Teacher Type field must not be left blank. If blank, the system displays *"Teacher type must be entered."*

**Pass:** Processing continues to load qualifications.  
**Fail:** Error shown; screen remains for correction.

---

### BR-003 — Teacher Type Must Be Valid
The teacher type entered must be a recognised code from the Teacher Type reference table (code set STCTTY). If the entered code is not found, the system displays *"Teacher type is not valid."*

**Pass:** Description of the type is shown; processing continues.  
**Fail:** Error shown; screen remains for correction.

---

### BR-004 — Qualifications Listed by Teacher and Type
All qualifications for the given teacher number and teacher type are listed in the subfile. Each row shows the examining board/institution code, grade/level number, qualification type code, description, and date obtained.

**Pass:** All matching qualification records are shown.  
**Fail:** Empty subfile if no qualifications exist on record.

---

### BR-005 — Detail View Shows Full Qualification Information
Selecting a qualification row (entering X) opens a detail screen showing: teacher number and name, teacher type, examining board/institution (with its full name resolved from the exam board table), grade/level, qualification type, description, and date obtained.

**Pass:** Full qualification detail is displayed.  
**Fail:** N/A (read-only display; no edit actions).

---

### BR-006 — Detail View Shows Audit Trail
The detail screen also shows the user ID, name, and timestamp of the person who created the qualification record, and the user ID and timestamp of the person who last updated it.

**Pass:** Created-by and last-updated-by information is visible.  
**Fail:** If the user record cannot be found, the name field is left blank.

---

### BR-007 — YMS Teacher Search (Cmd 02)
Pressing Cmd 02 on the entry screen launches the YMS teacher search helper (STC501). The returned teacher number is populated into the Teacher Number field with Teacher Type defaulted to YMS (type 1).

**Pass:** Teacher number and name are auto-filled.  
**Fail:** If the user cancels the search, the previous value is retained.

---

### BR-008 — Non-YMS Teacher Search (Cmd 03)
Pressing Cmd 03 launches the Non-YMS teacher search helper (STC621). The returned teacher number is populated with Teacher Type defaulted to Non-YMS (type 0).

**Pass:** Non-YMS teacher number and name are auto-filled.  
**Fail:** If the user cancels the search, the previous value is retained.

---

### BR-009 — Teacher Type Lookup via "?" Entry
Entering a question mark (?) in the Teacher Type field triggers a lookup of the Teacher Type table (TBLF03/STCTTY). The user selects a valid type from the helper.

**Pass:** Selected type code is populated into the Teacher Type field.  
**Fail:** If no selection is made, the previous value is retained.

---

## 5. Process Flow

1. User accesses the Teacher Qualification Enquiry from the menu.
2. The enquiry screen (STC582-1 — "Teacher Qualification Enquiry") is displayed.
3. User enters a Teacher Number and Teacher Type (or uses Cmd 02/Cmd 03 to search).
4. The system validates the teacher number and type against the master records.
5. If valid, all qualifications for that teacher are loaded into the list (subfile).
6. User scrolls through the list using Roll keys.
7. User enters **X** beside a qualification to view its full detail.
8. The detail screen (STC582-2 — "Teacher Qualification Enquiry") is displayed with all fields including audit information.
9. From the detail screen, Cmd 02 may be used to look up the exam board/institution.
10. User presses Cmd 01 to return to the list.
11. User presses Cmd 01 on the list screen to exit the module.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if It Fails |
|------|--------------------|--------------------------|
| Teacher number must be found | Teacher Number | "Please enter valid teacher number." shown; list not loaded |
| Teacher type must not be blank | Teacher Type | "Teacher type must be entered." shown |
| Teacher type must be a valid code | Teacher Type | "Teacher type is not valid." shown |
| Qualification selection must use 'X' | Selection field | Non-X values are cleared; row not processed |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | Menu access | No dedicated program-level authority check in this module |
| View qualifications | Read-only | No add, change, or delete operations available |
| View audit information | Read-only | Created-by and updated-by fields are display-only |

> **Note:** This module has no programmatic authority check (no call to SGM580 or equivalent). Access is controlled entirely by menu authority. Administrators should ensure the Teacher Reports & Enquiries menu is restricted to appropriate staff.

---

## 8. Data Entities

| Field | Description | Rule |
|-------|-------------|------|
| Teacher Number | Unique identifier for the teacher | Must exist in YMS or Non-YMS teacher master |
| Teacher Type | Indicates YMS or Non-YMS category | Must be a valid code from the Teacher Type table |
| Teacher Name | Full name of the teacher | Resolved from master record; display-only |
| Examining Board / Institution | Code of the awarding body | Display-only; full name resolved from exam board table |
| Grade / Level Number | Numeric grade or level for the qualification | Display-only |
| Qualification Type | Category code for the qualification | Display-only |
| Description | Full description of the qualification | Display-only |
| Obtained Date | Date the teacher obtained the qualification | Displayed in DD/MM/YYYY format |
| Created By (User ID) | User who created this qualification record | Audit field; display-only |
| Created By (Name) | Name of the creating user | Resolved from user master |
| Created Date / Time | Timestamp of creation | Display-only |
| Updated By (User ID) | User who last updated the record | Audit field; display-only |
| Updated By (Name) | Name of the updating user | Resolved from user master |
| Updated Date / Time | Timestamp of last update | Display-only |

---

## 9. Error Messages

| Message | When Shown |
|---------|-----------|
| Please enter valid teacher number. | Teacher number entered does not match any teacher master record |
| Teacher type must be entered. | Teacher Type field is left blank |
| Teacher type is not valid. | Teacher type code is not found in the Teacher Type reference table |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|-----------------|---------|--------------|
| STC501 | YMS Teacher Search helper (Cmd 02) | Called on demand |
| STC621 | Non-YMS Teacher Search helper (Cmd 03) | Called on demand |
| SGM512 | Exam Board/Institution Search helper (from detail screen Cmd 02) | Called on demand |
| TBLF03 | Table lookup — returns single value from code table | Standard utility |
| TBLF04 | Table lookup — returns description for a code value | Standard utility |
| ARR004 | Name formatting utility — assembles first/last/other name into display name | Standard utility |
| DAT507 | Date format conversion utility (YMD ↔ DMY) | Standard utility |
| DATE10 | Returns current system date with century | Standard utility |
| Teacher Master (YMS) | Validates YMS teacher number and retrieves name | Core reference file |
| Teacher Master (Non-YMS / External) | Validates non-YMS teacher number and retrieves name | Core reference file |
| Qualification Records | Source of all qualification entries for a teacher | Core data file |
| Exam Board / Institution Table | Resolves exam board code to full description | Reference file |
| User Master | Resolves user IDs to display names (audit fields) | Core reference file |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| No authorisation check | The module does not enforce a program-level authority check. Any user who can reach the menu can view all teacher qualifications, including audit history. Business should review whether this is acceptable or whether menu security alone is sufficient. | US-001 to US-006 |
| Read-only module | Qualifications cannot be added, edited, or deleted through this enquiry. Changes must be made through the Teacher Qualification Maintenance module. | All |
| Non-YMS teacher scope | The module supports both YMS and Non-YMS (external) teachers. Business should confirm that Non-YMS teacher qualification records are maintained and up to date. | US-005 |
| Exam board name resolution | If an exam board code exists in a qualification record but is not found in the exam board table, the institution name field will be blank on the detail screen. | US-003 |
| Audit user name resolution | If a user ID in the created-by or updated-by fields has been removed from the user master, the name will be blank. | US-003 |

---

## 12. Considerations for Modernisation

1. Add a program-level authorisation check to ensure only HR/teacher-admin roles can view qualification details.
2. Provide a printer-friendly export of a teacher's full qualification list.
3. Surface the qualification list within a broader teacher profile view rather than as a standalone enquiry.
4. Add filtering by qualification type or examining board to assist HR in finding teachers with specific credentials.
5. Validate exam board codes against an up-to-date, centrally maintained institution reference.
6. Surface this data in a web or mobile portal accessible to teachers to review their own qualifications on record.

---

*End of Business Rules Wiki — STC582 Teacher Qualification Enquiry*
