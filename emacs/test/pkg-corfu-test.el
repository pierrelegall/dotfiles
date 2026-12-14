;;; pkg-corfu-test.el --- Completion popup -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-corfu'.

;;; Code:

(require 'test-helper)

(ert-deftest corfu/on-in-code-only ()
 "The popup is on in programming buffers, off in text."
 (with-temp-buffer
  (prog-mode)
  (should corfu-mode)
  (should corfu-auto))
 (with-temp-buffer
  (text-mode)
  (should-not corfu-mode)))

(ert-deftest corfu/documentation-is-on-demand ()
 "Documentation does not pop up by itself."
 (should-not (bound-and-true-p corfu-popupinfo-mode))
 (should (eq (keymap-lookup corfu-map "C-.") #'corfu-popupinfo-documentation)))

(provide 'pkg-corfu-test)
;;; pkg-corfu-test.el ends here
