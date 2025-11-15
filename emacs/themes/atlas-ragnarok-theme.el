;;; -*- lexical-binding: t; -*-

(deftheme atlas-ragnarok "Atlas Kaisar's black, thunder blue, and peppermint palette.")

(custom-theme-set-faces
 'atlas-ragnarok
 '(default ((t (:foreground "#ffffff" :background "#000000"))))
 '(cursor ((t (:background "#3b82f6"))))
 '(region ((t (:background "#1e3a5f"))))
 '(highlight ((t (:background "#0b1220"))))
 '(mode-line ((t (:foreground "#93c5fd" :background "#101010"))))
 '(mode-line-inactive ((t (:foreground "#a0a0a0" :background "#0a0a0a"))))
 '(minibuffer-prompt ((t (:foreground "#60a5fa" :weight bold))))
 '(link ((t (:foreground "#60a5fa" :underline t))))
 '(font-lock-comment-face ((t (:foreground "#707070" :slant italic))))
 '(font-lock-keyword-face ((t (:foreground "#a0a0a0"))))
 '(font-lock-function-name-face ((t (:foreground "#3b82f6"))))
 '(font-lock-type-face ((t (:foreground "#60a5fa"))))
 '(font-lock-string-face ((t (:foreground "#99ffe4"))))
 '(font-lock-constant-face ((t (:foreground "#93c5fd"))))
 '(error ((t (:foreground "#ff8080" :weight bold))))
 '(warning ((t (:foreground "#60a5fa" :weight bold))))
 '(success ((t (:foreground "#99ffe4"))))
 '(diff-added ((t (:foreground "#99ffe4" :background "#062f2f"))))
 '(diff-removed ((t (:foreground "#ff8080" :background "#2f0606")))))

(provide-theme 'atlas-ragnarok)
