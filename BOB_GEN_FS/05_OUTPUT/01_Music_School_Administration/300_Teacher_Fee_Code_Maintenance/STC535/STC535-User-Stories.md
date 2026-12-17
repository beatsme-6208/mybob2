# Teacher Fee Code Maintenance -- User Stories

**Program:** STC535  
**Module:** School Administration (SCH)  

---

## Epic: Maintain Applied Teacher Fee Codes

As a school administrator, I need to maintain the confirmed fee codes applied to teachers so that teacher remuneration is accurate and up to date.

---

### US-001: Amend a Confirmed Fee Code Record

**As a** school administrator  
**I want to** amend a confirmed fee code record for a teacher  
**So that** any changes in applied rate or fee code attributes are reflected correctly

**Acceptance Criteria:**
- I can open the Teacher Fee Code Maintenance screen
- I can select a confirmed fee code record and modify its details
- The system saves the amendment immediately and confirms success

---

### US-002: View a Fee Code Record

**As a** school administrator  
**I want to** view the details of a confirmed fee code record  
**So that** I can verify the applied fee code and its history

**Acceptance Criteria:**
- I can select a confirmed fee code record for viewing
- All fields are displayed clearly
- No changes are made to the record when I view it

---

### US-003: Delete a Fee Code Record

**As a** school administrator  
**I want to** delete a fee code record that is no longer applicable  
**So that** the teacher's fee code list remains current and accurate

**Acceptance Criteria:**
- I can select a confirmed fee code record for deletion
- If the record has active references, the deletion is blocked and an informative message is displayed
- If no active references exist, the system deletes the record upon my confirmation

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff can maintain applied fee codes  
**So that** teacher payment data is protected from unauthorised changes

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC535CL*
