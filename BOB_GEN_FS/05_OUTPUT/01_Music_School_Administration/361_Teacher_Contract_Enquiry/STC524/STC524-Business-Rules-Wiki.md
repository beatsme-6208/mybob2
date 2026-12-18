# Business Rules Wiki — Teacher Contract Enquiry (STC524)

**Module:** Teacher Contract Enquiry  
**Program Group:** STC524CL → STC524  
**Menu Reference:** S No 361 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Contracts  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised school administration users to search for and view teacher contract records. Each contract record defines the type of contract a teacher holds, along with the contract start date, end date, and audit information. Users can filter the list by contract status (Active, Inactive, or All), navigate by starting teacher number, or search by teacher name. Selecting a contract record opens a full detail view showing the contract type description, dates, and the users who created and last updated the record.

| Program | Type | Purpose |
|---------|------|---------|
| STC524CL | CL Controller | Entry point; performs authority check (SGM580 level 1 for 'SCH'); launches STC524 |
| STC524 | RPG Enquiry | Displays subfile list and detail view of teacher contract records |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 361 | STC524CL |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules Covered |
|-------|-------|----------|------------------------|
| US-001 | Search for Teacher Contract Records | P0 | BR-001, BR-002, BR-003 |
| US-002 | Browse the Contract List | P0 | BR-004 |
| US-003 | View Full Contract Detail | P1 | BR-005, BR-006 |
| US-004 | Search for a Teacher by Name | P1 | BR-007 |
| US-005 | Access Control | P0 | BR-008 |

---

## 4. Business Rules

### BR-001 — Authority Check Required
The module requires the user to be a valid School Administration ('SCH') user at minimum access level 1. This check is performed by the security module (SGM580) before the enquiry program is invoked. If the user is not authorised, the module exits without displaying any data.

**Pass:** Enquiry screen is displayed.  
**Fail:** Module exits silently; no data shown.

---

### BR-002 — Start Teacher Number Positions the List
If a teacher number is entered in the "Start at Teacher Number" field, the contract list begins at that teacher. If left at zero, all teacher contracts are shown from the beginning.

**Pass:** List loaded from the specified teacher.  
**Fail:** No impact — zero means all records.

---

### BR-003 — Status Filter (Active / Inactive / All)
The user can filter the contract list by contract status:
- **A (Active):** Shows only contracts where the end date is in the future or has no end date. This is the default on entry.
- **I (Inactive):** Shows only contracts that have expired (end date is in the past or end date is zero).
- **Blank:** Shows all contracts regardless of status.

**Pass:** Only matching records are shown in the subfile.  
**Fail:** No records if filter criteria match nothing.

---

### BR-004 — Each Row Shows Key Contract Summary
The subfile list shows, per contract: teacher number, teacher name, contract type code, contract start date, and contract end date.

**Pass:** All columns populated for each contract.  
**Fail:** Teacher name blank if teacher not found in master.

---

### BR-005 — Detail View Shows Full Contract Information
Selecting "X" on a row opens the full contract detail screen (STC524-2) showing: teacher number, teacher name, contract type code with its full description, contract start date, contract expired (end) date, and full audit trail.

**Pass:** All fields displayed correctly.  
**Fail:** N/A — read-only display.

---

### BR-006 — Detail View Includes Audit Trail
The detail screen shows the user ID, name, and timestamp of the person who created the contract record, and the user ID, name, and timestamp of the person who last updated it.

**Pass:** Created-by and updated-by information displayed.  
**Fail:** Name blank if user ID not found in user master.

---

### BR-007 — Teacher Name Search (Cmd 02)
Pressing Cmd 02 on the list screen launches the YMS teacher search helper (STC501). The returned teacher number reloads the list starting from that teacher. The status filter is cleared to blank (All) when searching by teacher name, so all contracts for that teacher are shown.

**Pass:** List reloads from the selected teacher, showing all contracts.  
**Fail:** If user cancels the search, the list remains unchanged.

---

### BR-008 — Contract Type Description Is Resolved
On the detail screen, the contract type code is resolved to its full description using the contract type reference table (STNCNT). The description is shown next to the type code.

**Pass:** Description displayed.  
**Fail:** Description blank if the code is not found in the reference table.

---

## 5. Process Flow

