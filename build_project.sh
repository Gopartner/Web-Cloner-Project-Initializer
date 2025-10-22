#!/bin/bash
# ======================================================
# 🧱  Web Cloner Project Initializer (v4 Stable Cross-Platform)
# Author: Yudi Billy
# Assistant: ChatGPT
# Stack: Python + Playwright + BeautifulSoup + Next.js Converter
# ======================================================

set -e  # Stop execution jika ada error

PROJECT_NAME="web_cloner"
BASE_DIR="$(pwd)/$PROJECT_NAME"

# ===== Colors untuk output yang lebih baik =====
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# ===== Helper Functions =====
print_status() {
    echo -e "${BLUE}🧩${NC} $1"
}

print_success() {
    echo -e "${GREEN}✅${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠️${NC} $1"
}

print_error() {
    echo -e "${RED}❌${NC} $1"
}

print_header() {
    echo -e "${CYAN}$1${NC}"
}

# ===== Progress Bar yang kompatibel =====
progress() {
    local duration=$1
    local message=$2
    
    echo -ne "⏳ ${message} "
    
    # Simple progress tanpa bc calculation
    for ((i = 0; i < duration; i++)); do
        echo -n "▰"
        sleep 0.3
    done
    echo " ✅"
}

# ===== Check Dependencies =====
check_dependencies() {
    print_status "Memeriksa dependencies sistem..."
    
    if ! command -v python &> /dev/null && ! command -v python3 &> /dev/null; then
        print_error "Python tidak ditemukan. Silakan install Python terlebih dahulu."
        exit 1
    fi
    
    # Prioritaskan python3 jika tersedia
    if command -v python3 &> /dev/null; then
        PYTHON_CMD="python3"
    else
        PYTHON_CMD="python"
    fi
    
    print_success "Python ditemukan: $($PYTHON_CMD --version 2>&1)"
    
    if ! command -v pip &> /dev/null && ! command -v pip3 &> /dev/null; then
        print_error "pip tidak ditemukan."
        exit 1
    fi
}

# ===== Detect OS =====
detect_os() {
    case "$(uname -s)" in
        Darwin*)    OS="macOS" ;;
        Linux*)     OS="Linux" ;;
        MINGW*|CYGWIN*|MSYS*) OS="Windows" ;;
        *)          OS="UNKNOWN" ;;
    esac
    echo "$OS"
}

# ===== Cleanup on failure =====
cleanup_on_failure() {
    print_error "Terjadi error! Melakukan cleanup..."
    if [ -d "$BASE_DIR" ]; then
        rm -rf "$BASE_DIR"
        print_warning "Direktori $BASE_DIR dihapus karena error"
    fi
    exit 1
}

# Hapus trap sementara selama setup dependencies
# trap cleanup_on_failure ERR

# ===== Main Execution =====
print_header "🚀 Web Cloner Project Initializer"
print_header "=========================================="

OS=$(detect_os)
print_status "Sistem terdeteksi: $OS"

check_dependencies

print_status "Membuat project folder: $PROJECT_NAME"
if [ -d "$BASE_DIR" ]; then
    print_warning "Direktori $PROJECT_NAME sudah ada. Menghapus..."
    rm -rf "$BASE_DIR"
fi

progress 3 "Menyiapkan struktur folder"
mkdir -p "$BASE_DIR"/{config,core,cli,tests,data/{cache,logs,results},data/results/run_clone_app}

# ======================================================
# requirements.txt
# ======================================================
progress 2 "Menulis file requirements.txt"
cat > "$BASE_DIR/requirements.txt" << 'EOF'
playwright>=1.48.0
requests>=2.31.0
beautifulsoup4>=4.12.3
lxml>=5.2.1
jinja2>=3.1.4
tqdm>=4.66.3
rich>=13.9.2
pathlib2>=2.3.7; python_version < "3.4"
EOF

# ======================================================
# config/settings.py
# ======================================================
progress 2 "Menulis file settings.py"
cat > "$BASE_DIR/config/settings.py" << 'EOF'
import os
from pathlib import Path

BASE_DIR = Path(__file__).parent.parent
RESULTS_DIR = BASE_DIR / "data" / "results"
CACHE_DIR = BASE_DIR / "data" / "cache"
LOGS_DIR = BASE_DIR / "data" / "logs"

# Buat direktori jika belum ada
RESULTS_DIR.mkdir(parents=True, exist_ok=True)
CACHE_DIR.mkdir(parents=True, exist_ok=True)
LOGS_DIR.mkdir(parents=True, exist_ok=True)

# Browser settings
TIMEOUT = 60000  # in ms
HEADLESS = True
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

# Download settings
MAX_RETRIES = 3
RETRY_DELAY = 2  # seconds

