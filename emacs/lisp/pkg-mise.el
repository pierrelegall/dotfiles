;;; pkg-mise.el --- Tool versions from mise -*- lexical-binding: t; -*-

;;; Commentary:

;; Each buffer gets the environment mise defines for its directory,
;; so language servers and tools run at the project's versions.
;;
;; Turning mise on runs the mise program for every buffer, so it waits
;; for the first visited file, or for a moment of idle after startup.
;; Eglot connects after the command visiting a file, so with mise's
;; environment.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(defvar global-mise-mode)
(declare-function global-mise-mode "mise")

(defun my/mise-enable ()
 "Turn on `global-mise-mode', unless it is already on."
 (unless global-mise-mode
  (global-mise-mode 1)))

;; Language servers are looked up in the environment mise defines.
(add-hook 'my/eglot-before-start-hook #'my/mise-enable)

(use-package mise
 :ensure t
 :defer t
 :init
 (my/call-once-on 'find-file-hook #'my/mise-enable)
 (run-with-idle-timer 1 nil #'my/mise-enable))

(provide 'pkg-mise)
;;; pkg-mise.el ends here
