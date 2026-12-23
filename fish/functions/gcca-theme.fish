# Preset rows: id, fish theme, Ghostty theme, bat theme, eza yml, delta theme file, emacs theme, nvim colorscheme.
# Delta theme files live in <repo>/delta/themes and are linked as ~/.config/delta/theme.gitconfig,
# which ~/.gitconfig includes after [delta].
# Emacs/nvim "-" means this preset does not change custom.el / init.lua.
# Nvim colorschemes come from the Themes block (vim.pack.add) in <repo>/nvim/init.lua;
# open nvim instances are switched live through their default server sockets.
set -g __gcca_theme_rows \
    "tokyonight"\t"tokyonight_night"\t"tokyonight-firefly"\t"tokyonight_night"\t"gcca-tokyonight.yml"\t"tokyonight.gitconfig"\t"doom-tokyo-night"\t"tokyonight-night" \
    "catppuccin"\t"catppuccin-mocha"\t"catppuccin"\t"Catppuccin Mocha"\t"gcca-catppuccin-mocha.yml"\t"catppuccin.gitconfig"\t"doom-catppuccin-mocha"\t"catppuccin-mocha" \
    "gruvbox"\t"gruvbox_dark"\t"gruvbox"\t"gruvbox-dark"\t"gcca-gruvbox-dark.yml"\t"gruvbox.gitconfig"\t"doom-gruvbox"\t"gruvbox" \
    "rose-pine"\t"rose-pine"\t"rose-pine"\t"Rose Pine"\t"gcca-rose-pine.yml"\t"rose-pine.gitconfig"\t"rose-pine"\t"rose-pine-main" \
    "rose-pine-dawn"\t"rose-pine-dawn"\t"rose-pine-dawn"\t"Rose Pine Dawn"\t"gcca-rose-pine-dawn.yml"\t"rose-pine-dawn.gitconfig"\t"rose-pine-dawn"\t"rose-pine-dawn" \
    "dracula"\t"Dracula"\t"dracula"\t"GCCA Dracula"\t"gcca-dracula.yml"\t"dracula.gitconfig"\t"doom-dracula"\t"dracula" \
    "solarized-light"\t"iTerm2 Solarized Light"\t"solarized-light"\t"GCCA Solarized (light)"\t"solarized-light.yml"\t"solarized-light.gitconfig"\t"doom-solarized-light"\t"solarized-light" \
    "solarized-dark"\t"Solarized Dark Higher Contrast"\t"solarized-dark"\t"GCCA Solarized (dark)"\t"gcca-solarized-dark.yml"\t"solarized.gitconfig"\t"doom-solarized-dark-high-contrast"\t"solarized-dark" \
    "solarized-dark-patched"\t"Solarized Dark - Patched"\t"solarized-dark-patched"\t"GCCA Solarized (dark)"\t"gcca-solarized-dark.yml"\t"solarized.gitconfig"\t"doom-solarized-dark"\t"solarized-dark" \
    "afterimage"\t"gcca-afterimage"\t"afterimage"\t"Afterimage"\t"Afterimage.yaml"\t"afterimage.gitconfig"\t"afterimage"\t"afterimage" \
    "aubade"\t"Aubade"\t"aubade"\t"Aubade"\t"aubade.yml"\t"aubade.gitconfig"\t"aubade"\t"aubade" \
    "outrun-electric"\t"outrun-electric"\t"outrun-electric"\t"Outrun Electric"\t"outrun-electric.yml"\t"outrun-electric.gitconfig"\t"doom-outrun-electric"\t"outrun-electric" \
    "hax0r-blue"\t"HaX0R_BLUE"\t"hax0r-blue"\t"Hax0R-Blue"\t"Hax0R-Blue.yaml"\t"hax0r-blue.gitconfig"\t"doom-winter-is-coming-dark-blue"\t"winteriscoming-blue" \
    "atlas-ragnarok"\t"atlas-ragnarok"\t"atlas-ragnarok"\t"Atlas Ragnarok"\t"atlas-ragnarok.yml"\t"atlas-ragnarok.gitconfig"\t"atlas-ragnarok"\t"atlas-ragnarok" \
    "black-metal"\t"black-metal"\t"black-metal"\t"Black Metal"\t"black-metal.yml"\t"black-metal.gitconfig"\t"doom-pine"\t"base16-black-metal"

