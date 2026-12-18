# User Stories — Teacher Seminar Master Maintenance (STC628)

**Module:** Teacher Seminar Master Maintenance  
**Program Group:** STC628CL → STC628  
**Menu Reference:** S No 367 — Group 19, Teacher Seminar & Textbook Requisition  
**Business Area:** Teacher Administration — Seminars  
**Primary Users:** HR / Education Staff (EDU group)  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Metadata

| Field | Value |
|-------|-------|
| Module | Teacher Seminar Master Maintenance |
| Menu | Teacher Seminar & Textbook Requisition |
| Business Area | Teacher Administration — Seminars |
| Primary Users | HR / Education Staff (EDU group) |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Seminar & Textbook Requisition | S No 367 | STC628CL |

---

## Story Map Overview

| Epic | Stories | Theme |
|------|---------|-------|
| Epic 1 — Access and Authority | US-001 | Validate EDU user before entry |
| Epic 2 — Seminar Creation | US-002, US-003 | Create a new seminar record with all required attributes |
| Epic 3 — Seminar Maintenance | US-004, US-005, US-006 | Search, accept, and cancel seminar records |

---

## Epic 1 — Access and Authority

### US-001 — Access Control for EDU Users

**As a** HR or education staff member,  
**I want to** be validated as an authorised Education group user before accessing seminar maintenance,  
**so that** only authorised staff can create or modify seminar records.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I select Teacher Seminar Master Maintenance from the menu, the system verifies I am a valid Education (EDU) group user at minimum level C.
- Given I am not authorised, the module exits without displaying any screen.
- Given I am authorised, the seminar entry screen is displayed.

**Business Rules Covered:** BR-001

---

## Epic 2 — Seminar Creation

### US-002 — Generate a New Seminar Number

**As an** education staff member,  
**I want to** press Cmd 09 to generate a new seminar number,  
**so that** I can create a new seminar record with a system-assigned unique identifier.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 09 on the entry screen, a new seminar number is assigned by the system.
- The new seminar record is created in "Work" status with the current date and my user ID recorded.
- The detail entry screen (STC628-2) opens immediately so I can fill in the seminar attributes.
- If I press Cmd 01 (Return) from the detail screen before saving, the Work-status record is deleted and the number is released.

**Business Rules Covered:** BR-002, BR-011

**User Interface:**  
Screen: Seminar Master Entry *(green-screen title: 'Teacher Seminar Master')*  
Mode: Key Entry  
Action keys: Cmd 09 = New Seminar Number, Cmd 01 = Return, Cmd 03 = Seminar Search  

---

### US-003 — Enter Seminar Details

**As an** education staff member,  
**I want to** fill in all required seminar attributes on the detail screen,  
**so that** the seminar record is complete and accurate before it is accepted.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given the detail screen (STC628-2) is open, I can enter: Seminar Description, Requestor (teacher number), Speaker (teacher number), Location, Course, Start Date, and End Date.
- Given I enter a valid requestor teacher number, the requestor's name is shown beside the number.
- Given I enter a valid speaker teacher number, the speaker's name is shown.
- Given I enter a valid location code, the location name is shown.
- Given I enter a valid course number, the course name is shown.
- Given I press Cmd 03 on the detail screen, the Store/Location search helper opens.
- Given I press Cmd 04, the Requestor teacher search helper opens.
- Given I press Cmd 05, the Speaker teacher search helper opens.
- Given I press Cmd 06, the Course search helper opens.
- Given any required field is missing or invalid, an appropriate error message is shown and the record is not saved.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007, BR-008

**User Interface:**  
Screen: Seminar Master Detail *(green-screen title: 'Teacher Seminar Master')*  
Mode: Maintenance  
Fields: Seminar Number (display), Description, Requestor + Name, Speaker + Name, Location + Name, Course + Name, Start Date, End Date, Created By, Created Date, Updated By, Updated Date  
Action keys: Cmd 01 = Return, Cmd 03 = Store Search, Cmd 04 = Requestor Search, Cmd 05 = Speaker Search, Cmd 06 = Course Search, Cmd 07 = Accept  

---

## Epic 3 — Seminar Maintenance

### US-004 — Search for an Existing Seminar

**As an** education staff member,  
**I want to** search for an existing seminar by number or name using Cmd 03,  
**so that** I can retrieve and review or update a seminar record without memorising its number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 03 on the entry screen, the seminar search helper (STC630) opens.
- Given I select a seminar, the seminar number is populated and its details loaded.
- Given the seminar is in Work status, the detail screen opens for editing.
- Given the seminar is not in Work status, the error *"The seminar is not in 'WORK' status"* is shown.
- Given the seminar number entered does not exist, the error *"The requested record is not available."* is shown.

**Business Rules Covered:** BR-009, BR-010

**User Interface:**  
Screen: Seminar Master Entry *(green-screen title: 'Teacher Seminar Master')*  
Mode: Key Entry  
Action keys: Cmd 03 = Seminar Search (launches STC630)  

---

### US-005 — Accept (Save) the Seminar Record

**As an** education staff member,  
**I want to** press Cmd 07 to validate and save the seminar record,  
**so that** the seminar is confirmed and available for use in teacher seminar assignments.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given all required fields are valid, pressing Cmd 07 saves the seminar and returns to the entry screen.
- Given any validation fails, the specific error message is shown and the record is not saved.
- The saved seminar remains in "Work" status.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-010

**User Interface:**  
Screen: Seminar Master Detail *(green-screen title: 'Teacher Seminar Master')*  
Mode: Maintenance  
Action keys: Cmd 07 = Accept (save)  

---

### US-006 — Cancel / Delete a Work-Status Seminar

**As an** education staff member,  
**I want to** cancel a newly created seminar before it is accepted,  
**so that** unwanted or erroneously created seminar numbers are cleaned up.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the detail screen for a newly created seminar (not yet accepted), pressing Cmd 01 deletes the Work-status record and returns to the entry screen.
- Given I am on the detail screen for an existing seminar, pressing Cmd 01 returns to the entry screen without saving any changes (no delete).

**Business Rules Covered:** BR-011

**User Interface:**  
Screen: Seminar Master Detail *(green-screen title: 'Teacher Seminar Master')*  
Mode: Maintenance  
Action keys: Cmd 01 = Return (deletes new record if unsaved)  

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|-------------|----------------------------|----------------|
| Work-status dependency | Only Work-status seminars can be edited. If a seminar moves beyond Work status, it cannot be changed through this module. The lifecycle transition rules are not documented here. | US-004, US-005 |
| Speaker not explicitly mandatory | The speaker field is validated only if a value is entered. Zero may be accepted. Business should confirm whether a speaker is always required. | US-003 |
| Delete only before acceptance | There is no delete option once a seminar has been accepted. Business should clarify how completed or cancelled seminars are managed. | US-006 |
| No browse list on entry | Users must know the seminar number or use the search helper. There is no built-in list of all seminars on the entry screen. | US-004 |

---

## Considerations for Modernisation

1. Document and enforce the full seminar lifecycle (Work → Active → Closed/Cancelled).
2. Enforce the speaker field as mandatory if business requires it.
3. Provide an editable list view of all seminars for easier navigation.
4. Add an explicit delete/void function for accepted seminars with appropriate authorisation.
5. Add conflict checking for location/speaker double-bookings.
6. Surface seminar management within a broader teacher development platform.

---

*End of User Stories — STC628 Teacher Seminar Master Maintenance*
