;;; lang-json.el --- JSON -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in JSON mode, with vscode-json-language-server through Eglot
;; and prettier through apheleia, when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package js
 :ensure nil
 :hook
 (js-json-mode . my/eglot-ensure-if-available))

(provide 'lang-json)
;;; lang-json.el ends here