1. User accesses Teacher Contract Enquiry from the menu.
2. The authority check (SGM580) verifies the user is a valid SCH user at level 1 or above.
3. If authorised, the enquiry screen (STC524 — "Search Teacher Contract") is displayed.
4. The status filter defaults to **A** (Active). The teacher number starts at 0 (all teachers).
5. The system loads Active contracts into the subfile from the beginning.
6. User may change the starting teacher number and/or status filter and press Enter to reload.
7. User may press Cmd 02 to search for a teacher by name.
8. User scrolls through the list using Roll keys.
9. User enters **X** beside a contract to view its full detail.
10. The detail screen (STC524-2 — "Teacher Contract Details") is displayed.
11. User presses Cmd 01 to return to the list.
12. User presses Cmd 01 to exit the module.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if It Fails |
|------|--------------------|--------------------------|
| Authority check | User must be SCH level 1 | Module exits without displaying data |
| Teacher number for name | Teacher Number | Name blank if not in master |
| Status filter value | Status field (A, I, Blank) | Invalid values treated as blank (all records) |
| Selection field must be "X" | Sel column | Non-X values cleared; no action taken |
| Contract record must exist for key | Contract key lookup | N/A — selection only from existing list rows |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | SGM580 — SCH, level 1 | Enforced by STC524CL before launch |
| View contract list | Read-only | No write operations available |
| View contract detail | Read-only | Includes audit trail |

> **Note:** The authority check is at the standard School Administration level 1. This grants view access to all teacher contract records. Business should confirm whether this is the appropriate access level given the contractual nature of the data.

---

## 8. Data Entities

| Field | Description | Rule |
|-------|-------------|------|
| Teacher Number | Unique identifier for the teacher | Used to position and filter the list |
| Teacher Name | Full name from master | Assembled from first/last/other name fields |
| Contract Type | Code identifying the type of contract | Resolved to description in detail view |
| Contract Type Description | Full description of the contract type | Resolved from STNCNT reference table |
| Contract Start Date | Date the contract begins | Displayed as DD/MM/YYYY |
| Contract End Date | Date the contract expires | Displayed as DD/MM/YYYY; zero indicates open-ended or not yet expired |
| Contract Status | Active or Inactive based on end date vs current date | Derived; not stored; used as filter |
| Created By (User ID) | User who created this contract record | Audit field; detail view only |
| Created By (Name) | Resolved from user master | Blank if user not found |
| Creation Date / Time | Timestamp of creation | Detail view only |
| Updated By (User ID) | User who last updated the record | Audit field; detail view only |
| Updated By (Name) | Resolved from user master | Blank if user not found |
| Updated Date / Time | Timestamp of last update | Detail view only |

---

## 9. Error Messages

No explicit error messages are defined within STC524. The authority check failure causes silent exit via STC524CL.

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|-----------------|---------|--------------|
| SGM580 | Authority check — validates SCH user level 1 | Called by STC524CL at entry |
| STC501 | YMS Teacher Search helper (Cmd 02) | Called on demand |
| SST508 | Name formatting utility — assembles display name | Standard utility |
| DAT507 | Date format conversion utility (YMD ↔ DMY) | Standard utility |
| DATE10 | Returns current system date with century | Standard utility |
| TBLF04 | Table lookup — resolves contract type code to description | Standard utility |
| Teacher Contract Records | Primary data file; all teacher contract records | Core data file |
| Teacher Master (YMS) | Retrieves teacher name | Core reference file |
| User Master | Resolves user IDs to display names (audit fields) | Core reference file |
| Menu Control | Provides school/centre code and screen heading | Standard file |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| Authority level 1 access | Level 1 is the minimum school administration access. All qualifying staff can view all teacher contracts. Business should confirm this is acceptable. | US-005 |
| Read-only module | Contract records cannot be changed from this screen. Maintenance is handled by the Teacher Contract Maintenance module (S No 303). | All |
| Active/Inactive status is derived | The contract status is not stored — it is calculated from the end date vs the current date at run time. A contract with a zero end date is treated as Active. | US-001, US-002 |
| Teacher name blank | If a teacher number has no master record, the name column is blank in the list and detail screens. | US-002, US-003 |
| Audit user name blank | If a creating or updating user has been removed from the user master, the name field is blank. | US-003 |
| Contract type code not found | If a contract type code has no entry in the STNCNT reference table, the description is blank on the detail screen. | US-003 |

---

## 12. Considerations for Modernisation

1. Consider separating read access by role — e.g. HR staff versus school administrators — given the contractual nature of this data.
2. Store the contract status as a maintained field rather than deriving it at runtime to improve consistency.
3. Provide a print or export option for the contract list.
4. Add a date-range filter to find contracts expiring within a given period.
5. Implement proactive expiry notifications for contracts approaching their end date.
6. Surface contract records within a broader teacher profile view.

---

*End of Business Rules Wiki — STC524 Teacher Contract Enquiry*
