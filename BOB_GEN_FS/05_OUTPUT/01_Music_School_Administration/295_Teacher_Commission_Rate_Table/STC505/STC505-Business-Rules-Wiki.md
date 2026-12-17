# Teacher Commission Rate Table -- Business Rules Wiki

**Program:** STC505  
**Menu Option:** Teacher Commission Rate Table  
**Module:** School Administration (SCH)  
**Minimum Access Level Required:** Level 1  

---

## 1. Purpose

This function allows authorised school administration staff to maintain the commission rate table entries for individual teachers. Commission rates define the financial remuneration a teacher earns, typically as a percentage or fixed rate per lesson or course delivered.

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

### 3.1 Commission Rate Records

- Each commission rate record is linked to a specific teacher master record.
- A teacher may have multiple commission rate entries (e.g. different rates for different courses or time periods).
- Commission rates are date- or rate-code-sensitive, allowing historical rates to be retained.
- A commission rate record cannot exist without a valid teacher master record.

### 3.2 Record Maintenance

- Authorised users may add new commission rate entries, amend existing entries, or delete entries that are no longer applicable.
- All amendments are applied immediately upon confirmation by the user.

### 3.3 School Context

- The school number context is supplied automatically from the user's session profile via SGM580.
- Commission rate tables are maintained within the school context of the logged-in user.

---

## 4. Process Flow

```mermaid
flowchart TD
    A[User launches Teacher Commission Rate Table] --> B[System checks user authority via SGM580]
    B --> C{Authorised}
    C -- No --> D[Session ends]
    C -- Yes --> E[Commission Rate Table screen displayed]
    E --> F{User action}
    F -- Add --> G[Enter new rate details]
    F -- Amend --> H[Select rate entry and modify]
    F -- Delete --> I[Confirm deletion]
    F -- Exit --> J[Return to menu]
    G --> K[Record saved]
    H --> K
    I --> K
    K --> E
```

---

## 5. Dependencies

| Component | Role |
|---|---|
| SGM580 | Authorisation check -- validates SCH module access, min level 1 |
| STC505 | Main RPG program performing all screen and file I/O |
| STC500 | Teacher Master File Maintenance (parent record required) |

---

## 6. Related Functions

| S No | Program | Description |
|---|---|---|
| S293 | STC500 | Teacher Master File Maintenance |
| S294 | STC508 | Teacher Qualification Maintenance |
| S296 | STC516 | Teacher Teaching Course |
| S298 | STC756 | Teacher Fee Code Request |

---

*Generated from source: BIBASSRC/SCSRC/STC505CL and STC505*
