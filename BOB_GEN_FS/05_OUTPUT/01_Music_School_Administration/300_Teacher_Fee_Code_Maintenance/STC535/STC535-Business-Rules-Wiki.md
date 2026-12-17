# Teacher Fee Code Maintenance -- Business Rules Wiki

**Program:** STC535  
**Menu Option:** Teacher Fee Code Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to maintain teacher fee codes that have progressed through the request (STC756) and confirmation (STC760) stages. It is the final stage in the fee code lifecycle and governs the applied payment rates for teachers.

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

### 3.1 Fee Code Maintenance

- Only fee code records that have been confirmed through STC760 are available for maintenance through this function.
- Fee code maintenance allows authorised staff to adjust the applied fee code details, effective dates, or related attributes.
- Changes made here directly affect the teacher's remuneration calculation for the relevant course or period.
- A fee code record must reference a valid teacher master record.

### 3.2 Fee Code Lifecycle

- Stage 1: Fee code request created -- STC756
- Stage 2: Fee code request confirmed -- STC760
- Stage 3: Fee code maintained -- STC535 (this function)

### 3.3 Record Maintenance

- Authorised users may amend confirmed fee code entries or view the history of fee code changes.
- Deletion of fee code records is subject to referential and historical constraints.

### 3.4 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Fee code maintenance is performed within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Fee Code Maintenance] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Fee Code Maintenance screen displayed]
    E --> F[List of confirmed fee codes shown]
    F --> G{User action}
    G -- Amend --> H[Modify fee code details]
    G -- View --> I[Display fee code record]
    G -- Delete --> J{Referential constraints met}
    J -- No --> K[Deletion blocked]
    J -- Yes --> L[Fee code record deleted]
    G -- Exit --> M[Return to menu]
    H --> N[Changes saved]
    N --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC535 | Main RPG program performing all screen and file I/O |
| STC760 | Teacher Fee Code Confirmation (previous stage) |
| STC756 | Teacher Fee Code Request (originating stage) |
| STC500 | Teacher Master File Maintenance (parent record required) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S298 | STC756 | Teacher Fee Code Request |
| S299 | STC760 | Teacher Fee Code Confirmation |

---

*Generated from source: BIBASSRC/SCSRC/STC535CL and STC535*
