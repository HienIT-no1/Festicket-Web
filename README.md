# Festicket — Hệ thống Bán & Đặt Vé Sự Kiện Trực Tuyến

**Festicket** là ứng dụng web hỗ trợ tìm kiếm, đặt mua vé sự kiện trực tuyến, quản lý chương trình cho nhà tổ chức và vận hành hệ thống dành cho quản trị viên.

---

## Mục lục

- [Tính năng chính](#-tính-năng-chính)
- [Công nghệ sử dụng](#-công-nghệ-sử-dụng)
- [Cấu trúc thư mục](#-cấu-trúc-thư-mục)
- [Cài đặt & Chạy dự án](#-cài-đặt--chạy-dự-án)
- [Cấu hình biến môi trường](#-cấu-hình-biến-môi-trường)
- [Nhóm API chính](#-nhóm-api-chính)

---

## ✨ Tính năng chính

### 1. Dành cho Người mua vé
- **Tài khoản & Bảo mật**: Đăng ký, đăng nhập (mã hóa mật khẩu bằng `bcryptjs`), chỉnh sửa thông tin cá nhân và khôi phục mật khẩu bằng mã OTP gửi qua email.
- **Khám phá & Tìm kiếm sự kiện**: Trang chủ hiển thị banner, sự kiện xu hướng và danh sách theo thể loại (*Nhạc sống*, *Sân khấu & Nghệ thuật*, *Thể thao*, *Khác*); hỗ trợ tìm kiếm theo từ khóa, địa điểm, danh mục và khoảng thời gian.
- **Đặt vé & Thanh toán**: Xem chi tiết chương trình, chọn loại chỗ ngồi/hạng vé, giữ chỗ theo thời gian đếm ngược và ghi nhận thanh toán đơn hàng.
- **Vé điện tử**: Xem danh sách vé đã mua kèm mã QR phục vụ check-in.

### 2. Dành cho Nhà tổ chức (Organizer)
- **Tạo chương trình**: Thiết lập thông tin sự kiện, tải ảnh poster/cover và cấu hình sơ đồ chỗ ngồi, hạng vé, giá vé.
- **Quản lý sự kiện của tôi**: Theo dõi và quản lý các chương trình đã tạo.

### 3. Dành cho Quản trị viên (Admin Dashboard)
- **Dashboard & Thống kê**: Theo dõi tổng doanh thu, số vé đã bán, số đơn hàng, người dùng mới cùng các biểu đồ doanh thu 30 ngày, đơn hàng theo ngày và tỷ lệ vé.
- **Quản lý hệ thống**: Quản lý người mua vé, kiểm duyệt/quản lý chương trình, xác nhận giao dịch thanh toán, quản lý đơn hàng và tra cứu vé/mã QR theo từng đơn.

---

## 🛠 Công nghệ sử dụng

- **Backend**: Node.js (`>= 14.0.0`), Express (`^4.18.2`), `cors`, `bcryptjs`, `nodemailer`
- **Cơ sở dữ liệu**: MySQL (`mysql2` Connection Pool, hỗ trợ SSL TLSv1.2 cho TiDB Cloud Serverless)
- **Frontend**: HTML5, CSS3, Vanilla JavaScript, Font Awesome, Tailwind CSS (CDN), Chart.js, QRCode.js

---

## 📁 Cấu trúc thư mục

```text
fresticket/
├── server.js                  # Express server và toàn bộ REST API
├── header.js                  # Logic xác thực & điều hướng header dùng chung
├── database.sql               # Script khởi tạo schema & dữ liệu mẫu VeSuKienDB
├── dump_db.js                 # Script xuất dữ liệu MySQL VeSuKienDB ra file SQL
├── Dockerfile                 # Đóng gói ứng dụng Node.js
├── docker-compose.yml         # Khởi chạy đồng thời App (Node) + Database (MySQL)
├── .dockerignore              # Loại trừ file không cần thiết khi build Docker image
├── .env.example               # Mẫu biến môi trường (copy thành .env trước khi chạy)
├── package.json               # Khai báo dependencies và scripts
├── admin/                     # Giao diện & module quản trị (Dashboard, User, Event, Order, Payment, QR, Thống kê)
├── trangchu/                  # Trang chủ & tài nguyên hình ảnh
├── timkiem/                   # Trang tìm kiếm & lọc sự kiện
├── chuongtrinh/               # Trang chi tiết chương trình
├── chonve/                    # Trang chọn hạng vé / chỗ ngồi
├── phuongthucthanhtoan/       # Trang chọn phương thức & xác nhận thanh toán
├── vecuatoi/                  # Trang xem vé đã mua & mã QR
├── taikhoancuatoi/            # Trang quản lý thông tin tài khoản
├── taochuongtrinh/            # Trang tạo chương trình mới cho nhà tổ chức
├── sukiencuatoi/              # Trang quản lý chương trình của nhà tổ chức
└── quenmatkhau/               # Trang đặt lại mật khẩu qua OTP
```

---

## 🚀 Cài đặt & Chạy dự án

### Cách 1: Chạy nhanh bằng Docker (Khuyên dùng — không cần cài Node.js hay MySQL)

1. Cài đặt và bật **Docker Desktop**.
2. Clone repository, tạo file `.env` từ mẫu và điền mật khẩu (`DB_PASSWORD`):
   ```bash
   git clone https://github.com/HienIT-no1/Festicket-Web.git
   cd Festicket-Web
   cp .env.example .env
   ```
3. Chỉnh `DB_PASSWORD` (và `MAIL_USER`, `MAIL_PASS` nếu cần gửi email) trong `.env`, sau đó khởi chạy:
   ```bash
   docker compose up -d --build
   ```
4. Truy cập ứng dụng tại: `http://localhost:3000` (MySQL container mở thêm cổng `3307` nếu cần kết nối từ Workbench).
5. Các lệnh quản lý thường dùng:
   - Xem log: `docker compose logs -f`
   - Dừng container (giữ lại dữ liệu DB): `docker compose down`
   - Dừng và xóa cả dữ liệu DB + image để dọn sạch: `docker compose down -v --rmi all`

---

### Cách 2: Chạy thủ công trên máy (Node.js + MySQL local)

#### Yêu cầu hệ thống
- [Node.js](https://nodejs.org/) phiên bản `>= 14.0.0`
- MySQL Server (hoặc TiDB Cloud tương thích MySQL)

#### Các bước thực hiện

1. **Clone repository và cài thư viện**
   ```bash
   git clone https://github.com/HienIT-no1/Festicket-Web.git
   cd Festicket-Web
   npm install
   cp .env.example .env
   ```
   *(Cập nhật thông tin kết nối MySQL và email trong file `.env`.)*

2. **Khởi tạo cơ sở dữ liệu**
   - Import file [database.sql](database.sql) vào MySQL Server để tạo database `VeSuKienDB` và dữ liệu mẫu.
   - *(Tùy chọn)* Có thể chạy `node dump_db.js` để xuất database đang chạy ra file `dump_VeSuKienDB.sql`.

3. **Khởi chạy server**
   ```bash
   npm start
   ```
   *(Hoặc `npm run dev` để tự reload với `nodemon`)*

4. **Truy cập ứng dụng**
   - Mở trình duyệt tại: `http://localhost:3000` (hoặc cổng được cấu hình qua `PORT`).

---

## ⚙️ Cấu hình biến môi trường

Sao chép [.env.example](.env.example) thành `.env` (file `.env` đã được bỏ qua bởi `.gitignore` và `.dockerignore`).

| Biến | Mô tả | Mặc định |
| :--- | :--- | :--- |
| `PORT` | Cổng chạy server Express | `3000` |
| `DB_HOST` | Địa chỉ máy chủ MySQL / TiDB | `localhost` |
| `DB_PORT` | Cổng kết nối MySQL | `3306` |
| `DB_USER` | Tên đăng nhập cơ sở dữ liệu | `root` |
| `DB_PASSWORD` | Mật khẩu cơ sở dữ liệu (**bắt buộc thiết lập trong `.env`**) | *(rỗng)* |
| `DB_NAME` | Tên cơ sở dữ liệu | `VeSuKienDB` |
| `DB_SSL` | Bật SSL (`TLSv1.2`) khi kết nối cloud DB (`true` / `false`) | `false` |
| `MAIL_USER` | Gmail gửi vé QR & mã OTP (tùy chọn) | *(rỗng)* |
| `MAIL_PASS` | Gmail App Password tương ứng với `MAIL_USER` | *(rỗng)* |

> **Lưu ý**: Khi triển khai với các dịch vụ cloud như TiDB Cloud Serverless, hãy đặt `DB_SSL=true`. Tuyệt đối không commit file `.env` chứa thông tin nhạy cảm lên Git.

---

## 🔌 Nhóm API chính

- **Xác thực & Tài khoản**: `/api/register`, `/api/login`, `/api/auth/forgot-password`, `/api/auth/reset-password`, `/api/users/:id`
- **Sự kiện & Vé**: `/api/events`, `/api/events/:id`, `/api/events/:id/tickets`
- **Đặt vé & Thanh toán**: `/api/order/initialize`, `/api/payment/methods`, `/api/payment/record`, `/api/orders/:id/status`, `/api/users/:userId/orders`, `/api/orders/:orderCode/tickets`
- **Nhà tổ chức**: `/api/organizer/my-events`, `/api/organizer/events/:id`
- **Quản trị (Admin)**: `/api/admin/users`, `/api/admin/events`, `/api/admin/payments`, `/api/orders/admin`, `/api/admin/tickets-by-order`, `/api/admin/stats/*`
