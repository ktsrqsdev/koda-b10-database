-- 1. Login (Get user credential)
SELECT 
    id, 
    name, 
    email, 
    phone, 
    nik, 
    password, 
    role, 
    photo
FROM users
WHERE lower(email) = lower('budi@wargareport.id');

-- 2. Register (Set user credential)
INSERT INTO users (name, email, phone, nik, password, role)
VALUES ('Sari Dewi', lower('sari@wargareport.id'), '081299887766', '3273015508980002', 'Sari12345', 'citizen')
RETURNING id, name, email, role;

-- 3. Get Recent Community Report
SELECT 
    r.id, 
    r.tracking_code, 
    r.title, 
    r.location, 
    r.district,
    r.reporter_name AS "reporter", 
    c.name AS "category", 
    a.name AS "agency",
    r.status, 
    r.sla, 
    r.created_at,
    COUNT(ru.user_id) AS "votes"
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = r.agency_id
LEFT JOIN report_upvotes ru ON ru.report_id = r.id
GROUP BY r.id, c.name, a.name
ORDER BY r.created_at DESC
LIMIT 5;

-- 4. Get Community Reports with Search, Filter and Pagination
WITH upvote_counts AS (
    SELECT report_id, COUNT(*) AS "votes"
    FROM report_upvotes
    GROUP BY report_id
),
evidence_counts AS (
    SELECT report_id, COUNT(*) AS "total_evidence"
    FROM report_evidences
    GROUP BY report_id
)
SELECT 
    r.id, 
    r.tracking_code, 
    r.title, 
    r.location, 
    r.district,
    r.reporter_name AS "reporter", 
    c.name AS "category", 
    a.name AS "agency",
    r.status, 
    r.sla, 
    r.created_at,
    u.votes,
    e.total_evidence
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = r.agency_id
LEFT JOIN upvote_counts u ON u.report_id = r.id
LEFT JOIN evidence_counts e ON e.report_id = r.id
WHERE (
    lower(r.tracking_code) LIKE lower('%jalan%')
    OR lower(r.title) LIKE lower('%jalan%')
    OR lower(r.location) LIKE lower('%jalan%')
)
AND c.name = 'Roads & Transit'
AND r.status = 'Submitted'
AND r.id IN (SELECT report_id FROM report_evidences)
ORDER BY r.created_at DESC
LIMIT 5 OFFSET 0;

-- 5. Get Community Report by Tracking Code
SELECT 
    r.id, 
    r.tracking_code, 
    r.title, 
    r.detail, 
    r.location, 
    r.district,
    r.reporter_name AS "reporter", 
    c.name AS "category", 
    a.name AS "agency",
    r.status, 
    r.priority, 
    r.sla, 
    r.audit_note, 
    r.created_at,
    COUNT(ru.user_id) AS "votes"
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = r.agency_id
LEFT JOIN report_upvotes ru ON ru.report_id = r.id
WHERE upper(r.tracking_code) = upper('CMP-2026-0001')
GROUP BY r.id, c.name, a.name;

-- 6. Get Report Categories
SELECT c.id, c.name, c.citizen_label, c.citizen_hint, c.icon, c.sla, a.name AS "agency"
FROM categories c
JOIN agencies a ON a.id = c.agency_id
ORDER BY c.id ASC;

-- 7. Create Report
INSERT INTO reports (
    tracking_code, 
    user_id, 
    category_id, 
    agency_id,
    title, 
    detail, 
    location, 
    district,
    is_anonymous, 
    reporter_name, 
    email_alert, 
    sms_alert,
    status, 
    priority, 
    sla, 
    escalation_status
)
VALUES (
    'CMP-2026-0003', 2, 1, 1,
    'Trotoar rusak di depan halte', 'Keramik trotoar pecah dan membahayakan pejalan kaki.',
    'Jl. Ganesha No. 10', 'Coblong, Kota Bandung',
    FALSE, 'Budi Santoso', TRUE, FALSE,
    'Submitted', 'Standard', 48, 'Awaiting evidence review'
)
RETURNING id, tracking_code, status, created_at;

INSERT INTO report_evidences (report_id, type, name, mimetype, filesize, note)
VALUES (3, 'photo', 'evidence_3.jpg', 'image/jpeg', 1100, 'Foto trotoar rusak');

