;;; pkg-project.el --- Projects: commands, notes, buffer names -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in project.el on leader \"p\".  Buffers visiting a project
;; file are named after their path relative to the project root.

;;; Code:

(require 'core-packages)
(require 'core-keys)
(require 'project)

(defun my/project-open-notes ()
 "Open the notes file at the root of the current project."
 (interactive)
 (if-let* ((project (project-current)))
  (find-file (expand-file-name ".notes.org" (project-root project)))
  (message "Not in a project")))

(defun my/project-relative-buffer-name ()
 "Name the current buffer after its path relative to its project root."
 (when-let* ((project (and buffer-file-name (project-current))))
  (ignore-errors
   (rename-buffer
    (file-relative-name buffer-file-name (project-root project))))))

(use-package project
 :ensure nil
 :hook
 (find-file . my/project-relative-buffer-name)
 :init
 ;; The keymap itself: binding its symbol would leave "p" dead.
 (keymap-set my/leader-map "p" project-prefix-map)
 :bind
 (:map project-prefix-map
  ("d" . project-dired)
  ("n" . my/project-open-notes)))

(provide 'pkg-project)
;;; pkg-project.el ends here
