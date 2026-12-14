;;; pkg-tramp.el --- Remote and privileged file access -*- lexical-binding: t; -*-

;;; Commentary:

;; TRAMP keeps a connection open after the buffer that needed it is
;; gone.  For /sudo:, /doas:, /su: and similar methods that
;; connection is a root shell: opening another file through it, even
;; minutes later, asks no password.  So when the last buffer on such
;; a connection is killed, the connection is closed and its password
;; forgotten, and the next privileged edit asks again.
;;
;; A connection left in use still closes after five idle minutes
;; (the methods' `tramp-session-timeout').

;;; Code:

(require 'core-packages)
(require 'seq)

(declare-function tramp-dissect-file-name "tramp")
(declare-function tramp-cleanup-connection "tramp-cmds")

(defconst my/tramp-privileged-methods
 '("sudo" "sudoedit" "doas" "su" "ksu" "run0" "sg")
 "TRAMP methods that give another user's privileges.")

(defconst my/tramp-internal-buffer-regexp "\\` \\|\\`\\*\\(?:debug \\)?tramp/"
 "Names of buffers that do not count as using a connection.
TRAMP's own buffers, \"*tramp/sudo root@host*\" and its debug
buffer, and hidden buffers, whose names start with a space.")

(defun my/tramp-privileged-connection (buffer)
 "Return the privileged TRAMP connection BUFFER uses, or nil.
The connection is named by its remote prefix, such as
\"/sudo:root@host:\".  BUFFER uses it when its file or its
`default-directory' is on it.  TRAMP's own buffers use none."
 (let ((name (or (buffer-file-name buffer)
              (buffer-local-value 'default-directory buffer))))
  (and (stringp name)
   (not (string-match-p my/tramp-internal-buffer-regexp (buffer-name buffer)))
   (member (file-remote-p name 'method) my/tramp-privileged-methods)
   (file-remote-p name))))

(defun my/tramp-close-unused-privileged-connection ()
 "Close the current buffer's privileged connection if nothing else uses it.
Meant for `kill-buffer-hook'.  The connection's password is
forgotten too."
 (when-let* ((connection (my/tramp-privileged-connection (current-buffer))))
  (unless (seq-some (lambda (buffer)
                     (and (not (eq buffer (current-buffer)))
                      (equal (my/tramp-privileged-connection buffer)
                       connection)))
           (buffer-list))
   (tramp-cleanup-connection (tramp-dissect-file-name connection)))))

(add-hook 'kill-buffer-hook #'my/tramp-close-unused-privileged-connection)

(provide 'pkg-tramp)
;;; pkg-tramp.el ends here
