;;; core-packages-test.el --- Package setup -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `core-packages'.

;;; Code:

(require 'test-helper)

(defconst my-test/lazy-features
 '(package cus-edit magit magit-section org eglot ghostel notmuch dired
   diff-hl consult corfu apheleia mise winner pulsar rustic
   savehist saveplace so-long delsel which-key etags-regen server)
 "Libraries that must load on first use, never at startup.")

(defun my-test/copy-without-compiled-files ()
 "Return a temporary copy of the configuration without compiled files.
Installed packages and grammars live outside it, in `my/data-directory'."
 (let ((dir (make-temp-file "config-source" t)))
  (make-directory (expand-file-name "lisp" dir))
  (dolist (file (append '("early-init.el" "init.el")
                 (mapcar (lambda (file) (concat "lisp/" file))
                  (directory-files (expand-file-name "lisp" user-emacs-directory)
                   nil "\\.el\\'"))))
   (copy-file (expand-file-name file user-emacs-directory)
    (expand-file-name file dir)))
  (make-symbolic-link (expand-file-name "test" user-emacs-directory)
   (expand-file-name "test" dir))
  dir))

(defun my-test/features-loaded-at-startup (config-dir)
 "Return the `my-test/lazy-features' loaded by starting CONFIG-DIR."
 (let ((user-emacs-directory (file-name-as-directory config-dir)))
  (let ((result (my-test/run-emacs
                 "-l" (expand-file-name "early-init.el" config-dir)
                 "-l" (expand-file-name "init.el" config-dir)
                 "--eval" (format "(princ (format \"\\nloaded=%%S\\n\" (seq-filter #'featurep '%S)))"
                           my-test/lazy-features))))
   (should (equal (car result) 0))
   (should (string-match "^loaded=\\(.*\\)$" (cdr result)))
   (car (read-from-string (match-string 1 (cdr result)))))))

(ert-deftest packages/heavy-libraries-not-loaded-at-startup ()
 "A normal start loads none of `my-test/lazy-features'."
 :tags '(:slow)
 (should-not (my-test/features-loaded-at-startup user-emacs-directory)))

(ert-deftest packages/heavy-libraries-not-loaded-from-source ()
 "Loading the configuration from source loads none of them either.
Source differs from compiled files: `eval-when-compile' runs."
 :tags '(:slow)
 (let ((dir (my-test/copy-without-compiled-files)))
  (unwind-protect
   (should-not (my-test/features-loaded-at-startup dir))
   (delete-directory dir t))))

(ert-deftest packages/no-install-at-startup ()
 "A normal start never installs packages."
 (should (eq use-package-ensure-function #'ignore)))

(defvar my-test-hook nil
 "Hook used to test `my/call-once-on'.")

(ert-deftest packages/call-once-on ()
 "The function runs at the first run of the hook only."
 (setq my-test-hook nil)
 (let ((calls 0))
  (my/call-once-on 'my-test-hook (lambda () (setq calls (1+ calls))))
  (run-hooks 'my-test-hook)
  (run-hooks 'my-test-hook)
  (should (= calls 1))
  (should-not my-test-hook)))

(provide 'core-packages-test)
;;; core-packages-test.el ends here
