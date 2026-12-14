;;; pkg-markdown-ts-mode.el --- Markdown -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in tree-sitter Markdown mode, headings folded at startup.
;; C-{ and C-è move the section at point; C-c C-c toggles a checkbox.

;;; Code:

(require 'core-packages)
(require 'pkg-treesit)

(use-package markdown-ts-mode
 :ensure nil
 :mode
 (("\\.md\\'" . markdown-ts-mode)
  ("\\.mdx\\'" . markdown-ts-mode)
  ("\\.markdown\\'" . markdown-ts-mode))
 :init
 (setq markdown-ts-default-folding 'fold-headings)
 :bind
 (:map markdown-ts-mode-map
  ("RET" . newline)
  ("C-c C-c" . markdown-ts-toggle-checkbox)
  ("C-{" . markdown-ts-move-subtree-up)
  ("C-è" . markdown-ts-move-subtree-down)))

(provide 'pkg-markdown-ts-mode)
;;; pkg-markdown-ts-mode.el ends here