# Logging
LOG_LEVEL = "INFO"
EOF

# ======================================================
# core utils, browser, downloader, converter, builder
# ======================================================
progress 3 "Membuat file utama core/"

cat > "$BASE_DIR/core/__init__.py" << 'EOF'
# Core module
EOF

cat > "$BASE_DIR/core/utils.py" << 'EOF'
import os
import re
import logging
from pathlib import Path
from urllib.parse import urlparse

def setup_logging():
    """Setup basic logging configuration"""
    logging.basicConfig(
        level=logging.INFO,
        format='%(asctime)s - %(levelname)s - %(message)s',
        datefmt='%Y-%m-%d %H:%M:%S'
    )

def mkdir(path):
    """Create directory if not exists"""
    Path(path).mkdir(parents=True, exist_ok=True)

def safe_filename(url: str) -> str:
    """Convert URL to safe filename"""
    parsed = urlparse(url)
    name = re.sub(r'[^a-zA-Z0-9_.-]', '_', parsed.path or parsed.netloc)
    name = name.strip('_')
    if not name or name == '_':
        name = "index"
    
    # Potong nama file yang terlalu panjang
    if len(name) > 100:
        name = name[:100]
    
    # Tambahkan ekstensi jika tidak ada
    if not Path(name).suffix:
        name += ".html"
    
    return name

def log(msg: str, level="info"):
    """Enhanced logging function"""
    logger = logging.getLogger(__name__)
    if level == "info":
        logger.info(msg)
    elif level == "warning":
        logger.warning(msg)
    elif level == "error":
        logger.error(msg)
    print(f"[🧩] {msg}")

def validate_url(url: str) -> bool:
    """Validate URL format"""
    try:
        result = urlparse(url)
        return all([result.scheme, result.netloc])
    except Exception:
        return False
EOF

cat > "$BASE_DIR/core/browser.py" << 'EOF'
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
EOF

cat > "$BASE_DIR/core/downloader.py" << 'EOF'
import requests
import os
import time
from urllib.parse import urljoin, urlparse
from bs4 import BeautifulSoup
from pathlib import Path
from core.utils import mkdir, safe_filename, log
from config import settings

def download_asset(url: str, dest_path: Path) -> bool:
    """Download single asset with retry mechanism"""
    for attempt in range(settings.MAX_RETRIES):
        try:
            response = requests.get(url, timeout=30, stream=True)
            response.raise_for_status()
            
            with open(dest_path, 'wb') as f:
                for chunk in response.iter_content(chunk_size=8192):
                    if chunk:
                        f.write(chunk)
            return True
            
        except Exception as e:
            log(f"⚠️ Attempt {attempt + 1} failed for {url}: {e}", "warning")
            if attempt < settings.MAX_RETRIES - 1:
                time.sleep(settings.RETRY_DELAY)
    
    return False

def gather_assets(html: str, base_url: str, dest_dir: str) -> str:
    """Download all assets and update HTML references"""
    soup = BeautifulSoup(html, "html.parser")
    assets_dir = Path(dest_dir)
    mkdir(assets_dir)
    
    # Elements to process
    asset_elements = [
        ("img", "src"),
        ("link", "href"), 
        ("script", "src"),
        ("source", "src"),
        ("source", "srcset")
    ]
    
    for tag_name, attr in asset_elements:
        for tag in soup.find_all(tag_name):
            src = tag.get(attr)
            if not src or src.startswith(('data:', 'javascript:', 'mailto:')):
                continue
                
            abs_url = urljoin(base_url, src)
            filename = safe_filename(abs_url)
            local_path = assets_dir / filename
            
            if download_asset(abs_url, local_path):
                # Update reference to local path
                if attr == "srcset":
                    # Handle srcset with multiple sources
                    new_srcset = f"/assets/{filename}"
                    tag[attr] = new_srcset
                else:
                    tag[attr] = f"/assets/{filename}"
                log(f"📥 Downloaded: {filename}")
            else:
                log(f"❌ Failed to download: {abs_url}", "warning")
    
    return str(soup)
EOF

cat > "$BASE_DIR/core/converter.py" << 'EOF'
import re

def html_to_jsx(html: str) -> str:
    """Convert HTML to JSX compatible syntax"""
    if not html or not html.strip():
        return "<div>No content</div>"
    
    # Replace HTML attributes with JSX equivalents
    html = re.sub(r'\bclass=', 'className=', html)
    html = re.sub(r'\bfor=', 'htmlFor=', html)
    
    # Remove problematic tags
    html = re.sub(r'<script\b[^>]*>[\s\S]*?</script>', '', html)
    html = re.sub(r'<!--[\s\S]*?-->', '', html)
    
    # Fix void elements
    html = re.sub(r'<(img|br|hr|input|meta|link)\b([^>]*)(?<!/)\s*>', r'<\1\2 />', html)
    
    # Convert inline styles to JSX format (basic)
    def style_to_jsx(match):
        style_content = match.group(1)
        # Convert style="color: red;" to style={{color: 'red'}}
        style_pairs = re.findall(r'([^:]+):\s*([^;]+);?', style_content)
        jsx_style = ", ".join([f"'{key.strip()}': '{value.strip()}'" for key, value in style_pairs])
        return f'style={{{{ {jsx_style} }}}}'
    
    html = re.sub(r'style="([^"]*)"', style_to_jsx, html)
    
    return html.strip()
