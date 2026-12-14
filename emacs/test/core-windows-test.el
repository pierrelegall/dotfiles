;;; core-windows-test.el --- Buffer display rules -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for the `display-buffer-alist' rules of `core-windows'.

;;; Code:

(require 'test-helper)

(defmacro my-test/with-single-window (&rest body)
 "Run BODY in a frame reduced to one window, restored afterwards."
 `(save-window-excursion
   (delete-other-windows)
   ,@body))

(ert-deftest windows/special-buffer-replaces-current-window ()
 "A *special* buffer is shown in the selected window."
 (let ((buffer (get-buffer-create "*my-test-special*")))
  (unwind-protect
   (my-test/with-single-window
    (let ((window (display-buffer buffer)))
     (should (eq window (selected-window)))))
   (kill-buffer buffer))))

(ert-deftest windows/help-pops-up-beside ()
 "A *Help* buffer is shown in another window."
 (let ((buffer (get-buffer-create "*Help*")))
  (unwind-protect
   (my-test/with-single-window
    (let ((window (display-buffer buffer)))
     (should window)
     (should-not (eq window (selected-window)))))
   (kill-buffer buffer))))

(provide 'core-windows-test)
;;; core-windows-test.el ends here
