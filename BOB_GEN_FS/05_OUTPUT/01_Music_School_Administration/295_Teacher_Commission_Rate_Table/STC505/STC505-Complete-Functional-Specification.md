# Teacher Commission Rate Table -- Complete Functional Specification

**Program:** STC505 / STC505CL  
**Menu Option:** Teacher Commission Rate Table  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Commission Rate Table is an interactive screen-based function providing full CRUD capability over commission rate entries for individual teachers. Commission rates define the financial remuneration a teacher earns per course or lesson delivered.

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC505CL) validates the user's authority through SGM580 before passing control to the RPG program STC505.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC505`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC505 as the institution number context.

### 2.4 Main Program (STC505)

STC505 receives the institution number (INNBR) and displays the commission rate table maintenance screen. The user may browse, add, amend, or delete rate entries for any teacher within their school context.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC505CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC505 called with INNBR |
| 5 | Commission rate table maintenance screen displayed |
| 6 | User performs maintenance actions |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. Commission rate records are always linked to a specific teacher master record (STC500).
4. A teacher may have multiple rate entries (e.g. different rates for different courses or periods).
5. All changes take effect immediately upon user confirmation.

---

## 6. Dependencies

| Object | Type | Description |
|---|---|---|
| STC505CL | CLP | Wrapper -- handles authorisation and calls STC505 |
| STC505 | RPG | Main program -- screen I/O and file maintenance |
| SGM580 | RPG | Authorisation service |
| STC500 | RPG | Teacher master (parent record) |

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Teacher master not found | Rate entry add blocked; error displayed |

---

*Generated from source: BIBASSRC/SCSRC/STC505CL*
