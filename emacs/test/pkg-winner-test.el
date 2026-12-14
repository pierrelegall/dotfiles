;;; pkg-winner-test.el --- Window layout history -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-winner'.

;;; Code:

(require 'test-helper)

(ert-deftest winner/mode-turns-on-when-idle ()
 "Winner mode turns on at the first idle moment, so its bindings work."
 (should (seq-find (lambda (timer)
                    (and (eq (timer--function timer) #'winner-mode)
                     (equal (timer--args timer) '(1))))
          timer-idle-list)))

(ert-deftest winner/bindings ()
 "Undo is on \\`C-u', redo on \\`C-S-u', \\`C-z' and \\`C-t u'."
 (should (eq (keymap-lookup global-map "C-u") #'winner-undo))
 (should (eq (keymap-lookup global-map "C-S-u") #'winner-redo))
 (should (eq (keymap-lookup global-map "C-z") #'winner-redo))
 (should (eq (keymap-lookup global-map "C-t u") #'winner-redo)))

(provide 'pkg-winner-test)
;;; pkg-winner-test.el ends here
