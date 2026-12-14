;;; lang-shell.el --- Shell scripts -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in sh-mode, indented by 2, with bash-language-server through
;; Eglot and shfmt through apheleia, when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package sh-script
 :ensure nil
 :hook
 (sh-mode . my/eglot-ensure-if-available)
 :init
 (setq-default sh-basic-offset 2))

(provide 'lang-shell)
;;; lang-shell.el ends here
