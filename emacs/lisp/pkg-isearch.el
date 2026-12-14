;;; pkg-isearch.el --- Incremental search -*- lexical-binding: t; -*-

;;; Commentary:

;; Search skips invisible text, highlights at once, and keeps matches
;; away from the window edges.

;;; Code:

(require 'core-packages)
(require 'core-commands)

(defun my/isearch-recenter-on-match ()
 "Recenter near the window edges, unless the search is failing."
 (unless (isearch-fail-pos)
  (my/maybe-recenter)))

(use-package isearch
 :ensure nil
 :init
 (setq search-invisible nil)
 (setq isearch-lazy-highlight t)
 (setq lazy-highlight-initial-delay 0)
 (setq isearch-wrap-pause nil)
 (setq isearch-lazy-count nil)
 (setq isearch-allow-motion t)
 (setq isearch-allow-scroll 'unlimited)
 :hook
 (isearch-update-post . my/isearch-recenter-on-match)
 :bind
 (:map isearch-mode-map
  ("C-/" . isearch-delete-char)
  ("<backspace>" . isearch-del-char)
  ("C-h" . isearch-del-char)
  ("C-S-h" . isearch-del-char)))

(provide 'pkg-isearch)
;;; pkg-isearch.el ends here
