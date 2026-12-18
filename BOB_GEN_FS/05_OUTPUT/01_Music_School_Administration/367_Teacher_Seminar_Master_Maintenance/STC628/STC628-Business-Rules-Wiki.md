# Business Rules Wiki — Teacher Seminar Master Maintenance (STC628)

**Module:** Teacher Seminar Master Maintenance  
**Program Group:** STC628CL → STC628  
**Menu Reference:** S No 367 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) users to create and maintain seminar master records. A seminar master record defines a seminar event that can subsequently be used in teacher seminar assignments. Users create a new seminar by generating a new seminar number, then fill in the seminar description, requestor, speaker, location, associated course, and start/end dates. The seminar is saved in "Work" (pending) status until it is accepted. The module also supports searching for an existing seminar number and cancelling a seminar (deleting the work record).

| Program | Type | Purpose |
|---------|------|---------|
| STC628CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC628 |
| STC628 | RPG Maintenance | Seminar master create, update, and delete with validation |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 367 | STC628CL |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules Covered |
|-------|-------|----------|------------------------|
| US-001 | Access Control for EDU Users | P0 | BR-001 |
| US-002 | Generate a New Seminar Number | P0 | BR-002 |
| US-003 | Enter Seminar Details | P0 | BR-003, BR-004, BR-005, BR-006, BR-007, BR-008 |
| US-004 | Search for an Existing Seminar | P1 | BR-009 |
| US-005 | Accept (Save) the Seminar Record | P0 | BR-010 |
| US-006 | Cancel / Delete a Work-Status Seminar | P1 | BR-011 |

---

## 4. Business Rules

### BR-001 — EDU User Authority Required
The module requires the user to be a valid Education (EDU) group user at minimum level C. This is verified by GETUSR at entry. If the authority check fails (ABORT = 'NO'), the module exits without displaying any screen.

**Pass:** Seminar maintenance screen is displayed.  
**Fail:** Module exits silently.

---

### BR-002 — New Seminar Number Is System-Generated
Pressing Cmd 09 generates a new seminar number via the STC629 utility. The new number is assigned and the seminar record is created in "Work" (W) status with the current date and the creating user's EDU user number. The user is then taken to the detail entry screen (STC628-2) to fill in the seminar attributes.

**Pass:** New seminar number assigned; detail screen shown.  
**Fail:** N/A — utility handles numbering.

---

### BR-003 — Seminar Description Is Mandatory
The seminar description field cannot be blank. If the user presses Cmd 07 (Accept) with a blank description, the error *"The seminar description cannot be blank."* is shown and the record is not saved.

**Pass:** Description populated; validation continues.  
**Fail:** Error shown; record not saved.

---

### BR-004 — Requestor Must Be a Valid Teacher
The seminar requestor must be a valid teacher number found in the Teacher Master. If zero, the error *"The requestor cannot be zero."* is shown. If not found in the Teacher Master, the error *"The requestor cannot be found in Teacher Master"* is shown.

**Pass:** Requestor's name is resolved and displayed.  
**Fail:** Error shown; record not saved.

---

### BR-005 — Speaker Must Be a Valid Teacher
The seminar speaker must be a valid teacher number. If the speaker number is not found in the Teacher Master, the error *"The speaker cannot be found in Teacher Master"* is shown.

**Pass:** Speaker's name is resolved and displayed.  
**Fail:** Error shown; record not saved.

---

### BR-006 — Seminar Location Must Be Valid
The seminar location code must not be zero and must exist in the store/location reference table. If zero: *"The location cannot be zero !"*. If not found: *"The location cannot be found !"*

**Pass:** Location name resolved and displayed.  
**Fail:** Error shown; record not saved.

---

### BR-007 — Seminar Course Must Be Valid
The associated course number must not be zero and must exist in the course code table. If zero: *"The course cannot be zero !"*. If not found: *"The course cannot be found !"*

**Pass:** Course name resolved and displayed.  
**Fail:** Error shown; record not saved.

---

### BR-008 — Seminar Start and End Dates Must Be Valid
Both start and end dates must be entered, must be valid calendar dates, and the start date must be earlier than the end date. Invalid start date: *"Invalid Start Date !"*. Invalid end date: *"Invalid End Date !"*. Start date not earlier than end date: *"Start Date must be less than End Date !"*

**Pass:** Dates stored; seminar saved.  
**Fail:** Error shown; record not saved.

---

