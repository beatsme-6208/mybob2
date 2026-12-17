# Teacher Fee Code Confirmation -- Business Rules Wiki

**Program:** STC760  
**Menu Option:** Teacher Fee Code Confirmation  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to confirm teacher fee code requests that have been raised through STC756. Confirmation is the second stage of the fee code process -- it approves a pending fee code request and advances it to the maintenance stage (STC535).

---

## 2. Access Control

| Rule | Detail |
|---|---|
| Authority check | Performed before screen is displayed |
| Module | SCH (School Administration) |
| Minimum level | Level 1 |
| Outcome if unauthorised | Session ends immediately; no screen is shown |

---

## 3. Business Rules

### 3.1 Fee Code Confirmation

- Only fee code requests in a pending status (created via STC756) may be confirmed through this function.
- Confirmation changes the status of the fee code request from pending to confirmed.
- Once confirmed, the fee code request is available for further maintenance through STC535.
- A fee code request must reference a valid teacher master record.

### 3.2 Confirmation Lifecycle

- Stage 1: Fee code request created -- STC756
- Stage 2: Fee code request confirmed -- STC760 (this function)
- Stage 3: Fee code maintained -- STC535

### 3.3 Record Maintenance

- Authorised users may confirm pending fee code requests or view existing confirmed requests.
- Confirmed requests that have been further processed through STC535 may not be reversed through this function.

### 3.4 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Fee code confirmations are processed within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Fee Code Confirmation] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Fee Code Confirmation screen displayed]
    E --> F[List of pending fee code requests shown]
    F --> G{User selects request}
    G -- Confirm --> H[Request status changed to confirmed]
    G -- Exit --> I[Return to menu]
    H --> J[Confirmed request available for STC535]
    J --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC760 | Main RPG program performing all screen and file I/O |
| STC756 | Teacher Fee Code Request (previous stage) |
| STC535 | Teacher Fee Code Maintenance (next stage) |
| STC500 | Teacher Master File Maintenance (parent record required) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S298 | STC756 | Teacher Fee Code Request |
| S300 | STC535 | Teacher Fee Code Maintenance |

---

*Generated from source: BIBASSRC/SCSRC/STC760CL and STC760*
