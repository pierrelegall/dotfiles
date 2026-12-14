;;; pkg-doom-themes.el --- Theme -*- lexical-binding: t; -*-

;;; Commentary:

;; doom-homage-black, with the Org extension once Org loads.

;;; Code:

(require 'core-packages)

(declare-function doom-themes-org-config "doom-themes-ext-org")

(use-package doom-themes
 :ensure t
 :demand t
 :init
 (setq doom-themes-enable-bold t)
 (setq doom-themes-enable-italic t)
 :config
 (load-theme 'doom-homage-black t)
 (with-eval-after-load 'org
  (doom-themes-org-config)))

(provide 'pkg-doom-themes)
;;; pkg-doom-themes.el ends here
