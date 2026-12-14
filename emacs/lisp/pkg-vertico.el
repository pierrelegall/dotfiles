;;; pkg-vertico.el --- Vertical minibuffer completion -*- lexical-binding: t; -*-

;;; Commentary:

;; Vertico, shown in a regular buffer, with session repeat.

;;; Code:

(require 'core-packages)
(require 'core-keys)

(declare-function vertico-mode "vertico")
(declare-function vertico-buffer-mode "vertico-buffer")

(use-package vertico
 :ensure t
 :init
 (vertico-mode 1)
 (vertico-buffer-mode 1)
 (add-to-list 'display-buffer-alist
  '("\\*vertico"
    (display-buffer-same-window)))
 :bind
 (:map vertico-map
  ("C-v" . vertico-next-group)
  ("C-S-v" . vertico-previous-group)
  ("C-S-n" . next-history-element)
  ("C-S-p" . previous-history-element)
  :map minibuffer-mode-map
  ("C-r" . vertico-previous)
  ("C-s" . vertico-next)))

;; The repeat commands need sessions to be recorded.
(use-package vertico-repeat
 :after vertico
 :hook
 (minibuffer-setup . vertico-repeat-save)
 :bind
 (:map my/leader-map
  ("r" . vertico-repeat)
  ("_" . vertico-repeat-select)))

(provide 'pkg-vertico)
;;; pkg-vertico.el ends here
