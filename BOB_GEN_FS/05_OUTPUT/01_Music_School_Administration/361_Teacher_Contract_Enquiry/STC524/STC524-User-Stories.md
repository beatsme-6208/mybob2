# User Stories — Teacher Contract Enquiry (STC524)

**Module:** Teacher Contract Enquiry  
**Program Group:** STC524CL → STC524  
**Menu Reference:** S No 361 — Group 18, Teacher Reports & Enquiries  
**Business Area:** Teacher Administration — Contracts  
**Primary Users:** HR Staff, School Administrators  
**Document Version:** 1.0  
**Generated:** December 2026  

---

## Metadata

| Field | Value |
|-------|-------|
| Module | Teacher Contract Enquiry |
| Menu | Teacher Reports & Enquiries |
| Business Area | Teacher Administration |
| Primary Users | HR Staff, School Administrators |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

| Menu | Option | Called Program |
|------|--------|----------------|
| Teacher Reports & Enquiries | S No 361 | STC524CL |

---

## Story Map Overview

| Epic | Stories | Theme |
|------|---------|-------|
| Epic 1 — Access and Authority | US-005 | Validate user is authorised before entry |
| Epic 2 — Search and Filter | US-001, US-004 | Locate contract records for a teacher |
| Epic 3 — Contract List | US-002 | Browse filtered contract summary |
| Epic 4 — Contract Detail | US-003 | View complete contract record and audit history |

---

## Epic 1 — Access and Authority

### US-005 — Authority Check on Entry

**As a** school administrator or HR staff member,  
**I want to** be validated as an authorised user before accessing contract records,  
**so that** teacher contract data is protected from unauthorised access.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I select the Teacher Contract Enquiry from the menu, the system verifies I am a valid School Administration (SCH) user at access level 1 or above.
- Given I am not authorised, the module exits without displaying any data or error.
- Given I am authorised, the enquiry screen is displayed.

**Business Rules Covered:** BR-001

**User Interface:**  
No screen shown to the user; authority check is transparent.

---

## Epic 2 — Search and Filter

### US-001 — Search for Teacher Contract Records

**As a** school administrator or HR staff member,  
**I want to** enter a starting teacher number and status filter to position and narrow the contract list,  
**so that** I can find relevant contracts without scrolling through all records.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a teacher number in the "Start at Teacher Number" field, the list begins at that teacher.
- Given I leave the starting number at zero, all contracts are shown.
- Given I set Status to "A", only Active contracts (end date in future or no end date) are shown. This is the default on entry.
- Given I set Status to "I", only Inactive contracts (end date in the past or zero) are shown.
- Given I leave Status blank, all contracts regardless of status are shown.
- Given I press Enter after changing the teacher number or status, the subfile reloads.

**Business Rules Covered:** BR-002, BR-003

**User Interface:**  
Screen: Teacher Contract Search *(green-screen title: 'Search Teacher Contract')*  
Mode: Key Entry  
Fields visible: Start at Teacher Number, Show Records with Status (A/I/Blank)  
Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher, Roll Keys to Page  

---

### US-004 — Search for a Teacher by Name

**As a** school administrator,  
**I want to** search for a teacher by name using Cmd 02,  
**so that** I can find their contracts without memorising their teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 02, the YMS teacher search helper opens.
- Given I select a teacher, the list reloads starting from that teacher and the status filter is cleared to blank (all contracts shown).
- Given I cancel the search, the list remains unchanged.

**Business Rules Covered:** BR-007

**User Interface:**  
Screen: Teacher Contract Search *(green-screen title: 'Search Teacher Contract')*  
Mode: Key Entry  
Action keys: Cmd 02 = Search Teacher (launches STC501)  

---

## Epic 3 — Contract List

### US-002 — Browse the Contract List

**As a** school administrator or HR staff member,  
**I want to** view a filtered, scrollable list of teacher contracts,  
**so that** I can scan contract types and dates at a glance.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given valid search criteria, the subfile shows rows with: Teacher Number, Teacher Name, Contract Type, Contract Start Date, and Contract End Date.
- Given the teacher has no corresponding master record, the name column is blank.
- Given more records exist than fit on one screen, Roll keys load the next page.
- Given no contracts match the filter, the subfile is empty.

**Business Rules Covered:** BR-004

**User Interface:**  
Screen: Teacher Contract Search *(green-screen title: 'Search Teacher Contract')*  
Mode: Subfile Browse  
Columns: X | Teacher Number | Teacher Name | Contract Type | Start Date | End Date  
Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher, Roll Keys to Page, X = View Detail  

---

## Epic 4 — Contract Detail

### US-003 — View Full Contract Detail

**As a** HR staff member,  
**I want to** select a contract record to view its complete details including the contract type description and audit trail,  
**so that** I can verify the accuracy of the contract and see who recorded it.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter X next to a contract, the detail screen (STC524-2) opens.
- The detail screen shows: Teacher Number, Teacher Name, Contract Type (code and full description), Contract Start Date, Contract Expired Date.
- The detail screen also shows: Created By (user ID and name), Creation Date/Time, Updated By (user ID and name), Updated Date/Time.
- Given a contract type code has no description in the reference table, the description field is blank.
- Given a user ID in the audit fields is not in the user master, the name field is blank (ID remains visible).
- Pressing Cmd 01 returns to the contract list.

**Business Rules Covered:** BR-005, BR-006, BR-008

**User Interface:**  
Screen: Teacher Contract Details *(green-screen title: 'Teacher Contract Details')*  
Mode: Detail  
Fields visible: Teacher Number, Teacher Name, Contract Type, Contract Type Description, Start Date, Expired Date, Created By (ID, Name, Date, Time), Updated By (ID, Name, Date, Time)  
Action keys: Cmd 01 = Return to List  

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|-------------|----------------------------|----------------|
| Level 1 access is broad | All qualifying SCH staff at level 1 or above can view all teacher contract records. Business should confirm this scope is acceptable. | US-005 |
| Read-only module | Contract maintenance is not available here (see S No 303). | All |
| Active/Inactive status derived at runtime | Status is calculated from the end date vs current date, not stored. A contract with a zero end date is considered Active. | US-001, US-002 |
| Teacher name blank | Name blank if teacher number has no master record. | US-002, US-003 |
| Audit user name blank | Name blank if user has been removed from user master. | US-003 |
| Contract type description blank | Description blank if contract type code is not in the reference table. | US-003 |

---

## Considerations for Modernisation

1. Consider role-based access to separate HR staff and school administrators for contract viewing.
2. Store contract status as a maintained field for consistency.
3. Provide a print or export option for the contract list.
4. Add a date-range filter to identify contracts expiring soon.
5. Implement proactive expiry alerts for contracts approaching their end date.
6. Surface contract records within a broader teacher profile view.

---

*End of User Stories — STC524 Teacher Contract Enquiry*
