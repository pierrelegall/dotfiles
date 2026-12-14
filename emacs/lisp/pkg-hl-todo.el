;;; pkg-hl-todo.el --- Highlight TODO keywords in code -*- lexical-binding: t; -*-

;;; Commentary:

;; TODO, FIXME, NOTE, HACK and the like stand out in code.

;;; Code:

(require 'core-packages)

(use-package hl-todo
 :ensure t
 :hook
 (prog-mode . hl-todo-mode))

(provide 'pkg-hl-todo)
;;; pkg-hl-todo.el ends here
