# Teacher Teaching School Course -- Complete Functional Specification

**Program:** STC503 / STC503CL  
**Menu Option:** Teacher Teaching School Course  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Teaching School Course is an interactive screen-based function that maintains school-specific teacher-course assignments. It provides full CRUD capability for records that define which teacher delivers which course at which school location, providing a more granular level of assignment than the general teacher-course function (STC516).

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC503CL) validates the user's authority through SGM580 before passing control to the RPG program STC503.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC503`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC503 as the institution number context.

### 2.4 Main Program (STC503)

STC503 receives the institution number (INNBR) and displays the school-specific teacher-course assignment screen. The user may browse, add, amend, or delete assignments for any teacher within their school context.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC503CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC503 called with INNBR |
| 5 | Teacher-school-course maintenance screen displayed |
| 6 | User performs maintenance actions |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. School-course assignments are always linked to a valid teacher master record (STC500).
4. This function refines the general course assignment from STC516 to a specific school location.
5. A teacher may be assigned to courses at multiple schools.
6. All changes take effect immediately upon user confirmation.

---

## 6. Dependencies

| Object | Type | Description |
|---|---|---|
| STC503CL | CLP | Wrapper -- handles authorisation and calls STC503 |
| STC503 | RPG | Main program -- screen I/O and file maintenance |
| SGM580 | RPG | Authorisation service |
| STC500 | RPG | Teacher master (parent record) |
| STC516 | RPG | Teacher Teaching Course (general course authorisation) |

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Duplicate assignment | System prevents add; error displayed |

---

*Generated from source: BIBASSRC/SCSRC/STC503CL*
