# vim: set fdm=marker ft=fish sw=4 ts=4 sts=4 et:
if status is-interactive
    #: {{{ gcca
    if test (uname) = Darwin
        #: {{{ Darwin
        eval (/opt/homebrew/bin/brew shellenv)

        bind ¬ clear-screen

        alias tailscale=/Applications/Tailscale.app/Contents/MacOS/Tailscale

        set -x NODE_OPTIONS "--localstorage-file=$HOME/.coc-localstorage.db"
        #: }}} Darwin
    else if test -x /home/linuxbrew/.linuxbrew/bin/brew
        eval (/home/linuxbrew/.linuxbrew/bin/brew shellenv)
    end

    #: {{{ Theme
    set -l theme 'default'
    if not set -q __gcca_fish_theme; or test "$__gcca_fish_theme" != "$theme"
        if fish_config theme choose $theme
            set -g __gcca_fish_theme $theme
        end
    end
    set -g __gcca_theme_repo (dirname (dirname (readlink -f (status filename))))
    source "$__gcca_theme_repo/fish/contrast.fish"
    _gcca-contrast selenized-light
    #: }}} Theme

    if command -q starship
        source (starship init fish --print-full-init | psub)
    end

    set -l setxs_path (dirname (status filename))/setxs.fish
    if test -f $setxs_path
        source $setxs_path
    end
    #: }}} gcca

    #: {{{ Env&Vars
    set -x LANG en_US.UTF-8
    set -x LC_ALL en_US.UTF-8
    set -x LC_CTYPE en_US.UTF-8
    set -x OPENCODE_EXPERIMENTAL_PLAN_MODE true
    set -gx VIRTUAL_ENV_DISABLE_PROMPT 1
    set -gx GROK_TERMINAL_THEME 1
    #: }}} Env&Vars

    #: {{{ Default Python venv
    set -l __default_venv "$HOME/Developer/e/13"
    if test -d "$__default_venv"; and test -f "$__default_venv/bin/activate.fish"
        if not set -q VIRTUAL_ENV; or test "$VIRTUAL_ENV" != "$__default_venv"
            source "$__default_venv/bin/activate.fish"
        end
    end
    #: }}} Default Python venv

    #: {{{ Eza
    if command -q eza
        alias ls='eza --color=always --color-scale=all --color-scale-mode=gradient --icons=always --group-directories-first'
        alias ll='eza --color=always --color-scale-mode=gradient --icons=always --group-directories-first -l --git -h'
        alias la='eza --color=always --color-scale-mode=gradient --icons=always --group-directories-first -a'
        alias lla='eza --color=always --color-scale-mode=gradient --icons=always --group-directories-first -a -l --git -h'
        set -x EZA_CONFIG_DIR ~/.config/eza
    end
    #: }}} Eza

    #: {{{ Bat
    if command -q bat
        set -x BAT_THEME 'GCCA-selenized-light'
        set -x BAT_STYLE 'numbers,changes,header'
        alias cat='bat'
    end
    #: }}} Bat

    #: {{{ fzf
    if command -q fzf
        set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git --exclude node_modules --exclude dist --exclude .cache'
        set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND

        set -gx FZF_DEFAULT_OPTS "--height 50% --reverse --border --margin=1,2 $__gcca_fzf"
        set -gx FZF_CTRL_T_OPTS '--preview "bat --color=always --line-range :20 {}" --preview-window right:50%'
        set -gx FZF_CTRL_R_OPTS '--preview "echo {}" --preview-window hidden'
        set -gx FZF_ALT_C_OPTS '--preview "eza --color=always --tree --level=2 {}"'

        set -gx FZF_TMUX 1
        set -gx FZF_TMUX_HEIGHT 50%

        fzf --fish | source
        bind ç fzf-cd-widget

        if test -f ~/.config/fzf/fzf-git/fzf-git.fish
            source ~/.config/fzf/fzf-git/fzf-git.fish
        end
    end
    #: }}} fzf
end
set -x BUN_INSTALL "$HOME/.bun"
set -x PATH $BUN_INSTALL/bin $PATH
eval (opam env --shell=fish --readonly 2> /dev/null)
