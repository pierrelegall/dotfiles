;;; pkg-orderless.el --- Space-separated completion style -*- lexical-binding: t; -*-

;;; Commentary:

;; Completion styles are set here; `pkg-fussy' puts fussy first.

;;; Code:

(require 'core-packages)

(use-package orderless
 :ensure t
 :init
 (setq completion-ignore-case t)
 (setq completion-styles '(orderless basic)))

(provide 'pkg-orderless)
;;; pkg-orderless.el ends here
