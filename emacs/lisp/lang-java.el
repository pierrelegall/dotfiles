;;; lang-java.el --- Java -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in Java mode, with jdtls through Eglot when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package cc-mode
 :ensure nil
 :hook
 (java-mode . my/eglot-ensure-if-available))

(provide 'lang-java)
;;; lang-java.el ends here
