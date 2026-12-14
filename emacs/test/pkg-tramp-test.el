;;; pkg-tramp-test.el --- Privileged connections close with their buffers -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-tramp'.  No connection is opened: buffers only have
;; a remote `default-directory', and the cleanup is recorded instead
;; of run.

;;; Code:

(require 'test-helper)
(require 'pkg-tramp)

(defmacro my-test/with-tramp-cleanups (&rest body)
 "Run BODY, recording connections passed to `tramp-cleanup-connection'.
The list of their remote prefixes is bound to `cleanups'."
 `(let ((cleanups nil))
   (cl-letf (((symbol-function 'tramp-cleanup-connection)
              (lambda (vec &rest _)
               (push (tramp-make-tramp-file-name vec 'noloc) cleanups))))
    ,@body)))

(defun my-test/remote-buffer (directory &optional name)
 "Return a new buffer named NAME whose `default-directory' is DIRECTORY."
 (let ((buffer (generate-new-buffer (or name "remote"))))
  (with-current-buffer buffer
   (setq default-directory directory))
  buffer))

(ert-deftest tramp/killing-last-sudo-buffer-closes-connection ()
 "Killing the last buffer on a /sudo: connection closes it."
 (my-test/with-tramp-cleanups
  (kill-buffer (my-test/remote-buffer "/sudo:root@localhost:/etc/"))
  (should (equal cleanups '("/sudo:root@localhost:")))))

(ert-deftest tramp/connection-stays-while-another-buffer-uses-it ()
 "The connection stays open while another buffer uses it."
 (my-test/with-tramp-cleanups
  (let ((other (my-test/remote-buffer "/sudo:root@localhost:/var/")))
   (unwind-protect
    (progn
     (kill-buffer (my-test/remote-buffer "/sudo:root@localhost:/etc/"))
     (should-not cleanups))
    (kill-buffer other))
   (should (equal cleanups '("/sudo:root@localhost:"))))))

(ert-deftest tramp/internal-buffers-do-not-hold-connection ()
 "TRAMP's own connection buffer does not keep the connection open."
 (my-test/with-tramp-cleanups
  (let ((internal (my-test/remote-buffer "/sudo:root@localhost:"
                   "*tramp/sudo root@localhost*")))
   (unwind-protect
    (progn
     (kill-buffer (my-test/remote-buffer "/sudo:root@localhost:/etc/"))
     (should (equal cleanups '("/sudo:root@localhost:"))))
    (let ((kill-buffer-hook nil))
     (kill-buffer internal))))))

(ert-deftest tramp/unprivileged-connections-are-left-open ()
 "Killing a buffer on an /ssh: connection closes nothing."
 (my-test/with-tramp-cleanups
  (kill-buffer (my-test/remote-buffer "/ssh:user@example.org:/tmp/"))
  (kill-buffer (my-test/remote-buffer temporary-file-directory))
  (should-not cleanups)))

(declare-function tramp-make-tramp-file-name "tramp")

(provide 'pkg-tramp-test)
;;; pkg-tramp-test.el ends here
