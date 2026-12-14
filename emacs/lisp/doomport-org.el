;;; doomport-org.el --- Doom's :lang org -*- lexical-binding: t; -*-

;;; Commentary:

;; Indented outlines, fontified quotes, and RET following links.

;;; Code:

(require 'core-packages)
(require 'pkg-org)

(defvar org-startup-indented)
(defvar org-return-follows-link)
(defvar org-fontify-quote-and-verse-blocks)

(use-package org
 :ensure nil
 :defer t
 :init
 (setq org-startup-indented t)
 (setq org-return-follows-link t)
 (setq org-fontify-quote-and-verse-blocks t))

(provide 'doomport-org)
;;; doomport-org.el ends here
