# User Stories — Teacher Seminar Assignment (STC631)

**Module:** Teacher Seminar Assignment  
**Program Group:** STC631CL → STC631  
**Menu Reference:** S No 368 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Primary Users:** HR / Education Staff (EDU group)  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## How to Access This Module

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 368 | STC631CL |

---

## Story Map Overview

| Epic | Stories | Theme |
|------|---------|-------|
| Epic 1 — Access and Authority | US-001 | Validate EDU user before entry |
| Epic 2 — Seminar Selection | US-002 | Load a seminar for assignment |
| Epic 3 — Assignment Management | US-003, US-004, US-005, US-006 | Add, view, delete, and confirm teacher assignments |
| Epic 4 — Reporting | US-007 | Print seminar assignment list |

---

## Epic 1 — Access and Authority

### US-001 — Access Control for EDU Users
**As an** education staff member,  
**I want to** be validated as an EDU group user before accessing seminar assignments,  
**so that** only authorised staff can assign teachers to seminars.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- GETUSR checks EDU group at minimum level C. Not authorised → silent exit. Authorised → entry screen shown.

**Business Rules Covered:** BR-001

---

## Epic 2 — Seminar Selection

### US-002 — Load a Seminar for Assignment
**As an** education staff member,  
**I want to** enter or search for a seminar number to load its current assignment list,  
**so that** I can manage who is assigned to that seminar.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given a valid seminar number is entered or selected via Cmd 03, the seminar description is shown and the assignment list loads.
- Given the seminar number does not exist, error *"The seminar number is not valid."* is shown.
- Given the seminar is not in Work status, error *"The seminar is not in WORK staus."* is shown (verbatim typo from source).

**Business Rules Covered:** BR-002, BR-003

**User Interface:**  
Screen: Seminar Teacher Assignment Entry *(green-screen title: 'Seminar Teacher Assignment')*  
Mode: Key Entry  
Fields: Seminar Number, Seminar Description (auto-populated)  
Action keys: Cmd 01 = Return, Cmd 03 = Seminar Search, Cmd 05 = Listing, Cmd 07 = Accept  

---

## Epic 3 — Assignment Management

### US-003 — Browse and Manage the Assignment List
**As an** education staff member,  
**I want to** see all teachers currently assigned to a seminar in a scrollable list,  
**so that** I can review the current assignment roster.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Assignment list shows: Member Number, Member Name, Member Type.
- Empty list if no assignments exist.
- Roll keys page through the list.
- Member type must be YMT or TEA; invalid types show an error in the name field.

**Business Rules Covered:** BR-004, BR-005

**User Interface:**  
Screen: Seminar Teacher Assignment *(green-screen title: 'Seminar Teacher Aasignment')*  
Mode: Subfile Browse  
Columns: Del | Member# | Name | Type  
Action keys: Cmd 01 = End, Cmd 03 = Member Search, Cmd 07 = Accept, 'D' = Delete, Roll Keys  

---

### US-004 — Search for and Add a Member
**As an** education staff member,  
**I want to** search for a teacher member using Cmd 03 on the assignment screen,  
**so that** I can add them to the seminar assignment list without memorising their member number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 03 opens the member search helper (MKT605).
- Selecting a member adds a new row to the subfile with their number, name, and type.
- If the member type is invalid, the row is flagged and will not be saved on Accept.

**Business Rules Covered:** BR-006

---

### US-005 — Delete an Assignment
**As an** education staff member,  
**I want to** enter "D" beside an assignment row to mark it for deletion,  
**so that** I can remove a teacher from the seminar assignment.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Entering "D" marks the row for deletion.
- When Cmd 07 is pressed, the marked assignment is deleted from the records.

**Business Rules Covered:** BR-007

---

### US-006 — Accept (Save) Assignments
**As an** education staff member,  
**I want to** press Cmd 07 to confirm and save all assignment changes,  
**so that** the seminar's teacher assignments are updated in the system.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 07 adds valid new assignments and deletes rows marked "D".
- If any row has an invalid member type, the error is shown and the module remains on the assignment screen.
- If all validations pass, the module returns to the entry screen.

**Business Rules Covered:** BR-005, BR-008

---

## Epic 4 — Reporting

### US-007 — Print Seminar Assignment List
**As an** education staff member,  
**I want to** press Cmd 05 to print the assignment list for a seminar,  
**so that** I can share or archive the roster.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Cmd 05 on the entry screen submits a print job for the loaded seminar's assignment list.
- If no seminar is loaded, all assignments are printed.

**Business Rules Covered:** BR-009

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|-------------|----------------------------|----------------|
| Work-status dependency | Only Work-status seminars can be assigned. Business must document the full lifecycle. | US-002 |
| Member type restriction | Only YMT and TEA types can be assigned. Business should confirm this scope. | US-003, US-004 |
| Typos in error messages | "WORK staus" and "Invalid Menber" are verbatim typos visible to users. | US-002, US-004 |

---

## Considerations for Modernisation

1. Fix the typos in error messages.
2. Implement a full seminar lifecycle.
3. Add confirmation before deleting an assignment.
4. Extend member type support if needed.

---

*End of User Stories — STC631 Teacher Seminar Assignment*
