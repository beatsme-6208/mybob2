# Business Rules Wiki — Teacher Letter Of Appointment Enquiry (STC654)

**Module:** Teacher Letter Of Appointment Enquiry  
**Program Group:** STC654CL → STC654  
**Menu Reference:** S No 360 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Letter of Appointment  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised users to search for and view the Letter of Appointment (LA) records held against teachers. Each Letter of Appointment defines the terms under which a teacher is engaged, including the effective and end dates, the LA signed date, and the number of contracted peak and non-peak teaching hours. The module runs in read-only enquiry mode from the menu. Users can search by starting teacher number or use a name-based teacher search helper. Selecting a record opens a full detail view that includes teacher join date, quit date, all LA dates, contracted hours, and a full audit trail.

| Program | Type | Purpose |
|---------|------|---------|
| STC654CL | CL Controller | Entry point; launches STC654 in enquiry mode (flag = 'I') |
| STC654 | RPG Enquiry | Displays subfile list and detail view of Letter of Appointment records |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 360 | STC654CL |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules Covered |
|-------|-------|----------|------------------------|
| US-001 | Search for Letter of Appointment Records | P0 | BR-001, BR-002 |
| US-002 | Browse the Appointment List | P0 | BR-003 |
| US-003 | View Full Appointment Detail | P1 | BR-004, BR-005 |
| US-004 | Search for a Teacher by Name | P1 | BR-006 |

---

## 4. Business Rules

### BR-001 — Start Teacher Number Filters the List
If a teacher number is entered in the "Start at Teacher Number" field, the list begins at that teacher and shows all subsequent LA records in teacher number order. If left at zero, all Letter of Appointment records are listed from the beginning.

**Pass:** List loads from the specified starting point.  
**Fail:** No records shown if no LA records exist at or after the starting teacher number.

---

### BR-002 — Enquiry Mode Is Read-Only
When accessed from the menu (via STC654CL), the program runs in enquiry mode. The "X" selection (which in maintenance mode would return a record to a calling program) is not available. The only valid selection is "I" to view the full detail of a chosen record.

**Pass:** Detail view opens on "I" selection.  
**Fail:** "X" selection has no effect in enquiry mode.

---

### BR-003 — Each Row Shows Key LA Summary Information
The subfile list shows, per teacher: teacher number, teacher name (from master), LA effective date, LA end date, contracted peak hours, contracted non-peak hours, and total hours (peak + non-peak combined).

**Pass:** All columns populated for each LA record.  
**Fail:** Teacher name blank if teacher not found in master.

---

### BR-004 — Detail View Shows Full Appointment Information
Selecting "I" on a row opens the full LA detail screen showing: teacher number, teacher name, teacher join date, teacher quit date, LA effective date, LA end date, LA signed date, peak hours, and non-peak hours.

**Pass:** All fields displayed correctly.  
**Fail:** N/A — read-only display.

---

### BR-005 — Detail View Includes Audit Trail
The detail screen also shows the user ID, name, and timestamp of the person who created the LA record, and the user ID and name/timestamp of the person who last updated it.

**Pass:** Created-by and updated-by information displayed.  
**Fail:** Name blank if user ID not found in user master.

---

### BR-006 — Teacher Name Search (Cmd 02)
Pressing Cmd 02 on the list screen launches the YMS teacher search helper (STC501). The returned teacher number is used to reload the list starting from that teacher.

**Pass:** List reloads from the selected teacher's records.  
**Fail:** If user cancels the search, the list remains as-is.

---

## 5. Process Flow

1. User accesses Teacher Letter of Appointment Enquiry from the menu.
2. The enquiry screen (STC654 — "Search for Teacher Letter Of Appointment") is displayed.
3. User optionally enters a starting teacher number to position the list.
4. The system loads all LA records from that starting point into the subfile.
5. User scrolls through the list using Roll keys.
6. User may press Cmd 02 to search for a teacher by name (STC501).
7. User enters **I** beside a record to view its full detail.
8. The detail screen (STC654-2 — "Teacher Letter Of Appointment Details") is displayed.
9. User presses Cmd 01 to return to the list.
10. User presses Cmd 01 on the list to exit.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if It Fails |
|------|--------------------|--------------------------|
| Teacher number must exist in master (for name) | Teacher Number (subfile/detail) | Name field left blank |
| Selection must be "I" in enquiry mode | Sel column | Non-I values cleared; no action taken |
| Teacher must have LA record for detail view | Record key lookup | N/A — selection only available from existing list rows |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | Menu access | No program-level authority check in STC654CL or STC654 |
| View LA list | Read-only | No write operations available |
| View LA detail | Read-only | Includes audit trail |

