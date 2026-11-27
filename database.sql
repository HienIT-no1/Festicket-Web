-- ==================================================
-- 1. KHỞI TẠO DATABASE
-- ==================================================
-- DROP DATABASE IF EXISTS VeSuKienDB;
CREATE DATABASE IF NOT EXISTS VeSuKienDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE VeSuKienDB;


-- ==================================================
-- 2. TẠO CÁC BẢNG CHA (LEVEL 0 - Không có khóa ngoại)
-- ==================================================


CREATE TABLE NguoiMuaVe(
MaNMV INT AUTO_INCREMENT PRIMARY KEY,
Email VARCHAR(255) NOT NULL UNIQUE,
MatKhau VARCHAR(255) NOT NULL,
SoDienThoai VARCHAR(20),
HoTen VARCHAR(255),
AnhDaiDien VARCHAR(500),
GioiTinh ENUM('Nam', 'Nữ', 'Khác'),
TrangThaiXacThuc BIT DEFAULT 0,
NgayTao DATETIME DEFAULT CURRENT_TIMESTAMP,
NgayCapNhat DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
ALTER TABLE NguoiMuaVe
ADD COLUMN NgaySinh DATE;
ALTER TABLE NguoiMuaVe
ADD COLUMN ResetToken VARCHAR(255) NULL,
ADD COLUMN ResetExpires DATETIME NULL;
-- Bảng 2: Người Quản Lý (Admin)
CREATE TABLE NguoiQuanLy(
MaQuanLy INT AUTO_INCREMENT PRIMARY KEY,
Email VARCHAR(255) NOT NULL UNIQUE,
MatKhau VARCHAR(255) NOT NULL,
HoTen VARCHAR(255),
VaiTro ENUM('Admin', 'Moderator', 'Support') DEFAULT 'Moderator',
TrangThai BIT DEFAULT 1,
NgayTao DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Bảng 3: Loại Chương Trình (Danh mục)
CREATE TABLE LoaiChuongTrinh (
MaLoai INT AUTO_INCREMENT PRIMARY KEY,
TenLoai VARCHAR(255) NOT NULL,
MoTa VARCHAR(500)
);

-- Bảng 4: Phương Thức Thanh Toán
CREATE TABLE PhuongThucThanhToan (
MaPhuongThuc INT AUTO_INCREMENT PRIMARY KEY,
TenPhuongThuc VARCHAR(255),
MaCode VARCHAR(50),
MoTa VARCHAR(500),
TrangThai BIT DEFAULT 1
);


-- ==================================================
-- 3. TẠO BẢNG PHỤ THUỘC CẤP 1 (References Level 0)
-- ==================================================

-- Bảng 5: Đơn Vị Tổ Chức (references NguoiQuanLy)
CREATE TABLE DonViToChuc (
MaDonVi INT AUTO_INCREMENT PRIMARY KEY,
TenDonVi VARCHAR(255) NOT NULL,
Email VARCHAR(255) NOT NULL UNIQUE,
MatKhau VARCHAR(255) NOT NULL,
GioiThieu TEXT,
TrangThaiDuyet ENUM('ChoDuyet', 'DaDuyet', 'TuChoi') DEFAULT 'ChoDuyet',
NgayDangKy DATETIME DEFAULT CURRENT_TIMESTAMP,
NguoiQuanLyMaQuanLy INT,
FOREIGN KEY (NguoiQuanLyMaQuanLy) REFERENCES NguoiQuanLy(MaQuanLy)
);

-- Bảng 6: Chương Trình (references DonViToChuc, LoaiChuongTrinh, NguoiQuanLy)
CREATE TABLE ChuongTrinh (
MaChuongTrinh INT AUTO_INCREMENT PRIMARY KEY,
TenChuongTrinh VARCHAR(255) NOT NULL,
Slug VARCHAR(255) NOT NULL UNIQUE,
MoTa TEXT,
NgayGioBatDau DATETIME NOT NULL,
DiaDiem VARCHAR(255),
Poster VARCHAR(500),
AnhBia VARCHAR(500),
DanhSachNgheSi TEXT,
TrangThai ENUM('ChoDuyet', 'DangBan', 'HetVe', 'DaDienRa', 'Huy') DEFAULT 'DangBan',
IsNoiBat BIT DEFAULT 0,
DonViToChucMaDonVi INT,
LoaiChuongTrinhMaLoai INT,
NguoiKiemDuyetID INT,
NguoiTaoChuongTrinhID INT,
FOREIGN KEY (DonViToChucMaDonVi) REFERENCES DonViToChuc(MaDonVi),
FOREIGN KEY (LoaiChuongTrinhMaLoai) REFERENCES LoaiChuongTrinh(MaLoai),
FOREIGN KEY (NguoiKiemDuyetID) REFERENCES NguoiQuanLy(MaQuanLy),
FOREIGN KEY (NguoiTaoChuongTrinhID) REFERENCES NguoiMuaVe(MaNMV)

);

-- Bảng 7: Đơn Hàng (references NguoiMuaVe)
CREATE TABLE DonHang (
MaDonHang INT AUTO_INCREMENT PRIMARY KEY,
MaDonHangCode VARCHAR(20) UNIQUE,
TongTien DECIMAL(18, 2) DEFAULT 0,
TrangThai ENUM('ChoThanhToan', 'DaThanhToan', 'Huy', 'HoanTien') DEFAULT 'ChoThanhToan',
NgayTao DATETIME DEFAULT CURRENT_TIMESTAMP,
NguoiMuaVeMaNMV INT,
FOREIGN KEY (NguoiMuaVeMaNMV) REFERENCES NguoiMuaVe(MaNMV)
);


-- ==================================================
-- 4. TẠO BẢNG PHỤ THUỘC CẤP 2 VÀ 3
-- ==================================================

-- Bảng 8: Sơ Đồ Chỗ Ngồi (references ChuongTrinh)
CREATE TABLE SoDoChoNgoi (
MaSoDo INT AUTO_INCREMENT PRIMARY KEY,
TenSoDo VARCHAR(255),
AnhSoDo VARCHAR(500),
ChuongTrinhMaChuongTrinh INT,
FOREIGN KEY (ChuongTrinhMaChuongTrinh) REFERENCES ChuongTrinh(MaChuongTrinh)
);

-- Bảng 9: Loại Vé / Chỗ Ngồi (references SoDoChoNgoi)
CREATE TABLE LoaiChoNgoi (
MaLoaiCho INT AUTO_INCREMENT PRIMARY KEY,
TenLoaiCho VARCHAR(255),
GiaVe DECIMAL(18, 2) NOT NULL,
SoLuongCho INT NOT NULL,
SoChoDaBan INT DEFAULT 0,
MoTa VARCHAR(255),
MauSac VARCHAR(20),
SoDoChoNgoiMaSoDo INT,
FOREIGN KEY (SoDoChoNgoiMaSoDo) REFERENCES SoDoChoNgoi(MaSoDo)
);

-- Bảng 10: Thanh Toán (references DonHang, PhuongThucThanhToan)
CREATE TABLE ThanhToan (
MaThanhToan INT AUTO_INCREMENT PRIMARY KEY,
MaGiaoDich VARCHAR(100),
SoTien DECIMAL(18, 2),
TrangThai ENUM('ThanhCong', 'ThatBai', 'ChoXuLy') DEFAULT 'ChoXuLy',
NgayThanhToan DATETIME DEFAULT CURRENT_TIMESTAMP,
DonHangMaDonHang INT,
PhuongThucMaPhuongThuc INT,
FOREIGN KEY (DonHangMaDonHang) REFERENCES DonHang(MaDonHang),
FOREIGN KEY (PhuongThucMaPhuongThuc) REFERENCES PhuongThucThanhToan(MaPhuongThuc)
);

-- Bảng 11: Báo Cáo Doanh Thu (references DonViToChuc, ChuongTrinh)
CREATE TABLE BaoCaoDoanhThu (
MaBaoCao INT AUTO_INCREMENT PRIMARY KEY,
ThangNam VARCHAR(20),
TongDoanhThu DECIMAL(18, 2),
TongVeBan INT,
DonViToChucMaDonVi INT,
ChuongTrinhMaChuongTrinh INT,
NgayTao DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (DonViToChucMaDonVi) REFERENCES DonViToChuc(MaDonVi),
FOREIGN KEY (ChuongTrinhMaChuongTrinh) REFERENCES ChuongTrinh(MaChuongTrinh)
);

-- Bảng 14: Chi Tiết Đơn Hàng (Liên kết Đơn hàng với Loại vé)
CREATE TABLE ChiTietDonHang (
    MaChiTiet INT AUTO_INCREMENT PRIMARY KEY,
    DonHangMaDonHang INT NOT NULL,
    LoaiChoNgoiMaLoai INT NOT NULL,
    SoLuongMua INT NOT NULL,
    GiaTaiThoiDiemMua DECIMAL(18, 2) NOT NULL,
    FOREIGN KEY (DonHangMaDonHang) REFERENCES DonHang(MaDonHang),
    FOREIGN KEY (LoaiChoNgoiMaLoai) REFERENCES LoaiChoNgoi(MaLoaiCho)
);

-- TRONG Database/VeSuKienDB (Thêm sau ChiTietDonHang)
-- Bảng 15: Vé Điện Tử (Mỗi hàng là 1 vé con độc nhất)
CREATE TABLE VeDienTu (
    MaVe INT AUTO_INCREMENT PRIMARY KEY,
    MaTokenQR VARCHAR(255) NOT NULL UNIQUE, /* Mã QR độc nhất (Token) */
    ChiTietDonHangMaChiTiet INT NOT NULL,  /* Liên kết đến ChiTietDonHang */
    TrangThaiQuet ENUM('ChuaQuet', 'DaQuet') DEFAULT 'ChuaQuet',
    NgayQuet DATETIME,
    FOREIGN KEY (ChiTietDonHangMaChiTiet) REFERENCES ChiTietDonHang(MaChiTiet)
);
-- ==================================================
-- 5. CHÈN DỮ LIỆU CHÍNH (SEEDING DATA)
-- ==================================================

-- 5.1 NguoiQuanLy (Admin) & NguoiMuaVe (Test User)
INSERT INTO NguoiQuanLy (Email, MatKhau, HoTen) VALUES ('admin@ticket.vn', '123456', 'Admin System');
INSERT INTO NguoiMuaVe (Email, MatKhau, HoTen, TrangThaiXacThuc) VALUES ('khachhang@gmail.com', '$2b$10$hashedpassword', 'Nguyễn Văn Mua', 1);
INSERT INTO NguoiMuaVe (Email, MatKhau, HoTen, TrangThaiXacThuc) VALUES ('cong@gmail.com','123','cong',1);
-- 5.2 LoaiChuongTrinh & PhuongThucThanhToan
INSERT INTO LoaiChuongTrinh (TenLoai) VALUES ('Nhạc sống'), ('Sân khấu'), ('Thể thao'), ('Khác');
INSERT INTO PhuongThucThanhToan (TenPhuongThuc, MaCode, TrangThai) VALUES
('VNPay/Ứng dụng ngân hàng', 'VNPAY', 1), ('ShopeePay', 'SHOPEEPAY', 1), ('ZaloPay', 'ZALOPAY', 1);

-- 5.3 DonViToChuc (references NguoiQuanLy)

INSERT INTO DonViToChuc (TenDonVi, Email, MatKhau, GioiThieu, TrangThaiDuyet, NguoiQuanLyMaQuanLy) VALUES 
('Viet Vision', 'contact@vietvision.com', '123456', 'Nhà tổ chức concert hàng đầu Việt Nam.', 'DaDuyet', 1),
('Sân Khấu Idecaf', 'idecaf@hcm.vn', '123456', 'Sân khấu kịch nổi tiếng tại TP.HCM.', 'DaDuyet', 1);

-- 5.4 ChuongTrinh (Tất cả 13 sự kiện)
INSERT INTO ChuongTrinh (MaChuongTrinh, TenChuongTrinh, Slug, MoTa, NgayGioBatDau, DiaDiem, Poster, AnhBia, TrangThai, DonViToChucMaDonVi, LoaiChuongTrinhMaLoai, DanhSachNgheSi) VALUES
(1, 'Hà Anh Tuấn - Chân Trời Rực Rỡ', 'ha-anh-tuan', 'Đêm nhạc huyền thoại.', '2028-12-24 20:00:00', 'Sân Lễ Hội Đền Hùng', 'trangchu/images/anh1.png', 'trangchu/images/anh1.png', 'DangBan', 1, 1, NULL),
(2, 'Vở Kịch: Ngày Xửa Ngày Xưa 34', 'nxnx-34', 'Chương trình kịch thiếu nhi.', '2028-11-15 18:00:00', 'Nhà Hát Bến Thành', 'trangchu/images/anh2.png', 'trangchu/images/anh2.png', 'DangBan', 2, 2, NULL),
(3, 'Workshop Làm Nến Thơm', 'nen-thom', 'Tự tay làm nến thơm.', '2027-11-20 09:00:00', 'The Craft House', 'trangchu/images/anh3.png', 'trangchu/images/anh3.png', 'DangBan', 1, 3, NULL),
(4, 'Mơ Màng Show', 'mo-mang', 'Đêm nhạc Indie.', '2027-12-31 19:30:00', 'Cung Thể Thao Quần Ngựa', 'trangchu/images/anh4.png', 'trangchu/images/anh4.png', 'DangBan', 1, 1, NULL),
(5, 'K-POP SUPER CONCERT 2026', 'kpop-super-concert', 'Đại nhạc hội K-Pop.', '2027-11-22 18:00:00', 'Vạn Phúc City, TP.HCM', 'trangchu/images/anh11.png', 'trangchu/images/anh11.png', 'DangBan', 1, 1, 'Xiumin, Chen, Đức Phúc, Arrc'),
(6, 'GS25 MUSIC FESTIVAL 2026', 'gs25-music-festival', 'Lễ hội âm nhạc mùa đông.', '2027-11-22 19:00:00', 'Công Viên Sáng Tạo', 'trangchu/images/anh8.png', 'trangchu/images/anh8.png', 'DangBan', 1, 1, 'Nhiều nghệ sĩ Hàn Quốc và Việt Nam'),
(7, 'The Week of MICHELIN STARRED CHEFS', 'michelin-chefs-week', 'Sự kiện ẩm thực cao cấp.', '2027-11-26 18:30:00', 'LA VELA SAIGON HOTEL', 'trangchu/images/anh9.png', 'trangchu/images/anh9.jpg', 'DangBan', 1, 3, '13 đầu bếp danh tiếng thế giới'),
(8, 'HÔN NHÂN NÀY GIỮ (Kịch Thái Dương)', 'hon-nhan-nay-giu', 'Vở hài kịch gia đình cảm động.', '2027-11-28 20:00:00', 'Nhà Hát Kịch Idecaf', 'trangchu/images/anh10.png', 'trangchu/images/anh10.png', 'DangBan', 2, 2, 'NSƯT Hữu Châu, Đại Nghĩa, Hồng Ánh'),
(9, 'SAIGON SAKE FEST 2026', 'saigon-sake-fest', 'Lễ hội ẩm thực và rượu Sake Nhật Bản.', '2027-12-13 18:00:00', 'Terrassa, 2nd Floor', 'trangchu/images/anh12.png', 'trangchu/images/anh12.png', 'DangBan', 1, 3, NULL),
(10, 'NHÀ XƯỞNG RỒNG Fan Meeting', 'nha-xuong-rong-fm', 'Sự kiện giao lưu cùng các diễn viên tại Seoul.', '2027-11-11 18:30:00', 'Yonsei University, Seoul', 'trangchu/images/anh13.png', 'trangchu/images/anh13.png', 'DangBan', 1, 1, 'Bùi Công Nam, Thanh Duy, Duy Khánh, Thiên Minh'),
(11, 'JSOLL OEOE The First Mini Album Showcase', 'jsoll-oeoe', 'Ra mắt album đầu tay của JSOLL.', '2027-11-25 19:00:00', 'TP.HCM', 'trangchu/images/anh14.png', 'trangchu/images/anh14.png', 'DangBan', 1, 1, 'JSOLL'),
(12, 'TRIỂN LÃM NGHỆ THUẬT CÔNG NGHỆ METASHOW', 'metashow-exhibition', 'Trải nghiệm kính thực tế ảo AR/MR.', '2027-11-20 10:00:00', 'Lầu 4, 10 Mai Chí Thọ', 'trangchu/images/anh15.png', 'trangchu/images/anh15.png', 'DangBan', 1, 3, NULL),
(13, 'CAPTAIN BOY MINI CONCERT MẶT CHẠM MẶT', 'captain-boy-concert', 'Mini concert của Captain Boy.', '2027-11-29 20:00:00', 'Nguyễn Du Stadium', 'trangchu/images/anh16.png', 'trangchu/images/anh16.png', 'DangBan', 1, 1, 'Captain Boy');



INSERT INTO ChuongTrinh (MaChuongTrinh, TenChuongTrinh, Slug, MoTa, NgayGioBatDau, DiaDiem, Poster, AnhBia, TrangThai, DonViToChucMaDonVi, LoaiChuongTrinhMaLoai, DanhSachNgheSi) VALUES
(14, 'Lớp Học Làm Vòng Hoa Giáng Sinh', 'lop-lam-vong-hoa-giang-sinh', 'Làm vòng nguyệt quế Giáng sinh handmade cùng chuyên gia.', '2027-12-30 09:00:00', 'Hồ Chí Minh', 'trangchu/images/anh17.png', 'trangchu/images/anh17.png', 'DangBan', 1, 3, NULL),
(15, 'Trải Nghiệm Làm Nến Thơm Trang Trí', 'trai-nghiem-nen-thom-trang-tri', 'Học làm nến thơm trang trí Giáng sinh độc đáo.', '2028-01-15 10:00:00', 'Hồ Chí Minh', 'trangchu/images/anh18.png', 'trangchu/images/anh18.png', 'DangBan', 1, 3, NULL),
(16, 'Chiếu Phim Kịch Thiếu Nhi - Phiêu Lưu Vương Quốc Tâm Hồn', 'chieu-phim-phieu-luu-vuong-quoc', 'Trải nghiệm vở kịch thiếu nhi đầy màu sắc và cảm xúc.', '2028-01-20 19:30:00', 'Hà Nội', 'trangchu/images/anh19.png', 'trangchu/images/anh19.png', 'DangBan', 1, 2, 'Oril Nguyễn'),
(17, 'Vở Kịch Bổ Lạc - VẤN VƠI TRÁNH VẠNG', 'vo-kich-van-voi-tranh-vang', 'Vở kịch hài hước dành cho cả gia đình.', '2027-12-30 19:00:00', 'Hà Nội', 'trangchu/images/anh20.png', 'trangchu/images/anh20.png', 'DangBan', 2, 2, 'Đoàn kịch Bổ Lạc'),
(18, 'Biểu Diễn Rạp Khấn Quang Đô - Red Scarf Theatre', 'bieu-dien-rap-khan-quang-do', 'Biểu diễn sân khấu nghệ thuật đương đại hàng tuần.', '2028-01-05 19:30:00', 'Hà Nội', 'trangchu/images/anh21.png', 'trangchu/images/anh21.png', 'DangBan', 1, 2, 'Key Connection Production'),
(19, 'Khóa Học Trang Trí Bánh Nghệ Thuật', 'khoa-hoc-trang-tri-banh', 'Học cách trang trí bánh nghệ thuật với hoa và kem.', '2028-01-10 10:00:00', 'Hồ Chí Minh', 'trangchu/images/anh22.png', 'trangchu/images/anh22.png', 'DangBan', 1, 4, NULL),
(20, 'Triển Lãm SUBICHA Merchandise Collection', 'trien-lam-subicha-merchandise', 'Triển lãm và bán hàng bộ sưu tập merchandise Subicha độc quyền.', '2028-01-12 09:00:00', 'Hồ Chí Minh', 'trangchu/images/anh23.png', 'trangchu/images/anh23.png', 'DangBan', 1, 3, NULL),
(21, 'Lớp Học Làm Bánh Moss Cake Trang Trí Hoa', 'lop-lam-banh-moss-cake', 'Học làm và trang trí bánh moss cake với hoa tươi.', '2028-01-18 14:00:00', 'Đà Lạt', 'trangchu/images/anh24.png', 'trangchu/images/anh24.png', 'DangBan', 1, 3, NULL),
(22, 'Tour Tham Quan Vườn Hoa Sen Đà Lạt', 'tour-vuon-hoa-sen-da-lat', 'Trải nghiệm không gian vườn hoa sen thơ mộng tại Đà Lạt.', '2028-02-01 08:00:00', 'Đà Lạt', 'trangchu/images/anh25.png', 'trangchu/images/anh25.png', 'DangBan', 1, 4, NULL),
(23, 'Trải Nghiệm Làm Nước Hoa Handmade', 'trai-nghiem-nuoc-hoa-handmade', 'Khám phá nghệ thuật pha chế nước hoa cá nhân hóa.', '2028-02-14 10:00:00', 'Hồ Chí Minh', 'trangchu/images/anh26.png', 'trangchu/images/anh26.png', 'DangBan', 1, 4, NULL);
-- 5.5 Sơ Đồ & Vé (references ChuongTrinh)
INSERT INTO SoDoChoNgoi (MaSoDo, ChuongTrinhMaChuongTrinh) VALUES 
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6), (7, 7), (8, 8), (9, 9), (10, 10), (11, 11), (12, 12), (13, 13);

-- LoaiChoNgoi (references SoDoChoNgoi)
INSERT INTO LoaiChoNgoi (TenLoaiCho, GiaVe, SoLuongCho, SoDoChoNgoiMaSoDo, MoTa) VALUES
('VVIP', 5000000, 50, 1, 'Khu vực gần sân khấu nhất.'), ('GA', 1000000, 5000, 1, 'Khu vực đứng tự do.'),
('Vé Tiêu Chuẩn', 350000, 200, 2, 'Ghế tiêu chuẩn.'),
('Vé Tham Dự', 500000, 30, 3, 'Vé tham dự Workshop.'),
('Early Bird', 450000, 100, 4, 'Vé mua sớm.'),
('VIP', 3800000, 500, 5, 'Khu vực gần sân khấu nhất.'), ('Standard', 1500000, 5000, 5, 'Khu vực đứng tự do.'),
('GA Early Bird', 400000, 1000, 6, 'Vé mua sớm.'), ('GA Regular', 550000, 2000, 6, 'Vé tiêu chuẩn khu vực đứng.'),
('VIP Dinner', 10000000, 50, 7, 'Bao gồm rượu vang cho mỗi món ăn.'), ('Standard', 5000000, 100, 7, 'Bao gồm bữa tối 5 món.'),
('Hàng A-C', 550000, 30, 8, 'Hàng ghế đầu.'), ('Hàng Thường', 350000, 150, 8, 'Ghế tiêu chuẩn.'),
('Vé vào cửa', 150000, 5000, 9, 'Vé vào cửa và thưởng thức nhạc.'), ('Vé Premium', 450000, 1000, 9, 'Bao gồm 3 ly thử Sake.'),
('VVIP Package', 890000, 50, 10, 'Ưu tiên chụp ảnh cùng nghệ sĩ.'), ('General', 390000, 500, 10, 'Khu vực ngồi tự do.'),
('Standard', 200000, 500, 11, 'Vé vào cửa.'),
('Vé Thường', 250000, 1000, 12, 'Vé vào cổng chung.'), ('Vé AR/MR', 400000, 200, 12, 'Bao gồm 1 lượt trải nghiệm kính VR.'),
('VVIP', 600000, 100, 13, 'Ghế đẹp nhất.'), ('Standard', 300000, 500, 13, 'Vé vào cửa chung.');

-- ==================================================
-- 1. TẠO SƠ ĐỒ CHỖ NGỒI (Cho Chương trình 14 -> 23)
-- ==================================================
INSERT INTO SoDoChoNgoi (MaSoDo, ChuongTrinhMaChuongTrinh) VALUES 
(14, 14), -- Lớp Học Làm Vòng Hoa
(15, 15), -- Làm Nến Thơm
(16, 16), -- Kịch Phiêu Lưu
(17, 17), -- Kịch Bổ Lạc
(18, 18), -- Rạp Khấn Quang Đô
(19, 19), -- Trang Trí Bánh
(20, 20), -- Triển Lãm Subicha
(21, 21), -- Bánh Moss Cake
(22, 22), -- Tour Hoa Sen
(23, 23); -- Nước Hoa Handmade

-- ==================================================
-- 2. TẠO LOẠI VÉ (Cho Sơ đồ 14 -> 23)
-- ==================================================
INSERT INTO LoaiChoNgoi (TenLoaiCho, GiaVe, SoLuongCho, SoDoChoNgoiMaSoDo, MoTa) VALUES
-- Event 14: Workshop Vòng Hoa
('Vé Tham Dự', 550000, 20, 14, 'Bao gồm nguyên liệu làm vòng hoa.'),

-- Event 15: Workshop Nến Thơm
('Vé Cá Nhân', 450000, 25, 15, 'Tự tay làm 1 hũ nến thơm.'),
('Combo Đôi', 850000, 10, 15, 'Vé ưu đãi cho 2 người.'),

-- Event 16: Kịch Thiếu Nhi
('Vé Người Lớn', 200000, 150, 16, 'Dành cho khán giả trên 12 tuổi.'),
('Vé Trẻ Em', 150000, 100, 16, 'Dành cho trẻ em dưới 12 tuổi.'),

-- Event 17: Kịch Bổ Lạc
('Hàng Ghế VIP', 400000, 50, 17, 'Vị trí trung tâm, nhìn rõ sân khấu.'),
('Hàng Ghế Thường', 250000, 200, 17, 'Vị trí tiêu chuẩn.'),

-- Event 18: Rạp Khấn Quang Đô
('General Admission', 300000, 100, 18, 'Vé tự do thưởng thức nghệ thuật.'),

-- Event 19: Workshop Bánh Nghệ Thuật
('Học Phí Cơ Bản', 800000, 15, 19, 'Bao gồm bánh và dụng cụ trang trí.'),

-- Event 20: Triển Lãm Subicha
('Vé Vào Cửa', 50000, 500, 20, 'Vé tham quan triển lãm.'),
('Vé VIP Merchandise', 500000, 50, 20, 'Bao gồm vé vào cửa và bộ quà tặng.'),

-- Event 21: Workshop Moss Cake Đà Lạt
('Vé Workshop', 600000, 20, 21, 'Học làm bánh trong không gian Đà Lạt.'),

-- Event 22: Tour Hoa Sen
('Vé Tham Quan', 100000, 300, 22, 'Vé vào cổng vườn hoa.'),
('Vé Chụp Ảnh', 250000, 50, 22, 'Bao gồm thợ chụp ảnh đi kèm 30p.'),

-- Event 23: Workshop Nước Hoa
('Gói Tiêu Chuẩn', 500000, 30, 23, 'Pha chế 1 chai nước hoa 10ml.'),
('Gói Cao Cấp', 890000, 10, 23, 'Pha chế 1 chai 30ml và thiết kế nhãn chai.');
