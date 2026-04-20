SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS notifikasi;
DROP TABLE IF EXISTS pesan_lampiran;
DROP TABLE IF EXISTS pesan;
DROP TABLE IF EXISTS konsultasi_chat;
DROP TABLE IF EXISTS appointment_lampiran;
DROP TABLE IF EXISTS appointment;
DROP TABLE IF EXISTS mahasiswa;
DROP TABLE IF EXISTS dosen;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS prodi;
DROP TABLE IF EXISTS fakultas;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE fakultas (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    nama        VARCHAR(150) NOT NULL,
    singkatan   VARCHAR(20),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE prodi (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    nama        VARCHAR(150) NOT NULL,
    jenjang     ENUM('D3','S1','S2','S3') DEFAULT 'S1',
    fakultas_id INT NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fakultas_id) REFERENCES fakultas(id)
);

CREATE TABLE users (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,
    role        ENUM('mahasiswa','dosen','admin') NOT NULL,
    email       VARCHAR(100) UNIQUE,
    is_active   BOOLEAN DEFAULT TRUE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE dosen (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    user_id         INT NOT NULL UNIQUE,
    nip             VARCHAR(20) UNIQUE,
    nama_lengkap    VARCHAR(150) NOT NULL,
    gelar_belakang  VARCHAR(100),
    jabatan         VARCHAR(100),
    prodi_id        INT,
    foto            VARCHAR(255),
    is_available    BOOLEAN DEFAULT TRUE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)  REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (prodi_id) REFERENCES prodi(id)
);

CREATE TABLE mahasiswa (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    user_id         INT NOT NULL UNIQUE,
    nim             VARCHAR(20) UNIQUE NOT NULL,
    nama_lengkap    VARCHAR(150) NOT NULL,
    prodi_id        INT,
    semester        TINYINT DEFAULT 1,
    angkatan        YEAR,
    foto            VARCHAR(255),
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id)  REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (prodi_id) REFERENCES prodi(id)
);

CREATE TABLE appointment (
    id                  INT PRIMARY KEY AUTO_INCREMENT,
    mahasiswa_id        INT NOT NULL,
    dosen_id            INT NOT NULL,
    topik               VARCHAR(255) NOT NULL,
    deskripsi           TEXT,
    tanggal_request     DATE NOT NULL,
    jam_request         TIME NOT NULL,
    jenis               ENUM('online','offline') DEFAULT 'offline',
    status              ENUM('pending','accepted','rejected','reschedule_proposed','reschedule_accepted','reschedule_rejected','selesai') DEFAULT 'pending',
    reschedule_tanggal  DATE,
    reschedule_jam      TIME,
    reschedule_catatan  TEXT,
    alasan_penolakan    TEXT,
    catatan_hasil       TEXT,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(id),
    FOREIGN KEY (dosen_id)     REFERENCES dosen(id)
);

CREATE TABLE appointment_lampiran (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    appointment_id  INT NOT NULL,
    nama_file       VARCHAR(255) NOT NULL,
    path_file       VARCHAR(500) NOT NULL,
    ukuran_bytes    INT,
    mime_type       VARCHAR(100),
    uploaded_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointment(id) ON DELETE CASCADE
);

CREATE TABLE konsultasi_chat (
    id              INT PRIMARY KEY AUTO_INCREMENT,
    mahasiswa_id    INT NOT NULL,
    dosen_id        INT NOT NULL,
    dibuat_pada     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_chat (mahasiswa_id, dosen_id),
    FOREIGN KEY (mahasiswa_id) REFERENCES mahasiswa(id),
    FOREIGN KEY (dosen_id)     REFERENCES dosen(id)
);

CREATE TABLE pesan (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    chat_id     INT NOT NULL,
    pengirim_id INT NOT NULL,
    teks        TEXT,
    is_file     BOOLEAN DEFAULT FALSE,
    dibaca      BOOLEAN DEFAULT FALSE,
    dikirim_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chat_id)     REFERENCES konsultasi_chat(id) ON DELETE CASCADE,
    FOREIGN KEY (pengirim_id) REFERENCES users(id)
);

CREATE TABLE pesan_lampiran (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    pesan_id     INT NOT NULL UNIQUE,
    nama_file    VARCHAR(255) NOT NULL,
    path_file    VARCHAR(500) NOT NULL,
    ukuran_bytes INT,
    mime_type    VARCHAR(100),
    FOREIGN KEY (pesan_id) REFERENCES pesan(id) ON DELETE CASCADE
);

