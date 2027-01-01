"""Pastes preview PNGs next to each other: sheet.py out.png cols a.png b.png ..."""
import sys
from PIL import Image

out, cols, files = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
images = [Image.open(f).convert('RGB') for f in files]
w, h = max(i.width for i in images), max(i.height for i in images)
rows = -(-len(images) // cols)
sheet = Image.new('RGB', (cols * (w + 10), rows * (h + 10)), 'white')
for n, image in enumerate(images):
    sheet.paste(image, ((n % cols) * (w + 10), (n // cols) * (h + 10)))
sheet.save(out)
