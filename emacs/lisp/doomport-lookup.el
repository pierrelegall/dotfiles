;;; doomport-lookup.el --- Doom's :tools lookup -*- lexical-binding: t; -*-

;;; Commentary:

;; Jump to definitions (C-j) where no language server runs: tags are
;; built for the project when first needed.  Eglot's backend takes
;; precedence where a server runs.  etags knows Erlang, shell, and
;; most C-like languages, not Elixir.

;;; Code:

(require 'core-packages)

(use-package etags-regen
 :ensure nil
 :defer t
 :init
 (my/call-once-on 'find-file-hook #'etags-regen-mode))

(provide 'doomport-lookup)
;;; doomport-lookup.el ends here
