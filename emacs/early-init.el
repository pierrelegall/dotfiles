;;; early-init.el --- Settings needed before the first frame -*- lexical-binding: t; -*-

;;; Commentary:

;; Runs before package activation and before the first frame is drawn.

;;; Code:

;; Avoid garbage collection during startup, then settle on a sane value.
(setq gc-cons-threshold most-positive-fixnum)
(setq gc-cons-percentage 0.6)
(add-hook 'emacs-startup-hook
 (lambda ()
  (setq gc-cons-threshold (* 64 1024 1024))
  (setq gc-cons-percentage 0.1)))

;; This directory holds the configuration only: what Emacs writes goes
;; to XDG directories.  Packages, grammars and compiled code are data;
;; history, caches and Customize's file are state.

(defvar my/data-directory
 (expand-file-name "emacs/" (or (getenv "XDG_DATA_HOME") "~/.local/share/"))
 "Directory for installed packages, grammars and native-compiled code.")

(defvar my/state-directory
 (expand-file-name "emacs/" (or (getenv "XDG_STATE_HOME") "~/.local/state/"))
 "Directory for history, caches and other files Emacs writes.
test/isolate.el points it to a temporary directory.")

(defvar package-user-dir)
(setq package-user-dir (expand-file-name "elpa/" my/data-directory))
(defvar treesit-extra-load-path)
(setq treesit-extra-load-path (list (expand-file-name "tree-sitter/" my/data-directory)))
(when (fboundp 'startup-redirect-eln-cache)
 (startup-redirect-eln-cache (expand-file-name "eln-cache/" my/data-directory)))

;; Activate packages from one precomputed file instead of one
;; autoloads file per package.  `mise run deps' refreshes it.
(defvar package-quickstart)
(setq package-quickstart t)
(defvar package-quickstart-file)
(setq package-quickstart-file (expand-file-name "package-quickstart.el" my/data-directory))

;; Packages are native-compiled in the background: log their warnings
;; in *Warnings* instead of popping it up.  This configuration's own
;; warnings are caught by `mise run lint'.
(defvar native-comp-async-report-warnings-errors)
(setq native-comp-async-report-warnings-errors 'silent)

;; `mise run compile' byte-compiles lisp/: an edited source file is still
;; loaded instead of its outdated compiled file.
(setq load-prefer-newer t)

;; The first frame: maximized, without menu bar, tool bar or scroll
;; bars.  Set here, frames are drawn once this way instead of being
;; redrawn after init.  The title bar is hidden while maximized (see
;; core-ui.el).
(setq default-frame-alist
 (append
  '((fullscreen . maximized)
    (width . 100)
    (height . 45)
    (font . "Cascadia Code-14")
    (alpha-background . 100)
    (menu-bar-lines . 0)
    (tool-bar-lines . 0)
    (vertical-scroll-bars)
    (horizontal-scroll-bars))
  default-frame-alist))
;; Keep the modes in step with the frames, so toggling them works.
(setq menu-bar-mode nil)
(setq tool-bar-mode nil)
(setq scroll-bar-mode nil)

;;; early-init.el ends here
