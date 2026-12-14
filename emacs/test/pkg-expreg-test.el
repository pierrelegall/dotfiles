;;; pkg-expreg-test.el --- Grow the region -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-expreg'.

;;; Code:

(require 'test-helper)

(defun my-test/region-text ()
 "Return the text of the region."
 (buffer-substring-no-properties (region-beginning) (region-end)))

(ert-deftest expreg/grows-then-shrinks ()
 "C-, grows the region unit by unit; with a prefix it shrinks back."
 (my-test/with-text "(foo (bar b|az) qux)"
  (emacs-lisp-mode)
  (transient-mark-mode 1)
  (my/expand-region 1)
  (should (equal (my-test/region-text) "baz"))
  (my/expand-region 1)
  (let ((larger (my-test/region-text)))
   (should (string-search "baz" larger))
   (should (> (length larger) 3)))
  (my/expand-region 4)
  (should (equal (my-test/region-text) "baz"))))

(ert-deftest expreg/on-C-comma ()
 "The command is on \\`C-,'."
 (should (eq (keymap-lookup global-map "C-,") #'my/expand-region)))

(provide 'pkg-expreg-test)
;;; pkg-expreg-test.el ends here