EOF

cat > "$BASE_DIR/core/builder.py" << 'EOF'
import os
import json
from datetime import datetime
from pathlib import Path
from core.utils import mkdir, log
from core.converter import html_to_jsx

def create_nextjs_config(base_dir: Path):
    """Create Next.js configuration files"""
    config_content = '''/** @type {import('next').NextConfig} */
const nextConfig = {
    output: 'export',
    trailingSlash: true,
    images: {
        unoptimized: true
    }
}

module.exports = nextConfig
'''
    
    with open(base_dir / "next.config.js", "w") as f:
        f.write(config_content)

def create_package_json(base_dir: Path, project_name: str):
    """Create package.json for Next.js project"""
    package_json = {
        "name": project_name.lower().replace(" ", "-"),
        "version": "1.0.0",
        "private": True,
        "scripts": {
            "dev": "next dev",
            "build": "next build",
            "start": "next start",
            "export": "next export"
        },
        "dependencies": {
            "next": "15.0.0",
            "react": "^18.0.0",
            "react-dom": "^18.0.0"
        },
        "devDependencies": {
            "@types/node": "^20.0.0",
            "@types/react": "^18.0.0",
            "typescript": "^5.0.0"
        }
    }
    
    with open(base_dir / "package.json", "w") as f:
        json.dump(package_json, f, indent=2)

def build_next15_structure(base_dir: str, url: str, html: str):
    """Build Next.js 15 project structure with App Router"""
    log("🏗️  Membangun struktur Next.js project (App Router)...")
    
    results_dir = Path(base_dir) / "data" / "results" / "run_clone_app"
    src_dir = results_dir / "src"
    app_dir = src_dir / "app"
    
    mkdir(app_dir)
    
    # Find next available clone directory
    clone_index = 1
    while (app_dir / f"clone{clone_index}").exists():
        clone_index += 1
    
    clone_dir = app_dir / f"clone{clone_index}"
    mkdir(clone_dir)
    
    # Convert HTML to JSX
    jsx_content = html_to_jsx(html)
    
    # Create page component
    page_content = f'''import React from 'react'

export default function Page() {{
  return (
    <>
{jsx_content}
    </>
  )
}}
'''
    
    # Write page component
    with open(clone_dir / "page.tsx", "w", encoding="utf-8") as f:
        f.write(page_content)
    
    # Create layout file
    layout_content = '''export const metadata = {
    title: 'Cloned Website',
    description: 'Website cloned using Web Cloner',
}

export default function RootLayout({
    children,
}: {
    children: React.ReactNode
}) {
    return (
        <html lang="en">
            <body>{children}</body>
        </html>
    )
}
'''
    
    with open(app_dir / "layout.tsx", "w", encoding="utf-8") as f:
        f.write(layout_content)
    
    # Create configuration files
    create_nextjs_config(results_dir)
    create_package_json(results_dir, f"clone-{clone_index}")
    
    # Create README
    readme_content = f'''# Cloned Website - {url}

Generated on: {datetime.now().strftime("%Y-%m-%d %H:%M:%S")}
Source URL: {url}

## Development

\`\`\`bash
npm install
npm run dev
\`\`\`

## Build

\`\`\`bash
npm run build
npm run export
\`\`\`
'''
    
    with open(results_dir / "README.md", "w", encoding="utf-8") as f:
        f.write(readme_content)
    
    log(f"✅ Clone saved: clone{clone_index}")
    log(f"📁 Location: {clone_dir}")
EOF

# ======================================================
# main.py dan CLI
# ======================================================
progress 2 "Membuat main.py dan CLI"

cat > "$BASE_DIR/__init__.py" << 'EOF'
# Web Cloner Package
__version__ = "4.0.0"
EOF

cat > "$BASE_DIR/main.py" << 'EOF'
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
EOF

cat > "$BASE_DIR/cli/__init__.py" << 'EOF'
# CLI module
EOF

cat > "$BASE_DIR/cli/commands.py" << 'EOF'
import argparse
import sys
from main import clone_website
from core.utils import validate_url

