;;; pkg-rotate.el --- Rotate windows and layouts -*- lexical-binding: t; -*-

;;; Commentary:

;; Swap window contents and cycle window layouts from the leader.

;;; Code:

(require 'core-packages)
(require 'core-keys)

(use-package rotate
 :ensure t
 :bind
 (:map my/leader-map
  ("l" . rotate-window)
  ("L" . rotate-layout)))

(provide 'pkg-rotate)
;;; pkg-rotate.el ends here
