# User Stories -- GIRO Waiting Account Enquiry

**Program:** SPM758 (Controller: SPM758CL)  
**Menu Entry:** S No 204 -- GIRO Waiting Account Enquiry

---

## Epic: GIRO Account Status Monitoring

### US-001 -- View GIRO Waiting Accounts

**As a** school finance officer,  
**I want to** view all GIRO accounts currently in waiting status,  
**So that** I can monitor which accounts are pending bank confirmation.

**Acceptance Criteria:**
- I can access this enquiry from the menu without additional authentication prompts
- The screen shows GIRO accounts with type=1 (default) on first display
- I can page through results with Roll Up / Roll Down
- The display is read-only -- I cannot modify any record
- F3 exits back to the menu

---

### US-002 -- Filter by Account Type

**As a** school finance officer,  
**I want to** view GIRO waiting accounts by type,  
**So that** I can distinguish between different categories of waiting applications.

**Acceptance Criteria:**
- Default view starts with YTTYPE='1'
- User can change the type filter on screen
- Results update to show accounts of the selected type

---

## Notes

- No SGM580 authentication -- any user with menu access can run this enquiry
- Unusual for SPM family (most SPM programs require SGM580)
- Compare with SPM227 (eDDA confirmed) and SPM922 (payment submission) which share similar pattern
