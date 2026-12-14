;;; startup.el --- Fail when loading the configuration is too slow -*- lexical-binding: t; -*-

;;; Commentary:

;; Run with:
;;   emacs -Q --batch --init-directory=DIR -l test/isolate.el -l test/startup.el
;; BUDGET_MS in the environment sets the budget, 400 ms by default.
;;
;; Loads early-init.el and init.el in RUNS fresh Emacs processes (5 by
;; default) and compares the fastest run to the budget: other programs
;; can only make a run slower, so the fastest one is the closest to
;; the configuration's own cost.  Batch mode: frame creation and the
;; *scratch* buffer are not included.

;;; Code:

(defun my-startup/time-one-run ()
 "Load the configuration in a fresh Emacs and return the time in ms."
 (with-temp-buffer
  (let ((code (call-process
               (expand-file-name invocation-name invocation-directory)
               nil t nil
               "-Q" "--batch"
               (concat "--init-directory=" user-emacs-directory)
               "-l" (expand-file-name "test/isolate.el" user-emacs-directory)
               "--eval"
               (prin1-to-string
                '(let ((start (current-time)))
                  (load (expand-file-name "early-init.el" user-emacs-directory) nil t)
                  (load (expand-file-name "init.el" user-emacs-directory) nil t)
                  (princ (format "\nstartup-ms=%f\n"
                          (* 1000 (float-time (time-since start))))))))))
   (goto-char (point-min))
   (unless (and (zerop code) (re-search-forward "^startup-ms=\\([0-9.]+\\)$" nil t))
    (error "Loading the configuration failed:\n%s" (buffer-string)))
   (string-to-number (match-string 1)))))

(let* ((budget (string-to-number (or (getenv "BUDGET_MS") "400")))
       (runs (string-to-number (or (getenv "RUNS") "5")))
       (times (sort (mapcar (lambda (_) (my-startup/time-one-run))
                     (number-sequence 1 runs))
               #'<))
       (fastest (car times)))
 (message "Startup: %.0f ms fastest of %d runs (%s), budget %d ms"
  fastest runs
  (mapconcat (lambda (time) (format "%.0f" time)) times " ")
  budget)
 (kill-emacs (if (> fastest budget) 1 0)))

;;; startup.el ends here
