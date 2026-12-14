;;; core-commands-test.el --- Tests for personal commands -*- lexical-binding: t; -*-

;;; Commentary:

;; Unit tests for `core-commands'.

;;; Code:

(require 'test-helper)
(require 'core-commands)

;;;; Moving lines

(ert-deftest commands/move-line-up ()
 "The current line swaps with the one above, point follows it."
 (my-test/with-text "one\ntwo\nth|ree\n"
  (my/move-line-up)
  (should (equal (buffer-string) "one\nthree\ntwo\n"))
  (should (equal (thing-at-point 'line t) "three\n"))))

(ert-deftest commands/move-line-down ()
 "The current line swaps with the one below, point follows it."
 (my-test/with-text "o|ne\ntwo\nthree\n"
  (my/move-line-down)
  (should (equal (buffer-string) "two\none\nthree\n"))
  (should (equal (thing-at-point 'line t) "one\n"))))

(ert-deftest commands/move-line-up-and-down-round-trip ()
 "Moving a line up then down restores the buffer."
 (my-test/with-text "one\ntw|o\nthree\n"
  (my/move-line-up)
  (my/move-line-down)
  (should (equal (buffer-string) "one\ntwo\nthree\n"))))

(ert-deftest commands/move-line-up-at-first-line ()
 "Moving the first line up leaves the buffer unchanged."
 (my-test/with-text "o|ne\ntwo\n"
  (ignore-errors (my/move-line-up))
  (should (equal (buffer-string) "one\ntwo\n"))))

(ert-deftest commands/move-line-down-at-last-line ()
 "Moving the last line down leaves the buffer unchanged."
 (my-test/with-text "one\ntw|o\n"
  (ignore-errors (my/move-line-down))
  (should (equal (buffer-string) "one\ntwo\n"))))

;;;; Deleting

(ert-deftest commands/delete-backward-word-spares-kill-ring ()
 "Deleting a word backward does not touch the kill ring."
 (let ((kill-ring '("kept")))
  (my-test/with-text "hello world|"
   (my/delete-backward-word 1)
   (should (equal (buffer-string) "hello "))
   (should (equal kill-ring '("kept"))))))

(ert-deftest commands/backspace-runs-local-backspace ()
 "`my/backspace' deletes the character before point."
 (my-test/with-text "abc|"
  (my/backspace)
  (should (equal (buffer-string) "ab"))))

(ert-deftest commands/insert-tab ()
 "`my/insert-tab' inserts a literal tab."
 (my-test/with-text "a|b"
  (let ((indent-tabs-mode nil))
   (my/insert-tab))
  (should (equal (buffer-string) "a\tb"))))

(ert-deftest commands/delete-forward-word-spares-kill-ring ()
 "Deleting a word forward does not touch the kill ring."
 (let ((kill-ring '("kept")))
  (my-test/with-text "|hello world"
   (my/delete-forward-word 1)
   (should (equal (buffer-string) " world"))
   (should (equal kill-ring '("kept"))))))

;;;; Buffers and windows

(ert-deftest commands/kill-other-buffers-keeps-current ()
 "Every other buffer is killed, the current one stays."
 (let* ((current (generate-new-buffer "current"))
        (other (generate-new-buffer "other")))
  (unwind-protect
   (cl-letf (((symbol-function 'buffer-list)
              (lambda (&rest _) (list current other))))
    (with-current-buffer current
     (my/kill-other-buffers))
    (should (buffer-live-p current))
    (should-not (buffer-live-p other)))
   (kill-buffer current))))

(ert-deftest commands/switch-to-minibuffer-without-minibuffer ()
 "Switching to an inactive minibuffer signals an error."
 (should-error (my/switch-to-minibuffer)))

;;;; File references

(ert-deftest commands/format-file-context-reference ()
 "References name a line or a range of lines."
 (should (equal (my/format-file-context-reference "src/a.el" 3)
          "@src/a.el#3"))
 (should (equal (my/format-file-context-reference "src/a.el" 3 7)
          "@src/a.el#3-7")))

(defmacro my-test/with-project-file (relative-path text &rest body)
 "Run BODY visiting RELATIVE-PATH holding TEXT in a temporary project."
 (declare (indent 2))
 `(ert-with-temp-directory root
   (let* ((project-vc-extra-root-markers '(".project-root"))
          (file (expand-file-name ,relative-path root))
          (kill-ring nil))
    (write-region "" nil (expand-file-name ".project-root" root))
    (make-directory (file-name-directory file) t)
    (write-region ,text nil file)
    (let ((buffer (find-file-noselect file)))
     (unwind-protect
      (with-current-buffer buffer ,@body)
      (kill-buffer buffer))))))

(ert-deftest commands/copy-file-context-reference-line ()
 "Without a region, the reference names the line at point."
 (my-test/with-project-file "src/a.el" "one\ntwo\nthree\n"
  (forward-line 1)
  (my/copy-file-context-reference)
  (should (equal (car kill-ring) "@src/a.el#2"))))

(ert-deftest commands/copy-file-context-reference-region ()
 "With a region, the reference names its first and last lines."
 (my-test/with-project-file "src/a.el" "one\ntwo\nthree\nfour\n"
  (transient-mark-mode 1)
  (forward-line 1)
  (push-mark (point) t t)
  (forward-line 1)
  (end-of-line)
  (my/copy-file-context-reference)
  (should (equal (car kill-ring) "@src/a.el#2-3"))))

(ert-deftest commands/copy-file-context-reference-whole-lines ()
 "Selected whole lines are named without the line after them."
 (my-test/with-project-file "src/a.el" "one\ntwo\nthree\nfour\n"
  (transient-mark-mode 1)
  (forward-line 1)
  (push-mark (point) t t)
  (forward-line 2)
  (my/copy-file-context-reference)
  (should (equal (car kill-ring) "@src/a.el#2-3"))
  (forward-line -1)
  (my/copy-file-context-reference)
  (should (equal (car kill-ring) "@src/a.el#2"))))

(ert-deftest commands/copy-file-context-reference-no-file ()
 "Outside a file, nothing is copied."
 (let ((kill-ring nil))
  (with-temp-buffer
   (my/copy-file-context-reference)
   (should-not kill-ring))))

(provide 'core-commands-test)
;;; core-commands-test.el ends here
