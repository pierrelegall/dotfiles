;;; pkg-nerd-icons-dired.el --- Icons in Dired -*- lexical-binding: t; -*-

;;; Commentary:

;; Icons in Dired listings, expanded subtrees included.

;;; Code:

(require 'core-packages)
(require 'pkg-nerd-icons)

(use-package nerd-icons-dired
 :ensure t
 :hook
 (dired-mode . nerd-icons-dired-mode)
 (dired-subtree-after-insert . nerd-icons-dired-mode))

(provide 'pkg-nerd-icons-dired)
;;; pkg-nerd-icons-dired.el ends here
