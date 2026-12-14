;;; pkg-code-test.el --- Language server, documentation, tooling -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-eglot', `pkg-eldoc', `pkg-editorconfig' and
;; `pkg-mise'.

;;; Code:

(require 'test-helper)
(require 'eglot)

(ert-deftest eglot/settings ()
 "Changes go out quickly; events are not logged."
 (should (eql eglot-send-changes-idle-time 0.25))
 (should (equal eglot-events-buffer-config '(:size 0 :format full)))
 (should (eq (symbol-function 'jsonrpc--log-event) #'ignore)))

(ert-deftest eglot/no-inlay-hints ()
 "Managed buffers turn inlay hints off."
 (should (memq #'my/eglot-disable-inlay-hints eglot-managed-mode-hook)))

(ert-deftest eglot/code-actions-on-C-. ()
 "Code actions are on \\`C-.'."
 (should (eq (keymap-lookup global-map "C-.") #'eglot-code-actions)))

(ert-deftest eldoc/on-demand ()
 "Eldoc only shows documentation when asked."
 (should-not global-eldoc-mode)
 (should (eql eldoc-idle-delay most-positive-fixnum))
 (should eldoc-echo-area-prefer-doc-buffer))

(ert-deftest editorconfig/on ()
 "Files follow .editorconfig."
 (should editorconfig-mode))

(ert-deftest editorconfig/applies-to-files ()
 "A visited file takes its indentation from .editorconfig."
 (ert-with-temp-directory root
  (write-region "root = true\n[*.txt]\nindent_style = tab\ntab_width = 7\n"
   nil (expand-file-name ".editorconfig" root))
  (let ((buffer (find-file-noselect (expand-file-name "a.txt" root))))
   (unwind-protect
    (with-current-buffer buffer
     (should (eql tab-width 7))
     (should indent-tabs-mode))
    (kill-buffer buffer)))))

(ert-deftest mise/on-from-the-first-file ()
 "Buffers get their environment from mise, from the first file on."
 (ert-with-temp-file file
  (kill-buffer (find-file-noselect file)))
 (should global-mise-mode))

(ert-deftest mise/on-after-startup ()
 "Mise turns on when Emacs is first idle, even without files."
 (should (seq-find (lambda (timer) (eq (timer--function timer) #'my/mise-enable))
          timer-idle-list)))

(provide 'pkg-code-test)
;;; pkg-code-test.el ends here
