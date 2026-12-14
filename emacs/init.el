;;; init.el --- Entry point: load modules in order -*- lexical-binding: t; -*-

;;; Commentary:

;; Every module lives in lisp/ and `provide's a feature named after
;; its file.  `core-*' modules hold settings that belong to no package,
;; `pkg-*' modules configure one package each, `lang-*' modules
;; configure one language each, `doomport-*' modules bring back what
;; one Doom Emacs module gave.

;;; Code:

(defconst my/lisp-directory (expand-file-name "lisp/" user-emacs-directory)
 "Directory holding the configuration's modules.")

(add-to-list 'load-path my/lisp-directory)

(defvar my/strict-loading (getenv "MY_EMACS_STRICT")
 "When non-nil, an error in a module stops loading.
Otherwise the error is reported as a warning and the remaining
modules still load.")

(defconst my/modules
 '(core-packages
   core-defaults
   core-ui
   core-windows
   core-commands
   core-keys
   core-dashboard
   pkg-autorevert
   pkg-winner
   pkg-tramp
   pkg-doom-themes
   pkg-doom-nano-modeline
   pkg-spacious-padding
   pkg-pulsar
   pkg-goggles
   pkg-ultra-scroll
   pkg-olivetti
   pkg-rainbow-delimiters
   pkg-rotate
   pkg-hl-todo
   pkg-eros
   pkg-project
   pkg-nerd-icons
   pkg-isearch
   pkg-isearch-dabbrev
   pkg-expreg
   pkg-dired
   pkg-dired-subtree
   pkg-nerd-icons-dired
   pkg-magit
   pkg-magit-todos
   pkg-diff-hl
   pkg-ghostel
   pkg-editorconfig
   pkg-eglot
   pkg-mise
   pkg-eldoc
   pkg-treesit
   pkg-apheleia
   pkg-org
   pkg-markdown-ts-mode
   pkg-markdown-indent-mode
   pkg-notmuch
   pkg-vertico
   pkg-orderless
   pkg-fussy
   pkg-consult
   pkg-corfu
   pkg-nerd-icons-completion
   lang-elixir
   lang-rust
   lang-java
   lang-kotlin
   lang-javascript
   lang-svelte
   lang-erlang
   lang-shell
   lang-fish
   lang-nushell
   lang-web
   lang-json
   lang-yaml
   lang-docker
   lang-toml
   doomport-core
   doomport-default
   doomport-vertico
   doomport-undo
   doomport-vc
   doomport-lookup
   doomport-org
   doomport-data
   doomport-emacs-lisp)
 "Modules to load, in order.")

(defvar my/module-errors nil
 "Alist of (MODULE . ERROR) for modules that failed to load.")

(defun my/require-module (module)
 "Require MODULE from `my/lisp-directory'.
Naming the file skips the `load-path' search: package directories
come first in it.

When installing (see `my/install-packages'), load the source: a
compiled module has no `:ensure' left in it, since `use-package'
runs it at compile time, when `core-packages' makes it do nothing."
 (let ((file (expand-file-name (symbol-name module) my/lisp-directory)))
  (require module
   (if (getenv "MY_EMACS_INSTALL") (concat file ".el") file))))

(defun my/load-module (module)
 "Require MODULE, recording and reporting any error.
See `my/strict-loading'."
 (if my/strict-loading
  (my/require-module module)
  (condition-case err
   (my/require-module module)
   (error
    (push (cons module err) my/module-errors)
    (display-warning 'init
     (format "Module %s failed: %s" module (error-message-string err))
     :error)))))

(mapc #'my/load-module my/modules)

;;; init.el ends here