# Template-based presets reuse the editor names in the shared palette table.
set -g __gcca_theme_repo (dirname (dirname (dirname (readlink -f (status filename)))))
set -g __gcca_generated_presets
begin
    set -l palettes (command cat "$__gcca_theme_repo/theme-colors.txt")
    while read -l line
        string match -q '#*' -- $line; and continue
        string split \t -- $line | read -fL id mode fish_theme
        set -l row (string match -r "^$id .*" -- $palettes)
        string split ' ' -- $row | read -fL preset emacs_theme nvim_theme colors
        set -ga __gcca_generated_presets $id
        set -ga __gcca_theme_rows (string join \t -- $id "$fish_theme" $id "GCCA-$id" "generated-$id.yml" "gcca-$id.gitconfig" $emacs_theme $nvim_theme)
    end <"$__gcca_theme_repo/theme-templates/presets.tsv"
end

function _gcca-theme-ids
    for row in $__gcca_theme_rows
        string split -f1 \t -- $row
    end
end

function _gcca-theme-row
    set -l id $argv[1]
    if test "$id" = solarized
        set id solarized-dark
    else if test "$id" = selenized
        set id selenized-dark
    end
    for row in $__gcca_theme_rows
        if test (string split -f1 \t -- $row) = "$id"
            echo $row
            return 0
        end
    end
    return 1
end

function _gcca-theme-err
    echo "gcca-theme: $argv" >&2
end

function _gcca-theme-usage
    echo "Usage: gcca-theme list | show [id] | choose <id>" >&2
    return 1
end

function _gcca-theme-file
    switch $argv[1]
        case fish
            if set -q __gcca_theme_file_fish
                echo $__gcca_theme_file_fish
            else
                echo $HOME/.config/fish/config.fish
            end
        case ghostty
            if set -q __gcca_theme_file_ghostty
                echo $__gcca_theme_file_ghostty
            else
                echo $HOME/.config/ghostty/config
            end
        case ghostty-toml
            if set -q __gcca_theme_file_ghostty_toml
                echo $__gcca_theme_file_ghostty_toml
            else
                echo $__gcca_theme_repo/ghostty-themes.toml
            end
        case eza-link
            if set -q __gcca_theme_file_eza
                echo $__gcca_theme_file_eza
            else
                echo $HOME/.config/eza/theme.yml
            end
        case eza-dir
            if set -q __gcca_theme_dir_eza
                echo $__gcca_theme_dir_eza
            else
                echo $HOME/.config/eza/eza-themes/themes
            end
        case delta-link
            if set -q __gcca_theme_file_delta
                echo $__gcca_theme_file_delta
            else
                echo $HOME/.config/delta/theme.gitconfig
            end
        case delta-dir
            if set -q __gcca_theme_dir_delta
                echo $__gcca_theme_dir_delta
            else
                echo $__gcca_theme_repo/delta/themes
            end
        case fish-themes
            if set -q __gcca_theme_dir_fish
                echo $__gcca_theme_dir_fish
            else
                echo $HOME/.config/fish/themes
            end
        case emacs
            if set -q __gcca_theme_file_emacs
                echo $__gcca_theme_file_emacs
            else
                echo $HOME/.emacs.d/custom.el
            end
        case nvim
            if set -q __gcca_theme_file_nvim
                echo $__gcca_theme_file_nvim
            else
                echo $HOME/.config/nvim/init.lua
            end
    end
end

function _gcca-theme-lines
    command cat -- $argv[1]; or begin
        _gcca-theme-err "cannot read $argv[1]"
        return 1
    end
end

function _gcca-theme-write-lines
    set -l file $argv[1]
    set -e argv[1]
    if not printf '%s\n' $argv >$file
        _gcca-theme-err "failed to write $file"
        return 1
    end
    echo $file
end

function _gcca-theme-quote
    set -l value (string join ' ' -- $argv)
    set -l escaped (string replace -a "'" "'\\''" -- $value)
    echo "'$escaped'"
