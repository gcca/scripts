"""Build native bat, eza and Git assets for the GCCA- presets.

Run manually or via gcca-theme choose. Keep unchanged files' mtimes so bat
only needs to rebuild its cache after a palette or template change.
"""
from pathlib import Path
from string import Template

templates = Path(__file__).resolve().parent
repo = templates.parent
outputs = {
    'bat.tmTheme.in': 'bat/themes/GCCA-{id}.tmTheme',
    'eza.yml.in': 'eza/themes/generated-{id}.yml',
    'delta.gitconfig.in': 'delta/themes/gcca-{id}.gitconfig',
}


def tint(bg, accent, amount):
    return bytes(round(a + (b - a) * amount)
                 for a, b in zip(bytes.fromhex(bg), bytes.fromhex(accent))).hex()


def render():
    patterns = {path: Template((templates / src).read_text()) for src, path in outputs.items()}
    rows = (templates / 'presets.tsv').read_text().splitlines()[1:]
    modes = {preset: mode for preset, mode, fish in (row.split('\t') for row in rows)}
    lines = (repo / 'theme-colors.txt').read_text().splitlines()
    for line in lines[1:]:
        preset, _, _, bg, fg, muted, selection, current, other, number, added, removed, *extra = line.split()
        # Modus variants can distinguish errors from lines removed in a diff.
        error, = extra or [removed]
        name = 'GCCA-' + preset
        if preset not in modes:
            continue
        mode = modes[preset]
        for path, template in patterns.items():
            target = repo / path.format(id=preset)
            content = template.substitute(
                id=preset, name=name, mode=mode, bg=bg, fg=fg, muted=muted,
                selection=selection, current=current, other=other, number=number,
                added=added, removed=removed, error=error, line_bg=tint(bg, fg, .06),
                plus_bg=tint(bg, added, .08), minus_bg=tint(bg, removed, .08))
            if not target.exists() or target.read_text() != content:
                target.write_text(content)


if __name__ == '__main__':
    render()
