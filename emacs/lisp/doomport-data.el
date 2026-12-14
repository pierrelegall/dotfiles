;;; doomport-data.el --- Doom's :lang data -*- lexical-binding: t; -*-

;;; Commentary:

;; XML that closes tags as you type.  (CSV support needs a package.)

;;; Code:

(require 'core-packages)

(defvar nxml-slash-auto-complete-flag)
(defvar nxml-auto-insert-xml-declaration-flag)

(use-package nxml-mode
 :ensure nil
 :defer t
 :init
 (setq nxml-slash-auto-complete-flag t)
 (setq nxml-auto-insert-xml-declaration-flag t))

(provide 'doomport-data)
;;; doomport-data.el ends here
