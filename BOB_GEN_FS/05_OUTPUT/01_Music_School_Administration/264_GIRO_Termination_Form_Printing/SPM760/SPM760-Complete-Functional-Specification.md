# Complete Functional Specification -- GIRO Termination Form Printing

**Program:** SPM760 / SPM760CL | **Module:** School Payment Management | **Version:** 1.0

## Functional Flow

```mermaid
flowchart TD
    A[Invoke SPM760CL] --> B[SGM580 auth]
    B --> C{Authorised}
    C -->|No| Z[End]
    C -->|Yes| D[Display GIRO termination subfile via SPM760]
    D --> Z2[End - SPM760 calls SPM761CL per selection]
```

## Programs

| Program | Role |
|---|---|
| SPM760CL | Entry point |
| SGM580 | Authorisation |
| SPM760 | GIRO termination subfile selection |
| SPM761CL | Prints individual GIRO termination form |

## Authorisation: SGM580 | SCH | Level 1
