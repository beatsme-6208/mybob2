# ARR093 - Cashier Drawers Currently Open
## User Stories

**System:** Finance Application Systems
**Module:** Cashier Drawers Currently Open
**Program:** ARR093
**Document Version:** 1.0
**Generated:** December 2026

---

## Metadata

| Item | Value |
|---|---|
| Module | Cashier Drawers Currently Open |
| Menu | Finance Application Systems |
| Business Area | Finance / Cashiering Supervision |
| Primary Users | Finance Supervisor, Finance Manager |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 2 | ARR093 |

The screen (green-screen title: 'Cashier Drawers Currently Open') displays a scrollable list of all currently open cashier drawers.

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Menu access |
| Epic 2: Viewing Open Drawers | US-001, US-002 | Display and scroll drawer list |
| Epic 3: Drill-Down | US-003 | View drawer detail |
| Epic 4: Refresh | US-004 | Reload current state |

---

### US-001 - View All Open Cashier Drawers

**As a** Finance Supervisor,
**I want to** see a list of all cashier drawers currently open,
**so that** I can monitor cashiering activity in real time.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I select option 2 from the Finance menu, then all drawers with status Open are displayed in a scrollable list.
- Given no drawers are open, then the list is empty and a message indicates this.

**Business Rules Covered:** BR-001

**User Interface:** Cashier Drawers List screen (green-screen title: 'Cashier Drawers Currently Open')
- Mode: Display (read-only subfile)
- Fields: Cashier Number, Drawer Number, Store, Open Date, Open Time, Selection column
- Action keys: Cmd 01 = Return, Cmd 10 = Redisplay, Roll Up = Next page

### US-002 - Scroll Through Open Drawers

**As a** Finance Supervisor,
**I want to** scroll through the full list of open drawers,
**so that** I can see all drawers across all stores even when there are more than 14.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given more than 14 open drawers exist, when I press Roll Up, then the next 14 are loaded and displayed.

**Business Rules Covered:** BR-002

### US-003 - Drill Into a Drawer's Detail

**As a** Finance Supervisor,
**I want to** select an open drawer to view its transaction detail,
**so that** I can investigate a specific cashier's activity.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I enter 'I' next to a drawer and press Enter, then the cashier drawer detail screen (ARR063) opens for that drawer.
- Given I enter any character other than 'I', then it is cleared and no action is taken.

**Business Rules Covered:** BR-003

### US-004 - Refresh the Open Drawer List

**As a** Finance Supervisor,
**I want to** reload the list of open drawers,
**so that** I see the current state including any drawers opened or closed since I last loaded the screen.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd 10, then the program reloads all open drawer records and redisplays the updated list.

**Business Rules Covered:** BR-004

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No real-time refresh | List is static from load time | US-001 |
| Read-only | Cannot close drawers from this screen; use Force Close program | US-003 |

---

## Considerations for Modernisation

1. Replace with a live web dashboard for real-time cashier drawer monitoring.
2. Add filtering by store, cashier, or time range.
3. Enable supervisors to initiate a force-close action directly from the drawer list.
