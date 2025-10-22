#!/bin/bash
# ======================================================
# 🧱  Web Cloner Project Initializer (v4 Stable Cross-Platform)
# Author: Yudi Billy
# Assisten: Chatgpt
# Stack: Python + Playwright + BeautifulSoup + Next.js Converter
# ======================================================

set -e  # stop kalau ada error

PROJECT_NAME="web_cloner"
BASE_DIR="$(pwd)/$PROJECT_NAME"

# ===== Helper: Progress Bar =====
progress() {
  local duration=$1
  local message=$2
  echo -n "⏳ $message"
  for ((i = 0; i < duration; i++)); do
    echo -n "▰"
    sleep 0.1
  done
  echo " ✅"
}

echo ""
echo "🚀 Membuat project folder: $PROJECT_NAME"
progress 5 "Menyiapkan struktur folder"
mkdir -p "$BASE_DIR"/{config,core,cli,tests,data/{cache,logs,results},data/results/run_clone_app}

# ======================================================
# requirements.txt
# ======================================================
progress 3 "Menulis file requirements.txt"
cat > "$BASE_DIR/requirements.txt" << 'EOF'
playwright>=1.48.0
requests>=2.31.0
beautifulsoup4>=4.12.3
lxml>=5.2.1
jinja2>=3.1.4
tqdm>=4.66.3
rich>=13.9.2
EOF

# ======================================================
# config/settings.py
# ======================================================
progress 3 "Menulis file settings.py"
cat > "$BASE_DIR/config/settings.py" << 'EOF'
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RESULTS_DIR = os.path.join(BASE_DIR, "data", "results")
CACHE_DIR = os.path.join(BASE_DIR, "data", "cache")
LOGS_DIR = os.path.join(BASE_DIR, "data", "logs")

TIMEOUT = 60000  # in ms
HEADLESS = True
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) Chrome/120.0"
EOF

# ======================================================
# core utils, browser, downloader, converter, builder
# ======================================================
progress 4 "Membuat file utama core/"

cat > "$BASE_DIR/core/utils.py" << 'EOF'
import os, re
from urllib.parse import urlparse

def mkdir(path):
    os.makedirs(path, exist_ok=True)

def safe_filename(url: str):
    parsed = urlparse(url)
    name = re.sub(r'[^a-zA-Z0-9_.-]', '_', parsed.path or parsed.netloc)
    return name or "index.html"

def log(msg: str):
    print(f"[🧩] {msg}")
EOF

cat > "$BASE_DIR/core/browser.py" << 'EOF'
from playwright.sync_api import sync_playwright
from core.utils import log
from config import settings

def render_page(url: str) -> str:
    log(f"🌐 Rendering: {url}")
    with sync_playwright() as p:
        browser = p.chromium.launch(headless=settings.HEADLESS)
        page = browser.new_page()
        page.set_user_agent(settings.USER_AGENT)
        page.goto(url, wait_until="networkidle", timeout=settings.TIMEOUT)
        html = page.content()
        browser.close()
    return html
EOF

cat > "$BASE_DIR/core/downloader.py" << 'EOF'
import requests, os
from urllib.parse import urljoin
from bs4 import BeautifulSoup
from core.utils import mkdir, safe_filename, log

def gather_assets(html, base_url, dest_dir):
    soup = BeautifulSoup(html, "html.parser")
    mkdir(dest_dir)
    for tag in soup.find_all(["img", "link", "script"]):
        attr = "src" if tag.name != "link" else "href"
        src = tag.get(attr)
        if not src: continue
        abs_url = urljoin(base_url, src)
        filename = safe_filename(abs_url)
        local_path = os.path.join(dest_dir, filename)
        try:
            r = requests.get(abs_url, timeout=20)
            with open(local_path, "wb") as f:
                f.write(r.content)
            tag[attr] = f"/assets/{filename}"
        except Exception as e:
            log(f"⚠️ Gagal download: {abs_url} ({e})")
    return str(soup)
EOF

cat > "$BASE_DIR/core/converter.py" << 'EOF'
import re

def html_to_jsx(html: str) -> str:
    html = re.sub(r'class=', 'className=', html)
    html = re.sub(r'for=', 'htmlFor=', html)
    html = re.sub(r'<script[\\s\\S]*?</script>', '', html)
    html = re.sub(r'<!--[\\s\\S]*?-->', '', html)
    return html
EOF

cat > "$BASE_DIR/core/builder.py" << 'EOF'
import os
from core.utils import mkdir, log
from core.converter import html_to_jsx

def build_next15_structure(base_dir, url, html):
    log("🏗️  Membangun struktur Next.js project (App Router)...")

    src = os.path.join(base_dir, "data", "results", "run_clone_app", "src")
    app = os.path.join(src, "app", "(results)")
    mkdir(app)

    clone_index = 1
    while os.path.exists(os.path.join(app, f"clone{clone_index}")):
        clone_index += 1
    clone_dir = os.path.join(app, f"clone{clone_index}")
    mkdir(clone_dir)

    jsx = html_to_jsx(html)
    with open(os.path.join(clone_dir, "page.tsx"), "w", encoding="utf-8") as f:
        f.write(f"import React from 'react'\\n\\nexport default function Page() {{\\n  return (\\n    <>\\n{jsx}\\n    </>\\n  )\\n}}\\n")

    log(f"✅ Clone saved: clone{clone_index}")
EOF

# ======================================================
# main.py dan CLI
# ======================================================
progress 3 "Membuat main.py dan CLI"
cat > "$BASE_DIR/main.py" << 'EOF'
import sys, os
from core.browser import render_page
from core.downloader import gather_assets
from core.builder import build_next15_structure
from core.utils import mkdir, log
from config import settings

def clone_website(url: str):
    mkdir(settings.RESULTS_DIR)
    html = render_page(url)
    html = gather_assets(html, url, os.path.join(settings.RESULTS_DIR, "assets"))
    build_next15_structure(settings.BASE_DIR, url, html)
    log("🎉 Proses clone selesai!")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python main.py <url>")
        sys.exit(1)
    url = sys.argv[1]
    clone_website(url)
EOF

cat > "$BASE_DIR/cli/commands.py" << 'EOF'
import argparse
from main import clone_website

def main():
    parser = argparse.ArgumentParser(description="Web Cloner CLI Tool")
    parser.add_argument("url", help="Website URL to clone")
    args = parser.parse_args()
    clone_website(args.url)

if __name__ == "__main__":
    main()
EOF

# ======================================================
# Setup Virtualenv & Dependencies
# ======================================================
progress 4 "Membuat virtual environment"
cd "$BASE_DIR"
python -m venv venv

# Aktivasi sesuai platform
if [ -d "venv/Scripts" ]; then
  source venv/Scripts/activate
elif [ -d "venv/bin" ]; then
  source venv/bin/activate
else
  echo "❌ Tidak menemukan direktori virtual environment!"
  exit 1
fi

progress 8 "Menginstal dependencies Python"
pip install -r requirements.txt --quiet

# Jalankan instalasi Playwright sesuai OS
progress 4 "Menginstal Playwright browsers"
if [[ "$OSTYPE" == "linux"* ]]; then
  python -m playwright install --with-deps
else
  python -m playwright install
fi

echo ""
progress 3 "Menampilkan struktur akhir"
tree -L 3 | head -n 30
echo ""
echo "✨ Semua proses selesai tanpa error!"
echo ""
echo "📁 Project: $PROJECT_NAME"
echo "🧠 Jalankan contoh:"
echo "cd $PROJECT_NAME"
echo "source venv/bin/activate"
echo "python main.py https://example.com"
echo ""
