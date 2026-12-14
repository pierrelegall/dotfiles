;;; pkg-extras-test.el --- TODO keywords, eval overlay, emoji -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-hl-todo', `pkg-eros' and the emoji font of `core-ui'.

;;; Code:

(require 'test-helper)

(ert-deftest hl-todo/in-code ()
 "TODO keywords are highlighted in code, not in text."
 (with-temp-buffer
  (prog-mode)
  (should hl-todo-mode))
 (with-temp-buffer
  (text-mode)
  (should-not hl-todo-mode)))

(ert-deftest eros/from-the-first-lisp-buffer ()
 "Evaluation results show inline once a Lisp buffer is open."
 (with-temp-buffer
  (emacs-lisp-mode))
 (should eros-mode)
 (should (eq (command-remapping #'eval-last-sexp) #'eros-eval-last-sexp)))

(ert-deftest emoji/colour-font-on-first-graphical-frame ()
 "Emoji use Noto Color Emoji, set up once a graphical frame exists."
 (should (memq #'my/setup-emoji-font after-make-frame-functions))
 (let (calls)
  (cl-letf (((symbol-function 'display-graphic-p) (lambda (&rest _) t))
            ((symbol-function 'set-fontset-font)
             (lambda (&rest args) (push args calls))))
   (unwind-protect
    (progn
     (my/setup-emoji-font)
     (should (equal (format "%s" (font-get (nth 2 (car calls)) :family))
              "Noto Color Emoji"))
     (should (eq (nth 1 (car calls)) 'emoji))
     (should-not (memq #'my/setup-emoji-font after-make-frame-functions)))
    (add-hook 'after-make-frame-functions #'my/setup-emoji-font)))))

(provide 'pkg-extras-test)
;;; pkg-extras-test.el ends here
