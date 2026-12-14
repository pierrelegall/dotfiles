;;; lang-yaml.el --- YAML -*- lexical-binding: t; -*-

;;; Commentary:

;; YAML mode, with yaml-language-server through Eglot and prettier
;; through apheleia, when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package yaml-mode
 :ensure t
 :hook
 (yaml-mode . my/eglot-ensure-if-available))

(provide 'lang-yaml)
;;; lang-yaml.el ends here
