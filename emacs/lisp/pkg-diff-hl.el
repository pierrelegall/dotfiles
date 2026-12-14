;;; pkg-diff-hl.el --- Changed lines in the fringe -*- lexical-binding: t; -*-

;;; Commentary:

;; Uncommitted changes marked in the fringe, updated as you type and
;; after Magit operations.  Hunk motion recenters.

;;; Code:

(require 'core-packages)

(declare-function global-diff-hl-mode "diff-hl")
(declare-function diff-hl-flydiff-mode "diff-hl-flydiff")

(defun my/recenter-after (&rest _)
 "Recenter the window; ignore any arguments."
 (recenter))

(defun my/diff-hl-enable ()
 "Mark changes in the fringe of all buffers, as you type."
 (global-diff-hl-mode 1)
 (diff-hl-flydiff-mode 1))

(use-package diff-hl
 :ensure t
 :init
 ;; Loading diff-hl loads VC: wait for the first visited file.
 (my/call-once-on 'find-file-hook #'my/diff-hl-enable)
 :hook
 (magit-post-refresh . diff-hl-magit-post-refresh)
 :config
 (advice-add 'diff-hl-next-hunk :after #'my/recenter-after)
 (advice-add 'diff-hl-previous-hunk :after #'my/recenter-after)
 :bind
 (("C-S-n" . diff-hl-next-hunk)
  ("C-S-p" . diff-hl-previous-hunk)))

(provide 'pkg-diff-hl)
;;; pkg-diff-hl.el ends here
