;;; pkg-corfu.el --- Completion popup in code buffers -*- lexical-binding: t; -*-

;;; Commentary:

;; Automatic completion popup in programming buffers.  Documentation
;; shows on demand only.

;;; Code:

(require 'core-packages)

(use-package corfu
 :ensure t
 :hook
 (prog-mode . corfu-mode)
 :init
 (setq-default corfu-auto t)
 (setq corfu-preview-current nil)
 (setq corfu-quit-at-boundary t)
 (setq corfu-cycle t))

;; Bundled with corfu: documentation next to the popup, on demand.
(use-package corfu-popupinfo
 :after corfu
 :init
 (setq corfu-popupinfo-delay '(0.8 . 0.4))
 :bind
 (:map corfu-map
  ("C-S-n" . corfu-popupinfo-scroll-up)
  ("C-S-p" . corfu-popupinfo-scroll-down)
  ("C-." . corfu-popupinfo-documentation)))

(provide 'pkg-corfu)
;;; pkg-corfu.el ends here
