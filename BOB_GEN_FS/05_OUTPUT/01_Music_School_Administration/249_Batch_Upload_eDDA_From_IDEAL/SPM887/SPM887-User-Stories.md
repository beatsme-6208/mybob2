# User Stories -- Batch Upload eDDA From IDEAL

**Program:** SPM887 / SPM887CL
**Module:** School Payment Management

---

## US-01: Process the IDEAL eDDA Return File

**As a** school accounts officer,
**I want to** upload and process the eDDA return file received from the IDEAL bank system,
**So that** the system is updated with the latest electronic Direct Debit Authorisation records from the bank.

### Acceptance Criteria
- I can enter the eDDA creation date from the IDEAL return file on the input screen.
- After confirming, the system processes the eDDA records for that date.
- Processing completes interactively without submitting a background job.

---

## US-02: Cancel Without Processing

**As a** school accounts officer,
**I want to** exit the eDDA upload screen without processing,
**So that** I can cancel if I entered the wrong date or the return file is not ready.

### Acceptance Criteria
- Cancelling at the input screen exits without processing any records.
- No data is changed when the user cancels.
