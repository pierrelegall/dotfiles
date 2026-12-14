;;; pkg-ghostel.el --- Terminal emulator -*- lexical-binding: t; -*-

;;; Commentary:

;; Ghostel terminals running fish, named after their title.  Most
;; window and buffer keys, and the C-t leader, stay with Emacs.  C-S-h
;; and C-S-d delete the previous and next word in the shell, as they do
;; in buffers.

;;; Code:

(require 'core-packages)
(require 'core-keys)
(require 'core-dashboard)

(declare-function ghostel-send-key "ghostel")
(defvar ghostel--command-running)
(defvar magit-mode-map)

(defun my/ghostel-buffer-name (title)
 "Return the buffer name for a terminal titled TITLE."
 (when title
  (format "Term: %s" title)))

(defun my/ghostel-backspace-word ()
 "Delete the previous word on the shell command line."
 (interactive)
 (ghostel-send-key "backspace" "meta"))

(defun my/ghostel-delete-forward-word ()
 "Delete the next word on the shell command line."
 (interactive)
 (ghostel-send-key "d" "meta"))

(defun my/ghostel-kill-idle-buffers ()
 "Kill Ghostel buffers whose shells are not running a command."
 (interactive)
 (let (buffers)
  (dolist (buffer (buffer-list))
   (with-current-buffer buffer
    (when (and (derived-mode-p 'ghostel-mode)
           (not ghostel--command-running))
     (push buffer buffers))))
  (mapc #'kill-buffer buffers)
  (message "Killed %d idle Ghostel buffer%s"
   (length buffers)
   (if (= (length buffers) 1) "" "s"))))

(use-package ghostel
 :ensure t
 :init
 (setq ghostel-shell "/usr/bin/fish")
 (setq ghostel-detect-password-prompts nil)
 (setq ghostel-buffer-name-function #'my/ghostel-buffer-name)
 ;; Keys that reach Emacs instead of the shell: ghostel's defaults,
 ;; plus the leader.  Set before ghostel loads: it builds its terminal
 ;; keymap from this list.
 (setq ghostel-keymap-exceptions
  '("C-c" "C-x" "C-u" "C-h" "M-x" "M-:" "C-\\" "C-t"))
 :bind
 (:map my/leader-map
  ("o t" . ghostel-new)
  ("o T" . ghostel-project-new)
  ("y" . ghostel-list-buffers)
  ("C-y" . ghostel-list-buffers)
  :map my/dashboard-mode-map
  ("t" . ghostel-new)
  :map ghostel-mode-map
  ("C-." . ghostel-copy-mode)
  :map ghostel-readonly-fast-exit-mode-map
  ("q" . nil)
  ("C-g" . nil)
  :map ghostel-semi-char-mode-map
  ("C-j" . woman)
  ("C-o" . nil)
  ("C-v" . nil)
  ("C-q" . nil)
  ("C-S-h" . my/ghostel-backspace-word)
  ("C-S-d" . my/ghostel-delete-forward-word)))

;; A terminal from Magit, in the repository.
(with-eval-after-load 'magit
 (bind-keys :map magit-mode-map
  ("t" . ghostel-new)))

(provide 'pkg-ghostel)
;;; pkg-ghostel.el ends here
