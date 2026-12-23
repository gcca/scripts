"""Run from the repo root with the workstation's theme dependencies installed."""
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path


def run(*args, **kwargs):
    return subprocess.check_output(args, text=True, **kwargs)


def luminance(rgb):
    def channel(c):
        x = c / 255
        return x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4

    return sum(channel(c) * w for c, w in zip(bytes.fromhex(rgb), (.2126, .7152, .0722)))


def check(fg, bg, minimum=4.5):
    low, high = sorted([luminance(fg), luminance(bg)])
    ratio = (high + .05) / (low + .05)
    assert ratio >= minimum, (preset, fg, bg, ratio)


# Exercise the actual switcher without contacting running editors or writing user files.
setup = """
source fish/functions/gcca-theme.fish
for key in fish ghostty ghostty_toml eza delta emacs nvim
    set -g __gcca_theme_file_$key $TEST_DIR/$key
end
set -g __gcca_theme_file_eza $TEST_DIR/theme.yml
function _gcca-theme-load-emacs; return 0; end
function _gcca-theme-load-nvim; return 0; end
set -g __gcca_theme_dir_fish $TEST_DIR/.config/fish/themes
gcca-theme choose $argv[1] >/dev/null; or exit 1
if test "$argv[1]" = afterimage
    test "$fish_color_quote" = 175b36; or exit 1
    test "$fish_color_comment" = 796f78; or exit 1
    test "$fish_color_search_match" = "fff7fb --background=695000"; or exit 1
end
echo $BAT_THEME
echo $fish_color_selection
echo $fish_color_error
"""

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    for src, dst in [('fish/config.fish', 'fish'), ('ghostty-config', 'ghostty'),
                     ('ghostty-themes.toml', 'ghostty_toml'), ('nvim/init.lua', 'nvim')]:
        shutil.copy(src, root / dst)
    (root / 'emacs').write_text("'(custom-enabled-themes '(rose-pine))\n")
    (root / 'theme.yml').symlink_to(root / 'placeholder')
    # Delta resolves Git and bat paths relative to HOME.
    (root / '.cache').mkdir()
    (root / '.cache/bat').symlink_to(run('bat', '--cache-dir').strip())
    (root / '.config').mkdir()
    (root / '.config/ghostty').mkdir()
    (root / '.config/ghostty/config').symlink_to(root / 'ghostty')
    (root / '.config/bat').symlink_to(Path.home() / '.config/bat')
    themes = root / '.config/fish/themes'
    themes.mkdir(parents=True)
    for theme in (Path.home() / '.config/fish/themes').glob('*.theme'):
        if not (Path('fish/themes') / theme.name).exists():
            (themes / theme.name).symlink_to(theme)
    config = root / '.gitconfig'
    config.write_text(f'[include]\n  path = {root}/delta\n')
    env = dict(os.environ, TEST_DIR=tmp, GIT_CONFIG_GLOBAL=str(config), EZA_CONFIG_DIR=tmp)
    lines = Path('theme-colors.txt').read_text().splitlines()[1:]
    ids = run('fish', '-c', 'source fish/functions/gcca-theme.fish; gcca-theme list').split()
    assert ids == [line.split()[0] for line in lines]
    alias = run('fish', '-c', 'source fish/functions/gcca-theme.fish; gcca-theme show selenized')
    assert alias.splitlines()[0] == 'selenized-dark'
    manifest = Path('theme-templates/presets.tsv').read_text().splitlines()[1:]
    modes = {preset: mode for preset, mode, fish in (row.split('\t') for row in manifest)}
    assert len(ids) == len(set(ids)) and set(modes) <= set(ids)
    for line in lines:
        preset, emacs, nvim, bg, *colors = line.split()
        print(preset, flush=True)
        for color in colors:
            check(color, bg)
        bat, selected, error = run('fish', '-c', setup, preset,
                                   env=dict(env, XDG_CONFIG_HOME=str(root / '.config'))).splitlines()
        assert error == colors[-1], preset
        assert selected == f'{bg} --background={colors[2]}'
        assert f"'({emacs})" in (root / 'emacs').read_text()
        assert f'vim.cmd.colorscheme("{nvim}")' in (root / 'nvim').read_text()
        ghost = (root / 'ghostty').read_text()
        if preset.startswith(('selenized-', 'modus-')):
            name = preset.replace('-', ' ').title()
            if preset == 'selenized-white':
                name = str(Path('ghostty-themes', name).resolve())
            assert f'theme = {name}' in ghost.splitlines()
            resolved = run('ghostty', '+show-config', '--changes-only=false', '--no-pager',
                           env=dict(env, XDG_CONFIG_HOME=str(root / '.config'))).splitlines()
            assert f'background = #{bg}' in resolved, preset
            assert f'foreground = #{colors[0]}' in resolved, preset
        if preset in modes:
            mode = modes[preset]
            assert mode == ('light' if luminance(bg) > luminance(colors[0]) else 'dark')
            assert bat == 'GCCA-' + preset
            assert run('git', 'config', '--get', 'delta.' + mode, env=env).strip() == 'true'
            assert f'active = "{preset}"' in (root / 'ghostty_toml').read_text()
            assert f'search-background = #{colors[4]}' in ghost
            assert f'search-selected-background = #{colors[3]}' in ghost
        if preset == 'rose-pine-dawn':
            assert 'theme = Rose Pine Dawn' in ghost
            assert bat == 'Rose Pine Dawn'
            assert run('git', 'config', '--get', 'delta.light', env=env).strip() == 'true'
        assert ghost.count('selection-background =') == 1
        assert f'selection-background = #{colors[2]}' in ghost
        run('ghostty', '+validate-config', f'--config-file={root}/ghostty')
        assert run('git', 'config', '--get', 'delta.syntax-theme', env=env).strip() == bat
        assert (root / 'delta').is_file()
        assert (root / 'theme.yml').is_file()
        for style in (root / 'theme.yml').read_text().splitlines():
            if 'foreground:' in style:
                fg, *other = re.findall(r'#([0-9a-fA-F]{6})', style)
                check(fg, other[0] if other else bg, 4.5 if preset == 'afterimage' else 3)
        assert '\033[' in run('eza', '--color=always', '--color-scale=all',
                              '--color-scale-mode=gradient', '-l', '--git', 'fish', env=env)
        sample = run('bat', '--theme', bat, '--color=always', '--decorations=always',
                     '--paging=never', '--style=numbers', '-l', 'python', input='x = 123 # test\n')
        tokens = {word.strip(): bytes(map(int, rgb.split(';'))).hex()
                  for rgb, word in re.findall(r'38;2;([0-9;]+)m([^\033]+)', sample)}
        for token in ('1', 'test', '123', 'x'):
            check(tokens[token], bg, 3 if token in ('1', 'test') else 4.5)
        if preset == 'afterimage':
            assert tokens['1'] == tokens['test'] == '796f78'
            assert tokens['123'] == '695000'
            for tint in ('dcefe2', 'f9dde5', 'efe7cf'):
                check('6c606a', tint)
        for name, content in [('a.py', 'x = 123\n'), ('b.py', 'x = 456\n')]:
            (root / name).write_text(content)
        diff = subprocess.run(['git', 'diff', '--no-index', '--color=always', 'a.py', 'b.py'],
                              cwd=tmp, env=env, text=True, capture_output=True)
        assert diff.returncode == 1 and '38;2;' in diff.stdout
        output = run('delta', '--paging=never', '--width=120', '--true-color=always',
                     cwd=tmp, env=dict(env, HOME=tmp), input=diff.stdout)
        gutter = run('git', 'config', '--get', 'delta.line-numbers-zero-style', env=env)
        rgb = ';'.join(map(str, bytes.fromhex(gutter.strip().lstrip('#'))))
        assert f'38;2;{rgb}' in output, preset
        assert '123' in output and '456' in output
        if preset.startswith(('selenized-', 'modus-')):
            for fg in colors[6:8]:
                rgb = ';'.join(map(str, bytes.fromhex(fg)))
                assert f'38;2;{rgb}' in diff.stdout, preset
                assert f'48;2;{rgb}' in output, preset
            plain = re.sub(r'\033\[[0-9;]*m', '', output).replace(' ', '')
            assert '-x=123' in plain and '+x=456' in plain, preset
        if preset == 'afterimage':
            for fg, tint in [('175b36', 'dcefe2'), ('881f3b', 'f9dde5')]:
                check(fg, tint)
                rgb = ';'.join(map(str, bytes.fromhex(fg)))
                fill = ';'.join(map(str, bytes.fromhex(tint)))
                assert f'38;2;{rgb}' in diff.stdout
                assert f'48;2;{fill}' in output and f'48;2;{rgb}' in output
