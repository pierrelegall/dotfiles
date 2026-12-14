;;; isolate.el --- Make batch runs behave like a normal start -*- lexical-binding: t; -*-

;;; Commentary:

;; Loaded before the configuration by every batch run.
;;
;; State files go to a temporary directory instead of
;; `my/state-directory', so test runs leave no trace.
;;
;; `emacs -Q' drops the system site-lisp directories that a normal
;; start puts in `load-path' (notmuch is installed there): add them
;; back, so tests see the same libraries as a normal start.

;;; Code:

(defconst my-test/state-dir (make-temp-file "emacs-config-state" t)
 "Temporary directory for state files written during a test run.")

;; Set before early-init.el, whose `defvar' then keeps this value.
(defvar my/state-directory (file-name-as-directory my-test/state-dir)
 "Directory for files Emacs writes: temporary during test runs.")

;; Also set directly, for runs that load a module without core-defaults.
(setq recentf-save-file (expand-file-name "recentf.eld" my-test/state-dir))
(setq savehist-file (expand-file-name "history" my-test/state-dir))
(setq save-place-file (expand-file-name "places" my-test/state-dir))

(add-hook 'kill-emacs-hook
 (lambda () (delete-directory my-test/state-dir t)))

(dolist (dir '("/usr/local/share/emacs/site-lisp" "/usr/share/emacs/site-lisp"))
 (when (file-directory-p dir)
  (add-to-list 'load-path dir t)
  (let ((default-directory dir))
   (normal-top-level-add-subdirs-to-load-path))))

;;; isolate.el ends here
