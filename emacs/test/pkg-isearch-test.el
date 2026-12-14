;;; pkg-isearch-test.el --- Incremental search -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-isearch', `pkg-isearch-dabbrev' and the Consult
;; binding in isearch.

;;; Code:

(require 'test-helper)

(ert-deftest isearch/settings ()
 "Search skips invisible text and highlights without delay."
 (should-not search-invisible)
 (should (eql lazy-highlight-initial-delay 0))
 (should (eq isearch-allow-scroll 'unlimited))
 (should isearch-allow-motion))

(ert-deftest isearch/recenters-after-each-update ()
 "Each search update may recenter the window."
 (should (memq #'my/isearch-recenter-on-match isearch-update-post-hook)))

(ert-deftest isearch/bindings ()
 "Deletion, expansion and line search keys in isearch."
 (should (eq (keymap-lookup isearch-mode-map "C-h") #'isearch-del-char))
 (should (eq (keymap-lookup isearch-mode-map "C-/") #'isearch-delete-char))
 (should (eq (keymap-lookup isearch-mode-map "TAB") #'isearch-dabbrev-expand))
 (should (eq (keymap-lookup isearch-mode-map "C-.") #'consult-line)))

(provide 'pkg-isearch-test)
;;; pkg-isearch-test.el ends here
