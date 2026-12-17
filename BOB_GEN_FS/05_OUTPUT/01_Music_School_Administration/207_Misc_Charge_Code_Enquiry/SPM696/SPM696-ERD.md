# ERD -- Miscellaneous Charge Code Enquiry

**Program:** SPM696 (Controller: SPM696CL)
**Menu Entry:** S No 207 -- Miscellaneous Charge Code Enquiry

---

```mermaid
erDiagram
    MISC_CHARGE_CODE {
        decimal CHARGE_CODE PK
        decimal SCHOOL_NUMBER FK
        char CHARGE_DESCRIPTION
        decimal CHARGE_AMOUNT
        char STATUS
    }
    SCHOOL_MASTER {
        decimal SCHOOL_NUMBER PK
        char SCHOOL_NAME
    }
    MISC_CHARGE_CODE }o--|| SCHOOL_MASTER : "configured for"
```

---

| Entity | Business Name | Access |
|---|---|---|
| Misc Charge Code | Miscellaneous charge codes | Read-only |
| School Master | User's school via SGM580 INNBR | Chain |
