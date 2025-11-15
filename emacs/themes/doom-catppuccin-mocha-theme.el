;;; doom-catppuccin-mocha-theme.el --- Catppuccin Mocha for doom-themes -*- lexical-binding: t; no-byte-compile: t; -*-
;;
;; Source: https://github.com/catppuccin/catppuccin (Mocha palette)
;;
;;; Code:

(require 'doom-themes)

(def-doom-theme doom-catppuccin-mocha
  "A dark theme using the Catppuccin Mocha palette."

  ;; name        default   256       16
  ((bg         '("#1e1e2e" nil       nil            )) ; base
   (bg-alt     '("#181825" nil       nil            )) ; mantle
   (base0      '("#11111b" "black"   "black"        )) ; crust
   (base1      '("#313244" "#303030" "brightblack"  )) ; surface0
   (base2      '("#45475a" "#444444" "brightblack"  )) ; surface1
   (base3      '("#585b70" "#585858" "brightblack"  )) ; surface2
   (base4      '("#6c7086" "#6c6c6c" "brightblack"  )) ; overlay0
   (base5      '("#7f849c" "#808080" "brightblack"  )) ; overlay1
   (base6      '("#9399b2" "#949494" "brightblack"  )) ; overlay2
   (base7      '("#a6adc8" "#a8a8a8" "brightblack"  )) ; subtext0
   (base8      '("#bac2de" "#bcbcbc" "white"        )) ; subtext1
   (fg         '("#cdd6f4" "#d7d7ff" "white"        )) ; text
   (fg-alt     '("#bac2de" "#bcbcbc" "brightwhite"  )) ; subtext1

   (grey       base4)
   (red        '("#f38ba8" "#ff87af" "red"          ))
   (orange     '("#fab387" "#ffaf87" "brightred"    )) ; peach
   (green      '("#a6e3a1" "#afd7af" "green"        ))
   (teal       '("#94e2d5" "#87d7d7" "brightgreen"  ))
   (yellow     '("#f9e2af" "#ffd7af" "yellow"       ))
   (blue       '("#89b4fa" "#87afff" "brightblue"   ))
   (dark-blue  '("#74c7ec" "#87d7ff" "blue"         )) ; sapphire
   (magenta    '("#cba6f7" "#d7afff" "magenta"      )) ; mauve
   (violet     '("#b4befe" "#afafff" "brightmagenta")) ; lavender
   (cyan       '("#89dceb" "#87d7ff" "brightcyan"   )) ; sky
   (dark-cyan  '("#74c7ec" "#5fafd7" "cyan"         )) ; sapphire
   (pink       '("#f5c2e7" "#ffafd7" "magenta"      ))
   (maroon     '("#eba0ac" "#d7afaf" "red"          ))
   (rosewater  '("#f5e0dc" "#ffd7d7" "white"        ))

   ;; face categories -- required for all themes
   (highlight      magenta)
   (vertical-bar   base1)
   (selection      base2)
   (builtin        red)
   (comments       base4)
   (doc-comments   base5)
   (constants      orange)
   (functions      blue)
   (keywords       magenta)
   (methods        blue)
   (operators      cyan)
   (type           yellow)
   (strings        green)
   (variables      fg)
   (numbers        orange)
   (region         base2)
   (error          red)
   (warning        yellow)
   (success        green)
   (vc-modified    orange)
   (vc-added       green)
   (vc-deleted     red)

   ;; custom categories
   (hidden     `(,(car bg) "black" "black"))
   (-modeline-pad
    (when doom-themes-padded-modeline
      (if (integerp doom-themes-padded-modeline) doom-themes-padded-modeline 4)))

   (modeline-fg            fg)
   (modeline-fg-alt        base5)
   (modeline-bg            bg-alt)
   (modeline-bg-inactive   base0))

  ;; --- Extra Faces ------------------------
  (((line-number-current-line &override) :foreground violet)
   ((line-number &override) :foreground base3)

   (font-lock-comment-face :foreground comments :slant 'italic)
   (font-lock-doc-face :inherit 'font-lock-comment-face :foreground doc-comments)

   (cursor :background rosewater)

   (mode-line
    :background modeline-bg :foreground modeline-fg
    :box (if -modeline-pad `(:line-width ,-modeline-pad :color ,modeline-bg)))
   (mode-line-inactive
    :background modeline-bg-inactive :foreground modeline-fg-alt
    :box (if -modeline-pad `(:line-width ,-modeline-pad :color ,modeline-bg-inactive)))
   (mode-line-emphasis :foreground highlight)
   (mode-line-buffer-id :foreground highlight :weight 'bold)))

;;; doom-catppuccin-mocha-theme.el ends here