### BR-009 — Existing Seminar Number Search (Cmd 03)
Pressing Cmd 03 on the entry screen launches the seminar search helper (STC630). The returned seminar number is loaded and its details displayed for review or editing. The seminar must be in "Work" status to be editable.

**Pass:** Seminar details loaded for the searched number.  
**Fail:** Error *"The requested record is not available."* if the number is not found.

---

### BR-010 — Only Work-Status Seminars Can Be Edited
The seminar can only be edited if it is in "Work" (W) status. If the seminar found is not in Work status, the error *"The seminar is not in 'WORK' status"* is shown and the detail screen is not opened.

**Pass:** Detail screen shown for Work-status seminar.  
**Fail:** Error shown; seminar not opened for edit.

---

### BR-011 — Return from Detail Screen Deletes the Work Record (New Only)
If Cmd 01 (Return) is pressed from the detail screen on a **newly created** seminar (before it has been accepted via Cmd 07), the work-status record is deleted and the seminar number is released. For existing seminars being edited, Cmd 01 returns without saving changes.

**Pass:** Unsaved new seminar is cleaned up; the system returns to the entry screen.  
**Fail:** N/A — handled by program logic.

---

## 5. Process Flow

1. User accesses Teacher Seminar Master Maintenance from the menu.
2. GETUSR verifies the user is a valid EDU user at level C or above.
3. The entry screen (STC628-1 — "Teacher Seminar Master") is displayed.
4. **New Seminar:**
   - User presses Cmd 09 to generate a new seminar number.
   - System assigns the number and creates a Work-status record.
   - Detail screen (STC628-2) opens for data entry.
5. **Existing Seminar:**
   - User enters a known seminar number, or presses Cmd 03 to search.
   - System loads the seminar and verifies it is in Work status.
   - Detail screen opens with existing data.
6. User fills in / edits: Description, Requestor, Speaker, Location, Course, Start Date, End Date.
   - Cmd 03 = Store/Location search, Cmd 04 = Requestor search, Cmd 05 = Speaker search, Cmd 06 = Course search.
7. User presses Cmd 07 (Accept) to save.
8. System validates all fields; if any fail, error is shown and the user corrects.
9. On successful validation, the seminar record is saved.
10. User presses Cmd 01 to exit.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if It Fails |
|------|--------------------|--------------------------|
| Authority check | EDU user level C | Module exits |
| Seminar number must not be zero | Seminar Number (entry screen) | Error shown |
| Seminar record must exist | Seminar Number (entry screen) | Error shown |
| Seminar must be in Work status | Seminar Status | Error shown; detail screen not opened |
| Description must not be blank | Description | Error shown |
| Requestor must not be zero | Requestor | Error shown |
| Requestor must be in Teacher Master | Requestor | Error shown |
| Speaker must be in Teacher Master | Speaker (if entered) | Error shown |
| Location must not be zero | Location | Error shown |
| Location must be in reference table | Location | Error shown |
| Course must not be zero | Course | Error shown |
| Course must be in course table | Course | Error shown |
| Start date must be valid | Start Date | Error shown |
| End date must be valid | End Date | Error shown |
| Start date must be before end date | Start/End Date | Error shown |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | GETUSR — EDU group, minimum level C | Enforced by STC628CL |
| Create seminar record | EDU level C | Only accessible via GETUSR-validated entry |
| Edit existing seminar | EDU level C + seminar must be Work status | Work-status check enforced in program |
| Delete (cancel) seminar | EDU level C + newly created Work-status record | Delete only via Cmd 01 on new record |

---

## 8. Data Entities

| Field | Description | Rule |
|-------|-------------|------|
| Seminar Number | System-generated unique identifier for the seminar | Generated by STC629 on Cmd 09 |
| Seminar Description | Free-text name/title of the seminar | Mandatory; cannot be blank |
| Seminar Status | Work (W) = pending/in-progress | Only Work-status records can be edited |
| Requestor | Teacher number of the person requesting the seminar | Must be a valid teacher in master; mandatory |
| Requestor Name | Resolved full name from Teacher Master | Display-only |
| Speaker | Teacher number of the seminar speaker | Must be a valid teacher in master if entered |
| Speaker Name | Resolved full name from Teacher Master | Display-only |
| Location | Location/store code for the seminar venue | Must be valid; mandatory |
| Location Name | Resolved location name from reference table | Display-only |
| Course | Course number associated with the seminar | Must be valid; mandatory |
| Course Name | Resolved course description | Display-only |
| Seminar Start Date | Date the seminar begins | Must be a valid date; must be before end date |
| Seminar End Date | Date the seminar ends | Must be a valid date; must be after start date |
| Created By (User ID) | EDU user number of the creating user | Recorded at creation |
| Created Date | Date the record was created | Recorded at creation |
| Updated By (User ID) | EDU user number of the last updating user | Recorded on each save |
| Updated Date | Date of last update | Recorded on each save |