end

function _gcca-theme-paint
    set -l label $argv[1]
    set -l color $argv[2]
    set -l value $argv[3]
    set -l value_color $argv[4]
    if isatty stdout
        printf '%s%s%s%s%s\n' \
            (set_color $color) "$label" \
            (set_color $value_color) "$value" \
            (set_color --reset)
    else
        echo "$label$value"
    end
end

function _gcca-theme-show-row
    string split \t -- $argv[1] | read -fL id fish_theme ghostty_id bat_theme eza_theme delta_theme emacs_theme nvim_theme
    if isatty stdout
        printf '%s%s%s\n' (set_color --bold cyan) $id (set_color --reset)
    else
        echo $id
    end
    _gcca-theme-paint "  fish     " blue $fish_theme normal
    set -l ghostty_value (_gcca-theme-ghostty-entry $ghostty_id)
    set -l ghostty_status $status
    _gcca-theme-paint "  ghostty  " magenta $ghostty_id normal
    if test $ghostty_status -eq 0
        _gcca-theme-paint "  theme    " cyan $ghostty_value cyan
    end
    _gcca-theme-paint "  bat      " yellow $bat_theme normal
    _gcca-theme-paint "  eza      " green $eza_theme normal
    _gcca-theme-paint "  delta    " brcyan $delta_theme normal
    _gcca-theme-paint "  emacs    " white $emacs_theme normal
    _gcca-theme-paint "  nvim     " brgreen $nvim_theme normal
end

function _gcca-theme-require-file
    set -l file $argv[1]
    if not test -f $file
        _gcca-theme-err "missing file $file"
        return 1
    end
    if not test -w $file
        _gcca-theme-err "not writable $file"
        return 1
    end
end

# Render to stdout during validation. Only the apply phase writes to disk.
function _gcca-theme-render-line -a file pattern label replacement
    _gcca-theme-require-file $file; or return 1
    set -l lines (_gcca-theme-lines $file); or return 1
    set -l hits (string match -r -- $pattern $lines)
    if test (count $hits) -ne 1
        _gcca-theme-err "$label matched "(count $hits)" lines in $file (want 1)"
        return 1
    end
    for line in $lines
        if string match -qr -- $pattern "$line"
            string replace -- "$hits[1]" "$replacement" "$line"
        else
            printf '%s\n' "$line"
        end
    end
end

# Also called directly by the theme installers.
function _gcca-theme-link-fish -a theme
    set -l dir (_gcca-theme-file fish-themes)
    set -l own $__gcca_theme_repo/fish/themes/$theme.theme
    _gcca-theme-check-fish $theme; or return 1
    if test -f "$own"; and not test -f "$dir/$theme.theme"
        if not mkdir -p "$dir"; or not ln -s "$own" "$dir/$theme.theme"
            _gcca-theme-err "failed to link $dir/$theme.theme"
            return 1
        end
    end
end

function _gcca-theme-check-fish -a theme
    # Fish ships its default theme even without a user theme file.
    test "$theme" = default; and return 0
    set -l dir (_gcca-theme-file fish-themes)
    set -l theme_file "$dir/$theme.theme"
    set -l own $__gcca_theme_repo/fish/themes/$theme.theme
    if not test -f "$own"
        if not test -f "$theme_file"
            _gcca-theme-err "missing fish theme $theme_file"
            return 1
        end
    else if test -e "$theme_file"; or test -L "$theme_file"
        if not test -f "$theme_file"; or not command cmp -s -- "$own" "$theme_file"
            _gcca-theme-err "conflicting fish theme $theme_file"
            return 1
        end
    else
        while not test -e "$dir"
            if test -L "$dir"
                _gcca-theme-err "broken symlink $dir"
                return 1
            end
            set dir (dirname "$dir")
        end
        if not test -d "$dir"; or not test -w "$dir"
            _gcca-theme-err "cannot create $theme_file under $dir"
            return 1
        end
    end
    return 0
end

