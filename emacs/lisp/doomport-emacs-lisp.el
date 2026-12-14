;;; doomport-emacs-lisp.el --- Doom's :lang emacs-lisp -*- lexical-binding: t; -*-

;;; Commentary:

;; On-the-fly checking of Emacs Lisp.

;;; Code:

(require 'core-packages)

(use-package elisp-mode
 :ensure nil
 :hook
 (emacs-lisp-mode . flymake-mode))

(provide 'doomport-emacs-lisp)
;;; doomport-emacs-lisp.el ends here
