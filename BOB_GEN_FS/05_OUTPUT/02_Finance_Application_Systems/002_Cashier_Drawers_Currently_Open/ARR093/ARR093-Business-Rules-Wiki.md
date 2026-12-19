# ARR093 - Cashier Drawers Currently Open
## Business Rules Wiki

**System:** Finance Application Systems
**Module:** Cashier Drawers Currently Open
**Program:** ARR093
**Source Library:** BIBASSRC/FASRC
**Document Version:** 1.0
**Generated:** December 2026

---

## 1. System Overview

This module displays a scrollable list of all cashier drawers that are currently open at the time of inquiry. It allows a supervisor to select an open drawer and invoke the cashier drawer inquiry sub-program (ARR063) to view its detail. The module is a real-time enquiry tool — no updates are made to any file within this program itself.

| Program | Type | Purpose |
|---|---|---|
| ARR093 | RPG (OPM) | Display all currently open cashier drawers in a subfile |
| ARR093FM | DSPF | Display file - subfile list and prompt screens |
| ARR063 | RPG | Cashier drawer detail inquiry (called on selection) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| Finance Application Systems | 2 | ARR093 |

---

## 3. User Stories Summary

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View All Open Cashier Drawers | P0 | BR-001 |
| US-002 | Scroll Through Open Drawers | P1 | BR-002 |
| US-003 | Drill Into a Drawer's Detail | P1 | BR-003 |
| US-004 | Refresh the Open Drawer List | P1 | BR-004 |

---

## 4. Business Rules

### BR-001 - Display Open Drawers
On entry, the program reads all cashier drawer records with status Open and loads them into a scrollable subfile list. The list shows each drawer's cashier number, drawer number, store/location, and open date/time.

### BR-002 - Scroll Through the List
The user may press Roll Up to load the next page of open drawers. The subfile page size is 14 records. If fewer than 14 open drawers exist, only those are shown.

### BR-003 - Drill Into Drawer Detail
The user enters 'I' in the selection column next to a drawer and presses Enter. The program calls ARR063, passing the cashier number, status, drawer number, and store/location. Only 'I' (Inquiry) is a valid selection; any other character is cleared and the screen redisplayed.

### BR-004 - Refresh the List
Pressing Cmd 10 reloads the open drawer list from scratch, refreshing the display to show any drawers that have opened or closed since the last load.

---

## 5. Process Flow

1. User accesses the screen from Finance menu option 2.
2. Program reads all open drawer records from the Cashier Detail file and loads them into the subfile.
3. Screen SCRN1 (prompt) and SCRN2 (subfile rows) are displayed.
4. User may scroll with Roll Up to see more open drawers.
5. User enters 'I' next to a drawer and presses Enter to drill into ARR063 for detail.
6. User presses Cmd 10 to refresh the list.
7. User presses Cmd 01 to exit.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Selection must be I | Any character other than 'I' entered | Character is cleared; row re-displayed; no action taken |

---

## 7. Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| View open drawers | Finance menu access | No additional security beyond menu access |
| Drill into drawer detail | Finance menu access | ARR063 called as sub-program |

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Cashier Number | Unique number identifying the cashier | Display only |
| Drawer Number | Physical drawer number assigned to the cashier | Display only |
| Store / Location | Store code where the drawer is located | Display only |
| Open Date | Date the drawer was opened | Displayed in DD/MM/YYYY format |
| Open Time | Time the drawer was opened | Display only |
| Status | O = Open (only open drawers are shown) | Filter condition |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| (No error messages defined in source) | Invalid selections are silently cleared |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| ARCSHR | Cashier Master file | Available (FASRC) |
| ARDETL | Cashier Detail transactions file | Available (FASRC) |
| MENUCTL | Menu control file | Available (CTLSRC) |
| ARR063 | Cashier drawer detail inquiry | Available (FASRC) |
| DATE10 | System date retrieval | Available (CTLSRC) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Read-only display | This program does not close drawers; use ARR109 for force-close | US-001 |
| No automatic refresh | The list is static from load time; use Cmd 10 to refresh | US-001 |

---

## 12. Considerations for Modernisation

1. Replace subfile-based list with a real-time web dashboard showing open drawers.
2. Add auto-refresh capability so supervisors see drawer status updates without manual refresh.
3. Add filtering by store or cashier name for large-scale deployments.
