;;; doomport-default.el --- Doom's :config default -*- lexical-binding: t; -*-

;;; Commentary:

;; Key hints, and C-a and C-e that know about indentation and
;; comments.

;;; Code:

(require 'core-packages)

(declare-function which-key-mode "which-key")
(declare-function which-key-key-order-alpha "which-key")
(defvar which-key-sort-order)

;;;; Smart line motion

(defun my/visual-line-bounds ()
 "Return (START . END) of the line as displayed.
That is the screen line with `visual-line-mode', the whole line
otherwise."
 (if (bound-and-true-p visual-line-mode)
  (save-excursion
   (cons (progn (beginning-of-visual-line) (point))
    (progn (end-of-visual-line) (point))))
  (cons (line-beginning-position) (line-end-position))))

(defun my/backward-to-bol-or-indent ()
 "Move to the indentation, or to the line start when already there.
With `visual-line-mode', the line is the screen line."
 (interactive)
 (let* ((bol (car (my/visual-line-bounds)))
        (indentation (save-excursion
                      (goto-char bol)
                      (skip-chars-forward " \t" (cdr (my/visual-line-bounds)))
                      (point))))
  (goto-char (if (= (point) indentation) bol indentation))))

(defun my/line-code-end ()
 "Return the end of the code on this line, before comments and blanks.
Return nil when the line holds no code."
 (save-excursion
  (let ((bol (line-beginning-position)))
   (end-of-line)
   (let ((state (syntax-ppss)))
    (when (and (nth 4 state) (>= (nth 8 state) bol))
     (goto-char (nth 8 state))))
   (skip-chars-backward " \t" bol)
   (let ((end (point)))
    (back-to-indentation)
    (when (< (point) end)
     end)))))

(defun my/forward-to-last-non-comment-or-eol ()
 "Move to the end of the code on the line, or to the line end after it.
With `visual-line-mode', the line is the screen line."
 (interactive)
 (let* ((bounds (my/visual-line-bounds))
        (code-end (my/line-code-end)))
  (if (and code-end
       (<= (car bounds) code-end (cdr bounds))
       (/= (point) code-end))
   (goto-char code-end)
   (goto-char (cdr bounds)))))

(bind-keys
 ("C-a" . my/backward-to-bol-or-indent)
 ("C-e" . my/forward-to-last-non-comment-or-eol))

;;;; Key hints

(use-package which-key
 :ensure nil
 :defer t
 :init
 (setq which-key-sort-order #'which-key-key-order-alpha)
 (my/call-once-on 'pre-command-hook #'which-key-mode))

(provide 'doomport-default)
;;; doomport-default.el ends here
