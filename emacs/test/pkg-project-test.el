;;; pkg-project-test.el --- Projects -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-project'.

;;; Code:

(require 'test-helper)

(defmacro my-test/in-project (&rest body)
 "Run BODY with `root' bound to a temporary project directory."
 `(ert-with-temp-directory root
   (let ((project-vc-extra-root-markers '(".project-root")))
    (write-region "" nil (expand-file-name ".project-root" root))
    ,@body)))

(ert-deftest project/buffer-named-relative-to-root ()
 "A project file's buffer is named after its path in the project."
 (my-test/in-project
  (let ((file (expand-file-name "src/main.el" root)))
   (make-directory (file-name-directory file) t)
   (write-region "" nil file)
   (let ((buffer (find-file-noselect file)))
    (unwind-protect
     (should (equal (buffer-name buffer) "src/main.el"))
     (kill-buffer buffer))))))

(ert-deftest project/buffer-outside-project-keeps-name ()
 "A file outside any project keeps its usual buffer name."
 (ert-with-temp-file file
  :suffix ".txt"
  (let ((buffer (find-file-noselect file)))
   (unwind-protect
    (should (equal (buffer-name buffer) (file-name-nondirectory file)))
    (kill-buffer buffer)))))

(ert-deftest project/open-notes ()
 "Project notes live in .notes.org at the project root."
 (my-test/in-project
  (let ((default-directory root))
   (my/project-open-notes)
   (unwind-protect
    (should (equal buffer-file-name (expand-file-name ".notes.org" root)))
    (kill-buffer)))))

(ert-deftest project/bindings ()
 "Project commands are on leader p."
 (should (eq (keymap-lookup global-map "C-t p f") #'project-find-file))
 (should (eq (keymap-lookup global-map "C-t p d") #'project-dired))
 (should (eq (keymap-lookup global-map "C-t p n") #'my/project-open-notes)))

(provide 'pkg-project-test)
;;; pkg-project-test.el ends here
