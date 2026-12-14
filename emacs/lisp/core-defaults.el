;;; core-defaults.el --- Built-in editing settings -*- lexical-binding: t; -*-

;;; Commentary:

;; Settings of built-in Emacs behaviour that belong to no package.

;;; Code:


;;;; Files written by Emacs

;; State goes to `my/state-directory' (see early-init.el), not into
;; the configuration directory.
(defvar my/state-directory)
(defvar savehist-file)
(defvar save-place-file)
(defvar recentf-save-file)
(defvar project-list-file)
(defvar tramp-persistency-file-name)
(defvar transient-history-file)
(defvar transient-levels-file)
(defvar transient-values-file)
(defvar bookmark-default-file)
(defvar url-configuration-directory)
(defvar multisession-directory)
(defvar nsm-settings-file)
(defvar eshell-directory-name)
(defvar ielm-history-file-name)

(let ((dir my/state-directory))
 (make-directory dir t)
 (setq savehist-file (expand-file-name "history" dir))
 (setq save-place-file (expand-file-name "places.eld" dir))
 (setq recentf-save-file (expand-file-name "recentf.eld" dir))
 (setq project-list-file (expand-file-name "projects.eld" dir))
 (setq tramp-persistency-file-name (expand-file-name "tramp" dir))
 (setq transient-history-file (expand-file-name "transient/history.el" dir))
 (setq transient-levels-file (expand-file-name "transient/levels.el" dir))
 (setq transient-values-file (expand-file-name "transient/values.el" dir))
 (setq bookmark-default-file (expand-file-name "bookmarks" dir))
 (setq url-configuration-directory (expand-file-name "url/" dir))
 (setq multisession-directory (expand-file-name "multisession/" dir))
 (setq nsm-settings-file (expand-file-name "network-security.data" dir))
 (setq eshell-directory-name (expand-file-name "eshell/" dir))
 (setq ielm-history-file-name (expand-file-name "ielm-history.eld" dir))
 ;; Keep Customize from writing into init.el.
 (setq custom-file (expand-file-name "custom.el" dir)))
(load custom-file 'noerror 'nomessage)

;;;; Shell

(setq shell-file-name (or (executable-find "sh") shell-file-name))
(setq shell-command-switch "-ic")

;;;; Backups

(setq backup-by-copying t)
(setq backup-directory-alist `(("." . ,(expand-file-name "~/.emacs.backup/"))))
(setq delete-old-versions t)
(setq kept-new-versions 6)
(setq kept-old-versions 2)
(setq version-control t)

;;;; Scrolling

(setq mouse-wheel-progressive-speed nil)
(setq scroll-conservatively 101)
(setq scroll-margin 0)

;;;; Editing

(setq shift-select-mode nil)
(setq enable-recursive-minibuffers nil)
;; Indent with spaces.  Modes that need tabs (Makefiles) and projects
;; whose .editorconfig asks for them still get tabs.
(setq-default indent-tabs-mode nil)
(setq-default tab-width 2)
(setq-default indicate-empty-lines nil)
(add-hook 'text-mode-hook #'visual-line-mode)

;;;; Parentheses

(setq show-paren-delay 0.05)
(setq show-paren-when-point-in-periphery nil)
(setq show-paren-when-point-inside-paren t)
(show-paren-mode -1)

;;;; Scratch and server

(setq initial-scratch-message "#+TITLE: Scratch\n\n")
(setq initial-major-mode 'org-mode)
(add-hook 'server-switch-hook #'raise-frame)

(provide 'core-defaults)
;;; core-defaults.el ends here
