# Teacher Commission Rate Table -- User Stories

**Program:** STC505  
**Module:** School Administration (SCH)  

---

## Epic: Maintain Teacher Commission Rate Records

As a school administrator, I need to manage the commission rates applicable to each teacher so that remuneration is calculated correctly.

---

### US-001: Add a New Commission Rate Entry

**As a** school administrator  
**I want to** record a new commission rate for a teacher  
**So that** the teacher's payment rate is defined in the system

**Acceptance Criteria:**
- I can open the Teacher Commission Rate Table screen
- I can select a teacher and enter rate details (rate code, rate value, effective period)
- The system saves the entry and confirms success

---

### US-002: Amend an Existing Commission Rate Entry

**As a** school administrator  
**I want to** update an existing commission rate entry  
**So that** changes in a teacher's agreed rate are recorded

**Acceptance Criteria:**
- I can select an existing rate entry and modify its details
- The system saves the updated entry immediately upon confirmation

---

### US-003: Delete a Commission Rate Entry

**As a** school administrator  
**I want to** remove a commission rate entry that is no longer applicable  
**So that** outdated rates are not used in remuneration calculations

**Acceptance Criteria:**
- I can select a rate entry for deletion
- The system confirms the deletion and removes the record

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff access this function  
**So that** commission rate data is protected from unauthorised changes

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC505CL*
