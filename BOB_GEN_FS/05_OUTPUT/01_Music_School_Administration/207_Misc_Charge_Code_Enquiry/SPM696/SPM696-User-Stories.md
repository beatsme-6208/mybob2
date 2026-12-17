# User Stories -- Miscellaneous Charge Code Enquiry

**Program:** SPM696 (Controller: SPM696CL)
**Menu Entry:** S No 207 -- Miscellaneous Charge Code Enquiry

---

## US-001 -- View Miscellaneous Charge Codes

**As a** school administrator,
**I want to** view the miscellaneous charge codes set up for my school,
**So that** I can verify available charge codes before applying them to student accounts.

**Acceptance Criteria:**
- Must be authenticated via SGM580 (SCH group, level 1+)
- If not authorised, program exits without displaying data
- Shows charge codes scoped to the authenticated user's school (INNBR)
- Read-only display; F3 to exit
