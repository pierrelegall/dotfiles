;;; doomport-test.el --- Behaviour ported from Doom Emacs -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for the `doomport-*' modules.

;;; Code:

(require 'test-helper)

(defun my-test/runs-once-on (hook function)
 "Return non-nil when FUNCTION waits on HOOK through `my/call-once-on'.
In a test run, HOOK may already have run and called it."
 (or (memq (intern (format "my/once--%s--%s" hook function)) (symbol-value hook))
  (fboundp (intern (format "my/once--%s--%s" hook function)))))

;;;; Core

(ert-deftest doomport/core-defaults ()
 "Doom's core defaults are set."
 (should use-short-answers)
 (should (eq ring-bell-function #'ignore))
 (should-not create-lockfiles)
 (should (default-value 'require-final-newline))
 (my/doomport-start-modes)
 (should (bound-and-true-p savehist-mode))
 (should (bound-and-true-p save-place-mode))
 (should (bound-and-true-p delete-selection-mode))
 (should (bound-and-true-p global-so-long-mode))
 (should (eql (default-value 'fill-column) 80)))

(ert-deftest doomport/auto-save-files-stay-out-of-projects ()
 "Auto-save files go to the state directory."
 (let ((name (with-temp-buffer
              (setq buffer-file-name "/some/project/file.ex")
              (make-auto-save-file-name))))
  (should (string-prefix-p (expand-file-name "auto-save/" my/state-directory)
           name))))

(ert-deftest doomport/server-starts-when-idle ()
 "The server is started from an idle timer."
 (should (seq-find (lambda (timer) (eq (timer--function timer) #'my/server-start))
          timer-idle-list)))

;;;; Default

(ert-deftest doomport/beginning-of-line-toggles ()
 "C-a goes to the indentation, then to the line start, then back."
 (my-test/with-text "  foo|"
  (my/backward-to-bol-or-indent)
  (should (equal (my-test/text-with-point) "  |foo"))
  (my/backward-to-bol-or-indent)
  (should (equal (my-test/text-with-point) "|  foo"))
  (my/backward-to-bol-or-indent)
  (should (equal (my-test/text-with-point) "  |foo"))))

(ert-deftest doomport/end-of-line-skips-comments ()
 "C-e goes to the end of the code, then to the line end."
 (with-temp-buffer
  (emacs-lisp-mode)
  (insert "(foo) ; note")
  (goto-char (point-min))
  (my/forward-to-last-non-comment-or-eol)
  (should (equal (my-test/text-with-point) "(foo)| ; note"))
  (my/forward-to-last-non-comment-or-eol)
  (should (equal (my-test/text-with-point) "(foo) ; note|"))))

(ert-deftest doomport/end-of-line-on-a-comment-line ()
 "C-e on a line holding only a comment goes to the line end."
 (with-temp-buffer
  (emacs-lisp-mode)
  (insert ";; note")
  (goto-char (point-min))
  (my/forward-to-last-non-comment-or-eol)
  (should (eolp))))

(defmacro my-test/on-wrapped-line (&rest body)
 "Run BODY in a text buffer whose one long line wraps on screen.
Point is on the second screen line, 5 characters in."
 `(with-temp-buffer
   (save-window-excursion
    (switch-to-buffer (current-buffer))
    (delete-other-windows)
    (text-mode)
    (visual-line-mode 1)
    (insert (mapconcat #'identity (make-list 60 "word") " ") "\n")
    (goto-char (point-min))
    (vertical-motion 1)
    (forward-char 5)
    ,@body)))

(ert-deftest doomport/line-keys-follow-screen-lines ()
 "With visual-line-mode, C-a and C-e stay on the screen line."
 (my-test/on-wrapped-line
  (let ((start (save-excursion (beginning-of-visual-line) (point)))
        (end (save-excursion (end-of-visual-line) (point))))
   (should (< (point-min) start))
   (should (< end (1- (point-max))))
   (my/forward-to-last-non-comment-or-eol)
   (should (= (point) end))
   (my/backward-to-bol-or-indent)
   (should (= (point) start)))))

(ert-deftest doomport/default-keys ()
 "C-a and C-e are the smart versions; key hints start on the first key."
 (should (eq (key-binding (kbd "C-a")) #'my/backward-to-bol-or-indent))
 (should (eq (key-binding (kbd "C-e")) #'my/forward-to-last-non-comment-or-eol))
 (should (my-test/runs-once-on 'pre-command-hook #'which-key-mode)))

;;;; Completion

(ert-deftest doomport/consult-replaces-built-in-commands ()
 "Buffer switching, line jumps and yank-pop go through consult."
 (should (eq (key-binding [remap switch-to-buffer]) #'consult-buffer))
 (should (eq (command-remapping #'goto-line) #'consult-goto-line))
 (should (eq (command-remapping #'yank-pop) #'consult-yank-pop)))

(ert-deftest doomport/grep-results-are-editable ()
 "C-c C-c saves edits made in a grep buffer."
 (require 'grep)
 (should (eq (keymap-lookup grep-edit-mode-map "C-c C-c") #'grep-edit-save-changes)))

;;;; Undo

(ert-deftest doomport/undo-is-linear ()
 "Undo never redoes; M-_ redoes."
 (should (eq (command-remapping #'undo) #'undo-only))
 (should (eq (key-binding (kbd "M-_")) #'undo-redo))
 (with-temp-buffer
  (buffer-enable-undo)
  (insert "a")
  (undo-boundary)
  (insert "b")
  (undo-boundary)
  (let ((last-command nil)) (undo-only))
  (undo-boundary)
  (let ((last-command 'undo-only)) (undo-only))
  (should (equal (buffer-string) ""))
  (undo-boundary)
  (let ((last-command 'undo-only)) (undo-redo))
  (should (equal (buffer-string) "a"))))

;;;; Version control

(ert-deftest doomport/remote-web-url ()
 "SSH and HTTPS remotes become web addresses."
 (should (equal (my/remote-web-url "git@github.com:me/repo.git\n")
          "https://github.com/me/repo"))
 (should (equal (my/remote-web-url "ssh://git@gitlab.com:2222/group/sub/repo.git")
          "https://gitlab.com/group/sub/repo"))
 (should (equal (my/remote-web-url "https://user@github.com/me/repo")
          "https://github.com/me/repo")))

(ert-deftest doomport/remote-line-url ()
 "Lines are addressed the way GitHub and GitLab expect."
 (should (equal (my/remote-line-url "git@github.com:me/repo.git" "abc" "lib/a.ex" 3 3)
          "https://github.com/me/repo/blob/abc/lib/a.ex#L3"))
 (should (equal (my/remote-line-url "git@github.com:me/repo.git" "abc" "lib/a.ex" 3 7)
          "https://github.com/me/repo/blob/abc/lib/a.ex#L3-L7"))
 (should (equal (my/remote-line-url "git@gitlab.com:me/repo.git" "abc" "lib/a.ex" 3 7)
          "https://gitlab.com/me/repo/-/blob/abc/lib/a.ex#L3-7")))

(ert-deftest doomport/browse-at-remote-in-a-repository ()
 "The current line of a committed file opens on its forge."
 (skip-unless (executable-find "git"))
 (let* ((dir (make-temp-file "my-test-repo" t))
        (default-directory dir)
        (file (expand-file-name "a.txt" dir))
        opened)
  (unwind-protect
   (progn
    (dolist (args '(("init" "-q") ("remote" "add" "origin" "git@github.com:me/repo.git")))
     (apply #'process-lines "git" args))
    (write-region "one\ntwo\n" nil file nil 'silent)
    (process-lines "git" "add" "a.txt")
    (process-lines "git" "-c" "user.name=t" "-c" "user.email=t@t" "commit" "-qm" "init")
    (with-current-buffer (find-file-noselect file)
     (unwind-protect
      (cl-letf (((symbol-function 'browse-url) (lambda (url &rest _) (setq opened url))))
       (forward-line 1)
       (my/browse-at-remote))
      (kill-buffer)))
    (should (string-match-p "\\`https://github.com/me/repo/blob/[0-9a-f]\\{40\\}/a.txt#L2\\'"
             opened)))
   (delete-directory dir t))))

;;;; Lookup

(ert-deftest doomport/tags-for-definitions ()
 "Project tags are built for xref from the first visited file on."
 (should (my-test/runs-once-on 'find-file-hook #'etags-regen-mode)))

;;;; Org

(ert-deftest doomport/org-defaults ()
 "Org outlines are indented and RET follows links."
 (require 'org)
 (should org-startup-indented)
 (should org-return-follows-link))

;;;; Emacs Lisp

(ert-deftest doomport/emacs-lisp-is-checked ()
 "Emacs Lisp buffers run flymake."
 (should (memq #'flymake-mode emacs-lisp-mode-hook)))

(provide 'doomport-test)
;;; doomport-test.el ends here
