;;; doomport-vc.el --- Doom's :emacs vc -*- lexical-binding: t; -*-

;;; Commentary:

;; A file's history: C-x v g (`vc-annotate'), then p and n step to the
;; previous and next revision.  M-x my/browse-at-remote opens the line,
;; or the region's lines, on GitHub or GitLab.

;;; Code:

(require 'core-packages)

(defun my/remote-web-url (remote)
 "Return the web address of the Git REMOTE address, without \".git\"."
 (let ((url (string-trim remote)))
  (setq url (replace-regexp-in-string "\\.git\\'" "" url))
  (cond
   ((string-match "\\`[a-z+]+://\\(?:[^@/]*@\\)?\\([^/:]+\\)\\(?::[0-9]+\\)?/\\(.*\\)" url)
    (format "https://%s/%s" (match-string 1 url) (match-string 2 url)))
   ((string-match "\\`\\(?:[^@]*@\\)?\\([^:]+\\):\\(.*\\)" url)
    (format "https://%s/%s" (match-string 1 url) (match-string 2 url)))
   (t url))))

(defun my/remote-line-url (remote revision file start end)
 "Return the web address of lines START to END of FILE at REVISION.
REMOTE is the Git remote address.  GitLab addresses use its layout,
any other host GitHub's."
 (let* ((web (my/remote-web-url remote))
        (gitlab (string-search "gitlab" web)))
  (concat web (if gitlab "/-/blob/" "/blob/") revision "/" file
   "#L" (number-to-string start)
   (cond
    ((= start end) "")
    (gitlab (format "-%d" end))
    (t (format "-L%d" end))))))

(defun my/browse-at-remote ()
 "Open the current line, or the region's lines, on the Git forge."
 (interactive)
 (let* ((file (or buffer-file-name (user-error "Buffer is not visiting a file")))
        (default-directory (file-name-directory file))
        (git (lambda (&rest args) (car (apply #'process-lines "git" args))))
        (root (funcall git "rev-parse" "--show-toplevel"))
        (start (line-number-at-pos (if (use-region-p) (region-beginning) (point))))
        (end (line-number-at-pos (if (use-region-p) (max (region-beginning) (1- (region-end))) (point)))))
  (browse-url
   (my/remote-line-url (funcall git "remote" "get-url" "origin")
    (funcall git "rev-parse" "HEAD")
    (file-relative-name (file-truename file) (file-truename root))
    start end))))

(provide 'doomport-vc)
;;; doomport-vc.el ends here
