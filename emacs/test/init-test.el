;;; init-test.el --- The configuration loads cleanly -*- lexical-binding: t; -*-

;;; Commentary:

;; Whole-configuration checks: loading, module list, module isolation.

;;; Code:

(require 'test-helper)

(defun my-test/module-files ()
 "Return the module names found in lisp/, as symbols."
 (mapcar (lambda (file) (intern (file-name-base file)))
  (directory-files (expand-file-name "lisp/" user-emacs-directory)
   nil "\\.el\\'")))

(ert-deftest init/no-module-errors ()
 "Every module loads without error."
 (should-not my/module-errors))

(ert-deftest init/no-warnings ()
 "Loading the configuration displays no warning."
 (should-not my-test/warnings))

(ert-deftest init/every-module-is-provided ()
 "Every module in `my/modules' provides its feature."
 (dolist (module my/modules)
  (should (featurep module))))

(ert-deftest init/module-list-matches-files ()
 "`my/modules' lists exactly the files in lisp/."
 (should (equal (sort (copy-sequence my/modules) #'string<)
          (sort (my-test/module-files) #'string<))))

(ert-deftest init/modules-load-in-isolation ()
 "Each module loads in a fresh Emacs, declaring its own dependencies."
 :tags '(:slow)
 (dolist (module my/modules)
  (let ((result (my-test/run-emacs
                 ;; As at startup: it says where packages are installed.
                 "-l" (expand-file-name "early-init.el" user-emacs-directory)
                 "-L" (expand-file-name "lisp/" user-emacs-directory)
                 "--eval" (format "(require '%s)" module))))
   (should (equal (list module 0 nil)
            (list module (car result)
             (seq-filter (lambda (line) (string-match-p "warning\\|error" line))
              (split-string (downcase (cdr result)) "\n"))))))))

(provide 'init-test)
;;; init-test.el ends here
