# Entity Relationship Diagram -- Print eDDA Payment Costing Summary

**Program:** SPM896 / SPM896CL | **Module:** School Payment Management

---

```mermaid
erDiagram
    EDDA_PAYMENT { string payment_ref PK; date payment_date; decimal cost_amount; string student_number FK }
    STUDENT_ACCOUNT { string student_number PK }

    STUDENT_ACCOUNT ||--o{ EDDA_PAYMENT : "has"
```

Report aggregates eDDA payment cost data between FRDAT1 and TODAT1.
