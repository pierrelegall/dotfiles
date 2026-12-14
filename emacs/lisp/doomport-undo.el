;;; doomport-undo.el --- Doom's :emacs undo -*- lexical-binding: t; -*-

;;; Commentary:

;; Linear undo and redo: undo never redoes, redo is M-_.  Bigger
;; undo history.  (Persistent undo was not wanted.)

;;; Code:

(require 'core-packages)

(setq undo-limit 400000)
(setq undo-strong-limit 3000000)
(setq undo-outer-limit 48000000)

(bind-keys
 ([remap undo] . undo-only)
 ("C-_" . undo-only)
 ("M-_" . undo-redo))

(provide 'doomport-undo)
;;; doomport-undo.el ends here
