;;; pkg-expreg.el --- Grow the region by syntax units -*- lexical-binding: t; -*-

;;; Commentary:

;; C-, grows the region to the next larger unit: syntax tree nodes in
;; tree-sitter modes, words, strings and lists elsewhere.  With a
;; prefix argument, it shrinks the region instead.

;;; Code:

(require 'core-packages)

(declare-function expreg-expand "expreg")
(declare-function expreg-contract "expreg")

(defun my/expand-region (arg)
 "Grow the region by one unit, or shrink it with a prefix ARG."
 (interactive "p")
 (if (> arg 1)
  (expreg-contract)
  (expreg-expand)))

(use-package expreg
 :ensure t
 :defer t
 :init
 (bind-keys ("C-," . my/expand-region)))

(provide 'pkg-expreg)
;;; pkg-expreg.el ends here
