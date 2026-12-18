# User Stories — Teacher Qualification Enquiry (STC582)

**Module:** Teacher Qualification Enquiry  
**Program Group:** STC582CL → STC582  
**Menu Reference:** S No 359 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Qualifications  
**Primary Users:** HR Staff, School Administrators  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Metadata

| Field | Value |
|-------|-------|
| Module | Teacher Qualification Enquiry |
| Menu | Teacher Reports & Enquiries |
| Business Area | Teacher Administration |
| Primary Users | HR Staff, School Administrators |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

This module is accessed from the Teacher Reports & Enquiries menu by selecting option S No 359.

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 359 | STC582CL |

---

## Story Map Overview

| Epic | Stories | Theme |
|------|---------|-------|
| Epic 1 — Access and Search | US-001, US-004, US-005 | Locate a teacher and load their qualifications |
| Epic 2 — Qualification List | US-002, US-006 | Browse and filter the qualification list |
| Epic 3 — Qualification Detail | US-003 | View full detail and audit history |

---

## Epic 1 — Access and Search

### US-001 — Enter Teacher to View Qualifications

**As a** school administrator or HR staff member,  
**I want to** enter a teacher number and type to load their qualifications,  
**so that** I can review what academic credentials are on record for a given teacher.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the Teacher Qualification Enquiry entry screen (STC582-1), when I enter a valid teacher number and teacher type and press Enter, then the qualification list loads in the subfile.
- Given I enter a teacher number that does not exist, then the message *"Please enter valid teacher number."* is shown and the list is not loaded.
- Given I leave the Teacher Type field blank, then the message *"Teacher type must be entered."* is shown.
- Given I enter an unrecognised teacher type code, then the message *"Teacher type is not valid."* is shown.
- Given a valid teacher, the teacher's name is displayed next to the teacher number.

**Business Rules Covered:** BR-001, BR-002, BR-003

**User Interface:**  
Screen: Teacher Qualification Enquiry Entry *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Key Entry  
Fields visible: Teacher Number, Teacher Type, Teacher Name (resolved), Teacher Type Description  
Action keys: Cmd 01 = Return, Cmd 02 = Search YMS Teacher, Cmd 03 = Search Non-YMS Teacher, Roll Keys  

---

### US-004 — Search for a YMS Teacher

**As a** school administrator,  
**I want to** search for a YMS teacher by name rather than entering a number manually,  
**so that** I can locate the correct teacher without memorising teacher numbers.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on the entry screen, when I press Cmd 02, then the YMS teacher search helper opens.
- Given I select a teacher from the search results, then the teacher number is auto-filled and Teacher Type is set to YMS, and the teacher's name is displayed.
- Given I cancel the search helper without selecting, then the entry screen retains its previous values.

**Business Rules Covered:** BR-007

**User Interface:**  
Screen: Teacher Qualification Enquiry Entry *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Key Entry  
Action keys: Cmd 02 = Search YMS Teacher (launches STC501)  

---

### US-005 — Search for a Non-YMS Teacher

**As a** school administrator,  
**I want to** search for a Non-YMS (external/franchise) teacher by name,  
**so that** I can view qualifications for teachers not in the core YMS master.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 03 on the entry screen, then the Non-YMS teacher search helper opens.
- Given I select a teacher, then the teacher number is auto-filled and Teacher Type is set to Non-YMS.
- Given I cancel the search helper, the entry screen retains its previous values.

**Business Rules Covered:** BR-008

**User Interface:**  
Screen: Teacher Qualification Enquiry Entry *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Key Entry  
Action keys: Cmd 03 = Search Non-YMS Teacher (launches STC621)  

---

## Epic 2 — Qualification List

### US-002 — Browse the Qualification List

**As a** school administrator or HR staff member,  
**I want to** see a scrollable list of all qualifications held by a teacher,  
**so that** I can quickly scan what credentials are on record.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given a valid teacher number and type are entered and confirmed, the subfile list displays rows with: Examining Board, Grade/Level, Qualification Type, Description, and Obtained Date.
- Given there are more qualifications than fit on one screen, then the Roll Down key loads the next page.
- Given no qualifications exist for the teacher, then the subfile is empty and no rows are shown.

