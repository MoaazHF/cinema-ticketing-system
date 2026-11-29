# cinema-ticketing-system

## Schema

```mermaid
erDiagram
    MOVIES ||--o{ TICKETS : "is sold as"
    CUSTOMERS ||--o{ TICKETS : buys
    TICKETS ||--o{ TICKETS_LOG : "is logged in"

    MOVIES {
        NUMBER movieid PK
        VARCHAR2 title "NOT NULL"
        VARCHAR2 genre "NOT NULL"
        NUMBER ticketprice "NUMBER(10,2), > 0"
        NUMBER showcapacity "> 0, seats per show"
    }
    CUSTOMERS {
        NUMBER customerid PK
        VARCHAR2 name "NOT NULL"
        VARCHAR2 phone "NOT NULL, UNIQUE"
    }
    TICKETS {
        NUMBER ticketid PK
        NUMBER movieid FK
        NUMBER customerid FK
        DATE showdate "date and time of the show"
        NUMBER price "NUMBER(10,2), copied from ticketprice"
        VARCHAR2 status "VALID, USED or CANCELLED"
    }
    TICKETS_LOG {
        NUMBER logid PK
        NUMBER ticketid "ticket that changed"
        VARCHAR2 actiontype "INSERT or UPDATE"
        TIMESTAMP actiontime "DEFAULT SYSTIMESTAMP"
    }
```

- TICKETS is the transaction table. One show is one movie at one `showdate`.
- `TICKETS_LOG` is filled by the trigger `trg_tickets_log`. It has no foreign key to `TICKETS`.
- IDs come from the sequences `movies_seq`, `customers_seq`, `tickets_seq` and `tickets_log_seq`.
