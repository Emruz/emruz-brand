#!/usr/bin/env python3
"""Writes image fixtures for the attribution-check self-tests into DIR.

  python3 make_fixtures.py DIR

bad-*: each carries one kind of metadata the check must refuse. clean-*: none.
Synthetic files only; standard library only.
"""
import io
import os
import struct
import sys
import zipfile
import zlib


def png_chunk(ctype, data):
    return struct.pack(">I", len(data)) + ctype + data + struct.pack(">I", zlib.crc32(ctype + data) & 0xFFFFFFFF)


def png(extra=b""):
    ihdr = struct.pack(">IIBBBBB", 1, 1, 8, 2, 0, 0, 0)
    idat = zlib.compress(b"\x00\xff\x00\x00")
    return (b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR", ihdr) + extra +
            png_chunk(b"IDAT", idat) + png_chunk(b"IEND", b""))


def jpeg(segments=b""):
    app0 = b"\xff\xe0" + struct.pack(">H", 16) + b"JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00"
    return b"\xff\xd8" + app0 + segments + b"\xff\xda\x00\x08\x01\x01\x00\x00\x3f\x00\x00\xff\xd9"


def jpeg_segment(marker, data):
    return b"\xff" + bytes([marker]) + struct.pack(">H", len(data) + 2) + data


def webp(extra=b""):
    vp8l = b"VP8L" + struct.pack("<I", 5) + b"\x2f\x00\x00\x00\x00" + b"\x00"
    body = b"WEBP" + vp8l + extra
    return b"RIFF" + struct.pack("<I", len(body)) + body


def webp_chunk(ctype, data):
    return ctype + struct.pack("<I", len(data)) + data + (b"\x00" if len(data) & 1 else b"")


def gif(extra=b""):
    head = b"GIF89a" + struct.pack("<HH", 1, 1) + b"\x80\x00\x00" + b"\x00\x00\x00\xff\xff\xff"
    image = b"\x2c" + struct.pack("<HHHH", 0, 0, 1, 1) + b"\x00" + b"\x02\x02\x44\x01\x00"
    return head + extra + image + b"\x3b"


def corrupt_docx():
    """A .docx whose deflated part is garbage: the checker must call it unreadable, not crash."""
    b = io.BytesIO()
    with zipfile.ZipFile(b, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("word/media/image1.png", png() * 50)
    data = bytearray(b.getvalue())
    start = 30 + len("word/media/image1.png")  # first local header, no extra field
    for i in range(start, start + 40):
        data[i] = 0xFF
    return bytes(data)


SVG = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1">{}<rect width="1" height="1"/></svg>\n'

FIXTURES = {
    "clean.png": png(),
    "clean.jpg": jpeg(),
    "clean.webp": webp(),
    "clean.gif": gif(),
    "clean.svg": SVG.format("").encode(),
    "bad-hand-comment.svg": SVG.format("<!-- headband over the top -->").encode(),
    "bad-tool-comment.svg": SVG.format("<!-- Generator: Adobe Illustrator 27.0 -->").encode(),
    "bad-ai-comment.svg": SVG.format("<!-- made by AI with claude_code -->").encode(),
    "bad-unterminated.svg": b'<svg xmlns="http://www.w3.org/2000/svg"><!-- Inkscape</svg>\n',
    "bad-text.png": png(png_chunk(b"tEXt", b"Software\x00Claude")),
    "bad-c2pa.png": png(png_chunk(b"caBX", b"jumb\x00c2pa manifest")),
    "bad-exif.jpg": jpeg(jpeg_segment(0xE1, b"Exif\x00\x00II*\x00")),
    "bad-c2pa.jpg": jpeg(jpeg_segment(0xEB, b"JP\x00\x00jumb c2pa")),
    "bad-c2pa.svg": SVG.format('<metadata><c2pa:manifest xmlns:c2pa="http://c2pa.org/manifest">x</c2pa:manifest>'
                               "</metadata>").encode(),
    "bad-comment.svg": SVG.format("<!-- Generator: a tool -->").encode(),
    "bad-xmp.webp": webp(webp_chunk(b"XMP ", b"<x:xmpmeta/>")),
    "bad-comment.gif": gif(b"\x21\xfe\x06Claude\x00"),
    "bad-corrupt.docx": corrupt_docx(),
    # /Producer "Claude" as a hex UTF-16 string, the way LibreOffice writes these fields
    "bad-producer.pdf": b"%PDF-1.4\n1 0 obj <</Producer <FEFF0043006C0061007500640065>>> endobj\n"
                        b"trailer <</Info 1 0 R>>\n%%EOF\n",
    # The same as a literal string with a UTF-16 byte-order mark, as Word and iText write it
    "bad-producer-literal.pdf": b"%PDF-1.4\n1 0 obj <</Producer (\xfe\xff\x00C\x00l\x00a\x00u\x00d\x00e)>> endobj\n"
                                b"trailer <</Info 1 0 R>>\n%%EOF\n",
    # Octal escapes for the byte-order mark and "Claude3.5" run together with digits
    "bad-producer-octal.pdf": b"%PDF-1.4\n1 0 obj <</Producer (\\376\\377\\000C\\000l\\000a\\000u\\000d\\000e\\0003\\000.\\0005)>> endobj\n"
                              b"trailer <</Info 1 0 R>>\n%%EOF\n",
    "clean.pdf": b"%PDF-1.4\n1 0 obj <</Producer <FEFF004C0069006200720065004F00660066006900630065>>> endobj\n"
                 b"trailer <</Info 1 0 R>>\n%%EOF\n",
}


def main(argv):
    if len(argv) != 1:
        sys.stderr.write(__doc__)
        return 2
    os.makedirs(argv[0], exist_ok=True)
    for name, data in FIXTURES.items():
        with open(os.path.join(argv[0], name), "wb") as f:
            f.write(data)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
