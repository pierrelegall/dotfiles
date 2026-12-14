;;; pkg-dired-test.el --- Directory editor -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-dired', `pkg-dired-subtree' and `pkg-nerd-icons-dired'.

;;; Code:

(require 'test-helper)
(require 'dired)

(defmacro my-test/with-dired (&rest body)
 "Run BODY in Dired on a temporary directory holding sub/ and a.txt."
 `(ert-with-temp-directory root
   (make-directory (expand-file-name "sub" root))
   (write-region "" nil (expand-file-name "sub/inner.txt" root))
   (write-region "" nil (expand-file-name "a.txt" root))
   (let ((buffer (dired-noselect root)))
    (unwind-protect
     (with-current-buffer buffer ,@body)
     (kill-buffer buffer)))))

(ert-deftest dired/modes ()
 "Details hidden, . and .. omitted, current line highlighted, icons."
 (my-test/with-dired
  (should dired-omit-mode)
  (should dired-hide-details-mode)
  (should hl-line-mode)
  (should nerd-icons-dired-mode)
  (should-not (re-search-forward " \\.\\.?$" nil t))
  (goto-char (point-min))
  (should (search-forward "a.txt" nil t))))

(ert-deftest dired/abbreviates-header ()
 "The header shows the abbreviated directory."
 (with-temp-buffer
  (insert "  /home/someone/projects:\n  total 0\n")
  (let ((abbreviated-home-dir "\\`/home/someone\\(/\\|\\'\\)"))
   (my/dired-abbreviate-header))
  (goto-char (point-min))
  (should (equal (buffer-substring (point-min) (line-end-position))
           "  ~/projects:"))))

(ert-deftest dired/subtree-expands-in-place ()
 "TAB on a directory shows its files below it."
 (my-test/with-dired
  (goto-char (point-min))
  (search-forward "sub")
  (dired-subtree-cycle)
  (goto-char (point-min))
  (should (search-forward "inner.txt" nil t))))

(ert-deftest dired/bindings ()
 "Navigation keys, subtree cycling, and the global C-o."
 (should (eq (keymap-lookup dired-mode-map "<") #'dired-up-directory))
 (should (eq (keymap-lookup dired-mode-map ">") #'dired-find-file))
 (should (eq (keymap-lookup dired-mode-map "b") #'dired-prev-subdir))
 (should (eq (keymap-lookup dired-mode-map "TAB") #'dired-subtree-cycle))
 (should-not (keymap-lookup dired-mode-map "C-o")))

(ert-deftest dired/subtree-faces-unspecified ()
 "Subtrees take no background colour."
 (should (eq (face-attribute 'dired-subtree-depth-1-face :background)
          'unspecified)))

(provide 'pkg-dired-test)
;;; pkg-dired-test.el ends here
