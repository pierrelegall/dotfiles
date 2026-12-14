;;; pkg-spacious-padding.el --- Room around windows -*- lexical-binding: t; -*-

;;; Commentary:

;; Padding around the frame, windows and modelines.

;;; Code:

(require 'core-packages)

(declare-function spacious-padding-mode "spacious-padding")

(use-package spacious-padding
 :ensure t
 :demand t
 :init
 (setq spacious-padding-widths
  '(:internal-border-width 12
    :header-line-width 0
    :mode-line-width 2
    :tab-width 4
    :right-divider-width 20
    :scroll-bar-width 8))
 :config
 (spacious-padding-mode 1))

(provide 'pkg-spacious-padding)
;;; pkg-spacious-padding.el ends here
