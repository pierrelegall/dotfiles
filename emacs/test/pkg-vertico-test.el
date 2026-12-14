;;; pkg-vertico-test.el --- Vertical minibuffer completion -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-vertico'.

;;; Code:

(require 'test-helper)

(ert-deftest vertico/modes-are-on ()
 "Vertico runs in a regular buffer."
 (should vertico-mode)
 (should vertico-buffer-mode))

(ert-deftest vertico/sessions-are-recorded ()
 "Minibuffer sessions are saved, so they can be repeated."
 (should (memq #'vertico-repeat-save minibuffer-setup-hook)))

(ert-deftest vertico/buffer-replaces-current-window ()
 "The Vertico buffer takes the selected window."
 (should (assoc "\\*vertico" display-buffer-alist)))

(ert-deftest vertico/bindings ()
 "Group motion, history, and repeat bindings."
 (should (eq (keymap-lookup vertico-map "C-v") #'vertico-next-group))
 (should (eq (keymap-lookup vertico-map "C-S-p") #'previous-history-element))
 (should (eq (keymap-lookup minibuffer-mode-map "C-s") #'vertico-next))
 (should (eq (keymap-lookup minibuffer-mode-map "C-r") #'vertico-previous))
 (should (eq (keymap-lookup global-map "C-t r") #'vertico-repeat))
 (should (eq (keymap-lookup global-map "C-t _") #'vertico-repeat-select)))

(provide 'pkg-vertico-test)
;;; pkg-vertico-test.el ends here
