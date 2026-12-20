#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Puts screenshots side by side: sheet.py out.png height in1.png in2.png ..."""
import sys
from PIL import Image
out, h, *files = sys.argv[1:]; h = int(h)
ims = [Image.open(f).convert("RGB") for f in files]
ims = [i.resize((round(i.width * h / i.height), h), Image.LANCZOS) for i in ims]
sheet = Image.new("RGB", (sum(i.width + 16 for i in ims) + 16, h + 32), (6, 26, 51)); x = 16
for i in ims: sheet.paste(i, (x, 16)); x += i.width + 16
sheet.save(out)
