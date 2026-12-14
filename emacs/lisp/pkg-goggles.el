;;; pkg-goggles.el --- Pulse edited regions -*- lexical-binding: t; -*-

;;; Commentary:

;; Yanked, killed and changed text pulses briefly.

;;; Code:

(require 'core-packages)

(use-package goggles
 :ensure t
 :hook
 ((prog-mode text-mode) . goggles-mode)
 :init
 (setq-default goggles-pulse t))

(provide 'pkg-goggles)
;;; pkg-goggles.el ends here
