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