def main():
    parser = argparse.ArgumentParser(
        description="Web Cloner CLI Tool",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  python cli/commands.py https://example.com
  python cli/commands.py --help
        """
    )
    parser.add_argument("url", help="Website URL to clone")
    parser.add_argument("--headless", action="store_true", default=True, 
                       help="Run browser in headless mode (default: True)")
    parser.add_argument("--timeout", type=int, default=60000,
                       help="Timeout in milliseconds (default: 60000)")
    
    args = parser.parse_args()
    
    if not validate_url(args.url):
        print(f"Error: Invalid URL - {args.url}")
        sys.exit(1)
    
    # Update settings if needed
    from config import settings
    settings.HEADLESS = args.headless
    settings.TIMEOUT = args.timeout
    
    clone_website(args.url)

if __name__ == "__main__":
    main()
EOF

# ======================================================
# Tests
# ======================================================
progress 2 "Membuat test files"

cat > "$BASE_DIR/tests/__init__.py" << 'EOF'
# Tests package
EOF

cat > "$BASE_DIR/tests/test_utils.py" << 'EOF'
import unittest
from pathlib import Path
from core.utils import safe_filename, validate_url

class TestUtils(unittest.TestCase):
    
    def test_safe_filename(self):
        self.assertEqual(safe_filename("https://example.com"), "index.html")
        self.assertEqual(safe_filename("https://example.com/page"), "page.html")
        self.assertEqual(safe_filename("https://example.com/page.html"), "page.html")
    
    def test_validate_url(self):
        self.assertTrue(validate_url("https://example.com"))
        self.assertTrue(validate_url("http://example.com"))
        self.assertFalse(validate_url("not-a-url"))
        self.assertFalse(validate_url(""))

if __name__ == '__main__':
    unittest.main()
EOF

# ======================================================
# Setup Virtualenv & Dependencies
# ======================================================
progress 3 "Membuat virtual environment"
cd "$BASE_DIR"

# Check Python version and create venv
if command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
else
    PYTHON_CMD="python"
fi

$PYTHON_CMD -m venv venv

# Aktivasi sesuai platform
if [ -f "venv/Scripts/activate" ]; then
    source venv/Scripts/activate
    OS="Windows"
    ACTIVATE_CMD="venv\\Scripts\\activate"
    PYTHON_EXE="venv/Scripts/python.exe"
elif [ -f "venv/bin/activate" ]; then
    source venv/bin/activate
    OS="Unix"
    ACTIVATE_CMD="source venv/bin/activate"
    PYTHON_EXE="venv/bin/python"
else
    print_error "Tidak dapat menemukan file activate virtual environment!"
    exit 1
fi

print_success "Virtual environment dibuat untuk $OS"

# ===== Install dependencies dengan error handling yang lebih baik =====
progress 5 "Menginstal dependencies Python"

# HINDARI upgrade pip karena menyebabkan masalah di Windows
# Sebagai gantinya, langsung install requirements
print_status "Menginstal packages dari requirements.txt..."
if ! "$PYTHON_EXE" -m pip install -r requirements.txt --quiet; then
    print_warning "Installasi dengan quiet mode gagal, mencoba tanpa quiet..."
    "$PYTHON_EXE" -m pip install -r requirements.txt
fi

# Jalankan instalasi Playwright sesuai OS
progress 4 "Menginstal Playwright browsers"
if [ "$OS" = "Windows" ]; then
    "$PYTHON_EXE" -m playwright install --with-deps
else
    "$PYTHON_EXE" -m playwright install
fi

# ======================================================
# Finalization
# ======================================================

# Aktifkan trap kembali setelah semua berhasil
trap cleanup_on_failure ERR

print_status "Menampilkan struktur akhir..."
if command -v tree &> /dev/null; then
    tree -L 3 -I '__pycache__|*.pyc' | head -n 30
else
    # Alternative untuk sistem tanpa tree
    echo "📁 Struktur project:"
    find . -type d -not -path "./venv*" -not -path "./.git*" | sort | head -n 20
    echo ""
    print_warning "Install 'tree' untuk tampilan struktur yang lebih baik"
fi

print_header "✨ Semua proses selesai tanpa error!"
echo ""
print_success "📁 Project: $PROJECT_NAME"
print_success "📍 Location: $BASE_DIR"
echo ""
print_header "🧠 Cara penggunaan:"
echo -e "${CYAN}cd $PROJECT_NAME${NC}"
echo -e "${CYAN}$ACTIVATE_CMD${NC}"
echo -e "${CYAN}python main.py https://example.com${NC}"
echo ""
echo -e "${CYAN}Atau menggunakan CLI:${NC}"
echo -e "${CYAN}python cli/commands.py https://example.com${NC}"
echo ""
print_warning "⚠️  Pastikan untuk mengaktifkan virtual environment sebelum menjalankan!"