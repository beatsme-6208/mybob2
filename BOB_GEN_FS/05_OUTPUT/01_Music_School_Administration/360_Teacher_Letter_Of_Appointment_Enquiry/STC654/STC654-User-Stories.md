# User Stories — Teacher Letter Of Appointment Enquiry (STC654)

**Module:** Teacher Letter Of Appointment Enquiry  
**Program Group:** STC654CL → STC654  
**Menu Reference:** S No 360 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Letter of Appointment  
**Primary Users:** HR Staff, School Administrators  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Metadata

| Field | Value |
|-------|-------|
| Module | Teacher Letter Of Appointment Enquiry |
| Menu | Teacher Reports & Enquiries |
| Business Area | Teacher Administration |
| Primary Users | HR Staff, School Administrators |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 360 | STC654CL |

---

## Story Map Overview

| Epic | Stories | Theme |
|------|---------|-------|
| Epic 1 — Access and Search | US-001, US-004 | Locate LA records for a teacher |
| Epic 2 — Appointment List | US-002 | Browse LA summary list |
| Epic 3 — Appointment Detail | US-003 | View complete LA record and audit history |

---

## Epic 1 — Access and Search

### US-001 — Search for Letter of Appointment Records

**As a** school administrator or HR staff member,  
**I want to** enter a starting teacher number to position the Letter of Appointment list,  
**so that** I can quickly find LA records for a specific teacher without scrolling through all records.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a teacher number in the "Start at Teacher Number" field and press Enter, then the list loads from that teacher's records onward in teacher number order.
- Given I leave the starting teacher number at zero, then all LA records are listed from the beginning.
- Given no LA records exist at or after the entered number, then the subfile is empty.

**Business Rules Covered:** BR-001

**User Interface:**  
Screen: Teacher Letter of Appointment Search *(green-screen title: 'Search for Teacher Letter Of Appointment')*  
Mode: Key Entry  
Fields visible: Start at Teacher Number  
Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher, Roll Keys to Page  

---

### US-004 — Search for a Teacher by Name

**As a** school administrator,  
**I want to** search for a teacher by name using Cmd 02,  
**so that** I can locate their LA records without memorising their teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 02, then the YMS teacher search helper opens.
- Given I select a teacher, then the list reloads starting from that teacher's LA records.
- Given I cancel the search helper without selecting, then the list remains unchanged.

**Business Rules Covered:** BR-006

**User Interface:**  
Screen: Teacher Letter of Appointment Search *(green-screen title: 'Search for Teacher Letter Of Appointment')*  
Mode: Key Entry  
Action keys: Cmd 02 = Search Teacher (launches STC501)  

---

## Epic 2 — Appointment List

### US-002 — Browse the Letter of Appointment List

**As a** school administrator or HR staff member,  
**I want to** view a scrollable list of all Letter of Appointment records,  
**so that** I can scan key appointment terms at a glance.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given valid search criteria, the subfile shows rows with: Teacher Number, Teacher Name, LA Effective Date, LA End Date, Peak Hours, Non-Peak Hours, and Total Hours.
- Given the teacher has no corresponding master record, the name column is blank for that row.
- Given more records exist than fit on one screen, Roll keys load the next page.
- Given no records exist, the subfile is empty.
- Given enquiry mode is active (from menu), only "I" (view details) is a valid selection — "X" is not available.

**Business Rules Covered:** BR-002, BR-003

**User Interface:**  
Screen: Teacher Letter of Appointment Search *(green-screen title: 'Search for Teacher Letter Of Appointment')*  
Mode: Subfile Browse  
Columns: Sel | Number | Name | Eff Date | End Date | Peak Hours | Non-Peak Hours | Total Hours  
Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher, Roll Keys to Page, I = View Details  

---

## Epic 3 — Appointment Detail

### US-003 — View Full Letter of Appointment Detail

**As a** HR staff member,  
**I want to** select a record to view all appointment details including contractual terms and audit history,  
**so that** I can verify the accuracy of an LA and see who created or updated it.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter I next to a record, then the LA detail screen opens.
- The detail screen shows: Teacher Number, Teacher Name, Teacher Joined Date, Teacher Quit Date, LA Effective Date, LA End Date, LA Signed Date, Peak Hours, and Non-Peak Hours.
- The detail screen also shows: Created By (user ID and name), Creation Date/Time, Updated By (user ID and name), Updated Date/Time.
- Given a user ID in the audit fields is not in the user master, the name field is blank (the ID remains visible).
- Pressing Cmd 01 returns to the appointment list.

**Business Rules Covered:** BR-004, BR-005

**User Interface:**  
Screen: Letter of Appointment Detail *(green-screen title: 'Teacher Letter Of Appointment Details')*  
Mode: Detail  
Fields visible: Teacher Number, Teacher Name, Joined Date, Quit Date, Effective Date, End Date, LA Signed Date, Peak Hours, Non-Peak Hours, Created By (ID, Name, Date, Time), Updated By (ID, Name, Date, Time)  
Action keys: Cmd 01 = Return to List  

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|-------------|----------------------------|----------------|
| No program-level authority check | Any menu-authorised user can view all LA records including contractual hours and audit history. Business should review whether additional access control is needed. | All |
| Read-only module | Appointment records cannot be edited here. Changes require the Teacher Letter of Appointment Maintenance module (S No 304). | US-002, US-003 |
| Dual-mode design risk | STC654 supports both enquiry (I) and maintenance (X-select) modes. The menu uses enquiry mode. Changes to this program affect the maintenance module as well. | US-002 |
| Teacher name blank | If a teacher number has no master record, the name column is blank in the list and detail view. | US-002, US-003 |
| Audit user name blank | If a creating or updating user is removed from the user master, the name field is blank. | US-003 |

---

## Considerations for Modernisation

1. Add a dedicated access control check to restrict viewing of LA records to HR-authorised staff.
2. Provide a print or export function for the LA history of a teacher.
3. Surface LA records within a broader teacher profile view.
4. Add date-range filtering to find appointments effective within a given period.
5. Implement proactive expiry notifications for LA end dates.
6. Separate the enquiry and maintenance dual-mode design into distinct programs for clarity.

---

*End of User Stories — STC654 Teacher Letter Of Appointment Enquiry*
