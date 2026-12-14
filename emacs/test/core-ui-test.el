;;; core-ui-test.el --- Display settings -*- lexical-binding: t; -*-

;;; Commentary:

;; Tests for `core-ui'.

;;; Code:

(require 'test-helper)

(ert-deftest ui/line-numbers-in-code-and-text ()
 "Line numbers show in programming, text and configuration buffers."
 (dolist (mode '(prog-mode text-mode conf-unix-mode))
  (with-temp-buffer
   (funcall mode)
   (should display-line-numbers-mode))))

(ert-deftest ui/no-line-numbers-elsewhere ()
 "Special buffers have no line numbers."
 (with-temp-buffer
  (special-mode)
  (should-not display-line-numbers-mode)))

(ert-deftest ui/frames-maximized-without-bars ()
 "Frames start maximized, without menu bar, tool bar or scroll bars."
 (should (eq (alist-get 'fullscreen default-frame-alist) 'maximized))
 (should (eql (alist-get 'menu-bar-lines default-frame-alist) 0))
 (should-not menu-bar-mode)
 (should (eql (alist-get 'tool-bar-lines default-frame-alist) 0))
 (should (assq 'vertical-scroll-bars default-frame-alist))
 (should-not (alist-get 'vertical-scroll-bars default-frame-alist))
 (should-not tool-bar-mode)
 (should-not scroll-bar-mode))

(ert-deftest ui/no-title-bar-when-maximized ()
 "The title bar is hidden while the frame is maximized."
 (should (memq #'frame-hide-title-bar-when-maximized
          (default-value 'window-size-change-functions))))

(ert-deftest ui/font ()
 "Frames use Cascadia Code at size 14."
 (should (equal (alist-get 'font default-frame-alist) "Cascadia Code-14")))

(provide 'core-ui-test)
;;; core-ui-test.el ends here
