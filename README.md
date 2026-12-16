# Database ERD WargaReport
## Mermaid

```mermaid
erDiagram
    users {
        int id PK
        varchar name
        varchar email UK
        varchar phone UK
        varchar nik UK
        varchar password
        varchar role
        text photo
        timestamp created_at
    }

    user_settings {
        int id PK
        int user_id FK
        boolean email_alerts
        boolean sms_alerts
        boolean weekly_digest
    }

    agencies {
        int id PK
        varchar name UK
        varchar phone
        varchar email UK
        text jurisdiction
        text address
        numeric avg_response
        varchar status
    }

    categories {
        int id PK
        int agency_id FK
        varchar name UK
        varchar citizen_label
        text citizen_hint
        varchar icon
        int sla
        int escalation_warning
        varchar status
    }

    officers {
        int id PK
        int user_id FK
        int agency_id FK
        varchar name
        varchar email UK
        varchar phone UK
        varchar badge UK
        varchar division
        varchar status
    }

    reports {
        int id PK
        varchar tracking_code UK
        int user_id FK
        int category_id FK
        int agency_id FK
        int officer_id FK
        varchar title
        text detail
        text location
        varchar district
        boolean is_anonymous
        varchar reporter_name
        boolean email_alert
        boolean sms_alert
        varchar status
        varchar priority
        int sla
        text audit_note
        varchar escalation_status
        timestamp created_at
        timestamp updated_at
    }

    report_audit_logs {
        int id PK
        int report_id FK
        int actor_id FK
        varchar actor_name
        varchar action_title
        varchar status_label
        text note
        timestamp created_at
    }

    report_comments {
        int id PK
        int report_id FK
        int user_id FK
        boolean is_internal
        text message
        timestamp created_at
    }

    report_evidences {
        int id PK
        int report_id FK
        varchar type
        varchar name
        text image
        varchar mimetype
        int filesize
        text note
        varchar duration
    }

    report_upvotes {
        int user_id PK,FK
        int report_id PK,FK
        timestamp created_at
    }

    notifications {
        int id PK
        int user_id FK
        int report_id FK
        varchar title
        varchar type
        varchar status
        text body
        boolean read
        timestamp created_at
    }

    users ||--o| user_settings : "memiliki"
    users ||--o{ reports : "membuat"
    users ||--o{ notifications : "menerima"
    users ||--o{ report_upvotes : "memberi"
    users |o--o| officers : "terhubung"

    agencies ||--o{ categories : "menangani"
    agencies ||--o{ officers : "memiliki"
    agencies ||--o{ reports : "ditugaskan"

    categories ||--o{ reports : "mengelompokkan"
    officers |o--o{ reports : "memproses"

    reports ||--o{ report_evidences : "memiliki"
    reports ||--o{ report_upvotes : "mendapat"
    reports ||--o{ notifications : "memicu"
    reports ||--o{ report_audit_logs : "mencatat"
    reports ||--o{ report_comments : "memiliki"
    users ||--o{ report_audit_logs : "melakukan"
    users ||--o{ report_comments : "menulis"

```

### Relasi

#### One to One
- `users` dan `user_settings`: 1 user memiliki 0 atau 1 `user_settings`, dan 1 `user_settings` hanya dimiliki 1 user.
- `users` dan `officers`: 1 user terhubung ke 0 atau 1 data officer, dan 1 officer terhubung ke 0 atau 1 user.

#### One to Many
- `users` ke `reports`: 1 user dapat membuat 0 atau banyak report, dan 1 report dibuat oleh 1 user.
- `users` ke `notifications`: 1 user dapat menerima 0 atau banyak notification, dan 1 notification ditujukan untuk 1 user.
- `users` ke `report_audit_logs`: 1 user dapat mencatat 0 atau banyak log aksi, dan 1 log aksi dicatat oleh 1 user.
- `users` ke `report_comments`: 1 user dapat menulis 0 atau banyak komentar, dan 1 komentar ditulis oleh 1 user.
- `agencies` ke `categories`: 1 agency menangani 0 atau banyak kategori, dan 1 kategori ditangani 1 agency.
- `agencies` ke `officers`: 1 agency memiliki 0 atau banyak officer, dan 1 officer bekerja di 1 agency.
- `agencies` ke `reports`: 1 agency menerima 0 atau banyak report, dan 1 report ditugaskan ke 1 agency.
- `categories` ke `reports`: 1 kategori mengelompokkan 0 atau banyak report, dan 1 report masuk ke 1 kategori.
- `officers` ke `reports`: 1 officer memproses 0 atau banyak report, dan 1 report diproses oleh 0 atau 1 officer.
- `reports` ke `report_evidences`: 1 report memiliki 0 atau banyak bukti, dan 1 bukti milik 1 report.
- `reports` ke `notifications`: 1 report memicu 0 atau banyak notification, dan 1 notification merujuk ke 1 report.
- `reports` ke `report_audit_logs`: 1 report mencatat 0 atau banyak log audit, dan 1 log audit milik 1 report.
- `reports` ke `report_comments`: 1 report memiliki 0 atau banyak komentar, dan 1 komentar milik 1 report.