function _gcca-theme-ghostty-entry
    set -l id $argv[1]
    set -l toml (_gcca-theme-file ghostty-toml)
    if not test -f $toml
        return 1
    end
    set -l found
    set -l lines (_gcca-theme-lines $toml); or return 2
    for line in $lines
        set -l match (string match -r -- '^([A-Za-z0-9_-]+) = "(.*)"$' $line)
        if test (count $match) -ge 3; and test "$match[2]" = "$id"
            set found $found $match[3]
        end
    end
    if test (count $found) -gt 1
        _gcca-theme-err "ghostty id $id matched "(count $found)" keys in $toml"
        return 2
    end
    if test (count $found) -eq 1
        # Ghostty accepts absolute paths for themes outside its search directories.
        if string match -q './*' -- "$found[1]"
            set -l file "$__gcca_theme_repo/"(string sub -s 3 -- "$found[1]")
            if not test -f "$file"; or not test -r "$file"
                _gcca-theme-err "cannot read Ghostty theme $file"
                return 2
            end
            echo "$file"
            return 0
        end
        echo $found[1]
        return 0
    end
    return 1
end

function _gcca-theme-eza-path
    set -l yml $argv[1]
    set -l own $__gcca_theme_repo/eza/themes/$yml
    if test -f $own
        echo $own
    else
        echo (_gcca-theme-file eza-dir)/$yml
    end
end

function _gcca-theme-check-eza
    set -l yml $argv[1]
    set -l link (_gcca-theme-file eza-link)
    set -l dest (_gcca-theme-eza-path $yml)
    if not test -L $link
        _gcca-theme-err "eza theme is not a symlink: $link"
        return 1
    end
    if not test -w (dirname $link)
        _gcca-theme-err "not writable "(dirname $link)
        return 1
    end
    if not test -f $dest
        _gcca-theme-err "missing eza theme $dest"
        return 1
    end
end

function _gcca-theme-check-delta
    set -l name $argv[1]
    set -l link (_gcca-theme-file delta-link)
    set -l dest (_gcca-theme-file delta-dir)/$name
    if not test -f $dest
        _gcca-theme-err "missing delta theme $dest"
        return 1
    end
    if test -e $link; and not test -L $link
        _gcca-theme-err "delta theme is not a symlink: $link"
        return 1
    end
    if not test -d (dirname $link); or not test -w (dirname $link)
        _gcca-theme-err "not writable "(dirname $link)
        return 1
    end
    set -l want (string replace -r -- "^$HOME/" '~/' $link)
    set -l includes (git config --global --get-all include.path 2>/dev/null)
    if not contains -- $want $includes; and not contains -- $link $includes
        _gcca-theme-err "~/.gitconfig does not include $want (add it under [include])"
        return 1
    end
end

function _gcca-theme-render-fish -a fish_theme bat_theme preset
    set -l file (_gcca-theme-file fish)
    _gcca-theme-require-file $file; or return 1
    set -l lines (_gcca-theme-lines $file); or return 1
    set -l start
    set -l finish
    set -l bat_i
    set -l i 0
    for line in $lines
        set i (math $i + 1)
        if string match -qr -- '^\s*#: \{\{\{ Theme$' $line
            set -a start $i
        else if string match -qr -- '^\s*#: \}\}\} Theme$' $line
            set -a finish $i
        else if string match -qr -- '^\s*set -x BAT_THEME ' $line
            set -a bat_i $i
        end
    end
    if test (count $start) -ne 1; or test (count $finish) -ne 1; or test $start -ge $finish
        _gcca-theme-err "expected one ordered pair of Theme markers in $file"
        return 1
    end
    if test (count $bat_i) -ne 1; or test $bat_i -gt $start -a $bat_i -lt $finish
        _gcca-theme-err "expected one BAT_THEME assignment outside the Theme block in $file"
        return 1
    end
    set -l indent (string match -r -- '^\s*' $lines[$start])
    set -l quoted (_gcca-theme-quote $fish_theme)
    set -l new_region
    set new_region[1] (string join '' -- $indent '#: {{{ Theme')
    set new_region[2] (string join '' -- $indent 'set -l theme ' $quoted)
    set new_region[3] (string join '' -- $indent 'if not set -q __gcca_fish_theme; or test "$__gcca_fish_theme" != "$theme"')
    set new_region[4] (string join '' -- $indent '    if fish_config theme choose $theme')
    set new_region[5] (string join '' -- $indent '        set -g __gcca_fish_theme $theme')
    set new_region[6] (string join '' -- $indent '    end')
    set new_region[7] (string join '' -- $indent 'end')
    set new_region[8] (string join '' -- $indent 'set -g __gcca_theme_repo (dirname (dirname (readlink -f (status filename))))')
    set new_region[9] (string join '' -- $indent 'source "$__gcca_theme_repo/fish/contrast.fish"')
    set new_region[10] (string join '' -- $indent '_gcca-contrast ' $preset)
    set new_region[11] (string join '' -- $indent '#: }}} Theme')
    set -l bat_indent (string match -r -- '^\s*' $lines[$bat_i])
    set -l bat_line (string join '' -- $bat_indent 'set -x BAT_THEME ' (_gcca-theme-quote $bat_theme))
    set lines[$bat_i] $bat_line
    set -e lines[$start..$finish]
    if test $start -gt 1
        printf '%s\n' $lines[1..(math $start - 1)]
    end
    printf '%s\n' $new_region $lines[$start..-1]
