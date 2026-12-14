;;; pkg-magit.el --- Git porcelain -*- lexical-binding: t; -*-

;;; Commentary:

;; Magit in the current window, quiet highlighting, a short status
;; header, and commands to fold and move through the status buffer.

;;; Code:

(require 'core-packages)
(require 'core-keys)
(require 'pkg-nerd-icons)

(declare-function magit-project-status "magit-extras")

(declare-function magit-format-file-nerd-icons "magit-diff")
(declare-function magit-current-section "magit-section")
(declare-function magit-section-show "magit-section")
(declare-function magit-section-hide "magit-section")
(declare-function magit-section-show-children "magit-section")
(declare-function magit-section-show-level-2-all "magit-section")
(declare-function magit-status-setup-buffer "magit-status")
(declare-function magit-section-goto "magit-section")
(defvar magit-root-section)

(defun my/magit-display-buffer (buffer)
 "Display Magit BUFFER in the selected window."
 (display-buffer buffer '(display-buffer-same-window)))

(defun my/magit-visible-only-search ()
 "Make isearch skip folded sections."
 (setq-local search-invisible nil)
 (setq-local isearch-filter-predicate #'isearch-filter-visible))

(defun my/magit-status-fold-all ()
 "Open Magit status with all sections folded."
 (interactive)
 (magit-status-setup-buffer)
 (magit-section-show-level-2-all))

(declare-function slot-value "eieio")

(defun my/magit-slot (section slot)
 "Return SLOT of the Magit SECTION.
Taking SLOT as an argument keeps the compiler from checking slot
names, which would need Magit loaded while compiling."
 (slot-value section slot))

(defun my/magit-top-section ()
 "Return the top-level section containing point."
 (let ((section (magit-current-section)))
  (while (and (my/magit-slot section 'parent) (my/magit-slot (my/magit-slot section 'parent) 'parent))
   (setq section (my/magit-slot section 'parent)))
  section))

(defun my/magit-any-folded-p (section)
 "Return non-nil if SECTION or one of its descendants is folded."
 (or (my/magit-slot section 'hidden)
  (seq-some #'my/magit-any-folded-p (my/magit-slot section 'children))))

(defun my/magit-toggle-fold-items ()
 "Toggle all items of the top-level section containing point.
If any item is folded, unfold all fully; else fold each item.
Then recenter."
 (interactive)
 (let* ((section (my/magit-top-section))
        (items (my/magit-slot section 'children)))
  (unless items
   (user-error "Section has no items"))
  (magit-section-show section)
  (if (seq-some #'my/magit-any-folded-p items)
   (dolist (item items)
    (magit-section-show item)
    (magit-section-show-children item))
   (mapc #'magit-section-hide items))
  (when (eq (window-buffer) (current-buffer))
   (recenter))))

(defun my/magit-top-sections ()
 "Return the top-level sections of the current Magit buffer."
 (my/magit-slot magit-root-section 'children))

(defun my/magit-section-forward-top ()
 "Move to the next top-level section, such as Staged changes."
 (interactive)
 (let ((next (cadr (memq (my/magit-top-section) (my/magit-top-sections)))))
  (unless next
   (user-error "No next section"))
  (magit-section-goto next)))

(defun my/magit-section-backward-top ()
 "Move to the start of the top-level section containing point.
At its start already, move to the previous top-level section."
 (interactive)
 (let ((section (my/magit-top-section)))
  (if (> (point) (my/magit-slot section 'start))
   (magit-section-goto section)
   (let ((previous (cadr (memq section (reverse (my/magit-top-sections))))))
    (unless previous
     (user-error "No previous section"))
    (magit-section-goto previous)))))

(use-package magit
 :ensure t
 :hook
 (magit-status-mode . my/magit-visible-only-search)
 :init
 (setq magit-process-popup-time 3)
 (setq magit-format-file-function #'magit-format-file-nerd-icons)
 (setq magit-diff-visit-prefer-worktree t)
 (setq magit-process-connection-type nil)
 (setq magit-section-highlight-current nil)
 (setq magit-section-highlight-selection nil)
 (setq magit-region-highlight-hook nil)
 (setq magit-verbose-messages t)
 (setq magit-diff-refine-hunk nil)
 (setq magit-commit-show-diff nil)
 (setq magit-display-buffer-function #'my/magit-display-buffer)
 ;; Staged, unstaged, untracked, then TODOs (`magit-todos' adds its
 ;; section at the bottom).  No stashes or commit sections.  A merge,
 ;; rebase or bisect in progress still shows above the changes.
 (setq magit-status-sections-hook
  '(magit-insert-status-headers
    magit-insert-merge-log
    magit-insert-rebase-sequence
    magit-insert-am-sequence
    magit-insert-sequencer-sequence
    magit-insert-bisect-output
    magit-insert-bisect-rest
    magit-insert-bisect-log
    magit-insert-staged-changes
    magit-insert-unstaged-changes
    magit-insert-untracked-files))
 (setq magit-status-headers-hook
  '(magit-insert-error-header
    magit-insert-diff-filter-header
    magit-insert-head-branch-header))
 ;; Switching project opens its status.
 (setq project-switch-commands #'magit-project-status)
 :bind
 (:map my/leader-map
  ("v" . magit-status-here)
  ("V" . my/magit-status-fold-all)
  :map magit-mode-map
  ("C-S-i" . my/magit-toggle-fold-items)
  ("v" . my/magit-status-fold-all)
  :map magit-status-mode-map
  ("C-S-n" . my/magit-section-forward-top)
  ("C-S-p" . my/magit-section-backward-top)
  ("i" . magit-section-toggle)
  ("I" . magit-gitignore)))

(provide 'pkg-magit)
;;; pkg-magit.el ends here
