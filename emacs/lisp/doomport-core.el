;;; doomport-core.el --- Defaults Doom's core set -*- lexical-binding: t; -*-

;;; Commentary:

;; Behaviour Doom Emacs gave without configuration, brought back on
;; purpose.  doomport-* modules each port one Doom module, with what
;; Emacs has built in.

;;; Code:

(require 'core-packages)

(declare-function server-running-p "server")
(defvar savehist-additional-variables)
(defvar uniquify-buffer-name-style)
(defvar compilation-always-kill)
(defvar compilation-ask-about-save)
(defvar compilation-scroll-output)

;;;; Server

(defun my/server-start ()
 "Start the Emacs server for emacsclient, unless one is running."
 (require 'server)
 (unless (or (daemonp) (server-running-p))
  (server-start)))

(run-with-idle-timer 1 nil #'my/server-start)

;;;; Prompts and bell

(setq use-short-answers t)
(setq ring-bell-function #'ignore)
(setq visible-bell nil)
(advice-add 'display-startup-echo-area-message :override #'ignore)

;;;; Auto-save and lock files

;; Auto-save files go to the state directory, not next to the files.
(defvar my/state-directory)
(let ((dir (expand-file-name "auto-save/" my/state-directory)))
 (make-directory dir t)
 (setq auto-save-file-name-transforms `((".*" ,dir t)))
 (setq auto-save-list-file-prefix (expand-file-name ".saves-" dir)))
(setq create-lockfiles nil)

;;;; History and places

(setq savehist-additional-variables
 '(kill-ring register-alist mark-ring global-mark-ring search-ring regexp-search-ring))

;;;; Editing

(setq-default require-final-newline t)
(setq-default fill-column 80)
(setq sentence-end-double-space nil)
(setq kill-do-not-save-duplicates t)
(setq save-interprogram-paste-before-kill t)
(setq mouse-yank-at-point t)

;;;; Modes started after startup

(defun my/doomport-start-modes ()
 "Start history, places, selection and long-line modes, once."
 (unless (bound-and-true-p savehist-mode)
  (savehist-mode 1)
  (save-place-mode 1)
  (delete-selection-mode 1)
  (global-so-long-mode 1)))

;; At the first idle moment or the first command, whichever comes first.
(run-with-idle-timer 0.5 nil #'my/doomport-start-modes)
(my/call-once-on 'pre-command-hook #'my/doomport-start-modes)

;;;; Buffers

(setq uniquify-buffer-name-style 'forward)

;;;; Compilation

(setq compilation-always-kill t)
(setq compilation-ask-about-save nil)
(setq compilation-scroll-output 'first-error)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

;;;; Display

(setq-default cursor-in-non-selected-windows nil)
(setq highlight-nonselected-windows nil)
(setq x-stretch-cursor nil)
(setq fast-but-imprecise-scrolling t)
(setq redisplay-skip-fontification-on-input t)
(setq-default bidi-display-reordering 'left-to-right)
(setq-default bidi-paragraph-direction 'left-to-right)
(setq bidi-inhibit-bpa t)

;;;; Garbage collection

;; Collect garbage when Emacs has been idle a while, so it rarely
;; happens while typing.
(run-with-idle-timer 10 t #'garbage-collect)

(provide 'doomport-core)
;;; doomport-core.el ends here
