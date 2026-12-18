# Business Rules Wiki — Teacher Seminar Assignment (STC631)

**Module:** Teacher Seminar Assignment  
**Program Group:** STC631CL → STC631  
**Menu Reference:** S No 368 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Document Version:** 1.0  
**Generated:** December 2026  
**AS/400 Files Downloaded:** None (all source pre-staged)

---

## 1. System Overview

This module allows authorised Education (EDU) group users to assign YMS member teachers to a seminar. Users enter a seminar number (or search for one), and the system displays a subfile of members who have been assigned to that seminar. Users can add new members to the assignment list (using the member search helper), mark members for deletion, and confirm all assignments via Cmd 07 (Accept). The module validates that the seminar is in Work status and that assigned members are of an appropriate type (YMT or TEA).

| Program | Type | Purpose |
|---------|------|---------|
| STC631CL | CL Controller | Entry point; validates EDU user at minimum level C via GETUSR; launches STC631 |
| STC631 | RPG Maintenance | Seminar teacher assignment with member search, add, and delete |

---

## 2. How to Access

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 368 | STC631CL |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules Covered |
|-------|-------|----------|------------------------|
| US-001 | Access Control for EDU Users | P0 | BR-001 |
| US-002 | Load a Seminar for Assignment | P0 | BR-002, BR-003 |
| US-003 | Browse and Manage the Assignment List | P0 | BR-004, BR-005 |
| US-004 | Search for and Add a Member | P1 | BR-006 |
| US-005 | Delete an Assignment | P1 | BR-007 |
| US-006 | Accept (Save) Assignments | P0 | BR-008 |
| US-007 | Print Assignment List | P2 | BR-009 |

---

## 4. Business Rules

### BR-001 — EDU User Authority Required
The module requires the user to be a valid Education (EDU) group user at minimum level C. This is verified by GETUSR at entry. If the authority check fails, the module exits without displaying any screen.

**Pass:** Seminar assignment screen is displayed.  
**Fail:** Module exits silently.

---

### BR-002 — Seminar Number Must Be Valid
The seminar number entered must exist in the Seminar Master. If the number is not found, the error *"The seminar number is not valid."* is shown.

**Pass:** Seminar description loaded; assignment list shown.  
**Fail:** Error shown; list not loaded.

---

### BR-003 — Seminar Must Be in Work Status
The selected seminar must be in "Work" (W) status. If not, the error *"The seminar is not in WORK staus."* (note: "staus" is a verbatim typo from the source) is shown and the assignment list is not opened.

**Pass:** Assignment list displayed for Work-status seminar.  
**Fail:** Error shown.

---

### BR-004 — Assignment List Shows All Assigned Members
The assignment subfile (STC631-2) lists all members currently assigned to the seminar, showing: member number, member name (from member master), and member type.

**Pass:** All existing assignments displayed.  
**Fail:** Empty subfile if no assignments yet.

---

### BR-005 — Member Types Must Be YMT or TEA
When a member is assigned to the seminar, the system validates that the member's type is either 'YMT' (YMS Teacher) or 'TEA' (Teacher). If the member type is neither of these, the row is highlighted with an error name and the assignment is not saved. The error text *"* Invalid Type  *"* is shown in the name field.

**Pass:** Valid member type — assignment row accepted.  
**Fail:** Invalid type — row highlighted; Cmd 07 prevented from saving.

---

### BR-006 — Member Search (Cmd 03 on Assignment Screen)
Pressing Cmd 03 on the assignment screen launches the member search helper (MKT605 in search mode). The returned member number is added as a new row in the subfile. The member type is resolved from the member master.

**Pass:** New member row added to the subfile.  
**Fail:** If user cancels search, no row is added.

---

### BR-007 — Delete Assignment by Entering "D"
Entering "D" in the selection field beside an assignment row marks that member for deletion. When Cmd 07 is pressed, the marked row is deleted from the seminar assignment records.

**Pass:** Row deleted; member removed from seminar assignment.  
**Fail:** "D" on a row with an empty member number is treated as a marker for a new blank row to be deleted (no-op).

---

### BR-008 — Cmd 07 Accept Saves and Exits
Pressing Cmd 07 (Accept) processes all rows — adding new valid assignments and deleting rows marked with "D". If all validations pass, the assignments are saved and the module returns to the entry screen.

**Pass:** All assignments saved; module returns to entry screen.  
**Fail:** If any row has an invalid type, error displayed; module stays on assignment screen.

---