#### Many to Many (melalui tabel `report_upvotes`)
- `users` dan `reports`: 1 user dapat memberi upvote ke banyak report, dan 1 report dapat menerima upvote dari banyak user.
- `users` ke `report_upvotes`: 1 user dapat memberi 0 atau banyak upvote, dan 1 upvote diberikan oleh 1 user.
- `reports` ke `report_upvotes`: 1 report dapat menerima 0 atau banyak upvote, dan 1 upvote ditujukan untuk 1 report.

## DBDiagram
![dbdiagram](dbdiagram.svg)

```sql
Enum user_role {
  "citizen"
  "officer"
  "admin"
}

Enum active_status {
  "Active"
  "Inactive"
}

Enum report_status {
  "Submitted"
  "Received"
  "In review"
  "Assigned"
  "Awaiting your info"
  "Resolved"
  "Closed"
}

Enum report_priority {
  "Standard"
  "High"
  "Urgent"
}

Enum escalation_status {
  "Awaiting evidence review"
  "Verified & routed"
  "Rejected"
}

Enum evidence_type {
  "photo"
  "audio"
  "video"
}

Enum notification_type {
  "Status Change"
  "Reply"
}

Table users {
  id int [pk, increment]
  name varchar(120) [not null]
  email varchar(150) [unique, not null]
  phone varchar(20) [unique, not null]
  nik varchar(16) [unique, not null]
  password varchar(255) [not null]
  role user_role [not null, default: 'citizen']
  photo text
  created_at timestamp [default: `now()`]
}

Table user_settings {
  id int [pk, increment]
  user_id int [unique, not null, ref: ?- users.id]
  email_alerts boolean [default: true]
  sms_alerts boolean [default: true]
  weekly_digest boolean [default: false]
}

Table agencies {
  id int [pk, increment]
  name varchar(180) [unique, not null]
  phone varchar(20) [not null]
  email varchar(150) [unique, not null]
  jurisdiction text
  address text
  avg_response numeric(4,1) [default: 0]
  status active_status [not null, default: 'Active']
}

Table categories {
  id int [pk, increment]
  agency_id int [not null, ref: ?> agencies.id]
  name varchar(120) [unique, not null]
  citizen_label varchar(150) [not null]
  citizen_hint text
  icon varchar(40) [default: 'General']
  sla int [not null, default: 48]
  escalation_warning int [not null, default: 12]
  status active_status [not null, default: 'Active']
}

Table officers {
  id int [pk, increment]
  user_id int [unique, ref: ?-? users.id]
  agency_id int [not null, ref: ?> agencies.id]
  name varchar(120) [not null]
  email varchar(150) [unique, not null]
  phone varchar(20) [unique, not null]
  badge varchar(40) [unique, not null]
  division varchar(120) [default: 'Field Officer']
  status active_status [not null, default: 'Active']
}

Table reports {
  id int [pk, increment]
  tracking_code varchar(30) [unique, not null]
  user_id int [not null, ref: ?> users.id]
  category_id int [not null, ref: ?> categories.id]
  agency_id int [not null, ref: ?> agencies.id]
  officer_id int [ref: ?>? officers.id]
  title varchar(150) [not null]
  detail text [not null]
  location text [not null]
  district varchar(120) [not null]
  is_anonymous boolean [default: false]
  reporter_name varchar(120) [not null]
  email_alert boolean [default: true]
  sms_alert boolean [default: false]
  status report_status [not null, default: 'Submitted']
  priority report_priority [not null, default: 'Standard']
  sla int [not null, default: 48]
  audit_note text
  escalation_status escalation_status [default: 'Awaiting evidence review']
  created_at timestamp [default: `now()`]
  updated_at timestamp [default: `now()`]
}

Table report_audit_logs {
  id int [pk, increment]
  report_id int [not null, ref: ?> reports.id]
  actor_id int [not null, ref: ?> users.id]
  actor_name varchar(120) [not null]
  action_title varchar(180) [not null]
  status_label report_status [not null]
  note text
  created_at timestamp [default: `now()`]
}

Table report_comments {
  id int [pk, increment]
  report_id int [not null, ref: ?> reports.id]
  user_id int [not null, ref: ?> users.id]
  is_internal boolean [not null, default: false]
  message text [not null]
  created_at timestamp [default: `now()`]
}

Table report_evidences {
  id int [pk, increment]
  report_id int [not null, ref: ?> reports.id]
  type evidence_type [not null]
  name varchar(150) [not null]
  image text
  mimetype varchar(50)
  filesize int
  note text
  duration varchar(20)
}

Table report_upvotes {
  user_id int [not null, ref: ?> users.id]
  report_id int [not null, ref: ?> reports.id]
  created_at timestamp [default: `now()`]

  indexes {
    (user_id, report_id) [pk]
  }
}

Table notifications {
  id int [pk, increment]
  user_id int [not null, ref: ?> users.id]
  report_id int [not null, ref: ?> reports.id]
  title varchar(180) [not null]
  type notification_type [not null, default: 'Status Change']
  status report_status
  body text [not null]
  read boolean [not null, default: false]
  created_at timestamp [default: `now()`]
}
```