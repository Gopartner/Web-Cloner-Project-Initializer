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
