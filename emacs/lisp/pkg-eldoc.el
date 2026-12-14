;;; pkg-eldoc.el --- Documentation at point, on demand -*- lexical-binding: t; -*-

;;; Commentary:

;; Eldoc stays quiet until asked (leader h h), then prefers its
;; documentation buffer to the echo area.

;;; Code:

(require 'core-packages)

(use-package eldoc
 :ensure nil
 :init
 (global-eldoc-mode -1)
 (setq eldoc-idle-delay most-positive-fixnum)
 (setq eldoc-echo-area-use-multiline-p nil)
 (setq eldoc-echo-area-display-truncation-message t)
 (setq eldoc-echo-area-prefer-doc-buffer t)
 (setq eldoc-doc-buffer-separator "\n\n"))

(provide 'pkg-eldoc)
;;; pkg-eldoc.el ends here
