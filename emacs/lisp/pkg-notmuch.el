;;; pkg-notmuch.el --- Mail -*- lexical-binding: t; -*-

;;; Commentary:

;; Notmuch, as installed with the notmuch program, so the two always
;; match.  Saved searches on single keys from leader m and dashboard m.

;;; Code:

(require 'core-packages)
(require 'core-keys)
(require 'core-dashboard)

(use-package notmuch
 :ensure nil
 :defer t
 :init
 (setq notmuch-saved-searches
  '((:name "inbox" :query "tag:inbox" :sort-order newest-first :key "i")
    (:name "unread" :query "tag:unread" :sort-order newest-first :key "u")
    (:name "flagged" :query "tag:flagged" :sort-order newest-first :key "f")
    (:name "sent" :query "tag:sent" :sort-order newest-first :key "t")
    (:name "drafts" :query "tag:draft" :sort-order newest-first :key "d")
    (:name "all mail" :query "*" :sort-order newest-first :key "a")))
 (setq notmuch-hello-logo nil)
 :bind
 (:map my/leader-map
  ("m" . notmuch-jump-search)
  :map my/dashboard-mode-map
  ("m" . notmuch-jump-search)))

(provide 'pkg-notmuch)
;;; pkg-notmuch.el ends here
