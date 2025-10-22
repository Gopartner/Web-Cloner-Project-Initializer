from playwright.sync_api import sync_playwright, TimeoutError as PlaywrightTimeoutError
from core.utils import log
from config import settings

def render_page(url: str) -> str:
    """Render page using Playwright and return HTML content"""
    log(f"🌐 Rendering: {url}")
    
    try:
        with sync_playwright() as p:
            browser = p.chromium.launch(
                headless=settings.HEADLESS,
                args=['--no-sandbox', '--disable-dev-shm-usage']
            )
            context = browser.new_context()
            page = context.new_page()
            
            # Set user agent and viewport
            page.set_user_agent(settings.USER_AGENT)
            page.set_viewport_size({"width": 1920, "height": 1080})
            
            # Navigate to page
            page.goto(url, wait_until="networkidle", timeout=settings.TIMEOUT)
            
            # Scroll to bottom to trigger lazy loading
            page.evaluate("window.scrollTo(0, document.body.scrollHeight)")
            page.wait_for_timeout(1000)  # Wait for any lazy-loaded content
            
            html = page.content()
            
            # Close browser
            context.close()
            browser.close()
            
            log(f"✅ Successfully rendered: {url}")
            return html
            
    except PlaywrightTimeoutError:
        log(f"❌ Timeout while loading: {url}", "error")
        raise
    except Exception as e:
        log(f"❌ Error rendering page: {e}", "error")
        raise
