;;; test-helper.el --- Shared test utilities -*- lexical-binding: t; -*-

;;; Commentary:

;; Helpers shared by the test files.

;;; Code:

(require 'ert)
(require 'ert-x)

(defmacro my-test/with-text (text &rest body)
 "Run BODY in a temporary buffer holding TEXT.
Point is placed at the \"|\" marker in TEXT, which is removed."
 (declare (indent 1))
 `(with-temp-buffer
   (insert ,text)
   (goto-char (point-min))
   (when (search-forward "|" nil t)
    (delete-char -1))
   ,@body))

(defun my-test/text-with-point ()
 "Return the buffer text with \"|\" inserted at point."
 (concat (buffer-substring-no-properties (point-min) (point))
  "|"
  (buffer-substring-no-properties (point) (point-max))))

(defun my-test/run-emacs (&rest args)
 "Run a fresh batch Emacs with ARGS on this configuration.
Return (EXIT-CODE . OUTPUT), the output holding stdout and stderr."
 (with-temp-buffer
  (let ((code (apply #'call-process
               (expand-file-name invocation-name invocation-directory)
               nil t nil
               "-Q" "--batch"
               (concat "--init-directory=" user-emacs-directory)
               "-l" (expand-file-name "test/isolate.el" user-emacs-directory)
               args)))
   (cons code (buffer-string)))))

(defmacro my-test/with-magit-status (&rest body)
 "Run BODY in Magit status of a repository with two modified files."
 `(ert-with-temp-directory root
   (let ((default-directory root)
         (process-environment
          (append '("GIT_AUTHOR_NAME=t" "GIT_AUTHOR_EMAIL=t@t"
                    "GIT_COMMITTER_NAME=t" "GIT_COMMITTER_EMAIL=t@t")
           process-environment)))
    (dolist (file '("a.txt" "b.txt"))
     (write-region "one\n" nil file))
    (call-process "git" nil nil nil "init" "-q")
    (call-process "git" nil nil nil "add" ".")
    (call-process "git" nil nil nil "commit" "-q" "-m" "init")
    (dolist (file '("a.txt" "b.txt"))
     (write-region "two\n" nil file))
    (save-window-excursion
     (require 'magit)
     (magit-status-setup-buffer root)
     (unwind-protect
      (progn ,@body)
      (kill-buffer))))))

(declare-function magit-status-setup-buffer "magit-status")

(provide 'test-helper)
;;; test-helper.el ends here
