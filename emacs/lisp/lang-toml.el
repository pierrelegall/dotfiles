;;; lang-toml.el --- TOML -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in TOML mode, with tombi through Eglot and taplo through
;; apheleia, when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package conf-mode
 :ensure nil
 :hook
 (conf-toml-mode . my/eglot-ensure-if-available))

(provide 'lang-toml)
;;; lang-toml.el ends here