---

## 9. Error Messages

| Message | When Shown |
|---------|-----------|
| The Seminar number can not be zero. | Seminar number field is zero on the entry screen |
| The requested record is not available. | Seminar number entered does not exist |
| This is a new record. Use CMD-1 to bypass record Add. | Seminar number does not exist and a new record is about to be created |
| The seminar is not in 'WORK' status | Seminar found is not in Work status; cannot be edited |
| The requestor cannot be zero. | Requestor field is zero |
| The requestor cannot be found in Teacher Master | Requestor number not found in Teacher Master |
| The seminar description cannot be blank. | Description field is blank on accept |
| The speaker cannot be found in Teacher Master | Speaker number not found in Teacher Master |
| The location cannot be zero ! | Location field is zero |
| The location cannot be found ! | Location code not found in location reference table |
| The course cannot be zero ! | Course field is zero |
| The course cannot be found ! | Course number not found in course table |
| Invalid Start Date ! | Start date entered is not a valid calendar date |
| Invalid End Date ! | End date entered is not a valid calendar date |
| Start Date must be less than End Date ! | Start date is equal to or later than end date |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|-----------------|---------|--------------|
| GETUSR | Authority check — EDU group, minimum level C | Called by STC628CL at entry |
| STC629 | Seminar number generator — assigns next available number | Called on Cmd 09 (new seminar) |
| STC630 | Seminar search helper — search by seminar number or name | Called on Cmd 03 |
| STC501 | YMS Teacher search helper — used for Requestor and Speaker lookup | Called on Cmd 04 and Cmd 05 |
| TBL009 | Store/Location search helper | Called on Cmd 03 within detail screen |
| SGM507 | Course search helper | Called on Cmd 06 within detail screen |
| DATCHG | Date format conversion utility | Standard utility |
| DAT505 | Date century extraction utility | Standard utility |
| IDATE | Date validity check utility | Standard utility |
| SST508 | Name assembly utility | Standard utility |
| Seminar Master (STCSEM) | Primary data file; holds all seminar records | Core data file (update-capable) |
| Teacher Master (STCMST) | Validates requestor and speaker teacher numbers | Core reference file |
| Store/Location Reference (TBLSTR) | Validates location codes and provides names | Reference file |
| Course Code Table (SGMCCT) | Validates course numbers and provides descriptions | Reference file |
| Education User Master (EDUUSR) | Provides EDU user number for the current user | Reference file |
| Menu Control | Provides school/centre code and screen heading | Standard file |
| Menu User Profile (MENUPRF) | Looks up current user's profile | Standard file |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| Work-status dependency | Seminars are only editable in "Work" status. If a seminar progresses beyond Work status, no further changes can be made through this screen. Business should confirm what moves a seminar out of Work status. | US-002, US-003, US-005 |
| Delete only during creation | The delete path (Cmd 01 from detail on new record) is only available for newly created Work-status records. There is no explicit delete option for existing seminars in this module. | US-006 |
| Speaker field validation | The speaker is validated against Teacher Master but the program does not enforce a mandatory speaker — only requestor is explicitly mandatory. If a speaker number of zero is accepted, it may cause issues in downstream modules. | US-003 |
| Seminar status lifecycle | The module creates seminars in "Work" status but business should document what transitions move a seminar to other statuses (e.g. Active, Closed). | US-002 |

---

## 12. Considerations for Modernisation

1. Document and implement a clear seminar lifecycle (Work → Active → Closed).
2. Add validation to enforce that the speaker field is mandatory if applicable.
3. Allow editing of accepted seminars with appropriate audit controls.
4. Provide a list/browse view of all existing seminars for navigation without needing to know the number.
5. Surface seminar creation within a broader teacher development management interface.
6. Add conflict checking to prevent overlapping seminars for the same location or speaker.

---

*End of Business Rules Wiki — STC628 Teacher Seminar Master Maintenance*
