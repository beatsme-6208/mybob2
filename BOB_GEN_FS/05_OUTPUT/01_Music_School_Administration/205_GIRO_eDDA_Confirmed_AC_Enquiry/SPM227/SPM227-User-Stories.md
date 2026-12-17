# User Stories -- GIRO eDDA Confirmed A/C Enquiry

**Program:** SPM227 (Controller: SPM227CL)  
**Menu Entry:** S No 205 -- GIRO eDDA Confirmed A/C Enquiry

---

## Epic: eDDA Account Status Monitoring

### US-001 -- View eDDA Confirmed Accounts

**As a** school finance officer,  
**I want to** view all GIRO/eDDA accounts confirmed by the bank,  
**So that** I can verify which accounts have been successfully set up for electronic deduction.

**Acceptance Criteria:**
- I can access the enquiry from the menu without additional authentication
- The screen displays accounts confirmed through DBS IDEAL eDDA process
- I can page through results with Roll Up / Roll Down
- Display is read-only
- F3 exits to menu

---

## Notes

- No SGM580 authentication -- open to all users with menu access
- eDDA = electronic Direct Debit Authorisation (DBS bank integration via IDEAL system)
- Created February 2022 -- most recent in the GIRO enquiry family
- CLP structure identical to SPM758CL (GIRO Waiting Account Enquiry)
