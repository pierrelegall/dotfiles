;;; pkg-autorevert.el --- Revert buffers when files change on disk -*- lexical-binding: t; -*-

;;; Commentary:

;; Buffers follow their file on disk, even when they hold unsaved
;; changes: those changes are lost when the file changes on disk.

;;; Code:

(require 'core-packages)

(defun my/auto-revert-discard-unsaved-changes (orig-fn &rest args)
 "Call ORIG-FN with ARGS after discarding stale unsaved changes.
When the file changed on disk, mark the buffer unmodified so that
`auto-revert-handler' reverts it instead of skipping it."
 (when (and buffer-file-name
        (buffer-modified-p)
        (not (verify-visited-file-modtime (current-buffer))))
  (set-buffer-modified-p nil))
 (apply orig-fn args))

(use-package autorevert
 :ensure nil
 :defer t
 :init
 (setq auto-revert-use-notify t)
 (setq auto-revert-verbose t)
 (setq auto-revert-check-vc-info t)
 (setq revert-without-query '(".*"))
 ;; Nothing to revert before the first visited file.
 (my/call-once-on 'find-file-hook #'global-auto-revert-mode)
 :config
 (advice-add 'auto-revert-handler :around
  #'my/auto-revert-discard-unsaved-changes))

(provide 'pkg-autorevert)
;;; pkg-autorevert.el ends here