end

function _gcca-theme-render-emacs -a symbol
    # Built-in themes may live in Emacs's data directory.
    set -l found $HOME/.emacs.d/straight/build/*/$symbol-theme.el
    if not string match -qr '^modus-(operandi|vivendi)(-tinted|-deuteranopia|-tritanopia)?$' -- $symbol
        and not test -f "$__gcca_theme_repo/emacs/themes/$symbol-theme.el"
        and test (count $found) -eq 0
        _gcca-theme-err "warning: emacs theme $symbol not found in <repo>/emacs/themes or straight/build"
    end
    _gcca-theme-render-line (_gcca-theme-file emacs) \
        '^\s*\K\'\(custom-enabled-themes \'\([^)]+\)\)' 'emacs theme' "'(custom-enabled-themes '($symbol))"
end

function _gcca-theme-load-emacs
    set -l symbol $argv[1]
    if test "$symbol" = -
        return 0
    end
    if not command -q emacsclient
        return 0
    end
    if not emacsclient -e nil >/dev/null 2>&1
        return 0
    end
    if not emacsclient -e "(progn (mapc #'disable-theme custom-enabled-themes) (load-theme '$symbol t))" >/dev/null
        _gcca-theme-err "emacsclient load-theme failed after writing "(_gcca-theme-file emacs)
        return 1
    end
end

function _gcca-theme-render-nvim -a scheme
    if not test -f $__gcca_theme_repo/nvim/themes/colors/$scheme.lua; and not test -f $__gcca_theme_repo/nvim/themes/colors/$scheme.vim; and test -z "$(_gcca-theme-nvim-pack $scheme)"
        _gcca-theme-err "warning: nvim colorscheme $scheme not installed yet (start nvim once to install packs)"
    end
    _gcca-theme-render-line (_gcca-theme-file nvim) \
        '^vim\.cmd\.colorscheme\(.*?\)' 'nvim colorscheme' "vim.cmd.colorscheme(\"$scheme\")"
end

# Print the vim.pack plugin dir name that ships colors/<scheme>.{lua,vim}.
function _gcca-theme-nvim-pack
    set -l data $HOME/.local/share
    if set -q XDG_DATA_HOME
        set data $XDG_DATA_HOME
    end
    set -l found $data/nvim/site/pack/*/opt/*/colors/$argv[1].{lua,vim}
    if test (count $found) -gt 0
        basename (dirname (dirname $found[1]))
    end
end

function _gcca-theme-load-nvim
    set -l scheme $argv[1]
    if test "$scheme" = -
        return 0
    end
    if not command -q nvim
        return 0
    end
    set -l tmp /tmp
    if set -q TMPDIR
        set tmp (string trim -r -c / -- $TMPDIR)
    end
    # packadd first: instances started before the pack was installed lack it in rtp.
    set -l cmds "'colorscheme $scheme'"
    if test -f $__gcca_theme_repo/nvim/themes/colors/$scheme.lua; or test -f $__gcca_theme_repo/nvim/themes/colors/$scheme.vim
        set -l dir (string replace -a "'" "''" -- "$__gcca_theme_repo/nvim/themes")
        set cmds "'set runtimepath^=' . fnameescape('$dir'), $cmds"
    end
    set -l pack (_gcca-theme-nvim-pack $scheme)
    if test -n "$pack"
        set cmds "'silent! packadd $pack', $cmds"
    end
    set -l failed 0
    for sock in $tmp/nvim.$USER/*/nvim.*.0
        if not nvim --server $sock --remote-expr "execute([$cmds])" >/dev/null 2>&1
            _gcca-theme-err "nvim at $sock did not apply $scheme"
            set failed 1
        end
    end
    return $failed
