;;; pkg-eros.el --- Show Lisp results next to the code -*- lexical-binding: t; -*-

;;; Commentary:

;; Evaluating Emacs Lisp shows the result in an overlay at point, as
;; well as in the echo area.

;;; Code:

(require 'core-packages)

(declare-function eros-mode "eros")

(use-package eros
 :ensure t
 :defer t
 :init
 ;; Nothing to show before the first Lisp buffer.
 (my/call-once-on 'emacs-lisp-mode-hook #'eros-mode))

(provide 'pkg-eros)
;;; pkg-eros.el ends here