> **Note:** This module has no programmatic authority check. Access is controlled by menu authority alone. Business should confirm whether this is sufficient given that Letter of Appointment records contain contractual and financial terms.

---

## 8. Data Entities

| Field | Description | Rule |
|-------|-------------|------|
| Teacher Number | Unique identifier for the teacher | Used to position and filter the list |
| Teacher Name | Full name from master | Assembled from first/last/other name fields |
| LA Effective Date | Start date of the Letter of Appointment | Displayed as DD/MM/YYYY |
| LA End Date | End date of the Letter of Appointment | Displayed as DD/MM/YYYY |
| LA Signed Date | Date the LA document was signed | Displayed in detail view only |
| Peak Hours | Contracted teaching hours during peak periods | Displayed with 2 decimal places |
| Non-Peak Hours | Contracted teaching hours during non-peak periods | Displayed with 2 decimal places |
| Total Hours | Sum of peak and non-peak hours | Calculated and shown in list; not stored separately |
| Teacher Joined Date | Date the teacher joined | Displayed in detail view only |
| Teacher Quit Date | Date the teacher left (if applicable) | Displayed in detail view only |
| Created By (User ID) | User who created this LA record | Audit field; detail view only |
| Created By (Name) | Resolved from user master | Blank if user not found |
| Created Date / Time | Timestamp of creation | Detail view only |
| Updated By (User ID) | User who last updated the record | Audit field; detail view only |
| Updated By (Name) | Resolved from user master | Blank if user not found |
| Updated Date / Time | Timestamp of last update | Detail view only |

---

## 9. Error Messages

No explicit error messages are defined in this module. Invalid selections (non-I in enquiry mode) are silently cleared.

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|-----------------|---------|--------------|
| STC501 | YMS Teacher Search helper (Cmd 02) | Called on demand |
| ARR004 | Name formatting utility — assembles display name | Standard utility |
| DAT507 | Date format conversion utility (YMD ↔ DMY) | Standard utility |
| DAT508 | Returns current system date with century (DDMMYYYY) | Standard utility |
| Letter of Appointment Records | Primary data file; provides all LA records | Core data file |
| Teacher Master (YMS) | Retrieves teacher name and dates (joined, quit) | Core reference file |
| User Master | Resolves user IDs to display names (audit fields) | Core reference file |
| Menu Control | Provides school/centre code and screen heading control | Standard file |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| No program-level authority check | Any menu-authorised user can view all Letter of Appointment records including contractual hours and audit history. Business should consider whether this requires additional access control. | All |
| Read-only module | Appointment records cannot be changed from this screen. Maintenance is handled by the Teacher Letter of Appointment Maintenance module (S No 304). | All |
| Dual-mode design | The program supports both maintenance (X-select) and enquiry (I-view) modes. The menu entry forces enquiry mode. This design means the same program is used by the maintenance module. Changes to STC654 affect both use cases. | US-002, US-003 |
| Teacher name blank if not in master | If a teacher number on an LA record has no corresponding master entry, the name column is blank in both the list and detail screens. | US-002, US-003 |
| Audit user name blank | If a creating or updating user has been removed from the user master, the name field is blank. | US-003 |

---

## 12. Considerations for Modernisation

1. Add a program-level access control check to restrict viewing of contractual appointment records to authorised HR/admin roles.
2. Provide a print/export function so LA history for a teacher can be shared or archived.
3. Surface the LA records within a comprehensive teacher profile view.
4. Add date-range filtering to find appointments effective within a given period.
5. Notify HR when an LA end date is approaching, as a proactive renewal reminder.
6. Consider separating the dual-mode design into distinct enquiry and maintenance programs for cleaner maintainability.

---

*End of Business Rules Wiki — STC654 Teacher Letter Of Appointment Enquiry*
