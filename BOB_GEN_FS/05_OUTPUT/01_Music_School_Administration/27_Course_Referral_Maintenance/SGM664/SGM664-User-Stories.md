# Course Referral Maintenance
## User Stories

**Primary Program:** SGM664  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## US-001: Record a New Course-School Referral

**User Story:**  
As a school administrator, I want to record that a course is referred to a school from a specific date, so that the referral arrangement is tracked in the system.

**Acceptance Criteria:**  
- Given I open Course Referral Maintenance  
- When I enter a course code, school number, and effective date  
- And press Cmd07 or Cmd09  
- Then the system validates all fields and opens the referral maintenance sub-screen  
- And after I confirm the details in the sub-screen, the referral record is saved  

---

## US-002: Navigate Referral Records

**User Story:**  
As a school administrator, I want to browse through existing referral records using roll keys or search.

**Acceptance Criteria:**  
- Given I press Roll Up or Roll Down, the display moves to the next or previous referral record  
- Given I press Cmd04, the referral search popup opens  
- Given I press Cmd02, the school search popup opens  
- Given I press Cmd03, the course code search popup opens  

---

## Story Map

| Navigation | Maintenance |
|---|---|
| US-002 Navigate | US-001 Add referral |
