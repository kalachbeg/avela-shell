"""File types: a sheet of paper carrying a small drawing, a coloured band with the type's short name where that helps."""
from drawn import *
import drawn_props as P

PAGE = rpoly([(54, 22), (156, 22, 4), (202, 68, 4), (202, 234), (54, 234)], 15)
def page(body='', band=None, label='', tones=PAPER, lines=0):
    inner = ''
    for i in range(lines): inner += line(f'M80 {96 + i * 24}h{92 if i < lines - 1 else 56}', D() * 1.3, TXT)
    if band: inner += fill(rrect(40, 176, 180, 70, 2), band[1]) + fill(rrect(40, 176, 180, 7, 1), band[0]) + fill(rrect(40, 222, 180, 20, 1), band[2], .7)
    s = shadow(128, 234, 78, 8) + form(PAGE, tones, inner, s=11, l=0)
    s += form(rpoly([(156, 22, 3), (202, 68, 3), (168, 68, 12)], 7), T(tones[1], tones[2], tones[2]), s=4, l=0, heavy=False)
    if band: s += line('M57 176h142', D())
    if label: s += at(P.text_label, 128, 205, 1, 0, label, '#fffdf2', 34 if len(label) < 4 else 28 if len(label) < 5 else 23)
    return s + body
def ta(label, band, prop=None, k=.8): return page(at(prop, 122, 118, k) if prop else at(P.code, 128, 112, 1.0, 0, band[1]), band, label)
def grid():
    s = form(rrect(-44, -36, 88, 72, 7), CREAM, fill(rrect(-50, -40, 100, 20, 1), GREEN[1]) + fill(rrect(-50, -40, 30, 90, 1), GREEN[0], .6), s=0, l=0)
    return s + line('M-44 -16h88M-44 2h88M-44 20h88M-16 -36v72M14 -36v72', Fn())
def disc(tones=METAL):
    return form(ell(0, 0, 46), tones, fill('M0 0L-50 -22A54 54 0 0 1 -18 -52z', '#fff', .5) + fill('M0 0L50 22A54 54 0 0 1 18 52z', SLATE[0], .5), s=7, l=4) + form(ell(0, 0, 15), CREAM, s=0, l=0, w=D(), heavy=False) + flat(ell(0, 0, 5), NIGHT, w=Fn())
def cylinders(tones=SLATE):
    s = ''
    for y in (22, 0, -22):
        s += form(f'M-36 {y - 8}v16a36 11 0 0 0 72 0v-16z', tones, s=5, l=0) + form(ell(0, y - 8, 36, 11), T(tones[0], tones[0], tones[1]), s=0, l=0, w=D() * 1.2, heavy=False)
    return s
def key(tones=OCHRE):
    return line('M4 4L40 40M28 28l10-10M36 36l8-8', 9 / Pen.k + 2 * D()) + line('M4 4L40 40M28 28l10-10M36 36l8-8', 9 / Pen.k, tones[1]) + form(ell(-16, -16, 24), tones, s=5, l=3) + flat(ell(-20, -20, 8), PAPER[1], w=D())
def calendar():
    return (form(rrect(-44, -38, 88, 82, 10), CREAM, fill(rrect(-50, -44, 100, 28, 1), BRICK[1]) + dots([(x, y) for x in (-24, -8, 8, 24) for y in (4, 18, 32)], 4, TXT), s=6, l=0) +
            line('M-44 -16h88', D()) + line('M-22 -46v14M22 -46v14', 7 / Pen.k + 2 * D() * .8) + line('M-22 -46v14M22 -46v14', 7 / Pen.k, METAL[0]) + fill(ell(8, 18, 7), GREEN[1]))
def qmark(c=TXT):
    d = 'M-16 -18a17 17 0 1 1 26 14c-8 5-10 9-10 16'
    return line(d, 11 / Pen.k, c) + fill(ell(0, 34, 7), c)
