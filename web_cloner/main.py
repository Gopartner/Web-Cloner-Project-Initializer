import sys
import os
from pathlib import Path
from core.browser import render_page
from core.downloader import gather_assets
from core.builder import build_next15_structure
from core.utils import mkdir, log, validate_url, setup_logging

def clone_website(url: str):
    """Main function to clone website"""
    setup_logging()
    
    if not validate_url(url):
        log(f"❌ URL tidak valid: {url}", "error")
        sys.exit(1)
    
    try:
        log(f"🚀 Memulai proses cloning: {url}")
        
        from config import settings
        mkdir(settings.RESULTS_DIR)
        
        # Render page
        html = render_page(url)
        
        if not html or len(html.strip()) < 100:
            log("❌ Halaman yang di-render terlalu pendek atau kosong", "error")
            sys.exit(1)
        
        # Download assets
        assets_dir = Path(settings.RESULTS_DIR) / "assets"
        html = gather_assets(html, url, assets_dir)
        
        # Build Next.js structure
        build_next15_structure(settings.BASE_DIR, url, html)
        
        log("🎉 Proses clone selesai!")
        log("📂 Hasil clone dapat ditemukan di: data/results/run_clone_app")
        
    except Exception as e:
        log(f"❌ Error selama proses cloning: {e}", "error")
        sys.exit(1)

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python main.py <url>")
        print("Example: python main.py https://example.com")
        sys.exit(1)
    
    url = sys.argv[1]
    clone_website(url)
