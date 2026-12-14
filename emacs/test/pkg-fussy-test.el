;;; pkg-fussy-test.el --- Completion styles -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-orderless' and `pkg-fussy' together.

;;; Code:

(require 'test-helper)

(ert-deftest completion/styles ()
 "Fussy is tried first, then orderless, then basic."
 (should (equal completion-styles '(fussy orderless basic)))
 (should completion-ignore-case))

(ert-deftest completion/fuzzy-matches ()
 "A scattered abbreviation finds its candidate."
 (should (member "find-file"
          (completion-all-completions "ffl" '("find-file" "kill-buffer")
           nil 3))))

(ert-deftest completion/orderless-matches-words-in-any-order ()
 "Space-separated words match in any order."
 (let ((completion-styles '(orderless)))
  (should (equal (completion-all-completions "buffer kill"
                  '("find-file" "kill-buffer") nil 11)
           '("kill-buffer" . 0)))))

(provide 'pkg-fussy-test)
;;; pkg-fussy-test.el ends here
