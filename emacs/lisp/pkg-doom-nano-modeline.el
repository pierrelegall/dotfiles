;;; pkg-doom-nano-modeline.el --- Minimal modeline, at the top -*- lexical-binding: t; -*-

;;; Commentary:

;; The modeline is drawn in the header line, without the Evil state
;; (Evil is not used).  In Magit status it shows the repository and
;; the branch.

;;; Code:

(require 'core-packages)
(require 'pkg-doom-themes)

(declare-function doom-nano-modeline-mode "doom-nano-modeline-core")

(my/vc-package 'doom-nano-modeline "https://github.com/ronisbr/doom-nano-modeline")

(declare-function doom-nano-modeline--render "doom-nano-modeline-core")
(declare-function magit-get-current-branch "magit-git")

(defun my/doom-nano-modeline-hide-evil (args)
 "Return ARGS of `doom-nano-modeline--render', hiding the Evil state.
The modeline otherwise reads `evil-state', and fails without Evil."
 (list (nth 0 args) (nth 1 args) t))

(defun my/doom-nano-modeline-magit-status ()
 "Render the modeline in `magit-status-mode': repository and branch."
 (doom-nano-modeline--render
  `(("Magit:" . nil)
    (" " . nil)
    (,(file-name-nondirectory
       (directory-file-name
        (file-name-directory default-directory))) . nil)
    (" " . nil)
    (,(concat "[#" (magit-get-current-branch) "]") . nil))
  nil
  t))

(use-package doom-nano-modeline
 :demand t
 :init
 (setq doom-nano-modeline-top-padding 0)
 (setq doom-nano-modeline-bottom-padding 0)
 (setq doom-nano-modeline-position 'top)
 :config
 (advice-add 'doom-nano-modeline--render :filter-args
  #'my/doom-nano-modeline-hide-evil)
 (advice-add 'doom-nano-modeline--magit-status-mode :override
  #'my/doom-nano-modeline-magit-status)
 (doom-nano-modeline-mode 1))

(provide 'pkg-doom-nano-modeline)
;;; pkg-doom-nano-modeline.el ends here
