;;; pkg-look-test.el --- Theme, modeline and visual helpers -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for the theme, modeline, padding, pulses, scrolling,
;; olivetti, rainbow delimiters and rotate modules.

;;; Code:

(require 'test-helper)

(ert-deftest look/theme ()
 "doom-homage-black is the only enabled theme."
 (should (equal custom-enabled-themes '(doom-homage-black))))

(ert-deftest look/modeline-on-top ()
 "The modeline is drawn in the header line, without padding."
 (should doom-nano-modeline-mode)
 (should (eq doom-nano-modeline-position 'top))
 (should (eql doom-nano-modeline-top-padding 0)))

(defun my-test/render-header-line ()
 "Evaluate the header line of the current buffer, errors included.
Batch Emacs renders `format-mode-line' as empty text, so the header
line's form is evaluated directly."
 (eval (cadr (car header-line-format)) t))

(ert-deftest look/modeline-in-file-and-terminal-buffers ()
 "The header line renders in files and terminals, without Evil."
 (ert-with-temp-file file
  :suffix ".ex"
  (let ((buffer (find-file-noselect file)))
   (unwind-protect
    (with-current-buffer buffer
     (should (stringp (my-test/render-header-line))))
    (kill-buffer buffer))))
 (require 'ghostel)
 (let ((buffer (generate-new-buffer "*my-test-terminal*")))
  (unwind-protect
   (with-current-buffer buffer
    (ghostel-mode)
    (should (stringp (my-test/render-header-line))))
   (kill-buffer buffer))))

(ert-deftest look/modeline-in-magit-status ()
 "In Magit status the modeline shows the repository and the branch."
 (my-test/with-magit-status
  (let ((line (substring-no-properties (doom-nano-modeline--magit-status-mode))))
   (should (string-search "Magit:" line))
   (should (string-search
            (file-name-nondirectory (directory-file-name default-directory))
            line))
   (should (string-search (concat "[#" (magit-get-current-branch) "]") line)))))

(ert-deftest look/global-modes ()
 "Padding, pulses and smooth scrolling are on everywhere."
 (run-hooks 'post-command-hook)
 (should spacious-padding-mode)
 (should pulsar-global-mode)
 (should ultra-scroll-mode)
 (should (eq pulsar-face 'pulsar-green))
 (should (eql scroll-margin 0)))

(ert-deftest look/modes-in-code ()
 "Code gets rainbow delimiters and edit pulses; text gets pulses."
 (with-temp-buffer
  (prog-mode)
  (should rainbow-delimiters-mode)
  (should goggles-mode))
 (with-temp-buffer
  (text-mode)
  (should goggles-mode)
  (should-not rainbow-delimiters-mode)))

(ert-deftest look/olivetti ()
 "Olivetti centers a 124-column body, in one buffer or all."
 (should (eql (default-value 'olivetti-body-width) 124))
 (should (commandp #'global-olivetti-mode)))

(ert-deftest look/rotate-bindings ()
 "Rotating windows and layouts is on the leader."
 (should (eq (keymap-lookup global-map "C-t l") #'rotate-window))
 (should (eq (keymap-lookup global-map "C-t L") #'rotate-layout)))

(provide 'pkg-look-test)
;;; pkg-look-test.el ends here
