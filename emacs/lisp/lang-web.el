;;; lang-web.el --- HTML templates -*- lexical-binding: t; -*-

;;; Commentary:

;; Web mode for HTML files, formatted by prettier through apheleia.

;;; Code:

(require 'core-packages)

(use-package web-mode
 :ensure t
 :mode
 ("\\.html?\\'" . web-mode))

(provide 'lang-web)
;;; lang-web.el ends here
