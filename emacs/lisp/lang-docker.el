;;; lang-docker.el --- Dockerfiles and containers -*- lexical-binding: t; -*-

;;; Commentary:

;; Dockerfile mode with docker-langserver through Eglot when
;; installed, and M-x docker to manage containers and images.

;;; Code:

(require 'core-packages)
(require 'pkg-eglot)

(use-package dockerfile-mode
 :ensure t
 :hook
 (dockerfile-mode . my/eglot-ensure-if-available))

(use-package docker
 :ensure t
 :defer t)

(provide 'lang-docker)
;;; lang-docker.el ends here
