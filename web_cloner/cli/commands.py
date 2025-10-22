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
