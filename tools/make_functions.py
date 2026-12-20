#!/usr/bin/env python3
"""Writes docs/FUNCTIONS.md from spec.gmidl (every enum, settings struct and function, with its comment)."""
import pathlib, re
root = pathlib.Path(__file__).resolve().parent.parent
lines = (root / 'source/GMSteamAudio_gml/extensions/GMSteamAudio/source/spec.gmidl').read_text(encoding='utf-8').splitlines()
out = ['# GMSteamAudio: every function', '', 'Made from `spec.gmidl` by `tools/make_functions.py`. How to use them: [GUIDE.md](GUIDE.md).', '',
       'Functions that can fail return `0` or a handle when they worked and a negative `SteamAudioError` when not; `steam_audio_last_error()` says why.', '']
note, i, block = [], 0, None
def clean(t): return re.sub(r'\s+', ' ', t).strip()
while i < len(lines):
    s = lines[i].strip()
    if re.match(r'// -{20,}', s) and i + 2 < len(lines) and re.match(r'// -{20,}', lines[i + 2].strip()):
        out += ['## ' + lines[i + 1].strip()[3:], '']; note = []; i += 3; continue
    if s.startswith('//'):
        note.append(s[2:].strip())
    elif re.match(r'(enum|struct)\s+\w+', s) and block is None:
        kind, name = s.split()[:2]; block = (kind, name)
        out += [f'**`{name}`** ({"constants" if kind == "enum" else "struct"}) ' + clean(' '.join(note)), '']; note = []
    elif block and s.startswith('}'):
        block = None; out.append(''); note = []
    elif block and s and s != '{' and not s.startswith('['):
        a, _, c = s.partition('//')
        if block[0] == 'enum':
            m = re.match(r'(\w+)\s*=\s*(-?\d+)', a)
            if m: out.append(f'- `{block[1]}.{m[1]}` = {m[2]}' + (': ' + clean(c) if c.strip() else '')); note = []
        else:
            n = re.search(r'(\w+)\s*:', re.sub(r'\[.*?\]', '', a))
            if n: out.append(f'- `{n[1]}`' + (': ' + clean(' '.join(note)) if note else '')); note = []
    elif s.startswith('function'):
        m = re.match(r'function\s+(\w+)\((.*)\)\s*:', s)
        if not m[1].startswith('__'):
            args = [re.search(r'(\w+)\s*:|(\w+)\s*$', re.sub(r'\[.*?\]', '', a).strip()) for a in m[2].split(',') if a.strip()]
            out += [f'### `{m[1]}({", ".join(a[1] or a[2] for a in args)})`', '', clean(' '.join(note)), '']
        note = []
    elif not s:
        note = []
    i += 1
out += ['## Written in GML (script GMSteamAudio_Helpers)', '', '### `steam_audio_last_error()`', '', 'The last error as text, `""` when the last call worked. Also says so when the library itself is missing.', '',
        '### `steam_audio_mesh_create_vertex_buffer(vertex_buffer, stride, position_offset, material)`', '',
        'A mesh from a vertex buffer made for `pr_trianglelist`. `stride`: bytes of one vertex. `position_offset`: bytes before its x, y, z (0 when the format starts with the position). Call it before `vertex_freeze`.', '']
(root / 'docs/FUNCTIONS.md').write_text('\n'.join(out), encoding='utf-8', newline='\n')
print(sum(l.startswith('### ') for l in out), 'functions')
