# Shared with the editors. Apply after fish_config has loaded the base theme.
function _gcca-contrast -a preset
    set -l palette (string match -r "^$preset .*" <"$__gcca_theme_repo/theme-colors.txt")
    test (count $palette) = 1; or return 1
    string split ' ' -- $palette | read -fL id emacs nvim bg fg muted selection current other number added removed error_color
    set -q error_color[1]; or set error_color $removed

    if test "$preset" = rose-pine-dawn; or string match -q "gcca-*" -- $emacs $nvim; or test "$preset" = gruvbox-light
        set -g fish_color_operator $other
        set -g fish_color_escape $other
        set -g fish_color_redirection $selection --bold
        set -g fish_color_end $selection
        set -g fish_color_status $error_color
        set -g fish_color_cwd_root $error_color
        set -g fish_color_host_remote $current
    end
    set -g fish_color_normal $fg
    set -g fish_color_command $selection
    set -g fish_color_keyword $other
    set -g fish_color_option $other
    set -g fish_color_param $fg
    if test "$preset" = afterimage
        set -g fish_color_quote $added
    else
        set -g fish_color_quote $current
    end
    set -g fish_color_cwd $added
    set -g fish_color_error $error_color
    set -g fish_color_comment $muted
    set -g fish_color_autosuggestion $muted
    set -g fish_color_selection $bg --background=$selection
    set -g fish_color_search_match $bg --background=$current
    set -g fish_color_match $bg --background=$other
    set -g fish_pager_color_description $muted
    set -g fish_pager_color_progress $bg --background=$other
    set -g fish_pager_color_selected_background --background=$selection
    for field in completion description prefix
        set -g fish_pager_color_selected_$field $bg
    end
    set -g __gcca_fzf "--color=fg:#$fg,bg:#$bg,hl:#$current,fg+:#$bg,bg+:#$selection,hl+:#$bg:bold:underline,pointer:#$current,prompt:#$other,border:#$muted"
    if set -q FZF_DEFAULT_OPTS
        set -gx FZF_DEFAULT_OPTS (string replace -r ' --color=fg:#[^ ]+$' '' -- "$FZF_DEFAULT_OPTS")" $__gcca_fzf"
    end
    return 0
end
