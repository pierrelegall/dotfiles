;;; core-ui.el --- Frames, fonts and cursor -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in display settings.  The theme and modeline are configured
;; by their own pkg-* modules.

;;; Code:

;; Set before their libraries load.
(defvar global-text-scale-adjust-resizes-frames)
(defvar display-line-numbers-type)

;;;; Frames

;; Frame size, font and bars are set in early-init.el, before the
;; first frame is drawn.
(setq frame-title-format "E.M.A.C.S")
;; No title bar while maximized.
(add-hook 'window-size-change-functions #'frame-hide-title-bar-when-maximized)
(setq global-text-scale-adjust-resizes-frames nil)

;;;; Windows

(setq window-divider-default-right-width 8)
(setq window-divider-default-bottom-width 8)
(window-divider-mode 1)
(setq scroll-bar-adjust-thumb-portion nil)
(pixel-scroll-precision-mode 1)

;;;; Line numbers

(setq display-line-numbers-type t)
(dolist (hook '(prog-mode-hook text-mode-hook conf-mode-hook))
 (add-hook hook #'display-line-numbers-mode))

;;;; Emoji

;; Colour emoji from Noto; insert them by name with C-x 8 e.  Fonts
;; need a graphical frame: a daemon starts without one.

(defun my/setup-emoji-font (&optional frame)
 "Use Noto Color Emoji for emoji, once FRAME is graphical."
 (when (display-graphic-p frame)
  (set-fontset-font t 'emoji (font-spec :family "Noto Color Emoji") nil 'prepend)
  (remove-hook 'after-make-frame-functions #'my/setup-emoji-font)))

(if (display-graphic-p)
 (my/setup-emoji-font)
 (add-hook 'after-make-frame-functions #'my/setup-emoji-font))

;;;; Cursor

(setq-default cursor-type 'box)
(setq blink-cursor-interval 0.1)
(setq blink-cursor-blinks 2)
(setq blink-cursor-delay 0.25)
(blink-cursor-mode 1)

(provide 'core-ui)
;;; core-ui.el ends here
