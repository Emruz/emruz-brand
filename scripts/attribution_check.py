#!/usr/bin/env python3
"""attribution-check: no AI tool attribution or provenance stamps in what ships.

Reads the owner's rule from [attribution] in .emruz/project.toml:
    author_name, author_email   the only identity allowed on commits
    allow                        exact lines that may stay (a human co-author trailer)
    ignore                       path globs the file and image checks skip

  python3 attribution_check.py [all] [--base REF]   commits, tracked text files and binaries
  python3 attribution_check.py commits [--base REF]  authors, committers and trailers on BASE..HEAD
  python3 attribution_check.py files                 tracked text: docs, changelogs, code comments
  python3 attribution_check.py binaries [FILE...]    image and document metadata (PNG ICO ICNS JPEG
                                                     GIF WebP SVG PDF DOCX PPTX XLSX), tracked or these files;
                                                     a named file of another type fails; -- ends options
  python3 attribution_check.py staged                the same check on staged files, read from the index
                                                     (the pre-commit hook runs this)
  python3 attribution_check.py text FILE|-           PR body or release notes from a file or stdin
  python3 attribution_check.py clean-msg --name N --email E   used by the printed rebase fix
  python3 attribution_check.py -h | --help           this text

Installed as scripts/attribution_check.py, list it under ignore: its own
patterns would otherwise flag it.

Exit 0 clean, 1 findings, 2 usage or git error. Never changes or strips a file:
the fix is to regenerate the file from its source or rewrite the commit.
Python 3.8+ standard library only.
"""
import fnmatch
import io
import os
import re
import shlex
import subprocess
import sys
import zipfile
import zlib

TOOLS = (r"claude(?:[ -]code)?|anthropic|chat ?gpt|openai|gpt-?\d[\w.]*|codex|github copilot|copilot|"
         r"cursor|gemini|bard|aider|devin|windsurf|codeium|tabnine|amazon q|codewhisperer|replit|"
         r"lovable|bolt\.new|v0|jules|kiro|an? (?:ai|llm)\b(?: tool| model| assistant)?")
LINE_RULES = [
    ("co-author trailer", re.compile(r"^\s*co-authored-by:\s*\S.*<[^>\s]+@[^>\s]+>", re.I)),
    ("session link", re.compile(r"^\s*claude-session:\s*\S|claude\.ai/code/session_", re.I)),
    ("generated-with line", re.compile(
        r"(\U0001F916\s*)?\b(generated|created|made|written|built|authored|produced|drafted|assisted|co-written)"
        r"\s+(with|by|using|in)\s+\[?(" + TOOLS + r")\b", re.I)),
    ("generated-with line", re.compile(r"\U0001F916\s*generated", re.I)),
    ("AI tool address", re.compile(r"noreply@anthropic\.com|cursoragent@cursor\.com|copilot-swe-agent", re.I)),
]
AI_NAME = re.compile(r"\b(claude|anthropic|chat ?gpt|openai|copilot|gemini|midjourney|dall-?e|firefly|"
                     r"stable diffusion|c2pa)\b", re.I)
# Same phrases as deck-render-qa's docProps check, plus the libraries that stamp Office files.
DOC_TOOL = re.compile(r"generated (with|by)|created with|made with|co-authored-by|ai-generated|python-pptx|"
                      r"python-docx|openpyxl|xlsxwriter|steve canny|pptxgenjs|officegen|exceljs|apache poi", re.I)
BOT_IDENTITY = re.compile(r"anthropic|openai|cursor\.com|\[bot\]|copilot|aider|devin", re.I)

PNG_SIG = b"\x89PNG\r\n\x1a\n"
PNG_OK = {b"IHDR", b"PLTE", b"IDAT", b"IEND", b"tRNS", b"gAMA", b"cHRM", b"sRGB", b"iCCP", b"sBIT",
          b"bKGD", b"pHYs", b"acTL", b"fcTL", b"fdAT"}
IMAGE_EXT = (".png", ".ico", ".icns", ".jpg", ".jpeg", ".gif", ".webp", ".svg")
# Any AI tool or model in a PDF info field, also run together with digits or
# underscores (claude_code, Claude3.5, ChatGPT4o, DALLE3) and a bare "AI".
AI_LOOSE = re.compile(r"(?<![a-z])(claude|anthropic|chat ?gpt|gpt-?\d|openai|copilot|gemini|midjourney|dall-?e|"
                      r"firefly|grok|recraft|ideogram|stable diffusion|llm)|\bai\b", re.I)
