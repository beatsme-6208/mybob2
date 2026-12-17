# Complete Functional Specification -- GIRO Class Record Changed Enquiry

**Program:** SPM974 / SPM974CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM974CL] --> B[SGM580 auth]
    B --> C{Authorised} -->|No| Z[End]
    C -->|Yes| D[Launch interactive enquiry via SPM974 no params]
    D --> Z2[End on user exit]
```

## Programs
SPM974CL (entry), SGM580 (auth), SPM974 (interactive GIRO class record changed enquiry, no parameters).

**Note:** SPM974 is called with no parameters -- the program manages its own context internally.
## Authorisation: SGM580 | SCH | Level 1
