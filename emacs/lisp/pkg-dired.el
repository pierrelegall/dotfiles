;;; pkg-dired.el --- Directory editor -*- lexical-binding: t; -*-

;;; Commentary:

;; Dired with details hidden, . and .. omitted, and an abbreviated
;; header line.

;;; Code:

(require 'core-packages)

(defvar dired-omit-files)

(defun my/dired-abbreviate-header ()
 "Replace the full path with its abbreviation in the Dired header."
 (let ((inhibit-read-only t))
  (save-excursion
   (goto-char (point-min))
   (when (re-search-forward "^  \\(/[^:]+\\):" nil t)
    (replace-match (concat "  " (abbreviate-file-name (match-string 1)) ":")
     t t)))))

(use-package dired
 :ensure nil
 :init
 (setq dired-free-space 'separate)
 (setq dired-listing-switches "-alh --group-directories-first -v")
 (setq dired-omit-files "^\\./?$\\|^\\.\\./?$")
 :hook
 (dired-mode . dired-omit-mode)
 (dired-mode . dired-hide-details-mode)
 (dired-mode . hl-line-mode)
 (dired-after-readin . my/dired-abbreviate-header)
 :config
 (require 'dired-x)
 :bind
 (:map dired-mode-map
  ("C-o" . nil)
  ("<" . dired-up-directory)
  (">" . dired-find-file)
  ("b" . dired-prev-subdir)))

(provide 'pkg-dired)
;;; pkg-dired.el ends here
