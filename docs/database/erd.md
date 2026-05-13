# ERD

```mermaid
erDiagram
  users ||--o| drivers : has
  users ||--o{ rides : passenger
  drivers ||--o{ vehicles : uses
  drivers ||--o{ rides : serves
  vehicles ||--o{ rides : assigned
  rides ||--o{ ride_locations : tracks
  rides ||--o{ ride_events : audits
  rides ||--|| payments : has
  rides ||--o| ratings : receives
```
