;;; pkg-ghostel-test.el --- Terminal emulator -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-ghostel'.  No terminal is started: that needs the
;; native module.

;;; Code:

(require 'test-helper)
(require 'ghostel)

(ert-deftest ghostel/settings ()
 "Terminals run fish and are named after their title."
 (should (equal ghostel-shell "/usr/bin/fish"))
 (should-not ghostel-detect-password-prompts)
 (should (equal (funcall ghostel-buffer-name-function "vim") "Term: vim"))
 (should-not (funcall ghostel-buffer-name-function nil)))

(ert-deftest ghostel/delete-forward-word-sends-meta-d ()
 "C-S-d sends M-d, which deletes the next word in the shell."
 (let (sent)
  (cl-letf (((symbol-function 'ghostel-send-key)
             (lambda (&rest args) (setq sent args))))
   (my/ghostel-delete-forward-word))
  (should (equal sent '("d" "meta")))))

(ert-deftest ghostel/backspace-word-sends-meta-backspace ()
 "C-S-h sends M-backspace, which deletes the previous word in the shell."
 (let (sent)
  (cl-letf (((symbol-function 'ghostel-send-key)
             (lambda (&rest args) (setq sent args))))
   (my/ghostel-backspace-word))
  (should (equal sent '("backspace" "meta")))))

(ert-deftest ghostel/kill-idle-buffers ()
 "Idle terminals are killed, busy ones and other buffers stay."
 (let ((idle (generate-new-buffer "idle"))
       (busy (generate-new-buffer "busy"))
       (other (generate-new-buffer "other")))
  (unwind-protect
   (progn
    (dolist (buffer (list idle busy))
     (with-current-buffer buffer
      (setq-local major-mode 'ghostel-mode)
      (setq-local ghostel--command-running (eq buffer busy))))
    (my/ghostel-kill-idle-buffers)
    (should-not (buffer-live-p idle))
    (should (buffer-live-p busy))
    (should (buffer-live-p other)))
   (mapc (lambda (buffer) (when (buffer-live-p buffer) (kill-buffer buffer)))
    (list idle busy other)))))

(ert-deftest ghostel/bindings ()
 "Terminals from the leader, the dashboard and Magit; Emacs keys win."
 (should (eq (keymap-lookup global-map "C-t o t") #'ghostel-new))
 (should (eq (keymap-lookup global-map "C-t o T") #'ghostel-project-new))
 (should (eq (keymap-lookup global-map "C-t y") #'ghostel-list-buffers))
 (should (eq (keymap-lookup my/dashboard-mode-map "t") #'ghostel-new))
 (should (eq (keymap-lookup ghostel-semi-char-mode-map "C-S-h")
          #'my/ghostel-backspace-word))
 (should (eq (keymap-lookup ghostel-semi-char-mode-map "C-S-d")
          #'my/ghostel-delete-forward-word))
 (should (eq (keymap-lookup ghostel-semi-char-mode-map "C-j") #'woman))
 (should-not (keymap-lookup ghostel-semi-char-mode-map "C-o"))
 (require 'magit)
 (should (eq (keymap-lookup magit-mode-map "t") #'ghostel-new)))

(ert-deftest ghostel/keys-in-a-terminal-buffer ()
 "In a terminal, the leader and window keys reach Emacs; others the shell."
 (let ((buffer (generate-new-buffer "*my-test-ghostel*")))
  (unwind-protect
   (with-current-buffer buffer
    (ghostel-mode)
    (pcase-dolist (`(,key . ,command)
                   '(("C-t v" . magit-status-here)
                     ("C-t t" . consult-buffer)
                     ("C-t SPC" . execute-extended-command)
                     ("C-o" . other-window)
                     ("C-v" . my/scroll-up-lines)
                     ("C-q" . my/kill-this-buffer)
                     ("C-j" . woman)
                     ("C-." . ghostel-copy-mode)
                     ("C-S-h" . my/ghostel-backspace-word)
                     ("C-S-d" . my/ghostel-delete-forward-word)
                     ("C-a" . ghostel--send-event)
                     ("C-w" . ghostel--send-event)))
     (should (equal (cons key (key-binding (kbd key)))
              (cons key command)))))
   (kill-buffer buffer))))

(provide 'pkg-ghostel-test)
;;; pkg-ghostel-test.el ends here
