"""Capture real UI views on an isolated runner, using disposable example data."""
from pathlib import Path
from secrets import token_hex
from urllib.parse import urlsplit
import sys
from playwright.sync_api import sync_playwright

root = 'http://' + str(__import__('ipaddress').ip_address(sys.argv[1])) + ':3000'
email = 'alex@example.org'
secret = token_hex(18) + 'Aa9!'
with sync_playwright() as pw:
    browser = pw.chromium.launch(args=['--no-proxy-server'])
    page = browser.new_page(viewport={'width': 1440, 'height': 696}, device_scale_factor=2, locale='en-US', service_workers='block')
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
    browser.close()
