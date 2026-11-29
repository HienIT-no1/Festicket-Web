const { describe, it, before, after, afterEach } = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const { app, db, isValidEmailBackend } = require('../server');

let server;
let baseUrl;
const originalQuery = db.query.bind(db);

async function postJson(endpoint, payload) {
    const response = await fetch(`${baseUrl}${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload)
    });
    const body = await response.json();
    return { status: response.status, body };
}

describe('Auth (Đăng ký & Đăng nhập) - Automated Tests', () => {
    before(async () => {
        await new Promise((resolve) => {
            server = app.listen(0, '127.0.0.1', () => {
                const { port } = server.address();
                baseUrl = `http://127.0.0.1:${port}`;
                resolve();
            });
        });
    });

    afterEach(() => {
        db.query = originalQuery;
    });

    after(async () => {
        await new Promise((resolve, reject) => {
            server.close((err) => (err ? reject(err) : resolve()));
        });
    });

    // --- ĐĂNG KÝ (/api/register) ---
    it('AUTH01: isValidEmailBackend kiểm tra định dạng email hợp lệ và không hợp lệ', () => {
        assert.equal(isValidEmailBackend('user.test@example.com'), true);
        assert.equal(isValidEmailBackend('sai-email'), false);
        assert.equal(isValidEmailBackend('.leading@example.com'), false);
        assert.equal(isValidEmailBackend('double..dot@example.com'), false);
    });

    it('AUTH02: Đăng ký thất bại khi email sai định dạng', async () => {
        const { status, body } = await postJson('/api/register', {
            email: 'khong-hop-le',
            hoTen: 'Nguyen Van A',
            password: 'password123'
        });
        assert.equal(status, 400);
        assert.equal(body.success, false);
    });

    it('AUTH03: Đăng ký thất bại khi mật khẩu dưới 6 ký tự', async () => {
        const { status, body } = await postJson('/api/register', {
            email: 'test@example.com',
            hoTen: 'Nguyen Van A',
            password: '123'
        });
        assert.equal(status, 400);
        assert.equal(body.success, false);
    });

    it('AUTH04: Đăng ký thất bại khi email đã tồn tại trong DB', async () => {
        db.query = (_sql, _params, cb) => cb({ code: 'ER_DUP_ENTRY' });

        const { status, body } = await postJson('/api/register', {
            email: 'trung@example.com',
            hoTen: 'Nguyen Van A',
            password: 'password123'
        });
        assert.equal(status, 400);
        assert.equal(body.success, false);
        assert.match(body.message, /đã được sử dụng/i);
    });

    it('AUTH05: Đăng ký thành công với thông tin hợp lệ', async () => {
        db.query = (_sql, _params, cb) => cb(null, { insertId: 101 });

        const { status, body } = await postJson('/api/register', {
            email: 'moi@example.com',
            hoTen: 'Nguyen Van A',
            password: 'password123'
        });
        assert.equal(status, 200);
        assert.equal(body.success, true);
    });

    // --- ĐĂNG NHẬP (/api/login) ---
    it('AUTH06: Đăng nhập User thành công khi đúng email và mật khẩu', async () => {
        const hashedPassword = bcrypt.hashSync('MatKhau123', 10);
        db.query = (sql, _params, cb) => {
            if (sql.includes('FROM NguoiQuanLy')) return cb(null, []);
            return cb(null, [{
                MaNMV: 10,
                HoTen: 'Khach Hang A',
                Email: 'user@example.com',
                MatKhau: hashedPassword
            }]);
        };

        const { status, body } = await postJson('/api/login', {
            email: 'user@example.com',
            password: 'MatKhau123'
        });
        assert.equal(status, 200);
        assert.equal(body.success, true);
        assert.equal(body.user.role, 'User');
        assert.equal(body.user.email, 'user@example.com');
    });

    it('AUTH07: Đăng nhập User thất bại khi sai mật khẩu', async () => {
        const hashedPassword = bcrypt.hashSync('MatKhauDung', 10);
        db.query = (sql, _params, cb) => {
            if (sql.includes('FROM NguoiQuanLy')) return cb(null, []);
            return cb(null, [{
                MaNMV: 10,
                HoTen: 'Khach Hang A',
                Email: 'user@example.com',
                MatKhau: hashedPassword
            }]);
        };

        const { status, body } = await postJson('/api/login', {
            email: 'user@example.com',
            password: 'MatKhauSai'
        });
        assert.equal(status, 401);
        assert.equal(body.success, false);
    });

    it('AUTH08: Đăng nhập thất bại khi tài khoản không tồn tại', async () => {
        db.query = (_sql, _params, cb) => cb(null, []);

        const { status, body } = await postJson('/api/login', {
            email: 'khongtontai@example.com',
            password: 'password123'
        });
        assert.equal(status, 401);
        assert.equal(body.success, false);
    });

    it('AUTH09: Đăng nhập Quản trị (Moderator) thành công', async () => {
        db.query = (sql, _params, cb) => {
            if (sql.includes('FROM NguoiQuanLy')) {
                return cb(null, [{
                    MaQuanLy: 1,
                    HoTen: 'Admin System',
                    Email: 'admin@ticket.vn',
                    MatKhau: '123456',
                    VaiTro: 'Moderator'
                }]);
            }
            return cb(null, []);
        };

        const { status, body } = await postJson('/api/login', {
            email: 'admin@ticket.vn',
            password: '123456'
        });
        assert.equal(status, 200);
        assert.equal(body.success, true);
        assert.equal(body.user.role, 'Moderator');
    });

    it('AUTH10: Từ chối đăng nhập Quản trị (403) nếu VaiTro không phải Moderator', async () => {
        db.query = (sql, _params, cb) => {
            if (sql.includes('FROM NguoiQuanLy')) {
                return cb(null, [{
                    MaQuanLy: 2,
                    HoTen: 'Support Staff',
                    Email: 'support@ticket.vn',
                    MatKhau: '123456',
                    VaiTro: 'Support'
                }]);
            }
            return cb(null, []);
        };

        const { status, body } = await postJson('/api/login', {
            email: 'support@ticket.vn',
            password: '123456'
        });
        assert.equal(status, 403);
        assert.equal(body.success, false);
    });
});