end

function _gcca-theme-write-link -a dest link
    if not ln -sfn "$dest" "$link"
        _gcca-theme-err "failed to link $link to $dest"
        return 1
    end
    echo $link
end

function _gcca-theme-choose
    set -l id $argv[1]
    set -l row (_gcca-theme-row $id)
    if test -z "$row"
        _gcca-theme-err "unknown preset $id"
        _gcca-theme-ids >&2
        return 1
    end
    string split \t -- $row | read -fL id fish_theme ghostty_id bat_theme eza_theme delta_theme emacs_theme nvim_theme

    # Validate targets before changing the active preset.
    if not type -q fish_config
        _gcca-theme-err "fish_config is required"
        return 1
    end
    _gcca-theme-check-fish $fish_theme; or return 1
    set -l fish_lines (_gcca-theme-render-fish $fish_theme $bat_theme $id); or return 1

    set -l ghostty_file (_gcca-theme-file ghostty)
    set -l toml (_gcca-theme-file ghostty-toml)
    set -l toml_lines
    set -l ghostty_theme (_gcca-theme-ghostty-entry $ghostty_id)
    switch $status
        case 0
            set toml_lines (_gcca-theme-render-line $toml '^active = .*$' 'ghostty active' "active = \"$ghostty_id\""); or return 1
        case 1
            set ghostty_theme $ghostty_id
            _gcca-theme-err "warning: '$ghostty_id' missing from $toml; using literal theme and leaving active unchanged"
        case '*'
            return 1
    end
    set -l ghostty_lines (_gcca-theme-render-line $ghostty_file '^theme = .*$' 'ghostty theme' "theme = $ghostty_theme"); or return 1

    set -l palette (string match -r "^$id .*" <"$__gcca_theme_repo/theme-colors.txt")
    test (count $palette) = 1; or return 1
    string split ' ' -- $palette | read -fL preset emacs nvim bg fg muted selection current other number added removed
    # Replace only the settings owned by this function.
    set -l start (contains -i -- '# gcca-theme highlights' $ghostty_lines)
    set -l finish (contains -i -- '# end gcca-theme highlights' $ghostty_lines)
    if test -n "$start"; or test -n "$finish"
        if test -z "$start"; or test -z "$finish"; or test $finish -le $start
            _gcca-theme-err "invalid Ghostty highlight block"
            return 1
        end
        set -e ghostty_lines[$start..$finish]
    end
    set -a ghostty_lines '# gcca-theme highlights'
    if contains -- $id solarized-light solarized-dark-patched
        set -a ghostty_lines "foreground = #$fg"
    end
    for key in selection search search-selected
        set -l fill $selection
        test $key = search; and set fill $other
        test $key = search-selected; and set fill $current
        set -a ghostty_lines "$key-foreground = #$bg" "$key-background = #$fill"
    end

    set -a ghostty_lines '# end gcca-theme highlights'
    # Materialize the shared templates before validating their link targets.
    if contains -- $id $__gcca_generated_presets
        command python3 "$__gcca_theme_repo/theme-templates/render.py"; or return 1
    end
    _gcca-theme-check-eza $eza_theme; or return 1
    _gcca-theme-check-delta $delta_theme; or return 1
    set -l emacs_lines
    set -l nvim_lines
    if test "$emacs_theme" != -
        set emacs_lines (_gcca-theme-render-emacs $emacs_theme); or return 1
    end
    if test "$nvim_theme" != -
        set nvim_lines (_gcca-theme-render-nvim $nvim_theme); or return 1
    end

    if test -f "$__gcca_theme_repo/bat/themes/$bat_theme.tmTheme"
        if not command -q bat
            _gcca-theme-err "bat is required for $bat_theme"
            return 1
        end
        set -l fallback_notice "No syntaxes were found in '*', using the default set."
        # Listing can build the cache too, with its progress sent to stderr.
        if test "$__gcca_theme_repo/bat/themes/$bat_theme.tmTheme" -nt (bat --cache-dir)/themes.bin; or not contains -- "$bat_theme" (bat --list-themes 2>| string match -v "$fallback_notice" >&2)
            bat cache --build | string match -v "$fallback_notice"
            test $pipestatus[1] -eq 0; or return 1
            contains -- "$bat_theme" (bat --list-themes 2>| string match -v "$fallback_notice" >&2); or begin
                _gcca-theme-err "bat cannot find $bat_theme after rebuilding its cache"
                return 1
            end
        end
    end

    # Stop at the first failed write. Completed changes stay in place.
    _gcca-theme-link-fish $fish_theme; or return 1
    _gcca-theme-write-lines (_gcca-theme-file fish) $fish_lines; or return 1
    _gcca-theme-write-lines $ghostty_file $ghostty_lines; or return 1
    if set -q toml_lines[1]
        _gcca-theme-write-lines $toml $toml_lines; or return 1
    end
    _gcca-theme-write-link (_gcca-theme-eza-path $eza_theme) (_gcca-theme-file eza-link); or return 1
    _gcca-theme-write-link (_gcca-theme-file delta-dir)/$delta_theme (_gcca-theme-file delta-link); or return 1
    if set -q emacs_lines[1]
        _gcca-theme-write-lines (_gcca-theme-file emacs) $emacs_lines; or return 1
    end
    if set -q nvim_lines[1]
        _gcca-theme-write-lines (_gcca-theme-file nvim) $nvim_lines; or return 1
    end

    # Live sessions are independent. Attempt every reload even if one fails.
    set -l failed 0
    if fish_config theme choose $fish_theme
        set -g __gcca_fish_theme $fish_theme
    else
        _gcca-theme-err "fish_config could not apply $fish_theme after writing configuration"
        set failed 1
    end
    _gcca-contrast $id; or set failed 1
    set -gx BAT_THEME $bat_theme
    _gcca-theme-load-emacs $emacs_theme; or set failed 1
    _gcca-theme-load-nvim $nvim_theme; or set failed 1
    return $failed
