;;; pkg-autorevert-test.el --- Buffers follow their files -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-autorevert'.

;;; Code:

(require 'test-helper)
(require 'autorevert)

(defmacro my-test/with-visited-file (text &rest body)
 "Run BODY in a buffer visiting a temporary file holding TEXT.
The variable `file' is bound to the file name."
 (declare (indent 1))
 `(ert-with-temp-file file
   :text ,text
   (let ((buffer (find-file-noselect file)))
    (unwind-protect
     (with-current-buffer buffer ,@body)
     (with-current-buffer buffer (set-buffer-modified-p nil))
     (kill-buffer buffer)))))

(defun my-test/change-file-on-disk (file text)
 "Replace FILE contents with TEXT, with a modification time in the future."
 (write-region text nil file nil 'silent)
 (set-file-times file (time-add nil 10)))

(ert-deftest autorevert/global-mode-is-on ()
 "Auto revert is active everywhere, from the first visited file on."
 (ert-with-temp-file file
  (kill-buffer (find-file-noselect file)))
 (should global-auto-revert-mode))

(ert-deftest autorevert/reverts-unmodified-buffer ()
 "An unmodified buffer follows its file."
 (my-test/with-visited-file "old\n"
  (my-test/change-file-on-disk file "new\n")
  (auto-revert-handler)
  (should (equal (buffer-string) "new\n"))))

(ert-deftest autorevert/reverts-modified-buffer ()
 "A modified buffer follows its file: unsaved changes are dropped."
 (my-test/with-visited-file "old\n"
  (insert "unsaved ")
  (my-test/change-file-on-disk file "new\n")
  (auto-revert-handler)
  (should (equal (buffer-string) "new\n"))
  (should-not (buffer-modified-p))))

(ert-deftest autorevert/keeps-changes-when-file-unchanged ()
 "Unsaved changes stay while the file on disk is unchanged."
 (my-test/with-visited-file "old\n"
  (insert "unsaved ")
  (auto-revert-handler)
  (should (equal (buffer-string) "unsaved old\n"))
  (should (buffer-modified-p))))

(provide 'pkg-autorevert-test)
;;; pkg-autorevert-test.el ends here
