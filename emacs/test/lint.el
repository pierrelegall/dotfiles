;;; lint.el --- Byte-compile, checkdoc and indentation checks -*- lexical-binding: t; -*-

;;; Commentary:

;; Run with:
;;   emacs -Q --batch --init-directory=DIR -l test/lint.el
;; With FIX=1 in the environment, re-indent files instead of failing.
;;
;; Indentation follows the nearest .dir-locals.el, as when editing.

;;; Code:

(require 'bytecomp)
(require 'checkdoc)

(defconst my-lint/root user-emacs-directory
 "Root of the configuration.")

(defvar my-lint/fix (getenv "FIX")
 "When non-nil, fix indentation instead of reporting it.")

(defvar my-lint/failures 0
 "Number of problems found.")

(defun my-lint/report (file format-string &rest args)
 "Report a problem in FILE, described by FORMAT-STRING and ARGS."
 (setq my-lint/failures (1+ my-lint/failures))
 (message "%s: %s" (file-relative-name file my-lint/root)
  (apply #'format format-string args)))

(defun my-lint/files (directory)
 "Return the Emacs Lisp files in DIRECTORY, relative to the root."
 (directory-files (expand-file-name directory my-lint/root) t "\\.el\\'"))

(defconst my-lint/config-files
 (append
  (list (expand-file-name "early-init.el" my-lint/root)
   (expand-file-name "init.el" my-lint/root))
  (my-lint/files "lisp/"))
 "Configuration files: compiled, checkdoc'd and indentation-checked.")

(defconst my-lint/test-files (my-lint/files "test/")
 "Test files: indentation-checked.")

;;;; Indentation

(defun my-lint/first-difference (a b)
 "Return the first line number where strings A and B differ."
 (let ((lines-a (split-string a "\n"))
       (lines-b (split-string b "\n"))
       (line 1))
  (while (and lines-a (equal (car lines-a) (car lines-b)))
   (setq lines-a (cdr lines-a))
   (setq lines-b (cdr lines-b))
   (setq line (1+ line)))
  line))

(defun my-lint/check-indentation (file)
 "Check that FILE is indented as `indent-region' would indent it."
 (let ((buffer (find-file-noselect file)))
  (unwind-protect
   (with-current-buffer buffer
    (unless (eql lisp-indent-offset 1)
     (my-lint/report file "lisp-indent-offset is %S, .dir-locals.el not applied"
      lisp-indent-offset))
    (let ((original (buffer-string)))
     (let ((inhibit-message t))
      (indent-region (point-min) (point-max)))
     (unless (equal original (buffer-string))
      (if my-lint/fix
       (progn
        (save-buffer)
        (message "%s: re-indented" (file-relative-name file my-lint/root)))
       (my-lint/report file "line %d is not indented"
        (my-lint/first-difference original (buffer-string)))))
     (set-buffer-modified-p nil)))
   (kill-buffer buffer))))

;;;; Byte-compilation

(defvar package-user-dir)

(defun my-lint/package-directories ()
 "Return the directories of the installed packages.
early-init.el sets where they are installed."
 (load (expand-file-name "early-init.el" my-lint/root) nil t)
 (seq-filter #'file-directory-p
  (directory-files package-user-dir t "\\`[^.]")))

(defun my-lint/check-compilation (file)
 "Byte-compile FILE in a fresh Emacs, treating warnings as errors.
A fresh Emacs per file keeps a file from relying on libraries that
compiling another file happened to load.

Like the native compiler, which compiles in the background with the
packages on `load-path' but none of their autoloads: an empty
`user-emacs-directory' leaves `package-activate-all' nothing to load."
 (let* ((output (make-temp-file "lint" nil ".elc"))
        (empty-dir (make-temp-file "lint-home" t))
        (form `(progn
                (setq byte-compile-error-on-warn t)
                (setq byte-compile-dest-file-function (lambda (_) ,output))
                (kill-emacs (if (byte-compile-file ,file) 0 1)))))
  (unwind-protect
   (with-temp-buffer
    (unless (zerop (apply #'call-process
                    (expand-file-name invocation-name invocation-directory)
                    nil t nil
                    `("-Q" "--batch"
                      ,(concat "--init-directory=" empty-dir)
                      "-l" ,(expand-file-name "test/isolate.el" my-lint/root)
                      "-L" ,(expand-file-name "lisp/" my-lint/root)
                      ,@(mapcan (lambda (dir) (list "-L" dir))
                         (my-lint/package-directories))
                      "--eval" ,(prin1-to-string form))))
     (message "%s" (string-trim (buffer-string)))
     (my-lint/report file "does not byte-compile cleanly")))
   (delete-file output)
   (delete-directory empty-dir t))))

;;;; Checkdoc

(defun my-lint/check-documentation (file)
 "Run checkdoc on FILE."
 (let ((problems nil))
  (with-current-buffer (find-file-noselect file)
   (let ((checkdoc-create-error-function
          (lambda (text start _end &optional _unfixable)
           (push (format "line %d: %s" (line-number-at-pos start) text)
            problems)
           nil))
         (checkdoc-autofix-flag 'never)
         (inhibit-message t))
    (checkdoc-current-buffer t))
   (kill-buffer))
  (dolist (problem (nreverse problems))
   (my-lint/report file "%s" problem))))

;;;; Main

(add-to-list 'load-path (expand-file-name "lisp/" my-lint/root))
(add-to-list 'load-path (expand-file-name "test/" my-lint/root))

(dolist (file (append my-lint/config-files my-lint/test-files))
 (my-lint/check-indentation file))

(unless my-lint/fix
 (dolist (file my-lint/config-files)
  (my-lint/check-compilation file)
  (my-lint/check-documentation file)))

(message "Lint: %d problem(s)" my-lint/failures)
(kill-emacs (if (zerop my-lint/failures) 0 1))

;;; lint.el ends here