### BR-009 — Print List (Cmd 05)
Pressing Cmd 05 on the entry screen invokes STC632CL to print the seminar assignment list. If a seminar number is loaded, that seminar's list is printed; otherwise, all assignments are printed.

**Pass:** Print job submitted.  
**Fail:** N/A — print utility handles errors.

---

## 5. Process Flow

1. User accesses Teacher Seminar Assignment from the menu.
2. GETUSR verifies the user is a valid EDU user at level C or above.
3. The entry screen (STC631-1 — "Seminar Teacher Assignment") is displayed.
4. User enters a seminar number or presses Cmd 03 to search for one.
5. System validates the seminar exists and is in Work status.
6. The assignment screen (STC631-2 — "Seminar Teacher Aasignment") opens with the current list of assigned members.
7. User can search for and add new members (Cmd 03), mark members for deletion ("D"), or use roll keys to page.
8. User presses Cmd 07 to save all changes.
9. System validates member types; invalid types are flagged and not saved.
10. If valid, assignments are added/deleted; user returns to entry screen.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if It Fails |
|------|--------------------|--------------------------|
| Authority check | EDU user level C | Module exits |
| Seminar number must exist | Seminar Number | Error shown |
| Seminar must be Work status | Seminar Status | Error shown; list not opened |
| Assigned member type must be YMT or TEA | Member Type | Error shown in row name field; Cmd 07 blocked |
| Selection must be blank or "D" | Sel column | Invalid values ignored |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|--------|----------------|-------|
| Access the module | GETUSR — EDU group, minimum level C | Enforced by STC631CL |
| Add member to seminar | EDU level C | Member type must be YMT or TEA |
| Delete member from seminar | EDU level C | Enter "D" in selection field |

---

## 8. Data Entities

| Field | Description | Rule |
|-------|-------------|------|
| Seminar Number | Identifier of the seminar being assigned | Must exist and be in Work status |
| Seminar Description | Display name of the seminar | Display-only on the assignment screen |
| Member Number | Numeric ID of the teacher being assigned | Must be a valid member |
| Member Name | Resolved from member master | Display-only |
| Member Type | Type code from member master (e.g. YMT, TEA) | Must be YMT or TEA |

---

## 9. Error Messages

| Message | When Shown |
|---------|-----------|
| The seminar number is not valid. | Seminar number not found in Seminar Master |
| The seminar is not in WORK staus. | Seminar found but not in Work status (note: "staus" is a verbatim typo) |
| * Deleted * | Displayed in name field for a row marked with "D" |
| * Invalid Menber* | Displayed in name field if member number not found in master (note: "Menber" is a verbatim typo) |
| * Invalid Type  * | Displayed in name field if member type is not YMT or TEA |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|-----------------|---------|--------------|
| GETUSR | Authority check — EDU group, level C | Called by STC631CL at entry |
| STC630 | Seminar search helper | Called on Cmd 03 on entry screen |
| MKT605 | Member search helper (search mode) | Called on Cmd 03 on assignment screen |
| STC632CL | Print seminar assignment list | Called on Cmd 05 |
| Seminar Session Records (STCSES) | Stores member assignments per seminar | Core data file (update-capable) |
| Seminar Master (STCSEM) | Validates seminar number and status | Core reference file |
| Member Master (MKTCIR) | Validates member number and resolves name and type | Core reference file |
| Menu Control | Provides school/centre code and screen heading | Standard file |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|------|-----------------------------|----------------|
| Work-status dependency | Only Work-status seminars can be assigned. Business should document the full seminar lifecycle. | US-002, US-006 |
| Member type restriction | Only YMT and TEA type members can be assigned. Other member types (e.g. regular customers) are rejected. | US-003, US-005 |
| Typo in error message | "WORK staus" and "Invalid Menber" contain typos in the source. These are displayed verbatim to the user. | US-002, US-004 |
| Duplicate assignment not prevented | The program checks for existing assignment records before adding; duplicates are silently skipped. Business should confirm this behaviour is intentional. | US-004 |

---

## 12. Considerations for Modernisation

1. Fix the typo in the error messages ("staus" → "status", "Menber" → "Member").
2. Implement a comprehensive seminar lifecycle beyond Work status.
3. Add a confirmation prompt before deleting an assignment.
4. Extend member type support if other categories should also be eligible for seminar assignment.
5. Surface seminar assignment in a broader teacher development management interface.

---

*End of Business Rules Wiki — STC631 Teacher Seminar Assignment*
