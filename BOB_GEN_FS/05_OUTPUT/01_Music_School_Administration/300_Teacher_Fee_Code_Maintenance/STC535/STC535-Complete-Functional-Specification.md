# Teacher Fee Code Maintenance -- Complete Functional Specification

**Program:** STC535 / STC535CL  
**Menu Option:** Teacher Fee Code Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Fee Code Maintenance is the final stage of the teacher fee code lifecycle. It allows authorised school administration staff to maintain confirmed fee codes, applying adjustments to the applied payment rates and attributes that govern teacher remuneration.

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC535CL) validates the user's authority through SGM580 before passing control to the RPG program STC535.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC535`

If authorisation fails, the program ends immediately.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) returned by SGM580 are passed to STC535 as the institution number context.

### 2.4 Main Program (STC535)

STC535 receives the institution number (INNBR) and displays the confirmed fee code records for the school. The user may amend fee code details, view history, or delete records subject to referential constraints.

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC535CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC535 called with INNBR |
| 5 | Confirmed fee code maintenance screen displayed |
| 6 | User amends or views fee code records |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. Only confirmed fee code records (approved via STC760) are available through this function.
4. Amendments to fee code details directly affect teacher remuneration calculations.
5. Deletion of fee code records is subject to referential and historical constraints.
6. All changes take effect immediately upon user confirmation.

---

## 6. Fee Code Lifecycle

| Stage | Program | Function |
|---|---|---|
| 1 | STC756 | Request raised |
| 2 | STC760 | Request confirmed |
| 3 | STC535 | Fee code maintained (this function) |

---

## 7. Dependencies

| Object | Type | Description |
|---|---|---|
| STC535CL | CLP | Wrapper -- handles authorisation and calls STC535 |
| STC535 | RPG | Main program -- screen I/O and maintenance logic |
| SGM580 | RPG | Authorisation service |
| STC760 | RPG | Fee Code Confirmation (previous stage) |
| STC756 | RPG | Fee Code Request (originating stage) |

---

## 8. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Delete with active references | Deletion blocked; error displayed |

---

*Generated from source: BIBASSRC/SCSRC/STC535CL*
