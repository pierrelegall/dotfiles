;;; doomport-vertico.el --- Doom's :completion vertico -*- lexical-binding: t; -*-

;;; Commentary:

;; Consult versions of the usual commands, path-aware deletion in file
;; prompts, and editable grep results.

;;; Code:

(require 'core-packages)

(declare-function consult-xref "consult-xref")
(declare-function consult-bookmark "consult")
(declare-function consult-buffer "consult")
(declare-function consult-buffer-other-frame "consult")
(declare-function consult-buffer-other-window "consult")
(declare-function consult-goto-line "consult")
(declare-function consult-imenu "consult")
(declare-function consult-locate "consult")
(declare-function consult-man "consult")
(declare-function consult-project-buffer "consult")
(declare-function consult-recent-file "consult")
(declare-function consult-theme "consult")
(declare-function consult-yank-pop "consult")
(defvar xref-show-xrefs-function)
(defvar xref-show-definitions-function)

;;;; Consult instead of the built-in commands

(bind-keys
 ([remap switch-to-buffer] . consult-buffer)
 ([remap switch-to-buffer-other-window] . consult-buffer-other-window)
 ([remap switch-to-buffer-other-frame] . consult-buffer-other-frame)
 ([remap project-switch-to-buffer] . consult-project-buffer)
 ([remap bookmark-jump] . consult-bookmark)
 ([remap goto-line] . consult-goto-line)
 ([remap imenu] . consult-imenu)
 ([remap yank-pop] . consult-yank-pop)
 ([remap recentf-open] . consult-recent-file)
 ([remap recentf-open-files] . consult-recent-file)
 ([remap load-theme] . consult-theme)
 ([remap man] . consult-man)
 ([remap locate] . consult-locate))

(with-eval-after-load 'xref
 (setq xref-show-xrefs-function #'consult-xref)
 (setq xref-show-definitions-function #'consult-xref))

;;;; Paths in file prompts

(use-package vertico-directory
 :after vertico
 :hook
 (rfn-eshadow-update-overlay . vertico-directory-tidy)
 :bind
 (:map vertico-map
  ("RET" . vertico-directory-enter)
  ("DEL" . vertico-directory-delete-char)
  ("M-DEL" . vertico-directory-delete-word)))

;;;; Editable search results

;; In a grep buffer, `e' edits the matched lines in place; C-c C-c
;; saves the changes to the files.
(defvar grep-edit-mode-map)
(declare-function grep-edit-save-changes "grep")
(with-eval-after-load 'grep
 (bind-keys :map grep-edit-mode-map ("C-c C-c" . grep-edit-save-changes)))

(provide 'doomport-vertico)
;;; doomport-vertico.el ends here
