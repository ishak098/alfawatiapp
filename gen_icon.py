import base64

# Simple purple square with shopping cart
svg_data = '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="#7754F8"/>
  <circle cx="512" cy="512" r="380" fill="white"/>
  <g transform="translate(512, 512) scale(3)">
    <path d="M-50 20h100M-40 20v60h80v-60M-30 30h60M-45 80h90M-35 85h10M25 85h10" 
          stroke="#7754F8" stroke-width="3" fill="none" stroke-linecap="round"/>
  </g>
</svg>'''

# Save SVG
with open('icon.svg', 'w') as f:
    f.write(svg_data)
print("Icon SVG created")
