# User Stories -- Manual Update eDDA GIRO Account

**Program:** SPM890 / SPM890CL
**Module:** School Payment Management

---

## US-01: Manually Correct an eDDA GIRO Account Record

**As a** school accounts officer,
**I want to** manually update an eDDA GIRO account record for a student in my school,
**So that** I can correct errors that cannot be fixed through the automatic upload process.

### Acceptance Criteria
- The system checks my authorisation before displaying the update screen.
- I can select and update eDDA GIRO account records for my school.
- Changes are saved immediately.

---

## US-02: Use Manual Update When Automatic Upload Is Not Available

**As a** school accounts officer,
**I want to** update eDDA GIRO accounts manually when the IDEAL return file cannot be processed,
**So that** student GIRO account statuses remain accurate even when the automated process fails.

### Acceptance Criteria
- The manual update function is available independently of the automatic upload (SPM887).
- I can update individual records as needed.

---

## US-03: Restrict Manual Update to Authorised Users

**As a** system administrator,
**I want to** ensure only authorised school payment users can manually update eDDA GIRO accounts,
**So that** GIRO account data integrity is protected.

### Acceptance Criteria
- Unauthorised users cannot access the manual update function.
- The system terminates immediately if authorisation fails.
