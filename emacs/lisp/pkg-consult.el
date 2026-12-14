;;; pkg-consult.el --- Search and navigation commands -*- lexical-binding: t; -*-

;;; Commentary:

;; Consult commands, and completion in region through the minibuffer.

;;; Code:

(require 'core-packages)
(require 'core-keys)
(require 'pkg-isearch)

(declare-function consult-completion-in-region "consult")

(defun my/completion-in-region (&rest args)
 "Complete in region with ARGS, in the minibuffer when Vertico is on."
 (apply (if (bound-and-true-p vertico-mode)
         #'consult-completion-in-region
         #'completion--in-region)
  args))

(use-package consult
 :ensure t
 :init
 (setq completion-in-region-function #'my/completion-in-region)
 :config
 (setq consult-async-split-style nil)
 (setq consult-ripgrep-args (concat consult-ripgrep-args " --context=1 --hidden"))
 (setq consult-preview-key "C-.")
 :bind
 (("C-\"" . consult-imenu-multi)
  ("C-S-y" . consult-yank-from-kill-ring)
  :map my/leader-map
  ("x" . consult-mode-command)
  ("g" . consult-ripgrep)
  ("j" . consult-imenu)
  ("J" . consult-imenu-multi)
  ("T" . consult-buffer)
  ("C-S-t" . consult-buffer)
  ("e" . consult-flymake)
  :map isearch-mode-map
  ("C-." . consult-line)))

(provide 'pkg-consult)
;;; pkg-consult.el ends here
