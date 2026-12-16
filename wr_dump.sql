INSERT INTO users (name, email, phone, nik, password, role) VALUES
('Siti Rahma', 'admin@kodacademy.id', '+6281222333440', '3171015001880001', 'Admin123', 'admin'),
('Budi Santoso', 'budi@wargareport.id', '081234567890', '3273011205950001', 'Budi12345', 'citizen');

INSERT INTO user_settings (user_id, email_alerts, sms_alerts, weekly_digest) VALUES
(1, TRUE, TRUE, FALSE),
(2, TRUE, TRUE, FALSE);

INSERT INTO agencies (name, phone, email, jurisdiction, address, avg_response, status) VALUES
('Dinas Bina Marga DKI Jakarta (Roads & Sidewalks)', '+62 (21) 384-5120', 'pengaduan@binamarga.jakarta.go.id', 'Jalan protokol, trotoar pejalan kaki, JPO, dan grill saluran air', 'Jl. Taman Jatibaru No. 1, Gambir, Jakarta Pusat 10150', 2.1, 'Active'),
('Perumda PAM JAYA (Clean Drinking Water)', '+62 (21) 570-4250', 'layanan@pamjaya.co.id', 'Distribusi air minum, kebocoran pipa jaringan, kualitas air bersih', 'Jl. Penjernihan II No. 1, Pejompongan, Jakarta Pusat 10210', 1.4, 'Active'),
('Dinas Perhubungan DKI Jakarta (PJU & Traffic)', '+62 (21) 350-1349', 'dispatch@dishub.jakarta.go.id', 'Penerangan jalan umum (PJU), rambu lalu lintas, marka jalan', 'Jl. Tambak No. 1, Pegangsaan, Jakarta Pusat 10320', 1.8, 'Active'),
('Dinas Lingkungan Hidup DKI Jakarta (Waste & Rivers)', '+62 (21) 809-2740', 'satgas.kebersihan@lingkunganhidup.jakarta.go.id', 'Kebersihan kota, TPS liar, kebersihan sungai dan saluran air', 'Jl. Mandala V No. 67, Cililitan, Jakarta Timur 13640', 1.6, 'Active'),
('Dinas Pertamanan dan Hutan Kota DKI Jakarta', '+62 (21) 532-8454', 'forestry@pertamanan.jakarta.go.id', 'Ruang terbuka hijau (RTH), pohon tepi jalan, taman kota', 'Jl. Langsat No. 1, Kebayoran Baru, Jakarta Selatan 12180', 2.8, 'Active'),
('Satpol PP Provinsi DKI Jakarta (Public Order)', '+62 (21) 382-2255', 'pengaduan@satpolpp.jakarta.go.id', 'Ketertiban umum, ketentraman masyarakat, penegakan Perda', 'Jl. Medan Merdeka Selatan No. 8-9, Gambir, Jakarta Pusat 10110', 2.3, 'Active'),
('Dinas Cipta Karya, Tata Ruang & Pertanahan (Citata)', '+62 (21) 382-2081', 'pengaduan@citata.jakarta.go.id', 'IMB/PBG, pelanggaran bangunan, bangunan liar', 'Jl. Medan Merdeka Selatan No. 8-9, Gambir, Jakarta Pusat 10110', 2.6, 'Active');

INSERT INTO categories (agency_id, name, citizen_label, citizen_hint, icon, sla, escalation_warning, status) VALUES
(1, 'Roads & Transit', 'Pothole / Sidewalk (Trotoar)', 'Potholes, broken sidewalk slabs, damaged drainage grates', 'Warning', 48, 12, 'ACTIVE'),
(2, 'Water & Sewage', 'Water Burst / Pipa Bocor', 'Leaking mains, water pressure loss, sewage backflow', 'Warning', 24, 6, 'ACTIVE'),
(3, 'Street Lighting', 'Dark Street / PJU Padam', 'Street lamp outages, flickering lights, broken poles', 'General', 72, 18, 'ACTIVE'),
(4, 'Sanitation & Waste', 'Trash Pile / Sampah Liar', 'Illegal dumping, overflowing bins, blocked drainage', 'General', 36, 9, 'ACTIVE'),
(5, 'Public Parks & Trees', 'Hazardous Tree / Rawan Tumbang', 'Leaning trees, fallen branches, damaged park fixtures', 'Warning', 48, 12, 'ACTIVE'),
(6, 'Noise & Disturbance', 'Late-night Noise / Ketertiban', 'Construction past 22:00, loud events, street disturbances', 'General', 48, 12, 'ACTIVE'),
(7, 'Building & Zoning', 'Unsafe Construction / Bangunan', 'Permit violations, dangerous scaffolding, illegal extensions', 'General', 72, 18, 'ACTIVE');

INSERT INTO officers (agency_id, name, email, phone, badge, division, status) VALUES
(2, 'Hendra Kurniawan', 'hendra.k@pamjaya.co.id', '+62 81-8820-100', 'PAM-JKT-03', 'Field Officer', 'Active'),
(1, 'Raka Wijaya', 'raka.wijaya@binamarga.jakarta.go.id', '+62 811-3401-992', 'DBM-JKT-104', 'Field Officer', 'Active');


INSERT INTO reports (tracking_code, user_id, category_id, agency_id, title, detail, location, district, is_anonymous, reporter_name, email_alert, sms_alert, status, priority, sla, escalation_status) VALUES
('CMP-2026-0001', 2, 1, 1, 'Jalan berlubang di dekat simpang Dago', 'Lubang cukup dalam di lajur kiri membahayakan pengendara motor.', 'Jl. Ir. H. Juanda No. 88', 'Coblong, Kota Bandung', FALSE, 'Budi Santoso', TRUE, FALSE, 'Submitted', 'Standard', 48, 'Awaiting evidence review'),
('CMP-2026-0002', 2, 3, 3, 'Lampu PJU padam sepanjang jalan', 'Sudah tiga malam lampu penerangan jalan mati total.', 'Jl. Dipatiukur No. 12', 'Coblong, Kota Bandung', TRUE, 'Warga Anonim', TRUE, TRUE, 'Received', 'High', 72, 'Verified & routed');

INSERT INTO report_evidences (report_id, type, name, mimetype, filesize, note) VALUES
(1, 'photo', 'evidence_1.jpg', 'image/jpeg', 1200, 'Foto kondisi jalan berlubang'),
(2, 'photo', 'evidence_2.jpg', 'image/jpeg', 980, 'Foto jalan gelap malam hari');

INSERT INTO notifications (user_id, report_id, title, type, status, body, read) VALUES
(2, 1, 'Report received — verification pending', 'Status Change', 'Submitted', 'Laporan CMP-2026-0001 sedang menunggu verifikasi bukti.', FALSE),
(2, 2, 'Report verified & routed', 'Status Change', 'Received', 'Laporan CMP-2026-0002 sudah diteruskan ke Dinas Perhubungan.', FALSE);

INSERT INTO report_audit_logs (report_id, actor_id, actor_name, action_title, status_label, note) VALUES
(2, 1, 'WargaReport Civic Router', 'Dispatched to Dinas Perhubungan DKI Jakarta', 'Received', 'Priority: High. 72h statutory countdown initiated.');

INSERT INTO report_comments (report_id, user_id, is_internal, message) VALUES
(2, 1, FALSE, 'Tim lapangan sedang menuju lokasi untuk pengecekan lampu PJU.');
