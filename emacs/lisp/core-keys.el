;;; core-keys.el --- Leader map and global bindings -*- lexical-binding: t; -*-

;;; Commentary:

;; Bindings to built-in commands and to `core-commands'.  Bindings to
;; package commands live in that package's module.  Everything goes
;; through `bind-keys' so it shows in `describe-personal-keybindings'
;; and the tests can check that every bound command exists.

;;; Code:

(require 'bind-key)
(require 'core-commands)

;; A prefix command (not only a variable) so `bind-keys' can bind it.
(define-prefix-command 'my/leader-map)
(defvar my/leader-map)
(declare-function my/leader-map "core-keys")

(bind-keys
 ("C-t" . my/leader-map)
 ;; Editing
 ("C-h" . my/backspace)
 ("C-S-h" . my/backspace-word)
 ("C-<backspace>" . my/delete-backward-word)
 ("C-S-d" . my/delete-forward-word)
 ("C-S-i" . dabbrev-completion)
 ("C-{" . my/move-line-up)
 ("C-è" . my/move-line-down)
 ("C-;" . comment-line)
 ("C-x i" . indent-for-tab-command)
 ("C-S-l" . visual-line-mode)
 ;; Kill and copy are swapped
 ("C-w" . kill-ring-save)
 ("M-w" . kill-region)
 ("C-S-w" . kill-region)
 ;; Motion
 ("C-v" . my/scroll-up-lines)
 ("C-S-v" . my/scroll-down-lines)
 ("C-S-f" . forward-word)
 ("C-S-b" . backward-word)
 ("C-<" . beginning-of-buffer)
 ("C->" . end-of-buffer)
 ("C-j" . xref-find-definitions)
 ;; Buffers and windows
 ("C-o" . other-window)
 ("C-S-o" . my/other-window-backward)
 ("C-x O" . my/switch-to-minibuffer)
 ("C-q" . my/kill-this-buffer)
 ("C-x C-k" . my/kill-this-buffer)
 ;; Commands
 ("C-x u" . universal-argument)
 ("C-!" . shell-command)
 ;; Font size
 ("C-ç" . text-scale-decrease)
 ("C-œ" . text-scale-increase)
 ("C--" . my/font-size-decrease)
 ("C-+" . my/font-size-increase)
 ("C-=" . my/font-size-reset)
 ("C-0" . my/font-size-reset))

(keymap-global-unset "<mouse-2>")

(bind-keys :map my/leader-map
 ;; Notes
 ("a a" . my/open-notes-actions)
 ("a i" . my/open-notes-ideas)
 ("a n" . my/open-notes-notes)
 ("a p" . my/open-notes-project-actions)
 ;; Commands
 ("SPC" . execute-extended-command)
 ("C-SPC" . execute-extended-command)
 ("!" . shell-command)
 ("M" . compose-mail)
 ("h" . help-command)
 ;; Editing
 ("TAB" . my/insert-tab)
 ("I" . indent-region)
 ("w" . my/copy-file-context-reference)
 ;; Buffers
 ("t" . switch-to-buffer)
 ("C-t" . switch-to-buffer)
 ("b" . switch-to-buffer)
 ("B" . switch-to-buffer-other-window)
 ("C-k" . my/kill-this-buffer)
 ("d" . my/dired-here)
 ;; Windows
 ("q" . delete-window)
 ("1" . delete-other-windows)
 ("2" . split-window-below)
 ("3" . split-window-right)
 ;; Text size
 ("=" . text-scale-adjust)
 ("0" . text-scale-adjust)
 ("-" . text-scale-decrease)
 ("+" . text-scale-increase))

;; Leader "h h" shows documentation at point.
(bind-keys :map help-map
 ("h" . eldoc))

(provide 'core-keys)
;;; core-keys.el ends here
