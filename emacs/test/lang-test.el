;;; lang-test.el --- Languages: modes, servers, formatters -*- lexical-binding: t; -*-

;;; Commentary:

;; One table drives the checks: for each sample file name, the major
;; mode it opens in, and whether Eglot and apheleia are wired for it.

;;; Code:

(require 'test-helper)
(require 'apheleia)

(defconst my-test/languages
 ;; (FILE MODE FORMATTER)
 '(("a.ex" elixir-ts-mode mix-format)
   ("a.exs" elixir-ts-mode mix-format)
   ("a.heex" heex-ts-mode mix-format)
   ("a.rs" rustic-mode rustfmt)
   ("A.java" java-mode google-java-format)
   ("a.kt" kotlin-mode ktlint)
   ("a.js" js-ts-mode prettier-javascript)
   ("a.ts" typescript-ts-mode prettier-typescript)
   ("a.tsx" tsx-ts-mode prettier-typescript)
   ("a.svelte" svelte-mode prettier-svelte)
   ("a.erl" erlang-mode erlfmt)
   ("a.sh" sh-mode shfmt)
   ("a.fish" fish-mode fish-indent)
   ("a.nu" nushell-ts-mode nil)
   ("a.html" web-mode prettier)
   ("a.json" js-json-mode prettier-json)
   ("a.yml" yaml-mode prettier-yaml)
   ("Dockerfile" dockerfile-mode dprint)
   ("a.toml" conf-toml-mode taplo)
   ("a.xml" nxml-mode xmllint))
 "Sample files, the mode they open in, and their apheleia formatter.")

(defmacro my-test/visiting (name &rest body)
 "Run BODY in a buffer visiting a new file called NAME."
 (declare (indent 1))
 `(ert-with-temp-directory root
   (let ((buffer (find-file-noselect (expand-file-name ,name root))))
    (unwind-protect
     (with-current-buffer buffer ,@body)
     (kill-buffer buffer)))))

(ert-deftest lang/tree-sitter-modes-enabled ()
 "Tree-sitter modes replace their classic counterparts."
 (should (equal treesit-enabled-modes my/treesit-modes))
 (should (rassq 'elixir-ts-mode major-mode-remap-alist)))

(ert-deftest lang/files-open-in-their-mode ()
 "Each language's files open in the expected major mode."
 (let (wrong)
  (pcase-dolist (`(,file ,mode ,_) my-test/languages)
   (my-test/visiting file
    (unless (eq major-mode mode)
     (push (list file mode major-mode) wrong))))
  (should-not wrong)))

(ert-deftest lang/eglot-starts-in-every-mode ()
 "Every language mode asks Eglot to start when a server exists."
 (let (missing)
  (pcase-dolist (`(,file ,mode ,_) my-test/languages)
   (unless (memq mode '(fish-mode web-mode nxml-mode))
    (unless (memq #'my/eglot-ensure-if-available
             (symbol-value (intern (format "%s-hook" mode))))
     (push (list file mode) missing))))
  (should-not missing)))

(ert-deftest lang/formatter-for-every-mode ()
 "Each language has its apheleia formatter."
 (let (wrong)
  (pcase-dolist (`(,file ,mode ,formatter) my-test/languages)
   (unless (equal (alist-get mode apheleia-mode-alist) formatter)
    (push (list file mode (alist-get mode apheleia-mode-alist)) wrong)))
  (should-not wrong)))

(ert-deftest lang/format-on-save-everywhere ()
 "Format on save is on from the first visited file."
 (my-test/visiting "a.ex"
  (should apheleia-global-mode)
  (should apheleia-mode)))

(ert-deftest lang/eglot-only-with-a-server ()
 "Eglot starts when the server is installed, and is skipped otherwise."
 (cl-letf (((symbol-function 'executable-find)
            (lambda (program &rest _) (equal program "expert"))))
  (with-temp-buffer
   (elixir-ts-mode)
   (should (my/eglot-server-available-p)))
  (with-temp-buffer
   (svelte-mode)
   (should-not (my/eglot-server-available-p)))))

(ert-deftest lang/indent-with-spaces ()
 "Every language indents with spaces, except Makefiles."
 (let (tabs)
  (pcase-dolist (`(,file ,_ ,_) my-test/languages)
   (my-test/visiting file
    (when indent-tabs-mode
     (push file tabs))))
  (should-not tabs))
 (my-test/visiting "Makefile"
  (should indent-tabs-mode)))

(ert-deftest lang/elixir-indents-two-spaces-per-level ()
 "Elixir is indented by 2 spaces per level, never with tabs."
 (my-test/visiting "a.ex"
  (insert "defmodule A do\nx\ndef f do\ny\nif true do\nz\nend\nend\nend\n")
  (indent-region (point-min) (point-max))
  (should (equal (buffer-string)
           (concat "defmodule A do\n"
            "  x\n"
            "  def f do\n"
            "    y\n"
            "    if true do\n"
            "      z\n"
            "    end\n"
            "  end\n"
            "end\n")))))

(ert-deftest lang/elixir-uses-expert ()
 "Elixir buffers use the Expert language server."
 (require 'eglot)
 (should (equal (cdr (eglot--lookup-mode 'elixir-ts-mode))
          '("expert" "--stdio"))))

(ert-deftest lang/elixir-exunit ()
 "ExUnit is on in Elixir buffers, on C-c t."
 (my-test/visiting "a_test.exs"
  (should exunit-mode)
  (should (eq (keymap-lookup exunit-mode-map "C-c t") #'exunit-transient))))

(ert-deftest lang/rust ()
 "Rust buffers use a tab width of 2 and cargo commands on C-c t."
 (my-test/visiting "a.rs"
  (should (eql tab-width 2))
  (should-not rustic-format-on-save)
  (should (eq (keymap-lookup rustic-mode-map "C-c t a") #'rustic-cargo-test))))

(ert-deftest lang/shell-indent ()
 "Shell scripts are indented by 2."
 (should (eql (default-value 'sh-basic-offset) 2)))

(provide 'lang-test)
;;; lang-test.el ends here
