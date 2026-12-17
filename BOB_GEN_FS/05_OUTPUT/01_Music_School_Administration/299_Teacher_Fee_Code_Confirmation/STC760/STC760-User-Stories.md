# Teacher Fee Code Confirmation -- User Stories

**Program:** STC760  
**Module:** School Administration (SCH)  

---

## Epic: Confirm Teacher Fee Code Requests

As a school administrator, I need to confirm pending teacher fee code requests so that they are approved and can be applied to teacher remuneration through the maintenance stage.

---

### US-001: Confirm a Pending Fee Code Request

**As a** school administrator  
**I want to** confirm a teacher's pending fee code request  
**So that** the fee code is approved and can be applied

**Acceptance Criteria:**
- I can open the Teacher Fee Code Confirmation screen
- Pending fee code requests are listed for review
- I can select and confirm a request
- The request status changes to confirmed and is available for maintenance via STC535

---

### US-002: View Pending Fee Code Requests

**As a** school administrator  
**I want to** view all pending fee code requests  
**So that** I can review which requests are awaiting confirmation

**Acceptance Criteria:**
- The screen displays all pending fee code requests for the school
- I can view the details of each request before confirming
- No data is changed when I view a request

---

### US-003: Identify Requests with No Pending Items

**As a** school administrator  
**I want to** see when there are no pending requests awaiting confirmation  
**So that** I know no action is required at this time

**Acceptance Criteria:**
- If there are no pending requests, the screen displays an empty list or an informative message
- The system does not generate an error when no requests exist

---

### US-004: Authorisation Enforcement

**As a** system administrator  
**I want to** ensure only authorised staff can confirm fee code requests  
**So that** teacher payment approvals are controlled

**Acceptance Criteria:**
- Unauthorised users are returned to the menu without seeing any data
- Users with School Administration Level 1 or above can access this screen

---

*Generated from source: BIBASSRC/SCSRC/STC760CL*
