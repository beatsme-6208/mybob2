# User Stories -- Bank Address Detail Maintenance

**Program:** BNK528 / BNK528CL
**Module:** Finance / Banking

---

## US-01: Maintain Bank Address Details

**As a** bank administration user,
**I want to** add, change, or delete bank address details,
**So that** the system holds accurate address information for each bank.

### Acceptance Criteria
- System validates me as an authorised bank user (CMD='7') before displaying the maintenance screen.
- I can view, add, change, and delete bank address records.

---

## US-02: Restrict Access to Authorised Bank Users

**As a** system administrator,
**I want to** ensure only registered bank users can access this maintenance,
**So that** bank address data is protected.

### Acceptance Criteria
- Unauthorised users (CMD not '7') cannot access this function.
