;;; lang-rust.el --- Rust -*- lexical-binding: t; -*-

;;; Commentary:

;; Rustic with cargo commands on C-c t, rust-analyzer through Eglot,
;; and rustfmt through apheleia.  Cargo buffers replace the current
;; window.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(defun my/rust-tab-width ()
 "Use a tab width of 2 in Rust buffers."
 (setq tab-width 2))

(use-package rustic
 :ensure t
 :hook
 (rustic-mode . my/eglot-ensure-if-available)
 (rustic-mode . my/rust-tab-width)
 :init
 (setq rustic-lsp-client 'eglot)
 ;; Eglot and formatting are started by this configuration.
 (setq rustic-lsp-setup-p nil)
 (setq rustic-format-on-save nil)
 (dolist (buffer '("\\*cargo-run\\*" "\\*cargo-test\\*"))
  (add-to-list 'display-buffer-alist
   `(,buffer
     (display-buffer-reuse-window display-buffer-same-window)
     (reusable-frames . visible))))
 :bind
 (:map rustic-mode-map
  ("C-c t a" . rustic-cargo-test)
  ("C-c t s" . rustic-cargo-current-test)
  ("C-c t r" . rustic-cargo-test-rerun)
  :map rustic-cargo-run-mode-map
  ("r" . rustic-cargo-run-rerun)
  :map rustic-cargo-test-mode-map
  ("r" . rustic-cargo-test-rerun)
  :map rustic-compilation-mode-map
  ("C-o" . nil)
  ("p" . nil)
  ("n" . nil)
  ("r" . rustic-recompile)))

(provide 'lang-rust)
;;; lang-rust.el ends here
