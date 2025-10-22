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
