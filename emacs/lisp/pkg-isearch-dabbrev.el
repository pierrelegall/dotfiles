;;; pkg-isearch-dabbrev.el --- Complete the search string from the buffer -*- lexical-binding: t; -*-

;;; Commentary:

;; TAB in isearch expands the search string like dabbrev.

;;; Code:

(require 'core-packages)
(require 'pkg-isearch)

(use-package isearch-dabbrev
 :ensure t
 :bind
 (:map isearch-mode-map
  ("C-i" . isearch-dabbrev-expand)))

(provide 'pkg-isearch-dabbrev)
;;; pkg-isearch-dabbrev.el ends here
