# SST500 — Student/Household Maintenance: Entity Relationship Diagram

```mermaid
erDiagram
    STUDENT {
        string StudentNumber PK
        string MemberNumber FK
        string FirstName
        string LastName
        date DateOfBirth
        string Gender
        string Status
        string CompanyNumber FK
    }
    HOUSEHOLD {
        string MemberNumber PK
        string HouseholdName
        string Address
        string PostalCode
        string ContactNumber
        string EmailAddress
    }
    MARKETING_CONTACT {
        string ContactId PK
        string MemberNumber FK
        string SourceCode
        string CampaignCode
    }
    EMPLOYEE {
        string EmployeeId PK
        string Name
        string LoginId
    }
    SYSTEM_OPTIONS {
        string OptionKey PK
        string OptionValue
    }
    COMPANY {
        string CompanyNumber PK
        string CompanyName
    }

    HOUSEHOLD ||--o{ STUDENT : "contains"
    HOUSEHOLD ||--o{ MARKETING_CONTACT : "linked to"
    COMPANY ||--o{ STUDENT : "enrolled under"
```
