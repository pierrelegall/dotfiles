;;; lang-javascript.el --- JavaScript and TypeScript -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in tree-sitter modes with typescript-language-server through
;; Eglot, and prettier through apheleia.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)
(require 'pkg-treesit)

(use-package typescript-ts-mode
 :ensure nil
 :hook
 ((js-ts-mode typescript-ts-mode tsx-ts-mode) . my/eglot-ensure-if-available))

(provide 'lang-javascript)
;;; lang-javascript.el ends here