def aa(): return at(P.text_label, 0, 4, 1, 0, 'Aa', DGREEN[2], 62)
def zipbox():
    box = form(rpoly([(40, 102), (216, 102), (206, 222), (50, 222)], 13), KRAFT, line('M60 200h36M60 186h22', 3.4, KRAFT[2], .8), s=13, l=6)
    lid = form(rrect(28, 66, 200, 46, 12), T('#f0d9ad', KRAFT[0], KRAFT[1]), s=8, l=5)
    tape = form(rrect(113, 56, 30, 118, 5), CREAM, s=5, l=0, w=D() * 1.3, heavy=False) + line('M128 70v92', 5, INK, 1, 'butt', ' stroke-dasharray="5 7"')
    pull = form(rrect(115, 166, 26, 40, 10), TERRA, s=5, l=3, w=D() * 1.3) + fill(ell(128, 192, 4.5), INK)
    label = form(rrect(160, 150, 40, 30, 5), CREAM, line('M168 160h24M168 170h14', 3.2, TXT), s=3, l=0, w=D(), heavy=False)
    return shadow(128, 226, 98, 10) + box + lid + tape + pull + label + leaf(64, 70, .7, -30)

M = {}
M['text-plain'] = page(at(P.pencil, 184, 176, 1.15, 32), lines=5)
M['x-office-document'] = page(at(P.pen_nib, 180, 136, .62, 150) , SLATE, 'DOC', lines=3)
M['x-office-spreadsheet'] = page(at(grid, 124, 120, 1.0), GREEN, 'XLS')
M['x-office-presentation'] = page(at(P.bars, 124, 124, 1.0), OCHRE, 'PPT')
M['application-pdf'] = page(band=BRICK, label='PDF', lines=3)
M['image-x-generic'] = page(at(P.picture, 128, 132, 1.28, -3) + sprout(190, 222, .6, 10))
M['audio-x-generic'] = page(at(P.vinyl, 120, 136, 1.2) + at(P.note, 172, 176, .9, 0, T(*PLUM)))
M['video-x-generic'] = page(at(P.clapper, 128, 146, 1.25))
M['application-zip'] = zipbox()
M['text-html'] = ta('HTML', TERRA, P.globe, .8)
M['text-x-script'] = page(line('M84 96l26 22-26 22', 11, GREEN[1]) + line('M84 96l26 22-26 22', 0, INK) + line('M120 142h40', 11, TXT), CHAR, 'SH', T('#4a4e36', '#34372a', '#26281c'))
M['application-x-executable'] = page(at(P.gear, 128, 128, 1.3) + at(P.bolt, 184, 196, .6, 8))
M['application-x-desktop'] = page(at(P.gear, 128, 120, .95, 0, METAL), SLATE, 'APP')
M['font-x-generic'] = page(at(aa, 126, 124, 1.0), PLUM, 'FONT')
M['package-x-generic'] = page(at(P.cube, 128, 132, 1.3) + at(P.arrow_down, 186, 196, .62))
M['application-x-cd-image'] = page(at(disc, 128, 124, 1.0), METAL, 'ISO')
M['application-epub+zip'] = page(at(P.book, 126, 134, 1.1, -5) + leaf(186, 214, .7, 30))
M['text-calendar'] = page(at(calendar, 128, 132, 1.25))
M['text-vcard'] = page(at(P.people, 128, 128, 1.15))
M['application-x-bittorrent'] = page(at(P.badge, 128, 132, 1.3, 0, at(P.arrow_down, 0, 0, 1.0)))
M['application-pgp-keys'] = page(at(key, 122, 124, 1.05), OCHRE, 'KEY')
M['application-sql'] = page(at(cylinders, 126, 122, 1.0), SLATE, 'SQL')
M['unknown'] = page(at(qmark, 128, 124, 1.25))
M['application-x-trash'] = page(leaf(128, 170, 1.9, -12, TERRA), tones=T(PAPER[1], PAPER[2], '#cfc39c'))
M['text-x-log'] = page(at(P.clock, 180, 190, .72), lines=5)
for k, lab, band in (('text-x-python', 'PY', SLATE), ('text-x-csrc', 'C', SLATE), ('text-x-c++src', 'C++', PLUM), ('application-javascript', 'JS', OCHRE), ('application-json', 'JSON', WOOD),
                     ('text-xml', 'XML', TERRA), ('text-css', 'CSS', SLATE), ('text-markdown', 'MD', CHAR), ('text-rust', 'RS', TERRA), ('text-x-java', 'JAVA', BRICK),
                     ('text-x-go', 'GO', SLATE), ('application-x-php', 'PHP', PLUM), ('application-x-yaml', 'YAML', BRICK), ('text-x-qml', 'QML', GREEN), ('text-x-lua', 'LUA', SLATE),
                     ('text-x-typescript', 'TS', SLATE), ('application-toml', 'TOML', WOOD), ('text-x-cmake', 'MAKE', GREEN)):
    M[k] = ta(lab, band)
