;;; pkg-apheleia.el --- Format on save, in every language -*- lexical-binding: t; -*-

;;; Commentary:

;; Each save runs the language's formatter, asynchronously, keeping
;; point and scroll.  A buffer whose formatter is not installed is
;; saved as is.

;;; Code:

(require 'core-packages)

(declare-function apheleia-global-mode "apheleia")

(use-package apheleia
 :ensure t
 :defer t
 :init
 ;; Nothing to format before the first visited file.
 (my/call-once-on 'find-file-hook #'apheleia-global-mode)
 :config
 (setf (alist-get 'erlfmt apheleia-formatters) '("erlfmt" "-"))
 (setf (alist-get 'heex-ts-mode apheleia-mode-alist) 'mix-format)
 (setf (alist-get 'erlang-mode apheleia-mode-alist) 'erlfmt)
 (setf (alist-get 'sh-mode apheleia-mode-alist) 'shfmt)
 (setf (alist-get 'nxml-mode apheleia-mode-alist) 'xmllint))

(provide 'pkg-apheleia)
;;; pkg-apheleia.el ends here
