"""Capture real UI views on an isolated runner, using disposable example data."""
from pathlib import Path
from secrets import token_hex
from urllib.parse import urlsplit
import sys
from playwright.sync_api import sync_playwright

import asyncio
import threading
import ipaddress
address = str(ipaddress.ip_address(sys.argv[1]))
ready = threading.Event()

async def stream(src, dst):
    try:
        while data := await src.read(65536):
            dst.write(data)
            await dst.drain()
    finally:
        dst.close()

async def handle(reader, writer):
    rx, tx = await asyncio.open_connection(address, 3000)
    await asyncio.gather(stream(reader, tx), stream(rx, writer))

async def serve():
    server = await asyncio.start_server(handle, '127.0.0.1', 37255)
    ready.set()
    await server.serve_forever()

threading.Thread(target=asyncio.run, args=(serve(),), daemon=True).start()
assert ready.wait(5)
root = 'http://127.0.0.1:37255'
email = 'alex@example.org'
secret = token_hex(18) + 'Aa9!'
with sync_playwright() as pw:
    browser = pw.chromium.launch(args=['--no-proxy-server'])
    page = browser.new_page(viewport={'width': 1440, 'height': 696}, device_scale_factor=2, locale='en-US', service_workers='block')
    import re
    def diagnostic(text):
        if re.search(r'password|token|key|secret|cookie|bearer|@', text, re.I):
            return
        print(re.sub(r'[A-Za-z0-9_-]{18,}', '[omitted]', text.split('?')[0])[:115])
    page.on('pageerror', lambda e: diagnostic(str(e)))
    page.on('console', lambda e: diagnostic(e.text) if e.type == 'error' else None)
    page.route('**/*', lambda route: route.continue_() if route.request.url.startswith(root + '/') else route.abort())
    response = page.request.post(root + '/api/v1/auth/signup', data=dict(_name='Alex', email=email, password=secret, passwordConfirm=secret), max_redirects=0)
    assert response.status == 201, response.status
    page.goto(root + '/auth/login')
    page.locator('input[type=email]').fill(email)
    page.locator('input[type=password]').fill(secret)
    page.locator('button[type=submit]').click()
    page.wait_for_url('**/onboarding')
    page.get_by_role('button', name='Skip', exact=True).click()
    page.wait_for_url('**/home')
    Path('views').mkdir()
    for i, path in enumerate(['/home', '/settings/links', '/settings/appearance', '/settings/search', '/settings/widgets'], 1):
        page.goto(root + path)
        page.wait_for_timeout(3200)
        assert urlsplit(page.url).path == path and not page.locator('input[type=password]').count()
        assert not page.get_by_text('Application error', exact=False).count()
        page.screenshot(path=f'views/{i}.png')
        assert not page.get_by_text('Reload', exact=True).count(), path
        print(path, 'rendered')
    browser.close()