# WebP chunks that only describe how to draw the pixels.
WEBP_OK = {b"VP8 ", b"VP8L", b"VP8X", b"ALPH", b"ANIM", b"ANMF", b"ICCP"}
# GIF application extensions that only control animation.
GIF_APP_OK = {b"NETSCAPE2.0", b"ANIMEXTS1.0"}
FIX_HINT = ("PNG keeps only IHDR PLTE IDAT IEND tRNS gAMA cHRM sRGB iCCP sBIT bKGD pHYs acTL fcTL fdAT; "
            "JPEG has no APP1 (EXIF, XMP), APP11 (C2PA), APP13 (IPTC) or COM; WebP has no EXIF, XMP or C2PA chunk; "
            "GIF has no comment or XMP block; SVG has no <metadata>, comments, XMP or C2PA; "
            "ICO and ICNS hold only clean PNGs")
OFFICE_EXT = (".docx", ".pptx", ".xlsx")
BINARY_EXT = IMAGE_EXT + OFFICE_EXT + (".pdf",)
MAX_TEXT = 2 * 1024 * 1024
MAX_BINARY = 256 * 1024 * 1024   # bigger files are reported unreadable, not loaded
MAX_PART = 64 * 1024 * 1024      # biggest Office part unpacked


def git(*args, check=True):
    r = subprocess.run(["git", *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    if check and r.returncode != 0:
        sys.stderr.write(f"git {' '.join(args)} failed: {r.stderr.strip()}\n")
        sys.exit(2)
    return r.stdout


# ---------------------------------------------------------------- config

def _toml_value(raw):
    raw = raw.strip()
    if raw.startswith("["):
        return re.findall(r'"((?:[^"\\]|\\.)*)"', raw)
    m = re.match(r'"((?:[^"\\]|\\.)*)"', raw)
    return m.group(1) if m else raw


def load_config(root):
    path = os.path.join(root, ".emruz", "project.toml")
    cfg = {"author_name": "", "author_email": "", "allow": [], "ignore": [], "found": False}
    if not os.path.isfile(path):
        return cfg
    with open(path, encoding="utf-8") as f:
        text = f.read()
    try:
        import tomllib  # Python 3.11+
        sec = tomllib.loads(text).get("attribution")
    except ImportError:
        sec, cur, buf, key = None, None, "", None
        for line in text.splitlines():
            s = line.split("#", 1)[0].strip() if '"' not in line else line.strip()
            if key:
                buf += " " + s
                if "]" in s:
                    sec[key] = _toml_value(buf)
                    key = None
                continue
            m = re.match(r"^\[([^\]]+)\]$", s)
            if m:
                cur = m.group(1).strip()
                if cur == "attribution":
                    sec = {}
                continue
            if cur == "attribution" and "=" in s:
                k, v = (p.strip() for p in s.split("=", 1))
                if v.startswith("[") and "]" not in v:
                    key, buf = k, v
                else:
                    sec[k] = _toml_value(v)
    if isinstance(sec, dict):
        cfg["found"] = True
        for k in ("author_name", "author_email"):
            cfg[k] = str(sec.get(k, "") or "")
        for k in ("allow", "ignore"):
            v = sec.get(k, [])
            cfg[k] = [str(x) for x in v] if isinstance(v, list) else []
    return cfg


def ignored(path, cfg):
    return any(fnmatch.fnmatch(path, g) for g in cfg["ignore"])


def line_hits(text, cfg):
    allow = {a.strip() for a in cfg["allow"]}
    out = []
    for n, line in enumerate(text.splitlines(), 1):
        if line.strip() in allow:
            continue
        for label, rx in LINE_RULES:
            if rx.search(line):
                out.append((n, label, line.strip()[:120]))
                break
    return out


# ---------------------------------------------------------------- commits

def default_base():
    head = git("symbolic-ref", "--quiet", "refs/remotes/origin/HEAD", check=False).strip()
    for ref in ([head] if head else []) + ["origin/main", "origin/master", "main", "master"]:
        if git("rev-parse", "--verify", "--quiet", ref + "^{commit}", check=False).strip():
            return git("merge-base", ref, "HEAD").strip()
    sys.stderr.write("no base: pass --base REF\n")
    sys.exit(2)


def check_commits(cfg, base):
    allow = {a.strip() for a in cfg["allow"]}
    log = git("log", "--format=%H%x00%an%x00%ae%x00%cn%x00%ce%x00%B%x1e", f"{base}..HEAD")
    fails, bad = [], []
    commits = [c for c in log.split("\x1e") if c.strip()]
    for c in commits:
        sha, an, ae, cn, ce, body = c.strip("\n").split("\x00", 5)
        subject = (body.splitlines() or [""])[0][:60]
        where = f"commit {sha[:9]} \"{subject}\""
        found = []
        for role, name, email in (("author", an, ae), ("committer", cn, ce)):
            if cfg["author_name"] and name != cfg["author_name"]:
                found.append(f"{role} name {name!r}, expected {cfg['author_name']!r}")
            if cfg["author_email"] and email != cfg["author_email"]:
                found.append(f"{role} email {email!r}, expected {cfg['author_email']!r}")
            if not cfg["author_name"] and BOT_IDENTITY.search(f"{name} {email}"):
                found.append(f"{role} {name} <{email}> is an AI tool identity")
        for line in body.splitlines():
            s = line.strip()
            if s in allow:
                continue
            if re.match(r"^co-authored-by:", s, re.I):
                found.append(f"trailer: {s[:100]}")
                continue
            for label, rx in LINE_RULES:
                if rx.search(s):
                    found.append(f"{label}: {s[:100]}")
                    break
        for f in found:
            fails.append(f"FAIL {where}: {f}")
        if found:
            bad.append(sha)
    return fails, bad, len(commits)


def commit_fix(cfg, base, bad):
    name = cfg["author_name"] or git("config", "user.name", check=False).strip()
    email = cfg["author_email"] or git("config", "user.email", check=False).strip()
    branch = git("rev-parse", "--abbrev-ref", "HEAD").strip()
    pushed = any(git("branch", "-r", "--contains", s, check=False).strip() for s in bad)
    tmp = "/tmp/attribution_check.py"
    plain = not re.search(r"[\"'$`\\!]", name + email)
    exec_cmd = (f'python3 {tmp} clean-msg --name "{name}" --email "{email}"' if plain else
                f"python3 {tmp} clean-msg --name {shlex.quote(name)} --email {shlex.quote(email)}")
    lines = ["", "Fix (rewrites the commits on this branch; paste in zsh from the repo root):", "",
             f"cp {shlex.quote(os.path.abspath(__file__))} {tmp}"]
    if pushed:
        lines.insert(2, f"Some of these commits are already on a remote. Rewriting {branch} would need a force push, "
                        "which the pre-push hook blocks, so this makes a clean branch to push and PR instead.")
        lines.append(f"git switch -c {shlex.quote(branch + '-clean')}")
    lines += [f"git rebase {base} --exec " + (f"'{exec_cmd}'" if plain else shlex.quote(exec_cmd)),
              f"python3 {tmp} commits --base {base}"]
    return lines


def clean_msg(name, email):
    """Amend HEAD: drop attribution lines from its message and reset author and committer."""
    msg = git("log", "-1", "--format=%B")
    keep = []
    for line in msg.splitlines():
        s = line.strip()
        if re.match(r"^co-authored-by:", s, re.I) or any(rx.search(s) for _, rx in LINE_RULES):
            continue
        keep.append(line)
    text = "\n".join(keep).rstrip() + "\n"
    env = dict(os.environ, GIT_AUTHOR_NAME=name, GIT_AUTHOR_EMAIL=email,
               GIT_COMMITTER_NAME=name, GIT_COMMITTER_EMAIL=email)
    r = subprocess.run(["git", "commit", "--amend", "--allow-empty", "--reset-author", "-F", "-"],
                       input=text, text=True, env=env)
    return r.returncode


# ---------------------------------------------------------------- tracked files

def tracked():
    return [p for p in git("ls-files", "-z").split("\0") if p]


def check_files(cfg):
    fails, n = [], 0
    for p in tracked():
        if ignored(p, cfg) or p.lower().endswith(BINARY_EXT) or not os.path.isfile(p):
            continue
        if os.path.getsize(p) > MAX_TEXT:
            continue
        with open(p, "rb") as f:
            data = f.read()
        if b"\0" in data[:8192]:
            continue
        n += 1
        for ln, label, line in line_hits(data.decode("utf-8", "replace"), cfg):
            fails.append(f"FAIL {p}:{ln}: {label}: {line}")
    return fails, n


# ---------------------------------------------------------------- binaries

def png_chunks(buf, at=0):
    found, i = [], at + 8
    while i + 8 <= len(buf):
        length = int.from_bytes(buf[i:i + 4], "big")
        ctype = buf[i + 4:i + 8]
        if ctype not in PNG_OK:
            found.append(ctype.decode("latin1"))
        i += 12 + length
        if ctype == b"IEND":
            break
    return found


def jpeg_segments(buf):
    found, i = [], 2
    while i + 4 <= len(buf) and buf[i] == 0xFF:
        marker = buf[i + 1]
        if marker in (0xDA, 0xD9):
            break
        length = int.from_bytes(buf[i + 2:i + 4], "big")
        head = buf[i + 4:i + 4 + min(max(length - 2, 0), 40)]
        if marker == 0xE1:
            found.append("EXIF" if head.startswith(b"Exif") else "XMP")
        elif marker == 0xEB:
            found.append("JUMBF/C2PA")
        elif marker == 0xED:
            found.append("IPTC")
        elif marker == 0xFE:
            found.append("comment")
        i += 2 + length
    return found


def webp_chunks(buf):
    found, i = [], 12
    while i + 8 <= len(buf):
        ctype = buf[i:i + 4]
        length = int.from_bytes(buf[i + 4:i + 8], "little")
        if ctype not in WEBP_OK:
            found.append({b"EXIF": "EXIF", b"XMP ": "XMP"}.get(ctype, ctype.decode("latin1").strip() or "?"))
        i += 8 + length + (length & 1)
    return found


def gif_blocks(buf):
    found = []
    if len(buf) < 13:
        return ["truncated GIF"]
    i = 13
    if buf[10] & 0x80:  # global color table
        i += 3 * (2 << (buf[10] & 7))

    def skip_subblocks(j):
        while j < len(buf) and buf[j]:
            j += 1 + buf[j]
        return j + 1

    while i < len(buf):
        b = buf[i]
        if b == 0x3B:  # trailer
            break
        if b == 0x21 and i + 1 < len(buf):
            label = buf[i + 1]
            if label == 0xFE:
                found.append("comment")
            elif label == 0xFF and i + 3 < len(buf):
                app = buf[i + 3:i + 3 + buf[i + 2]]
                if app.startswith(b"XMP Data"):
                    found.append("XMP")
                elif app not in GIF_APP_OK:
                    found.append("application block " + app.decode("latin1", "replace"))
            i = skip_subblocks(i + 2)
        elif b == 0x2C and i + 10 <= len(buf):  # image descriptor
            flags = buf[i + 9]
            i += 10
            if flags & 0x80:
                i += 3 * (2 << (flags & 7))
            i = skip_subblocks(i + 1)  # LZW minimum code size, then data
        else:
            found.append("unreadable GIF block")
            break
    return found


def svg_problems(buf):
    t = buf.decode("utf-8", "replace")
    found = []
    if re.search(r"<(?:\w+:)?metadata[\s>/]", t, re.I):
        found.append("<metadata>")
    # Any comment fails: tools stamp files with comments, and no list
    # of tool names keeps up. Hand-written notes belong in the source, not the SVG.
    if "<!--" in t:
        found.append("comment")
    if re.search(r"<x:xmpmeta|<\?xpacket", t):
        found.append("XMP")
    if re.search(r"c2pa|jumbf", t, re.I):
        found.append("C2PA/JUMBF")
    if re.search(r"xmlns:(?:sodipodi|inkscape|sketch|figma|illustrator|x)=", t, re.I):
        found.append("tool namespace")
    if AI_NAME.search(re.sub(r"<(?:path|g|rect|circle|polygon|line)\b[^<>]*>", "", t)):
        found.append("AI tool name")
    return found


def image_problems(buf, name):
    low = name.lower()
    if low.endswith((".jpg", ".jpeg")) or buf[:2] == b"\xff\xd8":
        return sorted(set(jpeg_segments(buf)))
    if low.endswith(".svg"):
        return sorted(set(svg_problems(buf)))
    if low.endswith(".webp") or (buf[:4] == b"RIFF" and buf[8:12] == b"WEBP"):
        return sorted(set(webp_chunks(buf)))
    if low.endswith(".gif") or buf[:6] in (b"GIF87a", b"GIF89a"):
        return sorted(set(gif_blocks(buf)))
    found, at = [], buf.find(PNG_SIG)
    while at != -1:  # PNG files, and PNGs inside .ico and .icns
        found += png_chunks(buf, at)
        at = buf.find(PNG_SIG, at + 8)
    return sorted(set(found))


def pdf_unescape(raw):
    """A PDF literal string's bytes with its backslash escapes resolved."""
    out, i = bytearray(), 0
    simple = {b"n": b"\n", b"r": b"\r", b"t": b"\t", b"b": b"\b", b"f": b"\f",
              b"(": b"(", b")": b")", b"\\": b"\\"}
    while i < len(raw):
        c = raw[i:i + 1]
        if c != b"\\" or i + 1 >= len(raw):
            out += c
            i += 1
            continue
        nxt = raw[i + 1:i + 2]
        if nxt in simple:
            out += simple[nxt]
            i += 2
        elif nxt.isdigit() and nxt < b"8":
            j = i + 1
            while j < len(raw) and j < i + 4 and raw[j:j + 1].isdigit() and raw[j:j + 1] < b"8":
                j += 1
            out.append(int(raw[i + 1:j], 8) & 0xFF)
            i = j
        elif nxt in (b"\r", b"\n"):  # line continuation
            i += 2 + (nxt == b"\r" and raw[i + 2:i + 3] == b"\n")
        else:
            out += nxt
            i += 2
    return bytes(out)


def pdf_text(raw):
    """A PDF string's bytes as text: UTF-16 with either byte-order mark, else Latin-1 without NULs."""
    if raw[:2] == b"\xfe\xff":
        return raw[2:].decode("utf-16-be", "replace")
    if raw[:2] == b"\xff\xfe":
        return raw[2:].decode("utf-16-le", "replace")
    return raw.replace(b"\x00", b"").decode("latin1", "replace")


def pdf_problems(buf, cfg):
    texts = [buf]
    for m in re.finditer(rb"stream\r?\n", buf):
        end = buf.find(b"endstream", m.end())
        if end == -1:
            continue
        try:  # capped, so a hostile stream cannot exhaust memory
            texts.append(zlib.decompressobj().decompress(buf[m.end():end], 8 * 1024 * 1024))
        except zlib.error:
            pass
    found = set()
    for t in texts:
        low = t.lower()
        if b"c2pa" in low or b"jumb" in low:
            found.add("C2PA/JUMBF")
        for key in (b"Creator", b"Producer", b"Author"):
            vals = [pdf_text(pdf_unescape(v))
                    for v in re.findall(rb"/" + key + rb"\s*\(((?:[^()\\]|\\.)*)\)", t, re.S)]
            for h in re.findall(rb"/" + key + rb"\s*<([0-9A-Fa-f\s]*)>", t):  # hex strings, often UTF-16
                digits = re.sub(rb"\s", b"", h).decode("ascii")
                vals.append(pdf_text(bytes.fromhex(digits[: len(digits) // 2 * 2])))
            for s in vals:
                if AI_NAME.search(s) or AI_LOOSE.search(s) or DOC_TOOL.search(s):
                    found.add(f"/{key.decode()} {s[:60]!r}")
        if b"<x:xmpmeta" in t:
            x = t.decode("utf-8", "replace")
            if AI_NAME.search(x) or DOC_TOOL.search(x) or re.search(r"trainedAlgorithmicMedia|DigitalSourceType", x):
                found.add("XMP with AI or tool provenance")
    return sorted(found)


def office_problems(path, cfg):
    found = []
    with zipfile.ZipFile(path) as z:  # a path or a file object
        names = z.namelist()
        unpacked = 0  # total unpacked, so many small parts can't add up to a bomb
        for n in names:
            low = n.lower()
            if "c2pa" in low or "jumb" in low:
                found.append(f"{n}: content credentials part")
            elif "/media/" in low and low.endswith(IMAGE_EXT):
                size = z.getinfo(n).file_size
                unpacked += size
                if size > MAX_PART or unpacked > MAX_BINARY:
                    found.append(f"{n}: unreadable (too large)")
                    break
                p = image_problems(z.read(n), n)
                if p:
                    found.append(f"{n}: {', '.join(p)}")
        for n in ("docProps/core.xml", "docProps/app.xml", "docProps/custom.xml"):
            if n not in names:
                continue
            if z.getinfo(n).file_size > MAX_PART:
                found.append(f"{n}: unreadable (too large)")
                continue
            xml = z.read(n).decode("utf-8", "replace")
            if DOC_TOOL.search(xml) or AI_NAME.search(xml):
                found.append(f"{n}: attribution or tool name in document properties")
            if n == "docProps/core.xml" and cfg["author_name"]:
                ok = {cfg["author_name"], ""} | {a.strip() for a in cfg["allow"]}
                for tag in ("dc:creator", "cp:lastModifiedBy"):
                    m = re.search(rf"<{tag}>([^<]*)</{tag}>", xml)
                    if m and m.group(1).strip() not in ok:
                        found.append(f"{n}: {tag} {m.group(1).strip()!r}, expected {cfg['author_name']!r}")
    return found


def binary_problems(p, buf, cfg):
    low = p.lower()
    try:
        if low.endswith(OFFICE_EXT):
            return office_problems(io.BytesIO(buf), cfg)
        return pdf_problems(buf, cfg) if low.endswith(".pdf") else image_problems(buf, p)
    except (zipfile.BadZipFile, OSError, ValueError, IndexError, RuntimeError, NotImplementedError,
            EOFError, KeyError, zlib.error) as e:  # encrypted, corrupt or truncated files
        return [f"unreadable ({e.__class__.__name__})"]


def check_binaries(cfg, files=None):
    if files is None:
        files = [p for p in tracked() if p.lower().endswith(BINARY_EXT) and not ignored(p, cfg)]
    fails = []
    for p in files:
        if not os.path.isfile(p):
            if os.path.isabs(p):  # a named file that is missing; tracked lists skip deleted files
                fails.append(f"FAIL {p}: not a file")
            continue
        if not p.lower().endswith(BINARY_EXT):  # only named files get here
            fails.append(f"FAIL {p}: not a type this check reads ({os.path.splitext(p)[1] or 'no extension'})")
            continue
        if os.path.getsize(p) > MAX_BINARY:
            fails.append(f"FAIL {p}: unreadable (too large)")
            continue
        try:
            with open(p, "rb") as f:
                buf = f.read()
        except OSError as e:
            buf, probs = None, [f"unreadable ({e.__class__.__name__})"]
        if buf is not None:
            probs = binary_problems(p, buf, cfg)
        for pr in probs:
            fails.append(f"FAIL {p}: {pr}")
    return fails, len(files)


def check_staged(cfg):
    """Staged images and documents, read from the index so the commit's content is what's checked."""
    out = subprocess.run(["git", "diff", "--cached", "--name-only", "--diff-filter=ACMRT", "-z"],
                         capture_output=True)
    if out.returncode != 0:
        sys.stderr.write("git diff --cached failed\n")
        sys.exit(2)
    names = [n.decode("utf-8", "surrogateescape") for n in out.stdout.split(b"\0") if n]
    files = [p for p in names if p.lower().endswith(BINARY_EXT) and not ignored(p, cfg)]
    fails = []
    for p in files:
        size = subprocess.run(["git", "cat-file", "-s", ":" + p], capture_output=True, text=True)
        if size.returncode == 0 and size.stdout.strip().isdigit() and int(size.stdout) > MAX_BINARY:
            fails.append(f"FAIL {p}: unreadable (too large)")
            continue
        blob = subprocess.run(["git", "cat-file", "blob", ":" + p], capture_output=True)
        if blob.returncode != 0:
            fails.append(f"FAIL {p}: could not read the staged file")
            continue
        for pr in binary_problems(p, blob.stdout, cfg):
            fails.append(f"FAIL {p}: {pr}")
    return fails, len(files)


# ---------------------------------------------------------------- main

def main(argv):
    if any(a in ("-h", "--help") for a in argv):
        sys.stdout.write(__doc__)
        return 0
    cmd = argv[0] if argv and not argv[0].startswith("-") else "all"
    rest = argv[1:] if argv and not argv[0].startswith("-") else argv
    if cmd == "clean-msg":
        a = dict(zip(rest[::2], rest[1::2]))
        if "--name" not in a or "--email" not in a:
            sys.stderr.write("clean-msg needs --name and --email\n")
            return 2
        return clean_msg(a["--name"], a["--email"])
    if cmd not in ("all", "commits", "files", "binaries", "staged", "text"):
        sys.stderr.write(__doc__)
        return 2

    if cmd == "text":
        src = rest[0] if rest else "-"
        data = sys.stdin.read() if src == "-" else open(src, encoding="utf-8", errors="replace").read()
        cfg = load_config(git("rev-parse", "--show-toplevel", check=False).strip() or ".")
        hits = line_hits(data, cfg)
        for ln, label, line in hits:
            print(f"FAIL {'stdin' if src == '-' else src}:{ln}: {label}: {line}")
        if hits:
            print("Fix: remove these lines from the PR body or release notes before posting.")
            return 1
        print("ok   text: no attribution lines")
        return 0

    files = None
    if cmd == "binaries" and rest:
        # Named files: the shared check kits run on their own output, often outside any repo.
        # binaries takes no options, so "--" only ends options and any other "--x" is refused.
        names = rest[rest.index("--") + 1:] if "--" in rest else rest
        bad = [a for a in (rest[:rest.index("--")] if "--" in rest else rest) if a.startswith("--")]
        if bad:
            sys.stderr.write(f"binaries takes no options ({' '.join(bad)}); put -- before a file name that starts with --\n")
            return 2
        if not names:
            sys.stderr.write("binaries --: no files named\n")
            return 2
        files = [os.path.abspath(p) for p in names]
        root = git("rev-parse", "--show-toplevel", check=False).strip()
    else:
        root = git("rev-parse", "--show-toplevel").strip()
    if root:
        os.chdir(root)
    cfg = load_config(root) if root else load_config(".")
    if cmd in ("all", "commits") and (not cfg["author_name"] or not cfg["author_email"]):
        print("WARN no author_name or author_email under [attribution] in .emruz/project.toml: "
              "commit identities checked for AI tool names only")
    fails, fix = [], []

    if cmd in ("all", "commits"):
        base = rest[rest.index("--base") + 1] if "--base" in rest else default_base()
        base = git("rev-parse", base).strip()
        f, bad, n = check_commits(cfg, base)
        fails += f
        print(f"{'FAIL' if f else 'ok  '} commits: {n} on {base[:9]}..HEAD, {len(bad)} with findings")
        if bad:
            fix += commit_fix(cfg, base, bad)
    if cmd in ("all", "files"):
        f, n = check_files(cfg)
        fails += f
        print(f"{'FAIL' if f else 'ok  '} files: {n} tracked text files, {len(f)} findings")
        if f:
            fix += ["", "Fix files: remove the lines above in a new commit. If a line is meant to stay "
                        "(a human co-author), add it to allow under [attribution] in .emruz/project.toml."]
    if cmd in ("all", "binaries"):
        f, n = check_binaries(cfg, files)
        fails += f
        print(f"{'FAIL' if f else 'ok  '} binaries: {n} images and documents, {len(f)} findings")
        if f:
            fix += ["", "Fix binaries: regenerate each file from its source on your own machine and commit that. "
                        "Never commit a file that passed through a tool or service that stamps it. "
                        "Clean means: " + FIX_HINT + ". This check never strips metadata."]
    if cmd == "staged":
        f, n = check_staged(cfg)
        fails += f
        print(f"{'FAIL' if f else 'ok  '} staged: {n} images and documents, {len(f)} findings")
        if f:
            fix += ["", "Commit stopped: these staged files carry metadata. Copying or generating a file adds it, "
                        "so a clean source proves nothing. Regenerate the file from its source on your own machine, "
                        "or strip it so that " + FIX_HINT + ". Then git add it again."]
    for line in fails:
        print(line)
    for line in fix:
        print(line)
    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
