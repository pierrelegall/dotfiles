;;; lang-elixir.el --- Elixir and HEEx -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in tree-sitter modes, the Expert language server, and ExUnit
;; on C-c t.  Formatting is `mix format', through apheleia.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(defvar eglot-server-programs)
(require 'pkg-treesit)

(use-package elixir-ts-mode
 :ensure nil
 :hook
 ((elixir-ts-mode heex-ts-mode) . my/eglot-ensure-if-available)
 :config
 (with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
   '((elixir-ts-mode heex-ts-mode) . ("expert" "--stdio")))))

(use-package exunit
 :ensure t
 :hook
 (elixir-ts-mode . exunit-mode)
 :init
 (add-to-list 'display-buffer-alist
  '("\\*exunit-compilation"
    (display-buffer-reuse-window display-buffer-same-window)
    (reusable-frames . visible)))
 :bind
 (:map exunit-mode-map
  ("C-c t" . exunit-transient)
  :map exunit-compilation-mode-map
  ("C-o" . nil)
  ("r" . recompile)))

(provide 'lang-elixir)
;;; lang-elixir.el ends here
