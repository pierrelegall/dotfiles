;;; pkg-writing-test.el --- Org and Markdown -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-org', `pkg-markdown-ts-mode' and
;; `pkg-markdown-indent-mode'.

;;; Code:

(require 'test-helper)
(require 'org)

(defmacro my-test/with-org (text &rest body)
 "Run BODY in an Org buffer holding TEXT, point at \"|\"."
 (declare (indent 1))
 `(my-test/with-text ,text
   (let ((org-startup-folded nil))
    (org-mode))
   ,@body))

;;;; Moving

(ert-deftest org/move-heading-up ()
 "On a heading, the whole subtree moves."
 (my-test/with-org "* a\n* b|\n** b1\n"
  (my/org-move-subtree-or-item-or-line-up)
  (should (equal (buffer-string) "* b\n** b1\n* a\n"))))

(ert-deftest org/move-item-down ()
 "On a list item, the item moves."
 (my-test/with-org "- a|\n- b\n"
  (my/org-move-subtree-or-item-or-line-down)
  (should (equal (buffer-string) "- b\n- a\n"))))

(ert-deftest org/move-line-up ()
 "On plain text, the line moves."
 (my-test/with-org "x\ny|\n"
  (my/org-move-subtree-or-item-or-line-up)
  (should (equal (buffer-string) "y\nx\n"))))

;;;; Cutting

(ert-deftest org/cut-item ()
 "Cutting an item removes it and puts it in the kill ring."
 (let ((kill-ring nil))
  (my-test/with-org "- a\n- b|\n- c\n"
   (my/org-cut-subtree-or-item)
   (should (equal (buffer-string) "- a\n- c\n"))
   (should (equal (car kill-ring) "- b\n")))))

(ert-deftest org/cut-last-item-without-newline ()
 "The last item of a buffer without final newline is cut whole."
 (let ((kill-ring nil))
  (my-test/with-org "- a\n- b|"
   (my/org-cut-subtree-or-item)
   (should (equal (buffer-string) "- a\n"))
   (should (equal (car kill-ring) "- b")))))

(ert-deftest org/cut-subtree ()
 "Cutting a heading removes its whole subtree."
 (let ((kill-ring nil))
  (my-test/with-org "* a\n* b|\n** b1\n* c\n"
   (my/org-cut-subtree-or-item)
   (should (equal (buffer-string) "* a\n* c\n")))))

;;;; Settings and bindings

(ert-deftest org/settings ()
 "Notes in ~/Notes, folded at startup, TODO, WIP! and DONE."
 (should (equal org-directory "~/Notes"))
 (should (eq org-startup-folded t))
 (should (equal org-todo-keywords
          '((sequence "TODO(t)" "WIP!(w)" "|" "DONE(d)"))))
 (should (equal (alist-get ?A org-priority-faces) "#E05A5A"))
 (should (memq #'hl-line-mode org-agenda-mode-hook)))

(ert-deftest org/bindings ()
 "Org keys for cutting, moving, narrowing and previews."
 (should (eq (keymap-lookup org-mode-map "C-c w") #'my/org-cut-subtree-or-item))
 (should (eq (keymap-lookup org-mode-map "C-c f") #'org-toggle-narrow-to-subtree))
 (should (eq (keymap-lookup org-mode-map "C-c i") #'org-link-preview))
 (should (eq (keymap-lookup org-mode-map "C-{")
          #'my/org-move-subtree-or-item-or-line-up))
 (should-not (keymap-lookup org-mode-map "C-c o"))
 (should-not (keymap-lookup org-mode-map "C-,")))

(ert-deftest org/harper-for-grammar ()
 "M-x eglot in Org uses harper-ls."
 (require 'eglot)
 (should (equal (cdr (eglot--lookup-mode 'org-mode)) '("harper-ls" "--stdio"))))

(ert-deftest org/scratch-is-org ()
 "The scratch buffer is an Org buffer."
 (should (eq initial-major-mode 'org-mode)))

;;;; Markdown

(ert-deftest markdown/opens-in-markdown-ts-mode ()
 "Markdown files open in the tree-sitter mode, indented under headings."
 (dolist (name '("a.md" "a.mdx" "a.markdown"))
  (ert-with-temp-directory root
   (let ((buffer (find-file-noselect (expand-file-name name root))))
    (unwind-protect
     (with-current-buffer buffer
      (should (eq major-mode 'markdown-ts-mode))
      (should markdown-indent-mode))
     (kill-buffer buffer))))))

(ert-deftest markdown/settings-and-bindings ()
 "Headings fold at startup; checkbox and section keys."
 (require 'markdown-ts-mode)
 (should (eq markdown-ts-default-folding 'fold-headings))
 (should (eq (keymap-lookup markdown-ts-mode-map "C-c C-c") #'markdown-ts-toggle-checkbox))
 (should (eq (keymap-lookup markdown-ts-mode-map "C-è") #'markdown-ts-move-subtree-down))
 (should (eq (keymap-lookup markdown-ts-mode-map "RET") #'newline)))

(provide 'pkg-writing-test)
;;; pkg-writing-test.el ends here
