import fs from 'node:fs';
import path from 'node:path';

const DEBUG_URL = process.env.CHROME_DEBUG_URL || 'http://127.0.0.1:9222';
const APP_URL = process.env.APP_URL || 'http://127.0.0.1:8000';
const OUTPUT_DIR = path.resolve(process.argv[2] || 'report_assets/screenshots');

fs.mkdirSync(OUTPUT_DIR, { recursive: true });

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function createTarget() {
    const response = await fetch(`${DEBUG_URL}/json/new?about:blank`, { method: 'PUT' });
    if (!response.ok) throw new Error(`Could not create Chrome target: ${response.status}`);
    return response.json();
}

class CdpClient {
    constructor(url) {
        this.socket = new WebSocket(url);
        this.nextId = 1;
        this.pending = new Map();
        this.waiters = new Map();
    }

    async connect() {
        await new Promise((resolve, reject) => {
            this.socket.addEventListener('open', resolve, { once: true });
            this.socket.addEventListener('error', reject, { once: true });
        });
        this.socket.addEventListener('message', (event) => {
            const message = JSON.parse(event.data);
            if (message.id) {
                const request = this.pending.get(message.id);
                if (!request) return;
                this.pending.delete(message.id);
                if (message.error) request.reject(new Error(message.error.message));
                else request.resolve(message.result || {});
                return;
            }
            const queue = this.waiters.get(message.method);
            if (queue?.length) queue.shift()(message.params || {});
        });
    }

    send(method, params = {}) {
        const id = this.nextId++;
        return new Promise((resolve, reject) => {
            this.pending.set(id, { resolve, reject });
            this.socket.send(JSON.stringify({ id, method, params }));
        });
    }

    waitFor(method, timeout = 20000) {
        return new Promise((resolve, reject) => {
            const queue = this.waiters.get(method) || [];
            const done = (params) => {
                clearTimeout(timer);
                resolve(params);
            };
            queue.push(done);
            this.waiters.set(method, queue);
            const timer = setTimeout(() => {
                const current = this.waiters.get(method) || [];
                this.waiters.set(method, current.filter((item) => item !== done));
                reject(new Error(`Timed out waiting for ${method}`));
            }, timeout);
        });
    }

    close() {
        this.socket.close();
    }
}

async function navigate(client, url) {
    const loaded = client.waitFor('Page.loadEventFired').catch(() => null);
    await client.send('Page.navigate', { url });
    await loaded;
    await sleep(1800);
}

async function capture(client, name, url) {
    await navigate(client, url);
    const location = await client.send('Runtime.evaluate', {
        expression: 'location.href',
        returnByValue: true,
    });
    const result = await client.send('Page.captureScreenshot', {
        format: 'png',
        fromSurface: true,
        captureBeyondViewport: false,
    });
    const output = path.join(OUTPUT_DIR, `${name}.png`);
    fs.writeFileSync(output, Buffer.from(result.data, 'base64'));
    process.stdout.write(`${name}\t${location.result?.value || url}\t${output}\n`);
}

const target = await createTarget();
const client = new CdpClient(target.webSocketDebuggerUrl);
await client.connect();
await client.send('Page.enable');
await client.send('Runtime.enable');
await client.send('Network.enable');
await client.send('Emulation.setDeviceMetricsOverride', {
    width: 1440,
    height: 1000,
    deviceScaleFactor: 1,
    mobile: false,
});

await capture(client, '01-login', `${APP_URL}/login`);

const loginLoaded = client.waitFor('Page.loadEventFired').catch(() => null);
await client.send('Runtime.evaluate', {
    expression: `(() => {
        const form = document.querySelector('form.login-form');
        form.querySelector('input[name="email"]').value = 'admin@rasi.com';
        form.querySelector('input[name="password"]').value = 'password';
        form.submit();
        return true;
    })()`,
    returnByValue: true,
});
await loginLoaded;
await sleep(1800);

const authenticated = await client.send('Runtime.evaluate', {
    expression: 'location.pathname',
    returnByValue: true,
});
if (!String(authenticated.result?.value || '').includes('dashboard')) {
    throw new Error(`Login failed; browser remained at ${authenticated.result?.value}`);
}

const captures = [
    ['02-dashboard', '/dashboard'],
    ['03-products', '/products'],
    ['04-categories', '/categories'],
    ['05-customers', '/customers'],
    ['06-orders', '/orders'],
    ['07-inventory', '/inventory'],
    ['08-reports', '/reports'],
    ['09-pos', '/pos'],
    ['10-invoice', '/orders/1/invoice'],
    ['11-settings', '/settings'],
    ['12-suppliers', '/suppliers'],
    ['13-purchases', '/purchase-items'],
    ['14-payments', '/payments'],
];

for (const [name, route] of captures) {
    await capture(client, name, `${APP_URL}${route}`);
}

await capture(
    client,
    '15-database',
    'http://127.0.0.1/phpmyadmin/index.php?route=/database/structure&db=erp_0972',
);

client.close();
