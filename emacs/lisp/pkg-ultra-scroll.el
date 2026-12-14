;;; pkg-ultra-scroll.el --- Smooth pixel scrolling -*- lexical-binding: t; -*-

;;; Commentary:

;; Smooth scrolling with the touchpad and mouse wheel.  While a
;; scroll runs, ultra-scroll sets `scroll-margin' to 0 itself and
;; restores it afterwards: no need to set it globally.

;;; Code:

(require 'core-packages)

(declare-function ultra-scroll-mode "ultra-scroll")

(use-package ultra-scroll
 :ensure t
 :demand t
 :init
 (setq pixel-scroll-precision-interpolate-page t)
 (setq pixel-scroll-precision-interpolation-factor 0.2)
 :config
 (ultra-scroll-mode 1))

(provide 'pkg-ultra-scroll)
;;; pkg-ultra-scroll.el ends here
