;;; pkg-pulsar.el --- Pulse the line after big moves -*- lexical-binding: t; -*-

;;; Commentary:

;; A short pulse marks where point lands after jumps and scrolls.

;;; Code:

(require 'core-packages)

(declare-function pulsar-global-mode "pulsar")

(use-package pulsar
 :ensure t
 :defer t
 :init
 (setq pulsar-delay 0.08)
 (setq pulsar-iterations 6)
 (setq pulsar-face 'pulsar-green)
 (setq pulsar-region-face 'pulsar-yellow)
 (setq pulsar-highlight-face 'pulsar-magenta)
 ;; Nothing to pulse before the first command.
 (my/call-once-on 'post-command-hook #'pulsar-global-mode))

(provide 'pkg-pulsar)
;;; pkg-pulsar.el ends here
