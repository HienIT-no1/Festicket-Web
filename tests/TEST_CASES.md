# Danh sách Test Case tự động (Festicket)

Bộ test chạy độc lập bằng `npm test` (`node --test`), mock `db.query` để chạy không cần bật MySQL.

## 1. Đăng ký & Đăng nhập (`tests/auth.test.js`)

| Mã | Chức năng | Đầu vào / Điều kiện | Kết quả mong đợi |
| :--- | :--- | :--- | :--- |
| **AUTH01** | Validate email | Gọi `isValidEmailBackend` với email đúng & sai | Hợp lệ trả `true`; sai định dạng trả `false` |
| **AUTH02** | Đăng ký (email sai) | `POST /api/register` email `khong-hop-le` | HTTP `400`, `success: false` |
| **AUTH03** | Đăng ký (mật khẩu ngắn) | `POST /api/register` mật khẩu `"123"` (< 6 ký tự) | HTTP `400`, `success: false` |
| **AUTH04** | Đăng ký trùng email | `POST /api/register` khi DB trả `ER_DUP_ENTRY` | HTTP `400`, `success: false`, báo email đã sử dụng |
| **AUTH05** | Đăng ký thành công | `POST /api/register` dữ liệu hợp lệ | HTTP `200`, `success: true` |
| **AUTH06** | Đăng nhập User thành công | `POST /api/login` đúng email + mật khẩu (bcrypt match) | HTTP `200`, `success: true`, `user.role === 'User'` |
| **AUTH07** | Đăng nhập User sai mật khẩu | `POST /api/login` đúng email nhưng sai mật khẩu | HTTP `401`, `success: false` |
| **AUTH08** | Đăng nhập không tồn tại | `POST /api/login` email không có ở cả Admin & User | HTTP `401`, `success: false` |
| **AUTH09** | Đăng nhập Quản trị (Moderator) | `POST /api/login` tài khoản `NguoiQuanLy` (`VaiTro: 'Moderator'`) | HTTP `200`, `success: true`, `user.role === 'Moderator'` |
| **AUTH10** | Quản trị không đủ quyền | `POST /api/login` tài khoản `NguoiQuanLy` (`VaiTro: 'Support'`) | HTTP `403`, `success: false` |

## 2. Trang chủ, Sự kiện & Đơn hàng (`tests/api.test.js`)

| Mã | Chức năng | Đầu vào / Điều kiện | Kết quả mong đợi |
| :--- | :--- | :--- | :--- |
| **API01** | Trang chủ | `GET /` | HTTP `200`, trả HTML chứa `Festicket` |
| **API02** | Danh sách sự kiện | `GET /api/events` (mock DB trả 1 sự kiện) | HTTP `200`, trả mảng chứa đúng sự kiện |
| **API03** | Khởi tạo đơn hàng thiếu vé | `POST /api/order/initialize` `selectedTickets: []` | HTTP `400`, `success: false` |
| **API04** | Cập nhật trạng thái đơn sai | `PUT /api/orders/1/status` với `status: "TrangThaiLao"` | HTTP `400`, `success: false` |
