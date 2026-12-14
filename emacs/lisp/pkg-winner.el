;;; pkg-winner.el --- Undo and redo window layouts -*- lexical-binding: t; -*-

;;; Commentary:

;; `winner-mode' is enabled here: the bindings below need it.  It
;; loads the Customize UI, so it waits for the first idle second.

;;; Code:

(require 'core-packages)
(require 'core-keys)

(use-package winner
 :ensure nil
 :defer t
 :init
 (setq winner-boring-buffers-regexp "*Minibuf-")
 (run-with-idle-timer 1 nil #'winner-mode 1)
 :bind
 (("C-u" . winner-undo)
  ("C-S-u" . winner-redo)
  ("C-z" . winner-redo)
  :map my/leader-map
  ("u" . winner-redo)))

(provide 'pkg-winner)
;;; pkg-winner.el ends here
