;;; lang-svelte.el --- Svelte -*- lexical-binding: t; -*-

;;; Commentary:

;; Svelte mode with svelteserver through Eglot when installed.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(defvar eglot-server-programs)

(use-package svelte-mode
 :ensure t
 :hook
 (svelte-mode . my/eglot-ensure-if-available)
 :config
 (with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
   '(svelte-mode . ("svelteserver" "--stdio")))))

(provide 'lang-svelte)
;;; lang-svelte.el ends here
