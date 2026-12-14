;;; pkg-nerd-icons-completion-test.el --- Completion icons -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-nerd-icons-completion'.

;;; Code:

(require 'test-helper)

(ert-deftest nerd-icons-completion/mode-is-on ()
 "Completion candidates get icons, from the first minibuffer on."
 (run-hooks 'minibuffer-setup-hook)
 (should nerd-icons-completion-mode))

(provide 'pkg-nerd-icons-completion-test)
;;; pkg-nerd-icons-completion-test.el ends here
