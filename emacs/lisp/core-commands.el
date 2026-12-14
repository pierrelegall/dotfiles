;;; core-commands.el --- Personal commands that belong to no package -*- lexical-binding: t; -*-

;;; Commentary:

;; Interactive commands bound in `core-keys', and the helpers they
;; share with other modules.

;;; Code:

(require 'project)

;;;; Notes

(defun my/open-notes-actions ()
 "Open my actions notes."
 (interactive)
 (find-file "~/Notes/actions.md"))

(defun my/open-notes-ideas ()
 "Open my ideas notes."
 (interactive)
 (find-file "~/Notes/ideas.md"))

(defun my/open-notes-notes ()
 "Open my general notes."
 (interactive)
 (find-file "~/Notes/notes.md"))

(defun my/open-notes-project-actions ()
 "Open the actions notes of the current project."
 (interactive)
 (if-let* ((project (project-current)))
  (find-file (expand-file-name "_scratchpad/ACTIONS.md" (project-root project)))
  (message "Not in a project")))

;;;; Buffers and windows

(defun my/kill-this-buffer ()
 "Kill the current buffer."
 (interactive)
 (kill-buffer (current-buffer)))

(defun my/kill-other-buffers ()
 "Kill all other buffers."
 (interactive)
 (mapc #'kill-buffer (delq (current-buffer) (buffer-list))))

(defun my/other-window-backward ()
 "Select the previous window."
 (interactive)
 (other-window -1))

(defun my/switch-to-minibuffer ()
 "Switch to the minibuffer window."
 (interactive)
 (if-let* ((window (active-minibuffer-window)))
  (select-window window)
  (error "Minibuffer is not active")))

(defun my/dired-here ()
 "Run Dired in the current directory."
 (interactive)
 (dired default-directory))

;;;; Motion

(defun my/lines-between-cursor-and-window-top ()
 "Return the number of lines between point and the window top."
 (- (line-number-at-pos) (line-number-at-pos (window-start))))

(defun my/lines-between-cursor-and-window-bottom ()
 "Return the number of lines between point and the window bottom."
 (- (line-number-at-pos (window-end)) (line-number-at-pos)))

(defun my/maybe-recenter ()
 "Recenter when point is within 10 lines of the window edges."
 (cond
  ((<= (my/lines-between-cursor-and-window-top) 10)
   (recenter))
  ((<= (my/lines-between-cursor-and-window-bottom) 10)
   (recenter))))

(defun my/pop-to-mark-command ()
 "Pop to the mark, then recenter if near a window edge."
 (interactive)
 (pop-to-mark-command)
 (my/maybe-recenter))

(defun my/scroll-up-lines ()
 "Scroll the text up two lines and move point with it."
 (interactive)
 (scroll-up-command 2)
 (forward-line 2))

(defun my/scroll-down-lines ()
 "Scroll the text down two lines and move point with it."
 (interactive)
 (scroll-down-command 2)
 (forward-line -2))

;;;; Editing

(defun my/move-line-up ()
 "Move the current line up."
 (interactive)
 (when (= (line-beginning-position) (point-min))
  (user-error "Already on the first line"))
 (transpose-lines 1)
 (forward-line -2))

(defun my/move-line-down ()
 "Move the current line down."
 (interactive)
 (when (save-excursion
        (end-of-line)
        (or (eobp) (progn (forward-char) (eobp))))
  (user-error "Already on the last line"))
 (forward-line 1)
 (transpose-lines 1)
 (forward-line -1))

(defun my/delete-backward-word (arg)
 "Delete ARG words backward without saving them to the kill ring."
 (interactive "p")
 (delete-region (point) (progn (backward-word arg) (point))))

(defun my/delete-forward-word (arg)
 "Delete ARG words forward without saving them to the kill ring."
 (interactive "p")
 (delete-region (point) (progn (forward-word arg) (point))))

(defun my/call-key (&rest keys)
 "Call the command bound to the first of KEYS that has a binding."
 (call-interactively
  (seq-some (lambda (key) (key-binding (kbd key))) keys)))

(defun my/backspace ()
 "Run the command bound to backspace in the current buffer."
 (interactive)
 ;; Graphical frames translate <backspace> to DEL unless it is bound.
 (my/call-key "<backspace>" "DEL"))

(defun my/backspace-word ()
 "Run the command bound to C-backspace in the current buffer."
 (interactive)
 (my/call-key "C-<backspace>"))

(defun my/insert-tab ()
 "Insert a tab character at point."
 (interactive)
 (insert "\t"))

;;;; Font size
;;
;; Not `global-text-scale-adjust': it takes its direction from the
;; last key pressed ("-" shrinks, "0" resets), whatever its argument.

(defvar my/font-size-initial-height nil
 "Height of the default face before the first font size change.")

(defun my/font-size-adjust (points)
 "Change the default font size of all frames by POINTS."
 (let ((height (face-attribute 'default :height)))
  (unless my/font-size-initial-height
   (setq my/font-size-initial-height height))
  (set-face-attribute 'default nil :height (max 10 (+ height (* 10 points))))))

(defun my/font-size-increase ()
 "Increase the font size in all buffers by one point."
 (interactive)
 (my/font-size-adjust 1))

(defun my/font-size-decrease ()
 "Decrease the font size in all buffers by one point."
 (interactive)
 (my/font-size-adjust -1))

(defun my/font-size-reset ()
 "Reset the font size in all buffers to its size at startup."
 (interactive)
 (when my/font-size-initial-height
  (set-face-attribute 'default nil :height my/font-size-initial-height)))

;;;; Sharing

(defun my/format-file-context-reference (path start-line &optional end-line)
 "Return a reference to PATH at START-LINE, up to END-LINE if given.
The result looks like \"@PATH#START\" or \"@PATH#START-END\"."
 (if end-line
  (format "@%s#%d-%d" path start-line end-line)
  (format "@%s#%d" path start-line)))

(defun my/copy-file-context-reference ()
 "Copy a reference to the line at point, or to the region.
The path is relative to the project root, or is the file name
outside a project.  A region within one line names that line
only.  See `my/format-file-context-reference'."
 (interactive)
 (if-let* ((file-path (buffer-file-name)))
  (let* ((project (project-current))
         (path (if project
                (file-relative-name file-path (project-root project))
                (file-name-nondirectory file-path)))
         (start-line (line-number-at-pos
                      (if (use-region-p) (region-beginning) (point))))
         ;; A region ending at a line start stops at the line before.
         (end-line (when (use-region-p)
                    (line-number-at-pos (max (region-beginning) (1- (region-end))))))
         (end-line (unless (eql end-line start-line) end-line))
         (context (my/format-file-context-reference path start-line end-line)))
   (kill-new context)
   (message "Copied: %s" context))
  (message "Buffer is not visiting a file")))

;;;; Introspection

(defun my/describe-buffer-local-hooks ()
 "Display all buffer-local hooks in the current buffer."
 (interactive)
 (let ((hooks nil))
  (dolist (var (buffer-local-variables))
   (when (and (consp var)
          (string-match-p "-hook$" (symbol-name (car var))))
    (push var hooks)))
  (if hooks
   (with-output-to-temp-buffer "*Buffer Local Hooks*"
    (princ (format "Buffer-local hooks in %s:\n\n" (buffer-name)))
    (dolist (hook (nreverse hooks))
     (princ (format "%s:\n  %S\n\n" (car hook) (cdr hook)))))
   (message "No buffer-local hooks in %s" (buffer-name)))))

(provide 'core-commands)
;;; core-commands.el ends here