**Business Rules Covered:** BR-004

**User Interface:**  
Screen: Teacher Qualification Enquiry List *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Subfile Browse  
Columns: Sel | Board | Level | Type | Description | Obtained Date  
Action keys: Cmd 01 = Return, Cmd 02 = Search YMS Teacher, Cmd 03 = Search Non-YMS Teacher, Roll Keys to Page  

---

### US-006 — Look Up Teacher Type Using "?"

**As a** school administrator,  
**I want to** type "?" in the Teacher Type field to open a lookup,  
**so that** I can select the correct teacher type without memorising codes.

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter "?" in the Teacher Type field and press Enter, then the Teacher Type lookup helper opens.
- Given I select a type, then the code is auto-filled into the Teacher Type field.
- Given I cancel the lookup, the field retains its previous value.

**Business Rules Covered:** BR-009

**User Interface:**  
Screen: Teacher Qualification Enquiry Entry *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Key Entry  
Field: Teacher Type (enter "?" to trigger lookup)  

---

## Epic 3 — Qualification Detail

### US-003 — View Full Qualification Detail

**As a** HR staff member,  
**I want to** select a qualification from the list to view its full details including who recorded it,  
**so that** I can verify the accuracy of the qualification data and see the audit trail.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter X next to a qualification in the list and press Enter, then the detail screen opens.
- The detail screen shows: Teacher Number and Name, Teacher Type, Examining Board code and full institution name, Grade/Level Number, Qualification Type, Description, and Obtained Date.
- The detail screen also shows: Created By (user ID and name), Created Date and Time, Updated By (user ID and name), Updated Date and Time.
- Given the exam board code is not found in the institution table, then the institution name field is blank.
- Given a user ID in the audit fields is not in the user master, then the corresponding name field is blank.
- Pressing Cmd 01 from the detail screen returns to the qualification list.
- Pressing Cmd 02 from the detail screen opens the Exam Board/Institution search helper.

**Business Rules Covered:** BR-005, BR-006

**User Interface:**  
Screen: Qualification Detail *(green-screen title: 'Teacher Qualification Enquiry')*  
Mode: Detail  
Fields visible: Teacher Number, Teacher Name, Teacher Type, Exam Board/Institution, Grade/Level, Qualification Type, Description, Obtained Date, Created By (ID, Name, Date, Time), Updated By (ID, Name, Date, Time)  
Action keys: Cmd 01 = Return to List, Cmd 02 = Exam Board/Institution Search  

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|-------------|----------------------------|----------------|
| No program-level authority check | Any user with menu access can view all teacher qualifications and audit history. Business should confirm menu security is sufficient or add a dedicated access control. | All |
| Read-only module | No add, edit, or delete capability in this module. Changes require the Teacher Qualification Maintenance module. | US-002, US-003 |
| Non-YMS teacher qualification maintenance | Qualifications for external/Non-YMS teachers must be maintained separately. If the Non-YMS master is not kept up to date, searches may fail. | US-005 |
| Blank institution name | If an exam board code has no corresponding entry in the institution table, the institution name on the detail screen is blank. This may cause confusion. | US-003 |
| Blank audit user name | If a user who created or updated a record no longer exists in the user master, the name field is blank. The user ID is still visible. | US-003 |

---

## Considerations for Modernisation

1. Add a program-level access control check so only authorised HR or admin roles can access teacher qualification records.
2. Provide a print/export option so a teacher's full qualification list can be shared or filed.
3. Integrate the qualification view into a holistic teacher profile screen.
4. Allow filtering of the qualification list by type or examining board.
5. Surface qualification records in a self-service teacher portal so teachers can view their own records.
6. Validate exam board codes to ensure the institution reference table is complete and current.

---

*End of User Stories — STC582 Teacher Qualification Enquiry*
