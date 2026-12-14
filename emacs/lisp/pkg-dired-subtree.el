;;; pkg-dired-subtree.el --- Expand directories in place in Dired -*- lexical-binding: t; -*-

;;; Commentary:

;; TAB expands a directory below its line.  Subtrees take no
;; background colour.

;;; Code:

(require 'core-packages)
(require 'pkg-dired)

(defun my/unspecify-face (face &optional frame)
 "Fully unspecify all attributes of FACE on FRAME (default: all frames)."
 (face-spec-set face nil frame)
 (apply #'set-face-attribute face frame
  (mapcan (lambda (attribute) (list attribute 'unspecified))
   (mapcar #'car face-attribute-name-alist))))

(use-package dired-subtree
 :ensure t
 :after dired
 :hook
 (dired-subtree-after-insert . dired-omit-mode)
 :config
 (dotimes (depth 6)
  (my/unspecify-face (intern (format "dired-subtree-depth-%d-face" (1+ depth)))))
 :bind
 (:map dired-mode-map
  ("TAB" . dired-subtree-cycle)))

(provide 'pkg-dired-subtree)
;;; pkg-dired-subtree.el ends here
