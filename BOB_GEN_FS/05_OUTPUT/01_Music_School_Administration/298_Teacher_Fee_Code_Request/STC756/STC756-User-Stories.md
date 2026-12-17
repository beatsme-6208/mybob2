# Teacher Fee Code Request -- User Stories

**Program:** STC756  
**Module:** School Administration (SCH)  

---

## Epic: Raise Teacher Fee Code Requests

As a school administrator, I need to initiate fee code requests for teachers so that their payment rates can be formally approved and applied through the fee code process.

---

### US-001: Raise a New Fee Code Request

**As a** school administrator  
**I want to** raise a fee code request for a teacher  
**So that** the request can be reviewed and confirmed through the approval process

**Acceptance Criteria:**
- I can open the Teacher Fee Code Request screen
- I can select a teacher and enter the fee code request details
- The system saves the request with a pending status and confirms success

---

### US-002: Amend a Pending Fee Code Request

**As a** school administrator  
**I want to** amend a fee code request that is still pending  
**So that** I can correct any errors before the request is confirmed

**Acceptance Criteria:**
- I can select a pending request and modify the relevant details
- The system saves the update immediately upon confirmation

---

### US-003: Delete a Pending Fee Code Request

**As a** school administrator  
**I want to** delete a fee code request that is no longer needed  
**So that** unnecessary requests are removed from the system

**Acceptance Criteria:**
- I can select a pending request for deletion
- The system confirms the deletion and removes the request
- Requests that have already been confirmed cannot be deleted through this screen

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff can raise fee code requests  
**So that** teacher payment data is protected

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC756CL*
