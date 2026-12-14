;;; pkg-notmuch-test.el --- Mail -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `pkg-notmuch'.

;;; Code:

(require 'test-helper)

(ert-deftest notmuch/library-matches-program ()
 "The notmuch library comes with the notmuch program."
 (should (locate-library "notmuch"))
 (should (string-prefix-p "/usr/" (locate-library "notmuch"))))

(ert-deftest notmuch/saved-searches ()
 "Inbox, unread, flagged, sent, drafts and all mail, on single keys."
 (should (equal (mapcar (lambda (search) (plist-get search :key))
                 notmuch-saved-searches)
          '("i" "u" "f" "t" "d" "a")))
 (should-not notmuch-hello-logo))

(ert-deftest notmuch/bindings ()
 "Mail from the leader and the dashboard."
 (should (eq (keymap-lookup global-map "C-t m") #'notmuch-jump-search))
 (should (eq (keymap-lookup global-map "C-t M") #'compose-mail))
 (should (eq (keymap-lookup my/dashboard-mode-map "m") #'notmuch-jump-search))
 (should (eq (keymap-lookup my/dashboard-mode-map "M") #'compose-mail))
 (should (commandp #'notmuch-jump-search)))

(provide 'pkg-notmuch-test)
;;; pkg-notmuch-test.el ends here
