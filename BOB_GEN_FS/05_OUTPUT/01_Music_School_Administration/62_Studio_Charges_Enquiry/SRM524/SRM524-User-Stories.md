# User Stories: Studio Charges Enquiry

**Module:** Studio Charges Enquiry
**Primary Program:** SRM524 (no CL — direct call)
**Menu Option S No:** 62

---

## US-SRM524-001: Browse Studio Occupancy Charges

**As a** School user,
**I want to** view a list of Studio Occupancy records with associated charge amounts, studio details, and class information,
**So that** I can review charges applied to studio bookings.

**Acceptance Criteria:**
- A scrollable subfile of studio occupancy records is displayed.
- Each row shows studio information, class details, course unit, charge amount, and payment status.
- The user can scroll through pages using Roll keys.

---

## US-SRM524-002: Toggle Display Columns

**As a** School user,
**I want to** press command keys to switch between different column views of the occupancy data,
**So that** I can see different aspects of the charges depending on my current need.

**Acceptance Criteria:**
- Pressing Cmd 1, 2, or 3 switches the displayed columns.
- The active view changes to show different groupings of data (e.g., booking details vs. payment details vs. date information).

---

## US-SRM524-003: View Charge Detail

**As a** School user,
**I want to** enter I next to an occupancy record to view its full booking charge detail,
**So that** I can see all criteria and rates applied to that booking.

**Acceptance Criteria:**
- Entering I on a row opens SRM510 showing full charge detail.
- After viewing, the user is returned to the subfile.

---

## US-SRM524-004: Access Control

**As a** system administrator,
**I want to** ensure access is controlled at the menu level,
**So that** only authorised users reach this screen.

**Acceptance Criteria:**
- No SGM580 authentication call is made — access is menu-level only.
- The user's identity is established from the MENUPRF system profile.
