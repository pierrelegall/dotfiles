;;; core-dashboard-test.el --- Startup screen -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `core-dashboard'.

;;; Code:

(require 'test-helper)
(require 'core-dashboard)

(defmacro my-test/with-dashboard (&rest body)
 "Run BODY in the dashboard, shown in a single window."
 `(save-window-excursion
   (delete-other-windows)
   (let ((buffer (my/dashboard)))
    (unwind-protect
     (with-current-buffer buffer ,@body)
     (kill-buffer buffer)))))

(ert-deftest dashboard/is-the-startup-buffer ()
 "Emacs starts on the dashboard."
 (should (eq initial-buffer-choice #'my/dashboard)))

(ert-deftest dashboard/shows-the-banner ()
 "Every banner line is in the buffer, read-only."
 (my-test/with-dashboard
  (should (derived-mode-p 'my/dashboard-mode))
  (should buffer-read-only)
  (dolist (line my/dashboard-banner)
   (should (string-search line (buffer-string))))))

(ert-deftest dashboard/banner-is-centered ()
 "The banner is centered horizontally and vertically."
 (my-test/with-dashboard
  (let* ((lines (split-string (buffer-string) "\n"))
         (first (seq-position lines (car my/dashboard-banner)
                 (lambda (line banner) (string-suffix-p banner line))))
         (start (save-excursion
                 (goto-char (point-min))
                 (forward-line first)
                 (point))))
   (should (= first (/ (- (window-body-height) (length my/dashboard-banner)) 2)))
   ;; Centered by the display engine, whatever the window margins.
   (should (equal (get-text-property start 'display)
            '(space :align-to (- center 15.0)))))))

(ert-deftest dashboard/redraws-on-revert ()
 "Reverting the dashboard redraws the banner."
 (my-test/with-dashboard
  (let ((inhibit-read-only t))
   (erase-buffer))
  (revert-buffer)
  (should (string-search (car my/dashboard-banner) (buffer-string)))))

(ert-deftest dashboard/has-no-cursor ()
 "The dashboard shows no cursor; other buffers keep theirs."
 (with-current-buffer (my/dashboard)
  (should-not cursor-type))
 (with-temp-buffer
  (should cursor-type)))

(ert-deftest dashboard/shortcuts ()
 "One-key shortcuts open notes, buffers, files, projects and recent files."
 (should (eq (keymap-lookup my/dashboard-mode-map "a" nil t) #'my/open-notes-actions))
 (should (eq (keymap-lookup my/dashboard-mode-map "b" nil t) #'switch-to-buffer))
 (should (eq (keymap-lookup my/dashboard-mode-map "f" nil t) #'find-file))
 (should (eq (keymap-lookup my/dashboard-mode-map "p" nil t) #'project-switch-project))
 (should (eq (keymap-lookup my/dashboard-mode-map "r" nil t) #'recentf-open)))

(provide 'core-dashboard-test)
;;; core-dashboard-test.el ends here
