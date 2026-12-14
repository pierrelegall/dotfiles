;;; pkg-nerd-icons-completion.el --- Icons in completion candidates -*- lexical-binding: t; -*-

;;; Commentary:

;; Icons next to files, buffers and the like in the minibuffer.

;;; Code:

(require 'core-packages)
(require 'pkg-nerd-icons)

(declare-function nerd-icons-completion-mode "nerd-icons-completion")

(use-package nerd-icons-completion
 :ensure t
 :defer t
 :init
 ;; Wait for the first minibuffer.
 (my/call-once-on 'minibuffer-setup-hook #'nerd-icons-completion-mode))

(provide 'pkg-nerd-icons-completion)
;;; pkg-nerd-icons-completion.el ends here
