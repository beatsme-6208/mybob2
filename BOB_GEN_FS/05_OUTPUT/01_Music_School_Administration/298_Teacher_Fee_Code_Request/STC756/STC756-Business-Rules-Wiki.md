# Teacher Fee Code Request -- Business Rules Wiki

**Program:** STC756  
**Menu Option:** Teacher Fee Code Request  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to initiate fee code requests for teachers. A fee code request is the first stage in the process of assigning a fee code to a teacher -- the request is subsequently confirmed through STC760 and finally maintained through STC535.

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

### 3.1 Fee Code Request

- A fee code request is linked to a specific teacher master record.
- A teacher may have multiple fee code requests in progress at any time.
- A fee code request must be confirmed (STC760) before the fee code is applied.
- Once confirmed and maintained (STC535), the fee code governs the teacher's payment rate for the relevant course or period.
- A fee code request cannot exist without a valid teacher master record.

### 3.2 Request Lifecycle

- Stage 1: Fee code request created -- STC756 (this function)
- Stage 2: Fee code request confirmed -- STC760
- Stage 3: Fee code maintained -- STC535

### 3.3 Record Maintenance

- Authorised users may add new fee code requests, amend pending requests, or delete requests that are no longer required.
- Requests that have already been confirmed cannot be deleted or amended through this function.

### 3.4 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Fee code requests are maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Fee Code Request] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Teacher Fee Code Request screen displayed]
    E --> F{User action}
    F -- Add --> G[Enter new fee code request]
    F -- Amend --> H[Modify pending request]
    F -- Delete --> I{Request already confirmed}
    I -- Yes --> J[Deletion blocked]
    I -- No --> K[Request deleted]
    F -- Exit --> L[Return to menu]
    G --> M[Request saved]
    H --> M
    K --> M
    M --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC756 | Main RPG program performing all screen and file I/O |
| STC500 | Teacher Master File Maintenance (parent record required) |
| STC760 | Teacher Fee Code Confirmation (next stage) |
| STC535 | Teacher Fee Code Maintenance (final stage) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S299 | STC760 | Teacher Fee Code Confirmation |
| S300 | STC535 | Teacher Fee Code Maintenance |

---

*Generated from source: BIBASSRC/SCSRC/STC756CL and STC756*
