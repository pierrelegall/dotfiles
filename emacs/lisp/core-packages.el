;;; core-packages.el --- Package archives and use-package -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in package.el, use-package and package-vc.  Packages are
;; installed into elpa/ in `my/data-directory' (see early-init.el).
;;
;; Packages are installed by `mise run deps' only: a normal start
;; activates installed packages without loading package.el, which
;; would cost more than the rest of the startup.

;;; Code:

(defvar my/install-packages (getenv "MY_EMACS_INSTALL")
 "When non-nil, `use-package' installs missing :ensure packages.")

(declare-function package-installed-p "package")
(declare-function package-vc-install "package-vc")
(defvar package-archives)
(defvar package-archive-priorities)
(with-eval-after-load 'package
 (setq package-archives
  '(("gnu" . "https://elpa.gnu.org/packages/")
    ("nongnu" . "https://elpa.nongnu.org/nongnu/")
    ("melpa" . "https://melpa.org/packages/")))
 (setq package-archive-priorities
  '(("gnu" . 3)
    ("nongnu" . 2)
    ("melpa" . 1))))

;; Activate installed packages, which `emacs -Q' and batch runs skip.
;; Does nothing when Emacs already did it at startup.
(package-activate-all)

(require 'use-package)
(unless my/install-packages
 (setq use-package-ensure-function #'ignore))

(defun my/vc-package (name url)
 "Install package NAME from the Git repository at URL, if missing.
Only when installing: see `my/install-packages'."
 (when (and my/install-packages (not (package-installed-p name)))
  (package-vc-install url)))

(defun my/call-once-on (hook function)
 "Call FUNCTION once, the first time HOOK runs.
Use it to load a package at its first use instead of at startup."
 (let ((name (intern (format "my/once--%s--%s" hook function))))
  (defalias name
   (lambda (&rest _)
    (remove-hook hook name)
    (funcall function))
   (format "Call `%s' once, then leave `%s'." function hook))
  (add-hook hook name)))

(provide 'core-packages)
;;; core-packages.el ends here
