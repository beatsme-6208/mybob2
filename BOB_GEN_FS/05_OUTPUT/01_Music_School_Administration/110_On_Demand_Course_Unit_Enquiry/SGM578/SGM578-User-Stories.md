# SGM578 — On Demand Course Unit Enquiry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with school-level authority who browses On Demand course unit data |

---

### US-001: View On Demand Course Unit Details in Read-Only Mode

**As a** School Administrator,
**I want to** open the On Demand Course Unit Enquiry screen,
**So that** I can review the details of a course unit without risk of accidental changes.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with school authority at minimum level 1
- RTVUSRPRF is called to retrieve the user's group profile before the authority check
- The SGM578 screen displays course unit details
- No data can be updated from this screen (read-only)
- The user can exit the screen at any time

---

### US-002: Search or Navigate Course Unit Records

**As a** School Administrator,
**I want to** browse or search for a specific On Demand course unit,
**So that** I can locate course unit information relevant to my task.

**Acceptance Criteria:**
- The CRSU parameter allows pre-selection of a specific course unit on entry
- The user can navigate course unit records within the SGM578 screen
- Results are filtered based on the school code associated with the user's authority
- The enquiry is read-only; navigation does not modify any records
