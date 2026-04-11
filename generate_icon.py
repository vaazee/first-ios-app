#!/usr/bin/env python3
"""Generate a Snake Game app icon - pixel art style snake on dark background."""

from PIL import Image, ImageDraw

SIZE = 1024
GRID = 32  # pixel art grid
CELL = SIZE // GRID

img = Image.new("RGB", (SIZE, SIZE), "#1a1a2e")
draw = ImageDraw.Draw(img)

# Subtle grid texture on background
for i in range(GRID):
    for j in range(GRID):
        if (i + j) % 2 == 0:
            x, y = i * CELL, j * CELL
            draw.rectangle([x, y, x + CELL - 1, y + CELL - 1], fill="#1c1c32")

# Snake body segments (coiled S-shape path)
snake_path = [
    # Top row going right
    (10, 6), (11, 6), (12, 6), (13, 6), (14, 6), (15, 6), (16, 6), (17, 6), (18, 6), (19, 6), (20, 6),
    # Down right side
    (20, 7), (20, 8), (20, 9), (20, 10), (20, 11), (20, 12),
    # Middle row going left
    (19, 12), (18, 12), (17, 12), (16, 12), (15, 12), (14, 12), (13, 12), (12, 12), (11, 12),
    # Down left side
    (11, 13), (11, 14), (11, 15), (11, 16), (11, 17), (11, 18),
    # Bottom row going right
    (12, 18), (13, 18), (14, 18), (15, 18), (16, 18), (17, 18), (18, 18), (19, 18), (20, 18),
    # Down right side
    (20, 19), (20, 20), (20, 21), (20, 22), (20, 23), (20, 24),
    # Bottom row going left (tail)
    (19, 24), (18, 24), (17, 24), (16, 24), (15, 24), (14, 24),
]

# Colors - gradient from bright green (head) to darker green (tail)
head_color = (80, 220, 80)
body_color = (50, 180, 50)
tail_color = (30, 120, 40)
dark_accent = (25, 100, 35)

total = len(snake_path)

for idx, (cx, cy) in enumerate(snake_path):
    t = idx / max(total - 1, 1)
    # Gradient from head to tail
    r = int(head_color[0] + (tail_color[0] - head_color[0]) * t)
    g = int(head_color[1] + (tail_color[1] - head_color[1]) * t)
    b = int(head_color[2] + (tail_color[2] - head_color[2]) * t)

    x, y = cx * CELL, cy * CELL
    # Main segment
    draw.rounded_rectangle([x + 1, y + 1, x + CELL - 2, y + CELL - 2], radius=6, fill=(r, g, b))

    # Inner highlight (top-left lighter)
    hr, hg, hb = min(r + 40, 255), min(g + 40, 255), min(b + 40, 255)
    draw.rounded_rectangle([x + 3, y + 3, x + CELL // 2, y + CELL // 2], radius=3, fill=(hr, hg, hb))

# Snake head - make it special (first segment)
hx, hy = snake_path[0]
x, y = hx * CELL, hy * CELL

# Larger head
draw.rounded_rectangle([x - 4, y - 4, x + CELL + 2, y + CELL + 2], radius=8, fill=(80, 230, 80))
# Highlight
draw.rounded_rectangle([x, y, x + CELL // 2 + 2, y + CELL // 2 + 2], radius=4, fill=(120, 255, 120))

# Eyes - the head is moving right, so eyes on the right side
eye_size = 8
# Top eye
ex1, ey1 = x + CELL - 8, y + 4
draw.ellipse([ex1, ey1, ex1 + eye_size, ey1 + eye_size], fill="white")
draw.ellipse([ex1 + 3, ey1 + 2, ex1 + 7, ey1 + 6], fill="#1a1a2e")
# Bottom eye
ex2, ey2 = x + CELL - 8, y + CELL - 12
draw.ellipse([ex2, ey2, ex2 + eye_size, ey2 + eye_size], fill="white")
draw.ellipse([ex2 + 3, ey2 + 2, ex2 + 7, ey2 + 6], fill="#1a1a2e")

# Tongue
tx = x + CELL + 2
ty = y + CELL // 2 - 1
draw.line([(tx, ty), (tx + 10, ty)], fill="#e74c3c", width=2)
draw.line([(tx + 10, ty), (tx + 15, ty - 5)], fill="#e74c3c", width=2)
draw.line([(tx + 10, ty), (tx + 15, ty + 5)], fill="#e74c3c", width=2)

# Tail - tapered end
tx_tail, ty_tail = snake_path[-1]
x, y = tx_tail * CELL, ty_tail * CELL
# Smaller tapered rectangle
draw.polygon([
    (x + 2, y + 4),
    (x - 8, y + CELL // 2),
    (x + 2, y + CELL - 4),
    (x + CELL // 2, y + CELL - 2),
    (x + CELL // 2, y + 2),
], fill=tail_color)

# Food item - red apple
food_x, food_y = 15, 15
fx, fy = food_x * CELL, food_y * CELL
# Apple body
draw.ellipse([fx - 2, fy + 4, fx + CELL + 2, fy + CELL + 2], fill="#e74c3c")
draw.ellipse([fx + 2, fy + 6, fx + CELL - 4, fy + CELL - 2], fill="#ff6b6b")  # highlight
# Stem
draw.line([(fx + CELL // 2, fy + 4), (fx + CELL // 2 + 3, fy - 4)], fill="#8B4513", width=3)
# Leaf
draw.ellipse([fx + CELL // 2 + 2, fy - 4, fx + CELL // 2 + 12, fy + 4], fill="#2ecc71")

# Second food for visual interest
food2_x, food2_y = 16, 9
fx2, fy2 = food2_x * CELL, food2_y * CELL
draw.ellipse([fx2 - 2, fy2 + 4, fx2 + CELL + 2, fy2 + CELL + 2], fill="#e74c3c")
draw.ellipse([fx2 + 2, fy2 + 6, fx2 + CELL - 4, fy2 + CELL - 2], fill="#ff6b6b")
draw.line([(fx2 + CELL // 2, fy2 + 4), (fx2 + CELL // 2 + 3, fy2 - 4)], fill="#8B4513", width=3)
draw.ellipse([fx2 + CELL // 2 + 2, fy2 - 4, fx2 + CELL // 2 + 12, fy2 + 4], fill="#2ecc71")

# Rounded corners for iOS icon (optional - iOS clips it anyway, but looks nicer in previews)
# Create mask for rounded corners
mask = Image.new("L", (SIZE, SIZE), 0)
mask_draw = ImageDraw.Draw(mask)
mask_draw.rounded_rectangle([0, 0, SIZE, SIZE], radius=SIZE // 4.5, fill=255)

# Apply mask
result = Image.new("RGB", (SIZE, SIZE), (0, 0, 0))
result.paste(img, mask=mask)

# Save
output_path = "SnakeGame/Assets.xcassets/AppIcon.appiconset/icon.png"
result.save(output_path, "PNG")
print(f"Icon saved to {output_path}")

# Also save unmasked version (iOS applies its own mask)
img.save("SnakeGame/Assets.xcassets/AppIcon.appiconset/icon.png", "PNG")
print("Done! 1024x1024 icon generated.")
