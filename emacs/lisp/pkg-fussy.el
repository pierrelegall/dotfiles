;;; pkg-fussy.el --- Fuzzy completion style, tried first -*- lexical-binding: t; -*-

;;; Commentary:

;; `fussy-setup' puts fussy in front of `completion-styles'.

;;; Code:

(require 'core-packages)
(require 'pkg-orderless)

(declare-function fussy-setup "fussy")

(use-package fussy
 :ensure t
 :demand t
 :config
 (fussy-setup))

(provide 'pkg-fussy)
;;; pkg-fussy.el ends here