INSERT INTO notifications (user_id, report_id, title, type, status, body)
VALUES (2, 3, 'Report received — verification pending', 'Status Change', 'Submitted', 'Laporan CMP-2026-0003 menunggu verifikasi bukti.');

-- 8. Get User Notifications
SELECT 
    n.id, 
    r.tracking_code AS "case_id", 
    n.title, 
    n.type, 
    n.status, 
    n.body, 
    n.read, 
    n.created_at
FROM notifications n
LEFT JOIN reports r ON r.id = n.report_id
WHERE n.user_id = (
    SELECT id FROM users WHERE lower(email) = lower('budi@wargareport.id')
)
ORDER BY n.created_at DESC;

-- 9. Get User Reports
SELECT 
    r.id, 
    r.tracking_code, 
    r.title, 
    r.location, 
    a.name AS "agency", 
    c.name AS "category", 
    r.status, 
    r.sla, 
    r.created_at
FROM reports r
JOIN agencies a ON a.id = r.agency_id
JOIN categories c ON c.id = r.category_id
WHERE r.user_id = (
    SELECT id FROM users WHERE lower(email) = lower('budi@wargareport.id')
)
ORDER BY r.created_at DESC;

-- 10. Get User Profile
SELECT 
    u.id, 
    u.name, 
    u.email, 
    u.phone, 
    u.nik, 
    u.role, 
    u.photo, 
    u.created_at,
    us.email_alerts, 
    us.sms_alerts, 
    us.weekly_digest
FROM users u
LEFT JOIN user_settings us ON us.user_id = u.id
WHERE u.id = 2;

-- 11. Edit User Profile
UPDATE users
SET name = 'Budi Santoso Baru',
    email = lower('budi.baru@wargareport.id'),
    phone = '081234567899',
    nik = '3273011205950001',
    photo = 'data:image/png;base64,iVBORw0KGgo...'
WHERE id = 2
RETURNING id, name, email, phone, photo;

-- 12. Edit User Password
UPDATE users
SET password = 'PasswordBaru123'
WHERE id = 2
RETURNING id, email;

-- 13. Get Escalation Desk Report
WITH evidence_counts AS (
    SELECT report_id, COUNT(*) AS "evidence_count"
    FROM report_evidences
    GROUP BY report_id
)
SELECT 
    r.id, 
    r.tracking_code, 
    r.title, 
    r.location, 
    r.district,
    r.reporter_name AS "reporter", 
    c.name AS "category", 
    a.name AS "agency",
    r.priority, 
    r.sla, 
    r.escalation_status, 
    r.created_at,
    e.evidence_count
FROM reports r
JOIN categories c ON c.id = r.category_id
JOIN agencies a ON a.id = r.agency_id
LEFT JOIN evidence_counts e ON e.report_id = r.id
WHERE r.escalation_status = 'Awaiting evidence review'
AND (
    lower(r.tracking_code) LIKE lower('%%')
    OR lower(r.title) LIKE lower('%%')
    OR lower(r.location) LIKE lower('%%')
)
ORDER BY r.created_at ASC;

-- 14. Update Report Information
UPDATE reports
SET category_id = 1,
    agency_id = 1,
    priority = 'High',
    sla = 48,
    audit_note = 'Bukti valid, diteruskan ke Bina Marga',
    status = 'Received',
    escalation_status = 'Verified & routed'
WHERE id = 1
RETURNING id, tracking_code, status, priority, sla, escalation_status;

-- 15. Get SLA Benchmark
SELECT 
    c.name AS "service_domain", 
    a.name AS "responsible_bureau",
    c.sla AS "target_sla", 
    c.escalation_warning AS "escalation_threshold", 
    c.status
FROM categories c
JOIN agencies a ON a.id = c.agency_id
ORDER BY c.id ASC;

-- 16. Create Report Category
INSERT INTO categories (agency_id, name, citizen_label, citizen_hint, icon, sla, escalation_warning, status)
VALUES (1, 'Traffic Signs', 'Rambu Rusak / Hilang', 'Rambu lalu lintas miring, tertutup pohon, atau hilang', 'Warning', 36, 9, 'Active')
RETURNING id, name, citizen_label, sla, escalation_warning;

select * FROM categories;
-- 17. Edit report category
UPDATE categories
SET agency_id = 1,
    name = 'Roads & Transit',
    citizen_label = 'Pothole / Sidewalk (Trotoar)'
    citizen_hint = 

