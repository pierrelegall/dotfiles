;;; pkg-rainbow-delimiters.el --- Colour parentheses by depth -*- lexical-binding: t; -*-

;;; Commentary:

;; Nested delimiters get distinct colours in code.

;;; Code:

(require 'core-packages)

(use-package rainbow-delimiters
 :ensure t
 :hook
 (prog-mode . rainbow-delimiters-mode))

(provide 'pkg-rainbow-delimiters)
;;; pkg-rainbow-delimiters.el ends here
