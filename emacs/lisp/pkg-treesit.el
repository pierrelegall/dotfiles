;;; pkg-treesit.el --- Tree-sitter modes and grammars -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in tree-sitter modes for Elixir, HEEx and JavaScript and
;; TypeScript.  `mise run deps' installs their grammars; a missing grammar
;; is offered for installation when a file needs it.

;;; Code:

(require 'core-packages)

(defvar treesit-extra-load-path)
(defvar treesit--install-language-grammar-out-dir-history)

(defconst my/treesit-grammars
 '(elixir heex javascript typescript tsx jsdoc nu markdown markdown-inline)
 "Grammars installed by `mise run deps'.")

(defconst my/treesit-modes
 '(elixir-ts-mode heex-ts-mode js-ts-mode typescript-ts-mode tsx-ts-mode)
 "Tree-sitter modes used instead of their classic counterparts.")

(defun my/treesit-install-grammars ()
 "Install the missing grammars of `my/treesit-grammars'."
 ;; Loading the modes registers their grammar sources.
 (dolist (library '(elixir-ts-mode heex-ts-mode js typescript-ts-mode markdown-ts-mode))
  (require library))
 (dolist (language my/treesit-grammars)
  (unless (treesit-language-available-p language)
   (treesit-install-language-grammar language (car treesit-extra-load-path)))))

(use-package treesit
 :ensure nil
 :demand t
 :init
 (setq treesit-auto-install-grammar 'ask)
 ;; Grammars installed on demand go where early-init.el looks for
 ;; them, not under `user-emacs-directory'.
 (setq treesit--install-language-grammar-out-dir-history
  (list (car treesit-extra-load-path)))
 :config
 ;; Its setter installs the mode remappings: `setq' would not, and
 ;; `setopt' would load the Customize UI to check the type.
 (funcall (get 'treesit-enabled-modes 'custom-set)
  'treesit-enabled-modes my/treesit-modes)
 (add-to-list 'treesit-language-source-alist
  '(nu "https://github.com/nushell/tree-sitter-nu")))

(when my/install-packages
 (my/treesit-install-grammars))

(provide 'pkg-treesit)
;;; pkg-treesit.el ends here
