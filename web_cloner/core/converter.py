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
