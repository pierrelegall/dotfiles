;;; pkg-magit-test.el --- Git porcelain -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-magit', `pkg-magit-todos' and `pkg-diff-hl', on a
;; temporary Git repository.

;;; Code:

(require 'test-helper)
(require 'magit)

(defun my-test/magit-goto-section (type)
 "Move point to the first section of TYPE."
 (goto-char (point-min))
 (while (not (eq (oref (magit-current-section) type) type))
  (magit-section-forward)))

(ert-deftest magit/status-replaces-current-window ()
 "Magit status takes the selected window."
 (my-test/with-magit-status
  (should (eq (window-buffer (selected-window)) (current-buffer)))
  (should (derived-mode-p 'magit-status-mode))))

(ert-deftest magit/toggle-fold-items ()
 "Folding toggles every item of the section at point."
 (my-test/with-magit-status
  (my-test/magit-goto-section 'unstaged)
  (forward-line 1)
  (let ((items (oref (my/magit-top-section) children)))
   (should (= (length items) 2))
   (mapc #'magit-section-show items)
   (my/magit-toggle-fold-items)
   (should (seq-every-p (lambda (item) (oref item hidden)) items))
   (my/magit-toggle-fold-items)
   (should-not (seq-some #'my/magit-any-folded-p items)))))

(ert-deftest magit/status-section-order ()
 "Status shows staged, unstaged, untracked, then TODOs; no commits."
 (ert-with-temp-directory root
  (let ((default-directory root)
        (process-environment
         (append '("GIT_AUTHOR_NAME=t" "GIT_AUTHOR_EMAIL=t@t"
                   "GIT_COMMITTER_NAME=t" "GIT_COMMITTER_EMAIL=t@t")
          process-environment)))
   (dolist (file '("staged.txt" "unstaged.txt"))
    (write-region "one\n" nil file))
   (call-process "git" nil nil nil "init" "-q")
   (call-process "git" nil nil nil "add" ".")
   (call-process "git" nil nil nil "commit" "-q" "-m" "init")
   (dolist (file '("staged.txt" "unstaged.txt" "untracked.txt"))
    (write-region "two\n" nil file))
   (call-process "git" nil nil nil "add" "staged.txt")
   (save-window-excursion
    (magit-status-setup-buffer root)
    (unwind-protect
     (should (equal (seq-remove (lambda (type) (memq type '(branch error)))
                     (mapcar (lambda (section) (oref section type))
                      (oref magit-root-section children)))
              '(staged unstaged untracked)))
     (kill-buffer)))))
 ;; TODOs come last, once scanned.
 (should (eq (car (last magit-status-sections-hook)) #'magit-todos--insert-todos)))

(ert-deftest magit/search-skips-folded-sections ()
 "Isearch only matches visible text in Magit status."
 (my-test/with-magit-status
  (should-not search-invisible)
  (should (eq isearch-filter-predicate #'isearch-filter-visible))))

(ert-deftest magit/settings ()
 "Quiet highlighting, short headers, project switching opens status."
 (should-not magit-section-highlight-current)
 (should-not magit-diff-refine-hunk)
 (should (eq magit-format-file-function #'magit-format-file-nerd-icons))
 (should (equal magit-status-headers-hook
          '(magit-insert-error-header
            magit-insert-diff-filter-header
            magit-insert-head-branch-header)))
 (should (eq project-switch-commands #'magit-project-status))
 (should (commandp #'magit-project-status)))

(ert-deftest magit/bindings ()
 "Status on the leader, folding and section keys in Magit."
 (should (eq (keymap-lookup global-map "C-t v") #'magit-status-here))
 (should (eq (keymap-lookup global-map "C-t V") #'my/magit-status-fold-all))
 (should (eq (keymap-lookup magit-mode-map "C-S-i") #'my/magit-toggle-fold-items))
 (should (eq (keymap-lookup magit-status-mode-map "i") #'magit-section-toggle)))

(ert-deftest magit/move-between-top-sections ()
 "C-S-n and C-S-p move from one top-level section to the next."
 (should (eq (keymap-lookup magit-status-mode-map "C-S-n") #'my/magit-section-forward-top))
 (should (eq (keymap-lookup magit-status-mode-map "C-S-p") #'my/magit-section-backward-top))
 (my-test/with-magit-status
  (let ((tops (oref magit-root-section children)))
   (goto-char (point-min))
   (my/magit-section-forward-top)
   (should (eq (magit-current-section) (nth 1 tops)))
   ;; From inside a section: back to its start, then to the previous one.
   (forward-line 1)
   (my/magit-section-backward-top)
   (should (eq (magit-current-section) (nth 1 tops)))
   (my/magit-section-backward-top)
   (should (eq (magit-current-section) (nth 0 tops)))
   (should-error (my/magit-section-backward-top) :type 'user-error))))

(ert-deftest magit-todos/on-with-magit ()
 "TODO items show in Magit status once Magit is loaded."
 (should magit-todos-mode))

(ert-deftest magit-todos/visit-replaces-current-window ()
 "Visiting a TODO item shows its file in the status window."
 (should (eq (keymap-lookup magit-todos-item-section-map "<remap> <magit-visit-thing>")
          #'my/magit-todos-visit-item))
 (my-test/with-magit-status
  (delete-other-windows)
  (let ((status (current-buffer))
        (file (expand-file-name "a.txt")))
   (cl-letf (((symbol-function 'magit-current-section)
              (lambda ()
               (let ((section (magit-section)))
                (oset section value
                 (make-magit-todos-item :filename file :position 1))
                section))))
    (my/magit-todos-visit-item))
   (unwind-protect
    (progn
     (should (one-window-p))
     (should (equal (buffer-file-name (window-buffer)) file)))
    (kill-buffer (window-buffer))
    (set-buffer status)))))

(ert-deftest diff-hl/modes-and-bindings ()
 "Fringe marks update as you type; hunk motion is on C-S-n and C-S-p."
 (ert-with-temp-file file
  (kill-buffer (find-file-noselect file)))
 (should global-diff-hl-mode)
 (should diff-hl-flydiff-mode)
 (should (memq #'diff-hl-magit-post-refresh magit-post-refresh-hook))
 (should (advice-member-p #'my/recenter-after 'diff-hl-next-hunk))
 (should (eq (keymap-lookup global-map "C-S-n") #'diff-hl-next-hunk)))

(provide 'pkg-magit-test)
;;; pkg-magit-test.el ends here
