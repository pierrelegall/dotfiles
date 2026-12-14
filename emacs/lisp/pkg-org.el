;;; pkg-org.el --- Org: notes, lists and agenda -*- lexical-binding: t; -*-

;;; Commentary:

;; Notes in ~/Notes, folded at startup, with a TODO, WIP!, DONE
;; workflow.  C-{ and C-è move the heading, item or line at point;
;; C-c w cuts the heading or item at point.

;;; Code:

(require 'core-packages)
(require 'core-commands)

(defvar org-plantuml-exec-mode)
(defvar org-plantuml-executable-path)
(defvar org-indent-indentation-per-level)
(defvar org-agenda-skip-deadline-if-done)
(defvar eglot-server-programs)
(declare-function org-at-heading-p "org")
(declare-function org-at-item-p "org-list")
(declare-function org-move-subtree-up "org")
(declare-function org-move-subtree-down "org")
(declare-function org-move-item-up "org-list")
(declare-function org-move-item-down "org-list")
(declare-function org-cut-subtree "org")
(declare-function org-list-struct "org-list")
(declare-function org-list-get-item-begin "org-list")
(declare-function org-list-get-item-end "org-list")

(defun my/org-move-subtree-or-item-or-line-up ()
 "Move the heading, list item or line at point up."
 (interactive)
 (cond
  ((org-at-heading-p) (org-move-subtree-up))
  ((org-at-item-p) (org-move-item-up))
  (t (my/move-line-up))))

(defun my/org-move-subtree-or-item-or-line-down ()
 "Move the heading, list item or line at point down."
 (interactive)
 (cond
  ((org-at-heading-p) (org-move-subtree-down))
  ((org-at-item-p) (org-move-item-down))
  (t (my/move-line-down))))

(defun my/org-cut-item ()
 "Cut the list item at point."
 (interactive)
 (when (org-at-item-p)
  (let* ((struct (org-list-struct))
         (item-begin (org-list-get-item-begin))
         (item-end (org-list-get-item-end item-begin struct)))
   (kill-region item-begin item-end))))

(defun my/org-cut-subtree-or-item ()
 "Cut the subtree or list item at point."
 (interactive)
 (cond
  ((org-at-heading-p) (org-cut-subtree))
  ((org-at-item-p) (my/org-cut-item))
  (t (message "Should be called on a subtree or an item"))))

(use-package org
 :ensure nil
 :defer t
 :init
 (setq org-directory "~/Notes")
 (setq org-cycle-include-plain-lists 'integrate)
 (setq org-table-convert-region-max-lines 9999)
 (setq org-indent-indentation-per-level 1)
 (setq org-agenda-skip-deadline-if-done t)
 (setq org-startup-folded t)
 (setq org-hide-block-startup nil)
 (setq org-plantuml-exec-mode 'plantuml)
 (setq org-plantuml-executable-path "/usr/bin/plantuml")
 (setq org-priority-faces
  '((?A . "#E05A5A")
    (?B . "#AB5353")
    (?C . "#6D3434")))
 (setq org-todo-keywords
  '((sequence "TODO(t)" "WIP!(w)" "|" "DONE(d)")))
 (setq org-todo-keyword-faces
  '(("TODO" . log-edit-summary)
    ("WIP!" . mode-line)
    ("DONE" . org-done)))
 :hook
 (org-agenda-mode . hl-line-mode)
 :config
 ;; Grammar checking with M-x eglot.
 (with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
   '(org-mode . ("harper-ls" "--stdio"))))
 :bind
 (:map org-mode-map
  ("C-c w" . my/org-cut-subtree-or-item)
  ("C-c t" . org-todo)
  ("C-c f" . org-toggle-narrow-to-subtree)
  ("C-c p" . org-priority)
  ("C-c i" . org-link-preview)
  ("C-c >" . org-do-demote)
  ("C-c C->" . org-demote-subtree)
  ("C-c <" . org-do-promote)
  ("C-c C-<" . org-promote-subtree)
  ("C-c a" . org-archive-subtree)
  ("C-{" . my/org-move-subtree-or-item-or-line-up)
  ("C-è" . my/org-move-subtree-or-item-or-line-down)
  ("C-," . nil)))

(provide 'pkg-org)
;;; pkg-org.el ends here
