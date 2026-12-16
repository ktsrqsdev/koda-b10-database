CREATE TYPE user_role AS ENUM ('citizen', 'officer', 'admin');
CREATE TYPE active_status AS ENUM ('Active', 'Inactive');
CREATE TYPE report_status AS ENUM ('Submitted', 'Received', 'In review', 'Assigned', 'Awaiting your info', 'Resolved', 'Closed');
CREATE TYPE report_priority AS ENUM ('Standard', 'High', 'Urgent');
CREATE TYPE escalation_status AS ENUM ('Awaiting evidence review', 'Verified & routed', 'Rejected');
CREATE TYPE evidence_type AS ENUM ('photo', 'audio', 'video');
CREATE TYPE notification_type AS ENUM ('Status Change', 'Reply');

CREATE TABLE users (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    nik VARCHAR(16) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role user_role NOT NULL DEFAULT 'citizen',
    photo TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE user_settings (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT UNIQUE NOT NULL REFERENCES users(id),
    email_alerts BOOLEAN DEFAULT TRUE,
    sms_alerts BOOLEAN DEFAULT TRUE,
    weekly_digest BOOLEAN DEFAULT FALSE
);

CREATE TABLE agencies (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(180) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    jurisdiction TEXT,
    address TEXT,
    avg_response NUMERIC(4, 1) DEFAULT 0,
    status active_status NOT NULL DEFAULT 'Active'
);

CREATE TABLE categories (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    agency_id INT NOT NULL REFERENCES agencies(id),
    name VARCHAR(120) UNIQUE NOT NULL,
    citizen_label VARCHAR(150) NOT NULL,
    citizen_hint TEXT,
    icon VARCHAR(40) DEFAULT 'General',
    sla INT NOT NULL DEFAULT 48,
    escalation_warning INT NOT NULL DEFAULT 12,
    status active_status NOT NULL DEFAULT 'Active'
);

CREATE TABLE officers (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT UNIQUE REFERENCES users(id),
    agency_id INT NOT NULL REFERENCES agencies(id),
    name VARCHAR(120) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE NOT NULL,
    badge VARCHAR(40) UNIQUE NOT NULL,
    division VARCHAR(120) DEFAULT 'Field Officer',
    status active_status NOT NULL DEFAULT 'Active'
);

CREATE TABLE reports (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tracking_code VARCHAR(30) UNIQUE NOT NULL,
    user_id INT NOT NULL REFERENCES users(id),
    category_id INT NOT NULL REFERENCES categories(id),
    agency_id INT NOT NULL REFERENCES agencies(id),
    officer_id INT REFERENCES officers(id),
    title VARCHAR(150) NOT NULL,
    detail TEXT NOT NULL,
    location TEXT NOT NULL,
    district VARCHAR(120) NOT NULL,
    is_anonymous BOOLEAN DEFAULT FALSE,
    reporter_name VARCHAR(120) NOT NULL,
    email_alert BOOLEAN DEFAULT TRUE,
    sms_alert BOOLEAN DEFAULT FALSE,
    status report_status NOT NULL DEFAULT 'Submitted',
    priority report_priority NOT NULL DEFAULT 'Standard',
    sla INT NOT NULL DEFAULT 48,
    audit_note TEXT,
    escalation_status escalation_status DEFAULT 'Awaiting evidence review',
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE report_audit_logs (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    report_id INT NOT NULL REFERENCES reports(id),
    actor_id INT NOT NULL REFERENCES users(id),
    actor_name VARCHAR(120) NOT NULL,
    action_title VARCHAR(180) NOT NULL,
    status_label report_status NOT NULL,
    note TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE report_comments (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    report_id INT NOT NULL REFERENCES reports(id),
    user_id INT NOT NULL REFERENCES users(id),
    is_internal BOOLEAN NOT NULL DEFAULT FALSE,
    message TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE report_evidences (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    report_id INT NOT NULL REFERENCES reports(id),
    type evidence_type NOT NULL,
    name VARCHAR(150) NOT NULL,
    image TEXT,
    mimetype VARCHAR(50),
    filesize INT,
    note TEXT,
    duration VARCHAR(20)
);

CREATE TABLE report_upvotes (
    user_id INT NOT NULL REFERENCES users(id),
    report_id INT NOT NULL REFERENCES reports(id),
    created_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, report_id)
);

CREATE TABLE notifications (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    report_id INT NOT NULL REFERENCES reports(id),
    title VARCHAR(180) NOT NULL,
    type notification_type NOT NULL DEFAULT 'Status Change',
    status report_status,
    body TEXT NOT NULL,
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);
