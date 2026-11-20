from PIL import Image, ImageDraw

S = 32
img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
d = ImageDraw.Draw(img)

# Circular badge with the same chunky dark outline as the original icon.
d.ellipse([1, 1, 30, 30], fill=(86, 99, 166, 255), outline=(8, 10, 24, 255), width=2)
# Bottom shading + top-left highlight, clipped to the badge circle.
mask = Image.new('L', (S, S), 0)
ImageDraw.Draw(mask).ellipse([2, 2, 29, 29], fill=255)
shade = Image.new('RGBA', (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(shade)
sd.rectangle([0, 23, 31, 31], fill=(58, 70, 132, 255))
sd.rectangle([0, 0, 31, 7], fill=(124, 140, 205, 255))
img.paste(shade, (0, 0), mask)

# White paper-plane glyph.
d.polygon([(6, 16), (26, 7), (19, 25), (15, 19)], fill=(250, 250, 255, 255))
d.polygon([(10, 17), (26, 7), (16, 19)], fill=(205, 215, 240, 255))
d.line([(15, 19), (19, 25)], fill=(205, 215, 240, 255), width=1)

img.save(r'D:\NativePort2\Slotbound\port\out\telegram_icon_32.png')
img.resize((256, 256), Image.NEAREST).save(r'D:\NativePort2\Slotbound\port\out\telegram_icon_big.png')
print('written telegram_icon_32.png')
