;;; pkg-magit-todos.el --- TODO items in Magit status -*- lexical-binding: t; -*-

;;; Commentary:

;; TODO items listed in Magit status.  Visiting one replaces the
;; status window; peeking still shows it beside.

;;; Code:

(require 'core-packages)
(require 'pkg-magit)

(declare-function magit-todos-mode "magit-todos")
(declare-function magit-todos-jump-to-item "magit-todos")
(defvar magit-todos-item-section-map)

(defun my/magit-todos-visit-item ()
 "Visit the TODO item at point in the selected window."
 (interactive)
 (let ((display-buffer-overriding-action '(display-buffer-same-window)))
  (magit-todos-jump-to-item)))

(use-package magit-todos
 :ensure t
 :after magit
 :config
 (magit-todos-mode 1)
 ;; Here and not in :bind, which would defer loading past Magit's.
 (keymap-set magit-todos-item-section-map "<remap> <magit-visit-thing>"
  #'my/magit-todos-visit-item))

(provide 'pkg-magit-todos)
;;; pkg-magit-todos.el ends here
