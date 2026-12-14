;;; pkg-eglot.el --- Language server client -*- lexical-binding: t; -*-

;;; Commentary:

;; Built-in Eglot, quick to send changes, without logging or inlay
;; hints.  Diagnostics go to Flymake.  Each lang-* module starts
;; Eglot for its modes, when their server is installed.

;;; Code:

(require 'core-packages)

(declare-function eglot-inlay-hints-mode "eglot")
(declare-function eglot--lookup-mode "eglot")

(defvar my/eglot-before-start-hook nil
 "Hook run before checking whether a language server is installed.
Modules that change the environment of a buffer add to it.")

(defun my/eglot-server-available-p ()
 "Return non-nil if a language server for this buffer is installed."
 (require 'eglot)
 (when-let* ((contact (cdr (eglot--lookup-mode major-mode))))
  (condition-case nil
   (let ((guess (if (functionp contact) (funcall contact nil) contact)))
    (when (and (consp guess) (symbolp (car guess)))
     (setq guess (cdr guess)))
    (and (consp guess)
     (stringp (car guess))
     (executable-find (car guess))))
   (error nil))))

(defun my/eglot-ensure-if-available ()
 "Start Eglot in this buffer if its language server is installed.
For major mode hooks of the lang-* modules."
 (run-hooks 'my/eglot-before-start-hook)
 (when (my/eglot-server-available-p)
  (eglot-ensure)))

(defun my/eglot-disable-inlay-hints ()
 "Turn off inlay hints in the current Eglot buffer."
 (eglot-inlay-hints-mode -1))

(use-package eglot
 :ensure nil
 :defer t
 :init
 (setq eglot-send-changes-idle-time 0.25)
 (setq eglot-events-buffer-config '(:size 0 :format full))
 :hook
 (eglot-managed-mode . my/eglot-disable-inlay-hints)
 :bind
 (("C-." . eglot-code-actions)))

;; No JSON-RPC event logging at all.
(with-eval-after-load 'jsonrpc
 (fset 'jsonrpc--log-event #'ignore))

(provide 'pkg-eglot)
;;; pkg-eglot.el ends here
