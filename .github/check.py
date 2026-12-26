#!/usr/bin/env python3
"""Looks over the whole repository: does every file parse, are the translations complete, do the links lead somewhere.
Run it before you send something: python3 .github/check.py"""
import ast, json, os, re, shutil, struct, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

os.chdir(os.path.join(os.path.dirname(os.path.realpath(__file__)), '..'))
files = [f for f in subprocess.run(['git', 'ls-files', '-co', '--exclude-standard'], capture_output=True, text=True, check=True).stdout.split('\n') if os.path.isfile(f)]
wrong = []


def text(f):
    with open(f, encoding='utf-8') as h: return h.read()


def first(f):
    with open(f, 'rb') as h: return h.readline(80)


def tool(f, *cmd):
    r = subprocess.run([*cmd, f], capture_output=True, text=True, env={**os.environ, 'LC_ALL': 'C'})
    if r.returncode: wrong.append('\n'.join(l for l in (r.stderr + r.stdout).split('\n') if 'rror: ' in l or '[syntax]' in l or 'line ' in l) or f'{f}: {cmd[0]} is not happy with it')


def chunks(b, webp):
    """the names of the parts of a WebP or PNG file"""
    p = 12 if webp else 8
    while p + 8 <= len(b):
        if webp: name, n = b[p:p+4], struct.unpack('<I', b[p+4:p+8])[0]; p += 8 + n + n % 2
        else: name, n = b[p+4:p+8], struct.unpack('>I', b[p:p+4])[0]; p += 12 + n
        yield name


lint = shutil.which('qmllint6') or next((p for p in ('/usr/lib/qt6/bin/qmllint', '/usr/lib64/qt6/bin/qmllint') if os.path.exists(p)), None)
if not lint: print('qmllint is not here, the QML files are not checked')

def look(f):
    head = first(f) if '.' not in os.path.basename(f) or f.endswith(('.sh', '.py')) else b''
    try:
        if f.endswith('.py') or head.startswith(b'#!') and b'python' in head: ast.parse(text(f))
        elif f.endswith('.sh') or re.match(rb'#!.*\b(ba)?sh\b', head): tool(f, 'bash', '-n')
        elif f.endswith('.json'): json.loads(text(f))
        elif f.endswith('.qml') and lint: tool(f, lint)
        elif f.endswith('.md'):
            for to in re.findall(r'(?:\]\(|(?:src|href|srcset)=")([^)"#\s]+)', text(f)):
                if '://' not in to and not os.path.exists(os.path.join(os.path.dirname(f), to)): wrong.append(f'{f}: {to} is not there')
        elif f.endswith(('.webp', '.png')):
            # pictures must not tell where, when or with what they were made
            with open(f, 'rb') as h: told = {b'EXIF', b'XMP ', b'eXIf', b'tEXt', b'iTXt', b'zTXt'} & set(chunks(h.read(), f.endswith('.webp')))
            if told: wrong.append(f'{f}: has hidden data ({b" ".join(told).decode()})')
    except (SyntaxError, ValueError) as e: wrong.append(f'{f}: {e}')


with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as pool: list(pool.map(look, files))

words = text('shell/I18n.js')
languages = len(re.search(r'columns = \{([^}]*)\}', words)[1].split(','))
table = words[words.index('const table = {'):]
for key, row in re.findall(r'^    ("(?:[^"\\]|\\.)*"): (\[.*?\]),?(?: *//.*)?$', table, re.M):
    if len(json.loads(row)) != languages: wrong.append(f'shell/I18n.js: {key} needs {languages} translations')

print('\n'.join(wrong) or f'{len(files)} files, all fine')
sys.exit(bool(wrong))
