;;; pkg-consult-test.el --- Search and navigation -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-consult'.

;;; Code:

(require 'test-helper)
(require 'consult)

(ert-deftest consult/settings ()
 "Ripgrep searches hidden files with context; preview is on demand."
 (should (string-suffix-p " --context=1 --hidden" consult-ripgrep-args))
 (should (equal consult-preview-key "C-."))
 (should-not consult-async-split-style))

(ert-deftest consult/completion-in-region-uses-minibuffer ()
 "With Vertico on, completion in region goes through Consult."
 (should (eq completion-in-region-function #'my/completion-in-region))
 (let ((called nil))
  (cl-letf (((symbol-function 'consult-completion-in-region)
             (lambda (&rest _) (setq called 'consult))))
   (my/completion-in-region 1 1 nil)
   (should (eq called 'consult)))))

(ert-deftest consult/bindings ()
 "Search, imenu, buffers and diagnostics are on the leader."
 (should (eq (keymap-lookup global-map "C-t g") #'consult-ripgrep))
 (should (eq (keymap-lookup global-map "C-t T") #'consult-buffer))
 (should (eq (keymap-lookup global-map "C-t e") #'consult-flymake))
 (should (eq (keymap-lookup global-map "C-S-y") #'consult-yank-from-kill-ring)))

(provide 'pkg-consult-test)
;;; pkg-consult-test.el ends here
