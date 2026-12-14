;;; run-tests.el --- Load the configuration, then run every test -*- lexical-binding: t; -*-

;;; Commentary:

;; Run with:
;;   emacs -Q --batch --init-directory=DIR -l test/run-tests.el
;; The configuration is loaded once, as at startup, while recording
;; warnings.  Then every test/*-test.el file runs against it.
;; Set the SELECTOR environment variable to run a subset: a regexp on
;; test names, or an ERT selector form such as (not (tag :slow)).

;;; Code:

(require 'ert)

(defvar my-test/warnings nil
 "Warnings displayed while loading the configuration.")

(defun my-test/record-warning (type message &rest _)
 "Record the warning of TYPE with MESSAGE."
 (push (cons type message) my-test/warnings))

(defconst my-test/dir (file-name-directory (or load-file-name buffer-file-name))
 "Directory holding the tests.")

(advice-add 'display-warning :before #'my-test/record-warning)
(load (expand-file-name "early-init.el" user-emacs-directory) nil 'nomessage)
(load (expand-file-name "init.el" user-emacs-directory) nil 'nomessage)
(advice-remove 'display-warning #'my-test/record-warning)

;; Never prompt for tree-sitter grammars during tests.
(setq treesit-auto-install-grammar 'never)

(add-to-list 'load-path my-test/dir)
(require 'test-helper)
(dolist (file (directory-files my-test/dir t "-test\\.el\\'"))
 (load file nil 'nomessage))

(ert-run-tests-batch-and-exit
 (let ((selector (getenv "SELECTOR")))
  (cond
   ((or (null selector) (string-empty-p selector)) t)
   ((string-prefix-p "(" selector) (car (read-from-string selector)))
   (t selector))))

;;; run-tests.el ends here