CREATE TABLE notifikasi (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    user_id      INT NOT NULL,
    judul        VARCHAR(255) NOT NULL,
    pesan        TEXT NOT NULL,
    tipe         ENUM('appointment_baru','appointment_accepted','appointment_rejected','appointment_selesai','reschedule_proposed','reschedule_responded','chat_baru','sistem') NOT NULL,
    referensi_id INT,
    is_read      BOOLEAN DEFAULT FALSE,
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

INSERT INTO fakultas (nama, singkatan) VALUES ('Fakultas Ilmu Komputer', 'FILKOM');

INSERT INTO prodi (nama, jenjang, fakultas_id) VALUES
('Sistem Informasi',      'S1', 1),
('Teknik Informatika',    'S1', 1),
('Manajemen Informatika', 'S1', 1),
('Teknologi Informasi',   'S1', 1);

INSERT INTO users (username, password, role, email) VALUES
('0001010001', 'Silitonga',   'dosen', 'silitonga@unklab.ac.id'),
('0001010002', 'Waworundeng', 'dosen', 'waworundeng@unklab.ac.id'),
('0001010003', 'Djimesha',    'dosen', 'djimesha@unklab.ac.id');

INSERT INTO dosen (user_id, nip, nama_lengkap, gelar_belakang, jabatan, prodi_id, foto) VALUES
(1, '0001010001', 'Argha Silitonga',       'S.Kom., M.T.',       'Dosen FILKOM',              2, '/dosen-silitonga.jpg'),
(2, '0001010002', 'Jacquline Waworundeng', 'S.Kom., M.T., Ph.D', 'Kaprodi. Sistem Informasi', 1, '/dosen-jacquline.jpg'),
(3, '0001010003', 'Enrico Djimesha',       'S.Kom., M.Kom.',     'Dosen FILKOM',              2, '/dosen-djimesha.jpg');

INSERT INTO users (username, password, role, email) VALUES
('2024TI001', 'Naray',    'mahasiswa', 'naray@student.unklab.ac.id'),
('2024TI002', 'Franklyn', 'mahasiswa', 'franklyn@student.unklab.ac.id'),
('2024TI003', 'Larry',    'mahasiswa', 'larry@student.unklab.ac.id'),
('2024TI004', 'Edward',   'mahasiswa', 'edward@student.unklab.ac.id'),
('2024TI005', 'Sharon',   'mahasiswa', 'sharon@student.unklab.ac.id');

INSERT INTO mahasiswa (user_id, nim, nama_lengkap, prodi_id, semester, angkatan) VALUES
(4, '2024TI001', 'Naray Jechris Billyon',     2, 2, 2024),
(5, '2024TI002', 'Franklyn Jacob Hosang',      2, 2, 2024),
(6, '2024TI003', 'Larry Ray Tene',             2, 2, 2024),
(7, '2024TI004', 'Edward Lucky Malombeke',     2, 2, 2024),
(8, '2024TI005', 'Sharon Georgina Mailangkay', 2, 2, 2024);

INSERT INTO appointment (mahasiswa_id, dosen_id, topik, deskripsi, tanggal_request, jam_request, jenis, status) VALUES
(1, 1, 'Diskusi Metodologi Penelitian',       'Ingin berdiskusi mengenai pendekatan kuantitatif yang tepat untuk penelitian saya.', '2025-04-21', '09:00:00', 'offline', 'pending'),
(2, 2, 'Review Implementasi Algoritma CNN',   'Membahas implementasi CNN untuk klasifikasi gambar dalam tugas akhir.',              '2025-04-20', '13:00:00', 'online',  'accepted'),
(3, 3, 'Analisis Kebutuhan Sistem Informasi', 'Membahas kebutuhan fungsional dan non-fungsional sistem yang akan dibangun.',        '2025-04-18', '10:00:00', 'offline', 'selesai'),
(4, 1, 'Desain Basis Data dan Normalisasi',   'Review ERD dan skema database termasuk normalisasi hingga 3NF.',                    '2025-04-15', '14:00:00', 'online',  'rejected'),
(5, 2, 'Konsultasi Skripsi Bab I',            'Diskusi awal mengenai latar belakang dan rumusan masalah penelitian.',              '2025-04-22', '11:00:00', 'online',  'pending');

UPDATE appointment SET
    status = 'reschedule_proposed',
    reschedule_tanggal = '2025-04-22',
    reschedule_jam = '10:00:00',
    reschedule_catatan = 'Mohon maaf, jadwal 21 April penuh. Apakah 22 April jam 10:00 bisa?'
WHERE id = 1;

UPDATE appointment SET alasan_penolakan = 'Jadwal saya penuh minggu ini. Silakan ajukan kembali di minggu depan.' WHERE id = 4;
UPDATE appointment SET catatan_hasil = 'Mahasiswa sudah memahami kebutuhan fungsional. Diminta melanjutkan ke tahap desain sistem.' WHERE id = 3;

INSERT INTO appointment_lampiran (appointment_id, nama_file, path_file, ukuran_bytes, mime_type) VALUES
(1, 'Draft_Proposal_Naray.pdf',    '/uploads/appointment/naray_proposal.pdf',   1800000, 'application/pdf'),
(2, 'Laporan_CNN_Franklyn.pdf',    '/uploads/appointment/franklyn_cnn.pdf',      2100000, 'application/pdf'),
(3, 'Kebutuhan_Sistem_Larry.docx', '/uploads/appointment/larry_kebutuhan.docx',   950000, 'application/vnd.openxmlformats-officedocument.wordprocessingml.document');

INSERT INTO konsultasi_chat (mahasiswa_id, dosen_id) VALUES
(1, 1), (2, 2), (3, 3), (4, 1), (5, 2);

INSERT INTO pesan (chat_id, pengirim_id, teks, is_file, dibaca) VALUES
(1, 4, 'Selamat siang Pak, saya ingin konsultasi mengenai metodologi penelitian saya.',  FALSE, TRUE),
(1, 1, 'Selamat siang. Silakan, bagian mana yang ingin didiskusikan?',                   FALSE, TRUE),
(1, 4, 'Saya masih bingung memilih antara pendekatan kuantitatif atau kualitatif, Pak.', FALSE, TRUE),
(1, 1, 'Untuk topik Anda, kuantitatif lebih cocok karena dapat diukur secara statistik.',FALSE, TRUE),
(1, 1, '', TRUE, TRUE),
(1, 4, 'Baik Pak, terima kasih! Akan saya pelajari dulu.',                               FALSE, FALSE),
(2, 5, 'Selamat pagi Bu, boleh konsultasi soal dataset CNN saya?',                       FALSE, TRUE),
(2, 2, 'Selamat pagi Franklyn. Boleh, silakan jelaskan masalahnya.',                     FALSE, TRUE),
(2, 5, 'Dataset saya hanya 200 gambar, apakah cukup untuk training model?',              FALSE, FALSE);

INSERT INTO pesan_lampiran (pesan_id, nama_file, path_file, ukuran_bytes, mime_type) VALUES
(5, 'Panduan_Metodologi_Penelitian.pdf', '/uploads/chat/panduan_metodologi.pdf', 1800000, 'application/pdf');

INSERT INTO notifikasi (user_id, judul, pesan, tipe, referensi_id, is_read) VALUES
(1, 'Request Appointment Baru',    'Naray Jechris Billyon mengajukan request appointment: Diskusi Metodologi Penelitian.',  'appointment_baru',     1, FALSE),
(4, 'Usulan Reschedule dari Dosen','Argha Silitonga mengusulkan jadwal baru: 22 April 2025, 10:00 WITA.',                  'reschedule_proposed',  1, FALSE),
(5, 'Appointment Diterima',        'Jacquline Waworundeng telah menerima request appointment Anda.',                        'appointment_accepted', 2, FALSE),
(7, 'Appointment Ditolak',         'Argha Silitonga menolak request appointment Anda. Silakan ajukan kembali.',            'appointment_rejected', 4, TRUE),
(8, 'Pesan Baru dari Dosen',       'Anda memiliki pesan baru dari Jacquline Waworundeng.',                                 'chat_baru',            5, FALSE),
(2, 'Request Appointment Baru',    'Sharon Georgina Mailangkay mengajukan request appointment: Konsultasi Skripsi Bab I.', 'appointment_baru',     5, FALSE);