end

function gcca-theme -d "Apply a named theme preset to fish, bat, Ghostty, eza, delta, Emacs, and Neovim"
    set -l cmd $argv[1]
    switch $cmd
        case list
            if test (count $argv) -ne 1
                _gcca-theme-usage
                return 1
            end
            _gcca-theme-ids
        case show
            if test (count $argv) -eq 1
                set -l first 1
                for row in $__gcca_theme_rows
                    if test $first -eq 0
                        echo
                    end
                    set first 0
                    _gcca-theme-show-row $row
                end
            else if test (count $argv) -eq 2
                set -l row (_gcca-theme-row $argv[2])
                if test -z "$row"
                    _gcca-theme-err "unknown preset $argv[2]"
                    _gcca-theme-ids >&2
                    return 1
                end
                _gcca-theme-show-row $row
            else
                _gcca-theme-usage
                return 1
            end
        case choose
            if test (count $argv) -ne 2
                _gcca-theme-err "choose needs one preset id"
                _gcca-theme-ids >&2
                return 1
            end
            _gcca-theme-choose $argv[2]
        case '*'
            _gcca-theme-usage
            return 1
    end
end

source "$__gcca_theme_repo/fish/contrast.fish"

complete -c gcca-theme -f -n __fish_use_subcommand -a 'list show choose'
complete -c gcca-theme -f -n '__fish_seen_subcommand_from show choose' -a '(_gcca-theme-ids)'
