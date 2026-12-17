# Teacher Master File Maintenance -- Complete Functional Specification

**Program:** STC500 / STC500CL  
**Menu Option:** Teacher Master File Maintenance  
**Module:** School Administration (SCH)  
**Minimum Access Level:** Level 1  
**Document Version:** 1.0  

---

## 1. Overview

Teacher Master File Maintenance is an interactive screen-based function that provides full create, read, update, and delete (CRUD) capability over teacher master records. It is the foundational function for teacher administration -- all other teacher-specific functions depend on a valid teacher master record existing in the system.

---

## 2. Functional Description

### 2.1 Invocation

The function is invoked from a system menu. The CLP wrapper (STC500CL) first validates the user's authority through SGM580 before passing control to the RPG program STC500.

### 2.2 Authorisation

The authorisation service (SGM580) is called with:
- Module: `SCH` (School Administration)
- Minimum level: `1`
- Program name: `STC500`

If authorisation fails (cancel code is not `OK`), the program ends immediately and the user is returned to the menu.

### 2.3 Session Context

The school number (STRNUM) and special level (SPELVL) are returned by SGM580 and passed to STC500. These values determine the school context within which teacher records are displayed and maintained.

### 2.4 Main Program (STC500)

STC500 receives the institution number (INNBR) and displays the teacher master file maintenance screen. The user may:
- Browse existing teacher records
- Add a new teacher record
- Amend an existing teacher record
- Delete a teacher record (subject to referential constraints)
- Exit to the calling menu

---

## 3. Input Parameters

| Parameter | Type | Length | Description |
|---|---|---|---|
| INNBR | Decimal | 5 | Institution number -- identifies the school context |

---

## 4. Screen Flow

| Step | Description |
|---|---|
| 1 | STC500CL invoked from menu |
| 2 | SGM580 called -- user authority verified |
| 3 | If unauthorised -- end program |
| 4 | STC500 called with INNBR |
| 5 | Teacher master maintenance screen displayed |
| 6 | User performs maintenance actions |
| 7 | User exits -- control returns to menu |

---

## 5. Business Rules

1. The authorisation check is mandatory and occurs before any screen is presented.
2. Only users with School Administration module access at Level 1 or above may use this function.
3. The school context is automatically established from the user's session -- the user does not manually enter a school number.
4. Teacher records are uniquely identified within the system.
5. Referential integrity prevents deletion of teachers with active linked records.
6. All changes take effect immediately upon user confirmation.

---

## 6. Dependencies

| Object | Type | Description |
|---|---|---|
| STC500CL | CLP | Wrapper -- handles authorisation and calls STC500 |
| STC500 | RPG | Main program -- screen I/O and file maintenance |
| SGM580 | RPG | Authorisation service |
| Teacher Master File | Database file | Primary file maintained by this function |

---

## 7. Error Handling

| Condition | Behaviour |
|---|---|
| Unauthorised user | Program ends; user returned to menu |
| Duplicate teacher record | System prevents add; error message displayed |
| Delete with active links | Deletion blocked; error message displayed |

---

## 8. Modification History

| Date | Author | Description |
|---|---|---|
| (original) | Development team | Initial implementation |

---

*Generated from source: BIBASSRC/SCSRC/STC500CL*
