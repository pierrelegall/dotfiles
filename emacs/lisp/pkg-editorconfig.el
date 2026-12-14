;;; pkg-editorconfig.el --- Follow .editorconfig files -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in since Emacs 30.  Enabled at startup: it must be on before
;; the first file is visited to apply to it.

;;; Code:

(require 'core-packages)

(use-package editorconfig
 :ensure nil
 :config
 (editorconfig-mode 1))

(provide 'pkg-editorconfig)
;;; pkg-editorconfig.el ends here
