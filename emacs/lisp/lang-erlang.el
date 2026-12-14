;;; lang-erlang.el --- Erlang -*- lexical-binding: t; -*-

;;; Commentary:

;; Erlang mode with ELP through Eglot and erlfmt through apheleia,
;; when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package erlang
 :ensure t
 :hook
 (erlang-mode . my/eglot-ensure-if-available))

(provide 'lang-erlang)
;;; lang-erlang.el ends here
