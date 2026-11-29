const { describe, it, before, after, afterEach } = require('node:test');
const assert = require('node:assert/strict');
const { app, db } = require('../server');

let server;
let baseUrl;
const originalQuery = db.query.bind(db);

async function requestJson(endpoint, options = {}) {
    const response = await fetch(`${baseUrl}${endpoint}`, {
        headers: { 'Content-Type': 'application/json', ...(options.headers || {}) },
        ...options
    });
    const body = await response.json();
    return { status: response.status, body };
}

describe('Festicket Core API (Events & Orders) - Automated Tests', () => {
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

    it('API01: GET / trả về trang chủ HTML', async () => {
        const response = await fetch(`${baseUrl}/`);
        const html = await response.text();
        assert.equal(response.status, 200);
        assert.match(html, /Festicket/);
    });

    it('API02: GET /api/events trả về danh sách sự kiện', async () => {
        const mockEvents = [
            { MaChuongTrinh: 1, TenChuongTrinh: 'Live Concert Test', GiaKhoiDiem: 500000 }
        ];
        db.query = (_sql, _params, cb) => cb(null, mockEvents);

        const { status, body } = await requestJson('/api/events');
        assert.equal(status, 200);
        assert.equal(Array.isArray(body), true);
        assert.equal(body.length, 1);
        assert.equal(body[0].TenChuongTrinh, 'Live Concert Test');
    });

    it('API03: POST /api/order/initialize báo lỗi 400 khi thiếu vé hoặc user', async () => {
        const { status, body } = await requestJson('/api/order/initialize', {
            method: 'POST',
            body: JSON.stringify({ user_id: 1, selectedTickets: [], grandTotal: 0 })
        });
        assert.equal(status, 400);
        assert.equal(body.success, false);
    });

    it('API04: PUT /api/orders/:id/status từ chối trạng thái không hợp lệ', async () => {
        const { status, body } = await requestJson('/api/orders/1/status', {
            method: 'PUT',
            body: JSON.stringify({ status: 'TrangThaiLao' })
        });
        assert.equal(status, 400);
        assert.equal(body.success, false);
    });
});
