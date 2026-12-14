;;; lang-kotlin.el --- Kotlin -*- lexical-binding: t; -*-

;;; Commentary:

;; Kotlin mode, with kotlin-language-server through Eglot when
;; installed, and ktlint through apheleia.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package kotlin-mode
 :ensure t
 :hook
 (kotlin-mode . my/eglot-ensure-if-available))

(provide 'lang-kotlin)
;;; lang-kotlin.el ends here
