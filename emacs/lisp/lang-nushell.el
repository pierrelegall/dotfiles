;;; lang-nushell.el --- Nushell scripts -*- lexical-binding: t; -*-

;;; Commentary:

;; Tree-sitter Nushell mode, with nu's own language server through
;; Eglot.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(defvar eglot-server-programs)
(require 'pkg-treesit)

(use-package nushell-ts-mode
 :ensure t
 ;; The package only registers these once loaded.
 :mode
 ("\\.nu\\'" . nushell-ts-mode)
 :interpreter
 ("nu" . nushell-ts-mode)
 :hook
 (nushell-ts-mode . my/eglot-ensure-if-available)
 :config
 (with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
   '(nushell-ts-mode . ("nu" "--lsp")))))

(provide 'lang-nushell)
;;; lang-nushell.el ends here
