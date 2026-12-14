;;; pkg-markdown-indent-mode.el --- Indent Markdown text under headings -*- lexical-binding: t; -*-

;;; Commentary:

;; Text is visually indented under its heading, like `org-indent-mode'.

;;; Code:

(require 'core-packages)
(require 'pkg-markdown-ts-mode)

(use-package markdown-indent-mode
 :ensure t
 :hook
 (markdown-ts-mode . markdown-indent-mode))

(provide 'pkg-markdown-indent-mode)
;;; pkg-markdown-indent-mode.el ends here
