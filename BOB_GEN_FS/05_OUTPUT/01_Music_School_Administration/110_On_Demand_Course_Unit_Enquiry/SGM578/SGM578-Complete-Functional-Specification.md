# SGM578 — On Demand Course Unit Enquiry
## Complete Functional Specification

---

## 1. Executive Summary

The On Demand Course Unit Enquiry module (SGM578) provides a read-only interactive screen for authorised school administrators to browse On Demand course unit records. The CLP retrieves the user's group profile via RTVUSRPRF, validates authority through SGM580, then displays the SGM578 enquiry screen. No data modifications are permitted.

---

## 2. Module Identity

| Item | Detail |
|---|---|
| Module ID | S110 |
| Primary Program | SGM578CL |
| Interactive Program | SGM578 |
| Menu Title | On Demand Course Unit Enquiry |
| Program Type | Interactive CLP + RPG (read-only enquiry) |
| Auth | SGM580 (SCH, min level 1, PRGNM='SGM578') |
| Extra Parameters | GRP (10A group profile), CRSU (8A course unit) |

---

## 3. Source Files Inventory

| File | Description | Location |
|---|---|---|
| SGM578CL | CL controller program | 01_SOURCE_FILE\ |
| SGM578 | Interactive course unit enquiry RPG | BIBASSRC/SCSRC |

**AS/400 Downloads:** None. All source files were already staged locally.

---

## 4. How to Access

1. Log on with school-level authority (minimum level 1).
2. Navigate to the On Demand Course menu.
3. Select "On Demand Course Unit Enquiry".
4. RTVUSRPRF retrieves the group profile; SGM580 validates authority; SGM578 screen is displayed.

---

## 5. Process Flow

```mermaid
flowchart TD
    A[User Selects On Demand Course Unit Enquiry] --> B[RTVUSRPRF - Get Group Profile]
    B --> C[SGM580 Authority Check]
    C --> D{Authorised}
    D --> |No| E[Exit]
    D --> |Yes| F[Display SGM578 Enquiry Screen]
    F --> G[User Browses Course Unit Data]
    G --> H[User Exits]
    H --> I[End]
```

![Process Flow](diagrams/fig1_process_flow.jpg)

---

## 6. Screen Descriptions

| Screen | Program | Description |
|---|---|---|
| SGM578 | SGM578 (RPG) | Read-only display of On Demand course unit details |

**Notes:**
- Read-only enquiry - no data can be modified
- CRSU parameter pre-selects a course unit on entry

---

## 7. Component Diagram

```mermaid
flowchart LR
    SGM578CL --> RTVUSRPRF
    SGM578CL --> SGM580
    SGM578CL --> SGM578
```

![Component Graph](diagrams/fig2_component_graph.jpg)

---

## 8. Business Rules

| Rule | Summary | Wiki Reference |
|---|---|---|
| BR-001 | RTVUSRPRF retrieves group profile (GRP) before authority check | Business Rules Wiki BR-001 |
| BR-002 | SGM580 validates authority (SCH, min level 1) | Business Rules Wiki BR-002 |
| BR-003 | GRP and CRSU are additional parameters | Business Rules Wiki BR-003 |
| BR-004 | Enquiry is read-only; no data updates permitted | Business Rules Wiki BR-004 |
| BR-005 | SGM578 displays On Demand course unit details | Business Rules Wiki BR-005 |
| BR-006 | CRSU allows pre-selection of a course unit on entry | Business Rules Wiki BR-006 |

---

## 9. User Stories

| Story ID | Title | Priority |
|---|---|---|
| US-001 | View On Demand Course Unit Details in Read-Only Mode | High |
| US-002 | Search or Navigate Course Unit Records | Medium |

---

## 10. Validation Rules

| Field | Rule |
|---|---|
| User Authority | SGM580 validates school code and minimum level 1 |
| GRP | Group profile retrieved from user profile via RTVUSRPRF |
| CRSU | 8-character course unit code; optional pre-selection |

---

## 11. External Dependencies

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Authority check | Available (CTLSRC) |
| SGM578 | Interactive course unit enquiry screen | Available (SCSRC) |
| RTVUSRPRF | Retrieve user profile group | IBM i system command |

---

## 12. Modification History

| Date | Author | Change |
|---|---|---|
| Not recorded | Not recorded | Initial creation |

---

## 13. Data Entities Affected

| Entity | Operation |
|---|---|
| On Demand Course Unit | Read-only display |

---

## 14. Known Gaps

- Full screen field details of SGM578 not confirmed from staged source.
- Role of GRP parameter in enquiry display logic not fully traced.

---

## 15. Appendix A: Dependency Availability

| Program | Library | Status |
|---|---|---|
| SGM580 | CTLSRC | Available (CTLSRC) |
| SGM578 | SCSRC | Available |
| RTVUSRPRF | IBM i System | IBM i system command |