MA = {
 'text-plain': 'text-x-generic text-x-plain text-x-readme text-x-authors text-x-copying application-octet-stream-x text-x-preview empty',
 'x-office-document': 'application-msword application-vnd.oasis.opendocument.text application-vnd.openxmlformats-officedocument.wordprocessingml.document application-rtf text-rtf libreoffice-text',
 'x-office-spreadsheet': 'application-vnd.ms-excel application-vnd.oasis.opendocument.spreadsheet application-vnd.openxmlformats-officedocument.spreadsheetml.sheet text-csv text-x-csv libreoffice-spreadsheet',
 'x-office-presentation': 'application-vnd.ms-powerpoint application-vnd.oasis.opendocument.presentation application-vnd.openxmlformats-officedocument.presentationml.presentation libreoffice-presentation',
 'application-pdf': 'application-x-pdf gnome-mime-application-pdf viewpdf',
 'image-x-generic': 'image-png image-jpeg image-gif image-bmp image-webp image-tiff image-svg+xml image-avif image-heif image-x-xcf image',
 'audio-x-generic': 'audio-mpeg audio-mp3 audio-x-wav audio-flac audio-x-flac audio-ogg audio-x-vorbis+ogg audio-aac audio-mp4 audio-opus audio-midi audio-x-mpegurl',
 'video-x-generic': 'video-mp4 video-x-matroska video-webm video-x-msvideo video-quicktime video-mpeg video-ogg video-x-flv video-x-ms-wmv',
 'application-zip': 'package-x-archive application-x-archive application-x-tar application-x-compressed-tar application-x-7z-compressed application-x-rar application-vnd.rar application-gzip application-x-gzip application-x-bzip application-x-bzip-compressed-tar application-x-xz application-x-xz-compressed-tar application-zstd application-x-zstd-compressed-tar application-x-zip application-x-zip-compressed application-java-archive',
 'text-html': 'application-xhtml+xml text-htmlh', 'text-x-script': 'application-x-shellscript text-x-sh application-x-sh text-x-bash application-x-fishscript application-x-zsh',
 'application-x-executable': 'application-x-sharedlib application-x-ms-dos-executable application-x-msdownload application-vnd.microsoft.portable-executable application-vnd.appimage application-x-elf exec binary',
 'application-x-desktop': 'application-x-kde-desktop', 'font-x-generic': 'font-ttf font-otf font-woff font-woff2 application-x-font-ttf application-x-font-otf font',
 'package-x-generic': 'application-x-deb application-vnd.debian.binary-package application-x-rpm application-x-pkg application-vnd.flatpak application-vnd.flatpak.ref application-x-alpm-package application-x-zstd-compressed-alpm-package',
 'application-x-cd-image': 'application-x-iso application-x-iso9660-image application-x-raw-disk-image application-x-cue',
 'application-epub+zip': 'application-x-mobipocket-ebook image-vnd.djvu application-x-fictionbook+xml', 'text-calendar': 'x-office-calendar text-vcalendar',
 'text-vcard': 'x-office-contact x-office-address-book text-x-vcard', 'application-pgp-keys': 'application-pgp-encrypted application-pgp-signature application-x-pem-key application-pkcs12 application-x-x509-ca-cert application-pkix-cert',
 'application-sql': 'application-x-sqlite3 application-x-sqlite2 application-vnd.oasis.opendocument.database text-x-sql', 'unknown': 'application-octet-stream application-x-zerosize',
 'text-x-python': 'text-x-python3 application-x-python-bytecode', 'text-x-csrc': 'text-x-chdr', 'text-x-c++src': 'text-x-c++hdr text-x-c++', 'application-javascript': 'text-javascript application-x-javascript',
 'text-xml': 'application-xml', 'text-markdown': 'text-x-markdown', 'text-rust': 'text-x-rust', 'text-x-java': 'text-x-java-source', 'application-x-yaml': 'text-x-yaml text-yaml', 'text-x-cmake': 'text-x-makefile text-x-meson',
 'text-x-log': 'text-x-changelog',
}
