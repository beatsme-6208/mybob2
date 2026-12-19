# ARR093 - Cashier Drawers Currently Open
## Complete Functional Specification

**System:** Finance Application Systems
**Module:** Cashier Drawers Currently Open
**Program:** ARR093
**Source Library:** BIBASSRC/FASRC
**Document Version:** 1.0
**Generated:** December 2026

---

## 1. Module Overview

The Cashier Drawers Currently Open module provides a real-time enquiry screen for supervisors to view all cashier drawers currently in Open status. The module displays a scrollable subfile list and allows drill-down into individual drawer details via the ARR063 sub-program. No data is written or updated by this program.

| Item | Detail |
|---|---|
| Program | ARR093 |
| Display File | ARR093FM |
| Source Library | BIBASSRC/FASRC |
| Calling Menu | Finance Application Systems, Option 2 |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 2 | ARR093 |

---

## 3. Screen Description

### Cashier Drawers Currently Open (green-screen title: 'Cashier Drawers Currently Open')

Displays a subfile list of all open cashier drawers. Page size is 14 records.

| Field | Description |
|---|---|
| Selection | Enter 'I' to drill into drawer detail |
| Cashier Number | Unique number identifying the cashier |
| Drawer Number | Physical drawer number |
| Store / Location | Store code where the drawer is located |
| Open Date | Date the drawer was opened (DD/MM/YYYY) |
| Open Time | Time the drawer was opened |
| System Date | Current date displayed in screen header |

**Function Keys:**
| Key | Action |
|---|---|
| Cmd 01 | Return to menu |
| Cmd 10 | Redisplay / Refresh the list |
| Roll Up | Load next page of open drawers |

---

## 4. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | View All Open Cashier Drawers | P0 |
| US-002 | Scroll Through Open Drawers | P1 |
| US-003 | Drill Into a Drawer's Detail | P1 |
| US-004 | Refresh the Open Drawer List | P1 |

---

## 5. Business Rules

| Rule ID | Summary |
|---|---|
| BR-001 | All drawers with status Open are loaded into the subfile on entry |
| BR-002 | Roll Up loads the next page (14 records per page) |
| BR-003 | Only 'I' is a valid selection; other characters are cleared |
| BR-004 | Cmd 10 reloads the list from scratch |

---

## 6. Process Flow

```mermaid
flowchart TD
    A[Finance menu option 2] --> B[Load open drawers into subfile]
    B --> C[Display SCRN1 and SCRN2 subfile]
    C --> D{User action}
    D -- Cmd 01 --> E[Return to menu]
    D -- Cmd 10 --> B
    D -- Roll Up --> F[Load next page]
    F --> C
    D -- Enter I selection --> G[Call ARR063 with cashier and drawer info]
    G --> C
    D -- Invalid selection --> H[Clear selection field]
    H --> C
```

---

## 7. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| ARCSHR | Cashier Master file | Available (FASRC) |
| ARDETL | Cashier Detail file | Available (FASRC) |
| MENUCTL | Menu control file | Available (CTLSRC) |
| ARR063 | Cashier drawer detail inquiry | Available (FASRC) |
| DATE10 | System date retrieval | Available (CTLSRC) |

---

## 8. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| No real-time refresh | List is static from load time; Cmd 10 required to refresh | US-001 |
| Read-only | Cannot close drawers; use Force Close program (ARR109) | US-003 |

---

## 9. Considerations for Modernisation

1. Replace with a live web dashboard for real-time cashier drawer monitoring.
2. Add filtering by store, cashier, or time range.
3. Enable supervisors to initiate a force-close action directly from the drawer list.
