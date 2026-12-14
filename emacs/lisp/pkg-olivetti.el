;;; pkg-olivetti.el --- Centered text column -*- lexical-binding: t; -*-

;;; Commentary:

;; `olivetti-mode' in one buffer, `global-olivetti-mode' in all.

;;; Code:

(require 'core-packages)

(declare-function olivetti-mode "olivetti")

(use-package olivetti
 :ensure t
 :defer t
 :init
 (setq-default olivetti-body-width 124))

(define-globalized-minor-mode global-olivetti-mode olivetti-mode olivetti-mode
 :group 'olivetti)

(provide 'pkg-olivetti)
;;; pkg-olivetti.el ends here
