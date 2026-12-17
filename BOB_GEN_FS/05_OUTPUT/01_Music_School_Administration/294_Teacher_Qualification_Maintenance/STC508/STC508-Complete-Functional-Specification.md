# Teacher Qualification Maintenance -- Complete Functional Specification

**Program:** STC508 / STC508CL  
**Menu Option:** Teacher Qualification Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Qualification Maintenance is an interactive screen-based function that provides full CRUD capability over qualification records associated with individual teachers. It enables the school to maintain an accurate record of each teacher's credentials and certifications.

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC508CL) validates the user's authority through SGM580 before passing control to the RPG program STC508.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC508`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC508 as the institution number context.

### 2.4 Main Program (STC508)

STC508 receives the institution number (INNBR) and displays the qualification maintenance screen. The user may browse, add, amend, or delete qualification records for any teacher within their school context.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC508CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC508 called with INNBR |
| 5 | Qualification maintenance screen displayed |
| 6 | User performs maintenance actions |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. Qualification records are always linked to a specific teacher master record (STC500).
4. A teacher may hold multiple qualifications.
5. All changes take effect immediately upon user confirmation.

---

## 6. Dependencies

| Object | Type | Description |
|---|---|---|
| STC508CL | CLP | Wrapper -- handles authorisation and calls STC508 |
| STC508 | RPG | Main program -- screen I/O and file maintenance |
| SGM580 | RPG | Authorisation service |
| STC500 | RPG | Teacher master (parent record) |

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Teacher master not found | Qualification add blocked; error displayed |

---

*Generated from source: BIBASSRC/SCSRC/STC508CL*
